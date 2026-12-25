extends RefCounted
const Wander=preload("res://wander.gd")
const Grid=preload("res://floor_builder.gd")
const Board=preload("res://dialogue_blackboard.gd")
const SHARED=preload("res://adventure.gd")
const ROOT="res://campaigns/"
static func read_data(g,path):
	var parser=JSON.new()
	if not FileAccess.file_exists(path) or parser.parse(FileAccess.get_file_as_string(path))!=OK or not parser.data is Dictionary:return {}
	return g.skirmish.numbers(parser.data)

static func register_all(g):
	g.modules.clear()
	g.drivers.clear()
	g.module_errors.clear()
	for key in DirAccess.get_directories_at(ROOT):
		var path=ROOT+key+"/campaign.json"
		if not FileAccess.file_exists(path):continue
		var m=read_data(g,path)
		m.druid=read_data(g,ROOT+key+"/druid.json")
		var problem=register(g,key,m)
		if problem!="":
			g.module_errors.append(key+" • "+problem)
			push_warning("Skipped adventure "+key+" • "+problem)
	g.sound.profiles=g.modules

static func register(g,key,m):
	if not key.is_valid_identifier() or m.get("id")!=key or m.get("format")!=4:return "Folder, ID or format mismatch"
	if key in g.modules:return "Duplicate campaign"
	var driver=m.get("driver","world")
	var behavior=SHARED
	if driver not in ["world","valley","expedition"]:return "Unknown driver"
	if driver!="world":
		if m.get("base")!=key or not ResourceLoader.exists(ROOT+key+"/driver.gd"):return "Missing scripted driver"
		behavior=load(ROOT+key+"/driver.gd")
		if not behavior or not behavior.can_instantiate():return "Invalid scripted driver"
		var base=read_data(g,"res://adventures/"+key+".json")
		if base.get("id")!=key:return "Missing original adventure"
		m.merge(base)
	if driver=="world" and m.get("scripted",false):
		if not ResourceLoader.exists(ROOT+key+"/driver.gd"):return "Missing scripted world driver"
		behavior=load(ROOT+key+"/driver.gd")
		if not behavior or not behavior.can_instantiate():return "Invalid scripted world driver"
	m.driver=driver
	if not m.has_all(["title","level","description","start","locations","rules","encounters"]):return "Missing module metadata"
	if not m.locations is Dictionary or not m.locations.has(m.start) or not m.encounters is Dictionary:return "Invalid starting location or encounters"
	if not m.rules is Dictionary or m.rules.get("progression") not in ["xp","milestones"] or int(m.rules.get("level_cap",12)) not in range(1,13):return "Invalid progression or level cap"
	for field in ["parent","points","sites","finds","allies","profiles","patrols","dungeon_data","music","npcs","companions","foes","quests","prizes","drops","caches"]:
		if not m.has(field):m[field]={}
		if not m[field] is Dictionary:return "Expected a dictionary for "+field
	for z in m.patrols:
		var p=m.patrols[z]
		if not p is Dictionary or not p.get("groups") is Array or not p.groups or not p.has("biome"):return "Missing patrol groups in "+z
		for row in p.groups:
			if not row is Dictionary or not row.has_all(["title","intro","monsters"]):return "Invalid patrol in "+z
		for group in p.get("variants",{}).values():
			if group not in m.patrols:return "Unknown patrol table "+str(group)
		for field in ["first","interval"]:
			var times=p.get(field,[1,2])
			if not times is Array or times.size()!=2 or times[0]<1 or times[1]<times[0]:return "Invalid patrol interval"
	Wander.install(m)
	if driver=="world":
		var err=prepare_world(g,m)
		if err!="":return err
	g.modules[key]=m
	g.drivers[key]=behavior.new()
	g.drivers[key].install(g,m)
	for k in m.get("encounter_options",{}):
		if k in m.encounters:m.encounters[k].merge(m.encounter_options[k],true)
	return ""

# Fetch just the creature records this module requests. Duplicate names use
# the requested source, or prefer SRD 2024 and then SRD 2014.
static func creatures(g,m):
	var wanted={}
	for spec in m.encounters.values():
		if not spec is Dictionary or not spec.get("monsters") is Array:continue
		for k in spec.monsters:
			if not k is String or k=="Goblin" or k in m.foes:continue
			if k not in g.MONSTERS or k in m.get("sources",{}):wanted[k]=-1
	if wanted.is_empty():return
	var file=FileAccess.open("res://creatures.txt",FileAccess.READ)
	if not file:return
	while file.get_position()<file.get_length():
		var line=file.get_line()
		var name_=line.get_slice('"',3)
		if name_ not in wanted:continue
		var pair=JSON.parse_string(line)
		if not pair or pair[0].kind!=name_:continue
		var doc=pair[1].get("document","")
		if doc!=m.get("sources",{}).get(name_,doc):continue
		var score={"srd-2024":2,"srd-2014":1}.get(doc,0)
		if wanted[name_]>=score:continue
		var foe=g.skirmish.numbers(pair[0])
		g.Planner.prepare(foe,pair[1])
		foe.catalogue=doc
		m.foes[name_]=foe
		wanted[name_]=score
	file.close()

static func prepare_world(g,m):
	creatures(g,m)
	m.plans={}
	for key in m.locations:
		var node=m.locations[key]
		if not node is Dictionary or not node.has_all(["name","description"]) or not node.get("roads",[]) is Array:return "Invalid location "+str(key)
		node.merge({"choices":[],"roads":[],"events":[],"level":m.level})
		for dest in node.roads:
			if dest not in m.locations:return "Broken road "+key+" to "+str(dest)
		for npc in node.get("npcs",[]):
			if npc not in m.npcs:return "Unknown speaker "+npc
		if node.has("ambush") and node.ambush not in m.encounters:return "Missing encounter in "+key
		for a in node.get("actions",[]):
			if not a is Dictionary or not a.has_all(["label","id","text"]):return "Invalid interaction in "+key
			if a.has("battle") and a.battle not in m.encounters:return "Unknown encounter in "+key
	for z in m.dungeon_data:
		var err=Grid.compile(m,z)
		if err!="":return err
	if not m.get("map") is Dictionary or not m.map.get("pins") is Dictionary:return "Missing map pins"
	for row in m.locations.values():
		for dest in row.roads:
			if not row.has("floor") and dest not in m.map.pins:return "Road leads to an unmapped entrance "+dest
	for k in m.map.pins:
		var xy=m.map.pins[k]
		if not k in m.locations or not xy is Array or xy.size()!=2 or not (xy[0] is float or xy[0] is int) or not (xy[1] is float or xy[1] is int):return "Invalid map pin "+str(k)
	for k in m.locations:
		if not m.locations[k].has("floor") and k not in m.map.pins:return "Missing map pin "+k
	for k in m.encounters:
		var e=m.encounters[k]
		if not e is Dictionary or not e.has_all(["name","monsters","biome"]) or not e.monsters is Array or not e.monsters:return "Invalid encounter "+k
		if e.biome not in preload("res://fields.gd").THEMES:return "Unknown terrain in "+k
		if e.get("return",m.start) not in m.locations and not Wander.patrol(k):return "Invalid encounter destination"
		e.merge({"size":[18,16],"goal":"Survive the encounter."})
		if not e.size is Array or e.size.size()!=2 or e.size.min()<12 or e.size.max()>60:return "Invalid battle dimensions"
		for kind in e.monsters:
			if not kind is String:return "Invalid monster name"
			if (kind not in g.MONSTERS or kind in m.get("sources",{})) and kind!="Goblin" and not m.foes.has(kind):return "Unknown monster or source "+str(kind)
		for ally in e.get("allies",[]):
			if ally not in m.companions:return "Missing ally "+ally
	for k in m.caches:
		var cache=m.caches[k]
		if k not in m.locations or not cache is Array or cache.size()!=4:return "Invalid cache "+str(k)
	for k in m.companions:
		var c=m.companions[k]
		if not c is Dictionary or not c.has_all(["home","name","hp","ac","stats","attack","attacks","agreement"]) or c.home not in m.locations or not c.stats is Array or c.stats.size()!=6 or not c.attack is Array or c.attack.size()<5:return "Invalid companion "+k
	for k in m.npcs:
		var n=m.npcs[k]
		if not n is Dictionary or not n.has("name") or not n.get("states") is Array:return "Invalid dialogue "+k
		var ids=[]
		for state in n.states:
			if not state is Dictionary or not state.has_all(["id","text","replies"]) or state.id in ids or not state.replies is Array:return "Bad state in "+k
			ids.append(state.id)
			for r in state.replies:
				if not r is Dictionary or not r.has_all(["id","text"]):return "Bad reply in "+k
				if r.has("recruit") and r.recruit not in m.companions:return "Unknown recruit"
				if r.has("fight") and r.fight not in m.encounters:return "Unknown battle"
		if "hub" not in ids or dialogue(m,k).validate():return "Invalid dialogue links for "+k
	for k in m.quests:
		var q=m.quests[k]
		if not q is Dictionary or not q.has_all(["title","start","done","steps","end"]) or not q.steps is Array or q.steps.is_empty():return "Invalid quest "+k
		for step in q.steps:
			if not step is Dictionary or not step.has_all(["place","text"]) or step.place not in m.locations:return "Invalid step in "+k
	return ""

static func allowed(g,gate):
	if gate.get("requires","")!="" and not g.flag(gate.requires):return false
	if gate.get("unless","")!="" and g.flag(gate.unless):return false
	for f in gate.get("all",[]):
		if not g.flag(f):return false
	if gate.has("any") and not gate.any.any(func(f):return g.flag(f)):return false
	if gate.has("item") and not Board.has_item(g,gate.item,1):return false
	if gate.has("ally") and not g.Friends.eligible(g,gate.ally):return false
	return true

static func apply(g,e):
	# Reward keys double as receipts, so alternate dialogue routes cannot pay twice.
	var receipt=e.get("reward","")
	if receipt!="" and g.flag("reward/"+receipt):return ""
	if receipt!="":g.set_flag("reward/"+receipt)
	for f in e.get("set",[]):g.set_flag(f)
	var message=""
	if e.get("gp",0)>0:
		g.party_gold+=e.gp
		message+="\n+%d GP"%e.gp
	if e.get("items",[]):message+="\n"+g.Carry.award(g,e.items)
	if receipt!="":message+=g.Progress.milestone(g,receipt,int(e.get("target",0)))
	g.Friends.sync(g)
	return message

static func tasks(g,out):
	var m=g.active_module()
	for k in m.quests:
		var q=m.quests[k]
		var done=g.flag(q.done)
		if not done and not g.flag(q.start):continue
		for step in q.steps:
			if not done and not allowed(g,step):continue
			g.Ledger.add_task(out,k,q.title,q.end if done else step.text,done,q.get("home",step.place) if done else step.place)
			break

static func dialogue(m,k):
	var r=preload("res://dialogue_resource.gd").new()
	var n=m.npcs[k]
	r.display_name=n.name
	r.npc_id=m.id+":"+k
	r.combat_encounter=n.get("hostile","")
	r.wisdom_save=n.get("wisdom",0)
	r.charm_immune=n.get("immune",false)
	r.resent_charm=n.get("resent",true)
	for s in n.states:
		var replies=[]
		for v in s.replies:
			var actions=[]
			if v.has("effect"):actions.append({"op":"campaign_effect","args":[v.effect]})
			if v.has("recruit"):actions.append({"op":"recruit","args":[v.recruit]})
			if v.has("reputation"):actions.append({"op":"adjust_reputation","args":[v.reputation]})
			if v.has("fight"):actions.append({"op":"start_combat","args":[v.fight]})
			if v.has("charm"):actions.append({"op":"charm","args":[v.charm]})
			var checks=v.get("conditions",[]).duplicate()
			checks.append({"op":"world_gate","args":[v]})
			if v.has("recruit"):checks.append({"op":"world_gate","args":[{"ally":v.recruit}]})
			var id="utility_"+v.id if v.get("repeat",false) or v.has("recruit") else v.id
			replies.append({"response_id":id,"text":v.text,"conditions":checks,"actions":actions,"next_state":v.get("next","EXIT")})
		r.states.append({"state_id":s.id,"npc_text":s.text,"responses":replies,"entry_conditions":s.get("entry",[]),"voice_bark_audio":s.get("bark","")})
	if r.state("hub"):preload("res://trail.gd").talk(m,r,k,r.state("hub").responses)
	return r

static func action(g,here,i):
	if here!=g.campaign.location or g.DM.locked(g):return
	var a=g.current_node().actions[i]
	if not allowed(g,a) or g.flag("action/"+a.id):return
	if g.driver().choice(g,a):return
	g.Journeys.mark(g)
	if not a.get("repeat",false):g.set_flag("action/"+a.id)
	var message=a.text+apply(g,a.get("effect",{}))
	g.note(message)
	g.checkpoint()
	if a.has("battle") and not g.flag(a.battle+"_clear"):
		g.DM.erupt(g,a.battle,message)
	elif a.has("finish"):
		g.campaign.outcome=a.finish
		g.set_flag("paid")
		g.Friends.sync(g)
		g.checkpoint()
		g.reset_ui()
		g.adventure_header("Adventure complete",g.module_title())
		var p=g.adventure_scroll(g.root)
		g.label(p,a.finish,27,Color("#f0d098"))
		g.label(p,message,19)
		g.button(g.root,"Return to Guild",g.show_party)
	else:g.show_exploration()

static func interactions(g,p):
	if g.Delve.active(g):
		g.Delve.interactions(g,p)
		return
	var c=g.campaign
	var loc=g.current_node()
	g.Trail.offer(g,p,c.location,g.show_exploration)
	for key in loc.get("npcs",[]):
		var npc=g.active_module().npcs[key]
		if not allowed(g,npc):continue
		var source={"kind":"world","key":key}
		var b=g.Scenes.person(g,p,key,preload("res://conversation.gd").start.bind(g,source),"Talk to "+npc.name)
		g.color_action(b,Color("#28574b"))
	for i in loc.get("actions",[]).size():
		var row=loc.actions[i]
		if (row.has("speaker") or row.has("city_service")) and g.campaign.get("module","")=="stormking":continue
		if allowed(g,row) and not g.flag("action/"+row.id):
			var caption=row.label
			if c.get("module","")=="stormking" and row.has("test"):
				caption+=" • %s DC %d"%[row.test.skill,row.test.dc]
				if row.has("background") and preload("res://campaigns/stormking/social.gd").background_expert(g,row.background):caption+=" • "+row.background+" solution available"
			g.adventure_choice(p,caption,action.bind(g,c.location,i))

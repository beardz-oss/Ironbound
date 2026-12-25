extends RefCounted
const GOLD=Color("#f1ce8c")
const JADE=Color("#94dec1")
const MUTED=Color("#a7bbc2")
const REST="Rose and Thorn lie together in their family crypts. The children’s footsteps have gone quiet."

static func record(g,msg):
	var c=g.campaign
	if not c.has("location"):return
	if not c.has("place_notes"):c.place_notes={}
	var k=c.location
	if not c.place_notes.has(k):c.place_notes[k]=[]
	if msg not in c.place_notes[k]:c.place_notes[k].append(msg)

static func carried(g):
	return g.flag("children_1") and not g.flag("dursts_rest")

static func house_actions(g,page,id):
	if id=="23" and carried(g):
		g.label(page,"The dust gives way under your thumb. Two names emerge on the little stone doors. Rose. Thorn. The bundles in your arms grow very still.",17,GOLD)
		var b=g.adventure_choice(page,"Lay Rose and Thorn in their family crypts",bury.bind(g))
		g.color_action(b,Color("#326154"))
	elif id=="23" and g.flag("dursts_rest"):
		g.label(page,"Two small stone doors stand closed. A wooden toy rests between them.",16,JADE)
	if id=="1" and not g.flag("escape") and not g.flag("cult"):
		g.label(page,"The front door will not budge. Something below is holding the house shut.",16,MUTED)
	if id=="38" and not g.flag("cult") and g.flag("dursts_rest"):
		g.label(page,"Through the chant you hear Rose’s last words. “You don’t have to give them what they want.”",16,JADE)

static func bury(g):
	if g.campaign.location!="house" or g.Routes.current(g)!="23" or not carried(g):return
	g.set_flag("dursts_rest")
	g.campaign.deeds.children=REST
	var last="“Go now,” Rose whispers. “The front door is waiting.”" if g.flag("cult") else "“It’s still calling them,” says Rose. “Follow the singing down. Don’t give it anyone else.”"
	g.note("Thorn sets his toy on the ledge. Rose takes his hand. For a moment the two of them look warm again. "+last+" When the stones slide shut, you are alone."+g.Progress.milestone(g,"dursts_rest"))
	g.checkpoint()
	g.show_exploration()

static func goals(g):
	var lines=[]
	if g.flag("escape"):lines.append("✓  Outside at last. The western road is open.")
	if g.flag("dursts_rest") or g.flag("children_0"):lines.append("✓  "+REST)
	elif carried(g):
		lines.append("Carrying Rose and Thorn’s remains • Take both bundles to the Family Crypts at the foot of the attic stairs. Look for the two small niches.")
	if g.flag("escape"):return lines
	if g.flag("cult"):
		lines.append("The chanting has stopped. Return to the ground-floor entrance and choose “Escape through the front entrance.”")
	elif g.flag("stairs_open") or g.flag("house_letter") or g.flag("children") or g.flag("doll_door"):
		if not g.flag("stairs_open"):lines.append("Search the wall on the attic landing. There is a way down.")
		else:
			lines.append("✓  The hidden attic staircase is open.")
			lines.append("Silence the chanting. Descend past the crypts to the lowest floor and approach the altar in the flooded ritual chamber. The front door is still sealed.")
			if g.flag("trapdoor_open"):lines.append("The trapdoor connects the low landing to the ground floor.")
	else:lines.append("Find out why the children are outside. Follow the stairs up and look for signs of the family.")
	return lines

static func heading(g,page,title):
	page.add_child(HSeparator.new())
	g.label(page,title.to_upper(),14,GOLD)

static func location_name(g,key):
	if key=="house" and g.active_module().driver=="valley":return "The Death House"
	return g.active_module().get("locations",{}).get(key,{}).get("name",str(key).capitalize())

static func add_task(out,id,title,detail,done,place,outcome=""):
	if out.any(func(q):return q.id==id):return
	out.append({"id":id,"title":title,"detail":detail,"done":done,"place":place,"outcome":outcome})

static func tasks(g):
	var out=[]
	var c=g.campaign
	g.driver().tasks(g,out)
	g.Modules.tasks(g,out)
	if g.Delve.active(g):
		for depth in range(1,int(c.delve.get("deepest",1))+1):
			var place=g.Delve.Gen.room_id(depth,10)
			var done=g.flag(place+"_clear") or int(c.delve.get("cleared",0))>=depth
			add_task(out,"delve_floor_"+str(depth),"Floor %d • Defeat the keeper"%depth,"The guardian is defeated. The descending stair is open and the floor’s patrols have stopped." if done and depth<20 else ("The final guardian has fallen. Your company has conquered the Endless Delve." if done else "Explore this floor and find its guardian. Defeat the keeper to open the descending stair."),done,place)
	for id in c.get("dialogue_quests",{}):
		var q=c.dialogue_quests[id]
		add_task(out,id,q.title,q.detail,q.done,q.get("place",c.location))
	var endings={
		"brew":{
			"contract":"Glowkindle has entrusted your company with making the brewery’s cellars safe.",
			"cellar":"The cellar’s immediate danger has been dealt with. The passage below is open.",
			"well":"The well room is safe again.","lab":"The laboratory’s danger has been contained.","store":"The storeroom has been secured.",
			"paid":"Glowkindle pays your company. The brewery can repair its cellars and prepare its first clean batch.",
			"nell":"Nell is safe. The brewery’s workers have their missing friend back.",
			"audit":"You recovered the sealed receipt and preserved evidence of the contamination.",
			"candor":"The contaminated flow has been stopped; the brewery’s water can begin to clear."},
		"welton":{
			"contract":"The council has heard your offer. You have agreed to investigate the wolf attacks.",
			"wolf":"Welton’s council has accepted the outcome: "+str(g.campaign.get("outcome","the attacks have ended"))+". Families can return to their fields.",
			"lamb":"Clover is home. The missing lamb has been returned to the flock.",
			"witness":"You have heard Featherock’s account and decided how to handle his testimony.",
			"support_witness":"Featherock’s part in the crisis has been addressed before the council.",
			"fence":"The danger to the flock has been addressed.","pledge":"The flock has been kept out of the hunt.",
			"terms":"You have carried the pack’s terms through to a resolution.","pack":"The confrontation with the pack has been resolved.",
			"council":"Welton’s council has heard the evidence and reached a settlement."}}
	for q in out:
		if q.done and endings.get(c.module,{}).has(q.id):q.detail=endings[c.module][q.id]
	return out

static func open(g,focus=""):
	preload("res://quest_journal.gd").open(g,focus)

static func show_place(g,page,key):
	var c=g.campaign
	var loc=g.active_module().get("locations",{}).get(key,{})
	var here=key==c.location
	g.label(page,"HERE NOW" if here else "VISITED",13,JADE)
	g.label(page,location_name(g,key),27,GOLD)
	if here and g.Routes.active(g):g.label(page,g.Routes.name_for(g,g.Routes.current(g)),16,JADE)
	if key=="house":
		heading(g,page,"Promises & next steps")
		for line in goals(g):g.label(page,line,17,JADE if line.begins_with("✓") else Color("#f0e6ce"))
		if here and not g.flag("escape"):
			var targets=[]
			if carried(g):targets.append("23")
			if g.flag("cult"):targets.append("1")
			elif g.flag("stairs_open"):targets.append("38")
			elif g.Raven.clue(g):targets.append("16")
			for target in targets:
				var trail=path(g,target)
				if trail!="":g.label(page,trail,15,GOLD)
	elif c.module=="strahd":
		if g.DM.V.PLACES.has(key):g.label(page,g.DM.V.PLACES[key][0],16)
		if key=="village" and g.Raven.intro(g):g.label(page,"Rose and Thorn are waiting outside Death House.",16,JADE)
	else:
		g.label(page,loc.get("description",""),16)
		if here:g.label(page,g.Scenes.objective(g),16,JADE)
		if c.get("surveys",{}).get(key,{}).get("done",false) and g.active_module().sites.has(key):g.label(page,g.active_module().sites[key][1],16,JADE)
	var journal=[]
	for event in loc.get("events",[]):
		if not c.get("deeds",{}).has(event.key):continue
		var outcome=c.deeds[event.key]
		if event.key=="children" and g.flag("dursts_rest"):continue
		journal.append(event.title+"   •   "+outcome)
	for line in c.get("place_notes",{}).get(key,[]):
		if journal.any(func(s):return line.begins_with(s)):continue
		if key=="house" and (line.begins_with("Rose and Thorn   •") or line.begins_with("One must die   •") or line.begins_with("Teeth in the doorways   •")):continue
		if line not in journal:journal.append(line)
	if journal:
		heading(g,page,"People & events")
		for line in journal:g.label(page,line,16)
	if c.module=="strahd" and g.flag("reading"):
		var cards=c.fate
		var clues=[]
		for i in 5:
			if key!="pool" and not ((i<3 and cards[i]==key) or (i==4 and key=="castle")):continue
			var place=g.DM.Talk.fortune(g,i)
			clues.append(("✓  " if g.Raven.Cards.complete(g,i) else "")+g.Raven.RELICS[i]+"   /   "+place)
		if clues:
			heading(g,page,"The Tarokka reading")
			for clue in clues:g.label(page,clue,16,JADE)
	var finds=[]
	var rooms=[]
	var scouted=c.get("scouted",{})
	for r in loc.get("rooms",[]):
		var id=r[0]
		if id not in scouted and not c.get("walked",{}).has(id):continue
		rooms.append(r)
		var result=str(scouted.get(id,""))
		if result.contains("Investigation "):result=result.get_slice("\n",1)
		if result!="" and not result.begins_with("Nothing of interest"):finds.append(g.DM.name_for(r)+"  •  "+result)
		if g.flag("insight_"+id) and g.SpellsInScene.ROOM_HINTS.has(id):finds.append(g.DM.name_for(r)+"  •  "+g.SpellsInScene.ROOM_HINTS[id])
	if key in scouted and scouted[key]!="" and not scouted[key].begins_with("Nothing of interest"):finds.append(scouted[key])
	if finds:
		heading(g,page,"Discoveries")
		for item in finds:g.label(page,item,16,JADE)
	if rooms:
		heading(g,page,"Rooms visited   •   "+str(rooms.size()))
		for r in rooms:
			var title=g.DM.name_for(r)
			if key=="house":title=g.Routes.FLOORS[g.Routes.floor_index(r[0])]+"   /   "+title
			var b=g.adventure_choice(page,title,func():pass)
			var details=g.label(page,g.SceneScroll.room(g,r),16,MUTED)
			details.visible=false
			b.tooltip_text="Show or hide the room description."
			b.pressed.connect(func():details.visible=not details.visible)

static func path(g,dest):
	var here=g.Routes.current(g)
	if here==dest:return "You are in "+g.Routes.name_for(g,dest)+"."
	var prev={here:""}
	var queue=[here]
	while queue:
		var id=queue.pop_front()
		if id==dest:
			var names=[]
			while id!=here:
				names.push_front(g.Routes.name_for(g,id))
				id=prev[id]
			return "Known route   •   "+"  →  ".join(names)
		for n in g.Routes.graph(g,"house")[id]:
			if prev.has(n) or not g.Routes.seen(g,n):continue
			if id=="3" and n=="32" and not g.flag("trapdoor_open"):continue
			prev[n]=id
			queue.append(n)
	return ""

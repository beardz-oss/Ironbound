extends RefCounted
const W=preload("res://wild.gd")
const G=preload("res://grove.gd")
static func suits(h,tag):
	if not W.druid(h) or h.hp<=0 or h.get("dead",false):return false
	if tag=="druid":return true
	if tag=="familiar":return h.has("familiar")
	if tag=="scout" and h.has("familiar"):return true
	if not W.active(h):return false
	var b=W.body(h)
	match tag:
		"squeeze":return b.size=="Tiny" or "Compression" in b.traits
		"bird":return b.fly>0
		"scout":return b.fly or b.climb or b.size=="Tiny" or b.blind
		"climb":return b.fly or b.climb
		"swim":return b.swim>0
		"rescue":return b.swim>0 and b.size not in ["Small","Tiny"]
		"track":return h.wild_form in ["Wolf","Dire Wolf","Mastiff","Jackal","Hyena","Giant Hyena","Badger","Giant Badger","Brown Bear","Black Bear","Polar Bear","Tiger","Panther","Lion","Weasel","Giant Weasel"]
	return false
static func reason(h,tag):
	if tag=="druid":return "Druidic"
	if tag in ["scout","familiar"] and h.has("familiar"):return "Fey "+h.familiar
	return h.get("wild_form","Druid")
static func row_for(g,key):
	if key in ["8","20"] and g.campaign.location!="house":return []
	var row=g.active_module().get("druid",{}).get("routes",{}).get(key,[])
	if not row or g.flag(row[1]):return []
	if row.size()>4 and row[4]!="" and not g.flag(row[4]):return []
	if row.size()>5 and g.flag(row[5]):return []
	for base in g.SpellsInScene.ROUTES.get(key,[]):
		if base[2]==row[1] and not g.SpellsInScene.allowed(g,base):return []
	return row
static func users(g,key):
	var row=row_for(g,key)
	if not row:return []
	return g.adventure_members().filter(func(h):return suits(h,row[0]))
static func offer(g,page,key,back,context=null):
	var row=row_for(g,key)
	if not row:return
	for h in users(g,key):
		var b=g.adventure_choice(page,"%s   [%s]   %s"%[h.name,reason(h,row[0]),row[2]],resolve.bind(g,h,key,g.campaign.location,back,context))
		g.color_action(b,Color("#29634b"))
		b.tooltip_text="Use your current ability. No additional Wild Shape charge."
static func resolve(g,h,key,where,back,context):
	if g.DM.locked(g) or g.campaign.location!=where or h not in users(g,key):return
	var row=row_for(g,key)
	var outcome=row[1]
	if outcome=="save_child" and (context==null or g.flag(context.key)):return
	g.set_flag(outcome)
	var next=back
	var dest={"rope":"ledge","quiet_woods":"den","ford_safe":"lamb"}.get(outcome,"")
	match outcome:
		"rats_spotted":g.set_flag("rat_check")
		"trail":g.set_flag("tracked")
		"bookcase","doll_door":next=g.show_exploration
		"save_child":
			g.Raven.commit(g,context,0)
			next=g.show_exploration
		"counterweight","proof":
			g.set_flag("action/brake" if outcome=="counterweight" else "action/papers")
			next=g.show_exploration
	if dest!="" and dest in g.active_module().locations:
		g.campaign.location=dest
		if dest not in g.campaign.visited:g.campaign.visited.append(dest)
		next=g.show_exploration
	var result=h.name+"    /    "+reason(h,row[0])+"\n"+row[3]
	g.note(result)
	g.checkpoint()
	var page=g.Scenes.sheet(g,row[2])
	g.label(page,result,18,G.GREEN)
	g.adventure_choice(page,"Continue",next)
static func talk(m,r,key,replies):
	var talking=m.get("druid",{}).get("talk",{})
	if not key in talking:key={"foreman":"Foreman","corel":"Corel","rumors":"Willen","Innkeeper":"Willen","circle":"parley"}.get(key,key)
	var row=talking.get(key,[])
	if not row:return
	var id="nature_"+key
	var gate=[{"op":"nature","args":[row[0]]},{"op":"has_flag","args":[row[3],false]}]
	if row.size()>4:gate.append({"op":"has_flag","args":[row[4],false]})
	var ask={"response_id":id,"text":row[1],"conditions":gate,"actions":[{"op":"set_flag","args":[row[3],true]}],"next_state":id}
	replies.push_front(ask)
	var reply={"response_id":"continue","text":"Continue.","conditions":[],"actions":[],"next_state":"hub"}
	r.states.append({"state_id":id,"npc_text":row[2],"responses":[reply],"entry_conditions":[],"voice_bark_audio":""})
static func controls(g,h,d,page):
	var k=g.campaign.location
	if g.world_mode() and h in users(g,k):
		var r=row_for(g,k)
		G.option(g,d,page,r[2],reason(h,r[0]),resolve.bind(g,h,k,k,g.show_exploration,null))
	if g.Routes.active(g):k=g.Routes.current(g)
	if not W.active(h) and not h.has("familiar"):
		g.label(page,"Take a form or call a familiar to unlock new ways through obstacles. Speak with Animals is always prepared.",15)
	if W.land(h) and h.power>0:
		G.option(g,d,page,"Land’s Aid • Choose a party token","Restore %dd6 HP."%(3 if h.level>=10 else 2),func():
			preload("res://party_targets.gd").choose(g,"Land’s Aid",func(t):return h.power>0 and t.hp<t.max_hp and not t.get("dead",false),func(chosen):heal(g,h,chosen[0])))
	if h.has("familiar") or suits(h,"scout") or suits(h,"track") or W.has_trait(h,"Mimicry"):
		var id=g.campaign.location+"/"+k
		if not g.flag("scout/"+id):
			G.option(g,d,page,"Scout ahead   /   Watch for patrols","Reduce the chance of a wandering encounter for the next 8 dungeon steps. Once per location.",scout.bind(g,h,id))
	g.label(page,"Druidic signs    /    Leave directions for the return journey.",15,G.GOLD)
	var marks=g.campaign.get("druid_marks",{})
	var here=g.campaign.location+"/"+k
	if marks.has(here):g.label(page,marks[here],16,G.GREEN)
	var row=HBoxContainer.new()
	page.add_child(row)
	var text=LineEdit.new()
	text.max_length=100
	text.placeholder_text="Leave a message here"
	text.size_flags_horizontal=3
	row.add_child(text)
	G.option(g,d,row,"Inscribe","Druids can read your message when they return.",func():
		var line=text.text.strip_edges()
		if line=="":g.show_exploration();return
		marks[here]=h.name+"  •  "+line
		g.campaign.druid_marks=marks
		g.checkpoint()
		g.show_exploration())
static func scout(g,h,id):
	if g.flag("scout/"+id):return
	g.set_flag("scout/"+id)
	g.campaign.wild_lookout=8
	G.finish(g,h,-1,"Scouting ahead • eight cautious steps. Wandering patrols are easier to avoid.")
static func heal(g,h,t):
	if h.power<=0 or t.hp>=t.max_hp or t.get("dead",false):return
	h.power-=1
	var v=mini(t.max_hp-t.hp,g.Magic.dice(g,3 if h.level>=10 else 2,6))
	t.hp+=v
	g.Records.heal(h,t,v)
	G.finish(g,h,-1,"Land’s Aid restores %d HP to %s."%[v,t.name])

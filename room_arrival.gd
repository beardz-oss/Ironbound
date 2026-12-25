extends RefCounted
# Persistent illustrated arrivals shared by Barovia and the Delve.
const Roll=preload("res://adventure_roll.gd")
static func spec(g):
	if g.campaign.get("module","")=="strahd":return load("res://campaigns/strahd/entry_scenes.gd").spec(g)
	if g.Delve.active(g):return load("res://delve/entry_scenes.gd").spec(g)
	return {}
static func done(g,s):
	return s.is_empty() or g.flag(s.battle+"_clear") or g.flag("arrival/bypassed/"+s.battle)
static func active(g):return g.campaign.has("room_arrival")
static func valid(g):
	if not active(g):return false
	var s=spec(g)
	return not s.is_empty() and s.id==g.campaign.room_arrival.spec.id and not done(g,s)
static func arrival(g):
	if active(g):return resume(g)
	if g.campaign.has("dialogue_session") or g.campaign.has("last_exchange") or g.DM.locked(g):return false
	var s=spec(g)
	if done(g,s):return false
	var back=""
	if g.Delve.active(g):
		var from=g.campaign.get("delve_entry_return",{})
		if from.get("to","")==g.campaign.location:back=from.get("from","")
	else:back=g.campaign.get("inside",{}).get("previous","")
	var legacy_exit=false
	# Older saves did not record Delve arrival edges. Keep a legal exit available
	# in choice rooms, without ever opening a locked stair or secret passage.
	if back=="" and not s.forced:
		var exits=g.current_node().roads if g.Delve.active(g) else g.Routes.nearby(g)
		for dest in exits:
			var allowed=g.Modules.allowed(g,g.current_node().get("conditions",{}).get(dest,{})) if g.Delve.active(g) else g.Routes.lock(g,dest)==""
			if g.Delve.active(g):allowed=allowed and int(g.active_module().locations[dest].depth)<=int(g.current_node().depth)
			if allowed:back=dest;legacy_exit=true;break
	g.campaign.room_arrival={"spec":s,"phase":"choice" if g.flag("arrival/seen/"+s.id) else "intro","back":back,"legacy_exit":legacy_exit}
	g.campaign.erase("view");g.resume_view={}
	g.checkpoint()
	return resume(g)
static func resume(g):
	if not valid(g):g.campaign.erase("room_arrival");return false
	var a=g.campaign.room_arrival
	if a.phase=="roll":show_roll(g)
	elif a.phase=="actor":actors(g,int(a.option))
	else:show(g)
	return true
static func picture(g,s):
	var p=TextureRect.new();p.name="RoomArrivalIllustration"
	p.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;p.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	p.custom_minimum_size=Vector2(200,200);p.size_flags_vertical=Control.SIZE_EXPAND_FILL
	var texture=load("res://arrival_art/"+s.art+".png")
	var atlas=AtlasTexture.new();atlas.atlas=texture
	var tile=texture.get_size()/Vector2(4,3)
	atlas.region=Rect2(Vector2(int(s.panel)%4,int(s.panel)/4)*tile,tile);p.texture=atlas
	g.root.add_child(p)
static func show(g):
	if not valid(g):return
	var a=g.campaign.room_arrival;var s=a.spec
	g.reset_ui();g.adventure_header(s.title,g.module_title()+" • "+("On entering" if a.phase=="intro" else "A response is needed"))
	picture(g,s)
	var p=g.adventure_scroll(g.root)
	g.SceneScroll.mount(g,p,s.title,s.text)
	if a.phase=="intro":g.button(g.root,"Continue",continue_intro.bind(g))
	else:
		for i in s.options.size():
			var o=s.options[i]
			var b=g.adventure_choice(p,o.label+" • "+("Party " if o.group else "")+o.skill+" DC "+str(o.dc),select.bind(g,i))
			if o.group and not mobile(g):b.disabled=true;b.tooltip_text="Every party member must be conscious for this group passage."
		g.adventure_choice(p,"Stand together — Roll initiative" if s.forced else "Confront the defenders",fight.bind(g))
		if not s.forced and can_retreat(g):g.adventure_choice(p,"Step back into the adjoining passage • no XP" if a.get("legacy_exit",false) else "Withdraw through the entrance • no XP",retreat.bind(g))
		if s.get("guardian",false):g.label(p,"Defeating the guardian is required to descend.",16)
	g.button(g.root,"Save & Main Menu",func():g.checkpoint();g.show_start())
static func continue_intro(g):
	if not valid(g) or g.campaign.room_arrival.phase!="intro":return
	var a=g.campaign.room_arrival
	g.set_flag("arrival/seen/"+a.spec.id);a.phase="choice";g.checkpoint()
	if a.spec.forced:fight(g)
	else:show(g)
static func can_retreat(g):
	if not valid(g) or g.campaign.room_arrival.spec.forced:return false
	var dest=g.campaign.room_arrival.back
	if dest=="":return false
	if g.Delve.active(g):return dest in g.current_node().roads and g.Modules.allowed(g,g.current_node().get("conditions",{}).get(dest,{}))
	return dest in g.Routes.nearby(g) and g.Routes.lock(g,dest)==""
static func retreat(g):
	if not valid(g) or g.campaign.room_arrival.phase!="choice" or not can_retreat(g):return
	var dest=g.campaign.room_arrival.back
	g.campaign.erase("room_arrival");g.campaign.erase("crawl");g.resume_view={}
	if g.Delve.active(g):g.go_room(dest)
	else:
		var old=g.Routes.current(g)
		g.campaign.inside={"area":g.campaign.location,"room":dest,"previous":old}
		preload("res://dialogue_blackboard.gd").advance(g,1)
		g.show_exploration()
	g.checkpoint()
static func fight(g):
	if not valid(g) or g.campaign.room_arrival.phase!="choice":return
	var s=g.campaign.room_arrival.spec.duplicate(true)
	g.campaign.erase("room_arrival")
	g.DM.erupt(g,s.battle,s.text)
static func mobile(g):return not g.adventure_members().is_empty() and g.adventure_members().all(func(h):return h.hp>0 and not h.get("dead",false))
static func select(g,index):
	if not valid(g) or g.campaign.room_arrival.phase!="choice":return
	var a=g.campaign.room_arrival
	if index<0 or index>=a.spec.options.size():return
	if a.spec.options[index].group:
		if mobile(g):roll(g,index,-1)
	else:a.phase="actor";a.option=index;g.checkpoint();actors(g,index)
static func actors(g,index):
	if not valid(g):return
	var o=g.campaign.room_arrival.spec.options[index]
	g.reset_ui();g.adventure_header(o.label,"Choose a conscious hero • "+o.skill+" DC "+str(o.dc))
	var p=g.adventure_scroll(g.root)
	g.SceneScroll.mount(g,p,"The approach",g.campaign.room_arrival.spec.text)
	for h in g.adventure_members():
		if h.hp<=0 or h.get("dead",false):continue
		g.adventure_choice(p,h.name+" • "+o.skill+" %+d"%(g.skill_modifier(h,o.skill)+familiar(h,o)),roll.bind(g,index,h.id))
		if g.Delve.active(g) and o.get("spell","")!="" and g.Delve.spell_usable(g,h,o.spell):
			g.adventure_choice(p,h.name+" • "+o.spell+" assisted check (+5)",cast.bind(g,index,h.id))
	g.button(g.root,"Back to choices",func():g.campaign.room_arrival.phase="choice";g.checkpoint();show(g))
	g.button(g.root,"Save & Main Menu",func():g.checkpoint();g.show_start())
static func familiar(h,o):return 2 if o.has("background") and (h.get("background","")==o.background or h.get("class","")==o.get("class","")) else 0
static func cast(g,index,hero):
	if not valid(g) or g.campaign.room_arrival.phase!="actor":return
	var o=g.campaign.room_arrival.spec.options[index];var h=g.guild_find(hero)
	if h.is_empty() or h.hp<=0 or h.get("dead",false) or not g.Delve.spell_usable(g,h,o.spell):return
	var opts=g.Magic.options(g,h,o.spell,true)
	g.Magic.pay(h,o.spell,opts[0]);g.note(h.name+" casts "+o.spell+" • assisted check +5.")
	roll(g,index,hero,5)
static func roll(g,index,hero,extra=0):
	if not valid(g) or g.campaign.room_arrival.phase not in ["actor","choice"]:return
	var a=g.campaign.room_arrival;var o=a.spec.options[index]
	var party=g.adventure_members() if o.group else g.adventure_members().filter(func(h):return h.id==hero and h.hp>0 and not h.get("dead",false))
	if party.is_empty() or (o.group and not mobile(g)):return
	var results=[];var successes=0
	for h in party:
		var armor=h.equipment.get("Armor","").to_lower().split(" +")[0]
		var dis=o.skill=="Stealth" and armor in ["padded","padded armor","scale mail","half plate","ring mail","chain mail","splint","plate"]
		var rolled=g.ExtendedSpecies.check_roll(g,h,o.skill,{},false,dis)
		var first=rolled.first;var second=rolled.second;var mode=rolled.mode
		var die=rolled.die;var bonus=g.skill_modifier(h,o.skill)+familiar(h,o)+extra
		var passed=die+bonus>=o.dc
		if passed:successes+=1
		results.append({"hero":h.name,"skill":o.skill,"die":die,"first":first,"second":second,"mode":mode,"bonus":bonus,"dc":o.dc,"passed":passed,"message":"Individual check succeeds." if passed else "Individual check fails."})
	a.phase="roll";a.option=index;a.rolls=results;a.index=0;a.successes=successes;a.passed=successes*2>=party.size()
	g.checkpoint();show_roll(g)
static func show_roll(g):
	var a=g.campaign.room_arrival;var r=a.rolls[a.index].duplicate(true);var o=a.spec.options[a.option]
	r.title=o.label+" • %d / %d"%[a.index+1,a.rolls.size()]
	if a.index+1==a.rolls.size():r.message=("Party check: %d / %d succeeded. "%[a.successes,a.rolls.size()] if o.group else "")+(o.success if a.passed else o.failure)
	Roll.present(g,r,accept_roll.bind(g))
	g.button(g.root,"Save & Main Menu",func():g.checkpoint();g.show_start())
static func accept_roll(g):
	if not valid(g) or g.campaign.room_arrival.phase!="roll":return
	var a=g.campaign.room_arrival;var r=a.rolls[a.index]
	g.note("%s • %s: d20 %d %+d = %d vs DC %d."%[r.hero,r.skill,r.die,r.bonus,r.die+r.bonus,r.dc])
	a.index+=1
	if a.index<a.rolls.size():g.checkpoint();show_roll(g);return
	var s=a.spec;var o=s.options[a.option];var passed=a.passed
	g.campaign.erase("room_arrival")
	if not passed:
		g.set_flag("arrival/failed/"+s.id)
		g.DM.erupt(g,s.battle,o.failure)
		return
	g.set_flag("arrival/bypassed/"+s.battle)
	var text=o.success+"\n"+reward(g,s)
	if g.Delve.active(g):
		g.campaign.delve.resolved[s.battle]="Passed without combat. "+o.success
		text+="\n"+g.Delve.reward(g,s.battle)
	g.note(text);g.campaign.journal.append(s.title+" • "+text)
	g.checkpoint();g.show_exploration()
static func reward(g,s):
	var receipt="arrival/xp/"+s.id
	if g.flag(receipt):return ""
	g.set_flag(receipt)
	var total=0
	for kind in g.active_module().encounters[s.battle].monsters:
		var foe=g.foe_data(kind).duplicate();foe.kind=kind
		total+=int(g.rules().get("foe_xp",{}).get(kind,g.Progress.foe(foe)))
	total=floori(total*float(g.rules().get("monster_percent",100))/100.0)
	var party=g.adventure_members().filter(func(h):return not h.get("dead",false))
	var share=floori(total*.25/maxi(1,party.size()))
	for h in party:
		g.Progress.award(g,h,share);g.Records.add(h,"story_xp",share)
	return "Passage earned • %d XP per surviving hero (one quarter of the encounter's base combat XP, shared)."%share

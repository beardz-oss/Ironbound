extends Node
# Root singleton, created lazily. Campaign owns all serialized state.
const STATS={"STR":0,"DEX":1,"CON":2,"INT":3,"WIS":4,"CHA":5,"STRENGTH":0,"DEXTERITY":1,"CONSTITUTION":2,"INTELLIGENCE":3,"WISDOM":4,"CHARISMA":5}

static func get_board(g):
	var tree=g.get_tree()
	var board=tree.root.get_node_or_null("DialogueBlackboard")
	if not board:
		board=load("res://dialogue_blackboard.gd").new()
		board.name="DialogueBlackboard"
		tree.root.add_child(board)
	return board

static func data(g):
	if not g.campaign.has("dialogue_world"):
		g.campaign.dialogue_world={"reputation":10,"minutes":0,"npcs":{}}
	return g.campaign.dialogue_world

static func npc(g,id):
	var world=data(g)
	if not world.npcs.has(id):
		world.npcs[id]={"times_talked_to":0,"variance":g.rng.randi_range(-2,2),"state":"NEUTRAL","charm_until":0,"history":[]}
	return world.npcs[id]

static func charmed(g,id):
	var n=npc(g,id)
	return n.state=="CHARMED" and n.charm_until>data(g).minutes

static func reaction(g,id,h):
	return clampi(10+g.mod(h.stats[5])+floori((data(g).reputation-10)/2.0)+int(npc(g,id).variance),1,20)

static func tier(score):
	return "friendly" if score>=15 else ("hostile" if score<=7 else "neutral")

static func has_item(g,item,quantity):
	var count=0
	for h in g.adventure_members():count+=h.pack.count(item)
	return count>=quantity

static func passes(g,resource,h,conditions):
	for c in conditions:
		if not condition(g,resource,h,c):return false
	return true

static func condition(g,r,h,c):
	if not c is Dictionary:return false
	var args=c.get("args",[])
	match c.get("op",""):
		"always":return true
		"world_gate":return g.Modules.allowed(g,args[0])
		"has_flag":return g.campaign.flags.get(args[0],false)==args[1]
		"not":return not condition(g,r,h,args[0])
		"any":return args.any(func(x):return condition(g,r,h,x))
		"all":return passes(g,r,h,args)
		"times_talked_to":
			var count=npc(g,r.npc_id).times_talked_to
			return count==int(args[1]) if args[0]=="==" else count>int(args[1])
		"speaker_stat_gte":return STATS.has(str(args[0]).to_upper()) and int(g.Wild.stat(h,STATS[str(args[0]).to_upper()]))>=int(args[1])
		"nature":return g.Trail.suits(h,args[0])
		"speaker_class":return h["class"]==args[0]
		"speaker_race":return h.race==args[0]
		"speaker_alignment":return h.get("alignment","")==args[0]
		"has_item":return has_item(g,args[0],int(args[1]))
		"is_charmed":return charmed(g,r.npc_id)
		"reaction_tier":return tier(reaction(g,r.npc_id,h))==args[0]
		"resentful":return npc(g,r.npc_id).get("resentful",false)
		"social_check":return int(h.stats[5])+clampi(reaction(g,r.npc_id,h)-10,-4,4)>=int(args[0])
		"reputation_gte":return data(g).reputation>=int(args[0])
		"choice":return g.choice_available(args[0])
		"event_ready":
			var e=args[0]
			return not g.flag(e.key) and (e.req=="" or g.flag(e.req))
		"scene_spell":return g.SpellsInScene.allowed(g,args[0]) and g.Field.can(g,h,args[1])
		"charm_spell":
			return not r.charm_immune and not charmed(g,r.npc_id) and (r.humanoid or args[0]=="Charm Monster") and g.Field.can(g,h,args[0]) and not npc(g,r.npc_id).get("cast_this_visit",false)
	return false

static func advance(g,minutes):
	if g.campaign.is_empty():return
	var world=data(g)
	world.minutes+=minutes
	preload("res://ravenloft_finale.gd").tick(g,minutes)
	for hero in g.adventure_members():
		if hero.get("surge_return",0)>0:hero.surge_return=maxi(0,hero.surge_return-minutes*10)
	g.Wild.advance(g,minutes)
	g.Durations.travel(g,minutes)
	for id in world.npcs:
		var n=world.npcs[id]
		if n.state!="CHARMED" or n.charm_until>world.minutes:continue
		n.state="HOSTILE" if n.get("resent_charm",false) and n.get("combat","")!="" else n.get("previous_state","NEUTRAL")
		if n.state=="CHARMED":n.state="NEUTRAL"
		n.resentful=n.get("resent_charm",false)
		g.note(id.get_slice(":",1).capitalize()+" is no longer charmed.")
		if n.resentful:world.reputation=maxi(1,world.reputation-1)

static func charm(g,r,h,spell):
	if not condition(g,r,h,{"op":"charm_spell","args":[spell]}):return "That spell is no longer available."
	var level=g.Magic.options(g,h,spell,true)[0]
	g.Magic.pay(h,spell,level)
	g.Records.cast(h,level,true)
	var n=npc(g,r.npc_id)
	n.cast_this_visit=true
	var first=g.rng.randi_range(1,20)
	var second=g.rng.randi_range(1,20) if n.state=="HOSTILE" else first
	var die=maxi(first,second)
	var dc=8+g.Progress.pb(h.level)+g.Magic.modifier(g,h,spell)
	var result="%s casts %s. Wisdom save [%d] %+d = %d vs DC %d."%[h.name,spell,die,r.wisdom_save,die+r.wisdom_save,dc]
	await preload("res://adventure_roll.gd").wait_overlay(g,{"hero":r.display_name,"skill":"Wisdom save against "+spell,"die":die,"first":first,"second":second,"mode":1 if n.state=="HOSTILE" else 0,"bonus":r.wisdom_save,"dc":dc,"passed":die+r.wisdom_save>=dc,"message":"The target resists the spell." if die+r.wisdom_save>=dc else "The spell takes hold. The target will be charmed."})
	if die+r.wisdom_save<dc:
		n.previous_state=n.state
		n.state="CHARMED"
		n.charm_until=data(g).minutes+60
		n.resent_charm=r.resent_charm
		n.combat=r.combat_encounter
		result+=" The spell takes hold."
	else:result+=" The spell is resisted."
	g.note(result)
	return result

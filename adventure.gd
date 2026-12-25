extends RefCounted
# Per-module behaviour. No world state lives on a driver. New JSON packages
# use these implementations, scripted adventures may override individual hooks.
func install(_g,_m):pass
func start(g):
	var line=g.active_module().get("intro","")
	if line!="":g.note(line)
func render(g):
	preload("res://travel_board.gd").render(g)
func roads(g):
	var destinations=[]
	if g.DM.locked(g):return destinations
	for dest in g.current_node().roads:
		var edge=g.current_node().get("conditions",{}).get(dest,{})
		if g.Modules.allowed(g,edge):destinations.append(dest)
	return destinations
func depart(g,dest):
	if dest not in roads(g):return false
	var node=g.current_node()
	var minutes=int(node.get("minutes",{}).get(dest,5))
	preload("res://dialogue_blackboard.gd").advance(g,minutes)
	g.campaign.travel_minutes=int(g.campaign.get("travel_minutes",0))+minutes
	return true
func arrival(g):
	var node=g.current_node()
	var key=node.get("ambush","")
	if key=="" or g.flag(key+"_clear") or not g.Modules.allowed(g,node.get("trigger",{})):return false
	g.reset_ui()
	g.DM.erupt(g,key,g.active_module().encounters[key].get("intro","Weapons drawn, your enemies close in."))
	return true
func monster(_g,_key,_data):pass
func attack(_g,_actor,bonus,damage,_preview=false):return [bonus,damage]
func regen(_g,_u,value):return value
func victory(g,key):
	var e=g.encounter_rules()
	var msg=e.get("after","")
	if e.has("effect"):msg+=g.Modules.apply(g,e.effect)
	g.Friends.sync(g)
	return msg
func aftermath(_g,_key,text):return text
func tasks(_g,_out):pass
func companions(_g,_room):return []
func town(g):
	return g.campaign.location in g.rules().get("towns",[]) or g.current_node().get("town",false)
func terrain(g):
	return g.current_node().get("biome","forest")

func choice(_g,_c):return false
func check_bonus(_g,_c):return 0
func check_result(_g,_ok):pass
func battle_destination(g,room):
	return g.active_module().encounters[room].get("return",g.campaign.location)

func initiative(_g,_u):pass
func surprise(g,u):
	var spec=g.encounter_rules()
	return spec.get("surprise",false) or (spec.has("alert_bonus") and g.skill_modifier(u,"Perception")<spec.alert_bonus)
func deed(_g,e):return e.key

extends RefCounted
const Refuges=preload("res://rest_opportunities.gd")
# 0 unsafe, 1 one hour, 2 overnight. Sheltered niches are game rulings.
const SHORT=["7","8","9","12","17","19","23","24","33","K4","K50","Q7","Q10","Q26","Q40","S4","S9","S20","T4","T5","V4","W3","X3","X20","X30","Z4"]
static func tier(g,id=""):
	var designated=Refuges.tier(g,id)
	if designated>=0:return designated
	var a=g.campaign.location
	var m=g.campaign.module
	if g.world_mode():
		var place=g.current_node()
		if place.get("safe",false):return 2
		if place.get("safe_flag","")!="" and g.flag(place.safe_flag):return 1
		return int(place.get("rest",0))
	if m!="strahd":
		var key=a if id=="" else id
		var place=g.active_module().locations.get(key,{})
		if place.get("safe",false):return 2
		if place.has("safe_flag") and g.flag(place.safe_flag):return 1
		if m=="welton" and key in ["owlbear_after","after_pack","after_flame","caverns","drawings"] and (key=="owlbear_after" or g.flag("pack_clear") or g.flag("flame_clear")):return 1
		return 0
	if not g.Routes.active(g):
		if a=="mountain" and g.flag("mage_0"):return 2
		if g.current_node().get("safe",false):return 2
		if a=="berez":return 0
		if a=="river" and g.flag("bridge"):return 1
		return 0
	if id=="":id=g.Routes.current(g)
	if a in g.Routes.Depths.SITES:
		if g.flag("boss_"+a+"_clear"):return 1
		return 1 if id==g.Routes.prefix(g,a)+"1" else 0
	if a=="house":
		if g.flag("cult"):return 0
		if id=="33" and not g.flag("room_33_clear"):return 0
		if id=="3":return 0
	if g.active_module().encounters.has("room_"+id) and not g.flag("room_"+id+"_clear"):return 0
	if id=="S3":return 2
	if id=="V7" and g.flag("towerdoor"):return 2
	if id in ["W1","W17","W19"] and g.flag("vats"):return 2
	if id in ["Q26","Q29"] and g.flag("beacon"):return 2
	if id in ["O1","O3","O4"] and g.flag("orphans"):return 1
	if id in ["Y1","Y2","Y3"] and g.flag("ritual"):return 1
	if id=="K50" and g.campaign.get("night",false):return 0
	for e in g.current_node().events:
		if e.room==id and g.flag(e.key):
			for act in e.acts:
				if act[2]!="" and g.flag(act[2]+"_clear"):return 1
	if id in SHORT or g.flag("room_"+id+"_clear") or g.flag("quiet_"+id):return 1
	return 0

static func badge(n):
	return ["","SAFE • Short rest","SAFE • Short & long rest"][n]

static func reason(g):
	if Refuges.pending(g):return "Resolve the current encounter before resting."
	var details=Refuges.description(g)
	if details!="":return details
	if g.active_module().get("driver")=="valley":
		if g.campaign.location=="house" and g.flag("cult"):return "The house is collapsing. Get outside!"
		if g.campaign.location=="berez":return "Insect swarms interrupt rest in the open marsh."
	return "Find shelter or clear the danger before resting."

static func pin(g,map):
	var n=tier(g)
	if n:map.pin([badge(n),"item",22,87,[]],options.bind(g))

static func options(g):
	var n=tier(g)
	if not n:return
	var panel=g.Scenes.sheet(g,"Safe shelter")
	g.adventure_choice(panel,"Short Rest  •  Spend Hit Dice",start.bind(g,false))
	if n==2:g.adventure_choice(panel,"Long Rest  •  Arrange shelter",start.bind(g,true))

static func start(g,overnight):
	g.Scenes.close(g)
	if overnight:g.DM.lodging(g)
	else:g.short_rest()

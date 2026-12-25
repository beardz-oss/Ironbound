extends RefCounted
# Authored shelter rulings for Ironbound's mapped rooms, not guaranteed rests
# prescribed by the source books. One overnight refuge use per dungeon/save.
const SKT={
"dripping_caves_area_4b":["dripping_caves",2,["cave_guard_clear"],[],"The ledge above the stream has room for dry blankets. With the entrance guards defeated, a sentry can watch the narrow approach. One long rest is possible here; the captives still need your help."],
"dripping_caves_area_1b":["dripping_caves",1,["cave_path"],[],"The side fissure screens you from the cavern. Once you have found a route past the entrance, you can bind wounds here for an hour under watch."],
"dripping_caves_4":["dripping_caves",1,["prisoners_free"],[],"The freed villagers help keep watch while you tend wounds before the escort home."],
"nightstone_rescue_4":["nightstone_rescue",2,["night_rescue_maps"],[],"A screened hearth, dry roof and secured watch position shelter one overnight camp on this rescue route."],
"nightstone_rescue_9":["nightstone_rescue",1,["night_rescue_freed"],[],"With Lysa free, the secured room offers time to dress wounds before the return journey."],
"eye_of_the_all_father_area_10":["eye_of_the_all_father",2,["harshnag"],["oracle_answer","temple_escape"],"Harshnag helps screen the old sleeping gallery from the mountain wind. The stone bunks offer one night of shelter before the return-to-the-oracle crisis."],
"eye_of_the_all_father_area_2a":["eye_of_the_all_father",1,["harshnag"],["oracle_answer","temple_escape"],"An old watch room offers a brief windbreak while Harshnag watches the passage."],
"eye_of_the_all_father_area_7b":["eye_of_the_all_father",1,["harshnag"],["oracle_answer","temple_escape"],"Behind the kitchen's stone fittings, you can stop for an hour out of the draft."],
"grudd_haug_area_11":["grudd_haug",2,["rescued_grudd_haug","wing_grudd_haug_8_resolved"],[],"The rescued captives point out a concealed dry shelf beside the river. With the gong watch neutralized, the river masks one overnight camp; the rest of the den remains occupied."],
"grudd_haug_area_6":["grudd_haug",1,["rescued_grudd_haug"],[],"The captives show you a screened corner of the larder for a short pause. This is not safe for a full night."],
"grudd_haug_area_10":["grudd_haug",1,["wing_grudd_haug_10_resolved"],[],"The sleeping cave's immediate threat is resolved. A lookout buys you an hour to recover."],
"deadstone_cleft_area_6":["deadstone_cleft",1,["wing_deadstone_cleft_4_resolved"],[],"A rock screen below the handler's shelter conceals a brief stop. A lookout must watch the ledge; this is no place to sleep overnight."],
"deadstone_cleft_area_8":["deadstone_cleft",2,["wing_deadstone_cleft_4_resolved"],[],"The carvings screen a dry alcove behind the studio. With the nearby mud-pool threat resolved, a watched approach allows one concealed overnight camp."],
"deadstone_cleft_area_10":["deadstone_cleft",1,["wing_deadstone_cleft_4_resolved"],[],"A dry shelf beside the mushroom beds lets the company tend wounds under watch."],
"svardborg_area_3b":["svardborg",2,["wing_svardborg_3b_resolved"],[],"The freed shipwrights screen a corner with sailcloth and help keep its hearth warm. Resolving the overseer's threat has bought one night of shelter, not control of the whole settlement."],
"svardborg_area_2b":["svardborg",1,["wing_svardborg_3b_resolved"],[],"The workers show you an unused loft screened from the wind. A short rest is possible while a lookout watches the lodge."],
"svardborg_area_3a":["svardborg",1,["wing_svardborg_3b_resolved"],[],"Behind the unfinished hulls you have room to bind wounds before moving on."],
"ironslag_area_32":["ironslag",2,["wing_ironslag_20_resolved"],[],"Freed workers show you a cool alcove screened by crates. With their overseer removed, they can disguise your absence for one overnight rest. The forge beyond still belongs to the giants."],
"ironslag_area_5a":["ironslag",1,["wing_ironslag_8_resolved"],[],"The false hosts have been dealt with. A hearth and a watched door allow a short pause here."],
"ironslag_area_13":["ironslag",1,["wing_ironslag_20_resolved"],[],"The workers bar the office door while you tend wounds. Do not mistake the pause for an empty fortress."],
"lyn_armaal_area_12":["lyn_armaal",2,["wing_lyn_armaal_8_resolved"],[],"Those you freed know a disused servants' room. They hide your bedrolls behind a screen and help keep watch for one night; the countess's household remains dangerous."],
"lyn_armaal_area_3":["lyn_armaal",1,["wing_lyn_armaal_8_resolved"],[],"Your rescued guides can screen a brief stop in the guest room, but remaining here overnight would draw attention."],
"lyn_armaal_area_15":["lyn_armaal",1,["wing_lyn_armaal_8_resolved"],[],"The stores offer a concealed corner for an hour of recovery under watch."],
"maelstrom_area_3":["maelstrom",2,["serissa_trust"],[],"With Serissa's trust, the small guest quarters are offered to your company for one night. These are beds under royal protection, not an invitation to wander private chambers."],
"maelstrom_1":["maelstrom",1,["serissa_trust"],[],"The court permits a quiet hour in the guest gallery."],
"maelstrom_area_13":["maelstrom",1,["serissa_trust"],[],"A guarded guest study offers a peaceful place to recover for an hour."],
"greenward_spring_3":["greenward_spring",2,["cleared_greenward_spring"],[],"With the spring's quarrel resolved, the woodcutters welcome you to a screened fire and offer to share the watch for one night."],
"frostlamp_cache_0":["frostlamp_cache",2,["cleared_frostlamp_cache"],[],"The rescued survivors make space beneath the shelter's chimney. With the lower refuge's danger resolved, there is warmth enough for one shared overnight camp."],
"riverwatch_cellar_3":["riverwatch_cellar",1,["north_clue_riverledger2"],[],"The shuttered signal room is above the waterline. Keeping the light covered and a sentry at the stair allows a brief recovery stop."],
"ember_relay_1":["ember_relay",1,["north_clue_emberrelay0"],[],"Behind the sending room's heavy door you can stop for an hour. The captive engineer's danger makes an overnight delay unwise."],
"moonlit_kennel_2":["moonlit_kennel",1,["north_clue_huntsman1"],[],"The groom shows you how to hide behind the feed chute. A quiet hour is possible, but the haunting makes overnight sleep unsafe."],
"stormglass_observatory_1":["stormglass_observatory",1,["cleared_stormglass_observatory"],[],"With the dangerous circuit stabilized, the sheltered map chamber permits an hour to recover."]
}
const BAROVIA={
"house/19":["house",2,[],["cult"],"The spare bedroom's door closes and the windows shelter you from the mist. Before the house awakens against you, this room offers one guarded night. It grants no protection during the escape."],
"temple/X20":["temple",2,["room_X5_clear"],[],"With the great-hall threat defeated, the enclosed architect's room can be barricaded. Bedding must be kept close to a screened fire: one night of shelter is possible in this bitterly cold temple."],
"pass/T4":["pass",2,["flame"],[],"The stone tower screens the mountain wind. With the gate's immediate danger resolved, a watched doorway and a small fire allow one overnight rest."],
"mill/O3":["mill",2,["orphans","orphans0_clear"],[],"With the children rescued and the hags defeated, the enclosed bedroom offers one guarded overnight refuge."],
"den/Z4":["den",2,["prisoners0_clear"],[],"After breaking the pack's hold and freeing its prisoners, you can screen a dry corner above the spring for one night. The wilds outside remain dangerous."],
"tower/V7":["tower",2,["towerdoor"],[],"The upper chamber's walls and guarded access offer one overnight refuge on this expedition."],
"wines/W17":["wines",2,["vats"],[],"The rescued winery's household offers its bedroom for the expedition's overnight recovery."],
"wines/W1":["wines",2,["vats"],[],"The winery's guarded shelter shares the same one-night refuge allowance as its bedrooms."],
"wines/W19":["wines",2,["vats"],[],"The household's sleeping quarters share the same one-night refuge allowance as the master bedroom."],
"manor/Q26":["manor",2,["beacon"],[],"With the beacon restored, the guest room offers a quiet overnight refuge."],
"manor/Q29":["manor",2,["beacon"],[],"The guest rooms share one overnight refuge allowance for this expedition."]
}
static func map_view(g):
	for name_ in ["BaroviaOverworld","FrontierOverworld"]:
		var view=g.root.find_child(name_,true,false)
		if view!=null and not view.is_queued_for_deletion():return view
	return null
static func overworld(g):
	return g.campaign.get("module","") in ["strahd","stormking"] and (g.campaign.get("location","")=="wilds" or map_view(g)!=null)
static func map_terrain(g):
	var w=load("res://campaigns/stormking/world.gd") if g.campaign.module=="stormking" else load("res://overworld/world.gd")
	var state=w.ensure(g)
	return w.terrain(w.cell(state.pos))
static func pending(g):
	if g.DM.locked(g):return true
	for key in ["north_entry","north_cinema","north_roll","room_arrival"]:
		if g.campaign.has(key):return true
	for key in ["overworld","north"]:
		if not g.campaign.get(key,{}).get("pending",{}).is_empty():return true
	return false
static func row(g,id=""):
	if g.Delve.active(g) or overworld(g):return []
	if g.campaign.module=="stormking":return SKT.get(g.campaign.location if id=="" else id,[])
	if g.campaign.module=="strahd" and g.Routes.active(g):return BAROVIA.get(g.campaign.location+"/"+(g.Routes.current(g) if id=="" else id),[])
	return []
static func corridor(g):
	var c=g.campaign.get("crawl",{})
	if not c.get("hall",false):return false
	var here=g.Routes.current(g) if g.campaign.module=="strahd" and g.Routes.active(g) else g.campaign.location
	return c.get("room","")==here
static func available(g,r):
	return r[2].all(func(f):return g.flag(f)) and r[3].all(func(f):return not g.flag(f))
static func receipt(g,r):return "refuge_used/"+g.campaign.module+"/"+r[0]
static func tier(g,id=""):
	var r=row(g,id)
	if r.is_empty():return -1
	if not available(g,r):return 0
	return 1 if r[1]==2 and g.flag(receipt(g,r)) else int(r[1])
static func description(g,id=""):
	var r=row(g,id)
	if r.is_empty():return ""
	if not available(g,r):return "POTENTIAL REFUGE • "+r[4]+"\nUnavailable: secure the named threat or obtain your hosts' protection first."
	return r[4]+("\nLONG REST USED • Short rests remain available; this dungeon's overnight refuge has been spent." if r[1]==2 and g.flag(receipt(g,r)) else "\nONE LONG REST REMAINS • Short rests also available." if r[1]==2 else "\nSHORT REST • Spend Hit Dice; no overnight shelter.")
static func consume(g):
	var r=row(g)
	if not r.is_empty() and r[1]==2:g.set_flag(receipt(g,r))
static func stop_map(g):
	var v=map_view(g)
	if v!=null:
		v.stop_travel(false);v.route.clear()
		v.token_from=v.World.point(v.World.cell(v.World.state(g).pos));v.token_to=v.token_from
		v.World.state(g).active=true
		g.campaign.location="wilds";g.campaign.erase("inside");g.campaign.erase("crawl")
		g.checkpoint()
static func begin(g):
	if pending(g) or not g.party_conscious():return
	stop_map(g)
	g.DM.lodging(g)

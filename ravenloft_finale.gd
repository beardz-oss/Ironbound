extends RefCounted
# Ironbound's deliberately heightened finale; not a claim of a printed stat block.
const HUNT=180
static func active(g):return g.campaign.get("module","")=="strahd"
static func install(m):
	m.encounters.final0.monsters=["Strahd von Zarovich","Vampire Spawn","Vampire Spawn","Vampire Spawn","Vampire Spawn","Vampire Spawn"]
	m.encounters.final0.merge({"reinforce_from":4,"reinforce_round":3,"size":[22,18],"intro":"The Count's three vampire attendants close ranks. Two more spawn are climbing toward the chamber; they arrive in round 3. His legendary assaults strike between your turns. Recommended level: 10–12."},true)
	m.encounters.crypt_guard={"name":"The Last Vigil","monsters":["Vampire Spawn","Vampire Spawn","Wight","Wight"],"size":[18,16],"biome":"crypt","return":"castle","goal":"Break the coffin guard before the Count recovers.","intro":"Two vampire spawn rise beside the coffin. Armored dead block the final approach. The pursuit clock continues during this battle."}
	var garrisons={
		"heart0":["Animated Armor","Animated Armor","Vampire Spawn","Vampire Spawn"],
		"rahadin0":["Rahadin","Vampire Spawn","Vampire Spawn","Barovian Witch"],
		"hunt_castle":["Vampire Spawn","Vampire Spawn","Dire Wolf"],
		"room_K15":["Shadow","Shadow","Vampire Spawn","Wight"],
		"room_K65":["Ghast","Ghast","Wight"],
		"room_K76":["Vampire Spawn","Vampire Spawn","Strahd Zombie","Strahd Zombie"],
		"room_K84":["Vampire Spawn","Vampire Spawn","Wight","Wight"],
		"room_K87":["Vampire Spawn","Vampire Spawn","Wight"]}
	for key in garrisons:
		if m.encounters.has(key):m.encounters[key].monsters=garrisons[key]
	var patrol=m.patrols.castle
	patrol.stop=["coffin"]
	patrol.first=[12,20];patrol.interval=[18,28]
	patrol.groups[0].monsters=["Vampire Spawn","Vampire Spawn","Wight","Wight"]
	patrol.groups[1].monsters=["Revenant","Wight","Wight","Ghast"]
	patrol.groups[2].monsters=["Vampire Spawn","Vampire Spawn","Vampire Spawn"]
	preload("res://wander.gd").install(m)
static func configure(g,u):
	u.max_hp=320 if g.flag("heart") else 400
	u.hp=u.max_hp
	u.ac=17 if g.flag("relic0") else 19
	u.natural_ac=u.ac
	u.stats=[20,20,18,20,18,20]
	u.saves=[5,10,9,10,9,10]
	u.speed=40
	u.melee=["Grave Strike",2,8,10,6]
	u.ranged_attack=["Dark bolt",3,8,10,6,60,120]
	u.strikes=3
	u.regen_amount=20
	u.magic_resistance=true
	u.radiant_stops_regen=true
	u.legendary_round=-1
	u.legendary_left=2
static func ensure_hunt(g):
	if active(g) and g.flag("final") and not g.flag("coffin") and not g.campaign.has("coffin_clock"):
		g.campaign.coffin_clock=HUNT
static func tick(g,amount):
	if not active(g) or g.flag("coffin") or not g.flag("final"):return
	ensure_hunt(g)
	g.campaign.coffin_clock=maxi(0,int(g.campaign.coffin_clock)-int(amount))
	var label=g.root.find_child("CoffinClock",true,false)
	if label:label.text=status(g) if g.campaign.coffin_clock>0 else "THE COUNT RETURNS • Face him again at the foretold location."
	if g.campaign.coffin_clock>0:return
	for key in ["final","final_0","final0_clear","crypt_guard_clear"]:g.campaign.flags.erase(key)
	g.campaign.deeds.erase("final")
	g.campaign.erase("coffin_clock")
	g.note("THE COUNT RETURNS • You took too long. His coffin stands empty. Strahd has recovered; face him again in the room named by the prophecy. The castle's patrols continue.")
static func status(g):
	ensure_hunt(g)
	if not active(g) or not g.flag("final") or g.flag("coffin"):return ""
	return "COFFIN PURSUIT • %d beats remain • Movement costs 1; combat rounds cost 1; resting spends time. Reach K86 and defeat its guard before the Count returns. Reading and menus do not spend time."%g.campaign.coffin_clock
static func gate(g):
	ensure_hunt(g)
	if not g.flag("final") or g.flag("coffin"):return false
	if not g.flag("crypt_guard_clear"):
		g.DM.erupt(g,"crypt_guard","The last guardians surround the coffin. Defeat them before opening it. "+status(g))
		return false
	return true
static func legendary(g,outgoing,epoch):
	if not active(g) or not g.adventure_battle or not g.units[outgoing].hero:return
	for i in g.units.size():
		var u=g.units[i]
		if u.get("kind","")!="Strahd von Zarovich" or u.hp<=0 or not g.present(i):continue
		if u.get("incapacitated",false) or u.has("compulsion") or g.ControlMagic.helpless(u):return
		if u.get("legendary_round",-1)!=g.round_no:u.legendary_round=g.round_no;u.legendary_left=2
		if u.get("legendary_left",0)<=0:return
		var targets=[]
		for j in g.units.size():
			var t=g.units[j]
			if t.hero and t.hp>0 and g.present(j) and not g.Stealth.unseen(g,j,i) and g.distance_ft(u.pos,t.pos)<=60 and g.visible_between(u.pos,t.pos):targets.append(j)
		if targets.is_empty():return
		targets.sort_custom(func(a,b):return g.units[a].hp<g.units[b].hp)
		u.legendary_left-=1
		g.combat_note("STRAHD • Legendary assault • %d remaining this round"%u.legendary_left,"status")
		var ranged=u.ranged
		u.ranged=true
		await g.resolve_attack(i,targets[0],false,epoch,{"name":"Dark bolt","dice":2,"sides":8,"bonus":10,"damage":6,"normal":60,"long":60,"element":"necrotic"})
		if g.generation==epoch:u.ranged=ranged
		return

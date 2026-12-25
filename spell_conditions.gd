extends RefCounted

# Short-lived conditions are keyed by their source. One caster losing
# concentration must never wake another caster's targets.
const HOLDS=["Hold Person","Hold Monster"]
const SLEEP="Sleep"
const PATTERN="Hypnotic Pattern"
const ABILITIES=["Strength","Dexterity","Constitution","Intelligence","Wisdom","Charisma"]
const COMMANDS=["Approach","Drop","Flee","Grovel","Halt"]

# Campaign records may omit immunities. Prefer a selected stat block, then
# use relevant conditions from the bundled 2024 SRD and campaign variants.
const IMMUNITIES={
	"Air Elemental":"exhaustion paralyzed prone restrained unconscious",
	"Animated Armor":"charmed deafened exhaustion frightened paralyzed",
	"Animated Broom":"charmed exhaustion paralyzed",
	"Animated Flying Sword":"charmed deafened exhaustion frightened paralyzed",
	"Animated Rug of Smothering":"charmed deafened exhaustion frightened paralyzed",
	"Archmage":"charmed",
	"Balor":"charmed frightened",
	"Banshee":"charmed exhaustion paralyzed prone",
	"Bearded Devil":"frightened",
	"Black Pudding":"charmed deafened exhaustion frightened prone restrained",
	"Clay Golem":"charmed exhaustion frightened paralyzed",
	"Dust Mephit":"exhaustion",
	"Earth Elemental":"exhaustion paralyzed unconscious",
	"Fire Elemental":"exhaustion paralyzed prone restrained unconscious",
	"Flameskull":"charmed exhaustion paralyzed prone",
	"Flesh Golem":"charmed exhaustion frightened paralyzed",
	"Flying Sword":"charmed exhaustion paralyzed",
	"Gargoyle":"exhaustion",
	"Gelatinous Cube":"blinded charmed deafened exhaustion frightened prone",
	"Ghast":"charmed exhaustion",
	"Ghost":"charmed exhaustion frightened paralyzed prone restrained",
	"Ghoul":"charmed exhaustion",
	"Guardian Naga":"charmed paralyzed restrained",
	"Homunculus":"charmed",
	"Ice Mephit":"exhaustion",
	"Invisible Stalker":"exhaustion paralyzed prone restrained unconscious",
	"Iron Golem":"charmed exhaustion frightened paralyzed",
	"Kraken":"frightened paralyzed restrained",
	"Lemure":"charmed frightened",
	"Lich":"charmed exhaustion frightened paralyzed",
	"Magma Mephit":"exhaustion",
	"Mimic":"prone",
	"Minotaur Skeleton":"exhaustion",
	"Mummy":"charmed exhaustion frightened paralyzed",
	"Mummy Lord":"charmed exhaustion frightened paralyzed",
	"Nalfeshnee":"frightened",
	"Ochre Jelly":"charmed deafened exhaustion frightened prone restrained",
	"Ogre Zombie":"exhaustion",
	"Revenant":"charmed exhaustion paralyzed",
	"Scarecrow":"charmed exhaustion paralyzed",
	"Shadow":"exhaustion frightened paralyzed prone restrained unconscious",
	"Shambling Mound":"deafened exhaustion",
	"Shield Guardian":"charmed exhaustion frightened paralyzed",
	"Skeleton":"exhaustion",
	"Solar":"charmed exhaustion frightened",
	"Specter":"charmed exhaustion paralyzed prone restrained unconscious",
	"Sphinx of Lore":"charmed frightened",
	"Sphinx of Valor":"charmed frightened",
	"Spirit Naga":"charmed",
	"Steam Mephit":"exhaustion",
	"Stone Golem":"charmed exhaustion frightened paralyzed",
	"Strahd Zombie":"exhaustion",
	"Swarm of Crawling Claws":"charmed exhaustion frightened paralyzed prone restrained",
	"Tarrasque":"charmed deafened frightened paralyzed",
	"Unicorn":"charmed paralyzed",
	"Warhorse Skeleton":"exhaustion",
	"Water Elemental":"exhaustion paralyzed prone restrained unconscious",
	"Wight":"exhaustion",
	"Will-o'-Wisp":"exhaustion paralyzed prone restrained unconscious",
	"Wraith":"charmed exhaustion paralyzed prone restrained unconscious",
	"Xorn":"paralyzed",
	"Zombie":"exhaustion"
}

static func immunities(t):
	return str(t.get("condition_immunities",IMMUNITIES.get(t.get("kind",""),""))).to_lower()

static func type_of(t):
	if t.get("hero",false):return "humanoid"
	var category=str(t.get("creature_type",""))
	if category=="" or category.ends_with(" Barovia") or category=="Barovia":
		category=preload("res://creature_cards.gd").creature_type(t,t.get("kind",""))
	return category.to_lower().split(" (")[0]

static func immune(t,n):
	var list=immunities(t)
	var race=t.get("race","").to_lower()
	var name=t.get("kind","").to_lower()
	var traits=str(t.get("traits","")).to_lower()
	if n in HOLDS:return "paralyzed" in list or "paralysed" in list
	if n==PATTERN:return "charmed" in list or t.get("charm_immune",false)
	if n==SLEEP:
		if "exhaustion" in list or "unconscious" in list or t.get("sleepless",false):return true
		if t.get("hero",false):
			if preload("res://species_core.gd").condition_immune(t,"sleep") or preload("res://extended_species.gd").immune(t,"sleep"):return true
		elif "elf" in race or "elven" in race or "elf" in name or "drow" in name or "rahadin" in name or "trance" in traits:return true
		if not t.has("condition_immunities") and ("skeleton" in name or "zombie" in name or "golem" in name):return true
		return false
	return false

static func sight(g,i,j):
	var h=g.units[i]
	var t=g.units[j]
	if i==j:return true
	if g.Stealth.sense(g,i,j)=="Blindsight":return true
	if g.Charms.blind(h):return false
	if g.Stealth.unseen(g,j,i):return false
	for a in g.footprint_cells(i,h.pos):
		for b in g.footprint_cells(j,t.pos):
			if g.visible_between(a,b) and (not g.fog_between(a,b) or g.Stealth.sense(g,i,j)=="Blindsight"):return true
	return false

static func save(g,j,dc,spell,dis=false,trace=null):
	var t=g.units[j]
	if immune(t,spell):
		g.combat_note(t.name+" • Immune to "+spell+".","status")
		return true
	var adv=g.NewPaths.save_adv(t,spell) or t.get("magic_resistance",false) or g.SpeciesCore.save_advantage(t,4,{"magical":true,"condition":"charmed" if spell==PATTERN else ""})
	adv=adv or g.ExtendedSpecies.save_advantage(t,4,{"magical":true,"condition":"charmed" if spell==PATTERN else ""})
	var forced=g.NewPaths.portent(g,j)
	var balanced=g.NewPaths.balance(g,j,adv or t.has("zealous_by"),dis)
	adv=balanced[0] and forced<0;dis=balanced[1] and forced<0
	var die=forced if forced>=0 else g.lucky_d20(j)
	if dis!=adv:
		var other=g.lucky_d20(j)
		if trace!=null:
			trace.merge({"first":die,"second":other,"mode":1 if adv else -1})
			die=maxi(die,other) if adv else mini(die,other)
		else:die=g.adjust(t,"WIS • advantage" if adv else "WIS • disadvantage",die,maxi(die,other) if adv else mini(die,other))
	var b=g.saving_bonus(j,4)
	die=g.NewPaths.fanatical(g,t,die,b,dc)
	if trace!=null:trace.merge({"die":die,"bonus":b})
	else:g.combat_note("%s • %s • WIS d20 %d %+d = %d vs DC %d • %s"%[t.name,spell,die,b,die+b,dc,"saved" if die+b>=dc else "failed"],"roll")
	return die+b>=dc

static func visible_save(g,j,dc,spell,epoch,dis=false):
	var trace={}
	var passed=save(g,j,dc,spell,dis,trace)
	if trace.has("die"):await g.Aoe.reveal(g,j,4,dc,spell,epoch,trace,trace.die,trace.bonus,passed)
	return passed

static func state(t):
	if t.has("claw_lock"):return "Paralyzed"
	var result=""
	for c in t.get("enchantments",[]):
		if c.spell in HOLDS:return "Paralyzed"
		if c.spell=="Hideous Laughter" and result=="":result="Laughing"
		if c.get("asleep",false):result="Unconscious"
		elif c.spell==PATTERN and result!="Unconscious":result="Hypnotized"
		elif result=="":result="Drowsy"
	return result

static func helpless(t):
	return state(t) in ["Paralyzed","Unconscious"] or (t.get("hero",false) and t.hp==0)

static func locked(t):
	return state(t) in ["Paralyzed","Unconscious","Hypnotized"]

static func refresh(t):
	if t.has("claw_lock") or t.get("enchantments",[]):
		if not t.has("prior_reaction"):t.prior_reaction=t.reaction
		t.incapacitated=true
		t.reaction=false
		t.dodging=false
		if locked(t):t.remaining=0
	elif t.has("prior_reaction"):
		t.reaction=t.prior_reaction and t.hp>0 and not t.get("lethargy",false) and not t.get("spell_slow",false) and not t.get("banished",false)
		t.erase("prior_reaction")
		t.erase("incapacitated")
		t.erase("enchantments")

static func clear_owner(g,i):
	for t in g.units:
		if t.has("enchantments"):
			t.enchantments=t.enchantments.filter(func(c):return c.owner!=i)
			refresh(t)

static func finish_empty(g,i):
	var f=g.units[i].get("focus",{})
	if f.get("spell","") not in HOLDS+[SLEEP,PATTERN,"Hideous Laughter"]:return
	for t in g.units:
		if t.hp>0 and t.get("enchantments",[]).any(func(c):return c.owner==i):return
	g.Focus.end(g,i)

static func release(g,j,c):
	var t=g.units[j]
	if c not in t.get("enchantments",[]):return
	t.enchantments.erase(c)
	g.combat_note(t.name+" • "+c.spell+" ends.","status")
	refresh(t)
	finish_empty(g,c.owner)

static func wake(g,j):
	var t=g.units[j]
	for c in t.get("enchantments",[]).duplicate():
		if c.spell in [SLEEP,PATTERN] or t.hp<=0:release(g,j,c)

static func inflict(g,i,j,n,dc,level,epoch,dis=false):
	var t=g.units[j]
	if not t.has("enchantments"):t.enchantments=[]
	t.enchantments.append({"owner":i,"spell":n,"dc":dc,"level":level,"dis":dis,"stamp":g.turn_stamp})
	refresh(t)
	if t.has("focus"):g.Focus.end(g,j)
	if not t.get("incapacitated",false):return
	g.Feral.release(g,j)
	if g.Wild.active(t):g.Wild.leave(g,j,"incapacitated")
	g.combat_note(t.name+" • "+n+" • "+state(t),"status")
	if t.get("flying",false) and locked(t) and not t.get("hover",false):
		await g.knock_prone(j)
		if epoch!=g.generation:return
	if g.present(j):await g.flash(t.pos,"ability",state(t).to_upper(),epoch,.48)

static func end_turn(g,j,epoch):
	var t=g.units[j]
	for c in t.get("enchantments",[]).duplicate():
		if t.hp<=0 or c not in t.get("enchantments",[]):continue
		if c.spell==PATTERN or c.get("asleep",false) or c.stamp==g.turn_stamp:continue
		var free=await visible_save(g,j,c.dc,c.spell,epoch,c.dis)
		if epoch!=g.generation:return
		if free:
			release(g,j,c)
			await g.flash(t.pos,"ability","SAVE • FREE",epoch,.42)
		elif c.spell==SLEEP:
			c.asleep=true
			refresh(t)
			drop(g,j)
			t.prone="prone" not in immunities(t)
			g.combat_note(t.name+" falls asleep"+(" and drops prone." if t.prone else "."),"status")
			if t.get("flying",false) and not t.get("hover",false):await g.knock_prone(j)
			if epoch!=g.generation:return
			if state(t)=="Unconscious":await g.flash(t.pos,"ability","ASLEEP",epoch,.55)
		else:await g.flash(t.pos,"ability","LAUGHING" if c.spell=="Hideous Laughter" else "PARALYZED",epoch,.4)
		if epoch!=g.generation:return

static func shake_targets(g,i):
	var a=g.units[i]
	var out=[]
	if a.get("incapacitated",false) or a.hp<=0:return out
	for j in g.units.size():
		var t=g.units[j]
		if i==j or not g.present(j) or t.hero!=a.hero or t.hp<=0 or t.has("swallowed_by"):continue
		if g.unit_distance(i,j,a.pos,t.pos)>5 or not g.visible_between(a.pos,t.pos):continue
		if t.get("enchantments",[]).any(func(c):return c.spell in [SLEEP,PATTERN]):out.append(j)
	return out

static func shake(g,i,j):
	if g.finished or g.order[g.turn]!=i or j not in shake_targets(g,i):return
	if not g.Focus.spend(g.units[i],false):return
	g.spell_choice=""
	g.targeting=false
	g.combat_note(g.units[i].name+" spends an action waking "+g.units[j].name+".","status")
	wake(g,j)
	g.refresh_combat()

static func choose_wake(g):
	if g.busy or g.modal_pending:return
	var i=g.order[g.turn]
	var js=shake_targets(g,i)
	if not js:return
	g.MapTargets.single(g,"Shake awake • Action",func(j):return j in shake_targets(g,i),func(j):shake(g,i,j),5)

static func drop(g,j,only=""):
	var t=g.units[j]
	if g.Wild.active(t) or not t.has("equipment"):return
	for key in ["Main hand","Off hand"]:
		if only and key!=only:continue
		var item=t.equipment.get(key,"")
		if item in ["","Shield"]:continue
		if not only and not t.hero and not item.to_lower().contains("weapon"):
			var hand=false
			for term in ["blade","sword","spear","club","staff","dagger","bow","axe","hammer","scimitar","mace","rapier","flail","javelin","crossbow","trident","pike","whip","lance","glaive","halberd","sling"]:
				if term in item.to_lower():hand=true;break
			if not hand:continue
		if not g.ground_items.has(t.pos):g.ground_items[t.pos]=[]
		g.ground_items[t.pos].append(item)
		t.equipment[key]=""
		t.ranged=false
		g.combat_note(t.name+" drops "+item+".","status")
		t.dropped_weapon=item
	if t.hero:g.update_equipment_stats(j)

static func retrieve(g,i):
	var h=g.units[i]
	if h.other_spent or not h.has("dropped_weapon"):return
	var item=h.dropped_weapon
	if item not in g.ground_items.get(h.pos,[]):return
	if h.hero and not g.Carry.fits(g,h,item):
		g.combat_note(g.Carry.reason(g,h,item),"status")
		return
	g.ground_items[h.pos].erase(item)
	if not g.ground_items[h.pos]:g.ground_items.erase(h.pos)
	h.erase("dropped_weapon")
	h.other_spent=true
	if h.equipment["Main hand"]=="":h.equipment["Main hand"]=item
	else:h.pack.append(item)
	if h.hero:g.update_equipment_stats(i)
	else:h.ranged=bool(h.get("ranged_attack",[]) and item==h.ranged_attack[0]) or item=="Shortbow"
	g.combat_note(h.name+" retrieves "+item+".")

# A reaction move uses the creature's speed, independent of its last turn's
# movement pool. Run each step through ordinary hazards and opportunity attacks.
static func travel(g,i,j,mode,epoch):
	var t=g.units[j]
	var origin=g.units[i].pos
	var reaction=mode=="Dissonant Whispers"
	if reaction:
		if not t.reaction or t.get("incapacitated",false):return
		t.reaction=false
	var keep=t.remaining
	var base=g.Zones.base_speed(t)
	if t.get("restrained",false) or t.has("gripped_by") or t.get("adhered",false) or locked(t):return
	if reaction:t.remaining=g.Zones.speed_at(g,j,t.pos,base)
	elif mode in ["Flee","Fear"]:
		t.dash_count=t.get("dash_count",0)+1
		t.remaining+=g.effective_speed(j)
	var routes=g.paths(j,t.remaining,reaction or mode=="Fear")
	var best=[]
	var score=-INF
	for p in routes:
		var path=routes[p].path
		var distance=g.unit_distance(i,j,origin,p)
		var worth=float(distance*100-routes[p].cost)
		if mode=="Approach":
			worth=-distance*100-routes[p].cost
			if distance>=g.unit_distance(i,j,origin,t.pos):continue
		else:
			if distance<=g.unit_distance(i,j,origin,t.pos):continue
			if reaction or mode=="Fear":
				var risky=g.Hazards.dangerous(g,j,p,true)
				var before=t.pos
				for q in path:
					if g.Hazards.dangerous(g,j,q) or g.Zones.known_thorns(g,j,q) or (g.Zones.slowed(g,j,q) and not g.Zones.slowed(g,j,before)):risky=true
					if g.threats(j,before,q):worth-=50
					before=q
				if risky:continue
		if worth>score:score=worth;best=path
	if best:
		g.combat_note(t.name+" • "+mode+" • "+("reaction" if reaction else "movement"),"status")
		await g.move_route(j,best,epoch)
		if epoch!=g.generation:return
	if reaction:t.remaining=keep if t.hp>0 else 0

static func act(g,i,epoch):
	var t=g.units[i]
	var c=t.get("compulsion",{})
	t.erase("compulsion")
	if t.get("incapacitated",false):
		t.actions_left=0
		t.bonus_spent=true
		t.reaction=false
		# First-stage Sleep leaves speed intact. A drowsy foe holds its
		# position, unless it can walk safely out of a damaging aura.
		if state(t)=="Drowsy" and not t.hero and g.Zones.slowed(g,i,t.pos):
			var paths=g.paths(i,t.remaining)
			var route=[]
			for p in paths:
				if g.Zones.slowed(g,i,p) or (route and paths[p].path.size()>=route.size()):continue
				var safe=true
				var prev=t.pos
				for q in paths[p].path:
					if g.threats(i,prev,q) or g.Zones.known_thorns(g,i,q):safe=false;break
					prev=q
				if safe:route=paths[p].path
			if route:await g.move_route(i,route,epoch)
		return true
	if c:
		var cmd=c.word
		g.combat_note(t.name+" • Command • "+cmd,"status")
		await g.flash(t.pos,"ability",cmd.to_upper(),epoch,.48)
		if epoch!=g.generation:return true
		match cmd:
			"Grovel":
				if "prone" in immunities(t):g.combat_note(t.name+" • Immune to prone.")
				else:await g.knock_prone(i)
			"Drop":drop(g,i)
			"Flee","Approach":
				var a=g.units[c.owner]
				if cmd=="Approach" and g.unit_distance(c.owner,i,a.pos,t.pos)<=5:return true
				await travel(g,c.owner,i,cmd,epoch)
				if epoch!=g.generation or t.hp<=0:return true
				if cmd=="Approach" and g.unit_distance(c.owner,i,a.pos,t.pos)>5:return false
		return true
	if not t.hero:
		var targets=shake_targets(g,i)
		if targets and g.Focus.normal(t)>0:
			shake(g,i,targets[0])
			return true
	return false

static func check(g,j,ability,adv=false,forced_dis=false,trace=null):
	var unit=g.units[j]
	adv=adv or g.SpeciesCore.check_advantage(unit,ability,trace.get("context","") if trace is Dictionary else "")
	var dis=(ability==0 and unit.get("enfeebled",false)) or forced_dis or unit.has("fire_aversion") or g.Bestiary.poisoned(unit) or unit.get("heat_pain",false) or (unit.has("spell_fear") and g.Charms.visible(g,j,unit.spell_fear))
	for a in g.units:
		var f=a.get("focus",{})
		if f.get("spell","")=="Hex" and f.get("hex_target",-1)==j and f.get("ability",-1)==ability:dis=true
	var die=g.lucky_d20(j)
	if dis==adv:return die
	var b=g.lucky_d20(j)
	if trace!=null:
		trace.merge({"first":die,"second":b,"mode":-1 if dis else 1})
		return mini(b,die) if dis else maxi(b,die)
	return g.adjust(g.units[j],("Poisoned • " if g.Bestiary.poisoned(unit) else "Ability • ")+ABILITIES[ability]+" check • disadvantage" if dis else "Advantage",die,mini(b,die) if dis else maxi(b,die))

static func hex_damage(g,i,j,crit,pool=null):
	var f=g.units[i].get("focus",{})
	if f.get("spell","")!="Hex" or f.get("hex_target",-1)!=j:return 0
	var amount=g.Magic.dice(g,2 if crit else 1,6,pool)
	g.combat_note("Hex • +%d necrotic"%amount,"damage")
	return amount

static func transfer(g,h):
	var f=h.get("focus",{})
	return f.get("spell","")=="Hex" and f.has("hex_dropped") and f.hex_dropped<g.turn_stamp

static func fallen(g,j):
	for h in g.units:
		var f=h.get("focus",{})
		if f.get("spell","")=="Hex" and f.get("hex_target",-1)==j and not f.has("hex_dropped"):f.hex_dropped=g.turn_stamp

static func rows(g,j,rows):
	var t=g.units[j]
	for e in t.get("enchantments",[]):
		var desc="WIS save at turn end. Speed 0. Attacks have advantage and hits from within 5 ft are critical."
		if e.spell=="Hideous Laughter":desc="Prone, incapacitated and unable to stand. Repeat WIS at turn end and with advantage on damage."
		if e.spell==PATTERN:desc="Charmed, incapacitated and speed 0. Damage or shaking ends this."
		if e.spell==SLEEP:desc=("Unconscious and prone." if e.get("asleep",false) else "Incapacitated. Repeat WIS save at the end of the next turn or fall asleep.")+" Damage or shaking wakes this creature."
		rows.append(["Z" if e.spell==SLEEP else "◆",e.spell+" • "+state(t),desc,g.Effects.BAD])
	if t.has("compulsion"):rows.append(["!","Command",t.compulsion.word+" on the next turn.",g.Effects.BAD])
	for a in g.units:
		var f=a.get("focus",{})
		if f.get("hex_target",-1)==j:rows.append(["H","Hex",a.name+" deals +1d6 necrotic on each hit. Disadvantage on "+ABILITIES[f.ability]+" checks.",g.Effects.BAD])
	for n in ["Aid","Death Ward"]:
		if g.Durations.left(t,n)>0:
			var msg="+"+str(t.get("aid_hp",0))+" current and maximum HP" if n=="Aid" else "The first drop to 0 HP leaves 1 HP."
			rows.append(["+" if n=="Aid" else "W",n,msg+" • "+g.Durations.time(t,n)+" left",g.Effects.GOOD])
	if g.Zones.slowed(g,j,t.pos):rows.append(["½","Spirit Guardians","Speed halved while inside the aura.",g.Effects.BAD])

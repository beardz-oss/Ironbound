extends RefCounted

const Profiles=preload("res://monster_profiles.gd")
const ALIASES={"Lorghoth":"Shambling Mound","Strahd von Zarovich":"Vampire"}
const TYPED={"Draining Swipe":"necrotic","Life Drain":"necrotic","Necrotic Bow":"piercing","Necrotic Sword":"slashing","Grave Strike":"bludgeoning","Charged Tendril":"bludgeoning","Grab":"bludgeoning","Claw":"slashing","Rend":"slashing","Scratch":"slashing","Bite":"piercing","Pseudopod":"bludgeoning","Talons":"slashing","Beak":"piercing"}
const CLAW={"Ghoul":[1,4,4,2],"Ghast":[2,6,5,3]}
const GRIPS={"Vampire Spawn":[13,1,2],"Vampire":[14,2,2],"Bugbear Warrior":[12,1,1],"Roc":[19,3,1],"Mimic":[13,2,1],"Shambling Mound":[14,1,1]}
const HINTS={
	"Shadow":"Draining Swipe • 1d4 Strength lost on each hit. Zero Strength kills. A long rest restores it.",
	"Specter":"Life Drain • Necrotic damage also reduces maximum HP until a long rest. Zero maximum HP kills.",
	"Wraith":"Life Drain • Necrotic damage also reduces maximum HP until a long rest.",
	"Wight":"Two attacks. Can trade one for Life Drain within 5 ft (DC 13 CON). Only Life Drain reduces maximum HP.",
	"Ghoul":"Two bites or one claw. Claw • DC 10 CON or paralyzed through the end of your next turn. Elves and Undead are immune.",
	"Ghast":"Stench within 5 ft at turn start. Claw • DC 10 CON or paralyzed through the end of your next turn. Affects elves.",
	"Vampire Spawn":"Claws grapple. Bite • DC 14 CON while grappled, restrained or incapacitated. Necrotic damage lowers maximum HP and heals the spawn.",
	"Vampire":"Grave Strike grapples. Bite • DC 17 CON while grappled, restrained or incapacitated. Necrotic damage lowers maximum HP and heals the vampire.",
	"Shambling Mound":"Charged tendrils pull you closer. Engulf • DC 15 STR. Escape DC 14. Lightning heals this creature.",
	"Bugbear Warrior":"Grab • Reach 10 ft. Grapples Medium or smaller targets. Escape DC 12.",
	"Mimic":"Pseudopod grapples. Escape DC 13 with Disadvantage. Stronger bite against a held target.",
	"Berserker":"Bloodied Frenzy • Advantage on attacks and saves at half HP or less.",
	"Flesh Golem":"Lightning restores HP. Fire imposes Disadvantage on attacks and checks through its next turn.",
	"Giant Centipede":"Bite poisons until the start of the centipede’s next turn.",
	"Giant Spider":"Bite adds 2d6 poison. Web restrains on a failed DC 13 DEX save."
}

# Only change campaign equivalents and explicitly revised random encounters.
# The other source books can contain creatures with identical display names.
static func configure(u,source="story"):
	if source not in ["story","srd-2024"]:return
	var k=ALIASES.get(u.get("kind",""),u.get("kind",""))
	if k not in Profiles.PROFILES:return
	u.revised=k
	var data=Profiles.PROFILES[k].duplicate(true)
	if u.kind=="Strahd von Zarovich":
		for field in ["hp","max_hp","ac","natural_ac","stats","saves","powers","ranged_attack","speed"]:data.erase(field)
	for field in ["follow_claw","rider","riders","strikes","ranged_strikes","poison_dc"]:u.erase(field)
	u.merge(data,true)
	if k=="Giant Spider":u.powers=[]
	if k=="Hobgoblin Warrior":u.riders={"Longbow":[3,4,"poison"]}
	if k=="Flesh Golem":u.riders={"Slam":[1,8,"lightning"]}
	if k in ["Specter","Wraith"]:u.speed=u.fly_speed
	if k=="Vampire Spawn" and u.has("abilities"):u.abilities.erase("Bite")

static func note(g,t,tag,detail,good=false):
	g.combat_note("%s • %s • %s"%[t.name,tag,detail],"restore" if good else "status")
	g.Effects.burst(g.arena,t,tag,good)

static func settle(h,u):
	var native=u.get("wild_base",{}).get("stats",u.stats)
	if h.has("str_drain") or u.has("str_drain"):h.stats[0]=native[0]
	for key in ["str_drain","max_drain"]:
		if u.has(key):h[key]=u[key]
		else:h.erase(key)

static func restore(t,key):
	var loss=int(t.get(key,0))
	if loss<=0:return ""
	if key=="str_drain":
		t.stats[0]+=loss
		if t.has("wild_base"):t.wild_base.stats[0]+=loss
	else:t.max_hp+=loss
	t.erase(key)
	return "Restored %d %s."%[loss,"Strength" if key=="str_drain" else "maximum HP"]

static func rest(h):
	if h.get("dead",false):return
	restore(h,"str_drain")
	restore(h,"max_drain")

static func terminal(g,j,label):
	var t=g.units[j]
	t.hp=0
	t.dead=true
	t.reaction=false
	t.remaining=0
	t.actions_left=0
	if t.has("focus"):g.Focus.end(g,j)
	g.Feral.release(g,j)
	note(g,t,"DEAD",label+" reached zero. Immediate death, no death saves.")

static func strength(g,j,roll):
	var t=g.units[j]
	var old=int(t.stats[0])
	var loss=mini(old,roll)
	var native=t.get("wild_base",{}).get("stats",t.stats)
	if loss>=mini(old,native[0]) and g.Durations.intercept(g,t,1,j,true):
		loss=maxi(0,mini(old,native[0])-1)
	t.stats[0]-=loss
	if t.has("wild_base"):native[0]=maxi(0,native[0]-loss)
	t.str_drain=t.get("str_drain",0)+loss
	note(g,t,"STR −%d"%loss,"Draining Swipe • 1d4 [%d] • Strength %d → %d (modifier %+d → %+d). Long rest restores it."%[roll,old,t.stats[0],g.mod(old),g.mod(t.stats[0])])
	if t.stats[0]<=0 or native[0]<=0:terminal(g,j,"Strength")
	else:g.Carry.fit_battle(g,j)

# Use the defended damage by type, before spending temporary HP. Never apply
# the same damage twice. Lower the ceiling and clamp the current value once.
static func drain(g,j,amount,title):
	var t=g.units[j]
	if amount<=0:
		g.combat_note(t.name+" • "+title+" • No necrotic damage taken. Maximum HP unchanged.","status")
		return
	var old=int(t.max_hp)
	var loss=mini(old,amount)
	if loss>=old and g.Durations.intercept(g,t,1,j,true):loss=maxi(0,old-1)
	t.max_hp=old-loss
	t.max_drain=t.get("max_drain",0)+loss
	t.hp=mini(t.hp,t.max_hp)
	note(g,t,"MAX HP −%d"%loss,"%s • Maximum HP %d → %d. Healing is capped until restored or a long rest."%[title,old,t.max_hp])
	if t.max_hp<=0:terminal(g,j,"Maximum HP")

static func immune_claw(g,t,k):
	if "undead" in g.ControlMagic.type_of(t) or g.ControlMagic.immune(t,"Hold Monster"):return true
	return k=="Ghoul" and (g.Ancestry.entry(t.race).get("base","")=="Elf" or "elf" in t.race.to_lower().split(" ") or t.race.to_lower()=="drow")

static func save(g,j,stat,dc,title,tag,fail,success,epoch):
	var t=g.units[j]
	var trace={"who":j,"condition":tag.to_lower(),"magical":false}
	var die=g.Focus.save_die(g,j,stat,false,trace)
	var bonus=g.saving_bonus(j,stat)
	die=g.NewPaths.fanatical(g,t,die,bonus,dc)
	var passed=die>0 and die+bonus>=dc
	var feedback={"tag":"SAVED" if passed else tag,"detail":success if passed else fail}
	await g.check_animation(t.pos,die+bonus,dc,bonus,epoch,title+" • "+["STR","DEX","CON"][stat]+" save",feedback,trace)
	return passed or epoch!=g.generation

static func claw(g,i,j,epoch):
	var t=g.units[j]
	var k=g.units[i].revised
	if immune_claw(g,t,k):
		note(g,t,"IMMUNE",k+" Claw • Immune to this paralysis.",true)
		return
	if await save(g,j,2,10,k+" Claw","PARALYZED","No actions, movement or reactions through the end of your next turn. Hits within 5 ft are critical.","Avoided paralysis.",epoch):return
	t.claw_lock=g.turn_stamp
	t.claw_source=k+" Claw"
	g.ControlMagic.refresh(t)
	if t.has("focus"):g.Focus.end(g,j)
	g.Feral.release(g,j)
	if g.Wild.active(t):g.Wild.leave(g,j,"paralyzed")
	if t.flying and not t.get("hover",false):await g.knock_prone(j)

static func free_claw(g,j):
	var t=g.units[j]
	t.erase("claw_lock")
	t.erase("claw_source")
	g.ControlMagic.refresh(t)
	note(g,t,"CLAW ENDS","Claw paralysis ends."+(" Another condition still prevents actions." if t.get("incapacitated",false) else ""),true)

static func end_turn(g,j):
	var t=g.units[j]
	# An opportunity attack during the victim's own turn covers the NEXT turn too.
	if t.has("claw_lock") and t.claw_lock!=g.turn_stamp:free_claw(g,j)
	if t.has("fire_aversion") and t.fire_aversion!=g.turn_stamp:
		t.erase("fire_aversion")
		g.combat_note(t.name+" • Aversion to Fire ends.","status")

static func poison_immune(g,t):
	return "poisoned" in g.ControlMagic.immunities(t) or g.Wild.ward(t)!=""

static func start_turn(g,j,epoch):
	var t=g.units[j]
	if t.erase("stench"):
		g.combat_note(t.name+" • Stench wears off.","status")
	for u in g.units:
		if u.has("venoms"):
			u.venoms.erase(j)
			if not u.venoms:u.erase("venoms")
	if t.hp<=0 or not g.present(j):return
	if t.has("engulfed"):
		var by=t.gripped_by
		var pool=[]
		var amount=g.Magic.dice(g,3,6,pool)
		await g.Damage.play(g,epoch,"Engulf",t.pos,pool,amount,false,{"quick":true})
		if epoch!=g.generation:return
		g.combat_note("%s • Engulf • 3d6 [%d] lightning at turn start."%[t.name,amount],"damage")
		await g.wizard_damage(j,g.element_damage(t,"lightning",amount),false,epoch,true,"Engulf",by)
		if epoch!=g.generation or t.hp<=0:return
	if poison_immune(g,t):return
	for i in g.units.size():
		var a=g.units[i]
		if a.get("revised","")!="Ghast" or not g.present(i) or a.hp<=0:continue
		if i in t.get("stench_safe",[]) or g.unit_distance(i,j,a.pos,t.pos)>5 or not g.visible_between(a.pos,t.pos):continue
		var passed=await save(g,j,2,10,a.name+" • Stench","POISONED","Disadvantage on attacks and ability checks until your next turn starts.","Immune to this ghast’s Stench for 24 hours.",epoch)
		if epoch!=g.generation:return
		if passed:
			if not t.has("stench_safe"):t.stench_safe=[]
			t.stench_safe.append(i)
		else:t.stench=true

static func poisoned(t):
	return t.get("spell_poison",false) or t.get("mercy_poison",false) or t.get("poisoned",false) or t.has("stench") or t.has("venoms")


static func knockdown(g,i,j,weapon):
	var u=g.units[i]
	var t=g.units[j]
	if "prone" in g.ControlMagic.immunities(t):return false
	if u.get("revised","")=="Brown Bear":return weapon=="Claw" and g.Feral.size(t)<=2
	if not g.has_trait(i,"prone"):return false
	if u.get("revised","") in ["Wolf","Dire Wolf"]:return g.Feral.size(t)<=(1 if u.revised=="Wolf" else 2)
	return true

static func can_grip(g,i,j):
	var t=g.units[j]
	var k=g.units[i].revised
	if not k in GRIPS or t.has("gripped_by") or "grappled" in g.ControlMagic.immunities(t):return false
	var spec=GRIPS[k]
	return g.Feral.size(t)<=spec[1] and g.units.filter(func(x):return x.get("gripped_by",-1)==i).size()<spec[2]

static func grip(g,i,j):
	if not can_grip(g,i,j):return
	var t=g.units[j]
	var k=g.units[i].revised
	t.gripped_by=i
	t.grip_dc=GRIPS[k][0]
	t.remaining=0
	if k=="Shambling Mound":t.engulfed=true
	if k in ["Roc","Shambling Mound"] and not t.get("restrained",false):
		t.restrained=true
		t.grip_restrains=true
	note(g,t,"ENGULFED" if t.has("engulfed") else "GRAPPLED","%s • Speed 0. Use Escape Grapple (DC %d)."%[g.units[i].name,t.grip_dc])

static func escape(g,j):
	var t=g.units[j]
	if not t.has("gripped_by"):return
	var str_mod=g.skill_modifier(t,"Athletics")
	var dex_mod=g.skill_modifier(t,"Acrobatics")
	var skill="Athletics" if str_mod>=dex_mod else "Acrobatics"
	var bonus=maxi(str_mod,dex_mod)
	var mimic=g.units[t.gripped_by].get("revised","")=="Mimic"
	var epoch=g.generation
	var trace={"who":j}
	var die=g.ControlMagic.check(g,j,0 if str_mod>=dex_mod else 1,false,mimic,trace)
	var freed=die+bonus>=t.grip_dc
	await g.check_animation(t.pos,die+bonus,t.grip_dc,bonus,epoch,"Escape • "+skill+(" (sticky hide)" if mimic else ""),{},trace)
	if epoch!=g.generation:return
	if freed:
		g.Feral.release_one(t)
		if not t.get("restrained",false) and not g.ControlMagic.locked(t):t.remaining=t.get("grip_budget",t.turn_speed)
	g.Effects.burst(g.arena,t,"FREE" if freed else "HELD",freed)

# Keep each captive on a selectable edge tile while the holder moves.
static func moved(g,i,delta):
	var a=g.units[i]
	for j in g.units.size():
		var t=g.units[j]
		if t.get("gripped_by",-1)!=i and (i!=j or not t.has("gripped_by")):continue
		var holder=t.gripped_by
		var h=g.units[holder]
		var r=h.get("reach",h.get("grip_range",5)) if not t.has("engulfed") else 5
		if holder==i and (t.has("engulfed") or a.get("revised","")=="Bugbear Warrior"):
			var p=t.pos+delta
			if g.footprint_clear(j,p,false) and g.visible_between(p,t.pos):t.pos=p
		if g.unit_distance(holder,j,h.pos,t.pos)>r or not g.present(holder) or h.get("incapacitated",false):
			g.Feral.release_one(t)
			g.combat_note(t.name+" • Grapple ends.","status")

static func contact(g,i,j,weapon,result,epoch):
	var a=g.units[i]
	var t=g.units[j]
	if a.hero or a.ranged or not a.has("revised") or t.get("dead",false):return
	var k=a.revised
	if k=="Shadow" and weapon=="Draining Swipe":
		strength(g,j,g.rng.randi_range(1,4))
	elif k in ["Wraith","Specter"] and weapon=="Life Drain":drain(g,j,result.necrotic,weapon)
	elif t.hp>0:
		if k in CLAW and weapon=="Claw":await claw(g,i,j,epoch)
		elif k=="Giant Centipede" and not poison_immune(g,t):
			if not t.has("venoms"):t.venoms=[]
			if i not in t.venoms:t.venoms.append(i)
			note(g,t,"POISONED","Bite • Disadvantage on attacks and checks until "+a.name+" starts its next turn.")
		elif k in GRIPS and weapon in ["Claw","Grave Strike","Grab","Talons","Pseudopod"]:grip(g,i,j)
		elif k=="Shambling Mound" and g.Feral.size(t)<=1 and g.unit_distance(i,j,a.pos,t.pos)>5:
			var prev=t.pos
			var nearest=a.pos
			for p in g.footprint_cells(i,a.pos):
				if p.distance_squared_to(prev)<nearest.distance_squared_to(prev):nearest=p
			var dest=prev+(nearest-prev).sign()
			if g.footprint_clear(j,dest,false):
				t.pos=dest
				moved(g,j,dest-prev)
				note(g,t,"PULLED","Charged Tendril pulls you 5 ft toward the mound.")
				await g.Zones.moved(g,j,prev,epoch)
				if epoch==g.generation:await g.Feral.Zones.contact(g,j,epoch)

static func can_bite(g,i,j):
	var t=g.units[j]
	return t.hp>0 and g.legal_attack(i,j) and g.unit_distance(i,j,g.units[i].pos,t.pos)<=5 and (t.has("gripped_by") or t.get("restrained",false) or t.get("incapacitated",false) or t.get("adhered",false))

static func drain_action(g,i,j,epoch):
	var u=g.units[i]
	var t=g.units[j]
	var bite=u.revised!="Wight"
	if not g.legal_attack(i,j) or g.unit_distance(i,j,u.pos,t.pos)>5 or bite and not can_bite(g,i,j):return
	var dc={"Wight":13,"Vampire Spawn":14,"Vampire":17}[u.revised]
	var title="Bite" if bite else "Life Drain"
	await g.announce(i,title,epoch,t.name+" • DC %d CON"%dc,1.1)
	if epoch!=g.generation:return
	await g.MonsterFX.run(g,g.attack_profile(i,title,"melee","necrotic"),i,j,epoch)
	if epoch!=g.generation:return
	if await save(g,j,2,dc,title,"BITTEN" if bite else "DRAINED","Necrotic damage reduces maximum HP."+(" It also feeds the vampire." if bite else ""),"No damage or maximum HP loss.",epoch):return
	var pool=[]
	var teeth=g.Magic.dice(g,1,4,pool)+(3 if dc==14 else 4) if bite else 0
	var piercing=g.element_damage(t,"piercing",teeth) if bite else 0
	var raw=g.Magic.dice(g,3,6 if dc==14 else 8,pool) if bite else g.Magic.dice(g,1,8,pool)+2
	await g.Damage.play(g,epoch,title,t.pos,pool,teeth+raw)
	if epoch!=g.generation:return
	var necrotic=g.element_damage(t,"necrotic",raw)
	g.combat_note("%s • %s • %d piercing + %d necrotic."%[u.name,title,piercing,necrotic],"damage")
	if bite and necrotic and not u.has("chill_until"):
		var heal=mini(necrotic,u.max_hp-u.hp)
		u.hp+=heal
		if heal>0:note(g,u,"+%d HP"%heal,"Bite restores HP from necrotic damage.",true)
	if necrotic+piercing==0:
		drain(g,j,0,title)
		return
	await g.wizard_damage(j,piercing+necrotic,false,epoch,true,title,i,false,necrotic)

static func use_web(g,i,j,epoch):
	var a=g.units[i]
	var t=g.units[j]
	a.web_used=true
	a.actions_left=0
	a.acted=true
	await g.announce(i,"Web",epoch,t.name+" • DC 13 DEX",1.1)
	if epoch!=g.generation:return
	await g.MonsterFX.run(g,g.attack_profile(i,"Web","ranged"),i,j,epoch)
	if epoch!=g.generation:return
	if await save(g,j,1,13,"Web","WEBBED","Restrained until the web is destroyed. Cut Web • AC 10, 5 HP.","Dodged the web.",epoch):return
	t.wild_web=5
	t.restrained=true
	t.remaining=0

static func claw_choice(g,i,j):
	var a=g.units[i]
	var t=g.units[j]
	if a.get("revised","") not in CLAW or immune_claw(g,t,a.revised) or t.get("incapacitated",false) or t.hp<=6:return false
	if 10-g.saving_bonus(j,2,true)<=1:return false
	# Give nearby allies the chance to capitalize, break concentration, or
	# deny the victim a turn. Lone ghouls finish badly wounded prey with bites.
	return t.has("focus") or g.ally_near_target(i,j) or t.hp>=12 and g.saving_bonus(j,2,true)<=4

static func alternate(n,d):
	return {"name":n,"dice":d[0],"sides":d[1],"bonus":d[2],"damage":d[3],"normal":5,"long":5}

static func choose_attack(g,i,j,hit,claws):
	var k=g.units[i].get("revised","")
	if k in CLAW and claws:return alternate("Claw",CLAW[k])
	if k=="Brown Bear" and hit==1:return alternate("Claw",[1,4,5,3])
	if k=="Werewolf" and hit==1:return alternate("Scratch",[2,6,5,3])
	if k=="Roc" and hit==0 and can_grip(g,i,j) and g.unit_distance(i,j,g.units[i].pos,g.units[j].pos)<=5:return alternate("Talons",[4,6,13,9])
	if k=="Mimic":
		if g.units[j].get("gripped_by",-1)==i or g.units[j].get("adhered",false):return alternate("Bite",[2,8,5,3])
		if can_grip(g,i,j):return alternate("Pseudopod",[1,8,5,3])
	return {}

static func weight(g,i,j,dist,score,prob):
	var a=g.units[i]
	var t=g.units[j]
	var k=a.get("revised","")
	if k=="Shadow":
		var left=t.stats[0]
		score+=prob*(3+18*clampf((12.0-left)/10.0,0,1)+15*int(left<=4))
	elif k in ["Wraith","Specter"] and score>0:score*=1.2+0.5*int(t.has("max_drain"))
	elif k in CLAW and claw_choice(g,i,j):
		score+=prob*(10-g.saving_bonus(j,2,true))*(1.3 if t.has("focus") else .6)
	elif k in ["Vampire Spawn","Vampire","Wight"]:
		var save_dc={"Wight":13,"Vampire Spawn":14,"Vampire":17}[k]
		var odds=clampf((save_dc-1-g.saving_bonus(j,2,true))/20.0,0.0,1.0)
		if "necrotic" not in t.get("defenses",[[]])[0]:
			if k=="Wight":score+=odds*7
			else:score+=odds*(18+6*int(a.hp<a.max_hp))*(1.0 if t.has("gripped_by") or t.get("incapacitated",false) or t.get("restrained",false) else prob if can_grip(g,i,j) else 0.0)
	elif k in ["Shambling Mound","Roc"] and dist<=5 and can_grip(g,i,j):score+=6
	return score

static func use_drain(g,j):
	var t=g.units[j]
	return "necrotic" not in t.get("defenses",[[]])[0] and g.saving_bonus(j,2,true)<12 and not g.ControlMagic.helpless(t)

static func engulf(g,i,j,epoch):
	if await save(g,j,0,15,"Engulf","ENGULFED","Blinded and restrained. Take 3d6 lightning damage at turn start. Escape DC 14.","Avoided the mound’s grasp.",epoch):return
	grip(g,i,j)


static func greater(t,mode):
	var key="max_drain" if mode==1 else "str_drain"
	if not t.has(key):key="str_drain" if mode==1 else "max_drain"
	return restore(t,key)

static func lesser(g,j,mode):
	var t=g.units[j]
	# Remove just one selected condition, leaving unrelated effects intact.
	var options=[mode,0,1,2,3]
	for choice in options:
		if choice==0 and g.ControlMagic.state(t)=="Paralyzed":
			if t.has("claw_lock"):free_claw(g,j)
			for e in t.get("enchantments",[]).duplicate():
				if e.spell in g.ControlMagic.HOLDS:g.ControlMagic.release(g,j,e)
			return
		if choice==1 and poisoned(t):
			t.poisoned=false
			t.poison_turns=0
			for key in ["venoms","venom_by","stench"]:t.erase(key)
			note(g,t,"CURED","Poisoned ends.",true)
			return
		if choice in [2,3]:
			for c in t.get("arc_states",[]).duplicate():
				if c.spell=="Blindness/Deafness" and c.get("mode",0)==choice-2:
					g.Charms.remove(g,j,c)
					note(g,t,"CURED","Sight restored." if choice==2 else "Hearing restored.",true)
					return

static func revive_drain(t):
	# Restoring life must leave legal ability and HP values, even at a zero cap.
	if t.stats[0]<=0:restore(t,"str_drain")
	if t.max_hp<=0:restore(t,"max_drain")


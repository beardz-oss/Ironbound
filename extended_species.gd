extends RefCounted
# Open5e / Kobold Press Tome of Heroes OGL mechanics. See SPECIES_EXTENDED_5_1_9.md.
# Exact base names deliberately prevent Darakhul heritage from granting living-race traits.
const Ancestry=preload("res://ancestry.gd")
const SHORT=["Poison Bite","Magical Hunger","Quick Fix","Inspired Ingenuity","Tainted Blood","Carrier of Rot","Life Drain"]
const SKILLS={"Alseid":["Stealth"],"Catfolk":["Perception","Stealth"],"Erina":["Perception"],"Mushroomfolk":["Survival"],"Satarre":["Arcana"]}
const EXTRA_SKILLS={"Catfolk • Malkin":["Investigation"],"Darakhul • Elf/Shadow Fey Heritage":["Perception"],"Derro • Mutated":["Athletics"],"Derro • Uncorrupted":["Insight"],"Minotaur • Boghaid":["Performance"],"Mushroomfolk • Acid Cap":["Athletics"],"Mushroomfolk • Favored":["Persuasion"],"Mushroomfolk • Morel":["Stealth"]}
const ALL_SKILLS=["Acrobatics","Animal Handling","Arcana","Athletics","Deception","History","Insight","Intimidation","Investigation","Medicine","Nature","Perception","Performance","Persuasion","Religion","Sleight of Hand","Stealth","Survival"]
const NOTES={
"Hunger for Flesh":"Daily provisioning: raw meat is included in Ironbound camp supplies. A marked unfed day adds exhaustion and blocks healing until an hour-long 10 lb feeding. Camp resets feeding; short rest reduces one exhaustion if fed.",
"Imperfect Undeath":"Humanoid and susceptible to undead-targeting effects; healing works normally. Restoration returns this species, not its former living origin.",
"Undead Vitality":"No breathing required; six-hour semiconscious rest. Perception is disadvantaged while dormant.",
"Construct Vitality":"No food, water or breathing required; six-hour semiconscious rest. Perception is disadvantaged while dormant.",
"Living Construct":"Healing works normally; also a construct for effects such as Shatter. Soul-gem reconstruction is outside the campaign's resurrection system.",
"Sunlight Sensitivity":"Disadvantage on attacks and sight-based Perception when attacker or target is in direct sunlight. Overcast and indoor maps do not count.",
"Supernatural Senses":"Perception proficiency; advantage to detect a creature below its maximum HP by smell. No living elf trance, magic or charm immunity is inherited.",
"Quadruped":"Stairs and ladders cost double movement; narrow openings require squeezing. Forest tracking leaves no trail (Woodfriend).",
"Digger":"20 ft burrowing through earth/sand only. The current maps use normal surface tiles: loose-earth difficult terrain is ignored; solid walls cannot be tunneled through.",
"Labyrinth Sense":"Always remembers explored routes; revealed map and pathfinding represent retracing without a check.",
"Adaptable Camouflage":"Spend one minute outside combat to match forest/grassland/fungus terrain; Stealth advantage there for 24 hours. Ends at the next long rest in the campaign clock.",
"Studied Insight":"Study a visible creature for one minute outside combat; advantage on initiative against it for one hour (the next encounter in the campaign clock).",
"Carrier of Rot":"Action, visible target within 10 ft, CON save (8 + CON + proficiency). 1d4 necrotic, half on save; on failure repeats at each turn end for 1 minute. Dice rise at levels 6/11/16. An action Medicine check or magical healing ends rot. Short/long rest restores use.",
"Ghostly Flesh":"Level 3; action, 1 minute, once/long rest. Fly/hover 30 ft, resist nonmagical non-silvered physical attacks, advantage escaping grapple/restraint. Tactical adaptation: pass creatures and rubble, not map boundary walls. End early as a bonus action.",
"Life Drain":"Arm for next damaging attack/spell. Adds level necrotic damage; matching Living Origin grants that much temporary HP. Once/short or long rest.",
"Poison Bite":"Arm before biting. On hit adds 1d6 poison (3d6 at level 11), doubled dice on a critical. Once/short or long rest; a miss does not spend it.",
"Corrupted Bite":"Bonus action: make a bite; on hit add level necrotic damage. Once/long rest, consumed even if the bite misses.",
"Regenerative Bite":"Action: bite a living target (not undead/construct); on hit heal half damage actually dealt, minimum 1. Once/long rest, consumed on attempt.",
"Sudden Bite and Flight":"First round only against a surprised target: bonus-action bite. The game's initiative-only surprise is adapted as an unseen opening against a foe that has not taken a turn. On a hit spend an available reaction to Dodge until next turn.",
"Magical Hunger":"Arm reaction: after a visible spell within 30 ft, gain CON modifier temporary HP (minimum 1). Does not counter the spell. Once/short or long rest.",
"Necrotic Rebuke":"Arm reaction: when a weapon hits, attacker takes CHA modifier necrotic (minimum 1), and has attack disadvantage through its next turn. Once/long rest.",
"Acid Spores":"Arm reaction: melee weapon hit within 5 ft deals half your level, rounded up, acid to attacker. CON modifier uses (minimum 1), restored on long rest.",
"Tainted Blood":"Arm reaction: after piercing/slashing damage, you and all creatures within 5 ft take level necrotic damage. Once/short or long rest; includes allies.",
"Quick Fix":"Bonus action while below half maximum HP; gain proficiency bonus temporary HP. Once/short or long rest.",
"Clutch Aide":"Bonus action Help: distract an adjacent foe, granting the next allied attack against it advantage before your next turn.",
"Inspired Ingenuity":"Arm reaction: a skill-check d20 of 9 or less becomes 10. Once/short or long rest.",
"Hunter's Charge":"Move at least 10 ft toward a foe and hit it in melee; bonus-action claw against the same foe. Once/turn; proficiency bonus uses/long rest.",
"Charge":"Arm; after moving 10 ft toward a foe, horn hit adds 1d6 piercing, once/turn. Optionally bonus-action shove 5 ft (10 ft at level 11). CON modifier uses/long rest (minimum 1).",
"Ill Fortune":"An attack's natural 20 against you must be rerolled. If it now misses, attacker takes twice CON modifier necrotic damage (minimum 2). No action or daily limit.",
"Restful Spores":"A nearby ally spending Hit Dice on a short rest heals additional proficiency bonus HP, once per recipient per long rest.",
"Resourceful":"Outside combat, convert an owned tool set to makeshift thieves' tools for ten minutes. Original tools are unavailable until these collapse. Other users have disadvantage.",
"Always Armed":"Integrate an owned one-handed proficient weapon during a rest; it remains in your equipment and cannot be disarmed. Up to two integrated weapons. Concealing one has Sleight of Hand advantage."
}
static func race(h):return str(h.get("race",h.get("species","")))
static func base(h):return str(Ancestry.entry(race(h)).get("base",""))
static func supported(h):return Ancestry.entry(race(h)).get("source","") in ["toh","open5e"] or race(h)=="Tabaxi"
static func state(h):
	if not h.has("extended_species") or h.extended_species.get("race","")!=race(h):h.extended_species={"race":race(h),"used":{},"armed":{}}
	return h.extended_species
static func pb(h):return 2+int((int(h.get("level",1))-1)/4)
static func modifier(h,stat):return floori((int(h.get("stats",[10,10,10,10,10,10])[stat])-10)/2.0)
static func choice(h,key,fallback):return h.get("species_choices",{}).get(key,fallback)
static func has(h,feature):
	if base(h)=="Shade":return feature in ["Ghostly Flesh","Imperfect Undeath","Life Drain","Spectral Resilience","Living Origin"]
	return feature in str(Ancestry.entry(race(h)).get("traits","")).split(", ")
static func capacity(h,key):
	if key=="Hunter's Charge":return pb(h)
	if key in ["Acid Spores","Charge"]:return maxi(1,modifier(h,2))
	return 1
static func left(h,key):return maxi(0,capacity(h,key)-int(state(h).used.get(key,0)))
static func spend(h,key):state(h).used[key]=int(state(h).used.get(key,0))+1
static func armed(h,key):return bool(state(h).armed.get(key,false)) and left(h,key)>0
static func darkvision(h):
	if base(h) in ["Drow","Derro"]:return 120
	return 60 if base(h) in ["Alseid","Catfolk","Darakhul","Erina","Minotaur","Mushroomfolk","Satarre","Shade","Tabaxi"] else 0
static func max_hp_bonus(h):return int(h.get("level",1)) if has(h,"Dwarven Stoutness") else 0
static func ac_bonus(h):return 1 if race(h)=="Derro • Mutated" and choice(h,"mutation","Tenebrous Flesh")=="Tenebrous Flesh" else 0
static func resists(h,element):
	if element=="poison" and (base(h) in ["Darakhul","Gearforged","Mushroomfolk","Erina"] or has(h,"Stoor Hardiness")):return true
	if element=="necrotic" and (base(h) in ["Darakhul","Satarre","Shade"] or has(h,"Deathly Resilience")):return true
	if element=="acid" and has(h,"Acid Cap Resistance"):return true
	return element=="psychic" and has(h,"Psychic Barrier")
static func physical_resistance(h,magical=false,silvered=false):return h.get("ghostly_rounds",0)>0 and not magical and not silvered
static func immune(h,condition):
	if condition.to_lower()=="disease":return base(h) in ["Darakhul","Gearforged","Mushroomfolk"] or has(h,"Iron Constitution")
	return condition.to_lower() in ["sleep","magical sleep"] and base(h)=="Drow"
static func target_type(h,type_name):
	return type_name.to_lower()=="undead" and base(h) in ["Darakhul","Shade"] or type_name.to_lower()=="construct" and base(h)=="Gearforged"
static func save_advantage(h,stat,context={}):
	var condition=str(context.get("condition","")).to_lower()
	var magic=bool(context.get("spell",context.get("magic",context.get("magical",false))))
	if (condition in ["poison","poisoned"] or context.get("element","")=="poison") and (base(h) in ["Darakhul","Gearforged","Mushroomfolk","Erina","Shade"] or has(h,"Stoor Hardiness")):return true
	if condition=="disease" and base(h)=="Shade":return true
	if condition in ["charm","charmed"] and (base(h) in ["Darakhul","Drow"] or has(h,"Insanity")):return true
	if condition in ["fear","frightened"] and (has(h,"Insanity") or has(h,"Near-Death Experience")):return true
	if condition=="death" and has(h,"Deathly Resilience"):return true
	if condition=="madness" and has(h,"Psychic Barrier"):return true
	if context.get("element","")=="cold" and has(h,"Wooly"):return true
	if magic and base(h)=="Derro" and stat==2:return true
	if magic and base(h)=="Drow" and stat in [3,4,5]:return true
	if magic and has(h,"Mental Fortitude") and stat==int(choice(h,"mental_fortitude",4)):return true
	return h.get("ghostly_rounds",0)>0 and condition in ["grapple","grappled","restrained"]
static func save_bonus(_h,_stat,_context={}):return 0
static func save_reroll(g,h,stat,die):return g.rng.randi_range(1,20) if has(h,"Charmed Curiosity") and stat==1 and die==1 else die
static func skills(h):
	var result=SKILLS.get(base(h),[]).duplicate()
	result.append_array(EXTRA_SKILLS.get(race(h),[]))
	var defaults=[]
	if has(h,"Versatility"):defaults=["Insight","Survival"]
	if has(h,"Adaptable Acumen"):defaults=["Investigation","Perception"]
	if has(h,"Born Leader"):defaults=["Persuasion","Insight"]
	if has(h,"Specialized Training"):defaults=["Investigation"]
	if has(h,"One With the Wilds"):defaults=["Survival"]
	if has(h,"Keeper of Secrets"):defaults=["Religion"]
	for s in choice(h,"skills",defaults):
		if s not in result:result.append(s)
	return result
static func expertise(h):return [choice(h,"expertise","Investigation")] if has(h,"Adaptable Acumen") else []
static func skill_advantage(h,skill,context={}):
	if skill=="Perception" and has(h,"Supernatural Senses") and context.get("wounded",false):return true
	if skill=="Arcana" and has(h,"Keeper of Secrets") and context.get("planar",false):return true
	if skill=="Sleight of Hand" and has(h,"Always Armed") and context.get("conceal_weapon",false):return true
	if skill=="Stealth" and has(h,"Adaptable Camouflage") and h.get("camouflage",false) and context.get("vegetation",false):return true
	if h.get("ghostly_rounds",0)>0 and skill in ["Athletics","Acrobatics"] and context.get("escape",false):return true
	return context.get("madness",false) and has(h,"Psychic Barrier")
static func skill_disadvantage(h,skill,context={}):
	return skill=="Perception" and ((h.get("dormant",false) and base(h) in ["Darakhul","Gearforged"]) or (has(h,"Sunlight Sensitivity") and context.get("sunlight",false) and not context.get("smell",false)))
static func skill_die(g,h,skill,die):
	if has(h,"Charmed Curiosity") and skill in ["Acrobatics","Sleight of Hand","Stealth"] and die==1:die=g.rng.randi_range(1,20)
	if has(h,"Inspired Ingenuity") and armed(h,"Inspired Ingenuity") and die<=9 and h.get("reaction",true):
		h.reaction=false;spend(h,"Inspired Ingenuity");return 10
	return die
static func natural_profile(g,h):
	var name="";var sides=4;var element="piercing"
	match base(h):
		"Darakhul":name="Bite"
		"Catfolk","Tabaxi":name="Cat's Claws";element="slashing";sides=6 if base(h)=="Tabaxi" else 4
		"Minotaur":name="Horns";sides=6
		"Derro":
			if race(h)=="Derro • Mutated" and choice(h,"mutation","Tenebrous Flesh")=="Alien Appendage":name="Tentacle";element="bludgeoning"
	if name=="":return {}
	var ability=modifier(h,0)
	if h.get("class","")=="Monk" and h.get("equipment",{}).get("Armor","") in ["","Unarmored","None"] and h.get("equipment",{}).get("Off hand","")!="Shield":
		ability=maxi(ability,modifier(h,1));sides=maxi(sides,10 if h.get("level",1)>=11 else 8 if h.get("level",1)>=5 else 6)
	return {"name":name,"dice":1,"sides":sides,"bonus":ability+pb(h),"damage":ability,"normal":5,"long":5,"element":element,"species_natural":true}
static func natural_weapon(g,h):
	if h.get("species_weapon",false) or h.get("equipment",{}).get("Main hand","")=="":return natural_profile(g,h)
	return {}
static func weapon_proficiencies(h):
	var result=[]
	if base(h)=="Alseid":result=["Spear","Shortbow"]
	if has(h,"Remembered Training") or has(h,"Athletic Training"):result.append_array(choice(h,"weapons",["Longsword","Warhammer"]))
	if has(h,"Martial Excellence"):result.append_array(choice(h,"weapons",["Rapier"]))
	return result
static func armor_proficiencies(h):return ["Light","Medium"] if has(h,"Remembered Training") else ["Light"] if has(h,"Martial Excellence") else []
static func immune_disarm(h,weapon):return has(h,"Always Armed") and weapon in h.get("integrated_weapons",[])
static func terrain_cost(h,kind):
	if base(h)=="Alseid" and kind in ["stairs","ladder","narrow"]:return 2
	if has(h,"Wetland Dweller") and kind in ["mud","water","shallow_water"]:return 1
	if base(h)=="Erina" and kind in ["earth","sand"]:return 1
	if h.get("ghostly_rounds",0)>0 and kind in ["rubble","creature"]:return 1
	return 0
static func movement(h):return {"swim":25 if has(h,"Wetland Dweller") else 0,"burrow":20 if base(h)=="Erina" else 0,"climb":30 if race(h)=="Tabaxi" else 0,"fly":30 if h.get("ghostly_rounds",0)>0 else 0}
static func can_heal(h):return int(h.get("hunger_exhaustion",0))<=0
static func feed(h,pounds=1,hours=0):
	if base(h)!="Darakhul":return
	if pounds>=1:h.raw_meat_fed=true
	if pounds>=10 and hours>=1:h.hunger_exhaustion=0
static func unfed_day(h):
	if base(h)!="Darakhul":return
	if not h.get("raw_meat_fed",false):h.hunger_exhaustion=int(h.get("hunger_exhaustion",0))+1;h.exhaustion=int(h.get("exhaustion",0))+1
	h.raw_meat_fed=false
static func rest(g,h,full):
	var s=state(h)
	if h.has("makeshift_tools"):
		if h.has("pack"):h.pack.erase(h.makeshift_tools.tool);h.pack.append(h.makeshift_tools.source)
		h.erase("makeshift_tools")
	if full:
		s.used.clear();h.erase("camouflage");h.erase("studied_insight");h.erase("restful_spores_received");h.erase("ghostly_rounds");h.erase("species_rot")
		# The campaign provisioning abstraction supplies the correct diet.
		if base(h)=="Darakhul":feed(h,10,1)
		if has(h,"Always Armed"):
			h.integrated_weapons=[]
			for slot in ["Main hand","Off hand"]:
				var w=h.get("equipment",{}).get(slot,"")
				if w!="" and w not in g.TWO_HANDED and w!="Shield":h.integrated_weapons.append(w)
	else:
		for key in SHORT:s.used.erase(key)
	if base(h)=="Darakhul" and h.get("raw_meat_fed",false):h.exhaustion=maxi(0,int(h.get("exhaustion",0))-1)
static func rest_healing(g,h,spent_hit_dice=true):
	if not spent_hit_dice or h.get("restful_spores_received",false):return 0
	var amount=0
	for t in g.adventure_members():
		if has(t,"Restful Spores"):amount=maxi(amount,pb(t))
	if amount>0:h.restful_spores_received=true
	return amount
static func sync(h,u):
	for key in ["extended_species","species_choices","species_weapon","stoutness_applied","raw_meat_fed","hunger_exhaustion","exhaustion","integrated_weapons","restful_spores_received","camouflage","studied_insight","makeshift_tools"]:
		if u.has(key):h[key]=u[key].duplicate(true) if u[key] is Dictionary or u[key] is Array else u[key]
		else:h.erase(key)
static func sunlight(g,h):
	# Direct sunlight must be explicit; Barovia's overcast outdoor maps are not sunlight.
	return bool(h.get("direct_sunlight",false)) or bool(g.get("direct_sunlight"))
static func attack_reasons(g,i,j,adv,dis):
	var a=g.units[i];var t=g.units[j]
	if has(a,"Sunlight Sensitivity") and (sunlight(g,a) or sunlight(g,t)):dis.append("Sunlight Sensitivity")
	if a.get("necrotic_rebuke_rounds",0)>0:dis.append("Necrotic Rebuke")
	if t.has("clutch_help") and t.clutch_help.get("side",false)==a.get("hero",true):adv.append("Clutch Aide")
static func attack_die(g,target,roll):
	var h=g.units[target]
	h.erase("clutch_help")
	h.erase("ill_fortune_reroll")
	if roll==20 and has(h,"Ill Fortune"):
		h.ill_fortune_reroll=true
		var reroll=g.rng.randi_range(1,20)
		g.combat_note("%s • Ill Fortune forces natural 20 → %d."%[h.name,reroll],"roll")
		return reroll
	return roll
static func missed(g,i,j,epoch):
	var t=g.units[j]
	if t.get("ill_fortune_reroll",false):
		t.erase("ill_fortune_reroll")
		await damage(g,j,i,maxi(2,2*modifier(t,2)),"necrotic","Ill Fortune",epoch)
static func damage(g,i,j,amount,element,label,epoch):
	if epoch!=g.generation or j<0 or j>=g.units.size() or amount<=0:return
	g.combat_note("%s • %s: %d %s damage."%[g.units[i].name,label,amount,element],"damage")
	await g.wizard_damage(j,g.element_damage(g.units[j],element,amount),false,epoch,true,label,i)
static func on_hit(g,i,j,w,advantaged,critical,amount,epoch):
	var h=g.units[i];var t=g.units[j];var name=str(w.get("name",""))
	t.erase("ill_fortune_reroll");t.erase("clutch_help")
	if name=="Bite" and base(h)=="Darakhul":
		if has(h,"Devious Bite") and advantaged:await damage(g,i,j,g.Magic.dice(g,2 if critical else 1,4),"piercing","Devious Bite",epoch)
		if epoch!=g.generation:return
		if has(h,"Poison Bite") and armed(h,"Poison Bite"):
			spend(h,"Poison Bite");await damage(g,i,j,g.Magic.dice(g,(3 if h.get("level",1)>=11 else 1)*(2 if critical else 1),6),"poison","Poison Bite",epoch)
		if epoch!=g.generation:return
		if h.get("extended_attack","")=="Corrupted Bite":await damage(g,i,j,h.level,"necrotic","Corrupted Bite",epoch)
		if epoch!=g.generation:return
		if h.get("extended_attack","")=="Regenerative Bite" and can_heal(h) and not h.has("chill_until"):
			var restored=mini(h.max_hp-h.hp,maxi(1,floori(amount/2.0)))
			h.hp+=restored;g.Records.heal(h,h,restored);g.combat_note(h.name+" • Regenerative Bite restores %d HP."%restored,"restore")
		if h.get("extended_attack","")=="Sudden Bite and Flight" and h.get("reaction",false):h.reaction=false;h.dodging=true
	if has(h,"Hunter's Charge") and not h.get("ranged",false) and moved_toward(g,h,t)>=10 and h.get("hunter_charge_stamp",-1)!=g.turn_stamp:
		h.hunter_charge_target=j;h.hunter_charge_turn=g.turn_stamp
	if name=="Horns" and has(h,"Charge") and armed(h,"Charge") and moved_toward(g,h,t)>=10 and h.get("charge_stamp",-1)!=g.turn_stamp:
		spend(h,"Charge");h.charge_stamp=g.turn_stamp;h.charge_target=j
		await damage(g,i,j,g.Magic.dice(g,2 if critical else 1,6),"piercing","Charge",epoch)
	if epoch!=g.generation:return
	await life_drain(g,i,j,epoch)
static func life_drain(g,i,j,epoch):
	var h=g.units[i];var t=g.units[j]
	if not has(h,"Life Drain") or not armed(h,"Life Drain"):return
	spend(h,"Life Drain")
	var amount=g.element_damage(t,"necrotic",int(h.get("level",1)))
	await g.wizard_damage(j,amount,false,epoch,true,"Life Drain",i)
	if epoch!=g.generation:return
	var origin=str(choice(h,"living_origin","Human"))
	if origin.to_lower() in [str(t.get("race","")).to_lower(),str(t.get("kind","")).to_lower(),base(t).to_lower()]:h.buffer=maxi(h.get("buffer",0),amount)
static func moved_toward(g,h,t):return maxi(0,g.distance_ft(h.get("species_turn_origin",h.pos),t.pos)-g.distance_ft(h.pos,t.pos))
static func on_damaged(g,j,i,amount,element,weapon_attack,epoch):
	if amount<=0 or i<0 or i>=g.units.size() or i==j:return
	var h=g.units[j]
	if not h.get("reaction",false) or h.get("hp",0)<=0 or h.get("species_reacting",false):return
	var n=""
	if weapon_attack and has(h,"Necrotic Rebuke") and armed(h,"Necrotic Rebuke"):n="Necrotic Rebuke"
	elif weapon_attack and has(h,"Acid Spores") and armed(h,"Acid Spores") and g.distance_ft(h.pos,g.units[i].pos)<=5 and not g.units[i].get("ranged",false):n="Acid Spores"
	elif race(h)=="Derro • Mutated" and choice(h,"mutation","Tenebrous Flesh")=="Tainted Blood" and armed(h,"Tainted Blood") and element in ["piercing","slashing"]:n="Tainted Blood"
	if n=="":return
	h.reaction=false;h.species_reacting=true;spend(h,n)
	if n=="Necrotic Rebuke":
		g.units[i].necrotic_rebuke_rounds=1
		await damage(g,j,i,maxi(1,modifier(h,5)),"necrotic",n,epoch)
	elif n=="Acid Spores":await damage(g,j,i,ceili(h.level/2.0),"acid",n,epoch)
	else:
		for k in g.units.size():
			if g.units[k].get("hp",0)>0 and g.distance_ft(h.pos,g.units[k].pos)<=5:
				await damage(g,j,k,h.level,"necrotic",n,epoch)
				if epoch!=g.generation:break
	h.erase("species_reacting")
static func spell_cast(g,caster,_epoch):
	for h in g.units:
		if h.get("hp",0)<=0 or not has(h,"Magical Hunger") or not h.get("reaction",false) or not armed(h,"Magical Hunger"):continue
		if g.distance_ft(h.pos,g.units[caster].pos)>30 or not g.visible_between(h.pos,g.units[caster].pos):continue
		h.reaction=false;spend(h,"Magical Hunger");h.buffer=maxi(h.get("buffer",0),maxi(1,modifier(h,2)))
		g.combat_note(h.name+" • Magical Hunger grants %d temporary HP."%maxi(1,modifier(h,2)),"restore")
static func start_turn(g,h):
	h.species_has_taken_turn=true
	h.species_turn_origin=h.pos
	h.erase("charge_target");h.erase("hunter_charge_target")
	for t in g.units:
		if t.get("clutch_help",{}).get("owner",-1)==g.units.find(h):t.erase("clutch_help")
static func start_damage(g,i,epoch):
	var h=g.units[i]
	if base(h)!="Erina":return
	for j in g.units.size():
		if j!=i and g.units[j].get("hp",0)>0 and (h.get("gripped_by",-1)==j or g.units[j].get("gripped_by",-1)==i):
			await damage(g,i,j,g.rng.randi_range(1,4),"piercing","Spines",epoch)
			if epoch!=g.generation:return
static func end_turn(g,i,epoch):
	var h=g.units[i]
	if h.has("species_rot"):
		var rot=h.species_rot
		await damage(g,int(rot.owner),i,g.Magic.dice(g,int(rot.dice),4),"necrotic","Carrier of Rot",epoch)
		if epoch!=g.generation:return
		rot.turns-=1
		if rot.turns<=0:h.erase("species_rot")
	if h.get("necrotic_rebuke_rounds",0)>0:h.necrotic_rebuke_rounds-=1
	if h.get("ghostly_rounds",0)>0:
		h.ghostly_rounds-=1
		if h.ghostly_rounds<=0:end_ghost(g,h)
static func magically_healed(h):h.erase("species_rot")
static func end_ghost(g,h):
	h.erase("ghostly_rounds");h.flying=h.get("species_old_flying",false)
	if h.get("species_old_fly_speed",-1)<0:h.erase("fly_speed")
	else:h.fly_speed=h.species_old_fly_speed
	h.erase("species_old_flying");h.erase("species_old_fly_speed")
	if h.has("species_old_speed"):h.turn_speed=h.species_old_speed;h.erase("species_old_speed")
	g.combat_note(h.name+" • Ghostly Flesh ends.")
static func actions(h):
	var out=[]
	if not natural_profile(null,h).is_empty():out.append("Natural weapon")
	for n in ["Corrupted Bite","Regenerative Bite","Sudden Bite and Flight","Quick Fix","Clutch Aide","Carrier of Rot","Ghostly Flesh","Hunter's Charge"]:
		if has(h,n):out.append(n)
	for n in ["Poison Bite","Magical Hunger","Necrotic Rebuke","Acid Spores","Inspired Ingenuity","Life Drain","Charge"]:
		if has(h,n):out.append("Arm "+n)
	if race(h)=="Derro • Mutated" and choice(h,"mutation","Tenebrous Flesh")=="Tainted Blood":out.append("Arm Tainted Blood")
	if h.has("charge_target"):out.append("Charge shove")
	if h.has("species_rot"):out.append("Excise rot")
	return out
static func description(h):
	var lines=[]
	for feature in str(Ancestry.entry(race(h)).get("traits","")).split(", "):
		if feature in NOTES:lines.append(feature+" — "+NOTES[feature])
	if base(h)=="Shade":
		for feature in ["Ghostly Flesh","Life Drain"]:
			if not lines.any(func(v):return v.begins_with(feature)):lines.append(feature+" — "+NOTES[feature])
	var ps=skills(h)
	if ps:lines.append("Skill proficiencies: "+", ".join(ps)+". Duplicate proficiencies do not stack.")
	var defenses=[]
	for el in ["acid","necrotic","poison","psychic"]:
		if resists(h,el):defenses.append(el)
	if defenses:lines.append("Always-on damage resistance: "+", ".join(defenses)+".")
	return "\n".join(lines)
static func build(g,parent):
	var b=g.button(parent,"Species abilities",func():menu(g,g.units[g.order[g.turn]]))
	b.name="ExtendedSpecies"
static func refresh(g,h):
	var b=g.class_box.get_node_or_null("ExtendedSpecies")
	if b==null:return
	b.visible=h.get("hero",false) and (supported(h) or h.has("species_rot")) and not g.Wild.active(h)
	b.disabled=g.end_button.disabled
	b.tooltip_text=description(h)
static func menu(g,h):
	if g.busy or g.finished or g.modal_pending:return
	var d=AcceptDialog.new();d.title=h.name+" • Species abilities";g.add_child(d)
	var p=g.book_frame(d,Color("#263b35"));g.label(p,description(h),14)
	for n in actions(h):
		var b=g.button(p,n+(" • armed" if n.begins_with("Arm ") and state(h).armed.get(n.substr(4),false) else ""),func():d.queue_free();select(g,h,n))
		b.tooltip_text=NOTES.get(n.trim_prefix("Arm "),"Select your natural weapon for the normal Attack action. No equipment is created.")
		if n!="Natural weapon" and n!="Excise rot" and n!="Charge shove" and n!="Clutch Aide" and n!="Sudden Bite and Flight":b.disabled=left(h,n.trim_prefix("Arm "))<=0 and not (n=="Ghostly Flesh" and h.get("ghostly_rounds",0)>0)
	d.confirmed.connect(d.queue_free);g.popup_safe(d,Vector2i(720,680))
static func select(g,h,n):
	if g.busy or g.finished or g.modal_pending or g.units[g.order[g.turn]]!=h:return
	if n.begins_with("Arm "):
		var key=n.substr(4);state(h).armed[key]=not state(h).armed.get(key,false)
		g.combat_note(h.name+" • "+key+(" armed." if state(h).armed[key] else " disarmed."));g.refresh_combat();return
	if n=="Natural weapon":
		h.species_weapon=not h.get("species_weapon",false);h.ranged=false;g.refresh_combat();return
	if n=="Quick Fix":
		if h.bonus_spent or h.hp*2>=h.max_hp or left(h,n)<=0:return
		h.bonus_spent=true;spend(h,n);h.buffer=maxi(h.get("buffer",0),pb(h));g.refresh_combat();return
	if n=="Ghostly Flesh":
		if h.get("ghostly_rounds",0)>0:
			if h.bonus_spent:return
			h.bonus_spent=true;end_ghost(g,h)
		elif h.level>=3 and left(h,n)>0 and g.use_action():
			spend(h,n);h.ghostly_rounds=10;h.species_old_flying=h.get("flying",false);h.species_old_fly_speed=h.get("fly_speed",-1);h.flying=true;h.fly_speed=30;h.species_old_speed=h.turn_speed;h.turn_speed=30;h.remaining=mini(h.remaining,30)
		g.refresh_combat();return
	targets(g,h,n)
static func targets(g,h,n):
	g.MapTargets.single(g,n,func(j):return valid_target(g,h,g.units[j],n),func(j):await activate(g,g.units.find(h),j,n),10 if n=="Carrier of Rot" else 5)
static func valid_target(g,h,t,n):
	if t.get("hp",0)<=0 or not g.visible_between(h.pos,t.pos):return false
	if g.distance_ft(h.pos,t.pos)>(10 if n=="Carrier of Rot" else 5):return false
	if n=="Excise rot":return t.has("species_rot")
	if t.get("hero",false)==h.get("hero",true):return false
	if n=="Regenerative Bite" and (target_type(t,"undead") or target_type(t,"construct") or str(t.get("kind","")).to_lower() in ["undead","construct"] or str(t.get("creature_type","")).to_lower() in ["undead","construct"] or "undead" in str(t.get("race","")).to_lower().split(" ") or "construct" in str(t.get("race","")).to_lower().split(" ")):return false
	if n=="Sudden Bite and Flight":return g.round_no==1 and (t.get("surprised",false) or (h.get("hidden",false) and not t.get("species_has_taken_turn",false)))
	if n=="Hunter's Charge":return h.get("hunter_charge_target",-1)==g.units.find(t) and h.get("hunter_charge_turn",-1)==g.turn_stamp and h.get("hunter_charge_stamp",-1)!=g.turn_stamp
	if n=="Charge shove":return h.get("charge_target",-1)==g.units.find(t)
	return true
static func activate(g,i,j,n):
	if g.busy or g.finished or g.modal_pending or i!=g.order[g.turn]:return false
	var h=g.units[i];var t=g.units[j]
	if n not in actions(h):return false
	if not valid_target(g,h,t,n):return false
	var bonus=n in ["Corrupted Bite","Sudden Bite and Flight","Hunter's Charge","Clutch Aide","Charge shove"]
	if bonus and h.get("bonus_spent",false):return false
	if not bonus and g.Focus.normal(h)<=0:return false
	if n not in ["Sudden Bite and Flight","Clutch Aide","Charge shove","Excise rot"] and left(h,n)<=0:return false
	if bonus:h.bonus_spent=true
	elif not g.use_action():return false
	if n not in ["Sudden Bite and Flight","Clutch Aide","Charge shove","Excise rot"]:spend(h,n)
	var epoch=g.generation
	if n=="Clutch Aide":t.clutch_help={"owner":i,"side":h.hero};g.refresh_combat();return true
	if n=="Excise rot":
		var die=g.rng.randi_range(1,20)+g.skill_modifier(h,"Medicine")
		if die>=t.species_rot.dc:t.erase("species_rot")
		g.combat_note("%s • Excise rot • Medicine %d."%[h.name,die]);g.refresh_combat();return true
	if n=="Charge shove":
		var direction=Vector2i(signi(t.pos.x-h.pos.x),signi(t.pos.y-h.pos.y))
		for k in (2 if h.level>=11 else 1):
			var dest=t.pos+direction
			if not g.ground_clear(j,dest) or not g.SiegeHeight.step(g,j,t.pos,dest):break
			t.pos=dest
		h.erase("charge_target");g.refresh_combat();return true
	g.busy=true
	if n=="Carrier of Rot":
		var dc=8+modifier(h,2)+pb(h);var dice=1+int(h.level>=6)+int(h.level>=11)+int(h.level>=16)
		var saved=g.Focus.save_die(g,j,2)+g.saving_bonus(j,2)>=dc
		var points=g.Magic.dice(g,dice,4)
		if saved:points=floori(points/2.0)
		else:t.species_rot={"owner":i,"dice":dice,"dc":dc,"turns":10}
		await damage(g,i,j,points,"necrotic",n,epoch)
	else:
		if n=="Hunter's Charge":h.hunter_charge_stamp=g.turn_stamp
		h.extended_attack=n
		var previous_ranged=h.get("ranged",false);h.ranged=false
		await g.resolve_attack(i,j,false,epoch,natural_profile(g,h))
		h.ranged=previous_ranged;h.erase("extended_attack")
	if epoch!=g.generation:return true
	g.busy=false;g.check_end();g.refresh_combat();return true
static func apply_draft(g,h):
	h.species_choices=g.draft.get("species_choices",{}).duplicate(true)
	if base(h)=="Darakhul":feed(h)
static func picker(g,page):
	var h={"race":g.draft.get("species","")}
	if not supported(h):return
	if not g.draft.has("species_choices"):g.draft.species_choices={}
	var choices=g.draft.species_choices
	if choices.get("race","")!=race(h):choices.clear();choices.race=race(h)
	g.label(page,"Species training and body",17,Color("#c7dec4"))
	if race(h)=="Derro • Mutated":pick(g,page,choices,"mutation","Otherworldly Influence",["Tenebrous Flesh","Alien Appendage","Tainted Blood"])
	if has(h,"Mental Fortitude"):
		var box=g.Training.select_box(page,["Mental Fortitude: Intelligence","Mental Fortitude: Wisdom","Mental Fortitude: Charisma"])
		box.select(int(choices.get("mental_fortitude",4))-3)
		box.item_selected.connect(func(i):choices.mental_fortitude=i+3)
	if base(h)=="Shade":pick(g,page,choices,"living_origin","Living Origin",["Human","Dwarf","Elf","Gnome","Halfling","Orc","Tiefling","Dragonborn","Alseid","Catfolk","Derro","Drow","Erina","Minotaur","Mushroomfolk","Satarre"])
	var allowed=ALL_SKILLS;var count=0
	if has(h,"Versatility") or has(h,"Adaptable Acumen"):count=2
	if has(h,"Born Leader"):count=2;allowed=["History","Insight","Performance","Persuasion"]
	if has(h,"Specialized Training"):count=1
	if has(h,"One With the Wilds"):count=1;allowed=["Insight","Medicine","Nature","Survival"]
	if has(h,"Keeper of Secrets"):count=1;allowed=["History","Insight","Religion"]
	if count>0:
		if not choices.has("skills") or choices.skills.size()!=count:choices.skills=allowed.slice(0,count)
		for slot in count:
			var box=g.Training.select_box(page,allowed.map(func(s):return "Skill %d: %s"%[slot+1,s]))
			box.select(maxi(0,allowed.find(choices.skills[slot])))
			box.item_selected.connect(func(k):
				var old=choices.skills[slot]
				var other=choices.skills.find(allowed[k])
				if other>=0 and other!=slot:choices.skills[other]=old
				choices.skills[slot]=allowed[k])
	if has(h,"Adaptable Acumen"):pick(g,page,choices,"expertise","Expertise",ALL_SKILLS)
	if has(h,"Remembered Training") or has(h,"Athletic Training") or has(h,"Martial Excellence"):
		var options=["Longsword","Warhammer","Rapier","Greatsword","Greataxe","Longbow","Shortsword","Scimitar","Whip"]
		var slots=1 if has(h,"Martial Excellence") else 2
		if not choices.has("weapons"):choices.weapons=options.slice(0,slots)
		for slot in slots:
			var box=g.Training.select_box(page,options.map(func(s):return "Weapon training: "+s))
			box.select(maxi(0,options.find(choices.weapons[slot])))
			box.item_selected.connect(func(k):choices.weapons[slot]=options[k])
	g.label(page,description(h),14)
static func pick(g,page,choices,key,label,options):
	if not choices.has(key):choices[key]=options[0]
	var box=g.Training.select_box(page,options.map(func(v):return label+": "+v))
	box.select(maxi(0,options.find(choices[key])))
	box.item_selected.connect(func(i):choices[key]=options[i])
static func exploration_actions(h):
	var out=[]
	if has(h,"Adaptable Camouflage"):out.append("Adaptable Camouflage")
	if has(h,"Studied Insight"):out.append("Studied Insight")
	if has(h,"Resourceful"):out.append("Resourceful")
	return out
static func explore(h,action,context={}):
	if action=="Adaptable Camouflage" and has(h,action) and context.get("vegetation",false):h.camouflage=true;return true
	if action=="Studied Insight" and has(h,action):h.studied_insight=context.get("target",true);return true
	if action=="Resourceful" and has(h,action) and not h.has("makeshift_tools") and not context.get("owned_tools",[]).is_empty():
		h.makeshift_tools={"tool":"Thieves' Tools","source":context.owned_tools[0],"minutes":10,"seconds":600}
		if h.has("pack"):
			h.pack.erase(context.owned_tools[0]);h.pack.append("Thieves' Tools")
		return true
	return false
static func initiative_advantage(h):
	var eligible=has(h,"Studied Insight") and h.has("studied_insight")
	if eligible:h.erase("studied_insight")
	return eligible
static func carrying_multiplier(h):return 20 if has(h,"Strong Back") else 15
static func environmental_immune(h,hazard):return hazard=="cold_weather" and has(h,"Wooly") or hazard=="altitude" and has(h,"Highlander") or hazard=="suffocation" and base(h) in ["Darakhul","Gearforged"]
static func can_communicate(h,creature):return has(h,"Rapport with Insects") and int(creature.get("intelligence",99))<=3 and creature.get("kind","") in ["Spider","Giant Spider","Beetle","Wasp","Scorpion","Centipede"]
static func ensure(h):
	if has(h,"Dwarven Stoutness") and not h.get("stoutness_applied",false):
		var bonus=int(h.get("level",1))
		h.max_hp=int(h.get("max_hp",1))+bonus
		if h.get("hp",0)>0:h.hp+=bonus
		h.stoutness_applied=true
	return state(h)
static func creature_type(_h):return "humanoid"
static func healing_allowed(h,_spell=""):return can_heal(h)
static func carry_factor(h):return float(carrying_multiplier(h))/15.0
static func speed(h):
	if base(h)=="Shade":return int(Ancestry.entry(choice(h,"living_origin","Human")).get("speed",30))
	return int(Ancestry.entry(race(h)).get("speed",30))
static func size(h):
	if base(h)=="Shade":return "Small" if choice(h,"living_origin","Human") in ["Gnome","Halfling"] else "Medium"
	return "Small" if race(h) in ["Catfolk • Malkin","Mushroomfolk • Morel","Gearforged • Gnome Chassis","Gearforged • Kobold Chassis","Darakhul • Derro Heritage","Darakhul • Gnome Heritage","Darakhul • Halfling Heritage","Darakhul • Kobold Heritage"] or base(h) in ["Derro","Erina"] else "Medium"
static func trait_rows(h):
	if not supported(h):return []
	var rows=[]
	var traits=str(Ancestry.entry(race(h)).get("traits","")).split(", ")
	for feature in traits:
		if feature=="":continue
		var text=NOTES.get(feature,"")
		if text=="":
			match feature:
				"Darkvision","Superior Darkvision":text="See in darkness to %d ft; cannot distinguish colors. Darkness does not extend physical line of sight through walls."%darkvision(h)
				"Cat's Claws","Cat’s Claws (1d6 slashing); climbing uses the map’s normal movement rules","Powerful Jaw","Natural Attacks":text="Select Natural weapon in Species abilities, then use the normal Attack action. Natural attacks are always available and use Strength + proficiency; 1d4 damage (minotaur horns and Tabaxi claws 1d6)."
				"Light Hooves","Hunter's Senses","Curiously Clever","Keen Senses","Hardy Survivor","Clan Athlete","Clan Leader","Clan Scout","Born Leader","Specialized Training","One With the Wilds","Versatility","Adaptable Acumen","Keeper of Secrets","Storied Culture","Athletic Training":text="Permanent skill training: "+", ".join(skills(h))+". Selections are made during character creation. Proficiencies do not stack; Adaptable Acumen's selected expertise doubles proficiency. Cultural instruments/tools are recorded narrative capabilities."
				"Undead Resilience":text="Always resist poison and necrotic; disease immunity; charm/poison save advantage. Short rest removes one exhaustion when fed."
				"Construct Resilience","Fungoid Form","Hardy","Stoor Hardiness":text="Always resist poison and make poison saves with advantage. Gearforged and Mushroomfolk also have disease immunity."
				"Eldritch Resilience":text="Advantage on Constitution saving throws against spells."
				"Mind of Steel":text="Advantage on Intelligence, Wisdom and Charisma saving throws against spells."
				"Fey Ancestry":text="Advantage on charm saves; immune to magical sleep."
				"Insanity","Near-Death Experience":text="Advantage on fear saves; Insanity also grants charm-save advantage. Void Speech communication is narrative."
				"Mental Fortitude":text="Advantage on magical saves with your chosen mental ability; selected during creation."
				"Psychic Barrier":text="Always resist psychic; advantage on checks and saves against madness."
				"Deathly Resilience":text="Always resist necrotic; advantage on death saving throws."
				"Iron Constitution":text="Immune to disease."
				"A Friend to Death","Spectral Resilience":text="Always resist necrotic. Spectral Resilience also grants poison and disease save advantage."
				"Dwarven Stoutness":text="Maximum HP increases by your level; applies at creation and every level gain."
				"Charmed Curiosity":text="Reroll a natural 1 on Dexterity checks and saving throws; use the second die even if it is another 1."
				"Acid Cap Resistance":text="Always resist acid damage."
				"Wooly":text="Cold weather protection; advantage on saves against cold-damage effects."
				"Highlander":text="No high-altitude penalties; the current maps do not impose altitude penalties."
				"Strong Back":text="Carry up to Strength × 20 pounds, rather than Strength × 15."
				"Wetland Dweller":text="Swimming speed 25 ft; mud and shallow-water difficult terrain costs no extra movement."
				"Alseid Weapon Training","Remembered Training","Martial Excellence":text="Permanent weapon training: "+", ".join(weapon_proficiencies(h))+". Armor training: "+", ".join(armor_proficiencies(h))+". Choose permitted proficiencies during creation."
				"Woodfriend":text="Leave no forest tracks and know true north. The map's compass and revealed paths provide orientation; enemy trail-following is not simulated."
				"Spines":text="At the start of each turn, every creature grappling you or grappled by you takes 1d4 piercing. No action or resource required."
				"Devious Bite":text="A bite made with uncanceled advantage adds 1d4 piercing on a hit; double the extra die on a critical. Unlimited."
				"Calculating Insanity","Mad Fervor","Blessed Help","Innate Spellcasting":text="Innate spells appear in the spellbook at the required levels and use their species ability. Limited spells restore on a long rest."
				"Otherworldly Influence":text="Choose Tenebrous Flesh (+1 AC), Alien Appendage (1d4 bludgeoning natural weapon), or Tainted Blood (armed damaging reaction)."
				"Heritage Subrace","Race Chassis","Living Origin":text="The selected heritage/chassis grants only its listed traits. Living Origin sets Shade size and walking speed, plus the Life Drain matching origin."
				"Rapport with Insects":text="Communicate simple ideas to insect-like beasts with Intelligence 3 or lower. This is a narrative capability; authored campaign dialogue has fixed choices, not free-form beast conversations. It does not charm or control creatures."
				"Feline Agility":text="Use Feline Agility to double speed this turn; move zero feet on a later turn to recharge."
				_:text="Core ancestry feature; see the main species rules panel."
		if feature in actions(h) or "Arm "+feature in actions(h):
			if feature not in ["Clutch Aide","Sudden Bite and Flight"]:text+=" Available: %d/%d; recovers on %s rest."%[left(h,feature),capacity(h,feature),"short or long" if feature in SHORT else "long"]
			if "Arm "+feature in actions(h):text+=" Reaction/trigger is "+("armed." if armed(h,feature) else "not armed.")
		rows.append({"name":feature,"description":text,"text":text,"tooltip":text,"status":"Active" if feature in actions(h) or "Arm "+feature in actions(h) else "Passive / contextual","source":"Open5e Tome of Heroes" if Ancestry.entry(race(h)).get("source","")=="toh" else "Open5e / campaign"})
	return rows
static func check_context(g,h):
	var context={"sunlight":bool(h.get("direct_sunlight",false))}
	var map=g.get("landscape")
	if map is Dictionary:context.vegetation=str(map.get("biome","")) in ["forest","grassland","bog","fungal"]
	if g.has_method("current_node") and g.get("campaign"):
		var node=g.current_node()
		if node is Dictionary:context.vegetation=context.get("vegetation",false) or str(node.get("biome",node.get("terrain",""))) in ["forest","grassland","bog","fungal"]
	return context
static func check_roll(g,h,skill,context={},adv=false,dis=false):
	var ctx=check_context(g,h);ctx.merge(context,true)
	adv=adv or skill_advantage(h,skill,ctx)
	dis=dis or skill_disadvantage(h,skill,ctx)
	var stat={"Athletics":0,"Acrobatics":1,"Sleight of Hand":1,"Stealth":1,"Arcana":3,"History":3,"Investigation":3,"Nature":3,"Religion":3,"Deception":5,"Intimidation":5,"Performance":5,"Persuasion":5}.get(skill,4)
	if g.has_method("lucky_d20") and h in g.units:
		var j=g.units.find(h)
		dis=dis or h.has("fire_aversion") or g.Bestiary.poisoned(h) or h.get("heat_pain",false) or (h.has("spell_fear") and g.Charms.visible(g,j,h.spell_fear))
		for caster in g.units:
			var focus=caster.get("focus",{})
			if focus.get("spell","")=="Hex" and focus.get("hex_target",-1)==j and focus.get("ability",-1)==stat:dis=true
		adv=adv or g.SpeciesCore.check_advantage(h,stat)
	var first=check_die(g,h,skill)
	var second=check_die(g,h,skill) if adv!=dis else first
	var mode=int(adv)-int(dis)
	var die=maxi(first,second) if mode>0 else mini(first,second) if mode<0 else first
	# Inspired Ingenuity changes the selected die, never spends on a discarded die.
	if has(h,"Inspired Ingenuity") and armed(h,"Inspired Ingenuity") and die<=9 and h.get("reaction",true):
		h.reaction=false;spend(h,"Inspired Ingenuity");die=10
	return {"die":die,"first":first,"second":second,"mode":mode}
static func check_die(g,h,skill):
	var combat_roll=g.has_method("lucky_d20") and h in g.units
	var die=g.lucky_d20(g.units.find(h)) if combat_roll else g.rng.randi_range(1,20)
	if die==1 and ((not combat_roll and Ancestry.entry(race(h)).get("base","")=="Halfling") or (has(h,"Charmed Curiosity") and skill in ["Stealth","Sleight of Hand","Acrobatics"])):die=g.rng.randi_range(1,20)
	return die
static func field_build(g,page,h):
	if not supported(h):return
	g.button(page,"Species field abilities",field_menu.bind(g,h))
static func field_menu(g,h):
	var d=AcceptDialog.new();d.title=h.name+" • Field abilities";g.add_child(d)
	var p=g.book_frame(d,Color("#263b35"))
	for n in exploration_actions(h):
		g.label(p,NOTES[n],14)
		if n=="Studied Insight":
			g.label(p,"Study an observed opponent for the next encounter. No benefit against an opponent you have not observed.",14)
		g.button(p,n,func():
			var context=check_context(g,h)
			context.owned_tools=h.get("pack",[]).filter(func(item):return "tools" in str(item).to_lower() or "kit" in str(item).to_lower())
			if explore(h,n,context):
				g.note(h.name+" • "+n+" prepared.");g.checkpoint();d.queue_free()
			else:g.label(p,"This environment or equipment does not meet the feature's requirements.",14))
	if has(h,"Inspired Ingenuity"):
		g.button(p,"Arm Inspired Ingenuity for next low skill roll",func():state(h).armed["Inspired Ingenuity"]=true;g.checkpoint();d.queue_free()).disabled=left(h,"Inspired Ingenuity")<=0
	if has(h,"Always Armed"):
		g.label(p,NOTES["Always Armed"],14)
		g.label(p,"Integrated: "+", ".join(h.get("integrated_weapons",[])),14)
	if base(h)=="Darakhul":g.label(p,NOTES["Hunger for Flesh"],14)
	if exploration_actions(h).is_empty():g.label(p,description(h),14)
	d.confirmed.connect(d.queue_free);g.popup_safe(d,Vector2i(650,520))
static func status_rows(h):
	var rows=[]
	if h.get("ghostly_rounds",0)>0:rows.append(["G","Ghostly Flesh","%d turns left. Flying 30 ft; nonmagical nonsilvered physical resistance. Bonus action to end early."%h.ghostly_rounds,"#b3c9ff"])
	if h.has("species_rot"):rows.append(["R","Carrier of Rot","%dd4 necrotic at turn end for %d more turns. DC %d Medicine action or magical healing removes it."%[h.species_rot.dice,h.species_rot.turns,h.species_rot.dc],"#ffa696"])
	if h.get("hunger_exhaustion",0)>0:rows.append(["H","Hunger for Flesh","Healing blocked; %d hunger exhaustion. Needs 10 lb raw meat and one hour feeding."%h.hunger_exhaustion,"#ffa696"])
	if h.get("necrotic_rebuke_rounds",0)>0:rows.append(["N","Necrotic Rebuke","Attack disadvantage through the end of your next turn.","#ffa696"])
	if h.has("clutch_help"):rows.append(["H","Clutch Aide","Next allied attack against this creature has advantage; expires at helper's next turn.","#ffa696"])
	if h.get("camouflage",false):rows.append(["C","Adaptable Camouflage","Stealth advantage in matching vegetation until next long rest.","#80e5ca"])
	if h.get("species_weapon",false):rows.append(["W","Natural weapon selected","Normal Attack uses your natural bite, claws, horns or tentacle; gear remains in your inventory.","#f6cf7d"])
	if h.has("extended_species"):
		for feature in h.extended_species.armed:
			if not h.extended_species.armed[feature] or left(h,feature)<=0:continue
			rows.append(["A",feature+" armed","%d/%d uses left. "%[left(h,feature),capacity(h,feature)]+NOTES.get(feature,""),"#f6cf7d"])
	return rows
static func tick(h,seconds):
	if h.has("makeshift_tools"):
		h.makeshift_tools.seconds=int(h.makeshift_tools.get("seconds",600))-seconds
		if h.makeshift_tools.seconds<=0:
			if h.has("pack"):h.pack.erase(h.makeshift_tools.tool);h.pack.append(h.makeshift_tools.source)
			h.erase("makeshift_tools")

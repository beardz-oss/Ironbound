extends RefCounted
# Adapted powers. Each row specifies name, range, radius, save (-1 = attack, -2 = automatic darts),
# dice, DC or attack modifier, uses per battle and effect.
const POWERS={
"Missiles":["Magic Missile",120,0,-2,3,0,2,"force",4],
"Fireball":["Fireball",120,20,1,8,16,1,"fire"],
"Skull":["Fireball",100,20,1,6,13,1,"fire"],
"Storm":["Chain Lightning",100,15,1,7,16,1,"lightning"],
"Frost":["Ray of Frost",60,0,-1,3,6,20,"slow"],
"Flame":["Fire Bolt",100,0,-1,3,6,20,"fire"],
"Curse":["Witch’s Hex",60,0,4,3,13,2,"sap"],
"Thorns":["Grasping Thorns",60,10,0,2,13,2,"slow"],
"Roots":["Crushing Roots",30,10,0,4,15,2,"slow"],
"Web":["Web Shot",30,0,-1,2,5,2,"slow"],
"Shadow":["Shadow Bolt",90,0,-1,4,8,20,"necrotic"],
"Grave":["Grave Chill",75,10,2,5,15,2,"slow"],
"Radiance":["Divine Radiance",60,10,1,4,15,2,"radiant"],
"Chorus":["Deathly Choir",30,10,4,4,15,2,"psychic"],
"Dread":["Terrifying Glare",40,0,4,2,13,2,"sap"],
"Swarm":["Swarming Insects",60,10,2,4,15,2,"poison"],
"Screech":["Stunning Screech",15,15,2,3,14,1,"sap"],
"Spines":["Needle Volley",60,5,1,2,12,3,"piercing"],
"Clay":["Slowing Pulse",20,10,4,3,15,2,"slow"],
"Spit":["Hurl Flame",60,0,-1,3,6,4,"fire"],
"Rot":["Rotting Breath",15,5,2,2,12,1,"poison"]}
const BOOK={
"Strahd von Zarovich":["Fireball","Grave","Shadow"],"Mad Mage":["Storm","Fireball","Frost"],
"Exethanter":["Storm","Grave","Shadow"],"Arcanaloth":["Fireball","Storm","Shadow"],
"Night Hag":["Curse","Frost","Missiles"],"Barovian Witch":["Curse","Flame"],"Baba Lysaga":["Fireball","Swarm","Shadow"],
"Flameskull":["Skull","Flame","Missiles"],"Druid":["Thorns","Flame"],"Cult Fanatic":["Curse","Frost"],
"The Abbot":["Radiance"],"Rahadin":["Chorus"],"Scarecrow":["Dread"],"Vrock":["Screech"],
"Wintersplinter":["Roots"],"Vine Blight":["Thorns"],"Needle Blight":["Spines"],"Giant Spider":["Web"],
"Amber Golem":["Clay"],"Izek Strazni":["Spit"],"Dretch":["Rot"],"Creeping Hut":["Roots"]}
const EXTRA={
"Revenant":["multi","regen"],"Werewolf":["multi","pack"],"Kiril":["multi","pack"],"Vampire Spawn":["regen","multi"],
"Strahd von Zarovich":["multi"],"Flesh Golem":["multi"],"Amber Golem":["multi"],"Roc":["multi"],
"Strahd Zombie":["fortitude"],"Rahadin":["multi","parry"],"Phantom Warrior":["parry"],
"Lorghoth":["multi"],"Wintersplinter":["multi"],"Gargoyle":["multi"],"The Abbot":["multi"],
"Guard":["parry"],"Izek Strazni":["multi"],"Animated Armor":["parry"],"Berserker":["multi"]}
const ESCORT={"Druid":"Twig Blight","Night Hag":"Dretch","Strahd von Zarovich":"Vampire Spawn","Giant Spider":"Giant Spider","Vine Blight":"Needle Blight","Werewolf":"Wolf","Dire Wolf":"Wolf","Kiril":"Wolf","Guard":"Guard","Izek Strazni":"Guard","Baba Lysaga":"Scarecrow","Vrock":"Dretch","Cult Fanatic":"Guard","Barovian Witch":"Dretch","Wolf":"Wolf","Wintersplinter":"Vine Blight","Mongrelfolk":"Mongrelfolk","Scarecrow":"Twig Blight","Animated Armor":"Animated Armor","Gargoyle":"Gargoyle","Vampire Spawn":"Strahd Zombie","Flameskull":"Skeleton","Ghast":"Ghoul","Specter":"Shadow"}

static func reinforce(g):
	var key=g.module_encounter
	if g.campaign.get("module","")=="strahd" and key in ["final0","crypt_guard"]:return
	if key.begins_with("boss_") or key.begins_with("roam_") or key.begins_with("ward_") or key=="hunter_trail":return
	var e=g.encounter_rules()
	if e.has("tiles") or key in ["room_11","room_14","room_28","room_29","room_31","room_34","doru1","mage1","roc1","room_3","room_15","cult0","cult1","owlbear"]:return
	for extra in g.rules().get("reinforce",{}).get(key,[]):g.roster.append(extra)
	if not g.rules().get("escalate",false):return
	var level=0
	for h in g.heroes:level+=int(h.level)
	level=floori(level/float(maxi(1,g.heroes.size())))
	var key_kind=g.roster[0]
	var escort=ESCORT.get(key_kind,"Skeleton")
	if key=="room_O2":escort="Dretch"
	if key=="final0":escort="Dire Wolf"
	if key in ["room_29","room_31","room_34"]:escort="Strahd Zombie"
	if level<=1 and g.roster.size()>=2:return
	g.roster.append(escort)
	if level>=6 and g.roster.size()<5:g.roster.append(escort)
	if level>=10 and g.roster.size()<5:g.roster.append(escort)

static func setup(g,u,i):
	var k=u.get("kind","")
	# Some compact NPC records only store AC. Never infer metal from AC alone.
	var suits={"Knight":"Plate","Guard":"Chain shirt","Veteran":"Splint mail","Hobgoblin Warrior":"Chain mail","Hobgoblin Captain":"Half plate","Hobgoblin Warlord":"Plate","Death Knight":"Plate","Animated Armor":"Plate"}
	if k in suits and not u.has("metal_armor"):u.metal_armor=suits[k]
	if k=="Flameskull" and not u.has("interrupts"):u.interrupts={"Shield":2}
	if k in ["Archmage","Mad Mage","Exethanter","Arcanaloth","Lich"] and not u.has("interrupts"):u.interrupts={"Counterspell":2,"Shield":2}
	u.traits_list=u.get("traits_list",[]).duplicate()
	for tag in ([] if u.has("revised") else EXTRA.get(k,[])):
		if tag not in u.traits_list:u.traits_list.append(tag)
	if not g.skirmish.active and k in ["Vampire","Vampire Spawn","Revenant"]:u.radiant_stops_regen=true
	if g.adventure_battle and g.is_data_module():
		u.reinforcement=i-g.heroes.size()>=g.encounter_rules().monsters.size()
		# The second wave's last spawn protects the Sunsword. Keep its
		# normal token, regeneration and melee attacks, plus a ranged threat.
		if g.module_encounter.begins_with("ward_2_") and i==g.units.size()-1 and k=="Vampire Spawn":
			u.name="The Dusk Warden"
			u.powers=["Grave","Shadow"]
			u.max_hp=maxi(82,int(u.max_hp))
			u.hp=u.max_hp
		if g.rules().get("boost_hp",false) or g.encounter_rules().get("boost_hp",false):
			u.max_hp=ceili(u.max_hp*1.2)
			u.hp=u.max_hp

static func plan(g,idx,origin=null,pressure=null):
	var u=g.units[idx]
	var kind=u.get("kind","")
	if origin==null:origin=u.pos
	if pressure==null:pressure=g.threatened(idx)
	var stock=u.get("power_uses",{})
	var best={}
	for code in u.get("powers",BOOK.get(kind,[])):
		if str(code).to_lower() in ["counterspell","shield","hellish rebuke","feather fall"]:continue
		var p=u.get("abilities",{}).get(code,POWERS.get(code))
		if not p or stock.get(code,0)>=p[6]:continue
		var sides=int(p[8]) if p.size()>8 else 6
		var mean=p[4]*(sides+1)*0.5
		var element=g.attack_profile(idx,p[0],"power",p[7]).element
		for i in g.heroes.size():
			var h=g.units[i]
			if h.hp<=0 or g.Stealth.unseen(g,i,idx) or g.Stealth.unseen(g,i,idx,null,origin) or g.unit_distance(idx,i,origin,h.pos)>p[1] or not g.visible_between(origin,h.pos):continue
			if p[2]==0 and (p[3]==-2 or (p[3]>=0 and g.Magic.ALL.has(p[0]))) and g.Stealth.sense(g,idx,i,null,origin)!="Blindsight" and (g.Charms.blind(u) or g.fog_between(origin,h.pos)):continue
			var targets=[i]
			var unsafe=false
			if p[2]>0:
				for j in g.units.size():
					var t=g.units[j]
					var pos=origin if j==idx else t.pos
					if j==i or not g.present(j) or t.hp<=0 or g.distance_ft(pos,h.pos)>p[2] or not g.visible_between(h.pos,pos):continue
					if not t.hero:
						if code in ["Fireball","Skull","Thorns","Spines","Swarm"] or u.get("abilities",{}).has(code) and code!="Chain Lightning":
							unsafe=true
							break
					elif not g.Stealth.unseen(g,j,idx,null,origin):targets.append(j)
			if unsafe:continue
			var score=0.0
			for j in targets:
				var t=g.units[j]
				var value=mean*g.Planner.multiplier(g,t,element)
				if p[3]==-2:
					if t.get("shielded",false):continue
					value+=p[4]*g.Planner.multiplier(g,t,"force")
				elif p[3]==-1:
					var adv=u.hidden or t.get("reckless",false) or t.get("restrained",false)
					var dis=pressure or t.dodging or u.sap or u.prone or t.prone and g.unit_distance(idx,j,origin,t.pos)>5
					value*=g.Planner.chance(t,p[5],g.cover_between(origin,t.pos,idx),adv,dis)
				else:
					var save=clampf((21.0+g.saving_bonus(j,p[3],true)-p[5])/20.0,0,1)
					if p[3]==1 and t.get("haste",false):save=1.0-(1.0-save)*(1.0-save)
					var evasion=p[3]==1 and g.class_index(j) in [3,8] and t.level>=7
					value*=(0.5*(1.0-save) if evasion else 1.0-0.5*save)
				if p[7] in ["slow","sap"] and not t.get(p[7],false):value*=1.12
				score+=g.Planner.priority(g,j,value)
			if score>best.get("score",0.0):
				best={"mode":"power","code":code,"targets":targets,"score":score}
	return best

static func cast(g,idx,epoch,chosen={}):
	var layer=g.Aoe.scope(g)
	var value=await _cast(g,idx,epoch,chosen)
	g.Aoe.close(layer)
	return value

static func _cast(g,idx,epoch,chosen={}):
	var a=g.units[idx]
	if a.hero or a.hp<=0 or a.actions_left<1:return false
	var action=plan(g,idx) if chosen.is_empty() else chosen
	if action.is_empty():return false
	var code=action.code
	var p=a.get("abilities",{}).get(code,POWERS.get(code))
	if not a.has("power_uses"):a.power_uses={}
	a.power_uses[code]=a.power_uses.get(code,0)+1
	a.actions_left=0
	a.acted=true
	var target=action.targets[0]
	var who=g.units[target].name if action.targets.size()==1 else "%d targets"%action.targets.size()
	var test="Attack %+d"%p[5] if p[3]<0 else "%s save • DC %d"%[["STR","DEX","CON","INT","WIS","CHA"][p[3]],p[5]]
	if p[3]==-2:test="%d automatic darts"%p[4]
	await g.announce(idx,p[0],epoch,who+"   /   "+test)
	if epoch!=g.generation:return true
	if g.Magic.ALL.has(p[0]) or p[3]==-2 or code in ["Curse","Shadow","Grave","Swarm"] or code in a.get("spell_powers",[]):
		if g.Craft.gesture(g,a,p[0]):
			a.power_uses[code]-=1
			return true
		if await g.Reactions.counter(g,idx,p[0],epoch):
			a.power_uses[code]-=1
			return true
		if epoch!=g.generation:return true
	var magical=g.Magic.ALL.has(p[0]) or p[3]==-2 or code in a.get("spell_powers",[])
	var rank=g.Magic.ALL.get(p[0],{}).get("l",1)
	if magical and p[2]==0 and g.Hazards.blocked(g,a.pos,rank,g.units[target].pos,true):return true
	var dice=int(p[4])
	var hit=true
	var seen=not g.Stealth.unseen(g,idx,target) and not g.fog_between(a.pos,g.units[target].pos) and not g.units[target].has("flash_by")
	if g.Magic.ALL.has(p[0]):g.Stealth.cast(g,a,p[0])
	elif p[0] in ["Stunning Screech","Deathly Choir","Rotting Breath","Thunderous Roar"] or "roar" in p[0].to_lower():g.Stealth.reveal(g,a,p[0])
	if p[3]==-2:
		var blocked=await g.Triggers.missiles(g,idx,target,dice,epoch)
		if epoch!=g.generation:return true
		var recipient=g.units[target]
		for ray in dice:
			if recipient.hp<=0 or a.hp<=0:break
			await g.spell_effect("Magic Missile",a.pos,recipient.pos,[],epoch)
			if epoch!=g.generation:return true
			if blocked:continue
			var die=g.rng.randi_range(1,4)
			await g.Damage.play(g,epoch,"Magic Missile  %d/%d"%[ray+1,dice],recipient.pos,[[4,die]],die+1,false,{"quick":true})
			if epoch!=g.generation:return true
			await g.wizard_damage(target,g.element_damage(recipient,"force",die+1),false,epoch,true,p[0],idx)
			if epoch!=g.generation:return true
		return true
	if p[3]==-1:
		var roll=await g.visible_attack(idx,target,p[0],p[5],true,p[1],epoch)
		if epoch!=g.generation or roll.is_empty():return true
		hit=roll.hit
		if roll.critical:dice*=2
	# Unseen creatures can be caught in a blast. Do not use their
	# location to aim, select the area or estimate its tactical value.
	if p[2]>0 and p[3]>=0 and p[0]!="Chain Lightning":
		for j in g.heroes.size():
			var h=g.units[j]
			if not g.Stealth.unseen(g,j,idx) or not g.present(j) or h.hp<=0 or j in action.targets:continue
			if g.distance_ft(h.pos,g.units[target].pos)<=p[2] and g.visible_between(g.units[target].pos,h.pos):action.targets.append(j)
	if magical and p[2]>0:
		action.targets=action.targets.filter(func(k):return not g.Hazards.blocked(g,a.pos,rank,g.units[k].pos,true))
		if not action.targets:return true
	var art=g.attack_profile(idx,p[0],"power",p[7])
	var tiles=g.Aoe.monster_cells(g,idx,target,p,action.targets,rank,magical)
	await g.MonsterFX.run(g,art,idx,target,epoch,hit,action.targets,tiles)
	if epoch!=g.generation or not hit:return true
	var pool=[]
	var sides=int(p[8]) if p.size()>8 else 6
	var damage=g.Magic.dice(g,dice,sides,pool)
	await g.Damage.play(g,epoch,p[0],g.units[target].pos,pool,damage,dice>p[4],{"shared":p[3]>=0})
	if epoch!=g.generation:return true
	for i in action.targets:
		var t=g.units[i]
		var amount=damage
		var saved=false
		var rope=code=="Entangling Rope" and a.get("kind","")=="Erinyes"
		if p[3]>=0:
			var bonus=g.saving_bonus(i,p[3])+g.SiegeHeight.save_cover(g,g.units[target].pos if p[2]>0 else a.pos,i,p[3])
			var trace={"who":i,"area":true,"element":art.element}
			var die=g.Focus.save_die(g,i,p[3],false,trace)
			saved=die>0 and die+bonus>=p[5]
			var title=p[0]+" • "+["STR","DEX","CON","INT","WIS","CHA"][p[3]]+" save"
			var dodge=p[3]==1 and g.class_index(i) in [3,8] and t.level>=7
			var feedback=g.Effects.damage_result(saved,dodge)
			if rope:
				feedback={"tag":"SAVED","detail":"Avoided the rope and all its damage."} if saved else {"tag":"RESTRAINED","detail":"Cannot move. Attacks have disadvantage. Attackers have advantage. Use Break Rope (DC 16 STR)."}
			elif p[7] in ["slow","sap"]:
				var penalty=g.Effects.penalty_result(t,p[7],p[0],saved)
				penalty.detail+=" "+feedback.detail
				feedback=penalty
			await g.check_animation(t.pos,die+bonus,p[5],bonus,epoch,title,feedback,trace)
			if epoch!=g.generation:return true
			if saved and not rope:
				amount=g.adjust(t,"Evasion" if dodge else "Saved",amount,0 if dodge else floori(amount*.5))
			elif dodge:amount=g.adjust(t,"Evasion",amount,floori(amount*.5))
		if rope:
			if saved:amount=0
			else:
				t.entangled_rope=true
				t.restrained=true
		if p[3]==-1:
			if await g.Triggers.dodge(g,i,p[0],seen,epoch):amount=g.adjust(t,"Uncanny Dodge",amount,floori(amount*.5))
			if epoch!=g.generation:return true
		amount=g.element_damage(t,art.element,amount)
		if not saved and p[7] in ["slow","sap"]:
			if p[3]<0:
				var result=g.Effects.penalty_result(t,p[7],p[0],false)
				g.combat_note("%s • %s • %s • %s"%[t.name,p[0],result.tag,result.detail],"status")
				g.Effects.burst(g.arena,t,result.tag,false)
			g.Effects.apply_penalty(t,p[7],p[0])
		await g.wizard_damage(i,amount,dice>p[4],epoch,true,p[0],idx,art.element=="radiant")
		if epoch!=g.generation:return true
	return true

static func poison(g,idx,target,epoch):
	var dc=g.units[idx].poison_dc
	var t=g.units[target]
	await g.announce(idx,"Poison",epoch,t.name+" • CON save • DC "+str(dc),1.2)
	if epoch!=g.generation:return
	var bonus=g.saving_bonus(target,2)
	var trace={"condition":"poisoned"}
	var die=g.Focus.save_die(g,target,2,false,trace)
	var saved=die+bonus>=dc
	var warded=g.Wild.ward(t)!=""
	var result={"tag":"SAVED","detail":"Avoided poison and its attack disadvantage."}
	if not saved:
		var duration="Repeat the DC 16 CON save at turn end for up to 10 turns." if dc==16 else "Lasts until cured or combat ends."
		result={"tag":"POISONED","detail":"Disadvantage on all attack rolls. "+duration}
		if warded:result={"tag":"WARDED","detail":"Nature’s Ward prevents the poison. No attack penalty.","good":true}
	await g.check_animation(t.pos,die+bonus,dc,bonus,epoch,"Poison • CON save",result,trace)
	if epoch!=g.generation or saved or warded:return
	t.poisoned=true
	t.poison_turns=10 if dc==16 else -1

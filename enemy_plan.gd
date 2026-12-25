extends RefCounted

# Only count ranged repetitions when the stat block actually allows them.
# A monster that repeats its sword attack need not be able to repeat a spell.
const COUNTS={"two":2,"three":3,"four":4,"five":5,"six":6}
static func prepare(m,source):
	preload("res://impact.gd").source_traits(m,source)
	if m.kind=="Erinyes":
		var book=source.get("document","")
		if book=="a5e-mm":m.melee=["Longsword",1,8,8,4]
		m.strikes=3
		if m.ranged_attack:m.ranged_strikes=3
		if "parry" not in m.traits_list:m.traits_list.append("parry")
		m.parry_bonus=4
		if m.ranged_attack:m.poison_dc=16 if book=="bfrd" else 14
		m.rider={"a5e-mm":[4,6,"poison"],"bfrd":[4,8,"poison"],"srd-2014":[3,8,"poison"],"srd-2024":[2,10,"necrotic"]}.get(book,[])
		return
	read_attacks(m,source)
	if not m.ranged_attack or "multi" not in m.traits_list:return
	var weapon=m.ranged_attack[0].to_lower()
	var blade=m.melee[0].to_lower()
	for action in source.get("actions",[]):
		if action.name.to_lower()!="multiattack":continue
		var text=str(action.get("desc","")).to_lower().replace("*","").replace("_","")
		for word in COUNTS:
			var times=COUNTS[word]
			var phrase="makes "+word+" "
			var either=phrase+"attacks." in text or text.ends_with(phrase+"attacks") or phrase+"weapon attacks." in text
			var both=phrase+blade+" or "+weapon in text or phrase+weapon+" or "+blade in text
			if either or both or "in any combination" in text and weapon in text and phrase in text:
				m.ranged_strikes=times
				m.strikes=times
				return
			if word+" "+weapon+" attack" in text or word+" attacks with its "+weapon in text or word+" ranged attacks" in text:
				m.ranged_strikes=times
				if blade==weapon and word+" "+weapon+" attack" in text:m.strikes=times
				elif blade not in text and "melee" not in text:m.strikes=1
				return

# Use unconditional damage printed directly after the hit. Effects that
# depend on a separate save or another trigger stay in their own handlers.
static func read_attacks(m,source):
	var text=""
	var claw={}
	var riders={}
	var weapons=[m.melee[0]]
	if m.ranged_attack:weapons.append(m.ranged_attack[0])
	for action in source.get("actions",[]):
		var title=action.name
		var desc=str(action.get("desc","")).to_lower().replace("*","").replace("_","")
		if title=="Multiattack":
			text=desc
			continue
		if title not in weapons and not (title=="Claw" and weapons[0]=="Bite"):continue
		if title=="Claw" and weapons[0]=="Bite" and action.get("attacks",[]):
			var data=action.attacks[0]
			var bonus=data.get("damage_bonus")
			if bonus==null and ("+ "+str(m.melee[4])+")" in desc or "+"+str(m.melee[4])+")" in desc):bonus=m.melee[4]
			if data.get("damage_die_count") and data.get("damage_die_type") and data.get("to_hit_mod")!=null and bonus!=null:
				claw={"name":title,"dice":int(data.damage_die_count),"sides":int(str(data.damage_die_type).to_lower().trim_prefix("d")),"bonus":int(data.to_hit_mod),"damage":int(bonus),"normal":5,"long":5}
		if "damage plus " not in desc:continue
		var tail=desc.get_slice("damage plus ",1).strip_edges()
		var pair=tail.get_slice("(",1).get_slice(")",0).split("d")
		var element=tail.get_slice(")",1).strip_edges().get_slice(" ",0)
		if pair.size()!=2 or not pair[0].is_valid_int() or not pair[1].is_valid_int():continue
		if element not in ["acid","cold","fire","force","lightning","necrotic","poison","psychic","radiant","thunder","piercing","slashing","bludgeoning"]:continue
		if int(pair[0])<=0 or int(pair[1])<=0:continue
		riders[title]=[int(pair[0]),int(pair[1]),element]
	if claw and ("two claw attacks" in text or "twice with its claws" in text or "two with its claws" in text) and "bite" in text:
		m.follow_claw=claw
		m.strikes=3
	if riders:m.riders=riders

static func rider_for(u,title):
	return u.get("riders",{}).get(title,u.get("rider",[]))

static func multiplier(g,t,element):
	var defense=t.get("defenses",[[],[],[]])
	if element in defense[0]:return 0.0
	var reduced=element in defense[1] or t.get("rage",false) and element in g.AttackArt.PHYSICAL
	if element=="fire" and t.hero and g.Ancestry.entry(t.race).get("base","")=="Dragonborn":reduced=true
	return (0.5 if reduced else 1.0)*(2.0 if element in defense[2] else 1.0)

static func chance(t,bonus,cover,adv,dis):
	var ac=t.ac+cover+int(t.get("guard",0))+5*int(t.get("shielded",false))
	var p=clampf((21.0+bonus-ac)/20.0,0.05,0.95)
	if adv and not dis:return p*(2.0-p)
	if dis and not adv:return p*p
	return p

static func priority(g,j,damage):
	var t=g.units[j]
	var finish=0.12 if damage>=t.hp else 0.0
	return damage*(1.0+finish+0.07*int(t.has("focus"))+0.035*(1.0-float(t.hp)/maxi(1,t.max_hp)))

static func exposed(g,idx,pos,enemies):
	if g.units[idx].flying:return false
	for j in enemies:
		var h=g.units[j]
		if not h.flying and g.unit_distance(idx,j,pos,h.pos)==5 and g.visible_between(pos,h.pos) and not g.fog_between(pos,h.pos):return true
	return false

static func provokes(g,idx,route):
	var u=g.units[idx]
	if u.flying or u.disengaged:return false
	var prev=u.pos
	for cell in route:
		if not g.threats(idx,prev,cell).is_empty():return true
		prev=cell
	return false

static func weapon(g,idx,ranged):
	var u=g.units[idx]
	var w=u.get("ranged_attack",["Shortbow",1,6,4,2,80,320]) if ranged else u.get("melee",["Scimitar",1,6,4,2])
	if not w:return {}
	if u.ranged!=ranged or u.equipment["Main hand"]!=w[0]:
		if u.other_spent or not u.pack.has(w[0]):return {}
	var art=g.attack_profile(idx,w[0],"ranged" if ranged else "melee")
	var n=int(u.get("ranged_strikes",1) if ranged else u.get("strikes",2 if g.has_trait(idx,"multi") else 1))
	if ranged and w[0] in ["Javelin","Handaxe"]:n=1
	return {"data":w,"n":n,"element":art.element,"ranged":ranged}

static func projected(g,idx,j,pos,w,dist,pressure):
	var t=g.units[j]
	var u=g.units[idx]
	var d=w.data
	var cover=g.cover_between(pos,t.pos,idx) if w.ranged else g.SiegeHeight.cover(g,pos,t.pos)
	var fog=not g.fog.is_empty() and g.fog_between(pos,t.pos)
	var adv=fog or g.ControlMagic.helpless(t) or u.get("revised","")=="Berserker" and u.hp*2<=u.max_hp or t.get("reckless",false) or t.get("restrained",false) or t.prone and dist==5
	if not w.ranged and g.flank_from(idx,j,pos):adv=true
	var support=g.ally_near_target(idx,j)
	if g.has_trait(idx,"pack") and support:adv=true
	var dis=fog or u.has("fire_aversion") or g.Bestiary.poisoned(u) or g.Charms.blind(u) or t.dodging or u.prone or t.prone and dist>5 or w.ranged and (pressure or dist>d[5])
	if u.get("fear",-1)>=0 and g.units[u.fear].hp>0 and g.visible_between(pos,g.units[u.fear].pos):dis=true
	var base=(d[1]*(d[2]+1)*0.5+d[4])*multiplier(g,t,w.element)
	var r=rider_for(u,d[0])
	if r:
		base+=r[0]*(r[1]+1)*0.5*multiplier(g,t,r[2])
	if g.has_trait(idx,"martial") and support:base+=7
	var first=chance(t,d[3],cover,adv or u.hidden,dis or u.sap)
	var repeat_damage=base
	var repeat_bonus=d[3]
	if not w.ranged and u.has("follow_claw"):
		var claw=u.follow_claw
		repeat_bonus=claw.bonus
		repeat_damage=(claw.dice*(claw.sides+1)*0.5+claw.damage)*multiplier(g,t,"slashing")
		var extra=rider_for(u,claw.name)
		if extra:repeat_damage+=extra[0]*(extra[1]+1)*0.5*multiplier(g,t,extra[2])
	var expected=base*first+repeat_damage*(w.n-1)*chance(t,repeat_bonus,cover,adv,dis)
	if g.is_goblin(idx) and (adv or u.hidden) and not (dis or u.sap):expected+=2.5*first
	if dist<=5 and g.ControlMagic.helpless(t):expected*=1.7
	if not w.ranged:expected=g.Bestiary.weight(g,idx,j,dist,expected,first)
	return priority(g,j,expected)

# Build shortlists for firing lines and area effects. Check every reachable
# landing square for melee, including flanks behind the intended target.
static func choose(g,idx,routes,enemies):
	var u=g.units[idx]
	var blade=weapon(g,idx,false)
	var bow=weapon(g,idx,true)
	var nimble=g.is_goblin(idx)
	var skirmisher=nimble or u.max_hp<=16 and not g.has_trait(idx,"pack") or bow and bow.n>1 and (not blade or blade.n==1)
	var erinyes=u.get("kind","")=="Erinyes"
	var best={"score":-1.0,"mode":"advance","path":[]}
	var has_powers=not u.get("powers",g.Tactics.BOOK.get(u.get("kind",""),[])).is_empty()
	var breath=g.has_trait(idx,"breath") and u.breath_ready
	var magic_cells={u.pos:true}
	var danger={}
	var dive={}
	for j in enemies:
		var t=g.units[j]
		var shots=[]
		var nearest_cast={}
		var angles={}
		var origin_dist=g.unit_distance(idx,j,u.pos,t.pos)
		if u.get("revised","")=="Giant Spider" and not u.get("web_used",false) and origin_dist>5 and origin_dist<=60 and g.visible_between(u.pos,t.pos) and not t.get("restrained",false) and "restrained" not in g.ControlMagic.immunities(t):
			var value=12.0-0.35*g.saving_bonus(j,1,true)+3*int(t.has("focus"))
			if value>best.score:best={"mode":"web","score":value,"target":j,"path":[]}
		for pos in routes:
			var route=routes[pos]
			if g.Stealth.unseen(g,j,idx,null,pos):continue
			var dist=g.unit_distance(idx,j,pos,t.pos)
			if blade and dist<=u.get("reach",5) and not t.flying and (not u.flying or g.ground_clear(idx,pos)) and g.visible_between(pos,t.pos):
				var score=projected(g,idx,j,pos,blade,dist,false)*(1.0 if skirmisher else 1.08)
				if score>0:
					if not danger.has(pos):danger[pos]=not nimble and provokes(g,idx,route.path)
					score*=0.66 if danger[pos] else 1.0
					score-=route.cost*0.001
					var candidate={"mode":"melee","score":score,"target":j,"path":route.path,"count":blade.n}
					if score>best.score:best=candidate
					if erinyes and score>dive.get("score",-1):dive=candidate
			if not (bow and dist<=bow.data[6] or has_powers or breath):continue
			if not g.visible_between(pos,t.pos):continue
			if has_powers or breath:
				if not nearest_cast or route.cost<nearest_cast.cost:nearest_cast={"pos":pos,"cost":route.cost}
				var a=roundi(Vector2(pos-t.pos).angle()*8.0/PI)
				if not angles.has(a) or dist<angles[a].dist:angles[a]={"dist":dist,"pos":pos}
			if bow and dist<=bow.data[6]:
				var weight=route.cost*0.015
				if u.hidden and pos!=u.pos:weight+=12
				if dist>bow.data[5]:weight+=40
				if skirmisher:weight-=minf(dist,40)*0.03
				else:weight+=dist*0.025
				if dist<=5 and not u.flying:weight+=35
				shots.append([weight,pos,dist])
		if nearest_cast:magic_cells[nearest_cast.pos]=true
		for a in angles.values():magic_cells[a.pos]=true
		shots.sort_custom(func(a,b):return a[0]<b[0])
		var tested=0
		for row in shots:
			var pos=row[1]
			var route=routes[pos]
			var pressure=exposed(g,idx,pos,enemies)
			if not danger.has(pos):danger[pos]=not nimble and provokes(g,idx,route.path)
			var score=projected(g,idx,j,pos,bow,row[2],pressure)
			score*=1.16 if skirmisher and not pressure else 1.0
			score*=0.66 if danger[pos] else 1.0
			score-=row[0]*0.01
			if score>best.score:
				best={"mode":"ranged","score":score,"target":j,"path":route.path,"count":bow.n}
			tested+=1
			if tested>=10:break
	# The erinyes presses the attack whenever it can actually land and strike.
	if dive:return dive
	if has_powers or breath:
		for pos in magic_cells:
			var route=routes[pos]
			var pressure=exposed(g,idx,pos,enemies)
			for action in [g.Tactics.plan(g,idx,pos,pressure) if has_powers else {},breath_option(g,idx,pos,enemies) if breath else {}]:
				if not action:continue
				if not danger.has(pos):danger[pos]=not nimble and provokes(g,idx,route.path)
				action.score=action.score*(0.66 if danger[pos] else 1.0)-route.cost*0.001
				if action.score>best.score:
					action.path=route.path
					best=action
	return best

static func in_cone(g,idx,pos,axis,cell):
	var u=g.units[idx]
	var delta=Vector2(cell)+Vector2.ONE*0.5-(Vector2(pos)+Vector2.ONE*u.footprint*0.5)
	var forward=delta.dot(axis)
	return forward>0 and forward<=u.breath_range/5.0+u.footprint*0.5 and absf(delta.cross(axis))<=(0.5 if u.get("breath_line",false) else forward*0.5) and g.visible_between(pos,cell)

static func breath_option(g,idx,pos,enemies):
	var u=g.units[idx]
	var origin=Vector2(pos)+Vector2.ONE*u.footprint*0.5
	var best={}
	var avg=u.breath_dice*(u.breath_sides+1)*0.5
	var element=g.attack_profile(idx,u.breath_name,"breath").element
	for j in enemies:
		var axis=(Vector2(g.units[j].pos)+Vector2.ONE*0.5-origin).normalized()
		var score=0.0
		for k in g.units.size():
			var t=g.units[k]
			if k==idx or not g.present(k) or t.hp<=0:continue
			if not g.footprint_cells(k,t.pos).any(func(c):return in_cone(g,idx,pos,axis,c)):continue
			if not t.hero:
				score=-1.0
				break
			if g.Stealth.unseen(g,k,idx,null,pos):continue
			var save=clampf((21.0+g.saving_bonus(k,u.breath_stat,true)-u.breath_dc)/20.0,0,1)
			if u.breath_stat==1 and g.units[k].get("haste",false):save=1.0-(1.0-save)*(1.0-save)
			score+=priority(g,k,avg*(1.0-save*0.5)*multiplier(g,t,element))
		if score>best.get("score",0):best={"mode":"breath","score":score,"target":j}
	return best

static func hazardous(g):
	return g.units.any(func(h):return h.get("focus",{}).get("spell","") in ["Spike Growth","Wall of Fire","Cloudkill"] or not h.get("slicks",[]).is_empty())

# Compute a second shortest path tree. Merely discarding dangerous paths
# would miss longer safe routes to the very same destination.
static func safe_routes(g,idx,limit):
	var routes=g.paths(idx,limit,true)
	routes[g.units[idx].pos]={"path":[],"cost":0}
	for p in routes.keys():
		if g.Hazards.dangerous(g,idx,p,true) or g.Zones.known_thorns(g,idx,p):routes.erase(p)
	return routes

static func approach(g,idx,enemies,detour=true):
	var u=g.units[idx]
	var limit=u.remaining+g.effective_speed(idx)
	if limit<=0:return []
	var best=INF
	var route=[]
	# Look past the current movement budget, so a detour around a wall can
	# begin by moving away from the party. Only move as far as Dash allows.
	var avoid=detour and hazardous(g)
	var steps=g.paths(idx,5*(g.map_size.x+g.map_size.y),avoid)
	for pos in steps:
		var move=steps[pos]
		if avoid and g.Hazards.dangerous(g,idx,pos,true):continue
		for j in enemies:
			var d=g.unit_distance(idx,j,pos,g.units[j].pos)
			var rank=d*1000+move.cost
			if rank>=best:continue
			if u.flying and not g.ground_clear(idx,pos):continue
			if d==5 and not g.visible_between(pos,g.units[j].pos):continue
			best=rank
			route=move.path
	if avoid and best>=10000:
		# A complete barrier can still be crossed if there is no way around.
		return approach(g,idx,enemies,false)
	var travel=[]
	for cell in route:
		limit-=g.step_cost(idx,cell)
		if limit<0:break
		travel.append(cell)
	if avoid:
		while travel.size()>1 and g.Hazards.dangerous(g,idx,travel.back(),true):travel.pop_back()
	return travel

static func move(g,idx,path,epoch):
	if not path:return
	var u=g.units[idx]
	if provokes(g,idx,path):
		if g.is_goblin(idx):await g.nimble_disengage(idx)
		elif u.get("revised","")=="Vampire Spawn" and free_bonus(u):
			u.bonus_spent=true
			u.disengaged=true
			g.combat_note(u.name+" • Deathless Agility • Disengage (bonus action).","status")
			await g.announce(idx,"Deathless Agility",epoch,"Disengage",.65)
		if epoch!=g.generation:return
	await g.move_route(idx,path,epoch)

static func free_bonus(u):
	return not (u.bonus_spent or u.get("spell_slow",false) or u.get("incapacitated",false) or u.get("lethargy",false))

static func shadow_hide(g,idx,epoch):
	var u=g.units[idx]
	if u.get("revised","")!="Shadow" or not free_bonus(u):return
	# Lighting is encounter-wide here. Fog alone is not darkness.
	var dark=g.adventure_battle and (g.module_encounter in ["room_31","room_K15","roam_watch"] or g.module_encounter.begins_with("room_Crypt "))
	if not dark and g.encounter_rules().get("light","") not in ["dim","dark"]:return
	if not g.can_hide(idx):return
	u.bonus_spent=true
	g.combat_note(u.name+" • Shadow Stealth • Hide (bonus action).","status")
	await g.announce(idx,"Shadow Stealth",epoch,"Hide",.65)
	if epoch==g.generation:await g.attempt_hide(idx)

static func retreat(g,idx,epoch,enemies):
	var u=g.units[idx]
	if u.remaining<=0 or not enemies:return
	var route=[]
	var top=-INF
	var options=safe_routes(g,idx,u.remaining) if hazardous(g) else g.paths(idx,u.remaining)
	if not g.Hazards.dangerous(g,idx,u.pos,true):options[u.pos]={"path":[],"cost":0}
	for pos in options:
		var nearest=999
		var concealed=true
		var cover=0
		for j in enemies:
			var h=g.units[j]
			var d=g.unit_distance(idx,j,pos,h.pos)
			nearest=mini(nearest,d)
			if not g.visible_between(pos,h.pos):continue
			if g.fog_between(pos,h.pos) and int(h.get("blindsight",0))<d:continue
			concealed=false
			if not cover and g.cover_between(pos,h.pos,idx)>0:cover=1
		var score=mini(45,nearest)+cover*9+int(concealed)*25-options[pos].cost*0.01
		if nearest<=5:score-=40
		if score>top:
			top=score
			route=options[pos].path
	await move(g,idx,route,epoch)

static func live_targets(g,idx=-1):
	return g.Stealth.seen_foes(g,g.order[g.turn] if idx<0 else idx)

static func follow_up(g,idx,epoch):
	var u=g.units[idx]
	var enemies=live_targets(g,idx)
	if u.remaining<5 or not enemies:return -1
	var options=g.paths(idx,u.remaining)
	var best={}
	for cell in options:
		var path=options[cell]
		for j in enemies:
			var t=g.units[j]
			if t.flying or g.unit_distance(idx,j,cell,t.pos)!=5 or not g.visible_between(cell,t.pos):continue
			if path.cost>=best.get("cost",10000) or provokes(g,idx,path.path):continue
			best={"cost":path.cost,"target":j,"path":path.path}
	if not best:return -1
	await move(g,idx,best.path,epoch)
	if epoch!=g.generation or not g.legal_attack(idx,best.target):return -1
	return best.target

static func play(g,idx,epoch):
	var u=g.units[idx]
	var enemies=live_targets(g,idx)
	if not enemies or u.hp<=0 or u.actions_left<=0:return
	if u.get("fly_speed",0)>u.speed and not (u.flying or u.prone or u.get("restrained",false) or g.threatened(idx)):
		var spent=maxi(0,u.turn_speed-u.remaining)
		u.flying=true
		u.erase("aura_base")
		u.turn_speed=maxi(0,u.fly_speed-10*int(u.get("slow_active",false)))
		if u.get("spell_slow",false):u.turn_speed=floori(u.turn_speed*.5)
		u.remaining=maxi(0,u.turn_speed-spent)
		g.Zones.update_speed(g,idx)
		g.combat_note(u.name+" takes flight.", "status")
	await shadow_hide(g,idx,epoch)
	if epoch!=g.generation or g.finished:return
	var routes=g.paths(idx,u.remaining)
	routes[u.pos]={"path":[],"cost":0}
	var plan=choose(g,idx,routes,enemies)
	if plan.mode=="advance" and u.get("revised","")=="Vampire Spawn" and free_bonus(u) and g.effective_speed(idx)>0:
		# Only spend the bonus if we can attack after the extra movement.
		var extra=g.effective_speed(idx)
		var farther=safe_routes(g,idx,u.remaining+extra) if hazardous(g) else g.paths(idx,u.remaining+extra)
		var strike=choose(g,idx,farther,enemies)
		if strike.mode=="melee":
			plan=strike
			u.bonus_spent=true
			u.dash_count=u.get("dash_count",0)+1
			u.remaining+=extra
			g.combat_note(u.name+" • Deathless Agility • Dash (bonus action) • +%d ft."%extra,"status")
			await g.announce(idx,"Deathless Agility",epoch,"Dash",.65)
			if epoch!=g.generation:return
	if hazardous(g):
		var safe=safe_routes(g,idx,u.remaining)
		if safe:
			var cautious=choose(g,idx,safe,enemies)
			if cautious.mode!="advance":plan=cautious
			elif plan.mode!="advance" and plan.get("path",[]).any(func(q):return g.Hazards.dangerous(g,idx,q)):
				var alternative=approach(g,idx,enemies)
				if alternative and not alternative.any(func(q):return g.Hazards.dangerous(g,idx,q)):plan=cautious
	if u.get("kind","")=="Mimic" and g.adventure_battle and g.encounter_rules().get("adhesive_door",false):
		for j in enemies:
			if g.units[j].get("adhered",false) and g.legal_attack(idx,j):
				plan={"mode":"melee","target":j,"count":1,"path":[]}
				break
	var odds=g.Stealth.search_chance(g,idx,plan,enemies)
	if odds>0.0 and g.rng.randf()<odds:
		await g.Stealth.investigate(g,idx,epoch)
		return
	if plan.mode=="advance":
		var route=approach(g,idx,enemies)
		if route and not (u.pos==route.back()):
			await g.ai_dash(idx,epoch)
			if epoch!=g.generation:return
			await move(g,idx,route,epoch)
		else:
			u.dodging=true
			u.actions_left=0
			u.acted=true
			g.combat_note(u.name+" takes the Dodge action.", "status")
		return
	await move(g,idx,plan.path,epoch)
	if epoch!=g.generation or u.hp<=0 or u.actions_left<=0:return
	if plan.mode=="web":
		await g.Bestiary.use_web(g,idx,plan.target,epoch)
	elif plan.mode=="breath":
		await g.dragon_breath(idx,epoch,plan.target)
	elif plan.mode=="power":
		await g.Tactics.cast(g,idx,epoch,plan)
	else:
		var ranged=plan.mode=="ranged"
		if not ranged and u.flying and not g.land_creature(idx):return
		g.set_loadout(idx,ranged)
		if u.ranged!=ranged:return
		var j=plan.target
		# The 2024 stat block includes one rope use in the sword sequence.
		if u.get("kind","")=="Erinyes" and not ranged and u.get("abilities",{}).has("Entangling Rope") and not u.get("power_uses",{}).get("Entangling Rope",0):
			await g.Tactics.cast(g,idx,epoch,{"code":"Entangling Rope","targets":[j]})
			if epoch!=g.generation or g.finished or u.hp<=0:return
		u.actions_left=0
		u.acted=true
		var claws=not ranged and g.Bestiary.claw_choice(g,idx,j)
		var k=u.get("revised","")
		if claws or u.get("spell_slow",false):plan.count=1
		var drain_first=k=="Wight" and not ranged and g.Bestiary.use_drain(g,j)
		if plan.count>1:
			var sequence="Bite and two Claws" if not ranged and u.has("follow_claw") else "%d × %s"%[plan.count,g.weapon_data(idx).name]
			if not ranged:
				sequence={"Shambling Mound":"Charged Tendrils • Engulf if possible","Brown Bear":"Bite and Claw","Werewolf":"Bite and Scratch","Roc":"Beak and talons","Vampire Spawn":"Two claws • Bite if possible","Vampire":"Two grave strikes • Bite if possible"}.get(k,sequence)
				if drain_first:sequence="Life Drain and Necrotic Sword"
			g.combat_note("%s uses Multiattack • %s."%[u.name,sequence], "status")
			await g.announce(idx,"Multiattack",epoch,sequence,1.25)
			if epoch!=g.generation:return
		var engulf_used=false
		for hit in plan.count:
			if u.hp<=0 or g.finished or u.ranged!=ranged or u.get("incapacitated",false):break
			if g.units[j].hp<=0 or not g.legal_attack(idx,j):
				j=-1
				for other in live_targets(g,idx):
					if g.legal_attack(idx,other) and (j<0 or g.units[other].hp<g.units[j].hp):j=other
				if j<0 and not ranged:j=await follow_up(g,idx,epoch)
				if epoch!=g.generation or j<0:break
			if hit==0 and drain_first:
				await g.Bestiary.drain_action(g,idx,j,epoch)
				if epoch!=g.generation:return
				continue
			if k=="Shambling Mound" and not engulf_used and g.unit_distance(idx,j,u.pos,g.units[j].pos)<=5 and g.Bestiary.can_grip(g,idx,j):
				engulf_used=true
				await g.Bestiary.engulf(g,idx,j,epoch)
				if epoch!=g.generation:return
				continue
			var follow=u.get("follow_claw",{}) if hit>0 and not ranged else {}
			if not ranged and u.has("revised"):follow=g.Bestiary.choose_attack(g,idx,j,hit,claws)
			await g.resolve_attack(idx,j,false,epoch,follow)
			if epoch!=g.generation:return
		if k in ["Vampire Spawn","Vampire"] and not ranged and not u.get("spell_slow",false) and u.hp>0 and not u.get("incapacitated",false) and not g.finished:
			for victim in live_targets(g,idx):
				if g.Bestiary.can_bite(g,idx,victim):
					await g.Bestiary.drain_action(g,idx,victim,epoch)
					break
	if epoch!=g.generation or g.finished or u.hp<=0 or not g.is_goblin(idx):return
	enemies=live_targets(g,idx)
	if not enemies:return
	await retreat(g,idx,epoch,enemies)
	if epoch!=g.generation or u.hp<=0 or u.bonus_spent or u.hidden or not g.can_hide(idx):return
	u.bonus_spent=true
	g.combat_note(u.name+" uses Nimble Escape (bonus action): Hide.", "status")
	await g.announce(idx,"Nimble Escape",epoch,"Hide",1.1)
	if epoch==g.generation:await g.attempt_hide(idx)

extends RefCounted

# Plan from the live combatants. Never roll dice, call damage handlers or
# change a loadout while comparing actions. Only commit() pays an action.
const BURST=["fire","cold","acid","lightning","poison","psychic","thunder"]

static func cantrips(g,i):
	var h=g.units[i]
	var choices=[]
	if not g.Triggers.player(h) or not g.Magic.caster(g,h) or h.get("silenced",false) or g.Focus.normal(h)<1:return choices
	for n in g.Magic.available(g,h):
		var x=g.Magic.ALL[n]
		if x.l or x.con or x.b or x.k!="damage":continue
		if x.s!="" and n!="Acid Splash":continue
		if 0 in g.Magic.options(g,h,n,false):choices.append(n)
	return choices

static func foe(g,i,j):
	var t=g.units[j]
	return t.hero!=g.units[i].hero and t.hp>0 and g.present(j) and not t.has("swallowed_by") and not g.Stealth.unseen(g,j,i)

static func multiplier(t,element):
	if element=="lightning" and t.get("revised","") in ["Shambling Mound","Flesh Golem"]:return 0.0
	var d=t.get("defenses",[[],[],[]])
	if element in d[0]:return 0.0
	return (0.5 if element in d[1] else 1.0)*(2.0 if element in d[2] else 1.0)

static func hit_chance(g,i,j,ranged,reach,weapon,bonus):
	var h=g.units[i]
	var t=g.units[j]
	var ac=t.ac+g.cover_between(h.pos,t.pos)+t.get("guard",0)+5*int(t.get("shielded",false))-2*int(t.get("spell_slow",false))
	var chance=clampf((21.0+bonus-ac)/20.0,.05,.95)
	var rolls=g.attack_roll_reasons(i,j,ranged,reach,weapon)
	if rolls.adv and not rolls.dis:chance=1.0-pow(1.0-chance,2)
	if rolls.dis and not rolls.adv:chance*=chance
	return chance

# Reward a likely knockout without preferring a nearly impossible hit
# over good damage elsewhere. Extra Attack may finish a second foe.
static func value(t,damage,chance):
	if damage<=0 or chance<=0:return 0.0
	var hp=t.hp+t.get("buffer",0)
	var finish=15.0 if damage>=hp else 0.0
	var useful=minf(damage,hp)+.55*maxf(0,damage-hp)
	var weight=minf(useful,18.0)+maxf(0,useful-18.0)*.35
	return chance*(weight+finish+5.0/(1.0+hp*.20))

static func weapon_value(g,i,j,w,swings):
	var h=g.units[i]
	var t=g.units[j]
	var chance=hit_chance(g,i,j,h.ranged,w.normal,true,w.bonus)
	var base=w.dice*(1.0+w.sides)*.5+w.damage
	if h.get("rage",false) and not h.ranged:base+=3 if h.level>=9 else 2
	var damage=base*swings
	if g.Kit.index(h)==3 and h.get("sneak_stamp",-1)!=g.turn_stamp and g.Triggers.mode(h,"Sneak Attack")!="Never" and (g.ally_near_target(i,j) or g.BoyzTraits.duel(g,i,j)):
		damage+=3.5*ceili(h.level/2.0)
	damage*=multiplier(t,w.get("element",g.Inspect.base_type(g,w.name,h.ranged)))
	if g.Kit.index(h)==9 and h.level>=11 and g.Triggers.qualifies(h,w.name):damage+=swings*4.5*multiplier(t,"radiant")
	return value(t,damage,chance)

static func spell_value(g,i,j,n,element):
	var h=g.units[i]
	var t=g.units[j]
	var x=g.Magic.ALL[n]
	var mod=g.Magic.modifier(g,h,n)
	var bonus=mod+g.Progress.pb(h.level)
	var scale=1+int(h.level>=5)+int(h.level>=11)
	var damage=(x.d[0]*(x.d[1]+1.0)*.5+x.d[2])*scale
	var chance=1.0
	if x.hit:chance=hit_chance(g,i,j,x.r>5,x.r,false,bonus)
	else:
		chance=clampf((7.0+bonus-g.saving_bonus(j,x.save,true))/20.0,0,1)
		if x.save==1 and g.ControlMagic.helpless(t):chance=1.0
	if n=="Eldritch Blast" and "Agonizing Blast" in h.get("invocations",[]):damage+=mod*scale
	if h.get("subclass","")=="Evoker" and h.level>=3:
		chance=.5+.5*chance
		if h.level>=10 and x.school=="evocation":damage+=mod
	if h.get("subclass","")=="Draconic Sorcery" and h.level>=6 and element==h.get("affinity","fire"):damage+=mod
	if h.get("fury","")=="Potent Spellcasting" and h.level>=7:damage+=mod
	return value(t,damage*multiplier(t,"psychic" if h.get("psychic",false) else element),chance)

# Use the same affected squares as the animation and damage code. Refuse
# an unsafe splash, including one that clips a downed ally or large token.
static func splash(g,i,p):
	var previous=g.spell_choice
	g.spell_choice="Acid Splash"
	var cells=g.Magic.preview(g,p)
	g.spell_choice=previous
	var score=0.0
	for j in g.units.size():
		var t=g.units[j]
		if not g.present(j) or not g.footprint_cells(j,t.pos).any(func(q):return q in cells):continue
		if t.hero:return 0.0
		if foe(g,i,j) and not g.Hazards.blocked(g,g.units[i].pos,0,t.pos):
			score+=spell_value(g,i,j,"Acid Splash","acid")
	return score

static func consider(g,i,j,w,n):
	var h=g.units[i]
	var t=g.units[j]
	var x=g.Magic.ALL[n]
	var aim=t.pos
	var score=0.0
	var element=x.el
	var mode=0
	if n=="True Strike":
		if not g.legal_attack(i,j):return {}
		var copy=h.duplicate()
		copy.true_strike=0
		var strike=g.Craft.held_weapon(g,copy,w)
		var chance=hit_chance(g,i,j,h.ranged,w.normal,true,strike.bonus)
		var radiant=multiplier(t,"radiant")
		var physical=multiplier(t,w.get("element",g.Inspect.base_type(g,w.name,h.ranged)))
		if physical>radiant:mode=1
		var dmg=(strike.dice*(strike.sides+1.0)*.5+strike.damage)*maxf(physical,radiant)
		dmg+=3.5*(int(h.level>=5)+int(h.level>=11))*radiant
		score=value(t,dmg,chance)
	else:
		var found=false
		for p in g.footprint_cells(j,t.pos):
			if g.distance_ft(h.pos,p)>x.r or not g.visible_between(h.pos,p) or g.Hazards.blocked(g,h.pos,0,p):continue
			if x.r<=5 and not g.melee_allowed(i,j):continue
			aim=p
			found=true
			break
		if not found:return {}
		if n=="Acid Splash":score=splash(g,i,aim)
		else:
			for el in (BURST if n=="Sorcerous Burst" else [x.el]):
				var total=spell_value(g,i,j,n,el)
				if total>score:
					score=total
					element=el
	if score<=0 or g.Hazards.blocked(g,h.pos,0,aim):return {}
	return {"spell":n,"target":j,"aim":aim,"score":score,"element":element,"mode":mode}

static func choose(g,i,weapon_only=false):
	var h=g.units[i]
	var w=g.weapon_data(i)
	var spells=[] if weapon_only else cantrips(g,i)
	var swings=1 if weapon_only or g.Focus.normal(h)==0 else g.attacks_per_action(i)
	var best={}
	for j in g.units.size():
		if not foe(g,i,j):continue
		if g.legal_attack(i,j):
			var score=weapon_value(g,i,j,w,swings)
			if score>0 and g.TownDefenses.priority(g,i,j):score+=1000.0
			if score>best.get("score",-1.0):best={"target":j,"score":score,"spell":""}
		if not spells or not g.Charms.visible(g,i,j) or g.units[j].hidden:continue
		for n in spells:
			var option=consider(g,i,j,w,n)
			if option and g.TownDefenses.priority(g,i,j):option.score+=1000.0
			if option and option.score>best.get("score",0.0):best=option
	return best

# When no attack is available, move just far enough to get a shot.
# Re-evaluate after every movement, since hazards or reactions can change
# the situation. Do not project a path through known damaging terrain.
static func route(g,i,budget=-1):
	var h=g.units[i]
	var w=g.weapon_data(i)
	var spells=cantrips(g,i)
	var enemies=[]
	for j in g.units.size():
		if foe(g,i,j):enemies.append(j)
	if not enemies:return []
	var focused=-1
	for j in enemies:
		if g.TownDefenses.priority(g,i,j):focused=j;break
	var paths=g.paths(i,h.remaining if budget<0 else budget,true)
	var best=[]
	var high=-INF
	for j in enemies:high=maxf(high,-g.unit_distance(i,j,h.pos,g.units[j].pos)-2.0)
	for p in paths:
		if g.Hazards.dangerous(g,i,p,true):continue
		var move=paths[p]
		var safe_focus=focused>=0;var prior=h.pos
		if safe_focus:
			for step in move.path:
				if g.threats(i,prior,step):safe_focus=false;break
				prior=step
		var score=-INF
		for j in enemies:
			var t=g.units[j]
			var dist=g.unit_distance(i,j,p,t.pos)
			var focus=150.0 if safe_focus and j==focused else 0.0
			score=maxf(score,-dist+focus)
			if not g.visible_between(p,t.pos):continue
			var hit=dist<=int(w.long) and (h.ranged or g.melee_allowed(i,j))
			var cast=false
			for n in spells:
				var x=g.Magic.ALL[n]
				if n=="True Strike" or g.distance_ft(p,t.pos)>x.r or g.Hazards.blocked(g,p,0,t.pos):continue
				if x.r<=5 and not g.melee_allowed(i,j):continue
				if n=="Acid Splash" and (g.distance_ft(p,t.pos)<=5 or splash(g,i,t.pos)<=0):continue
				if n!="Sorcerous Burst" and not multiplier(t,"psychic" if h.get("psychic",false) else x.el):continue
				cast=true
				break
			if not hit and not cast:continue
			var option=1000.0-t.hp*.05-g.cover_between(p,t.pos)*3+focus
			if h.ranged and dist>w.normal and not cast:option-=20
			if (h.ranged or cast) and dist<=5:option-=8
			score=maxf(score,option)
		score-=move.cost*.20
		if score<=high:continue
		var previous=h.pos
		for step in move.path:
			score-=30*g.threats(i,previous,step).size()
			previous=step
		if score>high:
			best=move.path
			high=score
	return best

# Only draw a reusable ranged weapon. Never draw a consumable or throw
# away a stored javelin. set_loadout enforces the normal item interaction.
static func draw_bow(g,i):
	var h=g.units[i]
	if h.ranged or h.other_spent or g.Wild.active(h):return {}
	if h.has("guest_key") and h.get("ranged_attack",[]).size()>5:
		for j in g.units.size():
			if foe(g,i,j) and g.Charms.visible(g,i,j) and g.unit_distance(i,j,h.pos,g.units[j].pos)<=h.ranged_attack[6]:
				g.set_loadout(i,true);return choose(g,i,g.pending_swings(h)>0)
		return {}
	if not g.Triggers.player(h):return {}
	var bow=g.Kit.RANGED[g.class_index(i)]
	if bow not in ["Shortbow","Longbow","Light Crossbow"] or bow not in h.pack or not g.shop_usable(h,bow):return {}
	for j in g.units.size():
		if not foe(g,i,j) or not g.Charms.visible(g,i,j):continue
		var d=g.unit_distance(i,j,h.pos,g.units[j].pos)
		if d<=5 or d>(600 if bow=="Longbow" else 320):continue
		g.set_loadout(i,true)
		return choose(g,i,g.pending_swings(h)>0)
	return {}

static func cast_free(g,i,n,p,epoch,mode=0,element="fire"):
	var h=g.units[i]
	if not g.Triggers.ready(g,h,n) or g.Magic.ALL[n].l!=0 or 0 not in g.Magic.options(g,h,n,false):return false
	g.spell_choice=n
	g.slot_level=0
	g.spell_payment="index"
	if not g.Magic.valid(g,p):
		g.spell_choice=""
		return false
	h.erase("cast_meta")
	var before=[h.actions_left,h.bonus_spent]
	var plan={}
	if n in ["True Strike","Shillelagh"]:plan={"mode":mode,"targets":[i if n=="Shillelagh" else g.occupant(p)],"careful":[]}
	var prior=h.get("burst_element",null)
	if n=="Sorcerous Burst":h.burst_element=element
	g.busy=false
	await g.Magic.cast(g,p,true,plan)
	if g.generation!=epoch:return false
	if n=="Sorcerous Burst":
		if prior==null:h.erase("burst_element")
		else:h.burst_element=prior
	g.busy=true
	g.spell_choice=""
	return before!=[h.actions_left,h.bonus_spent]

static func commit(g,i,plan,epoch):
	var h=g.units[i]
	if g.generation!=epoch or g.finished or not plan or not g.automation(i) or not g.Triggers.capable(h) or not foe(g,i,plan.target):return false
	if g.pending_swings(h)>0:
		if not g.legal_attack(i,plan.target):return false
		g.take_swing(h)
		await g.resolve_attack(i,plan.target,false,epoch)
		return true
	if plan.spell!="":
		return await cast_free(g,i,plan.spell,plan.aim,epoch,plan.mode,plan.element)
	var limited=g.Focus.normal(h)==0
	if not limited and g.Kit.index(h)==7 and not h.bonus_spent and not g.Charms.has(h,"Shillelagh") and g.Triggers.ready(g,h,"Shillelagh") and g.Craft.allowed(g,h,"Shillelagh"):
		var mode=int(multiplier(g.units[plan.target],"bludgeoning")>multiplier(g.units[plan.target],"force"))
		if h.stats[0]>h.stats[4]:mode+=2
		await cast_free(g,i,"Shillelagh",h.pos,epoch,mode)
		if g.generation!=epoch or g.finished or not g.automation(i) or h.hp<=0:return false
	if not g.legal_attack(i,plan.target) or not g.Focus.spend(h,limited):return false
	await g.attack_sequence(i,plan.target,epoch,limited)
	return true

static func monk_bonus(g,i,epoch):
	var h=g.units[i]
	if g.Kit.index(h)!=8 or h.bonus_spent or not g.Triggers.capable(h) or g.finished:return
	var target=-1
	for j in g.units.size():
		if not foe(g,i,j) or not g.melee_allowed(i,j) or not g.visible_between(h.pos,g.units[j].pos):continue
		if g.unit_distance(i,j,h.pos,g.units[j].pos)!=5:continue
		if target<0 or g.units[j].hp<g.units[target].hp:target=j
	if target<0:return
	await g.Kit.apply(g,i,target,true)
	if g.generation==epoch:g.busy=true


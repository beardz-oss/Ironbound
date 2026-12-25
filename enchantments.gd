extends RefCounted

# Independent spells are timed on the recipient. Concentration is timed on the
# source, so an individual saving or a Dispel never releases the whole group.
const HELD=["Ray of Enfeeblement","Slow","Banishment","Ensnaring Strike","Greater Invisibility","Irresistible Dance","Fear"]
const EXILES=["aberration","celestial","elemental","fey","fiend"]
const LABELS=["STR","DEX","CON","INT","WIS","CHA"]
const TIPS={
	"Ray of Enfeeblement":"Disadvantage on Strength D20 Tests and subtract 1d8 from all damage rolls. Repeat CON save at turn end.",
	"Slow":"Speed halved. AC and DEX saves −2. No reactions. One attack and one action or bonus action.",
	"Fear":"Flee with Dash. Save again at turn end when the caster is out of sight.",
	"Banishment":"Off the battlefield. Break concentration to bring the creature back early.",
	"Ensnaring Strike":"Restrained. Piercing damage at turn start. Use Athletics to escape.",
	"Greater Invisibility":"Invisible even after attacking. Blindsight and Truesight can detect you.",
	"Irresistible Dance":"Dancing in place. Spend an action to repeat the Wisdom save.",
	"Searing Smite":"Burning. Fire damage at turn start, then a CON save to extinguish.",
	"Blindness/Deafness":"Repeat the CON save at the end of each turn.",
	"Mirror Image":"A hit can destroy an image instead. Special senses bypass duplicates.",
	"Fire Shield":"Melee hits from within 5 ft trigger 2d8 retaliation.",
	"Shillelagh":"Enchanted weapon. Releasing the weapon ends the effect."
}

static func get_effect(t,n):
	for e in t.get("arc_states",[]):
		if e.spell==n:return e
	return {}

static func has(t,n):
	return not get_effect(t,n).is_empty()

static func dancing(t):
	return has(t,"Irresistible Dance")

static func blind(t):
	return t.has("engulfed") or t.get("blind",false) or t.get("chaos_blind",false) or t.has("flash_by") or t.get("spell_blind",false)

static func deaf(t):
	return t.get("spell_deaf",false) or t.get("deaf",false)

static func visible(g,i,j):
	if i==j:return true
	if not g.present(i) or not g.present(j):return false
	if g.Stealth.sense(g,i,j)=="Blindsight":return true
	return not blind(g.units[i]) and g.ControlMagic.sight(g,i,j)

static func immune(t,n,mode=0):
	var tags=g_tags(t)
	match n:
		"Blindness/Deafness":return ("blinded" if mode==0 else "deafened") in tags
		"Ensnaring Strike":return "restrained" in tags
		"Fear":return "frightened" in tags or t.get("fear_immune",false)
		"Irresistible Dance":return "charmed" in tags or t.get("charm_immune",false)
	return false

static func g_tags(t):
	return preload("res://spell_conditions.gd").immunities(t)

static func save(g,j,stat,dc,n,adv=false,dis=false,trace=null):
	var t=g.units[j]
	if stat in [0,1] and g.ControlMagic.helpless(t):
		if trace!=null:trace.merge({"die":0,"bonus":0,"auto":true})
		else:g.combat_note(t.name+" • "+n+" • "+LABELS[stat]+" automatic failure.","roll")
		return false
	adv=adv or g.NewPaths.save_adv(t,n) or t.get("magic_resistance",false) or (stat==1 and t.get("haste",false))
	adv=adv or g.SpeciesCore.save_advantage(t,stat,{"magical":true,"condition":"charmed" if n=="Irresistible Dance" else "frightened" if n=="Fear" else ""})
	dis=dis or (stat==1 and (t.get("restrained",false) or t.get("dance_charm",false)))
	adv=adv or g.ExtendedSpecies.save_advantage(t,stat,{"magical":true,"condition":"charmed" if n=="Irresistible Dance" else "frightened" if n=="Fear" else ""})
	var forced=g.NewPaths.portent(g,j)
	var balanced=g.NewPaths.balance(g,j,adv or t.has("zealous_by"),dis)
	adv=balanced[0] and forced<0;dis=balanced[1] and forced<0
	var die=forced if forced>=0 else g.lucky_d20(j)
	var label=""
	if adv!=dis:
		var other=g.lucky_d20(j)
		if trace!=null:trace.merge({"first":die,"second":other,"mode":1 if adv else -1})
		label=("advantage" if adv else "disadvantage")+" [%d, %d] "%[die,other]
		die=maxi(die,other) if adv else mini(die,other)
	var bonus=g.saving_bonus(j,stat)
	die=g.NewPaths.fanatical(g,t,die,bonus,dc)
	var success=die+bonus>=dc
	if trace!=null:trace.merge({"die":die,"bonus":bonus})
	else:g.combat_note("%s • %s • %s %s%d %+d vs DC %d • %s"%[t.name,n,LABELS[stat],label,die,bonus,dc,"saved" if success else "failed"],"roll")
	return success

static func visible_save(g,j,stat,dc,n,epoch,adv=false,dis=false):
	var trace={}
	var passed=save(g,j,stat,dc,n,adv,dis,trace)
	await g.Aoe.reveal(g,j,stat,dc,n,epoch,trace,trace.die,trace.bonus,passed)
	return passed

static func sync(t):
	var states=t.get("arc_states",[])
	for key in ["spell_blind","spell_deaf","spell_slow","dance_charm","spell_invisible","banished","heat_pain","spell_fear","enfeebled"]:t.erase(key)
	for c in states:
		match c.spell:
			"Blindness/Deafness":t["spell_blind" if c.mode==0 else "spell_deaf"]=true
			"Ray of Enfeeblement":t.enfeebled=true
			"Slow":t.spell_slow=true
			"Fear":t.spell_fear=c.owner
			"Banishment":t.banished=true
			"Greater Invisibility":t.spell_invisible=true
			"Irresistible Dance":
				if c.mode==0:t.dance_charm=true
			"Heat Metal":t.heat_pain=true
	if t.get("spell_slow",false) or t.get("banished",false):
		if not t.has("arc_reaction"):t.arc_reaction=t.reaction
		t.reaction=false
	elif t.has("arc_reaction"):
		t.reaction=t.arc_reaction and t.hp>0 and not t.get("incapacitated",false)
		t.erase("arc_reaction")
	if states.is_empty():t.erase("arc_states")

static func add(g,i,j,n,l,dc,mode=0,dis=false):
	var t=g.units[j]
	if not t.has("arc_states"):t.arc_states=[]
	if n in ["Mirror Image","Fire Shield","Shillelagh"]:
		t.arc_states=t.arc_states.filter(func(a):return a.spell!=n)
	var c={"spell":n,"level":l,"dc":dc,"owner":i,"mode":mode,"dis":dis,"created":g.turn_stamp,"expires":g.round_no+(100 if n=="Fire Shield" else 10)}
	t.arc_states.append(c)
	match n:
		"Mirror Image":
			c.images=3
			t.erase("chaos_images")
		"Shillelagh":c.weapon=t.equipment["Main hand"]
		"Slow":
			if not t.get("spell_slow",false) and t.has("turn_speed"):
				t.turn_speed=floori(t.turn_speed*.5)
				t.remaining=mini(t.remaining,t.turn_speed)
				if t.has("aura_base"):t.aura_base=floori(t.aura_base*.5)
		"Ensnaring Strike":
			g.Focus.apply(t,"restrained",true,i)
			t.remaining=0
		"Fear":g.ControlMagic.drop(g,j)
		"Banishment":
			c.origin=t.pos
			t.remaining=0
			t.dodging=false
			if t.has("focus"):g.Focus.end(g,j)
			g.Feral.release(g,j)
		"Irresistible Dance":t.remaining=0
	sync(t)
	g.combat_note(t.name+" • "+label(c),"status")
	return c

static func label(c):
	match c.spell:
		"Blindness/Deafness":return "Blinded" if c.mode==0 else "Deafened"
		"Mirror Image":return "Mirror Image × %d"%c.images
		"Fire Shield":return "Fire Shield • "+("warm" if c.mode==0 else "chill")
		"Heat Metal":return "Heat Metal • disadvantage"
		"Irresistible Dance":return "Dancing • "+("charmed" if c.mode==0 else "one turn")
	return c.spell

static func rows(g,j,rows):
	var t=g.units[j]
	for c in t.get("arc_states",[]):
		var help=TIPS.get(c.spell,"Disadvantage on attacks and ability checks.")
		if c.spell=="Irresistible Dance" and c.mode:help="Saved. Movement is spent dancing through the next turn."
		if c.spell=="Blindness/Deafness":help=("Sight checks fail. Attacks have disadvantage and incoming attacks have advantage. " if c.mode==0 else "Hearing checks fail. ")+help
		if c.spell=="Fire Shield":help+=" Resists "+("cold" if c.mode==0 else "fire")+"."
		if c.spell=="Shillelagh":help+=" "+c.weapon
		var good=c.spell in ["Greater Invisibility","Mirror Image","Fire Shield","Shillelagh"]
		rows.append([label(c).left(1),label(c),help,g.Effects.GOOD if good else g.Effects.BAD])

static func return_target(g,j,c,full):
	var t=g.units[j]
	var kind=g.ControlMagic.type_of(t)
	if full and EXILES.any(func(term):return term in kind):
		t.exiled=true
		t.hp=0
		g.combat_note(t.name+" was banished to another plane.","status")
		return
	var nearest=c.origin
	var distance=INF
	for x in g.map_size.x:
		for y in g.map_size.y:
			var p=Vector2i(x,y)
			var d=p.distance_squared_to(c.origin)
			if d<distance and g.footprint_clear(j,p,false) and g.footprint_cells(j,p).all(func(q):return g.occupant(q) in [-1,j]):
				nearest=p
				distance=d
	t.pos=nearest
	g.combat_note(t.name+" returns from banishment.","status")

static func remove(g,j,c,cleanup=true,full=false):
	var t=g.units[j]
	if c not in t.get("arc_states",[]):return
	t.arc_states.erase(c)
	sync(t)
	if c.spell=="Banishment" and not t.get("banished",false):return_target(g,j,c,full)
	if c.spell=="Slow" and not t.get("spell_slow",false) and t.has("turn_speed"):
		t.turn_speed*=2
		if t.has("aura_base"):t.aura_base*=2
	if c.spell=="Ensnaring Strike":
		var layer=t.get("focus_effects",{}).get("restrained",{})
		if layer:
			layer.sources.erase(c.owner)
			if layer.sources.is_empty():
				t.restrained=layer.base==true or t.get("burning_web",false) or t.get("entangled_rope",false)
				t.focus_effects.erase("restrained")
	g.combat_note(t.name+" • "+c.spell+" ends.","status")
	if cleanup and c.spell in HELD:finish(g,c.owner,c.spell)

static func finish(g,i,n):
	if g.Focus.name_of(g,i)!=n:return
	for t in g.units:
		if t.hp>0 and t.get("arc_states",[]).any(func(c):return c.owner==i and c.spell==n):return
	g.Focus.end(g,i)

static func clear(g,i,f):
	var n=f.spell
	if n not in HELD:return
	var full=n=="Banishment" and g.round_no-f.start>=10
	for j in g.units.size():
		var t=g.units[j]
		for c in t.get("arc_states",[]).duplicate():
			if c.owner==i and c.spell==n:remove(g,j,c,false,full)

static func expire(g,i):
	for j in g.units.size():
		for c in g.units[j].get("arc_states",[]).duplicate():
			if c.owner==i and (c.expires<=g.round_no or c.spell=="Heat Metal"):remove(g,j,c)
	for t in g.units:
		if t.has("slicks"):t.slicks=t.slicks.filter(func(s):return s.owner!=i or s.expires>g.round_no)

static func end_turn(g,j):
	var t=g.units[j]
	for c in t.get("arc_states",[]).duplicate():
		if t.hp<=0 or c.created==g.turn_stamp:continue
		match c.spell:
			"Ray of Enfeeblement":
				if save(g,j,2,c.dc,c.spell,false,c.dis):remove(g,j,c)
			"Blindness/Deafness","Slow":
				if save(g,j,2 if c.spell=="Blindness/Deafness" else 4,c.dc,c.spell,false,c.dis):remove(g,j,c)
			"Fear":
				if not visible(g,j,c.owner) and save(g,j,4,c.dc,c.spell,false,c.dis):remove(g,j,c)
			"Irresistible Dance":
				if c.mode==1:remove(g,j,c)

static func start_turn(g,i,epoch):
	var t=g.units[i]
	for n in ["Searing Smite","Ensnaring Strike"]:
		var active=t.get("arc_states",[]).filter(func(c):return c.spell==n)
		if not active:continue
		active.sort_custom(func(a,b):return a.level>b.level)
		var c=active[0]
		var kind="fire" if n=="Searing Smite" else "piercing"
		var pool=[]
		var dmg=g.Magic.dice(g,c.level,6,pool)
		await g.Damage.play(g,epoch,n,t.pos,pool,dmg,false,{"quick":true})
		if epoch!=g.generation:return
		await g.wizard_damage(i,g.element_damage(t,kind,dmg),false,epoch,true,n,c.owner,false)
		if g.generation!=epoch or t.hp<=0:return
		if n=="Searing Smite":
			for e in active:
				if save(g,i,2,e.dc,n):remove(g,i,e)
	if t.get("banished",false):return
	if t.get("spell_slow",false):
		t.reaction=false
		t.bonus_spent=true
		t.actions_left=mini(1,t.actions_left)
	if dancing(t):t.remaining=0

static func damaged(g,j):
	var t=g.units[j]
	for c in t.get("enchantments",[]).duplicate():
		if c.spell=="Hideous Laughter" and t.hp>0 and save(g,j,4,c.dc,c.spell,true,c.dis):
			g.ControlMagic.release(g,j,c)
	if t.hp<=0:
		for c in t.get("arc_states",[]).duplicate():
			if c.spell in HELD:remove(g,j,c)

static func lost_weapon(t):
	var c=get_effect(t,"Shillelagh")
	if c and c.weapon!=t.equipment.get("Main hand",""):
		t.arc_states.erase(c)
		sync(t)

static func act(g,i,epoch):
	var t=g.units[i]
	if t.get("incapacitated",false) or t.hp<=0:return false
	var dance=get_effect(t,"Irresistible Dance")
	if dance and dance.mode==0:
		if save(g,i,4,dance.dc,dance.spell,false,dance.dis):remove(g,i,dance)
		g.combat_note(t.name+" uses an action to resist the dance.")
		t.actions_left=0
		return true
	var vines=get_effect(t,"Ensnaring Strike")
	if vines:
		escape(g,i,i)
		return true
	if t.has("spell_fear"):
		var pos=t.pos
		var remaining=t.remaining
		var dashes=t.get("dash_count",0)
		await g.ControlMagic.travel(g,t.spell_fear,i,"Fear",epoch)
		if epoch!=g.generation or pos!=t.pos:return true
		t.remaining=remaining
		t.dash_count=dashes
	# A stronger adjacent ally with no immediate melee option can help.
	if not t.hero and not t.ranged and not g.threatened(i):
		for j in g.units.size():
			var other=g.units[j]
			if other.hero or other.hp<=0 or not g.present(j) or not has(other,"Ensnaring Strike"):continue
			if t.stats[0]>other.stats[0] and g.unit_distance(i,j,t.pos,other.pos)<=5 and g.visible_between(t.pos,other.pos):
				escape(g,i,j)
				return true
	return false

static func escape(g,i,j):
	var t=g.units[j]
	if i!=j and (g.unit_distance(i,j,g.units[i].pos,t.pos)>5 or not g.visible_between(g.units[i].pos,t.pos)):return
	var c=get_effect(t,"Ensnaring Strike")
	if not c or not g.Focus.spend(g.units[i],false):return
	var a=g.units[i]
	var die=g.ControlMagic.check(g,i,0)
	var b=g.skill_modifier(a,"Athletics") if a.hero else int(a.get("athletics",g.mod(a.stats[0])))
	g.combat_note("%s • Athletics %d %+d vs DC %d"%[a.name,die,b,c.dc],"roll")
	if die+b>=c.dc:remove(g,j,c)

static func reasons(g,i,j,adv,dis):
	var a=g.units[i]
	var t=g.units[j]
	if blind(a) and g.Stealth.sense(g,i,j)!="Blindsight":dis.append("Attacker blinded")
	if blind(t) and g.Stealth.sense(g,j,i)!="Blindsight":adv.append("Target blinded")
	if a.get("heat_pain",false):dis.append("Heat Metal")
	if a.get("dance_charm",false):dis.append("Dancing")
	if t.get("dance_charm",false):adv.append("Target dancing")
	if a.has("spell_fear") and visible(g,i,a.spell_fear):dis.append("Frightened")


# Keep only the current copies, chosen form and remaining time on the road.
# Concentration belongs to the caster and uses stable party IDs.
static func prepare_field(h,t,n,rank,mode):
	if n=="Greater Invisibility":
		h.field_focus=n
		h.journey_focus={"spell":n,"seconds":60,"recipient":t.id,"level":rank}
		return
	if not h.has("travel_buffs"):h.travel_buffs={}
	var c={"mode":mode,"seconds":600 if n=="Fire Shield" else 60,"level":rank}
	if n=="Shillelagh":c.weapon=h.equipment["Main hand"]
	if n=="Mirror Image":c.images=3
	h.travel_buffs[n]=c

static func carry(g,h,u):
	h.erase("travel_buffs")
	if u.get("dead",false):return
	for c in u.get("arc_states",[]):
		if c.spell not in ["Shillelagh","Mirror Image","Fire Shield"] or c.expires<=g.round_no:continue
		prepare_field(h,h,c.spell,c.level,c.mode)
		var record=h.travel_buffs[c.spell]
		record.seconds=(c.expires-g.round_no)*6
		if c.spell=="Mirror Image":record.images=c.images
		if c.spell=="Shillelagh":record.weapon=c.weapon

static func restore_field(g,i):
	var h=g.units[i]
	if not h.hero or not h.has("travel_buffs"):return
	for n in h.travel_buffs:
		var c=h.travel_buffs[n]
		if c.seconds<=0 or (n=="Shillelagh" and g.Craft.armed(h)!=c.weapon):continue
		if not h.has("arc_states"):h.arc_states=[]
		var e={"spell":n,"level":int(c.level),"owner":i,"mode":int(c.mode),"dc":0,"dis":false,"created":-1,"expires":g.round_no+ceili(c.seconds/6.0)}
		if n=="Shillelagh":e.weapon=c.weapon
		if n=="Mirror Image":e.images=int(c.images)
		h.arc_states.append(e)
	h.erase("travel_buffs")

static func restore_invisibility(g,i,j,level,rounds):
	var t=g.units[j]
	if not t.has("arc_states"):t.arc_states=[]
	t.arc_states.append({"spell":"Greater Invisibility","level":level,"owner":i,"mode":0,"dc":0,"dis":false,"created":-1,"expires":g.round_no+rounds})
	sync(t)


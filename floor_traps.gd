extends RefCounted

# Trigger squares are in crawler coordinates. Avoid announcing any of
# these from the room text. The party gets one search per hazard.
const DATA={
"26":[15,15,"Dust covers a row of rotten boards. Every footprint stops short of them.","Brace the boards"],
"K61":[15,0,"Tracks in the stone run upwards. The central floor hangs from a counterweight. The mechanism is out of reach.","Cross one at a time"],
"K81":[20,15,"Under the mist, a hairline seam runs straight across the tunnel. The slab rocks when prodded.","Wedge the trapdoor shut"],
"Crypt 6":[15,15,"A loose flagstone faces four pinholes in the stonework. Something glistens inside them.","Jam the firing mechanism"],
"Crypt 31":[15,15,"The fine line across the floor runs beneath both walls. Two springs hold the painted panels level.","Secure the split floor"],
"Q25":[0,0,"Two rows of paving stones blaze with evocation magic. The light trails to the mouth of the southern corridor.","Mark a narrow way along the wall"]}
static func key(m):
	if not m.strahd:return ""
	if m.zone=="house" and m.here=="26":return "26"
	if m.zone=="manor" and m.here=="Q25":return "Q25"
	if m.zone=="castle":
		if m.here=="K84":return "Crypt 6"
		if m.here in ["Crypt 31","Crypt 6","K61","K81"]:return m.here
	return ""
static func points(m,k):
	match k:
		"Crypt 6":return [Vector2i(7,-12),Vector2i(8,-12)]
		"Q25":return [Vector2i(-1,-6),Vector2i(-1,-5),Vector2i(4,-6),Vector2i(4,-5)]
		"K61":return [m.center(k),m.center(k)+Vector2i.RIGHT,m.center(k)+Vector2i.UP,m.center(k)+Vector2i(1,-1)]
		_:return [m.center(k)]
static func state(g,k):
	if not g.campaign.has("floor_traps"):g.campaign.floor_traps={}
	if not g.campaign.floor_traps.has(k):
		var old=k=="26" and g.flag("pit_known")
		g.campaign.floor_traps[k]={"searched":old,"known":old,"safe":old,"shots":4}
	var s=g.campaign.floor_traps[k]
	if g.flag("insight_"+k) and k!="K81":s.known=true
	if k=="Q25" and g.flag("room_Q25_clear"):s.safe=true
	return s
static func awake(g):
	return g.adventure_members().filter(func(h):return h.hp>0 and not h.get("dead",false))
static func draw(m):
	var k=key(m)
	if k=="":return
	var s=m.g.campaign.get("floor_traps",{}).get(k,{})
	if not s.get("known",false):return
	for q in points(m,k):
		if q==m.at or m.cells.get(q,"")!=m.here:continue
		var mid=m.pos(q)
		var color=Color("#85ebc2") if s.safe else Color("#ff9150")
		var r=m.tile*.39
		m.draw_rect(Rect2(mid-Vector2.ONE*r,Vector2.ONE*r*2),Color("#191e24"))
		m.draw_rect(Rect2(mid-Vector2.ONE*r,Vector2.ONE*r*2),color,false,2)
		m.text_at(mid+Vector2(-4,5),"✓" if s.safe else "!",color)
static func scan(m):
	var k=key(m)
	if k=="":return false
	var g=m.g
	if g.DM.locked(g) or g.has_node("Interaction") or not g.party_conscious():return false
	var s=state(g,k)
	if s.safe:return false
	var squares=points(m,k)
	var contact=m.at in squares
	if not contact:s.erase("underfoot")
	if not squares.any(func(p):return (p-m.at).length_squared()<=2):return false
	if not s.searched and not s.known:
		s.searched=true
		var threshold=DATA[k][0]
		for h in awake(g):
			if k=="Q25":break
			var bonus=g.skill_modifier(h,"Perception")
			var score=10+bonus
			if k=="K81" or (score<threshold and g.Kit.index(h)==3):
				var die=g.ExtendedSpecies.check_roll(g,h,"Perception").die
				score=die+bonus
			if score<threshold:continue
			s.known=true
			s.finder=h.name+" notices signs of a concealed trap."
			break
		g.checkpoint()
	if s.known:
		m.hint.text="!  Marked trap   •   Stop or approach to handle it"
		if not s.get("warned",false) or (contact and not s.get("underfoot",false)):
			warn(g,k,contact)
			return true
		return false
	if not contact:return false
	trigger(g,k)
	return true
static func warn(g,k,contact):
	var p=g.Scenes.sheet(g,"A dangerous step",false)
	var s=state(g,k)
	g.label(p,s.get("finder","You recognize the marked stones."),16,Color("#afdecd"))
	g.label(p,DATA[k][2],19)
	var dc=DATA[k][1]
	if dc==0:
		g.adventure_choice(p,DATA[k][3],secure.bind(g,k,DATA[k][3]+". The company slips through safely."))
	else:
		for h in awake(g):
			var bonus=maxi(g.skill_modifier(h,"Sleight of Hand"),g.mod(h.stats[1])+g.Progress.pb(h.level)*int(g.Kit.index(h)==3))
			g.adventure_choice(p,"%s   /   %s   •   DEX %+d vs DC %d"%[h.name,DATA[k][3],bonus,dc],disarm.bind(g,k,h,bonus))
		g.label(p,"A failed attempt springs the trap.",15,Color("#ffb481"))
	if not contact:g.adventure_choice(p,"Mark it and go around",mark.bind(g,k))
	else:g.adventure_choice(p,"Risk the crossing",trigger.bind(g,k))
static func mark(g,k):
	state(g,k).warned=true
	g.note("The party marks a dangerous spot. Keep clear of the orange tiles.")
	g.checkpoint()
	g.Scenes.close(g)
static func disarm(g,k,h,bonus):
	var s=state(g,k)
	if s.safe:return
	var roll=g.ExtendedSpecies.check_roll(g,h,"Sleight of Hand").die
	var dc=DATA[k][1]
	var text="%s • Disarm • d20 %d %+d = %d vs DC %d"%[h.name,roll,bonus,roll+bonus,dc]
	await preload("res://adventure_roll.gd").wait_result(g,{"hero":h.name,"skill":"Disarm trap","die":roll,"bonus":bonus,"dc":dc,"passed":roll+bonus>=dc,"message":"The mechanism will be secured. It is safe to cross." if roll+bonus>=dc else "The attempt fails. Continuing springs the trap."})
	if roll+bonus>=dc:secure(g,k,text+"\nThe mechanism holds. It is safe to cross.")
	else:trigger(g,k,text+" • Failed.\n",h)
static func report(g,text):
	g.note(text)
	g.checkpoint()
	var page=g.Scenes.sheet(g,"The way ahead",false)
	g.label(page,text,18,Color("#f1ce98"))
	g.adventure_choice(page,"Continue",g.show_exploration)
static func secure(g,k,text):
	var s=state(g,k)
	s.safe=true
	s.known=true
	if k=="26":g.set_flag("pit_known")
	report(g,text)
static func relocate(g,dest,text):
	var a=g.campaign.location
	var prev=g.Routes.current(g)
	if g.Routes.record(g,dest).is_empty():return report(g,text)
	g.campaign.inside={"area":a,"room":dest,"previous":prev}
	g.campaign.erase("crawl")
	report(g,text)
static func trigger(g,k,pre="",victim={}):
	var s=state(g,k)
	if s.safe:return
	s.known=true
	s.warned=true
	s.underfoot=true
	var h=g.DM.Observations.lead(g) if victim.is_empty() else victim
	if h.is_empty():return
	match k:
		"26","Crypt 31":
			var deep=k=="Crypt 31"
			var intro=pre+("The painted floor splits in two. %s drops thirty feet toward iron spikes!" if deep else "Wood snaps under %s. The floor gives way over a ten-foot pit of spikes!")%h.name
			var p=g.Scenes.sheet(g,"The ground gives way",false)
			g.label(p,intro,19)
			for a in awake(g):
				if g.Triggers.mode(a,"Feather Fall")=="Never":continue
				var slots=g.Magic.options_fall(g,a)
				if not slots:continue
				if g.Triggers.mode(a,"Feather Fall")=="Auto":
					pit(g,k,h,intro,a,slots[0])
					return
				g.adventure_choice(p,"%s   •   Feather Fall   /   Level %d   •   Spikes still deal damage"%[a.name,slots[0]],pit.bind(g,k,h,intro,a,slots[0]))
			g.adventure_choice(p,"Brace for impact",pit.bind(g,k,h,intro))
		"K61":
			var text=pre+"Iron gates crash shut. The floor shoots up the shaft. Pale gas boils around your ankles."
			var asleep=0
			for a in awake(g):
				var die=g.rng.randi_range(1,20)
				var mod=g.mod(a.stats[2])+g.Progress.pb(a.level)*int(2 in g.Kit.SAVES[g.Kit.index(a)])
				await preload("res://adventure_roll.gd").wait_result(g,{"hero":a.name,"skill":"Constitution save","die":die,"bonus":mod,"dc":15,"passed":die+mod>=15,"message":"You stay awake as the cage rises." if die+mod>=15 else "The gas sends you to sleep; the company will lose time recovering."})
				if die+mod<15:asleep+=1
				text+="\n%s • CON %d %+d = %d vs DC 15 • %s"%[a.name,die,mod,die+mod,"asleep" if die+mod<15 else "awake"]
			if asleep:
				preload("res://dialogue_blackboard.gd").advance(g,10 if asleep==awake(g).size() else 1)
				text+="\nTime slips away as the sleepers come to."
			relocate(g,"K47",text+"\nThe cage shudders to a stop. You climb through a hatch high above the hall.")
		"K81":
			relocate(g,"K74",pre+"A hinge snaps. Black marble flashes beneath you. You shoot through the chute and splash into a flooded cell, shaken but unharmed.")
		"Crypt 6":
			s.shots-=1
			var text=pre+"Four darts hiss from the wall!"
			var targets=awake(g)
			for j in 4:
				if not targets:break
				var a=targets[j%targets.size()]
				var die=g.rng.randi_range(1,20)
				var hit=die==20 or (die!=1 and die+8>=a.ac)
				await preload("res://adventure_roll.gd").wait_result(g,{"hero":"Dart trap → "+a.name,"skill":"Dart attack","die":die,"bonus":8,"dc":a.ac,"kind":"AC","passed":hit,"message":"The dart hits. A Constitution save against poison follows." if hit else "The dart misses; no damage."})
				text+="\n%s • %d + 8 = %d vs AC %d • %s"%[a.name,die,die+8,a.ac,"hit" if hit else "miss"]
				if hit:
					var save=g.rng.randi_range(1,20)
					var bonus=g.mod(a.stats[2])+g.Progress.pb(a.level)*int(2 in g.Kit.SAVES[g.Kit.index(a)])
					var poison=g.Magic.dice(g,2,10)
					if save+bonus>=15:poison=floori(poison*.5)
					if g.Heritage.drake(g,a) and g.Heritage.element(a)=="poison":poison=floori(poison*.5)
					var dmg=poison+g.Magic.dice(g,2 if die==20 else 1,4)
					text+=" • CON %d %+d = %d vs DC 15 • %d damage"%[save,bonus,save+bonus,dmg]
					await preload("res://adventure_roll.gd").wait_result(g,{"hero":a.name,"skill":"Constitution save","die":save,"bonus":bonus,"dc":15,"passed":save+bonus>=15,"message":"Poison damage halved. Total damage: %d."%dmg if save+bonus>=15 else "Poison takes full effect. Total damage: %d."%dmg})
					hurt(g,a,dmg)
			if s.shots<=0:s.safe=true
			report(g,text)
		"Q25":
			g.reset_ui()
			g.DM.erupt(g,"room_Q25","A stone wall rises behind you, cutting off the southern corridor. The doors burst inward. Armored figures rush out with pale blades drawn.")
static func hurt(g,h,amount):
	var prior=h.hp
	var absorbed=mini(h.get("field_buffer",0),amount)
	h.field_buffer=h.get("field_buffer",0)-absorbed
	h.hp=maxi(0,h.hp-amount+absorbed)
	g.Durations.field_damage(g,h,prior,amount)
	if not g.party_conscious():h.hp=1
	g.Records.damage({},h,prior)
static func pit(g,k,h,text,caster={},tier=0):
	if tier>0:
		g.Magic.pay(caster,"Feather Fall",tier)
		g.Records.cast(caster,tier,true)
		text+="\n"+caster.name+" slows the fall with Feather Fall."
	var levels=3 if k=="Crypt 31" else 1
	var fall=g.Magic.dice(g,levels,6) if tier==0 else 0
	var spikes=g.Magic.dice(g,2,10)
	hurt(g,h,fall+spikes)
	text+="\nFall %d • Spikes 2d10 = %d • %s has %d HP. The others haul their companion out and secure a crossing."%[fall,spikes,h.name,h.hp]
	secure(g,k,text)

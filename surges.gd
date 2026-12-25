extends RefCounted
const TITLES=[
"Aftershocks","An unexpected ally","Life springs eternal","Unstable saving throws","A touch of the absurd",
"Quickened weave","Lost among the stars","Maximum power","Resist all damage","Potted plant",
"Flicker step","Group invisibility","Spectral shield","Another action","Runaway spell",
"Fire at your fingertips","Second life","Terror","Blink through space","Venom lottery",
"Blinding radiance","Siphon life","Forked lightning","Piercing vulnerability","Arcane windfall"]
const ODD=["A tiny orchestra strikes up.","Your shadow and your stature swell.","Feathers sprout from your chin.","Every word comes out as a shout.","Butterflies wheel around you.","A third eye opens. Gain advantage on Search.","Pink bubbles pop between your teeth.","Your skin turns a brilliant blue."]
const UNBOUND=["Confusion","Fireball","Fog Cloud","Fly","Grease","Levitate","Magic Missile","Mirror Image","Polymorph","See Invisibility"]
const ALLIES=["Duodrone","Flumph","Monodrone","Unicorn"]
static func eligible(h):return h.get("class","")=="Sorcerer" and h.get("subclass","")=="Wild Magic Sorcery" and h.level>=3
static func grant(t,tag,turns=10,value=true):
	if not t.has("chaos_clock"):t.chaos_clock={}
	t.chaos_clock[tag]=turns
	t[tag]=value
static func heal(g,i,j,n):
	var t=g.units[j]
	if t.get("dead",false) or t.has("chill_until"):
		g.combat_note(t.name+" • Healing blocked.")
		return
	if t.hp==0:g.revive(j)
	var gain=mini(n,t.max_hp-t.hp)
	t.hp+=gain
	g.Records.heal(g.units[i],t,gain)
	g.combat_note("%s • Wild Magic restores %d HP."%[t.name,gain],"status")
static func restore(g,j):
	var h=g.units[j]
	if not g.Kit.caster(h):return false
	var pool=h[g.Kit.pool(h)]
	var caps=g.Kit.cap(g,h,h.level)
	for k in mini(pool.size(),caps.size()):
		if pool[k]<caps[k]:
			pool[k]+=1
			h.slots=pool[0]
			g.combat_note("%s regains a level %d spell slot."%[h.name,k+1])
			return true
	return false
static func near(g,i,distance,side=0,vision=true):
	var list=[]
	var h=g.units[i]
	for j in g.units.size():
		var t=g.units[j]
		if not g.present(j) or t.hp<=0 or t.has("swallowed_by"):continue
		if side==-1 and h.hero==t.hero or side==1 and h.hero!=t.hero:continue
		if g.unit_distance(i,j,h.pos,t.pos)>distance:continue
		if vision and (not g.visible_between(h.pos,t.pos) or g.Stealth.unseen(g,j,i)):continue
		list.append(j)
	list.sort_custom(func(a,b):return g.distance_ft(h.pos,g.units[a].pos)<g.distance_ft(h.pos,g.units[b].pos))
	return list
const Reveal=preload("res://wild_reveal.gd")
const SIDES={1:4,4:8,14:10,24:6}
const QUIRKS=["Pocket orchestra","Growing shadow","Feather beard","Thunderous voice","Butterflies","Third eye","Pink bubbles","Blue skin"]
const WINDS=["Second wind","A gift of health","Recovered spell","Shared spell","Wellspring","All eight oddities"]
const WIND_NOTES=[
"Regain 2d10 HP, up to your maximum.",
"The other conscious ally missing the most HP regains 2d10 HP.",
"Regain your lowest-level expended spell slot. Full slots stay full.",
"The nearest conscious ally with a spent slot regains their lowest spent slot.",
"Refill your Sorcery Points to your sorcerer level.",
"All eight oddities strike at once for ten turns. Even the orchestra."]
const SPELL_NOTES=[
"Visible foes within 10 ft must make a Wisdom save or lose their next turn.",
"Fire erupts at your feet! Everyone within 20 ft takes 8d6 fire damage, including you. A Dexterity save halves the damage.",
"Thick fog fills a 20 ft radius around you. It obscures sight until cleared or combat ends.",
"A random creature within 60 ft takes flight at 60 ft per turn for up to 100 turns. A creature already aloft keeps its flight.",
"Grease flashes underfoot. Grounded creatures within 10 ft must make a Dexterity save or fall prone. The slick then vanishes.",
"You float in place with 0 flying speed for up to 100 turns. If already airborne, you keep your flight.",
"Seven darts fly at the nearest visible foe within 60 ft. Each deals 1d4 + 1 force damage. Shield can stop them all.",
"Three illusory copies jump out to intercept attacks for up to ten turns.",
"Make a Wisdom save or become a goat. You cannot act through your next turn.",
"See invisible creatures for up to 600 turns in this battle."]
const ASSIST="At the start of each of your next ten turns, your visitor distracts the nearest visible foe within 60 ft to help the next attack."
const CURE="At the start of each of your next ten turns, the unicorn restores 2d8 + 2 HP to the conscious ally with the lowest HP within 60 ft."
static func branches(k):
	var labels=[]
	var notes=[]
	match k:
		1:
			labels=ALLIES
			notes=[ASSIST,ASSIST,ASSIST,CURE]
		4:
			labels=QUIRKS
			notes=ODD
		14:
			labels=UNBOUND
			notes=SPELL_NOTES
		24:
			labels=WINDS
			notes=WIND_NOTES
	var rows=[]
	for idx in labels.size():rows.append({"name":labels[idx],"effect":notes[idx]})
	return rows

static func details(who,d,origin,repeat,sub):
	var k=floori((d-1)/4.0)
	var msg=GUIDE[k]
	var extra=""
	var title=TITLES[k]
	if repeat and k==0:
		title="The echo fades"
		msg="An aftershock cannot begin a new chain. This roll has no further effect."
	elif SIDES.has(k):
		var branch=branches(k)[sub-1]
		msg=branch.effect
		extra="d%d   •   %02d     /     %s"%[SIDES[k],sub,branch.name]
	var rows=[msg]
	if msg.length()>76:
		# Balance two lines, preferring sentence breaks when they fit.
		var cut=msg.find(". ")+1
		if cut<msg.length()-78 or cut<18 or cut>78:
			var mid=floori(msg.length()*.5)
			var left=msg.rfind(" ",mid)
			var right=msg.find(" ",mid)
			cut=left if mid-left<right-mid else right
		rows=[msg.left(cut),msg.substr(cut+1)]
	return {"who":who,"origin":"AFTERSHOCK" if repeat else origin,"check":false,"roll":d,"title":title,"extra":extra,"rows":rows}

static func after(g,i,l,epoch):
	if epoch!=g.generation or l<=0 or i<0 or i>=g.units.size():return
	var h=g.units[i]
	if not eligible(h) or h.hp<=0:return
	if h.get("tides_spent",false):
		h.erase("tides_spent")
		g.combat_note(h.name+" • Tides of Chaos recharged • guaranteed surge.")
		await roll(g,i,epoch,0,false,0,"TIDES OF CHAOS")
		return
	if h.get("surge_check",-1)==g.turn_stamp:return
	if not await g.Triggers.take(g,h,"Wild Magic","Roll a d20? A natural 20 releases a surge.",epoch):return
	if epoch!=g.generation:return
	h.surge_check=g.turn_stamp
	var die=g.rng.randi_range(1,20)
	await Reveal.play(g,epoch,{"check":true,"who":h.name,"d20":die})
	if epoch!=g.generation:return
	g.combat_note("%s • Wild Magic d20 = %d • %s"%[h.name,die,"SURGE!" if die==20 else "No surge. A 20 is needed."],"roll")
	if die==20:await roll(g,i,epoch)

# Resolve a single percentile result and, if needed, exactly one branch die.
# The same immutable choices feed the animation, log and effect dispatcher.
static func roll(g,i,epoch,forced=0,repeat=false,sub=0,origin="NATURAL 20"):
	if epoch!=g.generation or i<0 or i>=g.units.size():return
	var h=g.units[i]
	var d=forced if forced in range(1,101) else g.rng.randi_range(1,100)
	var band=floori((d-1)/4.0)
	if SIDES.has(band) and (sub<=0 or sub>SIDES[band]):sub=g.rng.randi_range(1,SIDES[band])
	var result=details(h.name,d,origin,repeat,sub)
	await Reveal.play(g,epoch,result)
	if epoch!=g.generation:return
	g.combat_note("%s • WILD MAGIC • %s • d100 = %02d • %s"%[h.name,result.origin,d,result.title],"roll")
	if result.extra!="":g.combat_note(result.extra,"roll")
	g.write_log(" ".join(result.rows))
	if repeat and band==0:return
	if is_instance_valid(g.arena):g.arena.trigger_pulse(i,false)
	var before_hp=g.units.map(func(t):return t.hp)

	var friends=near(g,i,30,1,false)
	var foes=near(g,i,30,-1)
	match band:
		0:grant(h,"chaos_echo")
		1:
			var ally=ALLIES[sub-1]
			grant(h,"chaos_friend",10,ally)
			g.combat_note("A friendly "+ally+" joins in. It lends aid at the start of each turn.")
		2:grant(h,"chaos_regen")
		3:grant(h,"chaos_save")
		4:odd(g,h,sub-1)
		5:grant(h,"chaos_quick")
		6:
			grant(h,"astral",2)
			h.reaction=false
			h.actions_left=0
			h.remaining=0
			h.bonus_spent=true
			g.combat_note(h.name+" vanishes until the end of their next turn.")
		7:grant(h,"chaos_max")
		8:grant(h,"chaos_resist")
		9:
			grant(h,"chaos_plant",1)
			h.actions_left=0
			h.remaining=0
			h.reaction=false
			h.bonus_spent=true
			if h.has("focus"):g.end_concentration(i)
			g.combat_note("Leaves unfurl. Vulnerable to all damage until your next turn.")
		10:grant(h,"chaos_leap")
		11:
			for j in friends.slice(0,4):
				grant(g.units[j],"chaos_invisible")
				g.combat_note(g.units[j].name+" fades from view.")
		12:grant(h,"chaos_shield")
		13:
			if g.order[g.turn]==i:
				h.actions_left+=1
				h.acted=false
			else:grant(h,"chaos_action",2)
		14:await random_spell(g,i,epoch,sub)
		15:grant(h,"chaos_fire")
		16:h.surge_return=600
		17:grant(h,"chaos_fear",2)
		18:
			if i==g.order[g.turn] and not g.auto_combat:
				g.Paths.aim(g,"Wild Teleport")
				g.combat_note("Click a visible empty square within 60 ft or cancel to stay here.")
			else:
				var choices=[]
				for x in g.map_size.x:
					for y in g.map_size.y:
						var p=Vector2i(x,y)
						if g.distance_ft(h.pos,p)<=60 and g.visible_between(h.pos,p) and g.footprint_clear(i,p,false):choices.append(p)
				if choices:
					var before=h.pos
					h.pos=choices[g.rng.randi_range(0,choices.size()-1)]
					g.combat_note("%s blinks to (%d, %d)."%[h.name,h.pos.x+1,h.pos.y+1])
					await g.Zones.moved(g,i,before,epoch,false)
					if epoch!=g.generation:return
		19:
			var crowd=near(g,i,60,0,false)
			if crowd:
				var t=g.units[crowd[g.rng.randi_range(0,crowd.size()-1)]]
				if g.Bestiary.poison_immune(g,t):
					g.combat_note(t.name+" • Immune to the poisoned condition.")
				else:
					t.poisoned=true
					t.poison_turns=0
					g.combat_note(t.name+" turns a sickly green. Poisoned until cured or combat ends.")
		20:grant(h,"chaos_glow")
		21,22:
			var el="necrotic" if band==21 else "lightning"
			if not foes:g.combat_note("No visible foes within 30 ft.")
			var total=0
			var victims=await targets(g,i,foes,epoch)
			if epoch!=g.generation:return
			for j in victims:
				var t=g.units[j]
				var pool=[]
				var raw=g.Magic.dice(g,1 if band==21 else 4,10,pool)
				var amount=g.element_damage(t,el,raw)
				var before=t.hp
				await g.spell_effect("Chill Touch" if band==21 else "Lightning Bolt",h.pos,t.pos,[t.pos],epoch)
				if epoch!=g.generation:return
				await g.Damage.play(g,epoch,"Wild "+el,t.pos,pool,raw,false,{"quick":true})
				if epoch!=g.generation:return
				await g.wizard_damage(j,amount,false,epoch,true,"wild "+el,i)
				if epoch!=g.generation:return
				total+=maxi(0,before-t.hp)
			if band==21 and h.hp>0:heal(g,i,i,total)
		23:
			for j in near(g,i,30,0,false):grant(g.units[j],"chaos_pierce")
		24:
			var reward=sub
			var allies=near(g,i,300,1,false)
			allies.erase(i)
			match reward:
				1:heal(g,i,i,g.Magic.dice(g,2,10))
				2:
					allies.sort_custom(func(a,b):return g.units[a].hp-g.units[a].max_hp<g.units[b].hp-g.units[b].max_hp)
					if allies:heal(g,i,allies[0],g.Magic.dice(g,2,10))
					else:g.combat_note("No other conscious ally can receive the healing.")
				3,4:
					var gained=false
					for j in [i] if reward==3 else allies:
						if restore(g,j):
							gained=true
							break
					if not gained:g.combat_note("No eligible spell slot to restore.")
				5:
					var missing=h.level-h.get("sp",0)
					h.sp=h.level
					g.combat_note("%s regains %d Sorcery Points • %d/%d."%[h.name,missing,h.sp,h.level])
				6:
					for index in 8:odd(g,h,index)

	if epoch!=g.generation:return
	if transformed(h):
		h.haste_action=false
		h.other_spent=true
		h.turn_speed=0
		h.acted=true
		h.erase("tides")
	if is_instance_valid(g.arena):g.arena.queue_redraw()
	var changes=[]
	for j in mini(before_hp.size(),g.units.size()):
		var t=g.units[j]
		if before_hp[j]!=t.hp:changes.append("%s %+d HP"%[t.name,t.hp-before_hp[j]])
	if changes:
		g.combat_note("Wild Magic • "+", ".join(changes),"status")
	elif band in [21,22] or (band==14 and sub in [2,7]):
		g.combat_note("Wild Magic • No HP lost.","status")

static func transformed(h):
	return h.get("astral",false) or h.get("chaos_plant",false) or h.get("chaos_goat",false)

static func odd(g,h,k):
	grant(h,"odd_"+str(k),10,ODD[k])
	g.combat_note(h.name+" • "+ODD[k])
	if k==0:g.play_sound("heal")

static func local_tiles(g,h,feet):
	var tiles=[]
	var i=g.units.find(h)
	for q in g.footprint_cells(i,h.pos):
		var count=ceili(feet/5.0)
		for x in range(-count,count+1):
			for y in range(-count,count+1):
				var p=q+Vector2i(x,y)
				if p not in tiles and g.distance_ft(q,p)<=feet:tiles.append(p)
	return tiles

static func random_spell(g,i,epoch,d):
	var layer=g.Aoe.scope(g)
	await _random_spell(g,i,epoch,d)
	g.Aoe.close(layer)

static func _random_spell(g,i,epoch,d):
	var h=g.units[i]
	var crowd=near(g,i,60,0,false)
	var foes=near(g,i,60,-1)
	g.write_log("Runaway spell • No slot or concentration required.")
	match d:
		1:
			var close=near(g,i,10,-1)
			await g.Aoe.show(g,"Confusion",local_tiles(g,h,10),epoch,"psychic",{"targets":close})
			if epoch!=g.generation:return
			if not close:g.combat_note("No visible foes within 10 ft.")
			for j in close:
				var passed=await g.Aoe.save(g,j,4,g.Reactions.dc(g,h),"Confusion",epoch)
				if epoch!=g.generation:return
				if not passed:
					g.units[j].bound=true
					g.combat_note(g.units[j].name+" • Confused • loses the next turn.")
		2:
			var pool=[]
			var base=g.Magic.dice(g,8,6,pool)
			var cells=local_tiles(g,h,20)
			await g.spell_effect("Fireball",h.pos,h.pos,cells,epoch)
			if epoch!=g.generation:return
			await g.Damage.play(g,epoch,"Wild Fireball",h.pos,pool,base,false,{"shared":true})
			if epoch!=g.generation:return
			for j in near(g,i,20,0,false):
				var t=g.units[j]
				var passed=await g.Aoe.save(g,j,1,g.Reactions.dc(g,h),"Wild Fireball",epoch)
				if epoch!=g.generation:return
				var dmg=floori(base*.5) if passed else base
				await g.wizard_damage(j,g.element_damage(t,"fire",dmg),false,epoch,true,"wild Fireball",i)
				if epoch!=g.generation:return
		3:
			var patch=[]
			for x in g.map_size.x:
				for y in g.map_size.y:
					var p=Vector2i(x,y)
					if g.distance_ft(h.pos,p)<=20 and not g.fog.has(p):
						g.fog[p]=true
						patch.append(p)
			h.chaos_fog=patch
			await g.Aoe.show(g,"Fog Cloud",local_tiles(g,h,20),epoch)
		4,6:
			if not crowd:return
			var t=h if d==6 else g.units[crowd[g.rng.randi_range(0,crowd.size()-1)]]
			if not t.get("flying",false):
				t.pre_surge_flight=t.get("fly_speed",0)
				t.flying=true
				t.fly_speed=60 if d==4 else 0
				var spent=maxi(0,t.turn_speed-t.remaining)
				t.turn_speed=t.fly_speed
				t.remaining=maxi(0,t.turn_speed-spent)
				grant(t,"chaos_fly",100)
				g.combat_note(t.name+" rises from the floor.")
			else:g.combat_note(t.name+" is already airborne.")
		5:
			var grounded=near(g,i,10,0,false).filter(func(j):return not g.units[j].get("flying",false) and "prone" not in g.Charms.g_tags(g.units[j]))
			await g.Aoe.show(g,"Grease",local_tiles(g,h,10),epoch,"sap",{"targets":grounded})
			if epoch!=g.generation:return
			for j in grounded:
				var passed=await g.Aoe.save(g,j,1,g.Reactions.dc(g,h),"Grease",epoch)
				if epoch!=g.generation:return
				if not passed:await g.knock_prone(j)
				if epoch!=g.generation:return
		7:
			if not foes:g.combat_note("No visible foe within 60 ft for the darts.")
			if foes:
				var j=foes[0]
				if await g.Triggers.missiles(g,i,j,7,epoch):return
				for ray in 7:
					if epoch!=g.generation or g.units[j].hp<=0:return
					await g.spell_effect("Magic Missile",h.pos,g.units[j].pos,[],epoch)
					if epoch!=g.generation:return
					var roll_=g.rng.randi_range(2,5)
					await g.Damage.play(g,epoch,"Wild dart  %d/7"%(ray+1),g.units[j].pos,[[4,roll_-1]],roll_,false,{"quick":true})
					if epoch!=g.generation:return
					await g.wizard_damage(j,g.element_damage(g.units[j],"force",roll_),false,epoch,true,"wild dart",i)
		8:grant(h,"chaos_images",10,3)
		9:
			var saved=await g.Aoe.save(g,i,4,g.Reactions.dc(g,h),"Wild Polymorph",epoch)
			if g.generation!=epoch:return
			if not saved:
				grant(h,"chaos_goat",2)
				h.actions_left=0
				h.remaining=0
				h.bonus_spent=true
				h.reaction=false
				g.combat_note("A very surprised goat bleats where "+h.name+" was standing.")
		10:grant(h,"chaos_sight",600)
static func begin(g,i,epoch):
	var h=g.units[i]
	if h.get("chaos_regen",false) and not h.get("dead",false):heal(g,i,i,5)
	if h.has("chaos_friend") and h.hp>0:
		var friends=near(g,i,60,1,false)
		if h.chaos_friend=="Unicorn" and friends:
			friends.sort_custom(func(a,b):return g.units[a].hp<g.units[b].hp)
			heal(g,i,friends[0],g.Magic.dice(g,2,8)+2)
		else:
			var targets=near(g,i,60,-1)
			if targets:
				g.units[targets[0]].help_by=i
				g.combat_note(h.chaos_friend+" distracts "+g.units[targets[0]].name+".")
	if h.get("chaos_action",false):
		h.actions_left+=1
		h.erase("chaos_action")
	var echo=h.get("chaos_echo",false)
	var clock=h.get("chaos_clock",{})
	for tag in clock.keys():
		clock[tag]-=1
		if clock[tag]<=0:
			clock.erase(tag)
			if tag=="chaos_fly":
				if h.get("flying",false) and not g.land_creature(i,false):g.land_creature(i,true)
				h.fly_speed=h.get("pre_surge_flight",0)
				h.erase("pre_surge_flight")
			h.erase(tag)
	if h.get("surge_return",0)>0:h.surge_return-=1
	if echo and h.hp>0 and not h.get("dead",false):await roll(g,i,epoch,0,true)
static func end(g,i):
	var h=g.units[i]
	if h.has("chaos_blind"):h.erase("chaos_blind")
	for t in g.units:
		if t!=h and t.hp>0 and t.get("chaos_glow",false) and g.distance_ft(h.pos,t.pos)<=5:
			h.chaos_blind=true
			g.combat_note(h.name+" • Blinded by Wild Magic.")
	if h.get("chaos_fire",false) and (h.get("burning_web",false) or h.has("wild_web")):
		h.erase("wild_web")
		h.burning_web=false
		h.restrained=h.get("entangled_rope",false) or h.has("adhered") or h.has("gripped_by") or g.Charms.has(h,"Ensnaring Strike")
		g.combat_note("The enchanted fire burns through the web.")
	if h.get("chaos_fear",false) and h.get("chaos_clock",{}).get("chaos_fear",0)<=1:h.erase("chaos_fear")
	if h.get("astral",false) and h.get("chaos_clock",{}).get("astral",0)<=1:
		h.erase("astral")
		g.combat_note(h.name+" returns from the stars.")
static func returns(g,i):
	var h=g.units[i]
	if not h.get("dead",false) or h.get("surge_return",0)<=0:return false
	h.erase("surge_return")
	h.dead=false
	h.hp=h.max_hp
	g.revive(i)
	g.combat_note(h.name+" draws breath again. The surge has redeemed a life.")
	return true

# In-game notes describe the tactical rulings, including automatic targeting.
const GUIDE=[
"Roll again at the start of each of your next ten turns. An aftershock cannot start a second chain.",
"Roll a d4 for a visitor. It distracts a foe or heals an ally at the start of your next ten turns.",
"Recover 5 HP at the start of your next ten turns.",
"Impose disadvantage on the initial saves against your next saving throw spell within ten turns.",
"Roll a d8 for a strange effect lasting ten turns. Only the third eye changes your rolls.",
"Action spells instead take a bonus action for ten turns.",
"Vanish until the end of your next turn. You cannot act while away.",
"Maximize the initial damage dice of your next damaging spell within ten turns.",
"Resist all damage for ten turns.",
"Become a pot of leaves. You cannot act and take double damage until your next turn.",
"For ten turns, use Wild Leap to teleport up to 20 ft as a bonus action.",
"You and up to three allies within 30 ft turn invisible for ten turns. Attacking, casting a spell or dealing damage ends it for that creature.",
"Gain 2 AC and immunity to Magic Missile for ten turns.",
"Take one extra action. Off turn, the action waits until your next turn.",
"Roll a d10 for a free spell. These special versions use no concentration and can affect the caster.",
"For ten turns, burn through a web holding you at the end of your turn.",
"Once in the next hour, death returns you to life with full HP in your current body.",
"Your attacks have disadvantage through your next turn.",
"Choose an open square within 60 ft. Off turn, a destination is picked for you.",
"A random creature within 60 ft, possibly you, is poisoned until cured or combat ends. Immunity applies.",
"For ten turns, other creatures ending a turn within 5 ft of you are blinded through their next turn.",
"Drain 1d10 necrotic from each of up to three visible foes within 30 ft and heal for the HP they lost.",
"Strike up to three visible foes within 30 ft for 4d10 lightning each.",
"Everyone within 30 ft, including you, takes double piercing damage for ten turns.",
"A d6 restores HP, a spent slot, all your Sorcery Points, or unleashes every oddity at once."]
const TAGS={"chaos_echo":0,"chaos_friend":1,"chaos_regen":2,"chaos_save":3,"chaos_quick":5,"astral":6,"chaos_max":7,"chaos_resist":8,"chaos_plant":9,"chaos_leap":10,"chaos_invisible":11,"chaos_shield":12,"chaos_action":13,"chaos_fire":15,"chaos_fear":17,"chaos_glow":20,"chaos_pierce":23}
static func status(h,tag):
	if tag.begins_with("odd_"):return [QUIRKS[int(tag.trim_prefix("odd_"))],str(h[tag])]
	match tag:
		"chaos_friend":return [h[tag],CURE if h[tag]=="Unicorn" else ASSIST]
		"chaos_goat":return ["Goat","Wild Magic • Cannot act or move."]
		"chaos_fly":return ["Wild flight","Flying speed %d ft."%h.get("fly_speed",0)]
		"chaos_images":return ["Mirror Image","Wild Magic • %d duplicates left."%h[tag]]
		"chaos_sight":return ["See Invisibility","Wild Magic • See invisible creatures."]
	if TAGS.has(tag):return [TITLES[TAGS[tag]],GUIDE[TAGS[tag]]]
	return ["Wild Magic",tag.trim_prefix("chaos_").capitalize()]

static func show_chart(g,page):
	var box=VBoxContainer.new()
	var toggle=g.button(page,"Wild Magic   /   View the d100 table",func():
		box.visible=not box.visible)
	toggle.tooltip_text="See all 25 outcomes and the possible spells."
	page.add_child(box)
	box.visible=false
	for k in TITLES.size():
		g.label(box,"%02d–%02d   •   %s"%[4*k+1,4*k+4,TITLES[k]],17,Color("#f4cf8e"))
		g.label(box,GUIDE[k],15)
		var options=branches(k)
		for j in options.size():
			var item=options[j]
			g.label(box,"  d%d  ·  %d    %s  —  %s"%[SIDES[k],j+1,item.name,item.effect],15,Color("#93dcce"))

static func targets(g,i,foes,epoch):
	if foes.is_empty() or g.auto_combat:return foes.slice(0,3)
	var view=g.MapTargets.many(g,"Wild Magic • targets",foes,0,mini(3,foes.size()),[],Callable(),"Choose up to three highlighted tokens, then confirm.")
	if not is_instance_valid(view):return []
	var chosen=await view.resolved
	return chosen if epoch==g.generation else []

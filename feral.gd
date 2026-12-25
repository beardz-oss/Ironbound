extends RefCounted
const W=preload("res://wild.gd")
const G=preload("res://grove.gd")
const Zones=preload("res://moon_magic.gd")
const NEAR={"Leap":25,"Constrict":5,"Trample":5,"Roar":15,"Web":60,"Moonlight Step":30,"Land’s Aid":60,"Swallow":5,"Familiar • Help":60,"Move Moonbeam":60,"Guide pack":30}
const GRIP={"Giant Crab":[11,1],"Giant Scorpion":[13,2],"Crocodile":[12,1],"Giant Octopus":[13,1],"Giant Frog":[11,1],"Giant Toad":[12,1]}
const KNOCK={"Wolf":1,"Mastiff":1,"Dire Wolf":2,"Brown Bear":2,"Tiger":2,"Ankylosaurus":3}
const CHARGE={"Giant Goat":[2,4],"Boar":[1,6],"Giant Boar":[2,6],"Rhinoceros":[2,8],"Warhorse":[2,4],"Elk":[1,6]}
static func size(t):
	if W.active(t):return W.width(t.wild_form)
	return t.get("footprint",1)
static func weapon(h):
	var b=W.body(h)
	var a=h.get("wild_attack","")
	var w=b.attacks.get(a,b.attacks[b.multi[0] if b.multi else b.attacks.keys()[0]]).duplicate(true)
	w.element=lunar_type(h,w.element)
	return w
static func lunar_available(h):
	return W.moon(h) and W.active(h) and h.level>=6
static func lunar_type(h,kind):
	return "radiant" if lunar_available(h) and h.get("decisions",{}).get("Lunar Radiance","Radiant")=="Radiant" else kind
static func build_lunar(g,page):
	var selector=OptionButton.new()
	selector.name="LunarDamage"
	selector.add_item("Lunar Radiance: Radiant")
	selector.add_item("Lunar Radiance: Normal damage")
	selector.tooltip_text="Choose before attacking. Applies automatically to Beast attacks, including Auto-Combat and reactions. Normal keeps each attack's original damage type. No action or resource cost."
	selector.visible=false
	page.add_child(selector)
	selector.item_selected.connect(func(choice):
		if g.busy or g.finished or g.auto_combat or g.order.is_empty():return
		var h=g.units[g.order[g.turn]]
		if not h.hero or not lunar_available(h):return
		g.Triggers.set_choice(g,h,"Lunar Radiance","Radiant" if choice==0 else "Normal")
		g.refresh_combat()
		g.store_turn(g.generation))
static func refresh_lunar(g,h):
	var selector=g.class_box.get_node("LunarDamage")
	selector.visible=h.get("hero",false) and lunar_available(h)
	selector.select(0 if h.get("decisions",{}).get("Lunar Radiance","Radiant")=="Radiant" else 1)
	selector.disabled=g.end_button.disabled
static func controls(g,h,i,d,page):
	var b=W.body(h)
	var o=G.option
	g.label(page,"Beast actions    /    "+h.wild_form,17,G.GOLD)
	g.label(page,G.info(g,h,h.wild_form),14)
	var can=h.actions_left>0 and not h.has("swallowing")
	if b.multi:
		o.call(g,d,page,"Multiattack    /    "+" + ".join(b.multi),"One action • Make the listed attacks against one visible enemy in melee reach, in sequence. Later attacks stop if the target falls or is no longer legal. No limited resource.",select_attack.bind(g,i,"Multiattack"),g.Focus.normal(h)>0)
		if h.wild_form=="Lion":o.call(g,d,page,"Rend + Roar","One action • Make one Rend weapon attack and then Roar at the same enemy (Wisdom DC 11 or frightened). No limited resource. Choose a visible enemy within melee reach.",select_attack.bind(g,i,"Rend + Roar"),g.Focus.normal(h)>0)
	for a in b.attacks:
		var w=b.attacks[a]
		o.call(g,d,page,a+"    /    "+G.dice(w),"Attack action • Choose a visible enemy within the listed range. No separate class resource cost."+(" After throwing a Rock, recharge on 6 at the start of your turn." if a=="Rock" else "")+"\n\n"+G.info(g,h,h.wild_form),select_attack.bind(g,i,a),can and (a!="Rock" or not h.get("rock_used",false)))
	for key in b.special:
		match key:
			"Nimble Escape":
				for which in ["Disengage","Hide"]:
					o.call(g,d,page,"Nimble Escape   /   "+which,("Bonus action • Move without opportunity attacks this turn. No limited resource." if which=="Disengage" else "Bonus action • Attempt to hide where cover or obscurement permits. Requires a valid hiding place; no limited resource."),nimble.bind(g,h,i,which),not h.bonus_spent and (which=="Disengage" or g.can_hide(i)))
			"Rampage":
				if h.get("rampage",false):o.call(g,d,page,"Rampage   /   Bonus action","Bonus action • After damaging an already bloodied enemy, gain half your speed in movement and one Bite. Once per rest; requires this form’s Rampage trigger.",rampage.bind(g,h),not h.bonus_spent)
			"Bubble Dash":
				o.call(g,d,page,"Bubble Dash   /   Bonus action","Bonus action • Requires standing in water. Disengage and gain swim movement (half swim speed for Giant Seahorse, full swim speed otherwise). No limited resource.",bubble.bind(g,h),not h.bonus_spent and wet(g,h))
			"Ink Cloud":g.label(page,"Ink Cloud triggers automatically in water if your reaction is available.",14)
			_:
				var ready=not h.bonus_spent if key=="Trample" else g.Focus.normal(h)>0
				if key=="Web" and h.get("web_used",false):ready=false
				if key=="Swallow" and not g.units.any(func(t):return t.get("gripped_by",-1)==i):ready=false
				target_button(g,d,page,i,key,ready)
	if h.has("swallowing") or g.units.any(func(t):return t.get("gripped_by",-1)==i):
		o.call(g,d,page,"Release grip","Free • Release all creatures in your grip and disgorge any swallowed creature. No action or resource cost.",func():release(g,i);g.refresh_combat())
	if leap(h)>0:
		target_button(g,d,page,i,"Leap",h.remaining>=5 and not h.prone and not h.flying)
	elif W.has_trait(h,"Running Leap"):g.label(page,"Run 10 ft straight to unlock a 25 ft leap.",14)
	if b.burrow:g.label(page,"Burrowing • Move normally through mud, banks, loose scree and snowdrifts.",14)
	if b.fly or b.swim or b.climb:
		g.label(page,"Movement    /    "+h.wild_mode,16,G.GOLD)
		var row=HBoxContainer.new()
		page.add_child(row)
		for mode in ["Walk","Fly","Swim","Climb"]:
			if mode!="Walk" and not b[mode.to_lower()]:continue
			var ok=mode!=h.wild_mode and (mode=="Fly" or W.fits(g,i,h.wild_form,h.pos)) and (mode!="Fly" or not h.prone)
			o.call(g,d,row,mode,"Free • Change movement mode and speed. Distance already traveled counts; no action or resource cost. Must fit when landing and cannot take flight while prone. Land before melee attacks.",mode_change.bind(g,h,i,mode),ok)
static func target_button(g,d,page,i,key,ready):
	var note={
		"Leap":"Movement only • No action or resource cost. Spend distance traveled to clear a gap. Requires clear visible landing space, sufficient movement and no threatened departure, grip, restraint, prone or flying state.",
		"Web":"Action • Visible enemy • Dexterity DC 13 or Restrained by a web (AC 10, 5 HP). After use, recharge on 5–6 at the start of your turn; no other resource cost.",
		"Roar":"Action • Visible enemy • Wisdom DC 11 or frightened. No limited resource; requires a Beast form with Roar.",
		"Constrict":"Action • Visible enemy • Strength save or bludgeoning damage and grapple. Giant Constrictor: DC 14, 2d8+4, Large or smaller. Other constrictor: DC 12, 3d4, Medium or smaller. No limited resource.",
		"Trample":"Bonus action • Adjacent prone enemy • Dexterity DC 16, 2d10+6 bludgeoning damage, half on success. Requires Elephant form; no limited resource.",
		"Swallow":"Action • Enemy already held in your grip • Swallow a Tiny/Small foe (Medium allowed for Giant Toad). Target is restrained inside you with total cover; digestion applies on subsequent turns. Requires a form with Swallow. No limited resource.",
		"Familiar • Help":"Free • Once per turn • Visible enemy • Requires a summoned familiar. Distract the foe, granting advantage to the next allied attack against it. No additional slot or Wild Shape use.",
		"Moonlight Step":"Bonus action • Spend 1 Moonlight Step use • Circle of the Moon level 10. Teleport to a clear visible square, with no intervening fog, and gain advantage on your next attack this turn. Wisdom-modifier uses recover on a long rest; a level 2+ slot restores one use.",
		"Land’s Aid":"Magic action • Spend 1 Wild Shape use • Circle of the Land. Choose a 10-ft-radius burst, then enemies and optionally one ally in it. Enemies make Constitution saves for half of 2d6 necrotic damage (3d6 at level 10); heal the ally by the same number of d6, rolled separately. Recover one use on a short rest, all on a long rest.",
		"Move Moonbeam":"Magic action • No additional slot • Requires concentration on Moonbeam. Move the beam center up to 60 ft from its current center to a point visible to you; concentration continues.",
		"Guide pack":"Free • No additional slot • Requires concentration on Conjure Animals and movement since your last command. Move the pack center up to 30 ft from its current center to a valid visible square."}
	G.option(g,d,page,key+"    /    %d ft"%reach(g.units[i],key),note.get(key,key+" • Choose a highlighted square.")+"\nTarget range: %d ft. Choose on the map; cancel without spending."%reach(g.units[i],key),aim.bind(g,i,key),ready)
static func circle_controls(g,h,i,d,page):
	if h.has("familiar"):target_button(g,d,page,i,"Familiar • Help",not h.get("help_used",false))
	if W.moon(h) and h.level>=10:target_button(g,d,page,i,"Moonlight Step",not h.bonus_spent and W.steps(g,h)>0)
	if W.land(h):target_button(g,d,page,i,"Land’s Aid",g.Focus.normal(h)>0 and h.power>0)
	if h.has("focus") and h.focus.has("center"):
		if h.focus.spell=="Moonbeam":target_button(g,d,page,i,"Move Moonbeam",g.Focus.normal(h)>0)
		elif h.focus.spell=="Conjure Animals":target_button(g,d,page,i,"Guide pack",h.get("pack_move",false))
static func select_attack(g,i,key):
	var h=g.units[i]
	h.wild_attack=key
	h.ranged=key=="Rock"
	g.spell_choice=""
	g.targeting=true
	g.refresh_combat()
static func mode_change(g,h,i,mode):
	h.flying=mode=="Fly"
	h.wild_mode=mode
	W.stride(g,i)
	G.finish(g,h,i,"%s • %d ft left"%[mode,h.remaining])
static func nimble(g,h,i,which):
	if h.bonus_spent:return
	h.bonus_spent=true
	if which=="Hide":
		g.busy=true
		await g.attempt_hide(i)
		g.busy=false
	else:h.disengaged=true
	G.finish(g,h,i,"Nimble Escape • "+which)
static func wet(g,h):
	return g.terrain.get(h.pos,"")=="river" and g.landscape.get("cells",{}).get(h.pos,"water")=="water"
static func bubble(g,h):
	h.bonus_spent=true
	h.disengaged=true
	h.remaining+=int(W.body(h).swim/(2.0 if h.wild_form=="Giant Seahorse" else 1.0))
	g.combat_note(h.name+" darts through the water without provoking attacks.")
	g.refresh_combat()
static func rampage(g,h):
	h.rampage=false
	h.bonus_spent=true
	h.rampage_attack=true
	h.wild_spent=true
	h.remaining+=floori(h.speed*.5)
	g.combat_note("Rampage • Move up to half speed and Bite once.")
	g.refresh_combat()
static func began(g,i):
	var h=g.units[i]
	for t in g.units:
		if t.get("help_by",-1)==i:t.erase("help_by")
		if t.get("wisp_by",-1)==i:t.erase("wisp_by")
		if t.get("venom_by",-1)==i:
			t.erase("venom_by")
			t.poisoned=false
		if t.get("flash_by",-1)==i:t.erase("flash_by")
	for key in ["moon_adv","renewed","primal_used","help_used","rampage","rampage_attack","wild_direction","pack_move"]:h.erase(key)
	if not W.druid(h):return
	h.erase("stride_debt")
	h.wild_charge=0
	for pair in [["rock_used",6],["web_used",5]]:
		if not h.get(pair[0],false):continue
		var die=g.rng.randi_range(1,6)
		h[pair[0]]=die<pair[1]
		g.combat_note("%s • %s recharge d6 [%d] vs %d • %s"%[h.name,pair[0].get_slice("_",0).capitalize(),die,pair[1],"waiting" if h[pair[0]] else "ready"],"roll")
static func step(g,i,delta):
	var h=g.units[i]
	h.pack_move=true
	if W.active(h):
		h.wild_charge=(h.get("wild_charge",0) if delta==h.get("wild_direction",Vector2i.ZERO) else 0)+5
		h.wild_direction=delta
		for j in g.units.size():
			var t=g.units[j]
			if t.get("swallowed_by",-1)==i:t.pos=h.pos
			elif t.get("gripped_by",-1)==i and g.unit_distance(i,j,h.pos,t.pos)>h.get("grip_range",5):release_one(t)
static func charge(g,i,j):
	var h=g.units[i]
	var target=g.units[j]
	var run=h.get("wild_charge",0)
	if run<20:return false
	var diff=target.pos-h.pos
	return diff.sign()==h.get("wild_direction",Vector2i.ZERO) and run>=(30 if h.wild_form=="Allosaurus" else 20)
static func sequence(g,i,j,epoch,limited):
	var h=g.units[i]
	var b=W.body(h)
	var plan=[weapon(h).name]
	if not limited:
		if h.wild_attack=="Multiattack":plan=b.multi
		if h.wild_attack=="Rend + Roar":plan=["Rend","Roar"]
	for k in plan:
		if epoch!=g.generation or g.finished or not W.active(h) or not g.legal_attack(i,j):break
		if k in ["Constrict","Roar"]:
			if valid_for(g,i,k,g.units[j].pos):await special(g,i,j,k,epoch)
			continue
		if k=="Rock":
			if h.get("rock_used",false):break
			h.rock_used=true
		await g.resolve_attack(i,j,false,epoch,b.attacks[k])
		if epoch!=g.generation:return
		if h.get("pounce",false):
			h.erase("pounce")
			if g.legal_attack(i,j):await g.resolve_attack(i,j,false,epoch,b.attacks.Bite)
	if epoch!=g.generation:return
	h.wild_charge=0
	if h.wild_attack=="Rock":
		h.wild_attack="Multiattack"
		h.ranged=false
static func struck(g,i,j,w,prior):
	var h=g.units[i]
	var t=g.units[j]
	var n=h.wild_form
	if n=="Giant Hyena" and prior<=t.max_hp*.5 and prior>t.hp and not h.get("wild_spent",false):h.rampage=true
	if t.hp<=0:return
	var cap=KNOCK.get(n,0)
	if n=="Brown Bear" and w.name!="Claw":cap=0
	if charge(g,i,j):
		if n in CHARGE:cap=1 if n=="Boar" else 2
		if n=="Elephant":cap=3
		if n=="Allosaurus" and w.name=="Claws" and size(t)<=2:
			h.pounce=true
			cap=2
	if cap>=size(t):
		await g.knock_prone(j)
		g.combat_note("%s • %s knocks %s prone"%[n,w.name,t.name],"status")
	if n in GRIP and w.name!="Sting" and size(t)<=GRIP[n][1]:grip(g,i,j,GRIP[n][0],n in ["Giant Octopus","Crocodile"],5)
	if n=="Giant Centipede" and not t.get("poisoned",false) and "poison" not in t.get("defenses",[[]])[0]:
		t.poisoned=true
		t.venom_by=i
		g.combat_note(t.name+" • Poisoned until the centipede’s next turn.")
static func grip(g,i,j,dc,restrain,r):
	var t=g.units[j]
	var h=g.units[i]
	var count=g.units.filter(func(x):return x.get("gripped_by",-1)==i and x.hp>0).size()
	if count>=(2 if h.wild_form in ["Giant Crab","Giant Scorpion"] else 1):return
	t.gripped_by=i
	t.grip_dc=dc
	h.grip_range=r
	t.remaining=0
	if restrain and not t.get("restrained",false):
		t.restrained=true
		t.grip_restrains=true
	g.combat_note("%s holds %s • %s • escape DC %d"%[h.name,t.name,"grappled and restrained" if restrain else "grappled",dc])
static func release_one(t):
	t.erase("gripped_by")
	t.erase("engulfed")
	t.erase("grip_dc")
	if t.get("grip_restrains",false):
		t.restrained=false
		t.erase("grip_restrains")
static func release(g,i):
	for t in g.units:
		if t.get("gripped_by",-1)==i:release_one(t)
	if g.units[i].has("swallowing"):disgorge(g,i)
static func disgorge(g,i):
	var h=g.units[i]
	var j=h.swallowing
	var t=g.units[j]
	h.erase("swallowing")
	t.erase("swallowed_by")
	t.restrained=false
	t.prone=true
	for rad in range(1,8):
		for x in range(-rad,rad+1):
			for y in range(-rad,rad+1):
				var p=h.pos+Vector2i(x,y)
				if g.footprint_clear(j,p,false):
					t.pos=p
					return
static func escape(g,i):
	var epoch=g.generation
	var t=g.units[i]
	if t.has("swallowed_by"):
		g.combat_note(t.name+" struggles inside the Beast.")
		return true
	if t.has("wild_web"):
		var die=g.lucky_d20(i)
		var w=g.weapon_data(i)
		var total=die+w.bonus
		var hit=die==20 or (total>=10 and die!=1)
		var display=g.Dice.build(die,die,0,w.bonus,10,w.name+"  →  Web","HIT" if hit else "MISS",hit,"AC",die==20)
		var log="%s attacks the web • d20 %d %+d = %d vs AC 10"%[t.name,die,w.bonus,total]
		await g.Dice.play(g,epoch,display,t.pos,log)
		if epoch!=g.generation:return true
		await g.MonsterFX.run(g,g.attack_profile(i,w.name,"melee"),i,i,epoch,hit)
		if epoch!=g.generation:return true
		if hit:
			var pool=[]
			var harm=maxi(1,g.Magic.dice(g,w.dice,w.sides,pool)+w.damage)
			await g.Damage.play(g,epoch,w.name,t.pos,pool,harm,false,{"quick":true})
			if epoch!=g.generation:return true
			t.wild_web-=harm
			if t.wild_web<=0:
				t.erase("wild_web")
				t.restrained=false
				g.combat_note(t.name+" tears free of the web.")
		return true
	if not t.has("gripped_by"):return false
	# A pinned melee creature with a reachable captor can fight back.
	var holder=t.gripped_by
	if not t.get("restrained",false) and g.legal_attack(i,holder) and t.hp>t.max_hp/3.0:return false
	var trace={"who":i}
	var die=g.ControlMagic.check(g,i,0 if t.stats[0]>=t.stats[1] else 1,false,false,trace)
	var bonus=maxi(g.mod(t.stats[0]),g.mod(t.stats[1]))
	await g.check_animation(t.pos,die+bonus,t.grip_dc,bonus,epoch,"Break grip",{},trace)
	if epoch!=g.generation:return true
	if die+bonus>=t.grip_dc:release_one(t)
	return true
static func reasons(g,i,j,adv,dis):
	var a=g.units[i]
	var t=g.units[j]
	if a.get("moon_adv",false):adv.append("Moonlight Step")
	if t.get("outlined",false):adv.append("Faerie Fire")
	if t.has("guiding_until"):adv.append("Guiding Bolt")
	if t.has("help_by") and a.hero:adv.append("Familiar • Help")
	if t.has("flash_by"):adv.append("Blinded target")
	if a.has("flash_by"):dis.append("Blinded attacker")
	if a.has("gripped_by") and a.gripped_by!=j:dis.append("Grappled")
	if W.has_trait(a,"Bloodied Fury") and a.hp*2<=a.max_hp:adv.append("Bloodied Fury")
	if a.get("wild_form","") in ["Hunter Shark","Piranha"] and t.hp<t.max_hp:adv.append("Wounded prey")
static func consume(a,t):
	a.erase("moon_adv")
	t.erase("guiding_until")
	if a.hero:t.erase("help_by")
static func bonus_damage(g,t,n,count,sides,kind,crit,parts,pool=null):
	var d=g.Magic.dice(g,count*(2 if crit else 1),sides,pool)
	g.combat_note("%s • +%d %s"%[n,d,kind],"damage")
	return g.Impact.part(g,t,parts,kind,d)
static func damage(g,i,j,w,base,kind,crit,epoch,parts=null,pool=null):
	var h=g.units[i]
	var t=g.units[j]
	var n=h.get("wild_form","")
	kind=lunar_type(h,kind)
	var primal=W.druid(h) and h.level>=7 and h.get("fury","Primal Strike")=="Primal Strike" and i==g.order[g.turn] and not h.get("primal_used",false)
	var element=""
	if primal:
		if g.auto_combat:
			if primal:element="lightning"
		else:
			var d=G.window(g,h.name+"   /   "+w.name+" hits "+t.name)
			var page=VBoxContainer.new()
			d.add_child(page)
			var fury
			if primal:
				g.label(page,"Primal Strike   /   Once on your turn",16,G.GOLD)
				fury=g.Training.select_box(page,["Save for later","Cold","Fire","Lightning","Thunder"])
			d.ok_button_text="Resolve hit"
			d.popup_centered(Vector2i(470,240))
			await d.visibility_changed
			if epoch!=g.generation:return 0
			if fury and fury.selected>0:element=fury.get_item_text(fury.selected).to_lower()
	var dmg=g.Kit.strike(g,h,t,base,kind,parts,crit,pool)
	if W.active(h):
		g.combat_note("%s • %s • %s damage"%[n,w.name,kind])
		if w.get("venom",[]):dmg+=bonus_damage(g,t,"Venom",w.venom[0],w.venom[1],"poison",crit,parts,pool)
		if charge(g,i,j) and n in CHARGE and size(t)<=(1 if n=="Boar" else 2):
			dmg+=bonus_damage(g,t,"Charge",CHARGE[n][0],CHARGE[n][1],kind,crit,parts,pool)
	if element!="":
		h.primal_used=true
		dmg+=bonus_damage(g,t,"Primal Strike",1,8,element,crit,parts,pool)
	if not h.ranged and h.get("focus",{}).get("spell","")=="Fount of Moonlight":dmg+=bonus_damage(g,t,"Fount of Moonlight",2,6,"radiant",crit,parts,pool)
	return dmg

static func aim(g,i,key):
	if g.busy or g.finished or g.order[g.turn]!=i:return
	g.spell_choice=key
	g.spell_payment="wild"
	g.targeting=false
	g.refresh_combat()
static func reach(h,k):return leap(h) if k=="Leap" else 10 if k=="Constrict" and h.get("wild_form","")=="Giant Constrictor Snake" else NEAR[k]
static func valid_for(g,i,key,p):
	var h=g.units[i]
	if key not in NEAR or h.hp<=0:return false
	if key=="Move Moonbeam" and h.get("focus",{}).get("spell","")!="Moonbeam":return false
	if key=="Guide pack" and (not h.get("pack_move",false) or h.get("focus",{}).get("spell","")!="Conjure Animals"):return false
	if key=="Familiar • Help" and (not h.has("familiar") or h.get("help_used",false)):return false
	if key=="Moonlight Step" and (not W.moon(h) or h.level<10 or W.steps(g,h)<1 or h.bonus_spent):return false
	if key=="Land’s Aid" and (not W.land(h) or h.power<=0):return false
	if key=="Web" and h.get("web_used",false):return false
	if key in ["Swallow","Constrict","Roar","Trample","Web"] and key not in W.body(h).get("special",[]):return false
	if key=="Leap":return can_jump(g,i,p)
	if not Rect2i(Vector2i.ZERO,g.map_size).has_point(p):return false
	var origin=h.focus.center if key in ["Move Moonbeam","Guide pack"] and h.has("focus") else h.pos
	if g.distance_ft(origin,p)>reach(h,key) and (origin!=h.pos or not g.footprint_cells(i,h.pos).any(func(q):return g.distance_ft(q,p)<=reach(h,key))):return false
	if not g.visible_between(h.pos,p) or g.terrain.get(p,"") in ["wall","arcane"]:return false
	if key=="Moonlight Step":return g.occupant(p)<0 and g.footprint_clear(i,p,false) and not g.fog_between(h.pos,p)
	if key=="Guide pack":return Zones.open_pack(g,p)
	if key in ["Land’s Aid","Move Moonbeam"]:return true
	var j=g.occupant(p)
	if j<0 or g.units[j].hero or g.Stealth.unseen(g,j,i):return false
	var t=g.units[j]
	if key=="Trample":return t.prone
	if key=="Constrict":return size(t)<=(2 if h.wild_form=="Giant Constrictor Snake" else 1)
	if key=="Swallow":
		return t.get("gripped_by",-1)==i and (str(t.race).get_slice(" ",0) in ["Tiny","Small"] or (h.wild_form=="Giant Toad" and size(t)==1))
	return true
static func special(g,i,j,key,epoch):
	var h=g.units[i]
	var t=g.units[j]
	match key:
		"Trample","Constrict":
			var stomp=key=="Trample"
			var giant=h.wild_form=="Giant Constrictor Snake"
			var dc=16 if stomp else (14 if giant else 12)
			await g.MonsterFX.run(g,g.attack_profile(i,key,"melee"),i,j,epoch)
			if epoch!=g.generation:return
			var passed=await g.Aoe.save(g,j,1 if stomp else 0,dc,key,epoch)
			if epoch!=g.generation:return
			if passed and not stomp:return
			var pool=[]
			var dmg=g.Magic.dice(g,2,10,pool)+6 if stomp else (g.Magic.dice(g,2,8,pool)+4 if giant else g.Magic.dice(g,3,4,pool))
			await g.Damage.play(g,epoch,key,t.pos,pool,dmg)
			if epoch!=g.generation:return
			if passed:dmg=floori(dmg*.5)
			await g.wizard_damage(j,g.element_damage(t,"bludgeoning",dmg),false,epoch,true,key)
			if g.generation==epoch and not stomp and t.hp>0:grip(g,i,j,dc,false,reach(h,key))
		"Web":
			h.web_used=true
			await g.MonsterFX.run(g,g.attack_profile(i,key,"ranged"),i,j,epoch)
			if epoch!=g.generation:return
			var saved=await g.Aoe.save(g,j,1,13,key,epoch)
			if epoch!=g.generation:return
			if not saved:
				t.wild_web=5
				t.restrained=true
				g.combat_note(t.name+" • Restrained by web • AC 10 • 5 HP")
		"Roar":
			g.Stealth.reveal(g,h,"roaring")
			await g.MonsterFX.run(g,g.attack_profile(i,key,"melee"),i,j,epoch)
			if epoch!=g.generation:return
			var saved=await g.Aoe.save(g,j,4,11,key,epoch)
			if epoch!=g.generation:return
			if not saved:
				t.fear=i
				g.combat_note(t.name+" • Frightened")
		"Swallow":
			release_one(t)
			h.swallowing=j
			t.swallowed_by=i
			t.swallow_turn=g.turn_stamp
			t.pos=h.pos
			t.restrained=true
			g.combat_note(t.name+" is swallowed and has total cover.")
		"Familiar • Help":
			h.help_used=true
			t.help_by=i
			g.combat_note("The Fey "+h.familiar+" distracts "+t.name+". Next allied attack has Advantage.")

static func aid_choice(g,i,p):
	var foes=[];var allies=[]
	for j in g.units.size():
		if not g.present(j) or not Zones.contains(g,j,p,false):continue
		if g.units[j].hero:allies.append(j)
		elif g.units[j].hp>0:foes.append(j)
	g.MapTargets.many(g,"Land’s Aid • thorns",foes,0,foes.size(),foes,func(chosen):
		g.MapTargets.many(g,"Land’s Aid • healing",allies,0,1,[],func(healed):
			await activate(g,p,healed[0] if healed else -1,chosen),"Click an ally in the ring, or confirm without healing."),"Click foes in the ring to include or exclude them.")
static func activate(g,p,heal=-2,foes=[]):
	var layer=g.Aoe.scope(g)
	await _activate(g,p,heal,foes)
	g.Aoe.close(layer)

static func _activate(g,p,heal=-2,foes=[]):
	var key=g.spell_choice
	var i=g.order[g.turn]
	var h=g.units[i]
	if g.busy or g.finished or key not in NEAR or not valid_for(g,i,key,p):return
	var epoch=g.generation
	var j=g.occupant(p)
	if key=="Land’s Aid" and heal==-2:
		aid_choice(g,i,p)
		return
	if key in ["Moonlight Step","Trample"]:
		if h.bonus_spent:return
		h.bonus_spent=true
	elif key not in ["Leap","Familiar • Help","Guide pack"] and not g.use_action():return
	g.busy=true
	g.spell_choice=""
	g.refresh_combat()
	g.combat_note(h.name+" • "+key)
	match key:
		"Leap":
			var old=h.pos
			var cost=g.distance_ft(old,p)
			h.remaining-=cost
			g.Records.add(h,"feet",cost)
			h.pos=p
			await g.Zones.moved(g,i,old,epoch)
			if epoch!=g.generation:return
			step(g,i,p-old)
			h.wild_charge=0
			h.erase("wild_direction")
			g.arena.follow_step(i,old,0.22)
			g.combat_note("%s leaps %d ft • %d ft remaining"%[h.name,cost,h.remaining])
			await Zones.contact(g,i,epoch)
		"Moonlight Step":
			h.steps_left=W.steps(g,h)-1
			var old=h.pos
			h.pos=p
			await g.Zones.moved(g,i,old,epoch,false)
			if epoch!=g.generation:return
			step(g,i,p-old)
			h.erase("pack_move")
			h.moon_adv=true
			h.wild_charge=0
			g.arena.focus_cell(p)
			g.arena.bloom(i)
			g.play_sound("heal")
			g.combat_note("Moonlight Step • Advantage on the next attack this turn.")
			await Zones.contact(g,i,epoch)
		"Land’s Aid":
			h.power-=1
			var count=3 if h.level>=10 else 2
			var dc=8+g.Progress.pb(h.level)+g.mod(h.stats[4])
			var pool=[]
			var value=g.Magic.dice(g,count,6,pool)
			var affected=foes.duplicate()
			if heal>=0:affected.append(heal)
			var tiles=Zones.preview(g,p,key)
			await g.Aoe.show(g,key,tiles,epoch,"nature",{"targets":affected})
			if epoch!=g.generation:return
			if foes:
				await g.Damage.play(g,epoch,key,p,pool,value,false,{"shared":true})
				if epoch!=g.generation:return
			if heal>=0:
				var a=g.units[heal]
				var restored=mini(a.max_hp-a.hp,g.Magic.dice(g,count,6))
				if a.hp==0:g.revive(heal)
				a.hp+=restored
				g.Records.heal(h,a,restored)
				g.combat_note("%s • flowers restore %d HP"%[a.name,restored])
			for enemy in foes:
				var passed=await g.Aoe.save(g,enemy,2,dc,key,epoch)
				if epoch!=g.generation:return
				var damage=floori(value*.5) if passed else value
				await g.wizard_damage(enemy,g.element_damage(g.units[enemy],"necrotic",damage),false,epoch,true,key)
				if epoch!=g.generation:return
		"Guide pack","Move Moonbeam":
			h.pack_move=false
			var tiles=g.Hazards.filter_cells(g,h.focus.get("cast_origin",h.pos),h.focus.rank,Zones.preview(g,p,h.focus.spell))
			await g.Aoe.show(g,h.focus.spell,tiles,epoch,"",{"player":true})
			if epoch!=g.generation:return
			await Zones.place(g,i,p,h.focus.rank,epoch)
		_:await special(g,i,j,key,epoch)
	if epoch!=g.generation:return
	g.arena.fx.clear()
	g.busy=false
	g.check_end()
	g.refresh_combat()

static func leap(h):
	if W.has_trait(h,"Running Leap") and h.get("wild_charge",0)>=10:return 25
	if W.has_trait(h,"Standing Leap"):return 10 if h.wild_form=="Frog" else 20
	if W.has_trait(h,"Jumper"):return h.stats[1] if h.get("wild_charge",0)>=10 else floori(h.stats[1]/2.0)
	return 0

static func can_jump(g,i,p):
	var h=g.units[i]
	var cost=g.distance_ft(h.pos,p)
	if cost==0 or h.prone or h.flying or h.has("gripped_by") or h.get("restrained",false) or h.get("adhered",false):return false
	if cost>mini(h.remaining,leap(h)) or not g.footprint_clear(i,p,false):return false
	if not g.visible_between(h.pos,p) or g.threats(i,h.pos,p):return false
	for cell in g.footprint_cells(i,p):
		if g.terrain.get(cell,"")=="river" and g.landscape.get("cells",{}).get(cell,"water") in ["pit","chasm"]:return false
	return true

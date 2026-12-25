extends RefCounted
const SpeciesCore=preload("res://species_core.gd")
const Ancestry=preload("res://ancestry.gd")
const COLORS={"Red":"fire","Black":"acid","Blue":"lightning","Green":"poison","White":"cold","Brass":"fire","Bronze":"lightning","Copper":"acid","Gold":"fire","Silver":"cold"}
static func drake(g,h):
	return h.get("hero",true) and g.Ancestry.entry(h.get("race","Human")).get("base","")=="Dragonborn"
static func element(h):return COLORS.get(h.get("dragon","Red"),"fire")
static func legacy(h):return Ancestry.entry(h.get("race","")).get("source","")=="srd-2014"
static func count(h):
	return 2+int(h.level>=6)+int(h.level>=11)+int(h.level>=16) if legacy(h) else 1+int(h.level>=5)+int(h.level>=11)+int(h.level>=17)
static func sides(h):return 6 if legacy(h) else 10
static func save_stat(h):return 2 if legacy(h) and element(h) in ["poison","cold"] else 1
static func shapes(h):return ["Line"] if legacy(h) and h.get("dragon","Red") in ["Black","Blue","Brass","Bronze","Copper"] else (["Cone"] if legacy(h) else ["Cone","Line"])
static func maximum(g,h):return 1 if legacy(h) else g.Progress.pb(h.level)
static func left(g,h):return maxi(0,maximum(g,h)-h.get("breaths",0))
static func dc(g,h):return 8+g.Progress.pb(h.level)+g.mod(h.stats[2])
static func description(g,h):
	var action="Use an action" if legacy(h) else "Replace one attack"
	var shape=("30 ft line" if shapes(h)==["Line"] else "15 ft cone") if legacy(h) else "15 ft cone or 30 ft line"
	return "%s dragon • %s resistance • Breath Weapon %d/%d\n%s with a %s. %dd%d %s damage, %s DC %d for half. Hits allies. %s restores uses."%[h.get("dragon","Red"),element(h),left(g,h),maximum(g,h),action,shape,count(h),sides(h),element(h),"CON" if save_stat(h)==2 else "DEX",dc(g,h),"Short or long rest" if legacy(h) else "Long rest"]
static func picker(g,page):
	if not drake(g,{"race":g.draft.species}):return
	g.label(page,"Draconic ancestry   /   Breath and resistance",17,Color("#f6cd89"))
	var keys=COLORS.keys()
	var box=g.Training.select_box(page,keys.map(func(k):return k+"   •   "+COLORS[k].capitalize()))
	box.select(keys.find(g.draft.get("dragon","Red")))
	box.item_selected.connect(func(i):g.draft.dragon=keys[i])
static func build(g,parent):
	for choice in ["Cone","Line","Path","Leap","Feline"]:
		var btn=g.button(parent,choice,select.bind(g,choice))
		btn.name="Ancestry"+choice
static func refresh(g,h):
	for mode in ["Cone","Line","Path","Leap","Feline"]:
		var b=g.class_box.get_node("Ancestry"+mode)
		if mode=="Feline":
			b.visible=g.BoyzTraits.cat(h) and not g.Wild.active(h)
			b.text="Feline Agility"
			b.tooltip_text="Free • Double your speed for this turn. Requires movement remaining and a ready use. Recharge by moving 0 feet on a later turn; no spell slot or class resource cost."
			b.disabled=g.end_button.disabled or h.get("feline_spent",false) or h.remaining<=0
			continue
		if mode=="Leap":
			b.visible=h.get("chaos_leap",false)
			b.disabled=g.end_button.disabled or h.bonus_spent
			b.text="Wild Leap • 20 ft"
			b.tooltip_text="Bonus action • Wild Magic effect • No additional resource cost\nTeleport to a clear visible square within 20 ft while Wild Leap is active. Choose a square on the map; cancel without spending."
			continue
		if mode=="Path":
			g.Paths.button(g,h,b)
			continue
		b.visible=drake(g,h) and not g.Wild.active(h) and mode in shapes(h)
		if not b.visible:continue
		b.text="%s breath  •  %s   (%d)"%[element(h).capitalize(),mode,left(g,h)]
		b.tooltip_text=description(g,h)
		b.disabled=g.end_button.disabled or h.actions_left<=0 or left(g,h)<=0 or (legacy(h) and g.Focus.normal(h)<=0)
	if h.get("breath_extra",0)>0:
		g.attack_button.disabled=g.end_button.disabled
		g.attack_button.tooltip_text="Make your remaining weapon attack."
static func select(g,shape):
	if g.busy or g.finished or g.modal_pending:return
	var h=g.units[g.order[g.turn]]
	if shape=="Feline":g.BoyzTraits.agility(g);return
	if shape=="Leap":g.Paths.aim(g,"Wild Leap");return
	if shape=="Path":
		g.Paths.select(g,h)
		return
	g.targeting=false
	g.spell_choice="" if g.spell_choice==shape else shape
	g.spell_payment="breath"
	g.refresh_combat()
static func valid(g,p):
	var h=g.units[g.order[g.turn]]
	if g.spell_payment=="step":return SpeciesCore.cloud_valid(g,h,p) if g.spell_choice=="Cloud’s Jaunt" else g.Paths.valid_step(g,h,p)
	return drake(g,h) and left(g,h)>0 and h.actions_left>0 and (not legacy(h) or g.Focus.normal(h)>0) and g.spell_choice in shapes(h) and p!=h.pos and g.distance_ft(h.pos,p)<=(15 if g.spell_choice=="Cone" else 30) and g.visible_between(h.pos,p)
static func preview(g,p)->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	if g.spell_payment=="step":
		cells.append(p)
		return cells
	var start=g.units[g.order[g.turn]].pos
	var dir=Vector2(p-start).normalized()
	var cone=g.spell_choice=="Cone"
	for x in range(-6,7):
		for y in range(-6,7):
			var q=start+Vector2i(x,y)
			if q.x<0 or q.y<0 or q.x>=g.map_size.x or q.y>=g.map_size.y:continue
			var along=Vector2(x,y).dot(dir)
			if along<=0 or along>(3.01 if cone else 6.01):continue
			if absf(Vector2(x,y).cross(dir))>(along*.5+.01 if cone else .5):continue
			if g.visible_between(start,q):cells.append(q)
	return cells
static func cast(g,p,confirmed=false):
	var layer=g.Aoe.scope(g)
	await _cast(g,p,confirmed)
	g.Aoe.close(layer)

static func _cast(g,p,confirmed=false):
	if g.busy or g.finished or g.modal_pending or not valid(g,p):return
	var i=g.order[g.turn]
	var h=g.units[i]
	if g.spell_payment=="step":
		if g.spell_choice=="Cloud’s Jaunt":SpeciesCore.cloud_step(g,h,p);return
		g.Paths.step(g,h,p)
		return
	var cells=preview(g,p)
	var targets=[]
	for j in g.units.size():
		if i!=j and g.present(j) and g.footprint_cells(j,g.units[j].pos).any(func(c):return c in cells):targets.append(j)
	if not confirmed and targets.any(func(j):return g.units[j].hero):
		g.confirm_combat("Friendly fire","Your breath will also hit an ally. Continue?",cast.bind(g,p,true))
		return
	var haste=g.Focus.normal(h)<=0
	if not g.use_action(haste):return
	h.breaths=h.get("breaths",0)+1
	h.breath_stamp=g.turn_stamp
	if not haste and not legacy(h):h.breath_extra=g.attacks_per_action(i)-1
	g.Stealth.reveal(g,h,"Breath Weapon")
	g.busy=true
	var epoch=g.generation
	var pool=[]
	var amount=g.Magic.dice(g,count(h),sides(h),pool)
	var el=element(h)
	g.combat_note("%s • Breath Weapon • %dd%d = %d %s • %s DC %d"%[h.name,count(h),sides(h),amount,el,"Constitution" if save_stat(h)==2 else "Dexterity",dc(g,h)],"damage")
	g.refresh_combat()
	if targets:
		var profile=g.attack_profile(i,el.capitalize()+" Breath","breath",el)
		await g.MonsterFX.run(g,profile,i,targets[0],epoch,true,targets,cells)
	else:await g.spell_effect("Burning Hands",h.pos,p,cells,epoch)
	if epoch!=g.generation:return
	await g.Damage.play(g,epoch,el.capitalize()+" Breath",p,pool,amount,false,{"shared":true})
	if epoch!=g.generation:return
	for j in targets:
		if h.hp<=0:break
		var t=g.units[j]
		var bonus=g.saving_bonus(j,save_stat(h))
		var trace={}
		var die=g.Focus.save_die(g,j,save_stat(h),false,trace)
		var saved=die>0 and die+bonus>=dc(g,h)
		await g.Aoe.reveal(g,j,save_stat(h),dc(g,h),el.capitalize()+" breath",epoch,trace,die,bonus,saved)
		if epoch!=g.generation:return
		var points=amount if not saved else floori(amount*.5)
		if save_stat(h)==1 and g.Kit.index(t) in [3,8] and t.level>=7:points=floori(amount*.5) if not saved else 0
		g.write_log("%s • %d before resistance."%[t.name,points])
		await g.wizard_damage(j,g.element_damage(t,el,points),false,epoch,true,el+" breath",i)
		if epoch!=g.generation:return
	g.busy=false
	g.check_end()
	g.refresh_combat()

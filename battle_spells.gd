extends RefCounted

const LIST=["Command","Dissonant Whispers","Sleep","Hex","Hold Person","Hold Monster","Hypnotic Pattern","Spike Growth","Spirit Guardians","Aid","Death Ward","Dispel Magic"]
const TARGETED=["Command","Hold Person","Hold Monster","Dissonant Whispers","Hex"]
const GIFTS=["Aid","Death Ward"]

static func variant(g,h,n):
	match n:
		"Hex":return g.ControlMagic.ABILITIES.map(func(a):return a+" checks • disadvantage")
		"Command":return ["Approach • move toward me","Drop • release held items","Flee • move away as fast as possible","Grovel • drop prone","Halt • stay still and take no actions"]
		"Spirit Guardians":
			if "evil" in str(h.get("alignment","")).to_lower():return ["Fiendish guardians • necrotic"]
			return ["Angelic guardians • radiant","Fey guardians • radiant"]+([] if h.get("alignment","")!="" else ["Fiendish guardians • evil caster • necrotic"])
	return []

static func limit(g,n,rank):
	if n=="Aid":return 3
	if n in ["Command","Hold Person","Hold Monster"]:return 1+rank-g.Magic.ALL[n].l
	return 1

static func candidate(g,i,j,n):
	if j<0 or not g.present(j):return false
	var t=g.units[j]
	if t.has("swallowed_by") or t.get("dead",false):return false
	if n in GIFTS:return t.hero
	if t.hp<=0 or t.hero or not g.ControlMagic.sight(g,i,j):return false
	if n=="Hold Person" and "humanoid" not in g.ControlMagic.type_of(t):return false
	return true

static func valid(g,p,n,i):
	if n=="Spirit Guardians":return p==g.units[i].pos
	if n=="Dispel Magic":return not g.Unravel.targets(g,p).is_empty()
	if n in TARGETED or n in GIFTS:return candidate(g,i,g.occupant(p),n)
	return true

static func visible_pattern(g,t,cells):
	if g.Charms.blind(t) or g.ControlMagic.state(t)=="Unconscious":return false
	for q in g.footprint_cells(g.units.find(t),t.pos):
		if q in cells and not g.fog.has(q) and not g.Hazards.obscured(g,q):return true
	return false

static func select(g,title,help,ids,minimum,maximum,defaults,callback,custom=[]):
	if custom.is_empty():
		g.MapTargets.many(g,title,ids,minimum,maximum,defaults,callback,help);return
	if g.modal_pending:return
	var d=ConfirmationDialog.new()
	d.name="SpellTargets"
	d.title=title
	d.exclusive=true
	d.ok_button_text="Confirm"
	d.cancel_button_text="Back"
	g.add_child(d)
	var panel=VBoxContainer.new()
	d.add_child(panel)
	g.label(panel,help,16,Color("#f1ce90"))
	var count=g.label(panel,"",14,Color("#8ce4cf"))
	var sc=ScrollContainer.new()
	sc.size_flags_vertical=Control.SIZE_EXPAND_FILL
	panel.add_child(sc)
	var box=VBoxContainer.new()
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	sc.add_child(box)
	var chosen=defaults.duplicate()
	var checks=[]
	var update=func():
		d.get_ok_button().disabled=chosen.size()<minimum or chosen.size()>maximum
		count.text="%d selected   /   %d maximum"%[chosen.size(),maximum]
		for b in checks:b.disabled=maximum>1 and not b.button_pressed and chosen.size()>=maximum
	for k in ids.size():
		var idx=ids[k]
		var b=CheckBox.new()
		if custom:b.text=custom[k]
		else:
			var t=g.units[idx]
			b.text="%s   •   %d/%d HP   •   (%d, %d)"%[t.name,t.hp,t.max_hp,t.pos.x+1,t.pos.y+1]
		b.tooltip_text=b.text
		b.button_pressed=idx in chosen
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y=36
		box.add_child(b)
		checks.append(b)
		b.toggled.connect(func(active):
			if active:
				if maximum==1:
					for check in checks:
						if check!=b:check.set_pressed_no_signal(false)
					chosen.clear()
				chosen.append(idx)
			else:chosen.erase(idx)
			update.call())
	update.call()
	var epoch=g.generation
	var stamp=g.turn_stamp
	g.modal_pending=true
	g.arena.active=false
	var close=func():
		d.queue_free()
		if epoch!=g.generation:return
		g.modal_pending=false
		g.arena.active=true
	d.canceled.connect(close)
	d.confirmed.connect(func():
		close.call()
		if epoch==g.generation and stamp==g.turn_stamp and chosen.size()>=minimum and chosen.size()<=maximum:callback.call(chosen))
	g.popup_safe(d,Vector2i(540,clampi(175+42*ids.size(),260,510)))

# A target dialog is part of aiming. No action, slot, SP or concentration
# changes until the entire choice and any warning have been confirmed.
static func plan(g,i,n,p,l,meta):
	var h=g.units[i]
	var primary=g.occupant(p)
	var result={"targets":[],"mode":h.get("spell_mode",0),"careful":[]}
	var rank=g.Magic.cast_level(h,n,l)
	var quota=limit(g,n,rank)
	var ids=[]
	var resume=func(chosen):
		if g.spell_choice==n and g.slot_level==l:
			result.targets=chosen
			g.Magic.cast(g,p,false,result)
	if n in TARGETED or n in GIFTS:
		result.targets=[primary]
		if quota<=1:return result
		ids=[primary]
		for j in g.units.size():
			if j==primary or not candidate(g,i,j,n):continue
			if g.footprint_cells(j,g.units[j].pos).any(func(c):return g.distance_ft(h.pos,c)<=g.Magic.ALL[n].r and g.visible_between(h.pos,c)):ids.append(j)
		if ids.size()>1:
			select(g,n,"Choose up to %d creatures in range."%quota,ids,1,mini(quota,ids.size()),[primary],resume)
			return {}
	elif n=="Dispel Magic":
		var choices=g.Unravel.targets(g,p)
		if choices.size()==1:result.effects=choices[0].items
		else:
			select(g,n,"Choose one creature or magical effect.",range(choices.size()),1,1,[0],func(pick):
				result.effects=choices[pick[0]].items
				resume.call([]),choices.map(func(x):return x.label))
			return {}
	elif n=="Spirit Guardians":
		for j in g.units.size():
			if j==i or not g.present(j):continue
			ids.append(j)
			if g.units[j].hero:result.targets.append(j)
		if h.get("custom_guardians",false) and ids:
			select(g,n,"Choose who is safe. You are always protected.",ids,0,ids.size(),result.targets,resume)
			return {}
	elif n in ["Sleep","Hypnotic Pattern"]:
		var cells=g.Magic.preview(g,p)
		var allies=[]
		for j in g.units.size():
			var t=g.units[j]
			if not g.present(j) or t.hp<=0 or t.has("swallowed_by") or not g.Zones.overlaps(g,j,t.pos,cells):continue
			if n=="Sleep" and t.hero:continue
			if n=="Hypnotic Pattern" and not visible_pattern(g,t,cells):continue
			if t.hero:allies.append(j)
			ids.append(j)
		if not ids:
			g.combat_note("No eligible targets in the area. Choose another tile.")
			return {}
		result.targets=ids
		if n=="Sleep" and ids.size()>1:
			select(g,n,"Choose which foes in the highlighted area to affect.",ids,1,ids.size(),ids,resume)
			return {}
		if n=="Hypnotic Pattern" and allies:
			if meta=="Careful Spell":
				var cap=mini(allies.size(),maxi(1,g.mod(h.stats[5])))
				select(g,n,"Choose allies to automatically save against the pattern.",allies,0,cap,allies.slice(0,cap),func(chosen):
					result.careful=chosen
					resume.call(ids))
			else:
				g.confirm_combat("Friendly fire","These allies will also make a Wisdom save: "+", ".join(allies.map(func(j):return g.units[j].name))+". Continue?",resume.bind(ids))
			return {}
	return result

static func resolve(g,i,p,n,l,meta,plan,epoch):
	var h=g.units[i]
	var dc=8+g.Magic.modifier(g,h,n)+g.Progress.pb(h.level)
	var mode=int(plan.get("mode",0))
	var targets=plan.get("targets",[])
	var rank=g.Magic.ALL[n].l if l<1 else l
	if n not in ["Spirit Guardians","Spike Growth"]:targets=targets.filter(func(j):return not g.Hazards.blocked(g,h.pos,rank,g.units[j].pos,true))
	if not targets and n in TARGETED:
		if g.Magic.ALL[n].con:g.Focus.end(g,i)
		return
	if n in GIFTS:
		for j in targets:g.Durations.protect(g,g.units[j],n,rank,j)
		g.play_sound("heal")
		return
	if n=="Dispel Magic":
		if not plan.effects.any(func(e):return e.name=="Globe of Invulnerability") and g.Hazards.blocked(g,h.pos,rank,p,true):return
		g.Unravel.cast(g,i,plan.effects,rank)
		return
	if n=="Hex":
		var f=h.focus
		if l!=-3:f.ability=mode
		f.hex_target=targets[0]
		f.erase("hex_dropped")
		g.combat_note("%s • Hex • disadvantage on %s checks"%[g.units[f.hex_target].name,g.ControlMagic.ABILITIES[f.ability]],"status")
		return
	if n in ["Spirit Guardians","Spike Growth"]:
		var necrotic="evil" in str(h.get("alignment","")).to_lower() or mode==2
		await g.Zones.start(g,i,p,rank,dc,targets,"necrotic" if necrotic else "radiant",epoch)
		return
	var surge=h.get("chaos_save",false)
	if surge:h.erase("chaos_save")
	var heightened=meta=="Heightened Spell"
	var failed=[]
	# Resolve the entire wave of saves before applying incapacitation.
	for j in targets:
		if j in plan.get("careful",[]):
			g.combat_note(g.units[j].name+" • Careful Spell • automatic save")
			continue
		var dis=heightened or surge
		var saved=await g.ControlMagic.visible_save(g,j,dc,n,epoch,dis)
		if epoch!=g.generation:return
		if n=="Dissonant Whispers":
			var t=g.units[j]
			var pool=[]
			var dmg=g.Magic.amount(g,h,n,rank,meta=="Empowered Spell",false,false,pool)
			var maximum=h.get("chaos_max",false)
			if h.get("chaos_max",false):
				dmg=(rank+2)*6
				h.erase("chaos_max")
				for pair in pool:pair[1]=pair[0]
			dmg=g.Magic.Origin.damage_penalty(g,h,dmg)
			await g.Damage.play(g,epoch,n,t.pos,pool,dmg,false,{"maxed":maximum})
			if epoch!=g.generation:return
			if saved:dmg=floori(dmg*.5)
			await g.wizard_damage(j,g.element_damage(t,"psychic",dmg),false,epoch,true,n,i,false)
			if epoch!=g.generation:return
			if not saved and t.hp>0 and t.reaction:await g.ControlMagic.travel(g,i,j,n,epoch)
			return
		if not saved:failed.append([j,heightened])
		heightened=false
	for pair in failed:
		var j=pair[0]
		if n=="Command":
			var word=g.ControlMagic.COMMANDS[mode]
			g.units[j].compulsion={"owner":i,"word":word}
			g.combat_note(g.units[j].name+" • Command • "+word+" next turn.","status")
			continue
		if not h.has("focus"):break
		await g.ControlMagic.inflict(g,i,j,n,dc,rank,epoch,pair[1])
		if epoch!=g.generation:return
	if n!="Command":g.ControlMagic.finish_empty(g,i)

extends VBoxContainer

const Gems=preload("res://slot_gems.gd")
const INK=Color("#17242a")
const GOLD=Color("#f6d38b")
const SEA=Color("#7ce1ce")
const PALE=Color("#cedcdb")
const DIM=Color("#7d9196")
const BAD=Color("#ff9c80")
const LOCKED=["Shield","Counterspell","Divine Smite","Hellish Rebuke","Feather Fall","Ensnaring Strike","Searing Smite"]
var g
var keys=[]
var buttons=[]
var spells=[]
var actor=-1
var hero={}
var gems
var pips
var actions={}
var remembered={}
var picker

func build(game,left,right):
	g=game
	name="CombatDeck"
	left.add_child(self)
	gems=Gems.new()
	gems.name="BattleSlotGems"
	right.add_child(gems)
	pips=Control.new()
	pips.name="ActionLights"
	pips.custom_minimum_size.y=29
	pips.draw.connect(draw_lights)
	add_child(pips)
	var row=HBoxContainer.new()
	row.add_theme_constant_override("separation",4)
	add_child(row)
	for j in 6:
		var b=preload("res://trait_chip.gd").new()
		b.name="Quick"+str(j+1)
		b.focus_mode=Control.FOCUS_NONE
		b.custom_minimum_size=Vector2(44,47)
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.clip_text=true
		b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		b.add_theme_font_size_override("font_size",13)
		b.pressed.connect(func():use(j,Input.is_key_pressed(KEY_SHIFT)))
		b.gui_input.connect(func(e):
			if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT:
				b.accept_event()
				pick(j))
		row.add_child(b)
		buttons.append(b)

func bindings():
	var result={"Attack":g.attack_button,"Dodge":g.dodge_button,"Dash":g.dash_button,"Disengage":g.disengage_button,
		"Hide":g.hide_button,"Drink Potion":g.potion_button,"Search":g.search_button,"Change weapon":g.swap_button,
		"Stand / Prone":g.prone_button,"Second Wind":g.second_wind_button,"Action Surge":g.action_surge_button,
		"Maneuver":g.maneuver_button,"Spiritual Weapon • Move":g.spirit_button,"Repeat spell":g.repeat_button,
		"Stabilize":g.stabilize_button,"Escape":g.escape_button,"Shake awake":g.wake_button,"Search ground":g.notice_spikes}
	var role=g.Kit.index(hero)
	if role>=0:
		var skill=g.Kit.POWER[role]
		if skill:result[skill]=g.kit_button
		var other={4:"Reckless Attack",8:"Unarmed Strike",10:"Recover slot",11:"Magical Cunning"}.get(role,"")
		if other:result[other]=g.technique
	for b in g.rogue_buttons:result[b.text]=b
	for key in ["Cone","Line","Leap","Path"]:
		var b=g.class_box.get_node("Ancestry"+key)
		result["Breath • "+key if key in ["Cone","Line"] else ("Wild Leap" if key=="Leap" else b.text.get_slice("  ",0))]=b
	return result

func slots(h):
	var a=h.get("quick_slots",[]).duplicate()
	while a.size()<6:a.append("")
	return a.slice(0,6)

func available():
	return actor>=0 and g.order[g.turn]==actor and not g.busy and not g.finished and not g.auto_combat and not g.modal_pending and g.arena.active and hero.hero and hero.hp>0 and not hero.has("guest_key") and not g.end_button.disabled and not g.Surge.transformed(hero)

func problem(key):
	if key.begins_with("s/"):
		var n=key.substr(2)
		if n not in spells:return "Prepare this spell before using it."
		return g.Magic.Table.reason(g,hero,n)
	if key=="" :return ""
	var b=actions.get(key)
	if not b or not b.visible:return "This ability is currently unavailable."
	if b.disabled:return b.tooltip_text if b.tooltip_text else "Unavailable this turn."
	return ""

func refresh(i):
	actor=i
	hero=g.units[i]
	actions=bindings()
	gems.set_hero(g,hero,true)
	spells=[]
	var mine=hero.hero and not hero.has("guest_key")
	if mine and g.Magic.caster(g,hero):spells=g.Magic.available(g,hero)
	pips.queue_redraw()
	keys=slots(hero) if mine else remembered.get("slots",slots({}))
	if mine:remembered={"slots":keys,"name":hero.name}
	for j in 6:
		var b=buttons[j]
		var key=keys[j]
		var spell=key.begins_with("s/")
		var name_=key.substr(2) if spell else key
		var selected=spell and name_==g.spell_choice or key=="Attack" and g.targeting
		var reason=problem(key) if mine else "Wait for a hero’s turn."
		var tip="Click to assign a spell or ability."
		var caption="＋  Assign"
		var accent=DIM
		if key!="":
			if spell and name_ in g.Magic.ALL:
				var x=g.Magic.ALL[name_]
				caption="Cantrip" if x.l==0 else "Level "+str(x.l)
				if x.b:caption+=" · Bonus"
				tip=g.Magic.Table.tip(g,name_)+"\nClick to target. Shift-click for casting options."
				accent=Color("#c8b1ff")
			else:
				caption="Skill"
				tip=actions[key].tooltip_text if mine and key in actions else name_
				accent=SEA
			if reason:
				tip=reason+"\n"+tip
				caption="Unavailable"
				accent=DIM
			if selected:caption="Targeting"
		b.disabled=not available()
		b.text=str(j+1)+"    "+caption+"\n"+(name_ if key else "Empty")
		b.tooltip_text="[%d]  %s\n%s\nRight-click to replace or clear."%[j+1,name_ if key else "Favorite",tip]
		b.add_theme_color_override("font_color",GOLD if selected else accent)
		b.add_theme_color_override("font_hover_color",Color.WHITE)
		b.add_theme_stylebox_override("normal",g.Folio.frame(Color("#433422") if selected else INK,4,3,"panel",GOLD if selected else accent.darkened(.52)))
		b.add_theme_stylebox_override("hover",g.Folio.frame(Color("#304340"),4,3,"panel",GOLD))

func bind_slot(j,key):
	if actor<0 or g.order[g.turn]!=actor:return
	var data=slots(hero)
	if key and key in data:data[data.find(key)]=""
	data[j]=key
	hero.quick_slots=data
	if actor<g.heroes.size():g.heroes[actor].quick_slots=data.duplicate()
	if g.adventure_battle and hero.has("id"):
		var rec=g.guild_find(hero.id)
		if rec:rec.quick_slots=data.duplicate()
	if is_instance_valid(picker):picker.hide()
	g.refresh_combat()
	if g.adventure_battle and g.can_suspend():g.store_turn(g.generation)

func pick(j):
	if not available():return
	var d=AcceptDialog.new()
	picker=d
	d.name="QuickAssign"
	d.title=hero.name+"   /   Favorite "+str(j+1)
	d.exclusive=true
	d.ok_button_text="Cancel"
	g.add_child(d)
	var box=VBoxContainer.new()
	d.add_child(box)
	var row=HBoxContainer.new()
	box.add_child(row)
	var filter=LineEdit.new()
	filter.placeholder_text="Search skills and prepared spells"
	filter.clear_button_enabled=true
	filter.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(filter)
	g.button(row,"Clear slot",bind_slot.bind(j,""))
	g.label(box,"Press 1–6 to use. Right-click a slot to change it. Shift-click a spell to change the casting level.",15,PALE)
	var scroll=g.adventure_scroll(box)
	var choices=[]
	for n in spells:
		if n not in g.Catalogue.LIVE or n in LOCKED or g.Magic.ALL[n].k in g.Magic.FIELD:continue
		var x=g.Magic.ALL[n]
		var b=g.button(scroll,("L%d"%x.l if x.l else "Cantrip")+"     /     "+n+("    ·    Bonus" if x.b else ""),bind_slot.bind(j,"s/"+n))
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text=g.Magic.Table.tip(g,n)
		g.color_action(b,Color("#483762"))
		choices.append(b)
	for key in actions:
		var original=actions[key]
		if not original.visible:continue
		var b=g.button(scroll,"Skill     /     "+key,bind_slot.bind(j,key))
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.tooltip_text=original.tooltip_text
		g.color_action(b,Color("#24504d"))
		choices.append(b)
	filter.text_changed.connect(func(t):
		for b in choices:b.visible=t.to_lower() in b.text.to_lower())
	g.modal_pending=true
	g.arena.active=false
	d.visibility_changed.connect(func():
		if not d.visible:
			g.modal_pending=false
			if is_instance_valid(g.arena):g.arena.active=true
			d.queue_free())
	g.popup_safe(d,Vector2i(515,570))
	filter.grab_focus()

func use(j,options=false):
	if not available() or keys.size()<=j:return
	var key=keys[j]
	if key!="Stand / Prone" and g.ProneNotice.prompt(g):return
	if key=="":pick(j);return
	var n=key.substr(2)
	if key.begins_with("s/") and g.spell_choice==n and not options:g.cancel_targeting();return
	var why=problem(key)
	if why:
		g.combat_note(why,"status")
		return
	if g.spell_choice!="":g.cancel_targeting()
	if not key.begins_with("s/"):
		var b=actions.get(key)
		if b and b.visible and not b.disabled:b.pressed.emit()
		return
	if options or n in g.Craft.MODES or g.Arcana.variant(g,hero,n) or n=="Sorcerous Burst":
		g.Magic.Table.levels(g,null,hero,n)
		return
	var levels=g.Magic.options(g,hero,n,false)
	if not levels:return
	g.wall_points.clear()
	hero.spell_mode=0
	hero.cast_meta=""
	hero.custom_guardians=false
	g.spell_choice=n
	g.spell_payment="index"
	g.slot_level=levels.front()
	g.targeting=false
	g.refresh_combat()

func draw_lights():
	if actor<0 or actor>=g.units.size():return
	var h=hero
	var font=pips.get_theme_default_font()
	var ready=g.Triggers.capable(h)
	var values=[h.get("actions_left",0),int(not h.get("bonus_spent",false)),int(h.get("reaction",false)),h.get("remaining",0),g.swings_available(actor)]
	var titles=["Action","Bonus","Reaction","Move","Attacks"]
	var inks=[Color("#a2df99"),Color("#91cbff"),Color("#efb572"),Color("#83dfd2"),GOLD]
	var width=pips.size.x/5
	for j in 5:
		var ink=inks[j] if ready and values[j]>0 else Color("#748589")
		var x=j*width+3
		pips.draw_rect(Rect2(x,1,width-5,26),ink.darkened(.80))
		pips.draw_rect(Rect2(x,25,width-5,2),ink.darkened(.24))
		var c=Vector2(x+14,13)
		var shape=PackedVector2Array()
		for k in [[[-6,5],[3,-6],[6,-6],[6,-3],[-5,6]], [[-2,-6],[2,-6],[2,-2],[6,-2],[6,2],[2,2],[2,6],[-2,6],[-2,2],[-6,2],[-6,-2],[-2,-2]], [[-6,-5],[0,-7],[6,-5],[5,2],[0,7],[-5,2]], [[-6,-2],[0,-2],[0,-6],[7,0],[0,6],[0,2],[-6,2]], [[0,-7],[6,0],[0,7],[-6,0]]][j]:
			shape.append(c+Vector2(k[0],k[1]))
		if values[j]>0 and ready:
			pips.draw_circle(c,10,Color(ink,.12))
			pips.draw_colored_polygon(shape,ink)
		else:
			shape.append(shape[0])
			pips.draw_polyline(shape,ink,1.0,true)
		if j==0:pips.draw_line(c+Vector2(-6,0),c+Vector2(0,6),ink,2)
		var title=titles[j] if width>=99 else titles[j].left(3)
		var amount=("%d ft"%values[j] if j==3 else str(values[j])) if ready and values[j]>0 else "—"
		pips.draw_string(font,Vector2(x+27,18),title+"  "+amount,HORIZONTAL_ALIGNMENT_LEFT,width-30,14 if width>128 else 12,ink)


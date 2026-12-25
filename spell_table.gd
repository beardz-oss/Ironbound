extends RefCounted
const Origin=preload("res://origin_feats.gd")
const GOLD=Color("#f5ce85")
const MINT=Color("#96e0ce")
const HEAD=["Lvl","Spell","C","Description"]
const TIPS=["Sort by spell level. Zero means a cantrip.","Sort by spell name.","C means the spell requires concentration. Sort by concentration.","Sort by the effect implemented in combat or exploration."]
static func summary(g,n):
	if n in g.Catalogue.SCENE:return g.Magic.detail(n)
	if n in ["Shield","Divine Smite","Counterspell","Hellish Rebuke","Feather Fall"]:return g.Magic.detail(n)
	var x=g.Magic.ALL[n]
	if n in ["Knock","Arcane Lock"]:return "Story interaction • "+("Release a lock or fastening." if n=="Knock" else "Secure a door or container in the tabletop rules.")
	if x.k in g.Magic.FIELD:return "Field • "+g.Magic.HELP[x.k]
	var desc=g.Magic.detail(n).get_slice("\n",1)
	if x.k=="heal":desc=g.Field.description(n)
	if x.k=="damage" and x.s!="" and n not in g.Craft.LIST:desc=x.s.capitalize()+" %d ft • "%x.z+desc
	return ("Bonus" if x.b else "Action")+" • "+("%d ft"%x.r if x.r else "Self")+" • "+desc
static func tip(g,n):
	var x=g.Magic.ALL[n]
	var s=n+"   /   "+("Level %d"%x.l if x.l else "Cantrip")+"   •   "+x.school.capitalize()
	s+="\n"+(summary(g,n) if n in ["Knock","Arcane Lock"] else g.Magic.detail(n))
	if x.k=="heal":s+="\n"+g.Field.description(n)
	if n=="Spirit Guardians":s+="\nClick your own tile to cast. All allies are exempt by default."
	elif n=="Spike Growth":s+="\nGround movement through these tiles hurts allies too."
	elif x.k=="damage" and x.s!="":s+="\n"+("Allies are protected." if n in ["Conjure Woodland Beings","Conjure Animals","Chain Lightning"] else "Check the highlighted blast area for friendly fire.")
	if n=="Moonbeam":s+="\nUse the Druid menu to move the beam up to 60 ft as an action. A failed save can force a Druid back to natural form."
	if n=="Conjure Animals":s+="\nPlace a spectral pack in a clear 2 × 2 space. After moving, use Guide pack to reposition the spirits."
	if n=="Starry Wisp":s+="\nA hit lights the target and prevents hiding until your next turn."
	if x.con:s+="\nReplaces your own concentration. Damage may break your focus."
	return s
static func reason(g,h,n):
	if n in g.Catalogue.SCENE:return "Available during adventure interactions."
	if n in ["Shield","Divine Smite","Counterspell","Hellish Rebuke","Feather Fall"]:return "Triggered automatically when eligible • "+g.Triggers.mode(h,n)
	if n in g.Craft.STRIKES:return "After a qualifying hit on your turn • Triggers • "+g.Triggers.mode(h,n)
	if n=="Shillelagh" and not g.Craft.allowed(g,h,n):return "Equip a Quarterstaff or Club first."
	if n=="True Strike" and not g.Craft.allowed(g,h,n):return "Equip a weapon you are trained to use."
	if not g.Wild.allowed(h,n):return "Return to natural form to cast this spell."
	var x=g.Magic.ALL[n]
	if n in ["Knock","Arcane Lock"]:return "Requires a story interaction."
	if x.k in g.Magic.FIELD:return "Use this spell during exploration."
	if g.Magic.options(g,h,n,false).size():return ""
	if x.b and h.bonus_spent:return "Your bonus action has been spent."
	if h.get("rage",false):return "You cannot cast spells while raging."
	if not x.b and h.get("haste_action",false) and g.Focus.normal(h)==0:return "Haste cannot be used to cast spells."
	if not x.b and h.actions_left<=0:return "Your action has been spent."
	if g.slot_cast_this_turn:return "A spell slot was used this turn."
	return "No compatible spell slot remains."
static func pools(g,h):
	var parts=[]
	var cap=g.Kit.cap(g,h,h.level)
	for i in 6:
		if cap[i]>0:parts.append("L%d   %d/%d"%[i+1,h[g.Kit.pool(h)][i],cap[i]])
	return "     •     ".join(parts)
static func table(g,page,h,dialog=null):
	var combat=dialog!=null
	var top=HBoxContainer.new()
	page.add_child(top)
	g.label(top,"PREPARED SPELLS",14,GOLD).autowrap_mode=TextServer.AUTOWRAP_OFF
	var search=LineEdit.new()
	search.custom_minimum_size.x=248
	search.placeholder_text="Search spells, schools and effects"
	search.tooltip_text="Filter the prepared table. Clear to restore all levels."
	search.clear_button_enabled=true
	top.add_child(search)
	var gems=preload("res://slot_gems.gd").new()
	gems.name="SpellSlotGems"
	page.add_child(gems)
	gems.set_hero(g,h)
	var tree=Tree.new()
	tree.name="PreparedSpells"
	tree.columns=4
	tree.hide_root=true
	tree.column_titles_visible=true
	tree.select_mode=Tree.SELECT_ROW
	tree.size_flags_vertical=3
	tree.custom_minimum_size=Vector2(0,300 if not combat else 280)
	tree.add_theme_font_size_override("font_size",12)
	tree.add_theme_font_size_override("title_button_font_size",12)
	tree.add_theme_constant_override("v_separation",4)
	tree.add_theme_constant_override("item_margin",1)
	for i in 4:
		tree.set_column_expand(i,i==3)
		tree.set_column_custom_minimum_width(i,[60,194,42,150][i])
		tree.set_column_title_tooltip_text(i,TIPS[i])
		tree.set_column_clip_content(i,true)
	page.add_child(tree)
	var hint=g.label(page,"Select a spell to choose a slot. Dim entries explain why they are unavailable." if combat else "C means concentration. Select a spell for details.",12,MINT)
	hint.custom_minimum_size.y=32
	if combat:hint.autowrap_mode=TextServer.AUTOWRAP_OFF;hint.clip_text=true
	var state={"col":0,"asc":true}
	var rows=[]
	for n in g.Magic.available(g,h):
		var x=g.Magic.ALL[n]
		rows.append([x.l,n,"C" if x.con else "",summary(g,n),tip(g,n)+("\n"+Origin.spell_tip(h,n) if Origin.spell_tip(h,n)!="" else ""),reason(g,h,n) if combat else ""])
	var rebuild=func():
		tree.clear()
		for j in 4:tree.set_column_title(j,HEAD[j]+((" ▲" if state.asc else " ▼") if j==state.col else ""))
		var root=tree.create_item()
		var col=state.col
		rows.sort_custom(func(a,b):
			if a[col]==b[col]:return a[1]<b[1]
			return a[col]<b[col] if state.asc else a[col]>b[col])
		var index=0
		for r in rows:
			if not search.text.strip_edges().is_empty() and not r[4].to_lower().contains(search.text.strip_edges().to_lower()):continue
			var item=tree.create_item(root)
			item.set_metadata(0,r)
			for j in 4:
				item.set_text(j,("0" if r[0]==0 else str(r[0])) if j==0 else r[j])
				item.set_tooltip_text(j,r[4]+("\n"+r[5] if r[5]!="" else ""))
				item.set_custom_color(j,Color("#919da3") if r[5]!="" else ([GOLD,Color("#f3ead6"),MINT,Color("#d4dfe4")][j]))
				if index%2==0:item.set_custom_bg_color(j,Color("#233640"))
				if j in [0,2]:item.set_text_alignment(j,HORIZONTAL_ALIGNMENT_CENTER)
			index+=1
		hint.text="No matching prepared spells. Clear the filter or check preparations at camp." if not index else ("%d listed   •   0 = cantrip   •   C = concentration   •   Select a spell "%index+("to choose a casting level." if combat else "for details."))
	tree.column_title_clicked.connect(func(col,mouse):
		if mouse!=MOUSE_BUTTON_LEFT:return
		state.asc=not state.asc if state.col==col else true
		state.col=col
		rebuild.call())
	search.text_changed.connect(func(_v):rebuild.call())
	tree.item_selected.connect(func():
		var item=tree.get_selected()
		if not item:return
		var row=item.get_metadata(0)
		hint.text=row[4] if not combat else (row[5] if row[5]!="" else row[3])
		if combat:
			tree.deselect_all()
			if row[5]=="":levels(g,dialog,h,row[1]))
	rebuild.call()
	if not combat:
		var wizard=g.Kit.index(h)==1
		g.label(page,"SPELLBOOK   /   "+str(h.get("wizard_book",[]).size())+" spells" if wizard else "KNOWN SPELLS",14,GOLD)
		var known=h.get("wizard_book",[]).duplicate() if wizard else g.Magic.available(g,h)
		known.sort()
		var block=g.label(page,", ".join(known),12)
		block.tooltip_text="Choose daily preparations from these pages at camp. Cantrips are listed above." if wizard else "Selected spells, cantrips and automatic grants."
static func book(g,h):
	var d=AcceptDialog.new()
	g.add_child(d)
	d.name="CastSpell"
	d.size=Vector2i(966,634)
	d.title="Cast Spell   /   "+h.name+"   •   select a spell to see its source"
	d.exclusive=true
	d.ok_button_text="Close"
	var page=VBoxContainer.new()
	page.custom_minimum_size=Vector2(760,420)
	page.size=Vector2(930,550)
	d.add_child(page)
	table(g,page,h,d)
	g.modal_pending=true
	g.arena.active=false
	d.visibility_changed.connect(func():
		if not d.visible:
			g.modal_pending=false
			if is_instance_valid(g.arena):g.arena.active=true
			d.queue_free())
	d.popup_centered(Vector2i(960,620))
	fit.call_deferred(d,Vector2i(960,620))
static func levels(g,d,h,n):
	var win=AcceptDialog.new()
	if d:d.add_child(win)
	else:
		g.add_child(win)
		g.modal_pending=true
		g.arena.active=false
		win.visibility_changed.connect(func():
			if not win.visible:
				g.modal_pending=false
				if is_instance_valid(g.arena):g.arena.active=true)
	win.size=Vector2i(548,365)
	win.title=n+"   /   Cast at which level?"
	win.ok_button_text="Back"
	win.exclusive=true
	var page=VBoxContainer.new()
	page.custom_minimum_size=Vector2(465,200)
	page.size=Vector2(510,295)
	win.add_child(page)
	g.label(page,tip(g,n)+"\n"+Origin.spell_tip(h,n)+"\nAttack %+d • Save DC %d"%[g.Magic.modifier(g,h,n)+g.Progress.pb(h.level),8+g.Magic.modifier(g,h,n)+g.Progress.pb(h.level)],14)
	if g.Magic.ALL[n].con and h.has("focus") and not (n=="Hex" and g.ControlMagic.transfer(g,h)) and not (n=="Hunter's Mark" and g.Magic.transfer(g,h)):g.label(page,"Replaces "+h.focus.spell,14,GOLD)
	var sources=OptionButton.new()
	var grants=Origin.grants(h).filter(func(x):return x.spell==n)
	if not grants.is_empty():
		page.add_child(sources)
		var current=Origin.source(h,n)
		for grant in grants:
			sources.add_item(grant.id+" • "+Origin.ABILITIES[int(grant.ability)-3])
			sources.set_item_metadata(sources.item_count-1,Origin.key(grant))
			if current and Origin.key(grant)==Origin.key(current):sources.select(sources.item_count-1)
		if h.get("class","") in g.Magic.ALL[n].c and n in h.get("prepared",[]):
			sources.add_item("Class spellcasting ability")
			sources.set_item_metadata(sources.item_count-1,"class")
			if current.is_empty():sources.select(sources.item_count-1)
		sources.tooltip_text="Choose the source ability for a cantrip or spell-slot cast. A free cast always uses the source printed on its button."
	var met=OptionButton.new()
	met.add_item("Standard cast")
	met.tooltip_text="Optional Metamagic • Choose before casting\nHover over each option for its effect and Sorcery Point cost. Only affordable options compatible with this spell appear. Selecting spends nothing; the spell spends the points when cast. Standard cast spends no Sorcery Points. Points return on a long rest."
	met.get_popup().set_item_tooltip(0,"Cast normally without Metamagic or Sorcery Point cost.")
	var x=g.Magic.ALL[n]
	for mode in h.get("metamagic",[]):
		var cost=2 if mode=="Heightened Spell" else 1
		if h.sp<cost:continue
		if mode=="Heightened Spell" and x.save<0:continue
		if mode=="Seeking Spell" and (not x.hit or n=="True Strike"):continue
		if mode=="Careful Spell" and n in ["Sleep","Slow"]:continue
		if mode=="Careful Spell" and (x.s=="" or x.save<0 or g.Magic.safe_allies(h,n)):continue
		if mode=="Empowered Spell" and (x.k!="damage" or n in ["Heat Metal","True Strike"]):continue
		met.add_item(mode+"   •   %d SP"%cost)
		met.set_item_metadata(met.item_count-1,mode)
		met.get_popup().set_item_tooltip(met.item_count-1,g.Training.META[mode])
	page.add_child(met)
	met.visible=met.item_count>1
	var elements=OptionButton.new()
	page.add_child(elements)
	elements.visible=n=="Sorcerous Burst"
	for el in ["Fire","Cold","Acid","Lightning","Poison","Psychic","Thunder"]:elements.add_item(el)
	var mode_choice=OptionButton.new()
	var variants=g.Craft.MODES.get(n,g.Arcana.variant(g,h,n))
	for label in variants:mode_choice.add_item(label)
	mode_choice.visible=not variants.is_empty()
	page.add_child(mode_choice)
	var safe=CheckBox.new()
	safe.text="Choose exemptions manually (defaults to all allies)"
	safe.visible=n=="Spirit Guardians"
	page.add_child(safe)
	var grid=GridContainer.new()
	grid.columns=2
	page.add_child(grid)
	for l in g.Magic.options(g,h,n,false):
		var title=Origin.free_label(h,l) if l<=-100 else "Move Hex • bonus action" if l==-3 else "Natural Recovery • free" if l==-2 else "Cast cantrip" if l==0 else ("Free cast" if l<0 else "Level %d   •   %d left"%[l,h[g.Kit.pool(h)][l-1]])
		var b=g.button(grid,title,func():
			if g.busy or g.finished or l not in g.Magic.options(g,h,n,false):return
			win.hide()
			if d:d.hide()
			g.wall_points.clear()
			h.spell_mode=maxi(0,mode_choice.selected)
			if n=="Wall of Fire":g.combat_note("Choose a start tile, then an end tile, then the side to heat." if h.spell_mode==0 else "Choose the southeast center tile of the ring.","status")
			h.custom_guardians=safe.button_pressed
			h.cast_meta=met.get_item_metadata(met.selected) if met.selected>0 else ""
			if n=="Sorcerous Burst":h.burst_element=elements.get_item_text(elements.selected).to_lower()
			if not grants.is_empty():h.spell_source_choice[n]=sources.get_item_metadata(sources.selected)
			g.spell_payment="index"
			g.spell_choice=n
			g.slot_level=l
			g.targeting=false
			g.refresh_combat())
		b.custom_minimum_size=Vector2(215,36)
		if l==-3:title+=" • keeps the original ability and duration, no slot spent"
		b.tooltip_text=title+". Select a highlighted tile or creature to cast. Right-click or Esc cancels without spending a slot."
	win.visibility_changed.connect(func():
		if not win.visible:win.queue_free())
	var size_=Vector2i(580,460) if n in g.Arcana.LIST or n in g.Craft.LIST else Vector2i(548,365)
	win.popup_centered(size_)
	fit.call_deferred(win,size_)
static func fit(win,desired):
	if not is_instance_valid(win) or not win.is_inside_tree():return
	var loop=win.get_tree()
	for k in 3:
		await loop.process_frame
		if not is_instance_valid(win) or not win.is_inside_tree() or not win.visible:return
		win.size=desired
		win.move_to_center()

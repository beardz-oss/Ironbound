extends VBoxContainer
signal chosen(key:String)
const Adjust=preload("res://portrait_adjust.gd")
const Doll=preload("res://token_doll.gd")
var selected=""
var profession=""
var appearance={}
var _game
var _race="Human"
var original=""
var preview:TextureRect
var caption:Label
var controls:VBoxContainer
var tuning:VBoxContainer
var tabs:TabContainer
var fine_part="headwear"
var fine_fields={}
var preview_timer:Timer
var dragging=false
var drag_origin=Vector2.ZERO
var drag_values=Vector2.ZERO
var cosmetic_rng=RandomNumberGenerator.new()
func setup(g,job:String,key:String,fallback="Human"):
	name="TokenPicker";_game=g;profession=job;selected=key;original=key;_race=fallback
	cosmetic_rng.randomize()
	appearance=Doll.decode(key)
	if appearance.is_empty():appearance=Doll.randomize_look(_race,profession,cosmetic_rng)
	custom_minimum_size=Vector2(720,500);add_theme_constant_override("separation",8)
	build()
func suggest(race:String):
	_race=race
	var defaults=Doll.base(race,profession)
	for key in ["heritage","height","build","ears","nose","horns","hair","beard","skin","markings"]:appearance[key]=defaults[key]
	changed();build_controls();build_tuning()
func changed(deferred_preview=false):
	selected=Doll.encode(appearance);appearance=Doll.decode(selected)
	chosen.emit(selected)
	if deferred_preview and is_instance_valid(preview_timer):
		if preview_timer.is_stopped():preview_timer.start()
	else:update_preview()
func set_option(key,value):
	appearance[key]=value;changed()
	if is_instance_valid(tuning):build_tuning()
func randomize_all():
	appearance=Doll.randomize_look(_race,profession,cosmetic_rng)
	changed();build_controls();build_tuning()
func update_preview():
	if is_instance_valid(preview_timer):preview_timer.stop()
	if not is_instance_valid(preview):return
	preview.texture=_game.tokens.hero(selected,profession)
	caption.text="Pixel portrait • "+appearance.heritage if selected.begins_with(Doll.PREFIX) else "Existing portrait • edit a control to create a new look"
	if selected.begins_with(Doll.PREFIX) and appearance.tuck_hair and appearance.headwear in ["Helmet","Hood"]:caption.text+="\nHair is tucked beneath your "+appearance.headwear.to_lower()+"."
func build():
	for c in get_children():remove_child(c);c.queue_free()
	var title=Label.new();title.text="BUILD YOUR PORTRAIT";title.add_theme_font_size_override("font_size",22);title.add_theme_color_override("font_color",Color("#e7c483"));add_child(title)
	var layout=HBoxContainer.new();layout.add_theme_constant_override("separation",16);add_child(layout)
	var left=VBoxContainer.new();left.custom_minimum_size.x=300;layout.add_child(left)
	preview=TextureRect.new();preview.name="DollPreview";preview.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST;preview.custom_minimum_size=Vector2(300,300);preview.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;preview.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;left.add_child(preview)
	preview.mouse_filter=Control.MOUSE_FILTER_STOP
	preview.gui_input.connect(preview_input)
	preview.tooltip_text="In Fine tuning, drag the portrait to move the selected piece. Use the sliders or number fields for precision."
	preview_timer=Timer.new();preview_timer.wait_time=.06;preview_timer.one_shot=true;preview_timer.timeout.connect(update_preview);add_child(preview_timer)
	caption=Label.new();caption.custom_minimum_size.x=290;caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;caption.add_theme_font_size_override("font_size",15);left.add_child(caption)
	_game.button(left,"Randomize appearance",randomize_all).name="RandomizeDoll"
	_game.button(left,"Class outfit",func():
		var c=Doll.class_style(profession);appearance.headwear=c[0];appearance.outfit=c[1];appearance.gear=c[2];changed();build_controls();build_tuning())
	_game.button(left,"Restore opening look",func():
		selected=original;appearance=Doll.decode(original)
		if appearance.is_empty():appearance=Doll.randomize_look(_race,profession,cosmetic_rng)
		chosen.emit(selected);update_preview();build_controls();build_tuning())
	tabs=TabContainer.new();tabs.name="PortraitTabs";tabs.custom_minimum_size=Vector2(400,445);tabs.size_flags_horizontal=Control.SIZE_EXPAND_FILL;layout.add_child(tabs)
	var scroll=ScrollContainer.new();scroll.name="Appearance";scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;tabs.add_child(scroll)
	controls=VBoxContainer.new();controls.size_flags_horizontal=Control.SIZE_EXPAND_FILL;controls.add_theme_constant_override("separation",6);scroll.add_child(controls)
	var fine_scroll=ScrollContainer.new();fine_scroll.name="Fine tuning";fine_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;tabs.add_child(fine_scroll)
	tuning=VBoxContainer.new();tuning.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tuning.add_theme_constant_override("separation",7);fine_scroll.add_child(tuning)
	build_controls();build_tuning();update_preview()
	var note=Label.new();note.text="Appearance only • your race, class, equipment and abilities stay the same.";note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;note.custom_minimum_size.x=550;note.add_theme_font_size_override("font_size",14);add_child(note)
func row(label_text):
	var r=HBoxContainer.new();controls.add_child(r)
	var label=Label.new();label.text=label_text;label.custom_minimum_size.x=125;label.add_theme_font_size_override("font_size",15);r.add_child(label)
	return r
func build_controls():
	for c in controls.get_children():controls.remove_child(c);c.queue_free()
	var lineage=OptionButton.new();lineage.name="DollHeritage"
	for h in Doll.HERITAGES:lineage.add_item(h)
	lineage.select(Doll.HERITAGES.find(appearance.heritage));row("Body preset").add_child(lineage)
	lineage.item_selected.connect(func(i):
		_race=Doll.HERITAGES[i]
		var d=Doll.base(_race,profession)
		for key in ["heritage","height","build","ears","nose","horns","hair","beard","skin","markings"]:appearance[key]=d[key]
		changed();build_controls();build_tuning())
	for key in Doll.STYLES:
		var options=OptionButton.new();options.name="Doll_"+key;options.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for name_ in Doll.STYLES[key]:options.add_item(name_)
		options.select(Doll.STYLES[key].find(appearance[key]));row(key.capitalize()).add_child(options)
		options.item_selected.connect(func(i):set_option(key,Doll.STYLES[key][i]))
		var linked={"eyes":"eyes_color","hair":"hair_color","beard":"beard_color"}.get(key,"")
		if linked!="":color_control(linked)
	for key in ["skin","cloth","metal","accent","background"]:color_control(key)
func color_control(key):
	var color=ColorPickerButton.new();color.name="Doll_"+key;color.color=Color("#"+appearance[key]);color.edit_alpha=false;color.custom_minimum_size=Vector2(110,28);color.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row({"eyes_color":"Eye color","hair_color":"Hair color","beard_color":"Beard color"}.get(key,key.capitalize())).add_child(color)
	color.color_changed.connect(func(value):set_option(key,value.to_html(false)))

func set_adjustment(part,field,value):
	if part not in Adjust.PARTS:return
	var settings=Adjust.get_part(appearance,part);settings[field]=value
	appearance.adjustments[part]=Adjust.clean(settings)
	changed(true)
func reset_piece():
	appearance.adjustments.erase(fine_part);changed();build_tuning()
func reset_all_fitting():
	appearance.adjustments={};appearance.headwear_fit="Fitted";appearance.tuck_hair=true
	changed();build_tuning()
func fine_row(title):
	var line=HBoxContainer.new();tuning.add_child(line)
	var label=Label.new();label.text=title;label.custom_minimum_size.x=145;label.add_theme_font_size_override("font_size",14);line.add_child(label)
	return line
func build_tuning():
	if not is_instance_valid(tuning):return
	for child in tuning.get_children():tuning.remove_child(child);child.queue_free()
	fine_fields={}
	var piece=OptionButton.new();piece.name="AdjustPiece";piece.size_flags_horizontal=Control.SIZE_EXPAND_FILL;fine_row("Adjust piece").add_child(piece)
	for key in Adjust.PARTS:piece.add_item(Adjust.PARTS[key]);piece.set_item_metadata(piece.item_count-1,key)
	piece.select(Adjust.PARTS.keys().find(fine_part))
	piece.item_selected.connect(func(i):fine_part=piece.get_item_metadata(i);build_tuning())
	var style=OptionButton.new();style.name="AdjustStyle";style.size_flags_horizontal=Control.SIZE_EXPAND_FILL;fine_row("Style").add_child(style)
	for item in Doll.STYLES[fine_part]:style.add_item(item)
	style.select(Doll.STYLES[fine_part].find(appearance[fine_part]))
	style.item_selected.connect(func(i):appearance[fine_part]=Doll.STYLES[fine_part][i];changed();build_controls();build_tuning())
	var help=Label.new();help.text="Drag the preview to move this piece. Sliders and numbers give precise control.";help.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;help.custom_minimum_size.x=370;help.add_theme_font_size_override("font_size",14);tuning.add_child(help)
	var values=Adjust.get_part(appearance,fine_part)
	for key in Adjust.FIELDS:
		var spec=Adjust.FIELDS[key];var line=fine_row(spec[0])
		var slider=HSlider.new();slider.name="FitSlider_"+key;slider.min_value=spec[1];slider.max_value=spec[2];slider.step=1;slider.value=values[key];slider.custom_minimum_size.x=110;slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL;line.add_child(slider)
		var value=SpinBox.new();value.name="FitValue_"+key;value.min_value=spec[1];value.max_value=spec[2];value.step=1;value.value=values[key];value.custom_minimum_size.x=80;line.add_child(value)
		fine_fields[key]=[slider,value]
		slider.value_changed.connect(func(n):value.set_value_no_signal(n);set_adjustment(fine_part,key,n))
		value.value_changed.connect(func(n):slider.set_value_no_signal(n);set_adjustment(fine_part,key,n))
		slider.drag_ended.connect(func(_changed):update_preview())
	var checks=HBoxContainer.new();tuning.add_child(checks)
	for field in ["flip","front"]:
		var check=CheckButton.new();check.text="Mirror" if field=="flip" else "Draw in front";check.button_pressed=values[field];checks.add_child(check)
		check.toggled.connect(func(on):set_adjustment(fine_part,field,on))
	if fine_part=="headwear":
		var fit=OptionButton.new();fit.name="HeadwearFit";fit.add_item("Fitted starting shape");fit.add_item("Original shape — manual fit");fit.select(1 if appearance.headwear_fit=="Original" else 0);tuning.add_child(fit)
		fit.tooltip_text="Original shape disables the automatic helmet warp. Position and shape controls remain yours."
		fit.item_selected.connect(func(i):appearance.headwear_fit="Original" if i==1 else "Fitted";changed())
	if fine_part in ["headwear","hair"]:
		var tuck=CheckButton.new();tuck.name="TuckHair";tuck.text="Tuck hair under headwear";tuck.button_pressed=appearance.tuck_hair;tuning.add_child(tuck)
		tuck.toggled.connect(func(on):appearance.tuck_hair=on;changed())
	var buttons=HBoxContainer.new();tuning.add_child(buttons)
	_game.button(buttons,"Reset this piece",reset_piece).name="ResetPiece"
	_game.button(buttons,"Reset all fitting",reset_all_fitting).name="ResetAllFitting"
func preview_input(event):
	if not is_instance_valid(tabs) or tabs.current_tab!=1:return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging=event.pressed
		if dragging:
			drag_origin=event.position;var value=Adjust.get_part(appearance,fine_part);drag_values=Vector2(value.x,value.y)
		else:update_preview()
		preview.accept_event()
	elif event is InputEventMouseMotion and dragging:
		if not event.button_mask&MOUSE_BUTTON_MASK_LEFT:dragging=false;return
		var delta=(event.position-drag_origin)*(256.0/minf(preview.size.x,preview.size.y))
		delta/=Vector2({"Slender":.90,"Average":1.0,"Broad":1.10}[appearance.build],{"Short":.90,"Average":1.0,"Tall":1.05}[appearance.height])
		set_adjustment(fine_part,"x",roundf(drag_values.x+delta.x));set_adjustment(fine_part,"y",roundf(drag_values.y+delta.y))
		var value=Adjust.get_part(appearance,fine_part)
		for key in ["x","y"]:
			for control in fine_fields[key]:control.set_value_no_signal(value[key])
		preview.accept_event()

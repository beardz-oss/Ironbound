extends Button
var explanation=""
func _make_custom_tooltip(tip):
	var box=PanelContainer.new()
	var style=StyleBoxFlat.new();style.bg_color=Color("192b31");style.border_color=Color("b7a275");style.set_border_width_all(1);style.set_corner_radius_all(6);style.set_content_margin_all(14)
	box.add_theme_stylebox_override("panel",style)
	var column=VBoxContainer.new();column.add_theme_constant_override("separation",8);box.add_child(column)
	var width=clampf(get_viewport_rect().size.x-60,180,430)
	var heading=Label.new();heading.text=text;heading.custom_minimum_size.x=width;heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;heading.add_theme_font_size_override("font_size",19);heading.add_theme_color_override("font_color",Color("efcf90"));column.add_child(heading)
	var body=Label.new();body.text=tip if tip!="" else explanation;body.custom_minimum_size.x=width;body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;body.add_theme_font_size_override("font_size",16);body.add_theme_color_override("font_color",Color("e7e2d5"));column.add_child(body)
	return box
static func add(g,parent,title,body):
	var chip=load("res://trait_chip.gd").new();chip.text=title;chip.explanation=body;chip.tooltip_text=body
	chip.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND;chip.add_theme_font_size_override("font_size",15);chip.custom_minimum_size.y=30;parent.add_child(chip)
	chip.pressed.connect(func():
		var d=AcceptDialog.new();d.title=title;g.add_child(d)
		var tooltip=chip._make_custom_tooltip(body);d.add_child(tooltip)
		d.confirmed.connect(d.queue_free);d.canceled.connect(d.queue_free);g.popup_safe(d,Vector2i(440,260)))
	return chip

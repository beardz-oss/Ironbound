extends Button
var payload: Dictionary = {}
var destination: String = ''
var can_drag: Callable
var allowed: Callable
var dropped: Callable
func _get_drag_data(_at: Vector2) -> Variant:
	if payload.is_empty() or not can_drag.is_valid() or not can_drag.call(): return null
	var preview := Label.new()
	preview.text = "  "+str(payload.item)+"  "
	preview.add_theme_color_override("font_color",Color("#ffe3a9"))
	preview.add_theme_stylebox_override("normal",preload("res://folio.gd").frame(Color("#352d25"),10,7))
	set_drag_preview(preview)
	return payload.duplicate()
func _can_drop_data(_at: Vector2,data: Variant) -> bool:
	return data is Dictionary and allowed.is_valid() and allowed.call(data,destination)
func _drop_data(_at: Vector2,data: Variant):
	if dropped.is_valid():dropped.call(data,destination)

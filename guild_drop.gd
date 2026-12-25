extends PanelContainer
var destination: String
var allowed: Callable
var dropped: Callable
func _can_drop_data(_at: Vector2,data: Variant) -> bool:
	return data is Dictionary and allowed.call(data,destination)
func _drop_data(_at: Vector2,data: Variant):
	dropped.call(data,destination)

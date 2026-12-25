extends Control
signal travel(destination: String)
var nodes: Dictionary = {}
var locations: Dictionary = {}
var visited: Array = []
var current: String = ""
var available: Array = []
var hits: Dictionary = {}
func _ready():
	custom_minimum_size=Vector2(290,320)
	mouse_filter=Control.MOUSE_FILTER_STOP
func point(key: String) -> Vector2:
	var p: Array=nodes[key]
	return Vector2(float(p[0]),float(p[1]))*Vector2(size.x-50,size.y-45)+Vector2(25,15)
func _draw():
	hits.clear()
	draw_rect(Rect2(Vector2.ZERO,size),Color("#26372e"))
	var font:=ThemeDB.fallback_font
	for key in nodes:
		if not visited.has(key) and not available.has(key) and key!=current: continue
		for c in locations.get(key,{}).get("choices",[]):
			var dest: String=str(c.get("to",""))
			if nodes.has(dest) and (visited.has(dest) or available.has(dest)):
				draw_line(point(str(key)),point(dest),Color("#9a8864"),2)
	for key in nodes:
		if not visited.has(key) and not available.has(key) and key!=current: continue
		var p:=point(str(key))
		var color:=Color("#e7c783") if key==current else (Color("#93c4df") if available.has(key) else Color("#91ba8a"))
		draw_circle(p,9,color)
		draw_arc(p,11,0,TAU,32,Color("#18201b"),2)
		var title: String=str(locations.get(key,{}).get("name",key))
		if title.length()>24: title=title.substr(0,21)+"…"
		var w: float=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x
		var x: float=clampf(p.x-w/2,2,maxf(2,size.x-w-2))
		draw_string(font,Vector2(x,p.y+24),title,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#f2ead6"))
		if available.has(key): hits[key]=Rect2(p-Vector2(15,15),Vector2(30,40))
func _gui_input(event: InputEvent):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for key in hits:
			if hits[key].has_point(event.position):
				accept_event()
				travel.emit(str(key))
				return

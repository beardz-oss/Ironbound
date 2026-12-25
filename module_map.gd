extends Control
# Five-foot dungeon plan redrawn from the supplied module map.
var visited: Array = []
var location: String = "road"
const ROOMS = {"cellar":Rect2(7,13,7,8),"mosaic":Rect2(4,12,14,1),"well":Rect2(13,2,5,4),"lab":Rect2(8,6,9,6),"store":Rect2(5,6,3,6)}
const NAMES = {"cellar":"1  Cellar","mosaic":"2  Corridor","well":"3  Well","lab":"4  Lab","store":"5  Store"}
func _ready():
	custom_minimum_size = Vector2(305,348)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw():
	var tile: float = minf(size.x/21.0,(size.y-40)/22.0)
	var origin := Vector2((size.x-21*tile)/2,4)
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(Vector2.ZERO,size),Color("#171d22"))
	for x in range(22): draw_line(origin+Vector2(x,0)*tile,origin+Vector2(x,22)*tile,Color("#263137"),1)
	for y in range(23): draw_line(origin+Vector2(0,y)*tile,origin+Vector2(21,y)*tile,Color("#263137"),1)
	# Eastern corridor links the mosaic to the well and lab entrances.
	var passage := Rect2(origin+Vector2(17,6)*tile,Vector2(1,6)*tile)
	if visited.has("mosaic"): draw_rect(passage,Color("#53615a"))
	for key in ROOMS:
		var r: Rect2 = ROOMS[key]
		var screen := Rect2(origin+r.position*tile,r.size*tile)
		var seen: bool = visited.has(key)
		var current: bool = location==key
		if not seen and not current: continue
		draw_rect(screen,Color("#695432") if current else Color("#3d5449"))
		draw_rect(screen,Color("#e7c783") if current else Color("#9aab9a"),false,3 if current else 1.5)
		var name_text: String = NAMES[key]
		var font_size: int = 11 if key=="store" else 12
		var w: float = font.get_string_size(name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		draw_string(font,screen.get_center()+Vector2(-w/2,4),name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("#f1e9d5"))
	if visited.has("cellar"):
		var stair := Rect2(origin+Vector2(10,19)*tile,Vector2(1,2)*tile)
		for i in range(6): draw_line(stair.position+Vector2(0,i*stair.size.y/6),stair.position+Vector2(stair.size.x,i*stair.size.y/6),Color("#c1b28b"),1)
	if visited.has("mosaic"):
		for i in range(4): draw_rect(Rect2(origin+Vector2(17,11-i*.33)*tile,Vector2(.9,.27)*tile),[Color("#83c9d8"),Color("#94aa53"),Color("#3976c0"),Color("#c47735")][i])
	var top_label: String = "ROAD" if location=="road" else ("BREWERY • ABOVE GROUND" if location=="brewery" else "↑ Brewery hatch / stairs")
	draw_string(font,Vector2(10,size.y-12),top_label,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e7c783"))

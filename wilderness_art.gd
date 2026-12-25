extends RefCounted
const Art=preload("res://terrain_art.gd")
const OUTDOORS=["forest","wild","river","bog","pass","cave","Mines","Fungal","Drowned","Frost"]
const CAVES=["cave","Mines","Fungal"]
static var atlas:Texture2D
static var tiles={}
static func tile(index):
	if not atlas:atlas=Art.load_texture("res://terrain/wilderness.png")
	if not tiles.has(index):tiles[index]=Art.region(atlas,index)
	return tiles[index]
static func background(view,r,p,theme,kind,key,terrain):
	if key in ["pit","chasm"] or kind=="arcane":return
	var index=-1
	if kind=="river":index=14
	elif theme in CAVES:index=15 if kind=="wall" else 13
	elif theme in ["forest","wild","bog"]:index=12
	if index>=0:view.draw_texture_rect(tile(index),r,false)
	# Shore lines are drawn inside the water tile, never over walkable ground.
	if kind=="river":edges(view,r,p,terrain,"river",Color("#98b3a0"),1.5)
static func edges(view,r,p,terrain,kind,color,width):
	var s=r.size.x
	var corners=[[Vector2i.UP,Vector2(0,0),Vector2(s,0)],[Vector2i.DOWN,Vector2(0,s),Vector2(s,s)],[Vector2i.LEFT,Vector2(0,0),Vector2(0,s)],[Vector2i.RIGHT,Vector2(s,0),Vector2(s,s)]]
	for side in corners:
		if terrain.get(p+side[0],"")!=kind:view.draw_line(r.position+side[1],r.position+side[2],color,width,true)
static func selection(theme,key,p):
	if key=="tree":return 2 if theme=="bog" else (1 if absi(p.x*13+p.y*7)%4==0 else 0)
	if key=="pine":return 1
	if key=="boulder":return 3
	if key=="stalagmite":return 5
	if key=="fallen trunk":return 10
	if key=="scree":return 8
	if key=="bank":return 9
	if key=="rock":return 15 if theme in CAVES else 3
	if key=="wall" and theme in OUTDOORS:
		return 11 if theme in ["forest","wild","bog"] else 15
	return -1
static func prop(view,r,p,theme,key,terrain,regions):
	if key=="tree" and regions.has(p):
		var bounds:Rect2i=regions[p]
		var graphic=tile(selection(theme,key,bounds.position))
		var step=graphic.region.size/Vector2(bounds.size)
		view.draw_texture_rect_region(graphic.atlas,r,Rect2(graphic.region.position+Vector2(p-bounds.position)*step,step))
		return true
	if key=="bridge" and regions.has(p):
		var bounds:Rect2i=regions[p]
		var graphic=tile(7 if bounds.size.y>bounds.size.x else 6)
		var step=graphic.region.size/Vector2(bounds.size)
		# Deck remains visibly continuous even beneath the atlas's edge margin.
		view.draw_rect(r,Color("#695541"))
		view.draw_texture_rect_region(graphic.atlas,r,Rect2(graphic.region.position+Vector2(p-bounds.position)*step,step))
		return true
	if theme in CAVES+["Drowned","Frost"] and key in ["wall","rock"]:
		edges(view,r,p,terrain,"wall",Color("#857b6b"),1.5)
		return true
	var index=selection(theme,key,p)
	if index<0:return false
	view.draw_texture_rect(tile(index),r if key in ["rock","wall"] else r.grow(-r.size.x*.035),false)
	if terrain.get(p,"")=="wall":edges(view,r,p,terrain,"wall",Color("#b8aa8b"),1.8)
	return true

extends RefCounted
const Floor=preload("res://dungeon_floor_art.gd")
const THEMES={"forest":[1,"#b6c0a5"],"wild":[0,"#aebaa0"],"river":[0,"#a2b7a5"],"bog":[1,"#9caaa0"],"farm":[0,"#b9b49b"],"vineyard":[0,"#b0b99a"],"desert":[2,"#c2b7a0"],"pass":[3,"#a8b6bf"],"town":[2,"#afa79a"]}
static var atlas:Texture2D
static var tiles={}
static func texture(index):
	if not atlas:atlas=preload("res://terrain_art.gd").load_texture("res://terrain/quiet_outdoors.png")
	if not tiles.has(index):tiles[index]=preload("res://terrain_art.gd").region(atlas,index)
	return tiles[index]
static func draw(view,r,p,theme,kind,key):
	if not THEMES.has(theme) or kind in ["river","arcane"] or key in ["pit","chasm","water","shallow water"]:return false
	var data=THEMES[theme]
	var tint=Color(data[1])
	if theme=="pass" and kind!="wall":
		# Snow remains pale; the existing grain supplies only soft variation.
		view.draw_rect(r,Color("#e3edf2").darkened(float(Floor.variant(p))*.012))
		view.draw_texture_rect(texture(data[0]*4+Floor.variant(p)),r,false,Color(1,1,1,.18))
		return true
	if kind=="wall":tint=tint.darkened(.4)
	view.draw_texture_rect(texture(data[0]*4+Floor.variant(p)),r,false,tint)
	return true
# Plain arrays survive the existing save serialization without custom types.
static func tree_regions(groups,cells):
	var result={}
	for group in groups:
		var box=Rect2i(int(group[0]),int(group[1]),int(group[2]),int(group[2]))
		for x in range(box.position.x,box.end.x):
			for y in range(box.position.y,box.end.y):
				var p=Vector2i(x,y)
				if cells.get(p,"")=="tree":result[p]=box
	return result

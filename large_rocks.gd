extends RefCounted
const THEMES=["forest","wild","river","bog","pass","desert","farm","vineyard","cave","Mines","Frost"]
const SIZES=[Vector2i(2,1),Vector2i(2,2),Vector2i(3,2),Vector2i(3,3)]
static var atlas:Texture2D
static var tiles={}
static func texture(index):
	if not atlas:atlas=preload("res://terrain_art.gd").load_texture("res://terrain/large_rocks.png")
	if not tiles.has(index):
		var tile=AtlasTexture.new()
		tile.atlas=atlas
		var span=atlas.get_size()/2.0
		tile.region=Rect2(Vector2(index%2,floori(index/2.0))*span,span)
		tile.filter_clip=true
		tiles[index]=tile
	return tiles[index]
static func bounds(group):return Rect2i(int(group[0]),int(group[1]),int(group[2]),int(group[3]))
static func place(f,kind):
	if kind not in THEMES:return
	var candidates=f.skin.keys().filter(func(p):return f.skin[p] in ["rock","boulder"])
	var limit=4 if kind in ["pass","desert","cave"] else 3
	for p in candidates:
		if f.large_rocks.size()>=limit:break
		if (p.x+p.y+f.style)%3==0:continue
		var key=f.skin.get(p,"")
		if key not in ["rock","boulder"]:continue
		var size=SIZES[absi(p.x*7+p.y*11+f.style)%SIZES.size()]
		var box=Rect2i(p,size)
		if p.x<2 or p.y<2 or box.end.x>=f.w-1 or box.end.y>=f.h-1:continue
		var free=true
		for x in range(p.x,box.end.x):
			for y in range(p.y,box.end.y):
				var q=Vector2i(x,y)
				if f.skin.get(q,"") not in ["",key] or (f.walls.has(q) and f.walls[q]!=f.BLOCK.get(key,key)):free=false
		for group in f.large_rocks:
			if bounds(group).grow(1).intersects(box):free=false
		if not free:continue
		var variant=2 if kind=="desert" else (3 if kind in ["pass","Frost"] else (0 if size.x==size.y else 1))
		f.rect(p.x,p.y,size.x,size.y,key)
		f.large_rocks.append([p.x,p.y,size.x,size.y,key,variant])
static func clear(f,p):
	for group in f.large_rocks.duplicate():
		var box=bounds(group)
		if not box.has_point(p):continue
		for x in range(box.position.x,box.end.x):
			for y in range(box.position.y,box.end.y):
				var q=Vector2i(x,y)
				if f.skin.get(q,"")==group[4]:f.skin.erase(q);f.walls.erase(q)
		f.large_rocks.erase(group)
static func regions(groups,cells):
	var result={}
	for group in groups:
		var box=bounds(group)
		for x in range(box.position.x,box.end.x):
			for y in range(box.position.y,box.end.y):
				var p=Vector2i(x,y)
				if cells.get(p,"")==group[4]:result[p]=[box,int(group[5])]
	return result
static func draw(view,r,p,regions):
	if not regions.has(p):return false
	var box:Rect2i=regions[p][0]
	var graphic=texture(regions[p][1])
	var step=graphic.region.size/Vector2(box.size)
	view.draw_texture_rect_region(graphic.atlas,r,Rect2(graphic.region.position+Vector2(p-box.position)*step,step))
	# Subtle footprint outline stays on the blocked side of the grid.
	var color=Color("#8c897c")
	if p.x==box.position.x:view.draw_line(r.position,r.position+Vector2(0,r.size.y),color,1.2)
	if p.y==box.position.y:view.draw_line(r.position,r.position+Vector2(r.size.x,0),color,1.2)
	if p.x==box.end.x-1:view.draw_line(r.end-Vector2(0,r.size.y),r.end,color,1.2)
	if p.y==box.end.y-1:view.draw_line(r.end-Vector2(r.size.x,0),r.end,color,1.2)
	return true

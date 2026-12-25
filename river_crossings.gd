extends RefCounted
static var atlas:Texture2D
static var tiles={}
static func texture(index):
	if not atlas:atlas=preload("res://terrain_art.gd").load_texture("res://terrain/bridges.png")
	if not tiles.has(index):
		var span=atlas.get_size()/2.0
		var origin=Vector2(index%2,floori(index/2.0))*span
		# Trim transparent atlas padding so the deck fills its actual footprint.
		var inset=Rect2(.30,0,.40,1) if index%2==1 else Rect2(0,.30,1,.40)
		var tile=AtlasTexture.new();tile.atlas=atlas
		tile.region=Rect2(origin+inset.position*span,inset.size*span)
		tile.filter_clip=true;tiles[index]=tile
	return tiles[index]
static func build(f):
	var width=mini([1,2,4,7][f.style],maxi(1,f.w-10))
	var banks={}
	for y in range(1,f.h-1):
		var bend=roundi(2*sin(y*.20+f.style))
		var left=clampi(f.cx-floori(width*.5)+bend,3,f.w-width-3)
		banks[y]=[left,left+width]
		f.rect(left,y,width,1,"water")
		# Reeds follow the bank rather than appearing in the channel.
		if y%5==0:f.put(left-1,y,"reed")
	var crossings=[f.mid]
	if f.style in [1,3]:crossings.append(3 if f.mid>f.h/2 else f.h-5)
	for y in crossings:
		var depth=3 if f.style==3 else 2
		var left=f.w;var right=0
		for row in range(y,mini(y+depth,f.h-1)):
			left=mini(left,banks[row][0]);right=maxi(right,banks[row][1])
		f.rect(left-1,y,right-left+2,depth,"shallow water" if f.style==0 else "bridge")
	f.scatter(["tree","boulder","fallen trunk"],18)
static func stone(theme,style,bounds):
	if theme in ["house","keep","crypt","chapel","Ruins","Ossuary"]:return true
	if theme in ["bog","Fungal"]:return false
	return (int(style)+bounds.position.x+bounds.position.y)%2==1
static func draw(view,r,p,key,theme,style,regions):
	if key!="bridge" or not regions.has(p):return false
	var box:Rect2i=regions[p]
	var masonry=stone(theme,style,box)
	var index=(2 if masonry else 0)+(1 if box.size.y>box.size.x else 0)
	var graphic=texture(index)
	var step=graphic.region.size/Vector2(box.size)
	view.draw_rect(r,Color("#777870") if masonry else Color("#75614b"))
	view.draw_texture_rect_region(graphic.atlas,r,Rect2(graphic.region.position+Vector2(p-box.position)*step,step))
	return true

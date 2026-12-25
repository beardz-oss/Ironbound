extends RefCounted
const CELLS={"table":0,"barrel":1,"crate":2,"coffin":3,"bookcase":4,"tree":5,"boulder":6,"well":7,"pew":8,"cart":9,"post":10,"altar":11,"pine":12,"broken column":13,"counter":14,"grave":15,"rock":6}
const INDOOR={"dining table":0,"chair":1,"bed":2,"throne":3,"tomb":4,"open tomb":5,"bar":6,"library shelf":7,"stone wall":8,"vertical wall":9,"open door":10,"closed door":11,"rug":12,"candle altar":13,"round table":14,"armor stand":15}
static var indoor_atlas:Texture2D
const RURAL={"barn":0,"roof":1,"tower":1,"split rail":2,"vertical fence":3,"corn":4,"vine":5,"reed":6,"log pile":7,"fallen trunk":8,"bridge":9,"broken plank":10,"mud":11,"road":12,"flagstone":13,"hay":14,"masonry":15}
static var rural_atlas:Texture2D
static var town_atlas:Texture2D
static var town_sprites={}
const TOWN_ATLAS="res://terrain/town_buildings.png"
const DUNGEON={"minecart":0,"mushrooms":1,"crystal":2,"statue":3,"broken column":4,"brazier":5,"anvil":6,"forge":7,"ice crystal":8,"roots":9,"stalagmite":10,"sarcophagus":11,"chest":12,"chain":13,"bones":14,"obelisk":15}
const MATERIALS={"Mines":0,"Fungal":1,"Drowned":2,"Ruins":3,"Ossuary":4,"Foundry":5,"Frost":6,"Shadow":7,"Infernal":8,"Abyss":9,"house":10,"town":11,"desert":12,"forest":13,"wild":13,"farm":13,"vineyard":13,"river":2,"bog":1,"cave":0,"keep":3,"crypt":4,"chapel":4,"pass":6}
static var dungeon_atlas:Texture2D
static var ground_atlas:Texture2D
static var ground_tiles={}
static var atlas:Texture2D
static var sprites={}
static func sprite(key):
	if INDOOR.has(key):
		if not indoor_atlas:indoor_atlas=load_texture("res://terrain/indoor_props.png")
		if not sprites.has(key):sprites[key]=region(indoor_atlas,INDOOR[key])
		return sprites[key]
	if RURAL.has(key):
		if not rural_atlas:rural_atlas=load_texture("res://terrain/rural_props.png")
		if not sprites.has(key):sprites[key]=region(rural_atlas,RURAL[key])
		return sprites[key]
	if DUNGEON.has(key):
		if not dungeon_atlas:dungeon_atlas=load_texture("res://terrain/dungeon_props.png")
		if not sprites.has(key):sprites[key]=region(dungeon_atlas,DUNGEON[key])
		return sprites[key]
	if not CELLS.has(key):return null
	if not atlas:
		atlas=load("res://terrain/props.png") if ResourceLoader.exists("res://terrain/props.png") else ImageTexture.create_from_image(Image.load_from_file("res://terrain/props.png"))
	if not sprites.has(key):
		var tile=AtlasTexture.new()
		tile.atlas=atlas
		var span=atlas.get_size()/4.0
		var index=CELLS[key]
		tile.region=Rect2(Vector2(index%4,floori(index/4.0))*span,span)
		sprites[key]=tile
	return sprites[key]
static func prop(view,r,key):
	var tile=sprite(key)
	if not tile:return false
	if key in ["brazier","forge","mushrooms","crystal","obelisk"]:
		var glow=Color("#eeaa52") if key in ["brazier","forge"] else Color("#8c9ff0")
		for ring in [0.48,0.36,0.25]:
			glow.a=.055
			view.draw_circle(r.get_center(),r.size.x*ring,glow)
	view.draw_texture_rect(tile,r.grow(-r.size.x*.02),false)
	return true
static func ground(view,r,p,kind):
	var s=r.size.x
	if s<14:return
	var seed_value=absi(p.x*73856093^p.y*19349663)
	var stone=kind in ["keep","crypt","chapel"]
	var wood=kind=="house"
	if stone or wood:
		var lines=4 if wood else 2
		for i in lines:
			var y=(i+1)*s/float(lines+1)
			view.draw_line(r.position+Vector2(0,y),r.position+Vector2(s,y),Color(0,0,0,.18),1)
			if stone:
				var x=s*(.28 if (p.x+p.y+i)%2==0 else .68)
				view.draw_line(r.position+Vector2(x,y),r.position+Vector2(x,y-s/3),Color(0,0,0,.2),1)
			else:
				view.draw_line(r.position+Vector2(s*.12,y-2),r.position+Vector2(s*.85,y-2),Color(1,.8,.5,.08),1)
	else:
		for i in 5:
			var x=float((seed_value+i*31)%97)/100
			var y=float((seed_value/97+i*17)%89)/100
			var point=r.position+Vector2(x,y)*s
			view.draw_line(point,point+Vector2(s*.07,-s*.05),Color(.75,.78,.53,.2),1)
static func water(view,r,p):
	var s=r.size.x
	if s<14:return
	for i in 3:
		var at=r.position+Vector2(s*(.3+.12*((p.x+i)%3)),s*(.2+i*.27))
		view.draw_arc(at,s*.23,.25,2.9,12,Color(.68,.84,.9,.28),1.2,true)
	view.draw_line(r.position,r.position+Vector2(s,0),Color(.1,.2,.25,.3),1)

static func load_texture(path):
	return load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path))
static func region(source,index):
	var cut=AtlasTexture.new()
	cut.atlas=source
	var span=source.get_size()/4.0
	cut.region=Rect2(Vector2(index%4,floori(index/4.0))*span,span)
	return cut
static func material(theme,tile):
	var index=15 if tile=="wall" else (14 if tile=="river" else MATERIALS.get(theme,3))
	if not ground_atlas:ground_atlas=load_texture("res://terrain/materials.png")
	if not ground_tiles.has(index):ground_tiles[index]=region(ground_atlas,index)
	return ground_tiles[index]
static func floor_texture(view,r,theme,kind,object_kind):
	# Void remains visibly void; red stone is ordinary paving, never a hidden hazard.
	if object_kind in ["chasm","pit"] or kind=="arcane":return
	view.draw_texture_rect(material(theme,kind),r,false,Color(1,1,1,.68 if kind=="wall" else .58))
	if kind=="wall":
		view.draw_line(r.position,r.position+Vector2(r.size.x,0),Color(.8,.8,.9,.16),1.5)
		view.draw_line(r.end-Vector2(r.size.x,0),r.end,Color(0,0,0,.35),2)

# Connected roof footprints share one image; each cell clips its own slice.
# Doorways and cleared deployment lanes remain visible and traversable.
static func building_regions(cells):
	var result={}
	var seen={}
	for start in cells:
		if seen.has(start) or cells[start] not in ["barn","roof","tower","rug","bed","table","counter","altar","bridge"]:continue
		var pending=[start]
		var group=[]
		var lo:Vector2i=start
		var hi:Vector2i=start
		seen[start]=true
		while not pending.is_empty():
			var p:Vector2i=pending.pop_back()
			group.append(p)
			lo=Vector2i(mini(lo.x,p.x),mini(lo.y,p.y))
			hi=Vector2i(maxi(hi.x,p.x),maxi(hi.y,p.y))
			for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var q=p+d
				if not seen.has(q) and cells.get(q,"")==cells[start]:
					seen[q]=true
					pending.append(q)
		for p in group:result[p]=Rect2i(lo,hi-lo+Vector2i.ONE)
	return result
# The eight hand-painted cells are cottage, inn, temple, warehouse, stable,
# gatehouse, tower, workshop. Perspective buildings stay upright; footprint
# aspect selects suitable silhouettes, then a uniform scale preserves the art.
static func building_sprite(key,bounds:Rect2i):
	if key not in ["roof","tower"] or not FileAccess.file_exists(TOWN_ATLAS):return sprite(key)
	if not town_atlas:town_atlas=load_texture(TOWN_ATLAS)
	var size=bounds.size
	var variants=[0,6,7] if size.x*size.y<12 else [0,1,2,3,4,5,7]
	if size.y>size.x*1.4:variants=[0,3,6]
	elif size.x>size.y*1.4:variants=[1,2,4,7]
	var seed_value=absi(bounds.position.x*73856093 ^ bounds.position.y*19349663)
	var index=6 if key=="tower" else variants[seed_value%variants.size()]
	var cache_key=str(index)
	if not town_sprites.has(cache_key):
		var cell=Vector2i(town_atlas.get_size())/Vector2i(4,2)
		var source=town_atlas.get_image().get_region(Rect2i(Vector2i(index%4,index/4)*cell,cell))
		var occupied=source.get_used_rect()
		if occupied.has_area():source=source.get_region(occupied)
		var texture=ImageTexture.create_from_image(source)
		var cut=AtlasTexture.new()
		cut.atlas=texture;cut.region=Rect2(Vector2.ZERO,texture.get_size())
		town_sprites[cache_key]=cut
	return town_sprites[cache_key]

static func fit_rect(bounds:Rect2,source_size:Vector2)->Rect2:
	var scale=minf(bounds.size.x/source_size.x,bounds.size.y/source_size.y)
	var size=source_size*scale
	return Rect2(bounds.get_center()-size*.5,size)

static func rural(view,r,p,key,cells,buildings):
	if key=="snowdrift":
		var shift=float(absi(p.x*13+p.y*7)%5)/20.0
		view.draw_circle(r.get_center()+Vector2(.12,.14)*r.size,r.size.x*.43,Color(.63,.74,.82,.32))
		view.draw_circle(r.get_center()+Vector2(shift-.1,-.04)*r.size,r.size.x*.43,Color(.98,.99,1,.68))
		view.draw_arc(r.get_center()+Vector2(shift-.1,-.04)*r.size,r.size.x*.34,PI,TAU,12,Color(1,1,1,.7),maxf(1,r.size.x*.04),true)
		return true
	if not RURAL.has(key):return false
	if key in ["barn","roof","tower"] and buildings.has(p):
		var bounds:Rect2i=buildings[p]
		var tile=building_sprite(key,bounds)
		# Never squash a square house into a long strip left by deployment
		# clearance. Fit the complete image and clip its intersection per cell.
		var whole=Rect2(r.position-Vector2(p-bounds.position)*r.size,Vector2(bounds.size)*r.size)
		var fitted=fit_rect(whole,tile.region.size)
		var visible=fitted.intersection(r)
		view.draw_texture_rect(sprite("flagstone"),r,false,Color(.72,.7,.65))
		# Solid stone foundations keep the collision footprint unambiguous,
		# even on thin residual wall segments where there is no roof image.
		view.draw_rect(r.grow(-r.size.x*.07),Color("#685e52"))
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if cells.get(p+d,"")!=key:
				var side=Vector2(d)
				var mid=r.get_center()+side*r.size*.43
				var arm=side.orthogonal()*r.size*.43
				view.draw_line(mid-arm,mid+arm,Color("#b5a38a"),maxf(1,r.size.x*.07))
		# A one-cell remnant is a surviving foundation/wall, not a tiny
		# complete house. This commonly follows deployment-lane clearance.
		if mini(bounds.size.x,bounds.size.y)<2:return true
		if visible.has_area():
			var source=Rect2(tile.region.position+(visible.position-fitted.position)/fitted.size*tile.region.size,visible.size/fitted.size*tile.region.size)
			view.draw_texture_rect_region(tile.atlas,visible,source)
		return true
	if key=="split rail":
		var vertical=0
		var horizontal=0
		for d in [Vector2i.UP,Vector2i.DOWN]:
			if cells.get(p+d,"")==key:vertical+=1
		for d in [Vector2i.LEFT,Vector2i.RIGHT]:
			if cells.get(p+d,"")==key:horizontal+=1
		if vertical>horizontal:key="vertical fence"
	view.draw_texture_rect(sprite(key),r,false)
	return true

static func indoor(view,r,p,key,theme,cells,terrain,regions):
	if theme not in ["house","keep","crypt","chapel","Ruins","Ossuary","Foundry"] and not INDOOR.has(key):return false
	var mapped={"table":"dining table","counter":"bar","bookcase":"library shelf","sarcophagus":"tomb","altar":"candle altar"}.get(key,key)
	if key=="coffin" and theme in ["crypt","Ossuary"]:mapped="tomb"
	if key in ["wall","masonry"]:
		mapped="stone wall"
		var vertical=0
		var horizontal=0
		for d in [Vector2i.UP,Vector2i.DOWN]:
			if terrain.get(p+d,"")=="wall":vertical+=1
		for d in [Vector2i.LEFT,Vector2i.RIGHT]:
			if terrain.get(p+d,"")=="wall":horizontal+=1
		if vertical>horizontal:mapped="vertical wall"
	if not INDOOR.has(mapped):return false
	var tile=sprite(mapped)
	if regions.has(p):
		var bounds:Rect2i=regions[p]
		var step=tile.region.size/Vector2(bounds.size)
		view.draw_texture_rect_region(tile.atlas,r,Rect2(tile.region.position+Vector2(p-bounds.position)*step,step))
	else:view.draw_texture_rect(tile,r,false)
	return true

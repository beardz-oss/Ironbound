extends RefCounted
# Four subtle variants per material. Selection is stable and never uses game RNG.
const THEMES={"cave":[0,"#c1b5a2"],"Mines":[2,"#b4a18a"],"Fungal":[3,"#9fa993"],"Drowned":[3,"#91a6aa"],"Ruins":[0,"#b8b3a8"],"Ossuary":[1,"#bab6b0"],"Foundry":[1,"#aa9d90"],"Frost":[0,"#bbcbd2"],"Shadow":[1,"#a4a1b5"],"Infernal":[2,"#b49685"],"Abyss":[1,"#969fac"],"keep":[1,"#b5b0a8"],"crypt":[1,"#afaeb9"],"chapel":[0,"#b7afa2"]}
static var atlas:Texture2D
static var tiles={}
static func variant(p):return absi((p.x*73856093 ^ p.y*19349663)>>8)%4
static func texture(index):
	if not atlas:
		atlas=load("res://terrain/quiet_dungeon.png") if ResourceLoader.exists("res://terrain/quiet_dungeon.png") else ImageTexture.create_from_image(Image.load_from_file("res://terrain/quiet_dungeon.png"))
	if not tiles.has(index):
		var tile=AtlasTexture.new()
		tile.atlas=atlas
		var span=atlas.get_size()/4.0
		tile.region=Rect2(Vector2(index%4,floori(index/4.0))*span,span)
		tile.filter_clip=true
		tiles[index]=tile
	return tiles[index]
static func draw(view,r,p,theme,kind,key):
	if not THEMES.has(theme) or kind in ["river","arcane"] or key in ["pit","chasm","water","shallow water"]:return false
	var data=THEMES[theme]
	var tint=Color(data[1])
	if kind=="wall":tint=tint.darkened(.48)
	view.draw_texture_rect(texture(data[0]*4+variant(p)),r,false,tint)
	return true

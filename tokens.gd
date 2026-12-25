extends RefCounted

const Doll = preload("res://token_doll.gd")
const Index = preload("res://tokens/index.gd")
const Picker = preload("res://token_picker.gd")
const CACHE_LIMIT = 8
const GUESTS = {
	"ismark":["Fighter",2], "ireena":["Fighter",5], "ez":["Ranger",6],
	"rictavio":["Bard",3], "arabelle":["Sorcerer",4], "pidlwick":["Rogue",1],
	"mage":["Wizard",3], "zuleika":["Barbarian",7], "knights":["Paladin",0],
	"doru":["Cleric",2], "wine":["Ranger",1],
	"lifferlas":["Druid",0], "zi":["Rogue",1], "naxene":["Wizard",2], "miros":["Cleric",3], "shalvus":["Fighter",4], "oren":["Ranger",5],
	"goldenfields_watch_1":["Fighter",6], "goldenfields_watch_2":["Fighter",7], "augrek":["Fighter",1], "markham":["Fighter",2], "baric":["Rogue",3], "beldora":["Cleric",4], "sirac":["Wizard",5], "duvessa":["Ranger",6]
}
var _pages := {}
var _boyz := {}

# Each page owns its regions. Eviction leaves any icons in visible controls alive.
func tile(path: String, slot: int, columns: int) -> Texture2D:
	var page: Dictionary = _pages.get(path,{})
	if page.is_empty():
		if not ResourceLoader.exists(path): return null
		var atlas := load(path) as Texture2D
		if atlas == null: return null
		if _pages.size() >= CACHE_LIMIT: _pages.erase(_pages.keys()[0])
		page = {"atlas":atlas, "icons":{}}
	_pages.erase(path)
	_pages[path] = page
	if not page.icons.has(slot):
		var part := AtlasTexture.new()
		part.atlas = page.atlas
		part.region = Rect2(Vector2(slot % columns, floori(float(slot)/columns))*Index.SIZE, Vector2.ONE*Index.SIZE)
		part.filter_clip = true
		page.icons[slot] = part
	return page.icons[slot]

func foe(kind: String, source: String = "story") -> Texture2D:
	# Night watch borrows these two exact records from the 2014 catalogue.
	if source == "story" and kind in ["Swarm of Bats","Will-o'-Wisp"]: source = "srd-2014"
	var slot := int(Index.FOES.get(kind+"|"+source,-1))
	if slot < 0: return null
	return tile("res://tokens/monsters/m%02d.webp" % floori(slot/64.0),slot%64,8)

func family(race: String) -> String:
	var key := race.to_lower()
	for option in Index.SPECIES:
		if key.contains(option.to_lower()): return option
	if key.contains("drow") or key.contains("alseid"): return "Elf"
	if key.contains("derro"): return "Dwarf"
	if key.contains("kobold"): return "Dragonborn"
	if key.contains("troll"): return "Orc"
	if key.contains("minotaur"): return "Tiefling"
	return "Human"

# Only this compact selection string is saved. Older characters get a stable default.
func choice(h: Dictionary) -> String:
	var current := str(h.get("token",""))
	if current.begins_with(Doll.PREFIX) and not Doll.decode(current).is_empty():return current
	var set_name := current.get_slice("|",0)
	var variant := current.get_slice("|",1)
	if set_name=="Boyz" and variant.is_valid_int() and int(variant)>=0 and int(variant)<3:return current
	var limit := Index.MIXED.size() if set_name == "Mixed" else 8
	if (set_name == "Mixed" or set_name in Index.SPECIES) and variant.is_valid_int() and int(variant) >= 0 and int(variant) < limit:
		return current
	var key := str(h.get("name",""))+"|"+str(int(h.get("id",0)))
	return family(str(h.get("race",h.get("species","Human"))))+"|"+str(key.hash()%8)

func hero(selection: String, profession: String) -> Texture2D:
	if selection.begins_with(Doll.PREFIX):return Doll.texture(selection)
	var set_name := selection.get_slice("|",0)
	var slot := int(selection.get_slice("|",1))
	if set_name=="Boyz" and slot>=0 and slot<3:
		if _boyz.has(slot):return _boyz[slot]
		var atlas=preload("res://terrain_art.gd").load_texture("res://tokens/heroes/boyz.png")
		var cut=AtlasTexture.new()
		cut.atlas=atlas
		var span=Vector2(atlas.get_width()/3.0,atlas.get_height())
		cut.region=Rect2(Vector2(slot*span.x,0),span)
		cut.filter_clip=true
		_boyz[slot]=cut
		return cut
	if set_name == "Mixed":
		if slot < 0 or slot >= Index.MIXED.size(): return null
		return tile("res://tokens/heroes/mixed.webp",slot,10)
	if not set_name in Index.SPECIES or slot < 0 or slot > 7: return null
	var row := maxi(0,Index.CLASSES.find(profession))
	return tile("res://tokens/heroes/"+set_name.to_lower()+".webp",row*8+slot,8)

func portrait(u: Dictionary) -> Texture2D:
	if u.get("wild_form","")!="":return foe(u.wild_form,"srd-2024")
	if u.has("guest_key"):
		if u.guest_key=="lifferlas":return foe("Awakened Tree","srd-2024")
		if u.guest_key in ["harshnag","hekaton"] and ResourceLoader.exists("res://campaigns/stormking/moments2.png"):
			var atlas=AtlasTexture.new();atlas.atlas=load("res://campaigns/stormking/moments2.png")
			var tile_size=atlas.atlas.get_size()/Vector2(4,3)
			var cell=Vector2(3,2) if u.guest_key=="harshnag" else Vector2(1,2)
			atlas.region=Rect2((cell+Vector2(.28,.06))*tile_size,tile_size*Vector2(.46,.46))
			return atlas
		var entry: Array = GUESTS.get(u.guest_key,["Fighter",0])
		# Unique builder token if the record carries one (Doll|...), else the
		# race-appropriate hero sheet slot for this named guest.
		if str(u.get("token","")).begins_with(Doll.PREFIX):return Doll.texture(str(u.token))
		return hero(family(str(u.get("race","Human")))+"|"+str(entry[1]),entry[0])
	if not u.get("hero",true):
		var name_id := str(u.get("token_kind",u.get("kind","")))
		if name_id.is_empty():
			var old_name := str(u.get("name",""))
			name_id = old_name.rsplit(" ",true,1)[0] if old_name.get_slice(" ",old_name.get_slice_count(" ")-1).is_valid_int() else old_name
		return foe(name_id,str(u.get("token_source","story")))
	return hero(choice(u),str(u.get("class","Fighter")))

func icon(b: Button, u: Dictionary, width: int):
	b.icon = portrait(u)
	b.add_theme_constant_override("icon_max_width",width)
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if u.get("hero",true) and u.has("id"): b.add_to_group("hero_token_"+str(int(u.id)))

func header(parent: Control, texture: Texture2D, pixels: int) -> VBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",14)
	parent.add_child(row)
	var face := TextureRect.new()
	face.name = "Portrait"
	face.texture = texture
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	face.custom_minimum_size = Vector2.ONE*pixels
	face.visible = texture != null
	row.add_child(face)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(details)
	return details

func edit(g, h: Dictionary, row: HBoxContainer):
	var window := ConfirmationDialog.new()
	window.title = "Build a token for "+str(h.name)
	window.ok_button_text = "Use token"
	row.add_child(window)
	var picker := Picker.new()
	picker.setup(g,str(h["class"]),choice(h),h.race)
	window.add_child(picker)
	window.confirmed.connect(func():
		var previous = h.get("token")
		h.token = picker.selected
		if not g.save_guild():
			if previous == null: h.erase("token")
			else: h.token = previous
			var warning := AcceptDialog.new()
			row.add_child(warning)
			warning.dialog_text = g.guild_status
			warning.confirmed.connect(warning.queue_free)
			warning.canceled.connect(warning.queue_free)
			warning.popup_centered()
		else:
			var face := portrait(h)
			row.get_node("Portrait").texture = face
			for b in row.get_tree().get_nodes_in_group("hero_token_"+str(int(h.id))): b.icon = face
		window.queue_free())
	window.canceled.connect(window.queue_free)
	g.popup_safe(window, Vector2i(800,650))

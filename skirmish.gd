extends RefCounted
const Fields=preload("res://fields.gd")
var active=false
var backup=[]
var enemy={}
var source={}
var offsets=[]
func restore(g):
	if not active:return
	g.heroes=backup[0]
	g.roster=backup[1]
	g.module_encounter=backup[2]
	backup=[]
	active=false

# JSON uses floats even for dice counts and combat stats.
func numbers(v):
	if v is float and floor(v)==v:return int(v)
	if v is Array:
		for i in v.size():v[i]=numbers(v[i])
	elif v is Dictionary:
		for key in v:v[key]=numbers(v[key])
	return v

func launch(g):
	var team=[]
	for id in g.party_ids:
		var h=g.guild_find(int(id))
		if not h.is_empty():team.append(h.duplicate(true))
	if team.is_empty():return
	var f=FileAccess.open("res://creatures.txt",FileAccess.READ)
	if not f:return
	if offsets.is_empty():
		while f.get_position()<f.get_length():
			var start=f.get_position()
			if f.get_line()!="":offsets.append(start)
	if offsets.is_empty():return
	f.seek(offsets[g.rng.randi_range(0,offsets.size()-1)])
	var pair=JSON.parse_string(f.get_line())
	if not pair:return
	if not active:backup=[g.heroes,g.roster,g.module_encounter]
	active=true
	enemy=numbers(pair[0])
	source=pair[1]
	if source.get("truesight_range"):enemy.truesight=int(source.truesight_range)
	if source.get("skill_bonus_perception")!=null:enemy.perception=int(source.skill_bonus_perception)
	g.adventure_battle=false
	g.in_exploration=false
	g.module_encounter=""
	g.heroes=team
	var cr=float(enemy.cr)
	var cap=15 if cr<=.25 else (8 if cr<=1 else (5 if cr<=3 else (3 if cr<=6 else 1)))
	if source.size in ["huge","gargantuan"] or "dragon" in enemy.kind.to_lower():cap=1
	elif source.size=="large":cap=mini(cap,4)
	var group:Array[String]=[]
	for i in g.rng.randi_range(1,cap):group.append(enemy.kind)
	g.roster=group
	g.new_battle()

func build(g):
	var rng=g.rng
	var size=rng.randi_range(0,2)
	g.map_size=[Vector2i(19,15),Vector2i(26,20),Vector2i(35,26)][size]+Vector2i(rng.randi_range(0,3),rng.randi_range(0,2))
	g.terrain.clear()
	var biome=Fields.THEMES.keys()[rng.randi_range(0,Fields.THEMES.size()-1)]
	Fields.new().generate(g,biome)
	g.map_title=["Small","Medium","Large"][size]+" "+biome+" • "+g.map_title

func inspect(g):
	var dialog=AcceptDialog.new()
	var card=g.CreatureCards.describe(enemy,source)
	dialog.title=card.title+"   •   "+g.CreatureCards.SOURCES.get(source.document,source.document)+"   /   Open5e"
	g.add_child(dialog)
	var page=g.adventure_scroll(dialog)
	var identity=g.tokens.header(page,g.tokens.foe(enemy.kind,source.document),78)
	g.label(identity,card.title,24,Color("#e9cb86"))
	g.label(identity,card.identity+"   •   AC %d   •   %d HP"%[enemy.ac,enemy.hp],17,Color("#afdad1"))
	g.CreatureCards.add_note(g,page,card)
	g.label(page,"STR %d    DEX %d    CON %d    INT %d    WIS %d    CHA %d"%enemy.stats,17)
	g.label(page,"Source rules below. Combat uses adapted attacks and supported powers.",15,Color("#95d5c9"))
	for k in ["traits","actions"]:
		for a in source.get(k,[]):
			g.label(page,a.name+"   •   "+str(a.get("action_type","Trait")).capitalize(),17,Color("#e9cb86"))
			g.label(page,str(a.desc),16)
	for k in source:
		if k in ["actions","traits"] or source[k]==null or str(source[k]) in ["","[]"] or k.begins_with("ability_score"):continue
		g.label(page,k.capitalize()+"   "+str(source[k]),15)
	dialog.visibility_changed.connect(func():
		if not dialog.visible:dialog.queue_free())
	g.popup_safe(dialog,Vector2i(780,630))

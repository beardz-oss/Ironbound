extends RefCounted
const SLOTS=[[2,0,0,0,0,0],[3,0,0,0,0,0],[4,2,0,0,0,0],[4,3,0,0,0,0],[4,3,2,0,0,0],[4,3,3,0,0,0],[4,3,3,1,0,0],[4,3,3,2,0,0],[4,3,3,3,1,0],[4,3,3,3,2,0],[4,3,3,3,2,1],[4,3,3,3,2,1]]
static func slots(level:int,ranger:=false)->Array:
	return SLOTS[clampi(ceili(level/2.0) if ranger else level,1,12)-1].duplicate()
static func pb(level:int)->int:
	return 2+floori((level-1)/4.0)
static func tier(level:int)->int:
	return mini(6,ceili(level/2.0))
static func increase(g,h:Dictionary,gain:int,sub=""):
	var old:int=h.level
	if old>=g.Records.cap(g):return
	gain+=g.Ancestry.tough(h.race)
	h.level=old+1
	h.max_hp+=gain
	if h.level==3:h.subclass=sub if sub!="" else h.get("preferred_subclass",g.Kit.SUB[g.CLASSES.find(h["class"])])
	if h.get("subclass","")=="Draconic Sorcery" and h.level>=3:h.max_hp+=3 if h.level==3 else 1
	g.Magic.init_list(g,h)
	g.recalc_record_ac(h)
	g.Camp.refresh_member(g,h)
static func normalize(h:Dictionary):
	if not h.has("ranger_slots"):h.ranger_slots=slots(h.level,true)
	if h.has("wizard_slots"):
		while h.wizard_slots.size()<6:h.wizard_slots.append(0)
static func browse_rules(g):
	var source:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://rules.json"))
	for entry in source.get("Feat",[]):
		if entry[0]=="Alert":entry[1]=preload("res://origin_feats.gd").HELP.Alert+"\n\nPublished SRD reference (replaced in Ironbound):\n"+str(entry[1])
	var d:=AcceptDialog.new()
	g.add_child(d)
	d.title="Open5e   /   SRD 5.2   •   Reference only"
	var body=g.book_frame(d,Color("#192433"))
	g.label(body,"Rules reference • Only spells in your grimoire or Field magic have automated effects.",16)
	var row:=HBoxContainer.new()
	body.add_child(row)
	var menu:=OptionButton.new()
	row.add_child(menu)
	for k in source:menu.add_item(k)
	var query:=LineEdit.new()
	query.placeholder_text="Find a name, level or class…"
	query.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	row.add_child(query)
	var cols:=HBoxContainer.new()
	cols.custom_minimum_size=Vector2(940,445)
	body.add_child(cols)
	var list:=ItemList.new()
	list.custom_minimum_size.x=345
	list.fixed_column_width=324
	cols.add_child(list)
	var page=g.adventure_scroll(cols)
	var desc=g.label(page,"",16)
	var display:=func(i):
		if i<0 or i>=list.item_count:return
		desc.text=list.get_item_text(i)+"\n\n"+str(list.get_item_metadata(i))
		page.get_parent().scroll_vertical=0
	var filter:=func(_ignored):
		list.clear()
		desc.text="No matching entries."
		for item in source[menu.get_item_text(menu.selected)]:
			if not query.text.is_empty() and str(item[0]).findn(query.text)<0:continue
			var n:=list.add_item(item[0])
			list.set_item_metadata(n,item[1])
		if list.item_count:
			list.select(0)
			display.call(0)
	list.item_selected.connect(display)
	menu.item_selected.connect(filter)
	query.text_changed.connect(filter)
	filter.call(0)
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
	g.popup_safe(d,Vector2i(1040,660))

static func meter(g,h):
	if h.get("dead",false):return "Fallen"
	if ready(g,h):return "Level ready"
	if g.Records.uses_xp(g):return "Level cap" if h.level>=g.Records.cap(g) else "%d / %d XP"%[h.xp,g.XP_LEVELS[h.level]]
	if g.Records.eligible(g,h):return "Catch-up %d/%d XP"%[h.get("catch_points",0),g.Records.cost(g,h.level)]
	return "Level cap" if h.level>=g.Records.cap(g) else "Milestones"
static func award(g,h,xp):
	if xp<=0 or h.get("dead",false):return
	var before=ready(g,h)
	h.xp=int(h.xp)+xp
	if not g.adventure_battle and is_instance_valid(g.sound):g.sound.experience()
	if not before and ready(g,h) and g.campaign.has("journal"):g.campaign.journal.append(h.name+" can level up. Select the green character tab.")
static func ready(g,h):
	return not h.get("dead",false) and h.level<g.Records.cap(g) and h.xp>=g.XP_LEVELS[h.level]
const BAROVIA_XP={
	"Amber Golem":5900,"Animated Armor":200,"Arcanaloth":8400,"Baba Lysaga":10000,
	"Barovian Witch":100,"Berserker":450,"Creeping Hut":5900,"Cult Fanatic":450,
	"Dretch":50,"Druid":450,"Exethanter":18000,"Flameskull":1100,"Flesh Golem":1800,
	"Gargoyle":450,"Ghast":450,"Guard":25,"Izek Strazni":1800,"Kiril":700,"Lorghoth":1800,
	"Mad Mage":8400,"Mongrelfolk":50,"Needle Blight":50,"Night Hag":1800,"Phantom Warrior":700,
	"Rahadin":5900,"Revenant":1800,"Roc":7200,"Scarecrow":200,"Shadow":100,"Specter":200,
	"Strahd Zombie":200,"Strahd von Zarovich":13000,"The Abbot":5900,"Twig Blight":25,
	"Vampire Spawn":1800,"Vine Blight":100,"Vrock":2300,"Werewolf":700,"Wintersplinter":3900,
	"Giant Rat":25,"Giant Centipede":50,"Giant Inferno Spider":200,"Wolf":50,"Armored Wolf":50,
	"Flame":450,"Bolt":450,"Wounded Owlbear":700,"Goblin":50,"Wight":700,"Ghoul":200,
	"Skeleton":50,"Zombie":50,"Giant Spider":200,"Dire Wolf":200}
static func foe(u):
	var kind=u.get("kind","Goblin" if str(u.get("name","")).begins_with("Goblin") else "")
	if BAROVIA_XP.has(kind):return BAROVIA_XP[kind]
	var cr=str(u.get("cr",""))
	if cr in ["1/8","1/4","1/2"]:return {"1/8":25,"1/4":50,"1/2":100}[cr]
	if cr.is_valid_float():
		var value=float(cr)
		if value<1:return 100 if value>=.5 else (50 if value>=.25 else (25 if value>0 else 10))
		return [10,200,450,700,1100,1800,2300,2900,3900,5000,5900,7200,8400,10000,11500,13000,15000,18000,20000,22000,25000,33000,41000,50000,62000,75000,90000,105000,120000,135000,155000][clampi(int(value),0,30)]
	return 40+int(u.max_hp)*2
static func milestone(g,key,target=0):
	return g.Records.milestone(g,key,target)
static func deed(g,e):
	return milestone(g,g.driver().deed(g,e))

extends RefCounted

static func action(g,parent,text:String,callback:Callable)->Button:
	var b:Button=g.button(parent,text,callback)
	b.custom_minimum_size.y=40
	b.add_theme_font_size_override("font_size",16)
	return b

static func home(g):
	var n:int=g.party_ids.size()
	var header:=HBoxContainer.new()
	g.root.add_child(header)
	g.label(header,"Adventurers’ Guild",32,Color("#e7c783"))
	g.label(header,"Treasury    %.2f GP"%g.party_gold,17).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	action(g,header,"Main Menu",g.show_start)
	g.Catalogue.menu(g,header)
	g.root.add_child(HSeparator.new())
	var body:=HBoxContainer.new()
	body.add_theme_constant_override("separation",20)
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	g.root.add_child(body)
	var page=g.adventure_scroll(body)
	var side=g.book_frame(body,Color("#25363a"))
	side.get_parent().custom_minimum_size.x=300
	side.get_parent().size_flags_horizontal=Control.SIZE_FILL
	side.add_theme_constant_override("separation",12)
	g.label(page,"Active party    %d / 4"%n,22,Color("#efd294"))
	if g.guild.is_empty():
		var welcome=g.book_frame(page,Color("#253944"))
		g.Folio.paper(welcome)
		g.label(welcome,"Form your first party",26,Color("#efd294"))
		g.label(welcome,"Create 1–4 level 1 heroes to set out. Your first four creations join automatically. Additional heroes stay here until you need them.",17)
		g.label(welcome,"12 classes    /    12 paths    /    Level 1 – 12",16,Color("#b4d7ae"))
	else:
		g.label(page,"Open a character to manage gear, spells, advancement and party membership.",15)
	for id in g.party_ids:hero_button(g,page,g.guild_find(id))
	if g.guild.size()>n:
		g.label(page,"At the guild",21,Color("#efd294"))
		for h in g.guild:
			if not g.party_ids.has(h.id):hero_button(g,page,h)
	var delve=g.Delve.forming(g)
	if not delve and g.guild.is_empty():action(g,side,"Premade Heroes — 4 random heroes",preload("res://premade_party.gd").fill_empty.bind(g))
	if preload("res://premade_party.gd").forming(g):
		var reroll=action(g,side,"Reroll Party",preload("res://premade_party.gd").reroll.bind(g))
		reroll.tooltip_text="Replace this unstarted premade party, including any edits to its heroes, with four fresh level-one adventurers."
	if delve and g.guild.is_empty():action(g,side,"Quick Party — 4 random heroes",preload("res://delve/quick_party.gd").create.bind(g))
	if delve and not g.guild.is_empty():
		var reroll=action(g,side,"Reroll Party",preload("res://delve/quick_party.gd").reroll.bind(g))
		reroll.tooltip_text="Replace this unstarted group with four fresh level-one heroes, including new races, classes, names and backgrounds."
	var go=action(g,side,"Enter Dungeon Delve" if delve else "Start Adventure",g.Delve.start.bind(g) if delve else g.choose_adventure)
	if delve:g.label(side,"Delve party • Bring 1–4 heroes. Wipe ends this expedition permanently.",16)
	go.disabled=not ready(g)
	if ready(g):g.color_action(go,Color("#76562f"))
	else:g.label(side,"Choose 1–4 living heroes to depart. Encounters keep their normal difficulty.",15)
	if not delve:action(g,side,"Take this party into Dungeon Delve",preload("res://boyz.gd").delve.bind(g)).disabled=not ready(g)
	var make=action(g,side,"Create Character",g.create_character)
	if n<4:g.color_action(make,Color("#76562f"))
	g.label(side,"Guild services",19,Color("#efd294"))
	action(g,side,"Rest & Prepare",g.guild_rest).disabled=n==0
	action(g,side,"Merchant",g.open_home_shop).disabled=g.guild.is_empty()
	action(g,side,"Shared Storage",g.show_storage).disabled=g.guild.is_empty()
	g.label(side,"More",19,Color("#efd294"))
	action(g,side,"Adventure Chronicle",g.show_chronicle)
	action(g,side,"Training & Options",extras.bind(g))
	if g.guild_status!="":g.label(g.root,g.guild_status,15,Color("#efb078"))

static func hero_button(g,page,h):
	var status:String="Fallen" if h.get("dead",false) else ("%d / %d HP"%[h.hp,h.max_hp])
	if g.Progress.ready(g,h):status+="     •     Level up available"
	var b=action(g,page,"   %s      /      %s   •   Level %d\n   %s      •      %s"%[h.name,h["class"],h.level,h.race,status],g.guild_record.bind(h.id))
	if g.Progress.ready(g,h):g.color_action(b,Color("#187540"))
	g.tokens.icon(b,h,56)
	b.custom_minimum_size.y=72
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS

static func extras(g):
	g.reset_ui()
	var box=g.center_menu()
	g.label(box,"Training & Options",28,Color("#efd294"))
	action(g,box,"Practice Battle",g.start_test_setup).disabled=not ready(g)
	action(g,box,"SUMMON THE BOYZ",preload("res://boyz.gd").summon.bind(g))
	action(g,box,"Open5e Rules",g.Progress.browse_rules.bind(g))
	action(g,box,"Service Records",records.bind(g))
	for music in [true,false]:
		var b:=Button.new()
		b.text=("Music" if music else "Effects")+"  •  "+("On" if (g.sound.music if music else g.sound.effects) else "Off")
		box.add_child(b)
		b.pressed.connect(g.sound.toggle.bind(b,music))
		b.pressed.connect(g.save_guild)
	action(g,box,"Back to Guild",g.show_party)

static func character(g,record,h):
	var id:int=h.id
	if id in g.party_ids:action(g,record,"Stay at the guild",assign.bind(g,id,id))
	elif g.party_ids.size()<4:action(g,record,"Join active party",assign.bind(g,id,-1))
	else:
		g.label(record,"Join the party in place of",16)
		var grid:=GridContainer.new()
		grid.columns=2
		record.add_child(grid)
		for old in g.party_ids:action(g,grid,g.guild_find(old).name,assign.bind(g,id,old))
	
	if g.Kit.index(h) in [1,2,6,7,9]:action(g,record,"Prepare Spells",g.Camp.show.bind(g,true,id))

static func level(g,id):
	g.show_party()
	g.guild_level_up(id)

static func assign(g,id,old):
	if not g.campaign.is_empty() or g.guild_find(id).is_empty():return
	if id==old:g.party_ids.erase(id)
	elif not id in g.party_ids:
		if old in g.party_ids:g.party_ids[g.party_ids.find(old)]=id
		elif g.party_ids.size()<4:g.party_ids.append(id)
	g.save_guild()
	g.show_party()

static func board(g):
	if not g.campaign.is_empty() or not ready(g):return
	g.reset_ui()
	g.adventure_header("Choose an adventure","Every adventure can be replayed. Your heroes keep their experience and equipment.")
	if not ready(g):g.label(g.root,"Rest or replace fallen heroes before departing.",16)
	var page=g.adventure_scroll(g.root)
	for warning in g.module_errors:g.label(page,warning,15,Color("#efb078"))
	for key in g.modules:
		if key.begins_with("delve_"):continue
		var m:Dictionary=g.modules[key]
		var card=g.book_frame(page,Color("#273037"))
		g.Folio.paper(card)
		var row:=HBoxContainer.new()
		card.add_child(row)
		g.label(row,m.title,23,Color("#e9ca8e"))
		var rule_button=action(g,row,"Rules",settings.bind(g,key))
		rule_button.tooltip_text="Set advancement, XP and wandering encounters for this journey."
		rule_button.disabled=not ready(g)
		action(g,row,"Begin",g.select_module.bind(key)).disabled=not ready(g)
		g.label(card,"Recommended start   •   Level "+str(m.get("recommended",m.level)),16,Color("#b4d7ae"))
		g.label(card,m.description,16)
		var growth="Shared monster XP + story bonuses" if m.rules.progression=="xp" else "Story milestones"
		g.label(card,growth+"    /    Level cap "+str(m.rules.get("level_cap",12)),15,Color("#91e7bf"))
	action(g,g.root,"Back to Guild",g.show_party)

static func migrate(g):
	for record in g.adventure_history:
		if record.has("ids"):
			for i in range(record.ids.size()): record.ids[i]=int(record.ids[i])
			continue
		record.ids=[]
		for n in record.get("party",[]):
			var matches:Array=g.guild.filter(func(h): return h.name==n)
			if matches.size()==1: record.ids.append(int(matches[0].id))

static func ready(g)->bool:
	return g.party_ids.size()>=1 and g.party_ids.size()<=4 and g.party_ids.all(func(id):return g.guild_find(id).get("hp",0)>0 and not g.guild_find(id).get("dead",false))

static func records(g):
	g.reset_ui()
	g.adventure_header("GUILD LEDGER","Service records   /   "+str(g.adventure_history.size())+" contracts fulfilled")
	var page=g.adventure_scroll(g.root)
	for h in g.guild:
		var card=g.book_frame(page,Color("#213139"))
		var deeds:Array=g.adventure_history.filter(func(r):return r.ids.has(int(h.id)))
		var rank:String="Fallen" if h.get("dead",false) else ("Veteran" if deeds.size()>1 else ("Proven" if deeds.size() else "Recruit"))
		g.label(card,"%s   /   %s   •   %s %d"%[h.name,rank,h["class"],h.level],19,Color("#ebca89"))
		g.label(card,"%d/%d HP    •    %d contracts    •    %d recorded battles"%[h.hp,h.max_hp,deeds.size(),h.get("battles",0)],15)
		for r in deeds: g.label(card,r.title+"   /   "+r.outcome+"   •   "+", ".join(r.party),15)
	g.button(g.root,"Back to guild",g.show_party)


# Overrides are copied into the expedition. A later playthrough of the same
# module always starts with the published defaults.
static func option(g,box,caption,options):
	g.label(box,caption,16,Color("#ddc28e"))
	var picker=OptionButton.new()
	for option in options:picker.add_item(option)
	picker.custom_minimum_size.y=35
	box.add_child(picker)
	return picker

static func settings(g,key):
	if g.campaign or not ready(g):return
	var m=g.modules[key]
	var rules=m.rules
	g.reset_ui()
	g.adventure_header(m.title,"Expedition rules   /   These choices apply to this playthrough.")
	var body=HBoxContainer.new()
	body.size_flags_vertical=3
	body.add_theme_constant_override("separation",20)
	g.root.add_child(body)
	var left=g.adventure_scroll(body)
	var right=g.adventure_scroll(body)
	var earned_only=key=="stormking"
	var mode=option(g,left,"Advancement",["Shared monster XP + modest story bonuses"] if earned_only else ["Shared monster XP + story bonuses","Story milestones"])
	mode.disabled=earned_only
	mode.select(0 if rules.progression=="xp" else 1)
	var xp=option(g,left,"Monster XP",["50%   /   Slow","75%   /   Measured","100%   /   Standard","125%   /   Brisk"])
	var story=option(g,left,"Story XP",["No story bonuses","50%   /   Half rewards","100%   /   Modest rewards"] if earned_only else ["No story bonuses","50%   /   Modest","100%   /   Standard","150%   /   Generous"])
	var patrol=option(g,left,"Wandering encounters",["Off","Less frequent","Standard","More frequent"])
	var scale=[50,75,100,125]
	var boosts=[0,50,100] if earned_only else [0,50,100,150]
	xp.select(maxi(0,scale.find(rules.get("monster_percent",100))))
	story.select(maxi(0,boosts.find(rules.get("story_percent",100))))
	patrol.select(2)
	g.label(right,"What changes",23,Color("#efce8a"))
	var detail=g.label(right,"",17)
	var refresh=func(i):
		xp.disabled=i==1
		story.disabled=i==1
		detail.text="Shared XP goes to surviving heroes. Major objectives pay once. You choose when to train." if i==0 else "Story achievements unlock training. Monster XP still appears in hero statistics. Eligible recruits can catch up."
	mode.item_selected.connect(refresh)
	refresh.call(mode.selected)
	if earned_only:g.label(right,"No milestone levels. Rumors, routine observations and accepting quests grant no XP. Completed objectives pay modest one-time XP, capped at 10% of each hero’s current level interval. Train manually after earning enough XP.",16)
	g.label(right,"Wandering encounters affect dungeon patrols. Story battles and night watch keep their own rules.",16)
	g.label(right,"Level cap  •  "+str(rules.get("level_cap",12)),16,Color("#9ddfc8"))
	var nav=HBoxContainer.new()
	g.root.add_child(nav)
	action(g,nav,"Back to adventures",board.bind(g))
	var go=action(g,nav,"Begin adventure",func():
		g.select_module(key,{"progression":("xp" if mode.selected==0 else "milestones"),"monster_percent":scale[xp.selected],"story_percent":boosts[story.selected],"patrol_percent":[0,150,100,65][patrol.selected]}))
	g.color_action(go,Color("#76562f"))

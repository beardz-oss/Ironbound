extends Control
# Registration in the printed map's frame on p.36, before fitting the screen.
const Depths=preload("res://depths.gd")
const FRAME=Rect2(35,45,970,628)
const IVORY=Color("#f2e3bd")
const AQUA=Color("#90e4d3")
const GOLD=Color("#ffcf71")
var game
var picture
var focus=""
var box=Rect2()
var buttons={}
var here=""
var routes=[]
var blurb
var destination
var pins={}
var leads={}
var panel
var quick
var preview=false
func map_pins():return game.active_module().map.pins
static func chart(g):
	var cfg=g.active_module().map
	return preload("res://vignette.gd").crop(g.Raven.page(cfg.page),cfg.crop)

# Use a single registration for both the persistent map and the road picker.
static func overview(g):
	var row=HBoxContainer.new()
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation",16)
	g.root.add_child(row)
	var map=load("res://valley_map.gd").new()
	map.name="WorldOverview"
	map.game=g
	map.preview=true
	map.here=g.campaign.location
	map.picture=chart(g)
	map.clip_contents=true
	map.mouse_filter=Control.MOUSE_FILTER_IGNORE
	map.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	map.size_flags_vertical=Control.SIZE_EXPAND_FILL
	map.resized.connect(map.arrange)
	row.add_child(map)
	var side=g.book_frame(row,Color("#27373d"))
	g.Folio.paper(side)
	var frame=side.get_parent()
	frame.size_flags_horizontal=Control.SIZE_FILL
	frame.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	frame.custom_minimum_size.x=clampf(g.get_viewport_rect().size.x*.277,300,365)
	var location=map.here
	g.label(side,"PARTY LOCATION",14,AQUA)
	g.label(side,map.short_name(location),23,GOLD)
	side.add_child(HSeparator.new())
	var text=g.DM.V.PLACES[location][0]
	var intro=g.Raven.intro(g) and location in ["road","gates","forest","river"]
	if intro:
		text={"road":"A child cries beyond the iron gates.","gates":"The sound carries through the trees.","forest":"Small footprints lead to the river.","river":"Through the mist, a girl waves from the village."}[location]
	g.label(side,text,16,IVORY)
	var local_clues=g.Raven.Cards.leads(g,location)
	if local_clues!="":g.label(side,"Tarokka   •   "+local_clues,15,Color("#ffa8bd"))
	side.add_child(HSeparator.new())
	Depths.approach(g,side)
	var events=g.adventure_choice(side,"People & events",g.Raven.events.bind(g))
	events.alignment=HORIZONTAL_ALIGNMENT_CENTER
	events.tooltip_text="Speak with people and investigate this location."
	var travel=g.adventure_choice(side,"Travel",g.Raven.travel.bind(g))
	travel.alignment=HORIZONTAL_ALIGNMENT_CENTER
	travel.tooltip_text="Show the roads and destinations available from here."
	g.color_action(travel,Color("#26545c"))

static func open(g):
	preload("res://overworld/world.gd").leave(g)
	return

static func legacy_open(g):
	if not g.Routes.can_leave(g) or g.DM.locked(g):return
	var old=g.get_node_or_null("Interaction")
	if old:
		g.remove_child(old)
		old.queue_free()
	var map=load("res://valley_map.gd").new()
	map.game=g
	map.name="Interaction"
	g.add_child(map)
	g.root.process_mode=Node.PROCESS_MODE_DISABLED
	map.setup()

static func roads(g):return g.driver().roads(g)

func setup():
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter=MOUSE_FILTER_STOP
	here=game.campaign.location
	picture=chart(game)
	routes=roads(game)
	for k in map_pins():
		var names=game.Raven.Cards.leads(game,k)
		if names!="":leads[k]=names
	var close=game.button(self,"‹  Back",game.Scenes.close.bind(game))
	close.position=Vector2(18,12)
	close.size=Vector2(105,34)
	var heading=game.label(self,"BAROVIA    /    "+game.current_node().name,22,GOLD)
	heading.position=Vector2(144,14)
	heading.size=Vector2(size.x-165,33)
	heading.set_meta("map_header",true)
	panel=VBoxContainer.new()
	add_child(panel)
	panel.add_theme_constant_override("separation",7)
	game.label(panel,"ROADS FROM HERE",16,AQUA)
	for k in routes:
		var b=game.button(panel,("★  " if k in leads else "")+short_name(k),choose.bind(k))
		b.add_theme_font_size_override("font_size",15)
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.y=32
		b.mouse_entered.connect(highlight.bind(k))
		b.focus_entered.connect(highlight.bind(k))
		buttons[k]=b
	if here=="village" and game.Raven.intro(game):
		quick=game.button(panel,"Skip Death House",game.Raven.skip_intro.bind(game))
		quick.add_theme_font_size_override("font_size",14)
	panel.add_child(HSeparator.new())
	destination=game.label(panel,"",17,GOLD)
	blurb=game.label(panel,"",14,IVORY)
	for k in map_pins():
		if k==here or (k in Depths.SITES and not game.flag("found_"+k)) or (k not in Depths.SITES and k not in game.campaign.visited and k not in routes and k not in leads):continue
		var pin=Button.new()
		add_child(pin)
		pin.flat=true
		pin.mouse_default_cursor_shape=CURSOR_POINTING_HAND if k in routes else CURSOR_HELP
		pin.tooltip_text=short_name(k) if k in routes else short_name(k)+" • No direct road from here"
		pin.mouse_entered.connect(highlight.bind(k))
		pin.focus_entered.connect(highlight.bind(k))
		if k in routes:pin.pressed.connect(choose.bind(k))
		pins[k]=pin
	resized.connect(arrange)
	arrange()
	highlight(here)

func short_name(k):
	var loc=game.active_module().locations[k]
	var title="Death House" if k=="house" else loc.name
	if k in game.active_module().dungeon_data:title+="   •   Lv "+str(int(loc.level))
	if k in Depths.SITES and game.flag("boss_"+k+"_clear"):title+="   ✓"
	return title

func highlight(k):
	focus=k
	destination.text=short_name(k)
	if k==here:
		blurb.text="You are here. Select a gold marker or a road to travel." if not (here=="village" and game.Raven.intro(game)) else "Mist blocks the western road. The children wait at Death House."
	else:
		blurb.text=("Recommended level %d"%game.active_module().locations[k].level if k in routes else "Travel by the connecting roads.")+("\nPreviously visited" if k in game.campaign.visited else "")
	if k in leads:blurb.text+="\nTarokka   •   "+leads[k]
	for key in buttons:buttons[key].modulate=GOLD if key==focus else Color.WHITE
	queue_redraw()

func point(k):
	var p=map_pins()[k]
	return box.position+box.size*(Vector2(p[0],p[1])-FRAME.position)/FRAME.size

func arrange():
	if preview:
		var fit=maxf(0.0,minf((size.x-10)/FRAME.size.x,(size.y-10)/FRAME.size.y))
		box.size=FRAME.size*fit
		box.position=(size-box.size)*.5
		queue_redraw()
		return
	var w=clampf(size.x*.21,189,264)
	var scale_=minf((size.x-w-55)/FRAME.size.x,(size.y-102)/FRAME.size.y)
	box.size=FRAME.size*scale_
	box.position=Vector2(18+(size.x-w-55-box.size.x)*.5,56+(size.y-102-box.size.y)*.5)
	panel.position=Vector2(size.x-w-19,61)
	panel.size=Vector2(w,size.y-80)
	for child in get_children():
		if child.has_meta("map_header"):child.size.x=size.x-165
	for k in pins:
		pins[k].size=Vector2.ONE*clampf(24*scale_,14,34)
		pins[k].position=point(k)-pins[k].size*.5
	queue_redraw()

func draw_party():
	var center=point(here)
	var ink=Color("#101c24")
	draw_circle(center,17,ink)
	draw_circle(center,14,AQUA)
	draw_circle(center,10,Color("#144044"))
	draw_colored_polygon(PackedVector2Array([center+Vector2(0,-7),center+Vector2(6,0),center+Vector2(0,7),center+Vector2(-6,0)]),GOLD)
	if not preview and focus!="" and focus!=here:return
	var font=ThemeDB.fallback_font
	var title="YOU ARE HERE"
	var width=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x+20
	var left=clampf(center.x-width*.5,box.position.x+4,box.end.x-width-4)
	var top=center.y-48 if center.y>box.position.y+52 else center.y+21
	var plate=Rect2(left,top,width,24)
	draw_rect(plate,ink)
	draw_rect(plate,AQUA,false,1.25)
	draw_string(font,plate.position+Vector2(10,17),title,HORIZONTAL_ALIGNMENT_LEFT,-1,13,AQUA)

func _draw():
	if box.size.x<=0 or box.size.y<=0:return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101e25"))
	if not picture:return
	draw_rect(box.grow(3),Color("#ad8850"),false,2)
	draw_texture_rect(picture,box,false)
	for key in Depths.SITES:
		if not game.flag("found_"+key):continue
		var center=point(key)
		var road=point(Depths.SITES[key].road)
		draw_dashed_line(road,center,Color("#122020"),4,7)
		draw_dashed_line(road,center,Color("#efb663"),2,7)
		if preview:
			draw_circle(center,8,Color("#101922"))
			draw_circle(center,5,AQUA if game.flag("boss_"+key+"_clear") else GOLD)
	if preview:
		draw_party()
		return
	for k in routes:
		var to=point(k)
		draw_dashed_line(point(here),to,Color("#171b21"),4,7)
		draw_dashed_line(point(here),to,AQUA if focus==k else GOLD,2,7)
	for k in map_pins():
		if k not in pins:continue
		var at=point(k)
		var r=9 if k in routes else 5
		draw_circle(at,r+2,Color("#151c20"))
		draw_circle(at,r,GOLD if k in routes else AQUA)
		draw_circle(at,r-3,Color("#633520") if k in routes else Color("#1d4743"))
		if k in leads:draw_arc(at,r+3,0,TAU,32,Color("#ff96ba"),3)
		if k==focus:draw_arc(at,r+5,0,TAU,32,Color.WHITE,2)
	draw_party()
	var f=ThemeDB.fallback_font
	if focus!="" and focus!=here:
		var caption=short_name(focus)
		var span=f.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+26
		var a=point(focus)
		var pos=Vector2(clampf(a.x-span/2,box.position.x,box.end.x-span),a.y-50 if a.y>box.position.y+52 else a.y+18)
		if Rect2(pos,Vector2(span,28)).grow(18).has_point(point(here)):pos.y=a.y+20 if pos.y<a.y else a.y-50
		draw_rect(Rect2(pos,Vector2(span,28)),Color("#f512222b"))
		draw_string(f,pos+Vector2(13,19),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15,IVORY)
	draw_string(f,Vector2(20,size.y-18),"Turquoise ring   •   You       Gold   •   Open road       Rose ring   •   Tarokka",HORIZONTAL_ALIGNMENT_LEFT,size.x-32,14,AQUA)

func choose(k):
	if not is_inside_tree() or game.campaign.location!=here or k not in roads(game):return
	game.root.process_mode=Node.PROCESS_MODE_INHERIT
	game.go_room(k)

func _input(e):
	if not preview and e.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		game.Scenes.close(game)

extends Control
# Schematic room positions. Rows follow the floor plan, with extra space for names.
const HOUSE=[
 [0,2],[1,1],[2,2],[2,0],[0,0],
 [1,2],[2,1],[0,1],[0,0],[1,3],
 [1,1],[0,0],[0,1],[0,2],[2,2],
 [1,1],[2,2],[0,2],[0,0],[1,0],[2,1],
 [2,0],[2,1],[1,0],[0,1],[1,2],[2,2],[3,2],[2,3],[1,3],[3,4],[3,3],[2,5],[1,5],
 [1,0],[0,1],[2,1],[1,2]]
const CELL=Vector2(182,145)
const GOLD=Color("#ffcf72")
const GREEN=Color("#81d7bb")
const INK=Color("#101e24")
var here=""
var names={}
var links={}
var moves={}
var hints={}
var safe={}
var stairs={}
var stair_buttons={}
var visited={}
# Ordered from lower to higher. Keep landing events on the normal step path.
static var ASCENTS="32:3 2:6 6:11 11:16 21:16 22:21 30:26 35:30 O1:O2 O2:O3 O3:O4 V4:V5 V5:V6 V6:V7 T4:T5 T5:T6 W9:W11 W12:W9 W9:W13 W14:W11 W14:W12 W11:W16 W13:W18 S16:S13 S13:S17 S17:S20 S12:S18 Q3:Q14 Q3:Q17 Q25:Q30 Q24:Q31 Q14:Q24 Q17:Q18 Q30:Q35 Q31:Q35 Q31:Q47 Q33:Q43 Q50:Q51 Q51:Q53 X14:X8 X21:X17 X32:X14 X36:X21 X32:X5 X36:X5 X31:X5 K16:K18 K17:K21 K9:K21 K8:K19 K19:K25 K24:K34 K18:K27 K21:K33 K21:K47 K18:K59 K20:K60 K20:K46 K61:K24 K62:K23 K62:K21 K79:K62 K80:K62 K84:K18 K33:K36 K46:K47 K48:K53 K58:K60".split(" ")
func direction(a,b):
	if a+":"+b in ASCENTS:return "↑ Up"
	if b+":"+a in ASCENTS:return "↓ Down"
	return ""

var coords={}
var edges=[]
var tiles={}
var offset=Vector2.ZERO
var spread=Vector2.ZERO
var origin=Vector2.ZERO
var area=""
var note=""

static func mount(g,parent):
	var col=VBoxContainer.new()
	col.size_flags_horizontal=3
	parent.add_child(col)
	var sc=ScrollContainer.new()
	sc.size_flags_vertical=3
	sc.follow_focus=true
	col.add_child(sc)
	var view=load("res://path_map.gd").new()
	view.name="DiscoveryMap"
	view.size_flags_vertical=3
	view.size_flags_horizontal=3
	sc.add_child(view)
	if g.campaign.module=="strahd":view.campaign_map(g)
	else:view.adventure_map(g)
	view.build()
	g.label(col,"Gold • Party    Green • Travel    SAFE • Short rest    SAFE + • Both rests    /    "+view.note,13,GREEN)
	view.center_party.call_deferred()
	return view

func campaign_map(g):
	area=g.campaign.location
	here=g.Routes.current(g)
	var graph=g.Routes.graph(g,area)
	var floor_id=g.Routes.floor_index(here) if area=="house" else -1
	note=g.Routes.FLOORS[floor_id] if floor_id>=0 else "Scroll to explore"
	for id in graph:
		if id!=here and not g.Routes.seen(g,id):continue
		if floor_id>=0 and g.Routes.floor_index(id)!=floor_id:continue
		visited[id]=true
		names[id]=g.Routes.name_for(g,id)
		safe[id]=g.Shelter.tier(g,id)
		links[id]=[]
	for id in visited:
		var exits=g.Routes.nearby(g,id)
		for dest in exits:
			if g.Routes.lock(g,dest,id)!="":continue
			if id==here and g.Routes.Stairways.allowed(g,id,dest):moves[dest]=g.Routes.step.bind(g,dest)
			var dir=direction(id,dest)
			if dir!="":
				if not stairs.has(id):stairs[id]=[]
				stairs[id].append([dir,dest,g.Routes.name_for(g,dest) if g.Routes.seen(g,dest) else "Unexplored"])
				if dest not in visited:continue
			if dest not in names:
				names[dest]=("Door "+str(exits.find(dest)+1)) if id=="K84" else "Passage "+String.chr(65+exits.find(dest))
				links[dest]=[]
			links[id].append(dest)
	# A stair flight is an action on the landing. Its own scene still runs in transit.
	for flight in ["21","30","Q14","Q17","Q30","W11","X14","X21","K18","K21","K19","Q31","W13","W12"]:
		if flight==here or not names.has(flight):continue
		if links[flight].all(func(n):return direction(flight,n)!=""):
			names.erase(flight)
			links.erase(flight)
	if floor_id>=0:
		for id in names:
			var pt=HOUSE[int(id)-1]
			coords[id]=Vector2(pt[0],pt[1])

const BREW=["cellar","chute","ledge","mosaic","lab","well","shaft","drain","dry","burst","store"]
const DEN=["den","approach","backdoor","alarm","parley","circle","betrayal","after_pack","after_flame","caverns","drawings"]
static func supports(g):
	return g.campaign.location in (BREW if g.campaign.module=="brew" else DEN)

func adventure_map(g):
	area=g.campaign.module
	here=g.campaign.location
	var zone=BREW if area=="brew" else DEN
	note="Brewery" if area=="brew" else "Wolf den"
	var loc=g.active_module().locations
	for id in zone:
		if id!=here and id not in g.campaign.visited:continue
		visited[id]=true
		safe[id]=g.Shelter.tier(g,id)
		names[id]=str(loc[id].name).split(" · ")[-1]
		links[id]=[]
	if not g.campaign.has("known_passages"):g.campaign.known_passages={}
	var known=g.campaign.known_passages
	for id in visited:
		if id==here or id not in known:
			known[id]=[]
			for c in loc[id].choices:
				if c.get("to","") in zone and c.to!=id and not c.has("encounter") and not c.has("check") and not c.has("action") and g.choice_available(c) and c.to not in known[id]:
					known[id].append(c.to)
		links[id]=known[id].duplicate()
		for dest in known[id]:
			if dest not in names:
				names[dest]="Passage "+String.chr(65+known[id].find(dest))
				links[dest]=[]
	for dest in g.map_destinations():
		if dest not in zone or dest==here or dest in moves:continue
		if not names.has(dest):
			names[dest]="Passage "+String.chr(65+moves.size())
			links[dest]=[here]
		var options=loc[here].choices.filter(func(c):return c.get("to","")==dest and g.choice_available(c))
		hints[dest]="\n".join(options.map(func(c):return str(c.text)))
		if options.size()==1 and not options[0].has("set") and area=="brew":
			moves[dest]=travel.bind(g,here,dest)
		else:
			moves[dest]=interaction.bind(g,here,dest)
	# Encounter returns and puzzle outcomes are also part of the explored route.
	var trail=g.campaign.get("dungeon_trail",[])
	for edge in trail:
		if links.has(edge[0]) and links.has(edge[1]) and edge[1] not in links[edge[0]]:links[edge[0]].append(edge[1])

static func travel(g,from,dest):
	if g.campaign.location==from and dest in g.map_destinations():g.map_travel(dest)

static func interaction(g,from,dest):
	if g.campaign.location!=from or dest not in g.map_destinations():return
	var loc=g.current_node()
	var points=g.active_module().points.get(from,[[loc.name,"npc",50,48,range(loc.choices.size())]])
	for point in points:
		if g.Scenes.available(g,point).any(func(c):return c.get("to","")==dest):
			g.Scenes.interact(g,point)
			return

func build():
	var net={}
	for id in names:net[id]=[]
	for id in links:
		for dest in links[id]:
			if not names.has(dest) or dest==id or dest in net[id]:continue
			if (id==here or dest==here) and not moves.has(dest if id==here else id):continue
			net[id].append(dest)
			net[dest].append(id)
			edges.append([id,dest])
	if coords.is_empty():
		# Lay out discovered routes in layers. Fold very wide rows (e.g. crypts).
		var depth={}
		var row=0
		for start in names:
			if depth.has(start):continue
			var queue=[start]
			depth[start]=0
			var layers=[]
			while queue:
				var id=queue.pop_front()
				var n=depth[id]
				if n>=layers.size():layers.append([])
				layers[n].append(id)
				for adj in net[id]:
					if depth.has(adj):continue
					depth[adj]=n+1
					queue.append(adj)
			for layer in layers:
				for i in layer.size():
					var cols=mini(5,layer.size()-5*floori(i/5.0))
					coords[layer[i]]=Vector2(i%5-(cols-1)*.5,row+floori(i/5.0))
				row+=ceili(layer.size()/5.0)
	var lo=coords[here]
	var hi=lo
	for pt in coords.values():
		lo=lo.min(pt)
		hi=hi.max(pt)
	origin=lo
	spread=(hi-lo+Vector2.ONE)*CELL
	custom_minimum_size=spread+Vector2(16,16)
	for id in names:
		var b=Button.new()
		add_child(b)
		tiles[id]=b
		b.text=names[id]
		b.name="Place"+str(tiles.size())
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.clip_text=true
		b.add_theme_font_size_override("font_size",14 if b.text.length()<31 else 12)
		b.size=Vector2(153,74)
		var moving=moves.has(id) and direction(here,id)==""
		var tint=GOLD if id==here else (GREEN if moving else Color("#ab9979"))
		var prefix="Party" if id==here else ("Travel" if moving else "Explored")
		if not visited.has(id) and not moving:prefix="Return to a connected room"
		b.tooltip_text=prefix+" • "+names[id]
		if hints.has(id):b.tooltip_text+="\n"+hints[id]
		b.disabled=not moving
		if moving:
			b.pressed.connect(moves[id])
			b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		for state in ["normal","hover","pressed","focus","disabled"]:
			var bg=StyleBoxFlat.new()
			bg.bg_color=Color("#243d3a") if moving else (Color("#563d22") if id==here else Color("#3c372f"))
			if state in ["hover","focus"]:bg.bg_color=bg.bg_color.lightened(.16)
			bg.bg_color.a=.88
			bg.set_corner_radius_all(4)
			bg.set_border_width_all(2)
			bg.border_color=tint
			bg.content_margin_top=23
			bg.content_margin_bottom=3
			bg.content_margin_left=5
			bg.content_margin_right=5
			b.add_theme_stylebox_override(state,bg)
			b.add_theme_color_override("font_"+state+"_color",Color("#fff3d7"))
		b.add_theme_color_override("font_color",Color("#fff3d7"))
		var mark=Label.new()
		b.add_child(mark)
		mark.text="◆   PARTY" if id==here else ("›   MOVE" if moving else "✓   VISITED")
		if not moving and id!=here and not visited.has(id):mark.text="◇   OPENING"
		if safe.get(id,0)>0:
			mark.text+=("  •  SAFE +" if safe[id]==2 else "  •  SAFE")
			b.tooltip_text+=("\nShort and long rest" if safe[id]==2 else "\nShort rest only")
			tint=Color("#a1eac4")
		mark.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		mark.add_theme_font_size_override("font_size",11)
		mark.add_theme_color_override("font_color",tint)
		mark.position=Vector2(0,6)
		mark.size=Vector2(153,17)
		mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
		if stairs.has(id):
			var row=HBoxContainer.new()
			add_child(row)
			row.alignment=BoxContainer.ALIGNMENT_CENTER
			row.size=Vector2(162,29)
			stair_buttons[id]=row
			var counts={}
			for item in stairs[id]:
				var stair=Button.new()
				row.add_child(stair)
				counts[item[0]]=counts.get(item[0],0)+1
				stair.text=item[0]
				if stairs[id].filter(func(x):return x[0]==item[0]).size()>1:
					stair.text+=str(counts[item[0]])
				stair.add_theme_font_size_override("font_size",13)
				stair.custom_minimum_size=Vector2(48,28)
				stair.disabled=id!=here or item[1] not in moves
				stair.tooltip_text=item[0]+" • "+item[2]+(" • Return to "+names[id]+" first" if id!=here else " • Stand on that staircase first" if stair.disabled else "")
				if not stair.disabled:stair.pressed.connect(moves[item[1]])
	resized.connect(layout)
	layout()

func point(id):
	return offset+(coords[id]-origin+Vector2(.5,.5))*CELL
func layout():
	offset=(size-spread)*.5
	for id in tiles:
		tiles[id].position=point(id)-tiles[id].size*.5
		if id in stair_buttons:
			tiles[id].position.y-=15
			stair_buttons[id].position=point(id)+Vector2(-81,26)
	queue_redraw()
func center_party():
	for n in 3:
		if not is_inside_tree():return
		var sc=get_parent()
		var delta=point(here)-sc.size*.5
		sc.scroll_horizontal=maxi(0,int(delta.x))
		sc.scroll_vertical=maxi(0,int(delta.y))
		await get_tree().process_frame
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("#10222b"))
	for j in 85:
		var pos=Vector2(fposmod(j*137.12,size.x),fposmod(j*63.85,size.y))
		draw_circle(pos,22+fposmod(81.2*j,70),Color(.45,.56,.57,.026))
	for e in edges:
		var a=point(e[0])
		var b=point(e[1])
		var open=here in e
		draw_line(a,b,INK,20,true)
		draw_line(a,b,Color("#987f5e") if open else Color("#534b3d"),14,true)
		draw_dashed_line(a,b,GREEN if open else Color("#b4a78b"),2,7)
	for id in tiles:
		var frame=tiles[id].get_rect().grow(4)
		draw_rect(frame.grow(3),INK)
		draw_rect(frame,Color("#d3ae72") if id==here else Color("#907756"))
		for y in range(4,int(frame.size.y),9):
			draw_line(frame.position+Vector2(0,y),frame.position+Vector2(frame.size.x,y),Color(0,0,0,.28))

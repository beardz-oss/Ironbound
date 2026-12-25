extends Control
const Traps=preload("res://floor_traps.gd")
const Dressing=preload("res://room_icons.gd")
const Land=preload("res://crawl_land.gd")
const REV=326
var icons={}
var features={} # Solid scenery. These never enter the movement graph.
var feature_regions={} # Authored multi-cell furniture, keyed by its top-left tile.
var grouped_features={}
var finishes={}
var owners={}
var layer=""
var connections={}
var paths={}
var label_rects=[]
var stair_marks={} # absolute tile -> glyph
var stair_tiles={} # local destination -> exact tile
var stair_buttons={}
var labels={}
const Plans=preload("res://crawl_plans.gd").MAPS
const DIR=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const COMPASS=["North","East","South","West"]
const GOLD=Color("#ffdc83")
const GREEN=Color("#a4cf71")
const MINT=Color("#8fdfc6")
const DARK=Color("#0d141a")
const NONE=Vector2i(-999,-999)
var g
var zone=""
var here=""
var strahd=false
var portable=false
var cells={}
var lanes={}
var exits={}
var doors={}
var stairs={}
var seen={}
var rooms={}
var floor_plan=[]
const Wander=preload("res://wander.gd")
const Depths=preload("res://depths.gd")
var at=NONE
var face=0
var star=NONE
var hint
var facing
var use
var stage
var column
var room_box
var controls=[]
var tile=25
var offset=Vector2.ZERO
var pan=Vector2.ZERO
var dragging=false
var last_click=0
var rest_buttons=[]
var landmarks={}
var report=""
var art=preload("res://vignette.gd")

static func active(game):
	if game.campaign.is_empty():return false
	if game.world_mode():return game.current_node().has("floor")
	if game.active_module().driver=="valley":return game.Routes.active(game)
	return Plans[game.campaign.module][0].has(game.campaign.location)

static func mount(game):
	var map=load("res://crawler.gd").new()
	map.name="Crawler"
	map.g=game
	map.setup()
	return map

func center(id):
	var r=rooms[id]
	return Vector2i(r[0],r[1])

func setup():
	portable=g.world_mode()
	strahd=g.active_module().driver=="valley"
	zone=g.campaign.location if strahd else g.campaign.module
	here=g.Routes.current(g) if strahd else g.campaign.location
	if portable:zone=g.current_node().floor
	var c=g.campaign
	if strahd and zone=="house" and g.flag("room_3_clear") and not g.flag("room_11_clear"):
		# Earlier saves already fought this armor in the den.
		g.set_flag("room_11_clear")
	if not c.has("walked"):c.walked={}
	if not c.has("scouted"):c.scouted={}
	if not c.has("landmarks"):c.landmarks={}
	landmarks=c.landmarks
	c.walked[here]=true
	floor_plan=g.active_module().plans[zone] if portable else (Depths.plan(g,zone) if zone in Depths.SITES else Plans[zone])
	rooms=floor_plan[0]
	layer=rooms[here][6]
	var saved=c.get("crawl",{})
	face=int(saved.get("face",0))%4
	tile=clampi(int(saved.get("zoom",25)),7 if island_village() else 11,40)
	at=center(here)
	# Old grids have no coordinate correspondence. Keep room, heading, zoom,
	# fog and story state, but start at a safe square on the new floor.
	if int(saved.get("atlas",0))==REV and saved.get("zone","")==zone and saved.get("room","")==here:
		at=Vector2i(saved.x,saved.y)
		if portable and int(saved.get("layout_revision",0))!=layout_revision():
			var previous=g.active_module().dungeon_data[zone].get("map_style",{}).get("previous_centers",{}).get(here,[])
			if previous.size()==2 and not saved.get("hall",false):at=center(here)+at-Vector2i(previous[0],previous[1])
			else:at=center(here)
	elif strahd and zone=="house" and here in ["26","29"] and saved.get("room","")==here:
		# A layout migration on its own must not fire a pressure trigger.
		at+=Vector2i.RIGHT
	var discovered=g.DM.Observations.investigate(g,here) if strahd and zone=="house" else ""
	if discovered!="":g.note(discovered)
	build()
	icons=Dressing.arrange(self)
	cache_labels()
	if cells.get(at,"")!=here and not lanes.get(at,false):at=center(here)
	if doors.get(at,{}).get("closed",false):at=center(here)
	var row=HBoxContainer.new()
	row.size_flags_vertical=3
	row.add_theme_constant_override("separation",12)
	g.root.add_child(row)
	var left=VBoxContainer.new()
	left.size_flags_horizontal=3
	row.add_child(left)
	left.add_child(self)
	clip_contents=true
	size_flags_vertical=3
	size_flags_horizontal=3
	mouse_filter=Control.MOUSE_FILTER_STOP
	resized.connect(queue_redraw)
	var legend=HBoxContainer.new()
	left.add_child(legend)
	g.label(legend,"★ Interact   ▯ Door   › Path   ◆ Exit   + Rest   ↑ ↓ Stairs",14,MINT)
	for pair in [["−",-3],["+",3],["Center",0]]:
		g.button(legend,pair[0],zoom.bind(pair[1]))
	if island_village():g.button(legend,"Village map",overview)
	column=g.book_frame(row,Color("#1c3033"))
	g.Folio.paper(column)
	column.size_flags_vertical=Control.SIZE_EXPAND_FILL
	column.get_parent().custom_minimum_size.x=clampi(int(g.get_viewport_rect().size.x*.35),340,485)
	column.get_parent().size_flags_horizontal=Control.SIZE_FILL
	column.get_parent().size_flags_vertical=3
	facing=g.label(column,"",14,GREEN)
	room_box=g.adventure_scroll(column)
	var r=g.Routes.record(g,here) if strahd else [here,g.current_node().name]
	var title=g.DM.name_for(r) if strahd else str(r[1]).split(" · ")[-1]
	if here.begins_with("Crypt "):title=here
	g.label(room_box,title,23,GOLD)
	var rec=str(g.current_node().level) if strahd or portable else str(g.active_module().get("level",1))
	var quiet=g.flag(g.Delve.Gen.room_id(g.Delve.floor_no(g),10)+"_clear") if g.Delve.active(g) else Wander.quiet(g,zone)
	g.label(room_box,"Recommended Lv %s   •   "%rec+("Patrols ended" if quiet else "Patrols active"),14,MINT)
	if strahd and zone in Depths.SITES and here==Depths.SITES[zone].prefix+"2" and not Depths.open_gate(g,zone):
		g.label(room_box,Depths.SITES[zone].job+"   %d/2"%[int(g.flag(zone+"_3"))+int(g.flag(zone+"_4"))],16,GOLD)
	if strahd:
		var omen=g.Raven.Cards.in_room(g,here)
		if omen!="":g.label(room_box,omen,15,GOLD)
	var safety=g.Shelter.tier(g,here)
	if safety:g.label(room_box,g.Shelter.badge(safety),14,MINT)
	var refuge=g.Shelter.Refuges.description(g,here)
	if refuge!="":g.label(room_box,refuge,15,MINT if safety else GOLD)
	var key=zone+"/"+here
	if c.get("recent_room","")!=key:
		c.recent_room=key
		c.room_result=""
	if g.exploration_message!="":
		c.room_result=g.exploration_message
		g.exploration_message=""
	if c.get("room_result","")!="":
		g.label(room_box,"WHAT CHANGED",14,MINT)
		g.label(room_box,c.room_result,16,GOLD)
	var sign=c.get("druid_marks",{}).get(g.campaign.location+"/"+(here if strahd else g.campaign.location),"")
	if sign!="" and g.adventure_members().any(func(h):return g.Wild.druid(h) and h.hp>0):
		g.label(room_box,"DRUIDIC    /    "+sign,15,MINT)
	g.label(room_box,"AROUND YOU",14,MINT)
	g.label(room_box,g.SceneScroll.room(g,r) if strahd else str(g.current_node().description),17)
	if strahd and zone=="house":
		if here=="8" and g.flag("bookcase"):g.label(room_box,"The tilted red volume marks the gap. Cold air blows through the open bookcase.",16,MINT)
		if here=="9" and g.flag("house_letter") and not g.flag("stairs_open"):g.label(room_box,"The skeleton’s hand lies empty. Follow the sound to the attic landing and search the wall.",16,MINT)
		if here=="1" and not g.Routes.can_leave(g):g.label(room_box,"The mist presses against the door. A child cries upstairs.",16,MINT)
		if here=="23" and g.flag("dursts_rest"):g.label(room_box,"Two small stone doors stand closed. A wooden toy rests between them.",16,MINT)
		if here=="38" and g.flag("dursts_rest"):g.label(room_box,"Rose’s voice cuts through the chant. “You don’t have to give them what they want.”",16,MINT)
	if portable or strahd or here in ["cellar","mosaic","well","lab","store","den","caverns"]:
		report=g.Raven.search(g,r)
		if report!="" and (discovered=="" or "finds" in report):g.label(room_box,report,15,MINT)
	stage=VBoxContainer.new()
	stage.visible=false
	column.add_child(stage)
	actions(stage)
	if stage.find_children("*","BaseButton",true,false).any(func(b):return not b.disabled):
		star=star_cell(here)
		landmarks[here]=true
	else:landmarks.erase(here)
	hint=g.label(column,"",14,MINT)
	use=g.button(column,"★  Interact   [E]",interact)
	g.color_action(use,Color("#495839"))
	var pad=HBoxContainer.new()
	column.add_child(pad)
	for item in [["L  ↶",turn_by.bind(-1)],["↑  Fwd",walk.bind(1)],["↓  Back",walk.bind(-1)],["R  ↷",turn_by.bind(1)]]:
		var b=g.button(pad,item[0],item[1])
		b.size_flags_horizontal=3
		b.focus_mode=Control.FOCUS_NONE
		b.add_theme_font_size_override("font_size",15)
	for id in stairs:
		var b=g.adventure_choice(column,stairs[id],travel.bind(id,NONE))
		b.tooltip_text="Stand on the matching stair square to use this route."
		stair_buttons[id]=b
	if strahd and g.Routes.can_leave(g):controls.append(g.adventure_choice(column,"◆  Leave this area",g.Raven.travel.bind(g)))
	if portable:
		for dest in g.driver().roads(g):
			if dest not in rooms:controls.append(g.adventure_choice(column,"◆  "+g.active_module().locations[dest].name,g.go_room.bind(dest)))
	elif not strahd:
		var dest=g.active_module().dungeon_data[zone].exit.get(here,"")
		if dest in g.map_destinations():controls.append(g.adventure_choice(column,"◆  Leave this area",g.map_travel.bind(dest)))
	update_state()
	g.checkpoint()
	if Traps.scan(self):return
	if strahd and zone=="house":g.DM.Observations.contact(self)

func actions(p):
	if portable:
		g.Modules.interactions(g,p)
		g.Bag.offer(g,p,here)
		return
	if strahd:
		g.Raven.describe(g,p,g.Routes.record(g,here))
		if strahd and zone=="house" and here=="16" and not g.flag("stairs_open") and g.Raven.clue(g):
			g.adventure_choice(p,"Search the attic wall",g.Raven.stairs.bind(g))
		g.Raven.rewards(g,p)
		return
	var node=g.current_node()
	var points=g.active_module().points.get(here,[[node.name,"npc",50,48,range(node.choices.size())]])
	for point in points:
		var available=g.Scenes.available(g,point)
		var special=g.SpellsInScene.has_route(g,point[0]) or (point[0]=="Laboratory" and not g.flag("lab_clear"))
		if special or available.any(func(c):return not plain(c)):
			var open=g.Scenes.interact.bind(g,point)
			if preload("res://dialogue_catalog.gd").point_is_npc(g,point):g.Scenes.person(g,p,point[0],open,point[0])
			else:g.adventure_choice(p,point[0],open)
	if g.active_module().sites.has(here):
		var done=g.campaign.get("surveys",{}).get(here,{}).get("done",false)
		if not done:g.adventure_choice(p,g.active_module().sites[here][0],g.Scenes.inspect.bind(g,here))

func plain(c):
	if not c.has("to") or c.to=="" or c.to==here:return false
	if c.has("set") or c.has("action") or c.has("encounter") or c.has("check"):return false
	if here=="cellar" and c.to=="brewery" or here=="den" and c.to=="woods":return true
	if zone=="welton":
		return (here+"/"+c.to) in ["den/backdoor","den/approach","den/after_flame","den/after_pack","backdoor/den","after_flame/caverns","drawings/caverns"]
	return c.to in rooms and zone=="brew" and c.to not in ["drain","chute"]

func star_cell(id):
	var origin=center(id)
	for d in [Vector2i(1,-1),Vector2i(-1,-1),Vector2i(1,1),Vector2i(-1,1),Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN,Vector2i.ZERO]:
		var q=origin+d
		if cells.get(q,"")==id and not doors.has(q) and not stair_marks.has(q):return q
	return origin

func interact():
	g.Journeys.mark(g,true)
	if not free_to_move():return
	if door_in_reach():
		g.DM.Observations.trigger(g,"33")
		return
	if at in stair_tiles.values():
		travel(stair_tiles.find_key(at),NONE)
		return
	if cells.get(at,"")!=here or star==NONE or at!=star:
		if star!=NONE:hint.text="Stand on the gold star to interact."
		return
	var p=g.Scenes.sheet(g,g.DM.name_for(g.Routes.record(g,here)) if strahd else g.current_node().name)
	g.remember_view("star",here)
	if not portable:art.banner(g,p,here)
	if not strahd:g.SceneScroll.mount(g,p,g.current_node().name,g.current_node().description)
	stage.reparent(p)
	stage.visible=true

func can_walk(id,dest):
	if portable:
		var node=g.active_module().locations[id]
		return dest in node.roads and g.Modules.allowed(g,node.get("conditions",{}).get(dest,{}))
	if strahd:return dest in g.Routes.nearby(g,id) and g.Routes.lock(g,dest,id)==""
	for c in g.active_module().locations[id].choices:
		if c.get("to","")==dest and g.choice_available(c) and not c.has("encounter") and not c.has("check") and not c.has("action"):
			return true
	return false

func island_village():
	return portable and g.active_module().dungeon_data[zone].get("map_style",{}).get("setting","")=="island_village"

func layout_revision():
	return int(g.active_module().dungeon_data[zone].get("map_style",{}).get("layout_revision",0)) if portable else 0

func material(a,b):
	if portable:
		var style=g.active_module().dungeon_data[zone].get("map_style",{})
		for bridge in style.get("bridges",[]):
			if [a,b]==bridge or [b,a]==bridge:return "plank"
		if style.has("passage_material"):return style.passage_material
	var fa=rooms[a][4]
	var fb=rooms[b][4]
	if fa==fb:return fa
	if zone=="pass":return "ice"
	if zone=="tower" and "V3" in [a,b]:return "plank"
	if strahd and zone=="house" and g.Routes.floor_index(a)<4:return "oak"
	if zone in ["den","welton"]:return "cave"
	if zone=="wines" and "W1" in [a,b]:return "grass"
	if "grass" in [fa,fb]:return "grass"
	if "amber" in [fa,fb]:return "amber"
	if "earth" in [fa,fb]:return "earth"
	return "stone"

func build():
	for id in rooms:
		var r=rooms[id]
		if r[6]!=layer:continue
		if id!=here and not (g.Routes.seen(g,id) if strahd else id in g.campaign.visited):continue
		seen[id]=true
		var origin=center(id)-Vector2i(r[2],r[3])
		for y in r[7].size():
			var row=r[7][y]
			for x in row.length():
				var ch=row[x]
				if ch==" ":continue
				var p=origin+Vector2i(x,y)
				finishes[p]=r[4]
				owners[p]=id
				if ch==".":cells[p]=id
				else:features[p]=ch
		if r.size()>8:
			for item in r[8].get("furnishings",[]):
				var extent=item.get("size",[1,1])
				if extent==[1,1] or item.kind in ["water","pit"]:continue
				var anchor=center(id)+Vector2i(item.at[0],item.at[1])
				var region=Rect2i(anchor,Vector2i(extent[0],extent[1]))
				feature_regions[anchor]={"rect":region,"kind":item.kind}
				for y in range(region.position.y,region.end.y):
					for x in range(region.position.x,region.end.x):grouped_features[Vector2i(x,y)]=true
	# A link includes both threshold tiles. Two consecutive room squares
	# can share a door without inventing a third square for a hallway.
	for edge in floor_plan[1]:
		var a=edge[0]
		var b=edge[1]
		if a not in seen and b not in seen:continue
		var closed=strahd and zone=="house" and a=="33" and b=="31" and not g.flag("room_33_clear")
		var ab=a in seen and can_walk(a,b)
		var ba=b in seen and can_walk(b,a)
		if not ab and not ba:continue
		var local=(here==a and ab) or (here==b and ba)
		var path=[]
		for t in edge[2]:path.append(Vector2i(t[0],t[1]))
		var end=path.size()-1
		var floor_type=material(a,b)
		var natural=zone in ["den","welton","hill","glass","kilns"] or (zone=="pass" and "T4" not in [a,b]) or (zone=="krezk" and "grass" in [rooms[a][4],rooms[b][4]]) or (zone=="tower" and "V4" not in [a,b]) or (zone=="wines" and "W1" in [a,b]) or (zone=="manor" and "grass" in [rooms[a][4],rooms[b][4]])
		var passage_width=1
		if portable:
			var style=g.active_module().dungeon_data[zone].get("map_style",{})
			passage_width=int(style.get("passage_width",1))
			if style.get("setting","") in ["village","island_village"]:natural=true
		# The southwest leaf is approached from the den, or from the shrine
		# via the passage. Never outline the far side of the disguised door.
		if closed and b not in seen:
			doors[path[0]]={"room":a,"direction":path[0]-path[1],"closed":true}
			continue
		for i in range(1,end):
			var p=path[i]
			lanes[p]=local
			finishes[p]=floor_type
			paths[p]=[a,b]
		for i in end:
			var p=path[i]
			var q=path[i+1]
			connections[[p,q]]=true
			connections[[q,p]]=true
			if local:
				if i!=0 or here==a:exits[[p,q]]=b if i+1==end and here==a else ""
				if i!=end-1 or here==b:exits[[q,p]]=a if i==0 and here==b else ""
		if passage_width==3 and path.size()>1:
			var side=Vector2i(-(path[1]-path[0]).y,(path[1]-path[0]).x)
			for sign_ in [-1,1]:
				for i in range(1,end):
					var p=path[i]+side*sign_
					lanes[p]=local;finishes[p]=floor_type;paths[p]=[a,b]
					connections[[p,path[i]]]=true;connections[[path[i],p]]=true
					if local:exits[[p,path[i]]]="";exits[[path[i],p]]=""
				for i in end:
					var p=path[i]+side*sign_
					var q=path[i+1]+side*sign_
					connections[[p,q]]=true;connections[[q,p]]=true
					if local:
						if i!=0 or here==a:exits[[p,q]]=b if i+1==end and here==a else ""
						if i!=end-1 or here==b:exits[[q,p]]=a if i==0 and here==b else ""
		for i in [0,end]:
			var id=a if i==0 else b
			var vector=path[i]-path[1 if i==0 else end-1]
			# One threshold glyph for a flush connection, two for a hall.
			if end==1 and id in seen and (a not in seen or b not in seen or id==b):continue
			var mark={"room":id,"direction":vector,"trail":natural}
			if closed and id=="33":mark.closed=true
			doors[path[i]]=mark
	if not strahd and not portable:return
	for id in seen:
		var flights=g.Routes.Stairways.layout(floor_plan,id)
		var counts={true:0,false:0}
		var numbers={true:0,false:0}
		for dest in flights:
			if can_walk(id,dest):counts[flights[dest].up]+=1
		for dest in flights:
			if not can_walk(id,dest):continue
			var up=flights[dest].up
			var spot=flights[dest].at
			numbers[up]+=1
			var glyph="↑" if up else "↓"
			if counts[up]>1:glyph+=str(numbers[up])
			stair_marks[spot]=glyph
			if id!=here:continue
			stair_tiles[dest]=spot
			var title=glyph+("  Up" if up else "  Down")
			if zone=="tower":title+=" by lift"
			if strahd and zone=="house" and ((id=="32" and dest=="3") or (id=="3" and dest=="32")):title+=" through trapdoor"
			var destination=(g.active_module().locations[dest].name if portable else g.Routes.name_for(g,dest)) if dest in g.campaign.walked else "Unexplored"
			stairs[dest]=title+"   /   "+destination

func cache_labels():
	for id in seen:
		var name_=g.Routes.name_for(g,id) if strahd else str(g.active_module().locations[id].name).split(" · ")[-1]
		if id.begins_with("Crypt "):name_=id
		var safe=g.Shelter.tier(g,id)
		if safe:name_=("+ " if safe==1 else "++ ")+name_
		labels[id]=[name_,safe]

func free_to_move():
	return is_inside_tree() and is_visible_in_tree() and g.in_exploration and not g.has_node("Interaction") and not g.DM.locked(g) and not g.has_node("AdventureJournal") and g.party_conscious()

func door_in_reach():
	return strahd and zone=="house" and here in ["31","33"] and doors.get(at+DIR[face],{}).get("closed",false)

func update_state():
	var inside=cells.get(at,"")==here
	g.campaign.crawl={"atlas":REV,"layout_revision":layout_revision(),"room":here,"zone":zone,"x":at.x,"y":at.y,"face":face,"zoom":tile,"hall":not inside}
	# The pass is charted with east at the top and north to the left.
	facing.text=layer+"   /   Facing "+COMPASS[(face+1)%4 if zone=="pass" else face]
	use.disabled=not inside or star==NONE or at!=star
	for b in controls:b.disabled=not inside
	for dest in stair_buttons:
		var button=stair_buttons[dest]
		button.disabled=not inside or at!=stair_tiles[dest]
		button.tooltip_text="Stand on "+stair_marks[stair_tiles[dest]]+" to use this route." if button.disabled else "Use this stair   •   E"
	hint.text="L / R turn   •   ↑ / ↓ move"
	if not inside:
		hint.text="Follow the trail" if finishes.get(at,"") in ["grass","ice","moor"] else "In passage   •   Follow the corridor"
	if g.campaign.get("wild_lookout",0)>0:hint.text+="    •    Scouting "+str(g.campaign.wild_lookout)
	if inside and star!=NONE and at!=star:hint.text="Stand on the gold star to interact   •   E"
	if at==star:hint.text="★  Press E to interact"
	var ahead=at+DIR[face]
	if features.has(ahead):hint.text=Land.obstacle(features[ahead])+" ahead"
	if not g.campaign.has("known_doors"):g.campaign.known_doors={}
	for pt in doors:
		if (pt-at).length_squared()==1 and exits.get([at,pt],"")!="":
			g.campaign.known_doors[door_key(pt)]=true
			if doors[pt].room not in seen:
				var delta=posmod(DIR.find(pt-at)-face,4)
				var what="Trail" if doors[pt].get("trail",false) else "Door"
				hint.text=what+[" ahead • Move forward to enter"," to your right • Turn to enter"," behind • Move backward to enter"," to your left • Turn to enter"][delta]
	if door_in_reach():
		hint.text="Door ahead • Move forward to enter"
		use.disabled=false
		use.text="Open door   [E]"
	elif inside and at in stair_tiles.values():
		var flight=stair_tiles.find_key(at)
		use.disabled=false
		use.text=stair_marks[at]+"  Use "+("lift" if zone=="tower" else "stairs")+"   [E]"
		hint.text=stairs[flight]
	else:
		use.text="★  Interact   [E]"
		if inside and stairs and at!=star and not features.has(ahead):hint.text="Stand on a marked stair to use it   •   E"
	if rest_buttons.is_empty():
		for b in g.root.find_children("*","Button",true,false):
			if b.text in ["Make camp / Long rest","Short Rest"]:rest_buttons.append(b)
	for b in rest_buttons:
		b.disabled=not inside or (not g.rest_safe() if b.text=="Short Rest" else not g.overnight_safe())
	queue_redraw()

func turn_by(delta):
	if not free_to_move():return
	face=posmod(face+delta,4)
	pan=Vector2.ZERO
	update_state()

func walk(sign_):
	if not free_to_move():return
	g.Journeys.mark(g,true)
	var next=at+DIR[face]*sign_
	if doors.get(next,{}).get("closed",false) and (cells.get(at,"")==here or exits.has([at,next])):
		g.DM.Observations.trigger(g,"33")
		return
	var edge=[at,next]
	if exits.has(edge):
		if exits[edge]!="":
			travel(exits[edge],next)
			return
	elif cells.get(at,"")!=here or cells.get(next,"")!=here:
		if features.has(next):hint.text=Land.obstacle(features[next])+" blocks the way."
		elif finishes.get(at,"") in ["grass","moor","ice","bridge","plank"]:hint.text="There’s no safe footing that way."
		else:hint.text="A wall blocks your way."
		return
	var expires=g.adventure_members().any(func(h):return g.Wild.active(h) and h.wild_seconds<=60)
	preload("res://dialogue_blackboard.gd").advance(g,1)
	at=next
	pan=Vector2.ZERO
	update_state()
	if Traps.scan(self):return
	if strahd and zone=="house":g.DM.Observations.contact(self)
	if is_inside_tree() and not is_queued_for_deletion() and not g.DM.locked(g):
		if not Wander.stride(self) and expires:
			g.exploration_message="Wild Shape expires. Your party pauses to regroup."
			g.show_exploration()

func travel(dest,landing):
	if not free_to_move() or not can_walk(here,dest):return
	if landing==NONE or dest in stair_tiles:
		if landing!=NONE or cells.get(at,"")!=here or stair_tiles.get(dest,NONE)!=at:return
		if not g.Routes.Stairways.allowed(g,here,dest):return
	if not strahd and not portable:
		var options=g.current_node().choices.filter(func(c):return c.get("to","")==dest and g.choice_available(c))
		if not options.size():return
		if options.size()>1 or not plain(options[0]):
			if star!=NONE and at!=star:
				hint.text="Approach the star first, then press E."
				return
			update_state()
			var choices=g.active_module().points.get(here,[[g.current_node().name,"npc",0,0,range(g.current_node().choices.size())]]).filter(func(p):return g.Scenes.available(g,p).any(func(c):return c.get("to","")==dest))
			if not choices.is_empty():g.Scenes.interact(g,choices[0])
			else:interact()
			return
	g.Journeys.mark(g)
	if landing!=NONE:
		g.campaign.crawl={"atlas":REV,"layout_revision":layout_revision(),"zone":zone,"room":dest,"face":face,"zoom":tile,"x":landing.x,"y":landing.y,"hall":false}
	if strahd:g.Routes.step(g,dest)
	elif portable:g.go_room(dest)
	else:g.map_travel(dest)

func _input(event):
	if not event is InputEventKey or not event.pressed or not free_to_move():return
	if get_viewport().gui_get_focus_owner() is LineEdit:return
	if event.echo and Time.get_ticks_msec()-last_click<95:
		get_viewport().set_input_as_handled()
		return
	last_click=Time.get_ticks_msec()
	match event.keycode:
		KEY_L,KEY_A,KEY_LEFT:
			if not event.echo:turn_by(-1)
		KEY_R,KEY_D,KEY_RIGHT:
			if not event.echo:turn_by(1)
		KEY_W,KEY_UP:walk(1)
		KEY_S,KEY_DOWN:walk(-1)
		KEY_E,KEY_SPACE:
			if not event.echo:interact()
		_:return
	g.get_viewport().set_input_as_handled()

func zoom(by):
	if by==0:pan=Vector2.ZERO
	else:tile=clampi(tile+by,7 if island_village() else 11,40)
	update_state()

func overview():
	var bounds=g.active_module().dungeon_data[zone].map_style.overview_bounds
	var middle=Vector2(bounds[0]+bounds[2],bounds[1]+bounds[3])*.5
	var span=Vector2(bounds[2]-bounds[0],bounds[3]-bounds[1])
	tile=clampi(floori(minf((size.x-36)/span.x,(size.y-36)/span.y)),7,25)
	pan=(Vector2(at)-middle)*tile
	update_state()

func _gui_input(event):
	if event is InputEventMouseMotion and dragging:
		pan+=event.relative
		queue_redraw()
	elif event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:
			dragging=event.pressed
			if event.pressed and door_in_reach() and event.position.distance_to(pos(at+DIR[face]))<tile*.65:
				dragging=false
				interact()
				return
			if event.pressed:
				for dest in stair_tiles:
					var spot=stair_tiles[dest]
					if not box(spot).has_point(event.position):continue
					dragging=false
					if at==spot:travel(dest,NONE)
					else:hint.text="Stand on "+stair_marks[spot]+" first."
					return
			if event.pressed and star!=NONE and event.position.distance_to(pos(star))<tile*.8:
				dragging=false
				interact()
		if event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:zoom(2 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -2)

func pos(pt):
	return offset+Vector2(pt-at)*tile
func box(pt):
	return Rect2(pos(pt)-Vector2.ONE*tile*.5,Vector2.ONE*tile)
func text_at(pt,words,ink,font_size=13):
	var font=ThemeDB.fallback_font
	var w=font.get_string_size(words,0,-1,font_size).x
	draw_rect(Rect2(pt-Vector2(w*.5+3,font_size+2),Vector2(w+6,font_size+7)),Color("#0b1619df"))
	draw_string(font,pt-Vector2(w*.5,0),words,0,-1,font_size,ink)
func draw_star(pt):
	var points=PackedVector2Array()
	for i in 10:points.append(pt+Vector2.UP.rotated(i*PI/5)*tile*(.57 if i%2==0 else .24))
	draw_colored_polygon(points,Color("#ffe15a"))
	points.append(points[0])
	draw_polyline(points,Color("#402608"),1.6,true)
func door_key(pt):
	return zone+":"+layer+":"+str(pt.x)+","+str(pt.y)

func draw_door(pt,door):
	var opened=door.room in seen and not door.get("closed",false)
	var mid=pos(pt)
	var normal=Vector2(door.direction)
	var across=normal.orthogonal()
	var span=tile*.43
	if door.get("trail",false):
		if opened:return
		draw_circle(mid,tile*.44,Color("#142221"))
		var f=mid+normal*tile*.2
		draw_polyline(PackedVector2Array([f+(-normal+across)*tile*.26,f,f+(-normal-across)*tile*.26]),GOLD,maxf(1.5,tile*.115),true)
		return
	if not opened:draw_rect(box(pt),Color("#33291d"))
	else:mid-=normal*tile*.41
	var hinge=mid-across*span
	var latch=mid+across*span
	if opened:latch=hinge+normal*span*1.5
	draw_line(mid-across*span,mid+across*span,Color("#f4dc98"),tile*.15,true)
	draw_line(hinge,latch,Color("#6f3e27"),tile*.29,true)
	draw_line(hinge,latch,Color("#efbd6c"),1.3,true)
	draw_circle(latch.lerp(hinge,.2),maxf(1,tile*.07),Color("#ffe9aa"))

func label_room(id,viewport):
	var p=pos(center(id))
	if not viewport.has_point(p) or not Rect2(Vector2.ZERO,size).has_point(p) or (tile<16 and id!=here):return
	var name_=labels[id][0]
	var safe=labels[id][1]
	var f=ThemeDB.fallback_font
	var font_size=13 if id==here else 12
	var w=f.get_string_size(name_,0,-1,font_size).x
	var margin=w*.5+9
	if margin*2>size.x:return
	var anchor=clampf(p.x,margin,size.x-margin)
	if id!=here and absf(p.x-anchor)>tile*1.6:return
	var depth=rooms[id][3]
	for height in [minf(1.65,depth*.69+.47),minf(depth+.42,3.3),-minf(depth+.1,2.6),.52,-.4,depth+1.1]:
		var loc=Vector2(anchor,p.y+height*tile+4)
		if loc.y<font_size+7 or loc.y>size.y-10:continue
		var rect=Rect2(loc-Vector2(w*.5+4,font_size+3),Vector2(w+8,font_size+8))
		if label_rects.any(func(b):return rect.intersects(b)):continue
		text_at(loc,name_,MINT if safe else (GOLD if id==here else Color("#e2d6b5")),font_size)
		label_rects.append(rect)
		return

func _draw():
	if not g or rooms.is_empty() or size.x<1:return
	offset=(size*.5+pan).round()
	Land.paint(self)
	var viewport=Rect2(Vector2.ZERO,size).grow(95)
	label_rects=[Rect2(offset-Vector2.ONE*tile*.71,Vector2.ONE*tile*1.42)]
	Traps.draw(self)
	for pt in icons:
		if pt!=at and viewport.has_point(pos(pt)):Dressing.draw_icon(self,pt,icons[pt])
	for pt in doors:
		if not viewport.has_point(pos(pt)):continue
		draw_door(pt,doors[pt])
		if doors[pt].room not in seen or doors[pt].get("closed",false):
			label_rects.append(box(pt))
		elif not doors[pt].get("trail",false):
			label_rects.append(Rect2(pos(pt)-Vector2.ONE*tile*.34,Vector2.ONE*tile*.68))
	for id in seen:
		var pt=pos(center(id))
		if not viewport.has_point(pt):continue
		if landmarks.get(id,false):
			var marker=pos(star_cell(id))
			draw_star(marker)
			label_rects.append(Rect2(marker-Vector2.ONE*tile*.6,Vector2.ONE*tile*1.2))
	for spot in stair_marks:
		if not viewport.has_point(pos(spot)):continue
		var rect=box(spot).grow(-.6)
		var glyph=stair_marks[spot]
		var ink=GOLD if spot==at else MINT
		draw_rect(rect,Color("#12262b"))
		draw_rect(rect,ink,false,2.0 if spot==at else 1.0)
		var font_size=clampi(floori(tile*(.66 if glyph.length()==1 else .55)),8,21)
		var font=ThemeDB.fallback_font
		var y=(font.get_ascent(font_size)-font.get_descent(font_size))*.5
		draw_string(font,Vector2(rect.position.x,pos(spot).y+y),glyph,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x,font_size,ink)
		label_rects.append(rect)
	if (strahd and g.Routes.can_leave(g)) or (portable and g.current_node().roads.any(func(k):return k not in rooms)) or (not portable and not strahd and here in ["den","cellar"]):
		text_at(pos(center(here))+Vector2(-tile,4),"◆",MINT)
	label_room(here,viewport)
	for id in seen:
		if id!=here:label_room(id,viewport)
	var f=Vector2(DIR[face])
	var side=f.orthogonal()
	draw_circle(offset,tile*.67,Color("#22181a99"))
	var arrow=PackedVector2Array([offset+f*tile*.72,offset+(-f+side)*tile*.49,offset-f*tile*.21,offset+(-f-side)*tile*.49])
	draw_colored_polygon(arrow,Color("#ff563d"))
	arrow.append(arrow[0])
	draw_polyline(arrow,Color("#34140b"),2.5,true)
	draw_line(offset+f*tile*.49,offset+(-f+side)*tile*.29,Color("#ffd391"),1.3,true)
	draw_rect(Rect2(Vector2.ONE,size-Vector2.ONE*2),Color("#9d8455"),false,2)
	text_at(Vector2(29,28),"← N" if zone=="pass" else "↑ N",GOLD)

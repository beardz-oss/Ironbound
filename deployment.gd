extends Control

const GOLD=Color("#eace91")
const SEA=Color("#8cdeca")
const CLASSIC="Opposing lines"
const TYPES=[CLASSIC,"Crossfire","Three fronts","Surrounded","Corners"]
var g
var picked=0
var allowed={}
var original={}
var portraits={}
var tokens=[]
var start=Vector2i.ZERO
var extent=Vector2i.ONE
var caption
var slots=[]
var err
var ready_button
var dragging:=false
var hover_cell:=Vector2i(-1,-1)

# Variation uses the encounter seed, separate from attacks and treasure.
# All alternative cells must be reachable with the creature's full footprint.
static func clear(game,i,p):
	for q in game.footprint_cells(i,p):
		if q.x<1 or q.y<1 or q.x>=game.map_size.x-1 or q.y>=game.map_size.y-1 or game.terrain.has(q):return false
	return true

static func connected(game,i,origin,limit=100000):
	var cells={origin:0}
	var queue=[origin]
	var cursor=0
	while cursor<queue.size():
		var p=queue[cursor]
		cursor+=1
		if cells[p]>=limit:continue
		for off in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q=p+off
			if cells.has(q) or not clear(game,i,q):continue
			cells[q]=cells[p]+1
			queue.append(q)
	return cells

static func locked(game):
	var spec=game.encounter_rules()
	# NOTE: Bryn Shander heroes may place freely (see prepare()'s explicit
	# branch below), but its authored foe deployment south of the gate must
	# NEVER be scattered by variant() -- so the fixed_positions lock applies.
	return spec.has("tiles") or spec.has("hero_spawns") or spec.has("enemy_spawns") or spec.has("targets") or spec.has("reinforce_round") or spec.get("adhesive_door",false) or spec.get("fixed_positions",false)

static func variant(game,kind):
	if kind==0 or locked(game) or game.map_size.x<11 or game.map_size.y<9:return CLASSIC
	var n=game.units.size()-game.heroes.size()
	if n<2:return CLASSIC
	if kind==4 and n<3:kind=2
	if kind==3 and n<4:kind=2
	if kind==2 and n<3:kind=1
	var last=game.map_size-Vector2i(3,3)
	var mid=Vector2i(floori(game.map_size.x*.5),floori(game.map_size.y*.5))
	var center=Vector2i(2,2) if kind==4 else mid
	var sides=[Vector2i(2,mid.y),Vector2i(last.x,mid.y),Vector2i(mid.x,2),Vector2i(mid.x,last.y)].slice(0,kind+1)
	if kind==4:sides=[Vector2i(last.x,2),Vector2i(2,last.y),last]
	var order=range(game.units.size())
	order.sort_custom(func(a,b):
		var u=game.units[a]
		var v=game.units[b]
		if u.hero!=v.hero:return u.hero
		return u.get("footprint",1)>v.get("footprint",1))
	var plan={}
	var reserved={}
	var allies=[]
	var foes=0
	var connected_areas={}
	for i in order:
		var u=game.units[i]
		if u.hp<=0:continue
		var size_=int(u.get("footprint",1))
		var desired=center if u.hero else sides[foes%sides.size()]
		if not u.hero:foes+=1
		if not connected_areas.has(size_):connected_areas[size_]=connected(game,i,u.pos)
		var candidates=connected_areas[size_]
		if not candidates.has(u.pos):return CLASSIC
		var best=null
		var low=INF
		for q in candidates:
			var cost=q.distance_squared_to(desired)
			if cost>=low or not clear(game,i,q):continue
			var cells=game.footprint_cells(i,q)
			if cells.any(func(c):return c in reserved):continue
			if not u.hero and cells.any(func(c):return allies.any(func(a):return game.distance_ft(a,c)<20)):continue
			best=q
			low=cost
		if best==null or (u.hero and low>16) or (not u.hero and low>49):return CLASSIC
		plan[i]=best
		for p in game.footprint_cells(i,best):
			reserved[p]=true
			if u.hero:allies.append(p)
	if foes<sides.size():return CLASSIC
	for i in plan:game.units[i].pos=plan[i]
	return TYPES[kind]

static func is_ambush(game):
	if not game.adventure_battle:return "ambush" in game.map_title.to_lower()
	var k=game.module_encounter
	var spec=game.encounter_rules()
	if spec.get("surprise",false) or spec.has("alert_bonus") or spec.get("adhesive_door",false) or spec.get("ambush",false):return true
	if k==game.Camp.Night.ENCOUNTER or k.begins_with("roam_") or "ambush" in k.to_lower() or "ambush" in game.map_title.to_lower():return true
	if game.current_node().get("ambush","")==k:return true
	if k.begins_with("room_") and game.Routes.active(game):
		var id=k.trim_prefix("room_")
		return id not in ["3","Q25","Crypt 31"] and id not in game.DM.Observations.CONDITIONAL
	return false

static func check(game,ambush,roll,dc):
	var best=-100
	var who=""
	for h in game.units:
		if not h.hero or h.has("guest_key") or h.hp<=0 or h.get("dead",false):continue
		var skill=game.skill_modifier(h,"Perception")
		if skill>best:
			who=h.name
			best=skill
	var surprised=roll+best<dc
	var text="%s   •   Perception   %d %+d = %d   /   DC %d"%[who,roll,best,roll+best,dc]
	return {"ambush":ambush,"surprised":surprised,"roll":text,"can_place":not ambush and not surprised}

static func SiegeHeight_is_gate(g,q):
	return q.x>=18 and q.x<=22 and q.y>=9 and q.y<=10

static func prepare(game):
	var rolls=RandomNumberGenerator.new()
	rolls.seed=int(game.seed_value)+423
	var ambush=is_ambush(game)
	var spec=game.encounter_rules()
	var layout=rolls.randi_range(1,100)
	var layout_id=0 if layout<=60 else 1 if layout<=73 else 2 if layout<=83 else 3 if layout<=90 else 4
	# Bryn Shander keeps its authored south assault: never let a random
	# opening variant scatter the giants/wolves (variant is locked for it).
	var setup=CLASSIC if game.module_encounter=="defend_bryn_shander" else variant(game,layout_id)
	var result={"surprised":false,"ambush":ambush,"roll":"","can_place":not ambush}
	if game.adventure_battle and game.module_encounter=="cellar" and game.campaign.module=="brew":
		# This encounter already checked each hero while the party entered.
		result.ambush=true
		result.surprised=not game.flag("rats_spotted")
		result.roll="Cellar   /   "+("Rats spotted" if not result.surprised else "The rats went unnoticed")
		result.can_place=false
	elif game.module_encounter=="defend_bryn_shander":
		# Prepared defence: heroes choose rampart squares openly, foes visible.
		# Still allow the editor even if a surprise roll would otherwise trigger.
		result.can_place=true
		result.ambush=false
	elif spec.get("surprise",false):
		result.surprised=true
		result.roll="Scripted ambush"
	elif ambush or (not locked(game) and rolls.randi_range(1,4)==1):
		result=check(game,ambush,rolls.randi_range(1,20),int(spec.get("surprise_dc",10+int(spec.get("alert_bonus",2)) if ambush else 10)))
	result.layout=setup
	return result

func configure(game):
	g=game
	name="DeploymentBoard"
	custom_minimum_size=Vector2(360,240)
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var low=g.map_size
	var high=Vector2i.ZERO
	for i in g.units.size():
		var h=g.units[i]
		if not h.hero or h.hp<=0 or h.get("dead",false) or h.has("guest_key"):continue
		original[i]=h.pos
		portraits[i]=g.tokens.portrait(h)
		if g.module_encounter=="defend_bryn_shander" and g.SiegeHeight.active(g):
			var elev=g.landscape.get("elevation",{})
			# Heroes may take ANY defended ground: the open courtyard north of
			# the wall, the stairs, and every rampart/tower square. The gate
			# itself and the southern assault field stay off-limits.
			for y in range(0,g.map_size.y):
				for x in range(0,g.map_size.x):
					var q=Vector2i(x,y)
					if SiegeHeight_is_gate(g,q) or g.terrain.has(q):continue
					var on_rampart:int=elev.get(q,0)>=10
					var on_stairs:bool=g.landscape.get("siege_stairs",{}).has(q)
					var in_courtyard:bool=y<=8 and not on_rampart
					if on_rampart or on_stairs or in_courtyard:allowed[q]=true
		else:
			for q in connected(g,i,h.pos,2):allowed[q]=true
	if not original:return false
	picked=original.keys()[0]
	for q in allowed:
		low=low.min(q)
		high=high.max(q)
	start=(low-Vector2i(1,1)).max(Vector2i.ZERO)
	extent=(high+Vector2i(3,3)).min(g.map_size)-start
	return true

func fits(i,p,other=-1):
	if not allowed.has(p):return false
	for c in g.footprint_cells(i,p):
		if c not in allowed and c not in g.footprint_cells(i,original[i]):return false
		if c.x<0 or c.y<0 or c.x>=g.map_size.x or c.y>=g.map_size.y or g.terrain.has(c):return false
		for v in g.encounter_rules().get("targets",[]):
			if Vector2i(v[0],v[1])==c:return false
		for j in g.units.size():
			if j==i or j==other or g.units[j].hp<=0:continue
			var h=g.units[j]
			if c in g.footprint_cells(j,h.pos):return false
			# Bryn rampart is a prepared position: enemies remain visible, no
			# 15 ft separation rule (giants are far south of the wall anyway).
			if not h.hero and g.module_encounter!="defend_bryn_shander" and g.distance_ft(h.pos,c)<15 and c not in g.footprint_cells(i,original[i]):return false
	return true

func move_to(p):
	var cur=g.units[picked]
	var other=-1
	for j in original:
		if j!=picked and p in g.footprint_cells(j,g.units[j].pos):other=j
	if other>=0:p=g.units[other].pos
	if not fits(picked,p,other):return false
	if other>=0:
		if not fits(other,cur.pos,picked):return false
		var next=g.footprint_cells(other,cur.pos)
		if g.footprint_cells(picked,p).any(func(c):return c in next):return false
		g.units[other].pos=cur.pos
	cur.pos=p
	queue_redraw()
	return true

func reset_positions():
	for j in original:g.units[j].pos=original[j]
	queue_redraw()

func size_cell():
	return minf(76.0,minf(size.x/extent.x,size.y/extent.y))

func corner():
	return (size-Vector2(extent)*size_cell())*.5

func _draw():
	var s=size_cell()
	var a=corner()-Vector2(start)*s
	for y in range(start.y,start.y+extent.y):
		for x in range(start.x,start.x+extent.x):
			var q=Vector2i(x,y)
			var r=Rect2(a+Vector2(q)*s,Vector2.ONE*s).grow(-1.5)
			var can=fits(picked,q)
			draw_rect(r,Color("#23544f") if can else Color("#2b2e30") if g.terrain.has(q) else Color("#16282f"))
			draw_rect(r,Color("#6ebcae") if can else Color("#394347"),false,1)
			if g.terrain.has(q):draw_line(r.position,r.end,Color("#596265"),1.5)
	for i in g.units.size():
		var h=g.units[i]
		if h.hp<=0 or not Rect2i(start,extent).has_point(h.pos):continue
		var side=s*h.get("footprint",1)
		var r=Rect2(a+Vector2(h.pos)*s,Vector2.ONE*side).grow(-2)
		var tint=GOLD if picked==i else SEA if h.hero else Color("#ba6456")
		draw_circle(r.get_center(),r.size.x*.47,Color("#20282e"))
		if i in portraits and portraits[i]:
			draw_texture_rect(portraits[i],r.grow(-3),false)
		draw_arc(r.get_center(),r.size.x*.47,0,TAU,48,tint,3 if picked==i else 1.5,true)
		if i in original:
			draw_circle(r.position+Vector2(10,10),10,Color("#122126"))
			draw_string(get_theme_default_font(),r.position+Vector2(6,15),str(original.keys().find(i)+1),HORIZONTAL_ALIGNMENT_LEFT,-1,13,tint)

func _gui_input(e):
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		var p=start+Vector2i(((e.position-corner())/size_cell()).floor())
		if e.pressed:
			dragging=true
			# Picking a hero on press selects them; press on a tile then drag drops on release.
			for j in original:
				if p in g.footprint_cells(j,g.units[j].pos):picked=j;queue_redraw();break
			if not move_to(p):err.text="Choose a free green square or another hero to swap."
			else:err.text="Position ready. Select another hero or roll initiative."
		elif dragging:
			dragging=false
			if move_to(p):err.text="Position ready. Select another hero or roll initiative."
		accept_event()
	elif e is InputEventMouseMotion and dragging:
		var p=start+Vector2i(((e.position-corner())/size_cell()).floor())
		if allowed.has(p):hover_cell=p;queue_redraw()
		accept_event()

func select(i):
	picked=i
	for n in slots.size():g.color_action(slots[n],Color("#69512d") if original.keys()[n]==picked else Color("#23484a"))
	queue_redraw()

func show_editor(game):
	if not configure(game):return false
	g.reset_ui()
	var title=g.label(g.root,"STARTING FORMATION",27,GOLD)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var notice=g.opening.roll+"   •   Spotted in time" if g.opening.roll else "Select a hero, then click a green tile. Click an occupied hero tile to swap."
	g.label(g.root,g.map_title+"     /     "+g.opening.layout+"     •     "+notice,16,SEA).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var body=HBoxContainer.new()
	body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	g.root.add_child(body)
	var panel=g.book_frame(body,Color("#17292e"))
	panel.get_parent().custom_minimum_size.x=238
	panel.get_parent().size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	g.label(panel,"MARCHING ORDER",16,GOLD)
	g.label(panel,"Select a party member. Moving here costs no movement.",15)
	for i in original:
		var h=g.units[i]
		var b=g.button(panel,str(slots.size()+1)+"    "+h.name+"\n"+h["class"]+"   ·   AC "+str(h.ac),select.bind(i))
		b.custom_minimum_size.y=60
		b.clip_text=true
		slots.append(b)
	g.button(panel,"Reset positions",reset_positions)
	body.add_child(self)
	err=g.label(g.root,"Green tiles are free. Gold marks the selected hero. Enemies and companions stay in place.",15,GOLD)
	err.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	ready_button=g.button(g.root,"Roll initiative",func():
		if ready_button.disabled:return
		ready_button.disabled=true
		g.finish_placement())
	ready_button.name="FormationStart"
	ready_button.custom_minimum_size.y=46
	g.color_action(ready_button,Color("#286453"))
	select(picked)
	ready_button.grab_focus()
	return true


static func banner(game,state):
	if not game.Catalogue.opening_banner:return
	var frame=PanelContainer.new()
	frame.name="OpeningRoll"
	frame.set_anchors_preset(Control.PRESET_CENTER)
	frame.grow_horizontal=Control.GROW_DIRECTION_BOTH
	frame.grow_vertical=Control.GROW_DIRECTION_BOTH
	var bad=state.surprised
	var color=Color("#ffaf83") if bad else SEA
	frame.add_theme_stylebox_override("panel",game.Folio.frame(Color("#3a1c21") if bad else Color("#172f33"),26,17,"panel",color))
	game.arena.add_child(frame)
	frame.z_index=55
	var col=VBoxContainer.new()
	frame.add_child(col)
	for row in [["SURPRISED!" if bad else "SPOTTED IN TIME",38,color],[state.roll,16,Color("#fff1cf")],["Monsters have Advantage on initiative" if bad else "The party rolls initiative normally",18,color]]:
		var label=game.label(col,row[0],row[1],row[2])
		label.autowrap_mode=TextServer.AUTOWRAP_OFF
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	frame.reset_size()
	frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER,Control.PRESET_MODE_MINSIZE)
	frame.modulate.a=0
	var tween=game.create_tween()
	tween.tween_property(frame,"modulate:a",1.0,.14)
	await game.get_tree().create_timer(2.25 if bad else 1.5).timeout
	if is_instance_valid(frame):frame.queue_free()

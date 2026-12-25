extends Control
const RiverCrossings=preload("res://river_crossings.gd")
const LargeRocks=preload("res://large_rocks.gd")
const OutdoorArt=preload("res://outdoor_art.gd")
const DungeonFloorArt=preload("res://dungeon_floor_art.gd")
const WildernessArt=preload("res://wilderness_art.gd")
const TerrainArt=preload("res://terrain_art.gd")
signal picked(index: int, double_click: bool)
signal tile_clicked(cell: Vector2i)
signal attack_clicked(index: int)
signal shortcut_attack(index: int)
signal cancel_targeting
var fog_test: Callable
var objective_cells: Array = []
var targets: Array[int] = []
var selected_targets: Array[int] = []
var target_prompt=""
var wizard_preview: Callable
var sight_test: Callable
var cover_test: Callable
var range_normal: int = 0
var range_long: int = 0
var vines: Dictionary = {}
var fog: Dictionary = {}
var spell_cells: Dictionary = {}
var spell_mode := ""
var danger:=false
var spell_range: int = 0
const Effects=preload("res://battle_effects.gd")
const IceStorm=preload("res://ice_storm.gd")
const MonsterFX=preload("res://monster_fx.gd")
var battle
var lens
var areas=[]
var area_depth=0
var notices=preload("res://battle_notices.gd").new()
var reachable: Dictionary = {}
var current := -1
var fx: Dictionary = {}
var hover := Vector2i(-1,-1)
var locked := false
const CELL = 48.0
var map_size := Vector2i(12,12)
var terrain: Dictionary = {}
var ground_items: Dictionary = {}
var units: Array = []
var portraits: Array[Texture2D] = []
var selected := -1
var zoom := 1.0
var outdoors: bool = false
var pan := Vector2.ZERO
var active := true
var pulse_index:=-1
var pulse_glow:=false
var pulse_age:=0.0
func trigger_pulse(i,gold):
	pulse_index=i
	pulse_glow=gold
	pulse_age=0.0
	queue_redraw()
func draw_trigger(center:Vector2,s:float):
	var q=clampf(pulse_age/.68,0,1)
	var light=Color("#ffcb51") if pulse_glow else Color("#66defc")
	light.a=sin(q*PI)
	var radius=s*(.45+.54*q)
	draw_arc(center,radius,0,TAU,48,light,3,true)
	if pulse_glow:
		var top=center+Vector2.UP*s*3.5
		draw_line(top,center,Color(1,.74,.18,.25*light.a),s*.55)
		draw_line(top,center,Color(1,.98,.77,light.a),s*.11,true)
		for n in 14:
			var ray=Vector2.from_angle(n*TAU/14.0+q*.16)
			draw_line(center+ray*radius,center+ray*(radius+s*(.33 if n%2 else .56)),light,2,true)
	else:
		for n in 6:
			var angle=n*TAU/6.0+q*.45
			draw_arc(center,s*.62,angle,angle+.91,14,light,4,true)
var blooming:=-1
var bloom_ms:=0
var track_prompt:=false
var gate_shake_ms:=0
var gate_shake_strong:=false
var gate_breach_ms:=0
func gate_breach_progress() -> float:
	if gate_breach_ms<=0:return 1.0
	var e:int=Time.get_ticks_msec()-gate_breach_ms
	if e<0 or e>2600:return 1.0
	return float(e)/2600.0
func start_gate_breach():
	gate_breach_ms=Time.get_ticks_msec()
	gate_shake_ms=gate_breach_ms
	gate_shake_strong=true
	Engine.time_scale=0.35
	if battle:focus_cell(Vector2i(20,9))
	queue_redraw()
	# restore speed after the slow-mo beat
	var tm=get_tree().create_timer(2.6,true,false,true)
	tm.timeout.connect(func(): Engine.time_scale=1.0)
func gate_shake_offset() -> Vector2:
	var elapsed:int=Time.get_ticks_msec()-gate_shake_ms
	if elapsed<0 or elapsed>520:return Vector2.ZERO
	var q:float=float(elapsed)/520.0
	var amp:float=(16.0 if gate_shake_strong else 9.0)*(1.0-q)*(1.0-q)
	return Vector2(sin(float(elapsed)*0.09)*amp,cos(float(elapsed)*0.071)*amp*.6)
func bloom(i):
	blooming=i
	bloom_ms=Time.get_ticks_msec()
	queue_redraw()
var raging_token:=-1
var rage_started:=0
func war_cry(actor:int):
	raging_token=actor
	rage_started=Time.get_ticks_msec()
	focus_cell(units[actor].pos)
	queue_redraw()

func _ready():
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(notices)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
func origin() -> Vector2:
	return size / 2.0 + pan - Vector2(map_size) * CELL * zoom / 2.0
func clamp_pan():
	var limit := Vector2(map_size) * CELL * zoom / 2.0 + size / 2.0 - Vector2(80,80)
	pan = pan.clamp(-limit, limit)
func focus_point(world:Vector2):
	zoom=maxf(zoom,.8)
	pan=(Vector2(map_size)*.5-world)*CELL*zoom
	clamp_pan()
	queue_redraw()

func point_for(cell:Vector2i)->Vector2:
	for u in units:
		if u.pos==cell and not u.get("pending_arrival",false):return MonsterFX.center(u)
	return Vector2(cell)+Vector2.ONE*.5

func on_screen(point:Vector2)->bool:
	# Use the clipped battlefield itself at the current zoom, not the window.
	return Rect2(Vector2.ZERO,size).has_point(origin()+point*CELL*zoom)

func begin_flight(data:Dictionary):
	settle_step()
	fx=data
	fx.age=0.0
	if not fx.has("start"):fx.start=point_for(fx.from)
	if not fx.has("end"):fx.end=point_for(fx.pos)
	var target_visible:=false
	if fx.phase=="spell_fx":
		var spec=battle.Magic.ALL.get(fx.spell,{})
		# Fast/multi spells (Magic Missile, Scorching Ray, Fireball...) never
		# chase the projectile: lock on the target and let it streak in.
		# Only a single long shot (>=90 ft = 18 tiles) earns a tracer follow.
		fx.follow=false
		if fx.spell not in ["Magic Missile","Scorching Ray","Fireball"] and spec.get("hit",false) and spec.k=="damage" and fx.start.distance_to(fx.end)>=18.0:
			fx.follow=true
			fx.tint=spec.el if MonsterFX.PALETTE.has(spec.el) else "force"
		if fx.spell in ["Lightning Bolt","Sunbeam"]:
			for cell in fx.cells:
				var p=Vector2(cell)+Vector2.ONE*.5
				if fx.start.distance_to(p)>fx.start.distance_to(fx.end):fx.end=p
	if fx.get("spell","")=="Ice Storm":IceStorm.prepare(self,fx)
	# Decide once for this flight (90 ft rule, see monster_fx.gd).
	# Follow = smooth tracer keeping projectile ahead of centre.
	# Otherwise lock on the target/end and hold steady for the impact.
	if fx.get("follow",false):
		fx.follow_from=fx.start
		fx.follow_to=fx.end
		track_at(fx.start)
	else:
		fx.follow_from=fx.end
		fx.follow_to=fx.end
		track_at(fx.end)
	queue_redraw()

func finish_flight():
	if fx.get("follow",false):track_at(fx.end)
	if fx.has("storm") and fx.has("prior_zoom"):
		zoom=fx.prior_zoom
		pan=(Vector2(map_size)*.5-fx.end)*CELL*zoom
		clamp_pan()
	if fx.get("follow",false):track_at(fx.end)
	fx.clear()
	queue_redraw()

func age()->float:
	if fx.has("age"):return fx.age
	return float(Time.get_ticks_msec()-int(fx.get("started",Time.get_ticks_msec())))*fx.get("speed",1.0)/1000.0

# Token and camera sample the same world coordinate. The logical move is
# committed first so pathing, reactions and turn saves stay grid-aligned.
var walker := -1
var stride := 0.0
var stride_length := .1
var step_origin := Vector2.ZERO
var step_target := Vector2.ZERO
var moving_center := Vector2.ZERO

func track_at(point:Vector2):
	pan=(Vector2(map_size)*.5-point)*CELL*zoom
	clamp_pan()
	queue_redraw()

func track_actor(idx:int):
	if idx>=0 and idx<units.size():track_at(MonsterFX.center(units[idx]))

func follow_step(idx:int,previous:Vector2i,seconds:float):
	walker=idx
	stride=0.0
	stride_length=seconds
	step_target=MonsterFX.center(units[idx])
	step_origin=step_target+Vector2(previous-units[idx].pos)
	moving_center=step_origin
	track_at(moving_center)

func settle_step():
	if walker<0:return
	walker=-1
	if not fx.get("follow",false):track_at(step_target)

func _process(delta):
	if areas:
		areas.back().age+=delta
		queue_redraw()
	if pulse_index>=0:
		pulse_age+=delta
		if pulse_age>=.68:pulse_index=-1
		queue_redraw()
	# Match the timer's scaled clock, including while UI input is locked.
	if fx.has("age"):
		fx.age=minf(fx.duration,fx.age+delta*fx.get("speed",1.0))
		queue_redraw()
	if fx.get("follow",false):
		var k:float=clampf(age()/fx.duration,0,1)
		var tip:Vector2=MonsterFX.tip(fx,k)
		# Smooth lead: aim slightly ahead of the tip toward the target so both
		# the projectile and its destination stay framed; eases in at the end.
		var lead:Vector2=tip.lerp(fx.end,0.18)
		var target_point:Vector2=fx.get("follow_from",fx.start).lerp(lead,smoothstep(0.0,1.0,k))
		track_at(target_point)
		return
	if not active or not is_visible_in_tree():
		return
	if walker>=0:
		stride=minf(stride_length,stride+delta)
		moving_center=step_origin.lerp(step_target,stride/stride_length)
		track_at(moving_center)
		return
	if blooming>=0:
		if Time.get_ticks_msec()-bloom_ms>=870:blooming=-1
		queue_redraw()
	if gate_shake_ms>0 and Time.get_ticks_msec()-gate_shake_ms<560:
		queue_redraw()
	if gate_breach_ms>0 and Time.get_ticks_msec()-gate_breach_ms<2600:
		queue_redraw()
	if raging_token>=0:
		if Time.get_ticks_msec()-rage_started>=1150:raging_token=-1
		queue_redraw()
	if (battle and battle.SpellArt.moving(units)) or not fx.is_empty() or range_normal > 0 or spell_range > 0 or units.any(func(h):return h.get("focus",{}).get("spell","")=="Spirit Guardians"): queue_redraw()
	var mouse: Vector2 = get_local_mouse_position()
	var cell: Vector2i = Vector2i(((mouse-origin())/(CELL*zoom)).floor()) if Rect2(Vector2.ZERO,size).has_point(mouse) else Vector2i(-1,-1)
	if cell != hover:
		hover = cell
		queue_redraw()
	var direction := Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if direction != Vector2.ZERO:
		pan -= direction.normalized() * 480.0 * delta
		clamp_pan()
		queue_redraw()
func fit_map():
	zoom = clampf(minf((size.x-36.0)/(map_size.x*CELL),(size.y-36.0)/(map_size.y*CELL)),0.12,1.0)
	pan = Vector2.ZERO
	queue_redraw()
func focus_cell(cell: Vector2i):
	focus_point(point_for(cell))
func change_zoom(factor: float, point: Vector2):
	var world := (point - origin()) / zoom
	zoom = clampf(zoom * factor, 0.12, 2.5)
	pan = point - size / 2.0 + (Vector2(map_size) * CELL / 2.0 - world) * zoom
	clamp_pan()
	queue_redraw()
func _gui_input(event):
	if not active: return
	if event is InputEventMouseMotion:
		hover = Vector2i(((event.position - origin()) / (CELL * zoom)).floor())
		queue_redraw()
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT and (not targets.is_empty() or range_normal > 0 or spell_mode != ""):
			cancel_targeting.emit()
			accept_event()
			return
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			change_zoom(1.12, event.position)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			change_zoom(1.0 / 1.12, event.position)
		elif event.button_index == MOUSE_BUTTON_LEFT or event.button_index == MOUSE_BUTTON_RIGHT:
			var cell := Vector2i(((event.position - origin()) / (CELL * zoom)).floor())
			hover = cell
			if battle and not locked and event.button_index==MOUSE_BUTTON_LEFT and current>=0:
				var owner=units[current]
				if spell_mode=="" and not battle.targeting and owner.has("spirit") and owner.spirit.pos==cell:
					if battle.Spirit.available(battle,current):battle.Spirit.select(battle)
					else:battle.combat_note("Spiritual Weapon • Bonus action already spent.","status")
					accept_event()
					return
			var found := false
			for i in range(units.size()):
				if not units[i].get("banished",false) and not units[i].has("swallowed_by") and (units[i].hp > 0 or (units[i].hero and not units[i].get("dead",false))) and Rect2i(units[i].pos,Vector2i.ONE*int(units[i].get("footprint",1))).has_point(cell):
					found = true
					if not locked:
						if event.button_index == MOUSE_BUTTON_RIGHT: shortcut_attack.emit(i)
						elif event.double_click and target_prompt=="": picked.emit(i, true)
						else: attack_clicked.emit(i)
					break
			if not found and not locked and event.button_index == MOUSE_BUTTON_LEFT: tile_clicked.emit(cell)
		accept_event()
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size), Color('#101419'))
	var s := CELL * zoom
	var start := origin()
	# Gate shake is localized to the gate drawing in siege_height.gd;
	# the rest of the map (and camera) stays still.
	if fx.get("spell","")=="Fireball" or fx.get("profile",{}).get("form","")=="fireball":
		var kick:float=age()-MonsterFX.FIRE_FLIGHT
		if kick>0:start+=Vector2(sin(kick*112),cos(kick*84))*minf(s*.16,7)*exp(-kick*6)
	if fx.has("storm"):
		for impact in [.49,1.62]:
			var dt:float=age()-impact
			if dt>0:start+=Vector2(sin(dt*111),cos(dt*83))*minf(s*.12,6.0)*exp(-dt*10.0)
	var rock_regions=LargeRocks.regions(landscape.get("large_rocks",[]),landscape.get("cells",{}))
	var building_regions=TerrainArt.building_regions(landscape.get("cells",{}))
	building_regions.merge(OutdoorArt.tree_regions(landscape.get("large_trees",[]),landscape.get("cells",{})))
	for y in range(map_size.y):
		for x in range(map_size.x):
			var p := Vector2i(x,y)
			var r := Rect2(start + Vector2(p)*s, Vector2.ONE*s)
			if not r.intersects(Rect2(Vector2.ZERO,size)): continue
			var kind: String = terrain.get(p,'floor')
			var color := Color('#55564d') if (x+y)%2 == 0 else Color('#606056')
			if kind == 'wall': color = Color('#303944')
			if kind == 'river': color = Color('#326783')
			if kind == 'floor' and outdoors: color = Color('#52694c') if (x+y)%2 == 0 else Color('#5a7250')
			if kind=="floor" and not landscape.is_empty():color=Color(landscape.base).lightened(.045 if (x+y)%2==0 else 0.0)
			draw_rect(r,color)
			TerrainArt.floor_texture(self,r,landscape.get("visual_theme",landscape.get("kind","wild" if outdoors else "keep")),kind,landscape.get("cells",{}).get(p,kind))
			WildernessArt.background(self,r,p,landscape.get("visual_theme",landscape.get("kind","wild" if outdoors else "keep")),kind,landscape.get("cells",{}).get(p,kind),terrain)
			DungeonFloorArt.draw(self,r,p,landscape.get("visual_theme",landscape.get("kind","keep")),kind,landscape.get("cells",{}).get(p,kind))
			OutdoorArt.draw(self,r,p,landscape.get("visual_theme",landscape.get("kind","wild" if outdoors else "keep")),kind,landscape.get("cells",{}).get(p,kind))
			if kind=="arcane":
				draw_rect(r,Color("#493a7a"))
				draw_rect(r.grow(-3),Color("#a8e6ff"),false,2)
				draw_line(r.position,r.end,Color("#a8e6ff"),2)
			if objective_cells.has(p):
				draw_rect(r.grow(-2),Color("#ffd56e"),false,3)
				draw_arc(r.get_center(),s*0.3,0,TAU,24,Color("#ffda83"),2)
			if kind!="wall" and kind!="river" and not OutdoorArt.THEMES.has(landscape.get("visual_theme",landscape.get("kind",""))) and not DungeonFloorArt.THEMES.has(landscape.get("visual_theme",landscape.get("kind",""))):TerrainArt.ground(self,r,p,landscape.get("kind","wild" if outdoors else "keep"))
			var object_kind:String=landscape.get("cells",{}).get(p,kind)
			if kind=="river" and object_kind not in ["pit","chasm"]:TerrainArt.water(self,r,p)
			if not RiverCrossings.draw(self,r,p,object_kind,landscape.get("visual_theme",landscape.get("kind","wild")),landscape.get("bridge_style",0),building_regions) and not LargeRocks.draw(self,r,p,rock_regions) and not WildernessArt.prop(self,r,p,landscape.get("visual_theme",landscape.get("kind","wild" if outdoors else "keep")),object_kind,terrain,building_regions) and not TerrainArt.indoor(self,r,p,object_kind,landscape.get("visual_theme",landscape.get("kind","keep")),landscape.get("cells",{}),terrain,building_regions) and not TerrainArt.rural(self,r,p,object_kind,landscape.get("cells",{}),building_regions) and not TerrainArt.prop(self,r,object_kind):
				if kind == 'wall':
					draw_line(r.position+Vector2(0,s/2),r.position+Vector2(s,s/2),Color('#78818a'),1)
					draw_line(r.position+Vector2(s/2,0),r.position+Vector2(s/2,s/2),Color('#78818a'),1)
				elif kind == 'barrel':
					draw_circle(r.get_center(),s*.39,Color('#785636'))
					draw_circle(r.get_center(),s*.33,Color('#ba9160'),false,2)
					draw_line(r.get_center()+Vector2(-s*.26,0),r.get_center()+Vector2(s*.26,0),Color('#493727'),2)
				elif kind == 'well':
					draw_circle(r.get_center(),s*.45,Color('#97988e'))
					draw_circle(r.get_center(),s*.31,Color('#26333b'))
					draw_line(r.position+Vector2(s*.12,s*.22),r.position+Vector2(s*.88,s*.22),Color('#ad8453'),3)
				elif kind == 'bookcase':
					draw_rect(r.grow(-s*.09),Color('#705239'))
					for j in range(5): draw_rect(Rect2(r.position+Vector2(s*(.15+j*.14),s*.19),Vector2(s*.1,s*.62)),[Color('#a36b53'),Color('#b6aa72'),Color('#647e78')][j%3])
				elif kind == 'rubble':
					for j in range(5): draw_circle(r.position+Vector2(s*(.17+j*.14),s*(.3+sin(j*2.1)*.18)),s*.09,Color('#a8a298'))
				elif kind == 'table':
					draw_rect(r.grow(-s*0.12),Color('#825b38'))
					draw_rect(r.grow(-s*0.12),Color('#c19a66'),false,2)
				elif kind == 'tree':
					draw_circle(r.get_center(),s*.42,Color('#28482d'))
					draw_circle(r.get_center(),s*.17,Color('#806043'))
				elif kind == 'boulder':
					draw_circle(r.get_center(),s*.38,Color('#858b84'))
					draw_circle(r.get_center(),s*.38,Color('#535950'),false,2)
				if not landscape.is_empty() and landscape.cells.has(p) and not objective_cells.has(p):surface(r,landscape.cells[p])
			draw_rect(r,Color(.15,.17,.18,.32) if landscape.has("authored_arena") else Color('#262b2e'),false,1)
	if landscape.get("authored_arena","")=="morkoth_crew":
		preload("res://campaigns/stormking/battlefields.gd").draw_hull(self,start,s,terrain,map_size)
	preload("res://siege_height.gd").draw(self,start,s)
	preload("res://destructibles.gd").draw(self,start,s)
	if range_normal > 0 and current >= 0 and current < units.size():
		draw_range_overlay(start,s)
	if spell_range > 0 and current >= 0 and current < units.size():
		var center: Vector2i = units[current].pos
		for y in range(maxi(0,center.y-int(spell_range/5.0)),mini(map_size.y,center.y+int(spell_range/5.0)+1)):
			for x in range(maxi(0,center.x-int(spell_range/5.0)),mini(map_size.x,center.x+int(spell_range/5.0)+1)):
				var r := Rect2(start+Vector2(x,y)*s,Vector2.ONE*s)
				draw_rect(r,Color(.55,.3,.9,.09))
				if maxi(absi(x-center.x),absi(y-center.y)) == int(spell_range/5.0): draw_rect(r,Color(.7,.45,1,.6),false,2)
	for p in vines:
		var r := Rect2(start+Vector2(p)*s,Vector2.ONE*s)
		draw_rect(r,Color(.2,.6,.16,.32))
		for j in range(3):
			var points := PackedVector2Array()
			for k in range(7): points.append(r.position+Vector2(float(k)/6*s,s*(.2+j*.26+.08*sin(k*1.9+j))))
			draw_polyline(points,Color('#76bd49'),maxf(1,s*.045))
	for p in fog:
		var r := Rect2(start+Vector2(p)*s,Vector2.ONE*s)
		draw_rect(r,Color(.7,.78,.82,.42))
	for p in spell_cells:
		var tint=Color(.14,.95,.81,.26) if battle and battle.Spirit.aiming(battle) else Color(.55,.28,.9,.19)
		draw_rect(Rect2(start+Vector2(p)*s,Vector2.ONE*s).grow(-2),tint)
	if spell_cells.has(hover):
		if wizard_preview.is_valid() and target_prompt=="":
			for c in wizard_preview.call(hover):
				if c.x >= 0 and c.y >= 0 and c.x < map_size.x and c.y < map_size.y: draw_rect(Rect2(start+Vector2(c)*s,Vector2.ONE*s).grow(-2),Color(.8,.45,1,.45))
				if danger and lens and lens.area:
					var k=battle.occupant(c)
					if k>=0 and units[k].hero and lens.area.marked.get(k,"")=="inside":
						draw_rect(Rect2(start+Vector2(c)*s,Vector2.ONE*s).grow(-2),Color("#ff5d37"),false,4)
			draw_rect(Rect2(start+Vector2(hover)*s,Vector2.ONE*s).grow(-2),Color(.95,.84,.45,.85),false,2)
	for p in reachable:
		var r := Rect2(start + Vector2(p)*s, Vector2.ONE*s).grow(-2)
		draw_rect(r,Color(0.35,0.8,0.45,0.22))
		draw_rect(r,Color(0.55,0.9,0.55,0.6),false,1)
		var warning=movement_warning(p)
		if warning:
			var alert=Color("#ff7962") if warning.danger else Color("#ffc169")
			draw_rect(r,Color(alert,.25))
			draw_rect(r,alert,false,2)
			if s>=20:draw_string(ThemeDB.fallback_font,r.position+Vector2(3,15),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,15,alert)
	if reachable.has(hover):
		for p in reachable[hover].path:
			draw_circle(start+(Vector2(p)+Vector2(0.5,0.5))*s,4,Color('#d8ef9a'))
	if battle:
		battle.SpellArt.ground(self,battle,start,s)
		battle.Zones.draw(self,start,s)
		battle.Feral.Zones.draw(self,start,s)
	if areas:battle.Aoe.floor_fx(self,areas.back(),start,s)
	var font := ThemeDB.fallback_font
	for i in range(units.size()):
		var u: Dictionary = units[i]
		if u.hp <= 0 and (not u.hero or u.get("dead",false)) and fx.get("fallen",-1) != i: continue
		var tile_size: float = s*float(u.get("footprint",1))
		var center := start + Vector2(u.pos)*s+Vector2.ONE*tile_size*.5
		if walker==i:center=start+moving_center*s
		var color: Color = Color({"Fighter":"#327aab","Wizard":"#8555ba","Ranger":"#398553","Rogue":"#697581","Cleric":"#b68e3c","Paladin":"#567799","Barbarian":"#ae5140","Bard":"#a04877","Druid":"#538036","Monk":"#2f9693","Sorcerer":"#b64b29","Warlock":"#714794"}.get(str(u.get("class","Fighter")),"#327aab")) if u.hero else Color("#a34442")
		if u.get("banished",false) or u.has("swallowed_by") or u.get("waiting_outside",false):continue
		if battle and battle.Charms.dancing(u):center+=Vector2(sin(Time.get_ticks_msec()*.009),-absf(sin(Time.get_ticks_msec()*.009)))*tile_size*.115
		if u.get("shielded",false):draw_arc(center,tile_size*.53,0,TAU,48,Color("#72e6ff"),2.0,true)
		if i==pulse_index:draw_trigger(center,tile_size)
		if i==blooming:
			var phase=clampf((Time.get_ticks_msec()-bloom_ms)/870.0,0,1)
			for k in 19:
				var direction=Vector2.from_angle(k*TAU/19.0+phase*3.6)
				var tip=center+direction*tile_size*(.28+.5*phase)+Vector2.UP*phase*tile_size*.45
				var ink=Color("#8ceda7") if k%2 else Color("#f3e6ac")
				ink.a=sin(phase*PI)
				draw_colored_polygon(PackedVector2Array([tip,tip+direction.rotated(.42)*8,tip+direction*14,tip+direction.rotated(-.42)*8]),ink)
		if i==raging_token and u.hp>0:
			var t=clampf((Time.get_ticks_msec()-rage_started)/1150.0,0,1)
			var intensity=sin(pow(t,.68)*PI)
			center+=Vector2(sin(102*t),cos(79*t)*.55)*tile_size*.102*intensity
			tile_size*=1+.19*intensity
			color=color.lerp(Color("#ff481c"),intensity)
			for j in 3:
				var wave=clampf(t*1.65-j*.28,0,1)
				draw_arc(center,tile_size*(.36+wave*.58),0,TAU,44,Color(1,.31,.07,(1-wave)*intensity),3,true)
			for j in 18:
				var dir=Vector2.from_angle(j*TAU/18+.14*sin(j*16.0))
				var spark=center+dir*tile_size*(.43+fposmod(t+j*.21,1)*.46)
				draw_line(spark,spark+dir*tile_size*.13,Color(1,.72,.19,intensity),2,true)
		if u.hp == 0: color = Color("#657078")
		if i == current:
			draw_rect(Rect2(center-Vector2.ONE*tile_size*.48,Vector2.ONE*tile_size*.96),Color(0.45,1.0,0.52,0.28))
			draw_circle(center,tile_size*.49,Color(0.4,1.0,0.45,0.25))
		if targets.has(i): draw_arc(center,tile_size*.46,0,TAU,48,Color('#69edc3') if target_prompt!='' else Color('#ff9b63'),4,true)
		if i in selected_targets:draw_arc(center,tile_size*.39,0,TAU,48,Color('#fff1a1'),5,true)
		draw_circle(center+Vector2(2,3),tile_size*0.38,Color('#171a1d'))
		draw_circle(center,tile_size*0.37,color.darkened(0.45) if u.get('hidden',false) else color)
		var portrait: Texture2D = portraits[i] if i < portraits.size() else null
		if portrait != null:
			var tint := Color("#606673") if u.hp == 0 else (Color("#8b9baf") if u.get("hidden",false) else Color.WHITE)
			var bounds := Rect2(center-Vector2.ONE*tile_size*.37,Vector2.ONE*tile_size*.74)
			if u.get("spell_invisible",false):tint.a=.30
			draw_texture_rect(portrait,bounds,false,tint)
			var rim := Color("#77c8df") if u.hero else Color("#ed6351")
			draw_arc(center,tile_size*.355,0,TAU,56,rim,maxf(1.65,tile_size*.038),true)
		if battle:battle.SpellArt.token(self,battle,u,center,tile_size,portrait)
		if u.get('dodging',false): draw_arc(center,tile_size*.42,0,TAU,48,Color('#81c9ff'),2,true)
		if i == current: draw_arc(center,tile_size*0.46,0,TAU,48,Color('#a9ff89'),maxf(3,tile_size*.08),true)
		draw_arc(center,tile_size*0.38,0,TAU,48,Color('#efd18a') if i == selected else Color('#e5e3d8'),3 if i == selected else 1.5,true)
		if portrait == null and not u.get("chaos_goat",false) and not u.get("chaos_plant",false):
			var label := str(u.name).get_slice(' ',0).left(1) + str(u.name).get_slice(' ',1).left(1) if u.hero else str(u.name).left(1)
			var fs := maxi(8,int(tile_size*0.34))
			var tw := font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
			draw_string(font,center+Vector2(-tw/2,-tile_size*.04),label,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color.WHITE)
		draw_rect(Rect2(center+Vector2(-tile_size*.31,tile_size*.40),Vector2(tile_size*.62,4)),Color('#242b2b'))
		draw_rect(Rect2(center+Vector2(-tile_size*.31,tile_size*.40),Vector2(tile_size*.62*float(u.hp)/maxf(1.0,float(u.max_hp)),4)),Color('#91c77b'))

		var hp_label := "%d/%d" % [u.hp,u.max_hp]
		var hp_size := maxi(8,int(tile_size*.21))
		var hp_width := font.get_string_size(hp_label,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size).x
		var hp_pos := center+Vector2(-hp_width/2,tile_size*.30)
		draw_rect(Rect2(hp_pos+Vector2(-2,-hp_size),Vector2(hp_width+4,hp_size+3)),Color('#182229'))
		draw_string(font,hp_pos,hp_label,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size,Color.WHITE)
		var temp=int(u.get("buffer",0))
		if temp>0:
			var text="+%d T"%temp
			var width=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size).x
			var pos=center+Vector2(-width*.5,tile_size*.60)
			draw_rect(Rect2(pos+Vector2(-3,-hp_size),Vector2(width+6,hp_size+3)),Color("#173b47"))
			draw_string(font,pos,text,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size,Color("#8de8f2"))

		if areas:battle.Aoe.token(self,areas.back(),i,center,tile_size)
		if battle:Effects.badges(self,Effects.list(battle,i),center,tile_size,font)
	preload("res://siege_height.gd").draw_gate_hp(self,start,s)
	if battle:battle.Spirit.paint(self,battle,start,s)
	if not fx.is_empty():
		var c: Vector2 = start + (Vector2(fx.pos)+Vector2(0.5,0.5))*s
		for unit in units:
			if unit.pos == fx.pos and int(unit.get("footprint",1)) > 1:
				c = start+(Vector2(unit.pos)+Vector2.ONE*float(unit.footprint)*.5)*s
				break
		var gold := Color('#f5d18b')
		var elapsed: float = age()
		if fx.phase == 'monster_fx':
			MonsterFX.paint(self,fx,start,s,elapsed)
		elif fx.phase == 'spell_fx':
			draw_spell_fx(start,s,elapsed)
		elif fx.phase=='heal_roll':
			c.y -= s*.65
			c = c.clamp(Vector2(85,100),Vector2(maxf(85,size.x-85),maxf(100,size.y-55)))
			var value: int = int(fx.roll)
			if fx.rolling: value = 1+posmod(int(elapsed*24)*7,int(fx.max_roll))+int(fx.bonus)
			roll_box(font,c+Vector2(0,-15),value,fx.rolling,elapsed,1.0)
			draw_string(font,c+Vector2(-75,-48),'HEALING',HORIZONTAL_ALIGNMENT_CENTER,150,16,gold)
		elif fx.phase in ['damage','heal']:
			var fade: float = 1.0-smoothstep(.35,.65,elapsed)
			var loc: Vector2 = (c+Vector2(-60,-s*.25-elapsed*65)).clamp(Vector2(4,50),Vector2(maxf(4,size.x-124),maxf(50,size.y-8)))
			draw_string(font,loc+Vector2(2,2),str(fx.text),HORIZONTAL_ALIGNMENT_CENTER,120,32,Color(0,0,0,fade))
			draw_string(font,loc,str(fx.text),HORIZONTAL_ALIGNMENT_CENTER,120,32,Color(.35,1,.45,fade) if fx.phase == 'heal' else Color(1,.22,.22,fade))
		elif fx.phase == 'death':
			c = c.clamp(Vector2(80,85),Vector2(maxf(80,size.x-80),maxf(85,size.y-30)))
			draw_circle(c+Vector2(0,-10),18,Color('#e8e0cf'))
			draw_rect(Rect2(c+Vector2(-10,0),Vector2(20,13)),Color('#e8e0cf'))
			draw_circle(c+Vector2(-7,-11),5,Color('#222a30'))
			draw_circle(c+Vector2(7,-11),5,Color('#222a30'))
			draw_string(font,c+Vector2(-75,-36),'DEFEATED',HORIZONTAL_ALIGNMENT_CENTER,150,17,gold)
		else:
			var msg: String = str(fx.text)
			var w: float = font.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+24
			var pos: Vector2 = (c-Vector2(w/2,s*.75+34)).clamp(Vector2(4,40),Vector2(maxf(4,size.x-w-4),maxf(40,size.y-40)))
			draw_rect(Rect2(pos,Vector2(w,34)),Color('#17232f'))
			draw_rect(Rect2(pos,Vector2(w,34)),gold,false,2)
			draw_string(font,pos+Vector2(0,23),msg,HORIZONTAL_ALIGNMENT_CENTER,int(w),17,gold)
	# Ground weapons remain visible above the token layer.
	for cell in ground_items:
		var icon_pos: Vector2 = start + (Vector2(cell)+Vector2(.78,.76))*s
		var radius: float = maxf(5.0,s*.17)
		draw_circle(icon_pos,radius,Color('#24211c'))
		draw_arc(icon_pos,radius,0,TAU,20,Color('#f0ce87'),1.2)
		if ground_items[cell]:preload("res://weapon_art.gd").ground(self,icon_pos,radius,str(ground_items[cell][0]))
	# Fixed HUD, independent of map zoom and pan.
	var readout: String = 'CURSOR • Outside map'
	if hover.x >= 0 and hover.y >= 0 and hover.x < map_size.x and hover.y < map_size.y:
		var kind: String = terrain.get(hover,'floor')
		readout = 'X %02d  Y %02d  |  %s — %s' % [hover.x+1,hover.y+1,str(landscape.get("cells",{}).get(hover,kind)).to_upper(),'DIFFICULT TERRAIN (10 FT / SQUARE)' if kind == 'rubble' else ('PASSABLE' if kind == 'floor' else 'IMPASSABLE')]
		if battle:readout+=preload("res://siege_height.gd").describe(battle,hover)
		if battle:
			var obj_status:String=preload("res://destructibles.gd").status(battle,hover)
			if obj_status!="":readout+=" | "+obj_status
		if vines.has(hover): readout += ' | ENTANGLE — DIFFICULT TERRAIN (10 FT / SQUARE)'
		if kind in ['table','barrel','well']: readout += ' | HALF COVER +2 AC / DEX SAVE'
		if kind in ['tree','boulder','bookcase']:readout+=' | +5 AC DIRECTLY BEHIND • +2 AC OTHERWISE'
		if ground_items.has(hover): readout += " | GROUND: " + ", ".join(ground_items[hover]) + " (walk over to collect)"
	notices.set_readout(readout)
	if range_normal > 0:
		draw_range_legend()
		if current >= 0 and current < units.size(): draw_sight_preview(start,s)
	elif spell_range > 0 and current >= 0 and current < units.size(): draw_sight_preview(start,s)

	if battle:battle.SpellArt.prompt(self,battle)

func roll_box(font: Font, center: Vector2, value: int, rolling: bool, elapsed: float, alpha: float, critical: bool = false):
	var r := Rect2(center-Vector2(22,22),Vector2(44,44))
	draw_rect(r,Color(.07,.12,.17,alpha))
	draw_rect(r,Color(.96,.82,.55,alpha),false,2)
	var offset: float = (fmod(elapsed*22,1.0)-.5)*14.0 if rolling else 0.0
	draw_string(font,center+Vector2(-21,8+offset),str(value),HORIZONTAL_ALIGNMENT_CENTER,42,24,Color(.55,1,.35,alpha) if critical else Color(1,1,1,alpha))

func draw_range_overlay(start: Vector2, s: float):
	var center_cell: Vector2i = units[current].pos
	var normal_cells: int = floori(float(range_normal)/5.0)
	var long_cells: int = floori(float(range_long)/5.0)
	var normal_color := Color("#67dfd0")
	var long_color := Color("#f5ad59")
	for y in range(map_size.y):
		for x in range(map_size.x):
			var p := Vector2i(x,y)
			var dist: int = maxi(absi(p.x-center_cell.x),absi(p.y-center_cell.y))
			if dist > long_cells: continue
			var r := Rect2(start+Vector2(p)*s,Vector2.ONE*s)
			var tint: Color = normal_color if dist <= normal_cells else long_color
			tint.a = 0.08 if dist <= normal_cells else 0.13
			draw_rect(r,tint)
	# True distance boundaries, not artificial outlines along the edge of a small map.
	for radius in [long_cells,normal_cells]:
		var col: Color = normal_color if radius == normal_cells else long_color
		var bounds := Rect2(start+Vector2(center_cell-Vector2i(radius,radius))*s,Vector2.ONE*s*(2*radius+1))
		var map_rect := Rect2(start,Vector2(map_size)*s)
		var left: float = maxf(bounds.position.x,map_rect.position.x)
		var right: float = minf(bounds.end.x,map_rect.end.x)
		var top: float = maxf(bounds.position.y,map_rect.position.y)
		var bottom: float = minf(bounds.end.y,map_rect.end.y)
		if bounds.position.y >= map_rect.position.y: draw_line(Vector2(left,top),Vector2(right,top),col,3,true)
		if bounds.end.y <= map_rect.end.y: draw_line(Vector2(left,bottom),Vector2(right,bottom),col,3,true)
		if bounds.position.x >= map_rect.position.x: draw_line(Vector2(left,top),Vector2(left,bottom),col,3,true)
		if bounds.end.x <= map_rect.end.x: draw_line(Vector2(right,top),Vector2(right,bottom),col,3,true)

func draw_range_legend():
	var f := ThemeDB.fallback_font
	var origin_point := Vector2(12,maxf(8,size.y-82))
	draw_rect(Rect2(origin_point,Vector2(320,68)),Color("#15232b"))
	draw_rect(Rect2(origin_point,Vector2(320,68)),Color("#627782"),false,1)
	draw_string(f,origin_point+Vector2(12,20),"RANGED TARGETING",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#e7c783"))
	draw_string(f,origin_point+Vector2(12,40),"Normal: 0–%d ft"%range_normal,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#67dfd0"))
	draw_string(f,origin_point+Vector2(12,58),"Long: >%d–%d ft (disadvantage)"%[range_normal,range_long],HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#f5ad59"))

func draw_sight_preview(start: Vector2,s: float):
	var mouse: Vector2 = get_local_mouse_position()
	if not active or not Rect2(Vector2.ZERO,size).has_point(mouse): return
	if hover.x < 0 or hover.y < 0 or hover.x >= map_size.x or hover.y >= map_size.y: return
	var from_cell: Vector2i = units[current].pos
	if hover == from_cell: return
	var a: Vector2 = start+(Vector2(from_cell)+Vector2(.5,.5))*s
	var b: Vector2 = start+(Vector2(hover)+Vector2(.5,.5))*s
	var distance: int = maxi(absi(hover.x-from_cell.x),absi(hover.y-from_cell.y))*5
	var clear: bool = bool(sight_test.call(from_cell,hover)) if sight_test.is_valid() else true
	if terrain.get(hover,"") == "wall": clear = false
	var cover: int = int(cover_test.call(from_cell,hover)) if clear and cover_test.is_valid() else 0
	var col := Color("#67dfd0")
	var status: String = "CLEAR"
	if not clear:
		col = Color("#ff7770")
		status = "BLOCKED — WALL"
	elif distance > (spell_range if spell_range > 0 else range_long):
		col = Color("#ff7770")
		status = "OUT OF RANGE"
	elif spell_range == 0 and distance > range_normal:
		col = Color("#f5ad59")
		status = "LONG RANGE — DISADVANTAGE"
	if spell_range > 0 and distance <= spell_range and clear and not spell_cells.has(hover):
		status = "NO VALID TARGET"
		col = Color("#ff7770")
	if clear and fog_test.is_valid() and fog_test.call(from_cell,hover):
		status += " | FOG"
		col = Color("#b0b9cf")
	if clear and cover > 0:
		if distance <= (spell_range if spell_range > 0 else range_long): col = Color("#f5ad59")
		status += " | THREE-QUARTERS COVER +5 AC" if cover==5 else " | HALF COVER +%d AC"%cover
	if target_prompt!="" and battle and battle.MapTargets.active(battle):
		var recipient=battle.occupant(hover)
		if recipient>=0:distance=battle.unit_distance(current,recipient,from_cell,units[recipient].pos)
		var eligible=battle.map_selector.valid(recipient)
		status="ELIGIBLE • click token" if eligible else ("OUT OF RANGE" if spell_range>0 and distance>spell_range else "NO ELIGIBLE TARGET")
		col=Color("#69edc3") if eligible else Color("#ff7770")
	draw_line(a,b,Color(0,0,0,.75),5,true)
	draw_dashed_line(a,b,col,2.5,8,true)
	draw_circle(b,5,col,false,2,true)
	var font := ThemeDB.fallback_font
	var text: String = "%d ft | %s"%[distance,status]
	var width: float = font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x+16
	var loc: Vector2 = (b+Vector2(12,-30)).clamp(Vector2(5,40),Vector2(maxf(5,size.x-width-5),maxf(40,size.y-30)))
	draw_rect(Rect2(loc,Vector2(width,25)),Color("#15232b"))
	draw_rect(Rect2(loc,Vector2(width,25)),col,false,1)
	draw_string(font,loc+Vector2(8,17),text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,col)

func _get_tooltip(at_position: Vector2) -> String:
	var cell := Vector2i(((at_position-origin())/(CELL*zoom)).floor())
	var lines=[]
	if battle:
		for i in units.size():
			if units[i].has("spirit") and units[i].spirit.pos==cell:lines.append(battle.Spirit.tip(battle,i))
	if battle and current>=0 and current<units.size() and reachable.has(cell):
		if units[current].hidden:
			var warning=battle.Stealth.route_warning(battle,current,reachable[cell].path)
			lines.append(warning if warning!="" else "Hidden • Moving here keeps your Stealth check.")
		elif battle.Stealth.blocker(battle,current,cell)=="":
			lines.append("Concealed • You can attempt Hide here (Stealth DC 15).")
	if spell_cells.has(cell) and spell_mode!="":
		lines.append(spell_mode+(" • Click to select or toggle this token." if target_prompt!="" else " • Click to confirm this target.")+" Right-click or Esc to cancel.")
		if target_prompt=="" and battle and current>=0 and units[current].hidden and battle.spell_payment=="index":
			var caster=units[current]
			var note=battle.Stealth.spell_warning(caster,spell_mode,caster.get("cast_meta",""))
			if note!="":lines.append(note)
	for j in units.size():
		var u=units[j]
		if u.get("banished",false) or u.get("pending_arrival",false) or (u.hp<=0 and (not u.hero or u.get("dead",false))):continue
		if not Rect2i(u.pos,Vector2i.ONE*int(u.get("footprint",1))).has_point(cell):continue
		lines.append((("Click to select • " if target_prompt!="" else "Click to attack ") if j in targets else "")+u.name)
		if battle and battle.TempHP.value(u)>0:lines.append("Temporary HP: %d — absorbs damage before HP."%battle.TempHP.value(u))
		if target_prompt=="" and battle and current>=0 and j in targets and units[current].hidden:
			lines.append("Your first attack roll ends Hidden, hit or miss.")
		if battle:
			var states=Effects.list(battle,j)
			if states:lines.append(Effects.text(states))
		break
	if battle:
		var zone=battle.Zones.hint(battle,cell)
		if zone!="":lines.append(zone)
	if vines.has(cell):lines.append("Entangle vines — difficult terrain: 10 ft per square, 15 ft crawling.")
	if ground_items.has(cell):lines.append("Ground: " + ", ".join(ground_items[cell]) + " — walk over to collect into backpack.")
	return "\n".join(lines)

func draw_spell_fx(start: Vector2, s: float, elapsed: float):
	var a:Vector2=start+fx.start*s
	var b:Vector2=start+fx.end*s
	var spell: String = fx.spell
	var t: float = clampf(elapsed/float(fx.duration),0.0,1.0)
	if battle and battle.SpellArt.spell(self,battle,a,b,s,spell,t):return
	if spell=="Ice Storm":
		IceStorm.draw(self,fx,start,s,elapsed)
		return
	if spell=="Fireball":
		detonation(a,b,s,t)
		return
	if fx.has("tint"):
		var colors=MonsterFX.PALETTE[fx.tint]
		var dest=start+MonsterFX.tip(fx,1.0)*s
		var c=Color(colors[0])
		var h=Color(colors[1])
		if t<.81:MonsterFX.missile(self,a,dest,s,t,c,h,fx.tint,"bolt")
		if fx.hit and t>.73:MonsterFX.spark(self,dest,s,(t-.73)/.27,c,h,fx.tint)
		return
	if spell in MonsterFX.RAYS:
		var hue:Color={"Eldritch Blast":Color("#af69ff"),"Disintegrate":Color("#5aff94"),"Sunbeam":Color("#ffbe39")}.get(spell,Color("#56abfc"))
		var endpoints:Array=[b]
		if spell=="Chain Lightning":
			for cell in fx.cells.slice(1):endpoints.append(start+(Vector2(cell)+Vector2.ONE*.5)*s)
		for dest in endpoints:
			var src:Vector2=a if dest==endpoints[0] else b
			if src==b and t<.46:continue
			var endpoint:Vector2=src.lerp(dest,MonsterFX.travel(fx,t) if src==a else minf(1,(t-.46)/.25))
			var prev:Vector2=src
			for j in range(1,25):
				var pt:Vector2=src.lerp(endpoint,j/24.0)
				if j<24 and spell!="Sunbeam":pt+=Vector2.from_angle(j*93+floor(t*14)*17)*s*.15
				draw_line(prev,pt,Color(hue,.38*(1-t)),s*.30,true)
				draw_line(prev,pt,Color(hue,1-t),s*.13,true)
				draw_line(prev,pt,Color(1,1,1,1-t),s*.052,true)
				prev=pt
			draw_circle(endpoint,s*.65*sin(PI*t),Color(hue,.55*(1-t)))
		return
	var z: float = clampf(s/48.0,.55,2.0)
	var direction: Vector2 = (b-a).normalized()
	if direction == Vector2.ZERO: direction = Vector2.RIGHT
	var side: Vector2 = direction.orthogonal()
	var fade: float = 1.0-t
	if spell=="Flame Bolt":spell="Fire Bolt"
	if spell in ["Magic Bolt","Magicbolt"]:spell="Magic Missile"
	if spell in ["Fire Bolt","Magic Missile","Scorching Ray","Ray of Frost","Shocking Grasp"]:
		var end: Vector2 = b if fx.hit else b+side*s*.5
		var point: Vector2 = start+MonsterFX.tip(fx,t)*s
		if spell == "Fire Bolt":
			for j in range(9):
				var f: float = float(j)/9.0
				var trail: Vector2 = point-direction*f*42*z+side*sin(j*2.1+t*24.0)*f*7*z
				draw_circle(trail,(10.0-f*7.0)*z,Color(1,.25+f*.5,.04,.8*(1-f)))
			draw_circle(point,6*z,Color('#fff2a3'))
		elif spell == "Magic Missile":
			draw_line(point-direction*30*z,point,Color(.55,.3,1,.55),8*z,true)
			draw_circle(point,12*z,Color(.55,.35,1,.23))
			draw_circle(point,6*z,Color('#e7d6ff'))
		elif spell == "Scorching Ray":
			draw_line(a,point,Color(1,.18,.04,.35),12*z,true)
			draw_line(a,point,Color('#ffb04b'),4*z,true)
			draw_line(a,point,Color('#fff4b3'),1.5*z,true)
		elif spell == "Ray of Frost":
			draw_line(a,point,Color(.2,.75,1,.3),9*z,true)
			draw_line(a,point,Color('#d1faff'),3*z,true)
			for j in range(6):
				var d: Vector2 = Vector2.from_angle(j*TAU/6.0+t*2.0)
				draw_line(point,point+d*13*z,Color('#9deaff'),2*z,true)
		else:
			for j in range(3):
				var points := PackedVector2Array([a])
				for k in range(1,9):
					points.append(a.lerp(end,k/9.0)+side*sin(k*4.2+j*2.1+t*38)*9*z)
				points.append(end)
				draw_polyline(points,Color(.35,.55,1,.75),4*z,true)
				draw_polyline(points,Color('#f0f8ff'),1.3*z,true)
		if t>.78:
			draw_arc(end,(8+20*(t-.78)/.22)*z,0,TAU,32,Color(1,1,1,fade*3),2*z,true)
		return
	var color := Color('#a8e6a0')
	match spell:
		"Fear","Banishment","Blindness/Deafness":color=Color("#ba89ff")
		"Shillelagh","Grease":color=Color("#b8bd65")
		"Wall of Fire","Heat Metal","Fire Shield":color=Color("#ff8d39")
		"Slow","Mirror Image","Globe of Invulnerability","Greater Invisibility":color=Color("#76d9ff")
		"Irresistible Dance","Hideous Laughter":color=Color("#ec94eb")
		"Spirit Guardians","Command","Death Ward":color=Color("#ffd980")
		"Hex","Dissonant Whispers":color=Color("#cd7cfa")
		"Hold Person","Hold Monster":color=Color("#67e5e3")
		"Sleep":color=Color("#a6afff")
		"Spike Growth":color=Color("#deb368")
		"Dispel Magic":color=Color("#9ddafe")
		"Hypnotic Pattern":color=Color.from_hsv(t,.6,1)
		"Burning Hands", "Fire Breath": color = Color('#ff722e')
		"Lightning Breath": color = Color('#8edaff')
		"Poison Breath": color = Color('#9cd348')
		"Thunderwave": color = Color('#a5c9ff')
		"Shatter": color = Color('#d6b6ff')
		"Mage Armor": color = Color('#83b7ff')
		"Cure Wounds": color = Color('#70ff9e')
		"Longstrider": color = Color('#e9d47c')
		"Entangle": color = Color('#8dda42')
		"Fog Cloud": color = Color('#c9d9e4')
		"Hunter’s Mark": color = Color('#ffbf56')
	if not fx.cells.is_empty():
		for cell in fx.cells:
			var c: Vector2 = start+(Vector2(cell)+Vector2(.5,.5))*s
			if spell=="Hypnotic Pattern":
				color=Color.from_hsv(fposmod(t+cell.x*.11+cell.y*.08,1.0),.72,1)
				for k in 3:
					var turn_=t*TAU+TAU*k/3.0
					draw_arc(c+Vector2.from_angle(turn_)*s*.18,s*.22,turn_,turn_+PI*1.65,24,Color(color,fade),maxf(1,s*.04),true)
			if spell=="Sleep":
				var moon=c+Vector2(0,-t*.42)*s
				draw_arc(moon,s*.24,.3,4.29,24,Color("#e6dcff",fade),maxf(1,s*.10),true)
			draw_circle(c,s*.48*sin(t*PI),Color(color.r,color.g,color.b,.35*fade))
			if spell in ["Burning Hands","Fire Breath","Poison Breath","Lightning Breath"]:
				for j in range(3):
					var q: Vector2 = c+Vector2((j-1)*s*.18,-t*s*.3)
					draw_line(q+Vector2(0,s*.2),q-Vector2(0,s*.25),Color(color.r,color.g,color.b,fade),4*z,true)
			elif spell == "Shatter":
				for j in range(5):
					var d: Vector2 = Vector2.from_angle(j*TAU/5.0+t)
					draw_line(c+d*s*.12,c+d*s*.48*t,Color(color.r,color.g,color.b,fade),2*z,true)
	var radius: float = (12.0+34.0*t)*z
	if spell == "Thunderwave":
		for j in range(3): draw_arc(a,(15+65*t+j*13)*z,direction.angle()-PI*.65,direction.angle()+PI*.65,40,Color(color.r,color.g,color.b,fade),3*z,true)
	elif spell == "Entangle":
		for y in range(4):
			for x in range(4):
				var c: Vector2 = b+Vector2(x,y)*s
				var vine := PackedVector2Array()
				for j in range(9): vine.append(c+Vector2(sin(j*1.7+t*5)*s*.22,(.4-j/10.0*t)*s))
				draw_polyline(vine,color,3*z,true)
	elif spell == "Fog Cloud":
		for j in range(18):
			var c: Vector2 = b+Vector2.from_angle(j*2.4)*s*t*(j%5)*.8
			draw_circle(c,s*(.3+t*.65),Color(.75,.83,.88,.13))
	elif spell == "Hunter’s Mark":
		draw_arc(b,radius,0,TAU,48,color,2*z,true)
		for j in range(4):
			var d: Vector2 = Vector2.from_angle(j*PI/2.0)
			draw_line(b+d*radius,b+d*(radius-12*z),color,3*z,true)
	else:
		draw_arc(b,radius,0,TAU,48,Color(color.r,color.g,color.b,fade),3*z,true)
		for j in range(10):
			var d: Vector2 = Vector2.from_angle(j*TAU/10.0+t*2)
			var c: Vector2 = b+d*radius
			draw_circle(c,3*z,Color(color.r,color.g,color.b,fade))
		if spell == "Mage Armor":
			draw_arc(b,22*z,0,TAU,48,Color(.45,.75,1,.8*fade),5*z,true)
		elif spell == "Cure Wounds":
			var c: Vector2 = b-Vector2(0,18*t*z)
			draw_line(c-Vector2(10,0)*z,c+Vector2(10,0)*z,color,5*z,true)
			draw_line(c-Vector2(0,10)*z,c+Vector2(0,10)*z,color,5*z,true)
		elif spell == "Longstrider":
			for j in range(3): draw_line(b+Vector2(-30+j*6,14)*z,b+Vector2(15+j*6,-14)*z,Color(color.r,color.g,color.b,fade),2*z,true)

var landscape:Dictionary={}
func surface(r:Rect2,t:String):
	var s:=r.size.x
	var p:=r.position
	var c:=r.get_center()
	var wood:=Color("#a77749")
	var ink:=Color("#332b29")
	var light:=Color("#cbb183")
	match t:
		"barn","roof":
			draw_rect(r,Color("#8c4637") if t=="barn" else Color("#424553"))
			for i in 4:draw_line(p+Vector2(0,i*.25*s),p+Vector2(s,i*.25*s),ink,1.6)
			draw_line(p+Vector2(.52*s,0),p+Vector2(.52*s,s),Color("#a99784"),1)
		"bridge","broken plank","cart","crate","coffin","counter","pew":
			draw_rect(r.grow(-s*.04),ink)
			for i in 4:draw_rect(Rect2(p+Vector2(.09,.07+.22*i)*s,Vector2(.82,.19)*s),wood.lightened(i*.045))
			if t=="cart":
				for i in [-1,1]:
					draw_circle(c+Vector2(0,i*.33*s),s*.15,ink)
					draw_circle(c+Vector2(0,i*.33*s),s*.07,light)
			if t=="crate":draw_line(p+Vector2(.1,.1)*s,p+Vector2(.9,.9)*s,light,3)
			if t=="coffin":
				draw_line(c-Vector2(.25,0)*s,c+Vector2(.25,0)*s,ink,3)
				draw_line(c-Vector2(.1,.16)*s,c+Vector2(-.1,.16)*s,ink,3)
		"post":
			draw_rect(r,ink)
			for a in [0.4,0.28,0.17]:draw_circle(c,s*a,wood,false,2)
		"corn","vine","reed":
			draw_rect(r,Color("#77713d") if t=="corn" else Color("#47583b"))
			for i in 4:
				var a:=p+Vector2(.16+i*.22,.86)*s
				draw_line(a,a-Vector2(.1,.7)*s,light if t=="corn" else Color("#91b667"),2)
				draw_line(a-Vector2(.05,.25)*s,a+Vector2(.12,.52*-1)*s,Color("#bdc577"),2)
		"fallen trunk","log pile","split rail":
			draw_rect(r,Color("#495838"))
			for i in [0.25,0.68]:
				draw_rect(Rect2(p+Vector2(0,i)*s,Vector2(s,s*.18)),wood)
				draw_line(p+Vector2(0,i)*s,p+Vector2(1,i)*s,light,1.4)
			if t=="split rail":draw_rect(Rect2(p+Vector2(.38,.04)*s,Vector2(.18,.92)*s),ink)
			else:draw_circle(c,s*.13,ink)
		"rock","masonry":
			draw_rect(r,Color("#2b2930"))
			for i in 3:draw_circle(p+Vector2(.26+i*.22,.35+.22*(i%2))*s,s*.235,Color("#575058").lightened(.07*i))
		"pit","chasm":
			draw_rect(r,Color("#14111d"))
			draw_line(p,p+Vector2(.7,.15)*s,Color("#89796a"),2)
		"mud","bank","snowdrift","bog","shallow water","scree":
			draw_rect(r,Color({"mud":"#725139","bank":"#8d7d52","snowdrift":"#acc1cd","bog":"#415447","shallow water":"#557f88","scree":"#756e69"}[t]))
			for i in 3:draw_arc(p+Vector2(.48,.13+i*.25)*s,s*.27,.35,2.75,10,Color(1,1,1,.36),1.5)
		"grave":
			draw_rect(r,Color("#34303b"))
			draw_rect(r.grow(-s*.2),Color("#8c8c8e"))
			draw_line(c-Vector2(.16,0)*s,c+Vector2(.16,0)*s,ink,2)
		"road","flagstone","rug":
			draw_rect(r,Color({"road":"#917457","flagstone":"#827975","rug":"#773f45"}[t]))

# Analytic animation. No persistent particles or combat RNG draws.
func detonation(a:Vector2,b:Vector2,s:float,t:float):
	var path:Vector2=b-a
	var v:float=minf(1,t/MonsterFX.FIRE_RATIO)
	if v<1:
		for j in range(23,-1,-1):
			var f:float=maxf(0,v-j*.014)
			var c:Vector2=a+path*f-Vector2.DOWN*sin(f*PI)*s*.64
			var k:float=1-j/24.0
			draw_circle(c,s*k*.38,Color(1,.16,.01,.22*k))
			draw_circle(c,s*k*.16,Color(1,.28+.65*k,.05,k))
			if j==0:draw_circle(c,s*.11,Color(1,1,.86))
		return
	var q:float=(t-MonsterFX.FIRE_RATIO)/(1.0-MonsterFX.FIRE_RATIO)
	var bloom:float=1.0-pow(1-minf(1,q*2.65),3)
	var fade:float=1-smoothstep(.23,.98,q)
	var r:float=s*(.19+3.94*bloom)
	draw_rect(Rect2(Vector2.ZERO,size),Color(1,.58,.15,.21*exp(-q*15)))
	for j in 14:
		draw_circle(b,r*(1.24-j*.065),Color(1,.13+j*.025,.01,.076*fade))
	for j in 36:
		var d:Vector2=Vector2.from_angle(j*2.39996)
		var w:float=.5+.5*sin(42.31*j)
		var c:Vector2=b+d*r*(.32+.51*w)-Vector2(0,s*q*q*(1+w*1.4))
		var h:float=s*(.38+.61*w)*bloom
		draw_circle(c,h*(.8+q*.64),Color(.16,.11,.1,.45*sin(PI*q)))
		draw_circle(c,h,Color(.98,.11+.17*w,.015,.66*fade))
		draw_circle(c-d*h*.25,h*.72,Color(1,.56+.26*w,.08,.74*fade))
		draw_circle(c-d*h*.37,h*.44,Color(1,.94,.54,.67*fade))
	draw_circle(b,r*.62,Color(1,.9,.47,.84*fade))
	draw_circle(b,r*.41,Color(1,1,.94,.91*fade))
	for j in 2:
		draw_arc(b,s*(.25+4.8*(1-exp(-6*q))-.18*j),0,TAU,96,Color(1,.85,.52,fade*.68),maxf(1,s*.102*fade),true)
	for j in 92:
		var d:Vector2=Vector2.from_angle(2.4*j+.3)
		var c:Vector2=b+d*s*(2.3+3.1*absf(sin(77*j)))*(1-exp(-4*q))+Vector2.DOWN*s*q*(q*2.1-1.5)
		draw_line(c-d*s*.28*fade,c,Color(1,.55+.39*sin(j),.16,1-q),maxf(1,s*.052*(1-q)),true)

func movement_warning(p):
	if not preload("res://catalogue.gd").movement_hazards or not lens:return {}
	return lens.warnings.get(p,{})

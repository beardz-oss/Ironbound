extends RefCounted

# Particle destinations are rolled once with a private seed. The visuals never
# advance combat RNG, including on different frame rates and after camera pans.
const DURATION := 2.18
const SLANT := Vector2(.21,1.0)
const WHITE := Color("#e8ffff")
const BLUE := Color("#448ee2")
const CYAN := Color("#87eaff")

static func prepare(view, data):
	var rng := RandomNumberGenerator.new()
	rng.seed = 7927 + hash(data.pos)
	var ground := Vector2(data.pos)+Vector2.ONE*.5
	var cells: Array = data.get("cells",[]).duplicate()
	if cells.is_empty():
		for y in range(-4,5):
			for x in range(-4,5):
				var p := Vector2i(x,y)
				var cell := Vector2i(data.pos)+p
				if p.length() <= 4.1 and Rect2i(Vector2i.ZERO,view.map_size).has_point(cell):cells.append(cell)
	if cells.is_empty(): cells.append(data.pos)
	var drops := []
	for j in range(mini(112,cells.size()*2)):
		var dest := Vector2(cells[j%cells.size()])+Vector2.ONE*.5
		dest+=Vector2(rng.randf_range(-.3,.3),rng.randf_range(-.3,.3))
		var large := j<cells.size() and j%2==0
		var length := rng.randf_range(.96,1.85) if large else rng.randf_range(.15,.39)
		drops.append([dest,rng.randf_range(.49,1.58),length,rng.randf_range(.27,.43)])
	# The last and largest spear lands in the middle of the affected area.
	drops.append([ground,1.62,2.55,.46])
	data.storm=drops
	data.end=ground
	data.follow=false
	var extent=Vector2.ONE*4.25
	if view.on_screen(ground-extent) and view.on_screen(ground+extent):return
	# Even a tightly zoomed board should show the whole four-square radius.
	data.prior_zoom=view.zoom
	var fit: float = minf(view.size.x,view.size.y)/(view.CELL*10.4)
	view.zoom=clampf(maxf(.8,view.zoom),.12,maxf(.12,fit))
	view.pan=(Vector2(view.map_size)*.5-ground)*view.CELL*view.zoom
	view.clamp_pan()

static func draw(view, data, origin: Vector2, s: float, seconds: float):
	var t := clampf(seconds,0,DURATION)
	var fade := smoothstep(0,.18,t)*(1.0-smoothstep(1.71,DURATION,t))
	var center: Vector2 = origin + data.end*s
	view.draw_rect(Rect2(Vector2.ZERO,view.size),Color(.02,.08,.20,.26*fade))
	var r := s*4.12
	# A low, icy squall sweeps across the ground before the first impact.
	for j in 3:
		var a := j*TAU/3.0 + t*2.8
		view.draw_arc(center,r*(1.0-.04*j),a,a+1.7,28,Color(CYAN,.58*fade),maxf(1,s*.045),true)
	for d in data.storm:
		var pt: Vector2 = origin+d[0]*s
		var dt: float = t-d[1]
		var length: float = d[2]
		var bigger := length>.9
		if dt < -d[3] or dt > .48:continue
		if dt<0:
			var u: float = 1.0+dt/d[3]
			var tip := pt-SLANT*s*8.6*(1.0-u*u)
			var tail := tip-SLANT*s*length
			var f := smoothstep(.0,.30,u)*fade
			view.draw_line(tail-SLANT*s*.65,tip,Color(CYAN,f*.34),s*length*.17,true)
			if bigger:
				view.draw_circle(pt,s*.23,Color(BLUE,.3*f))
				var wing := SLANT.orthogonal()*s*length*.117
				var cut := tip.lerp(tail,.75)
				view.draw_colored_polygon(PackedVector2Array([tip,cut+wing,tail,cut-wing]),Color(BLUE,f))
				view.draw_colored_polygon(PackedVector2Array([tip,cut+wing,tail]),Color(CYAN,f))
				view.draw_line(tail,tip,Color(WHITE,f),maxf(1,s*.047),true)
				view.draw_line(cut+wing,tail,Color(WHITE,f),maxf(1,s*.033),true)
			else:
				view.draw_line(tail,tip,Color(WHITE,f*.88),maxf(1,s*.055),true)
				view.draw_circle(tip,s*.067,Color(WHITE,f))
			continue
		var u := dt/.48
		var f := (1.0-u)*fade
		var scale_: float = length*s
		view.draw_circle(pt,scale_*(.10+.42*u),Color(CYAN,.23*f))
		if not bigger:
			view.draw_circle(pt-Vector2(0,s*.19*sin(u*PI)),s*.072,Color(WHITE,f))
			continue
		view.draw_arc(pt,scale_*(.12+.53*u),0,TAU,22,Color(WHITE,.74*f),maxf(1,scale_*.035*f),true)
		for j in 7:
			var ray := Vector2.from_angle(j*TAU/7+d[1]*7)
			var distance := scale_*(.17+.54*u)
			var shard := pt+ray*distance-Vector2(0,scale_*.20*sin(u*PI))
			view.draw_line(shard,shard-ray*scale_*.125*f,Color(WHITE,f),maxf(1,scale_*.042*f),true)
			if j%2==0:
				view.draw_line(pt,pt+ray*distance*.7,Color(CYAN,.75*f),maxf(1,s*.025),true)
	var last := t-1.62
	if last>=0:
		view.draw_circle(center,r*.6,Color(WHITE,exp(-last*15.0)*.45))
		for j in 2:
			var wave := clampf(last*2.7-j*.23,0,1)
			view.draw_arc(center,r*(.12+.93*wave),0,TAU,60,Color(WHITE,(1.0-wave)*.88*fade),maxf(1,s*.105*(1.0-wave)),true)

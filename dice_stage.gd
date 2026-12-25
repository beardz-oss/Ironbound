extends Control

const Die=preload("res://twenty.gd")
const GOLD=Color("#f4cd85")
const PAPER=Color("#fff2ce")
const TEAL=Color("#88eddc")
const NIGHT=Color("#0a101d")
var spec={}
var battle_view
var clock=0.0
var pace=1.0
var landed=false

static func build(first,second,mode,bonus,goal,title,verdict,success,kind="AC",critical=false,sides=20):
	var pick=1 if (mode>0 and second>first) or (mode<0 and second<first) else 0
	var kept=first if pick==0 else second
	return {"first":first,"second":second,"winner":pick,"kept":kept,"total":kept+bonus,"bonus":bonus,
		"mode":mode,"goal":goal,"title":title,"verdict":verdict,"success":success,"kind":kind,
		"critical":critical,"sides":sides,"land":.88 if sides>0 else 0.0}

# A dedicated transparent canvas leaves blast tiles and cast effects intact.
static func play(g,epoch,data,point,report="",sound="",box=null,mark=Callable()):
	if epoch!=g.generation:return
	var v=load("res://dice_stage.gd").new()
	v.name="D20Roll"
	v.spec=data
	v.mouse_filter=Control.MOUSE_FILTER_IGNORE
	v.z_index=65
	if box==null:
		if not is_instance_valid(g.arena):
			v.free()
			return
		v.battle_view=g.arena
		data.point=g.arena.point_for(point)
		if not g.arena.on_screen(data.point):g.arena.focus_cell(point)
		if g.arena.areas:
			var area=g.arena.areas.back()
			data.marked=[]
			var grid=g.arena.CELL*g.arena.zoom
			for j in area.units:
				var u=g.units[j]
				var edge=grid*u.get("footprint",1)
				var center=g.arena.origin()+g.MonsterFX.center(u)*grid
				data.marked.append(Rect2(center-Vector2.ONE*edge*.5,Vector2.ONE*edge))
		g.arena.add_child(v)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		v.custom_minimum_size=Vector2(0,240)
		v.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		box.add_child(v)
	v.pace=[.84,1.0,1.31,1.7][clampi(g.Catalogue.text_speed,0,3)]
	if box==null:v.pace*=g.Catalogue.rate(g)
	if data.sides>0:g.sound.cue("dice")
	var settle=data.land+(.41 if data.mode!=0 else .035)
	var hold=.96 if data.critical or box!=null else .73 if data.kind=="DC" else .57
	var tree=g.get_tree()
	await tree.create_timer(settle/v.pace).timeout
	if is_instance_valid(v) and epoch==g.generation and v.is_inside_tree():
		v.clock=maxf(v.clock,settle)
		v.landed=true
		v.queue_redraw()
		if mark.is_valid():mark.call()
		if report!="":g.combat_note(report,"roll")
		if sound!="":g.play_sound(sound)
		await tree.create_timer(hold/v.pace).timeout
	if is_instance_valid(v):
		if v.is_inside_tree():v.get_parent().remove_child(v)
		v.queue_free()

func _process(delta):
	clock+=delta*pace
	queue_redraw()

func _draw():
	if not spec or size.x<20:return
	var target=size*.5
	var on_board=is_instance_valid(battle_view)
	if on_board:target=battle_view.origin()+spec.point*battle_view.CELL*battle_view.zoom
	paint(self,ThemeDB.fallback_font,spec,size,target,clock,landed,on_board)

static func text(v,font,p,caption,px,ink,width):
	var fs=int(px)
	var w=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if w>width:fs=maxi(8,floori(fs*width/w))
	var baseline=p+Vector2(-width*.5,(font.get_ascent(fs)-font.get_descent(fs))*.5)
	v.draw_string(font,baseline,caption,HORIZONTAL_ALIGNMENT_CENTER,width,fs,ink)

static func shield(v,font,c,k,s):
	var points=PackedVector2Array()
	for f in [Vector2(-34,-27),Vector2(0,-36),Vector2(34,-27),Vector2(31,10),Vector2(22,24),Vector2(0,38),Vector2(-22,24),Vector2(-31,10)]:
		points.append(c+f*k)
	v.draw_colored_polygon(points,Color("#293858") if s.kind=="AC" else Color("#3f2b5b"))
	points.append(points[0])
	v.draw_polyline(points,GOLD,1.8*k,true)
	for j in points.size():points[j]=c+(points[j]-c)*.86
	v.draw_polyline(points,Color("#e6daaf61"),1.1*k,true)
	text(v,font,c+Vector2(0,-17)*k,s.kind,14*k,GOLD,42*k)
	text(v,font,c+Vector2(0,6)*k,str(s.goal),27*k,PAPER,49*k)

static func small_die(v,c,k,s,t):
	var data=Die.motion(t)
	var here=c+Vector2(-106*(1-data.run),-28*data.rise)*k
	var r=25*k
	var corners=PackedVector2Array()
	var angle=(1-data.run)*-TAU
	for p in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:corners.append(here+p.rotated(angle)*r)
	v.draw_colored_polygon(corners,PAPER)
	if t<.8:return
	var pips=[]
	if s.kept%2:pips.append(Vector2.ZERO)
	for side in [-1,1]:
		if s.kept>=2:pips.append(Vector2(side,side))
		if s.kept>=4:pips.append(Vector2(side,-side))
		if s.kept==6:pips.append(Vector2(side,0))
	for p in pips:v.draw_circle(here+p.rotated(angle)*r*.59,r*.146,NIGHT)

# Prefer a free strip above or below the token. If both would cover the
# party, tuck the tray against a side, keeping the pointer on this roll.
static func clear_spot(s,extent,target,c,k):
	if not s.get("marked",[]):return c
	var best=c
	var score=INF
	var radius=Vector2(202,80)*k
	var low=Vector2(204,119)*k
	var high=extent-Vector2(204,83)*k
	for spot in [c,target+Vector2(0,-145)*k,target+Vector2(0,152)*k,
			Vector2(c.x,low.y),Vector2(c.x,high.y),Vector2(low.x,c.y),Vector2(high.x,c.y),
			Vector2(low.x,low.y),Vector2(high.x,low.y),Vector2(low.x,high.y),Vector2(high.x,high.y)]:
		var pin=spot.clamp(low,high)
		var panel=Rect2(pin-radius,radius*2)
		var cost=pin.distance_to(c)
		if panel.grow(30*k).has_point(target):cost+=1000000.0
		for body in s.marked:
			if panel.intersects(body):cost+=10000.0+panel.intersection(body).get_area()
		if cost<score:
			score=cost
			best=pin
			if score==0:break
	return best

static func paint(v,font,s,extent,target,t,show,on_board=true):
	var k=clampf(minf((extent.x-18)/407.0,(extent.y-16)/225.0),.28,1.0)
	var c=extent*.5
	if on_board:
		var border=203*k
		c.x=clampf(target.x,border,extent.x-border)
		var above=target.y-135*k
		var below=target.y+128*k
		c.y=above if above>=170*k or below+83*k>extent.y else below
		c.y=clampf(c.y,119*k,extent.y-83*k)
		c=clear_spot(s,extent,target,c,k)
		if target.y>0 and target.y<extent.y:
			var axis=(c-target).normalized()
			var side=axis.orthogonal()
			var tip=target+axis*25*k
			v.draw_colored_polygon(PackedVector2Array([tip,tip+(axis*10+side*7)*k,tip+(axis*10-side*7)*k]),GOLD)
	var bounds=Rect2(c-Vector2(198,76)*k,Vector2(396,152)*k)
	var accent=TEAL if s.success else Color("#ff987e")
	if s.critical:accent=Color("#ffee78")
	var edge=accent if show else GOLD
	v.draw_rect(Rect2(bounds.position+Vector2(2,5),bounds.size),Color("#08051196"))
	v.draw_rect(bounds,Color("#0c1322f6"))
	v.draw_rect(bounds,Color(edge,.78),false,maxf(1.3,k*1.6))
	v.draw_rect(bounds.grow(-4*k),Color("#a5acf033"),false,1)
	for side in [-1,1]:
		v.draw_line(c+Vector2(side*189,41)*k,c+Vector2(side*101,41)*k,Color(edge,.54),k,true)
		for top in [-1,1]:
			var p=c+Vector2(side*190,top*68)*k
			v.draw_circle(p,2*k,GOLD)
	var extra="  ·  ADVANTAGE" if s.mode>0 else "  ·  DISADVANTAGE" if s.mode<0 else ""
	text(v,font,c+Vector2(0,-59)*k,s.title+extra,16*k,GOLD,348*k)
	var frame=c+Vector2(0,-3)*k
	shield(v,font,frame+Vector2(143,0)*k,k,s)
	var progress=clampf(t/maxf(.001,s.land),0,1)
	var sort_t=smoothstep(s.land+.115,s.land+.39,t)
	var impact=t-s.land
	if s.sides==6:small_die(v,frame+Vector2(-121,0)*k,k,s,progress)
	elif s.sides>0:
		for j in (1 if s.mode==0 else 2):
			var winner=j==s.winner
			var start=-123 if s.mode==0 else (-136 if j==0 else -42)
			var x=lerpf(start,-123,sort_t) if winner else float(start)
			var at=frame+Vector2(x,0)*k
			var runway=minf(extent.x-at.x-46*k, k*351)
			if s.mode!=0 and j==0:runway=minf(runway,k*178)
			if s.mode!=0 and j==1:runway=minf(extent.x-at.x-46*k,k*264)
			var r=(45.0 if s.mode==0 else 40+5*sort_t)*k
			if not winner:r*=1-sort_t*.56
			var hue=(3 if s.mode>0 else 2) if s.mode!=0 else (1 if s.kind=="DC" else 0)
			Die.toss(v,font,at,runway,r,s.first if j==0 else s.second,progress,1 if j==0 else -1,1.0 if winner else 1-sort_t,hue)
	if show:
		if s.sides>0:
			text(v,font,frame+Vector2(-45,0)*k,"%+d"%s.bonus,25*k,PAPER,55*k)
			text(v,font,frame+Vector2(-2,0)*k,"=",23*k,GOLD,28*k)
			text(v,font,frame+Vector2(40,0)*k,str(s.total),35*k,accent,58*k)
			text(v,font,frame+Vector2(87,0)*k,"vs",15*k,GOLD,30*k)
		else:text(v,font,frame+Vector2(-40,0)*k,"AUTOMATIC",23*k,PAPER,226*k)
		var result=s.verdict
		if s.mode!=0:result+="    ·    Kept %d of %d and %d"%[s.kept,s.first,s.second]
		if s.has("incoming") and s.mode==0:result+="    ·    %d rolled"%s.incoming
		var pop=1.0
		if s.critical:
			pop+=.21*sin(clampf((impact-(.41 if s.mode!=0 else .035))/.34,0,1)*PI)
			for j in 16:
				var d=Vector2.from_angle(j*TAU/16.0)
				v.draw_line(frame+Vector2(-123,0)*k+d*44*k,frame+Vector2(-123,0)*k+d*(51+7*sin(8*impact+j))*k,accent,2*k,true)
		text(v,font,c+Vector2(0,56)*k,result,roundi((21 if s.critical else 17)*pop*k),accent,357*k)
	else:
		var rolling="Rolling d%d"%s.sides if s.sides>0 else "No roll"
		if s.mode and t>=s.land:rolling="Keeping the higher die" if s.mode>0 else "Keeping the lower die"
		if s.has("incoming") and t<s.land:rolling+="   ·   %d damage rolled"%s.incoming
		text(v,font,c+Vector2(0,56)*k,rolling,16*k,Color("#b8ccdb"),348*k)


extends RefCounted

# A short-lived drawing, independent of terrain, concentration and projectile FX.
# Nested casts (including surges and reactions) restore the previous drawing.
const NAMES={"Web":"web","Entangle":"nature","Spike Growth":"nature","Grease":"sap",
	"Hypnotic Pattern":"psychic","Fear":"psychic","Sleep":"psychic","Slow":"time",
	"Fog Cloud":"fog","Darkness":"ink","Ice Storm":"cold","Ice Knife":"cold",
	"Globe of Invulnerability":"force","Wall of Stone":"stone","Wall of Force":"force",
	"Conjure Animals":"nature","Faerie Fire":"faerie","Mass Cure Wounds":"heal",
	"Mass Healing Word":"heal","Bless":"radiant","Bane":"necrotic","Confusion":"psychic"}
const COLORS={"sap":["97631f","ffde83"],"time":["7054cf","deeaff"],"fog":["8397ad","e0f1ff"],
	"stone":["967965","edd5b2"],"heal":["18bc77","baffb2"],"faerie":["dd42ac","ffdb70"]}
const STATS=["STR","DEX","CON","INT","WIS","CHA"]
const DIRECTIONS=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func scope(g):
	var v=g.arena
	if not is_instance_valid(v):return {}
	v.area_depth+=1
	return {"board":v,"start":v.areas.size()}

static func close(scope_):
	if not scope_ or not is_instance_valid(scope_.board):return
	var v=scope_.board
	v.area_depth=maxi(0,v.area_depth-1)
	while v.areas.size()>scope_.start:
		var area=v.areas.pop_back()
		if area.has("zoom"):
			var at=(Vector2(v.map_size)*.5-v.pan/(v.CELL*v.zoom))
			v.zoom=area.zoom
			v.pan=(Vector2(v.map_size)*.5-at)*v.CELL*v.zoom
			v.clamp_pan()
	v.queue_redraw()

static func is_area(g,n):
	var shape=g.Magic.ALL.get(n,{}).get("s","")
	return shape!="" or n in ["Ice Knife","Confusion"]

static func paint_type(n,element):
	var kind=NAMES.get(n,element)
	if kind=="bludgeoning":return "stone"
	if kind=="piercing" or kind=="slashing":return "steel"
	return kind if kind in COLORS or kind in preload("res://monster_fx.gd").PALETTE else "force"

static func layout(n,tiles,tint,marked):
	var cells={}
	for p in tiles:cells[p]=true
	var border=[]
	for q in cells:
		for j in 4:
			if not cells.has(q+DIRECTIONS[j]):border.append([q,j])
	return {"name":n,"kind":paint_type(n,tint),"tiles":cells,"edges":border,"units":marked,"age":0.0,"current":-1,"saved":{}}

static func marks(g,n,valid,options={}):
	var marked={}
	var quota=options.get("quota",g.units.size())
	var check=options.has("targets")
	var allies=options.get("protect",0)
	var spec=g.Magic.ALL.get(n,{})
	for j in g.units.size():
		var t=g.units[j]
		if not g.present(j) or t.has("swallowed_by"):continue
		if t.hp<=0 and n not in ["Mass Cure Wounds","Mass Healing Word"]:continue
		if not g.Zones.overlaps(g,j,t.pos,valid):continue
		var safe=(check and not j in options.targets) or j in options.get("safe",[])
		if options.get("player",false):
			if n in ["Conjure Animals","Bane","Entangle","Web","Chain Lightning"] and t.hero:safe=true
			if n in ["Mass Cure Wounds","Mass Healing Word","Bless"] and (not t.hero or not g.Magic.valid_friend(t,n)):safe=true
			if n in ["Bane","Bless"] and not safe:
				if quota<=0:safe=true
				quota-=1
			if n=="Grease" and (t.get("flying",false) or "prone" in g.Charms.g_tags(t)):safe=true
			if t.hero and (spec.get("k","")=="damage" or n=="Faerie Fire") and not safe:
				if options.get("sculpt",false):safe=true
				elif allies>0:
					safe=true
					allies-=1
		marked[j]="safe" if safe else "inside"
	return marked

static func show(g,n,tiles,epoch,element="",options={}):
	if epoch!=g.generation or tiles.is_empty() or not is_instance_valid(g.arena):return
	var v=g.arena
	var valid=tiles.filter(func(p):return p.x>=0 and p.y>=0 and p.x<g.map_size.x and p.y<g.map_size.y)
	if valid.is_empty():return
	var marked=marks(g,n,valid,options)
	var spec=g.Magic.ALL.get(n,{})
	if spec.get("s","")=="party":
		# Party selectors pick individuals, not all empty terrain between them.
		for j in marked.keys():
			if marked[j]!="inside":marked.erase(j)
		valid=valid.filter(func(p):return marked.has(g.occupant(p)))
		if not valid:return
	if n=="Spirit Guardians" and options.has("element"):element=options.element
	var area=layout(n,valid,element if element!="" else spec.get("el",""),marked)
	v.areas.append(area)
	fit(v,area)
	v.queue_redraw()
	var seconds=[1.34,.96,.73,.54][clampi(g.Catalogue.text_speed,0,3)]
	await g.get_tree().create_timer(seconds/g.Catalogue.rate(g)).timeout
	if epoch==g.generation and v.area_depth==0:close({"board":v,"start":maxi(0,v.areas.size()-1)})

static func fit(v,area):
	if v.size.x<180 or v.size.y<150:return
	var cells=area.tiles.keys()
	var a=cells.front()
	var b=a
	for p in cells:
		a=a.min(p)
		b=b.max(p)
	var extent=Vector2(b-a)+Vector2(2.15,2.15)
	var center=(Vector2(a)+Vector2(b)+Vector2.ONE)*.5
	var factor=minf(v.size.x/extent.x,v.size.y/extent.y)/v.CELL
	var off=false
	for p in [a,b]:
		if not v.on_screen(Vector2(p)+Vector2.ONE*.5):off=true
	if factor<v.zoom or off:
		area.zoom=v.zoom
		v.zoom=maxf(minf(v.zoom,factor),minf(v.zoom,.30))
		v.pan=(Vector2(v.map_size)*.5-center)*v.CELL*v.zoom
		v.clamp_pan()

# Monster powers use the same radius, line of sight and Globe filtering as AI targeting.
static func monster_cells(g,source,target,p,ids,rank,magical):
	var tiles=[]
	if p[0]=="Chain Lightning":
		for j in ids:tiles.append_array(g.footprint_cells(j,g.units[j].pos))
	elif p[2]>0:
		var center=g.units[target].pos
		var reach=ceili(p[2]/5.0)
		for y in range(maxi(0,center.y-reach),mini(g.map_size.y,center.y+reach+1)):
			for x in range(maxi(0,center.x-reach),mini(g.map_size.x,center.x+reach+1)):
				var q=Vector2i(x,y)
				if g.distance_ft(center,q)<=p[2] and g.visible_between(center,q) and not g.blocks_sight(q):tiles.append(q)
	if magical:tiles=g.Hazards.filter_cells(g,g.units[source].pos,rank,tiles)
	return tiles

static func save(g,j,stat,dc,n,epoch,dis=false):
	if epoch!=g.generation:return false
	var trace={"magical":true,"element":g.Magic.ALL.get(n,{}).get("el","")}
	var die=g.Focus.save_die(g,j,stat,dis,trace)
	var bonus=g.saving_bonus(j,stat)
	if not trace.get("auto",false):die=g.NewPaths.fanatical(g,g.units[j],die,bonus,dc)
	var saved=die>0 and die+bonus>=dc
	await reveal(g,j,stat,dc,n,epoch,trace,die,bonus,saved)
	return saved

static func reveal(g,j,stat,dc,n,epoch,trace,die,bonus,saved):
	if epoch!=g.generation:return
	trace.who=j
	trace.area=n!="Fount of Moonlight" and n!="Wild Polymorph"
	trace.passed=saved
	var feedback=trace.get("feedback",{"tag":"SAVED" if saved else "FAILED","detail":""})
	feedback.burst=false
	await g.check_animation(g.units[j].pos,die+bonus,dc,bonus,epoch,n+" • "+STATS[stat]+" save",feedback,trace)

static func focus(view,j):
	if not view.areas or j<0:return {}
	var area=view.areas.back()
	if not area.units.has(j):return {}
	area.current=j
	return area

static func result(area,j,passed):
	if not area:return
	area.current=-1
	area.saved[j]=passed

static func colors(kind):
	var row=COLORS.get(kind,preload("res://monster_fx.gd").PALETTE.get(kind,["4e90fc","b3ffff"]))
	return [Color(row[0]),Color(row[1])]

static func floor_fx(v,area,start,s):
	var t=area.age
	var kind=area.kind
	var paints=colors(kind)
	var c=paints[0]
	var h=paints[1]
	var pulse=.5+.5*sin(t*4.1)
	var fade=1.0-smoothstep(.75,1.87,t)*.31
	var bounds=Rect2(Vector2.ZERO,v.size)
	var width=clampf(s*.053,1,3.2)
	for cell in area.tiles:
		var q=start+Vector2(cell)*s
		var rect=Rect2(q,Vector2.ONE*s)
		if not bounds.intersects(rect):continue
		var seed=cell.x*4.28+cell.y*29.63
		var flick=.5+.5*sin(t*7.3+seed)
		var center=rect.get_center()
		v.draw_rect(rect.grow(-.85),Color(c,fade*(.28+.14*flick)))
		v.draw_rect(rect.grow(-1.35),Color(h,.34*fade),false,1)
		match kind:
			"fire":
				v.draw_rect(Rect2(q+Vector2(.025,.64)*s,Vector2(.95,.33)*s),Color("#e4430a",.37*fade))
				for k in 3:
					var phase=seed+k*4.04
					var root=q+Vector2(.194+k*.305,.91)*s
					var length=s*(.30+.25*absf(sin(t*4+phase))+.12*int(k==1))
					var delta=sin(t*6.4+phase)*.12*s
					for j in 2:
						var r=s*(.174 if j==0 else .091)
						var high=length*(1.0 if j==0 else .62)
						var tip=root+Vector2(delta,-high)
						var tongue=PackedVector2Array([root+Vector2(-r,0),root+Vector2(-r*.90,-high*.41),root+Vector2(-r*.36+delta*.15,-high*.64),tip,root+Vector2(r*.69+delta*.29,-high*.48),root+Vector2(r,0)])
						v.draw_colored_polygon(tongue,Color(Color("#ff7417") if j==0 else h,fade*.88))
				var rise=fposmod(t*1.5+seed,1)
				v.draw_circle(q+Vector2(.5+.29*sin(seed+t*3),.91-.85*rise)*s,width*(1-.65*rise),Color("#fff6b9",1-rise))
			"lightning":
				var jitter=floor(t*11+seed)
				var point=q+s*Vector2(.48+.22*sin(jitter),.12)
				var bolt=PackedVector2Array([point,center+Vector2(-.13,.05)*s,center+Vector2(.12,-.05)*s,q+Vector2(.43+.21*cos(jitter),.91)*s])
				v.draw_polyline(bolt,Color(c,.83*fade),width*2.8,true)
				v.draw_polyline(bolt,Color(h,fade),width*.76,true)
			"cold","web","radiant","faerie":
				for j in 6:
					var dir=Vector2.from_angle(j*PI/3+seed+(.45*t if kind in ["faerie","radiant"] else 0))
					v.draw_line(center,center+dir*s*(.43 if kind=="web" else .34),Color(h,.65*fade),width*.85,true)
					if kind=="cold":
						for side in [-1,1]:v.draw_line(center+dir*s*.18,center+dir.rotated(.36*side)*s*.27,Color(h,.76*fade),1,true)
					if kind=="web":v.draw_line(center+dir*s*.27,center+dir.rotated(PI/3)*s*.27,Color(h,.65*fade),1,true)
				v.draw_circle(center,.083*s,Color(h,fade*(.5+flick*.45)))
			"acid","fog","poison","ink","sap":
				for j in 4:
					var p=center+Vector2.from_angle(j*1.57+t*.67+seed)*s*.196
					v.draw_circle(p,(.165+.079*flick)*s,Color(c,.47*fade))
					v.draw_arc(p,.16*s,3.5,5.16,9,Color(h,.64*fade),width*.58,true)
			"nature","steel","stone":
				for j in 3:
					var p=q+Vector2(.17+.32*j,.82)*s
					v.draw_colored_polygon(PackedVector2Array([p-Vector2(.12,0)*s,p+Vector2(.09,0)*s,p+Vector2(.09*sin(seed+j),-.31-.18*flick)*s]),Color(h,.74*fade))
			_:
				for j in 2:
					var a=t*1.4+seed+PI*j
					v.draw_arc(center,s*(.25+.067*flick),a,a+2.23,13,Color(h,fade*.88),width,true)
				if kind=="heal":
					for dir in [Vector2.RIGHT,Vector2.DOWN]:v.draw_line(center-dir*s*.15,center+dir*s*.15,h,width*1.3,true)
				else:v.draw_circle(center,s*.06,Color(h,.81*fade))
	for side in area.edges:
		var normal=Vector2(DIRECTIONS[side[1]])
		var mid=start+(Vector2(side[0])+Vector2.ONE*.5+normal*.48)*s
		var ext=normal.orthogonal()*.50*s
		v.draw_line(mid-ext,mid+ext,Color(c,.64*fade),width*2.5,true)
		v.draw_line(mid-ext,mid+ext,Color(h,.72+.27*pulse),width,true)

static func token(v,area,j,c,s):
	if not area.units.has(j):return
	var active=area.current==j
	var color=Color("#ffe7a8")
	if area.units[j]=="safe":color=Color("#80caff")
	if area.saved.has(j):color=Color("#7affa7") if area.saved[j] else Color("#ff776b")
	var r=(.44 if not active else .48+.023*sin(area.age*10))*s
	for k in range(4):
		var a=k*PI*.5+.15
		v.draw_arc(c,r,a,a+1.27,15,Color("#111426"),maxf(3,s*.074),true)
		v.draw_arc(c,r,a,a+1.27,15,color,maxf(1.65,s*.045),true)
	if area.saved.has(j) or area.units[j]=="safe":
		var p=c+Vector2(.39,.14)*s
		var r2=clampf(s*.124,5,14)
		v.draw_circle(p,r2+1.5,Color("#0e101b"))
		v.draw_circle(p,r2,color)
		if area.saved.get(j,false):
			v.draw_polyline(PackedVector2Array([p+Vector2(-.6,-.02)*r2,p+Vector2(-.13,.42)*r2,p+Vector2(.59,-.45)*r2]),NIGHT,2,true)
		else:
			if area.saved.has(j):
				for x in [-1,1]:v.draw_line(p-Vector2(x,1)*r2*.47,p+Vector2(x,1)*r2*.47,NIGHT,2,true)
			else:v.draw_line(p-Vector2.RIGHT*r2*.55,p+Vector2.RIGHT*r2*.55,NIGHT,2,true)

const NIGHT=Color("#111426")


extends RefCounted
# All points are derived from elapsed time. Drawing never consumes gameplay RNG.
const FIRE_FLIGHT=.55
const FIRE_TOTAL=FIRE_FLIGHT+1.15
const FIRE_RATIO=FIRE_FLIGHT/FIRE_TOTAL
const SPIN=["axe","club","rock","flask","shield","knife"]
const RAYS=["Lightning Bolt","Chain Lightning","Eldritch Blast","Disintegrate","Sunbeam"]
const BOLTS=["Fire Bolt","Magic Missile","Scorching Ray","Ray of Frost","Flame Bolt","Magic Bolt","Magicbolt"]
const PALETTE={
	"fire":["ff4510","ffe582"],"cold":["39c9ff","eeffff"],"lightning":["657fff","d4ffff"],
	"acid":["adf21c","f8ff8b"],"poison":["5bb534","baff8c"],"psychic":["e243d8","ffbdea"],
	"necrotic":["67319d","be97ff"],"force":["705aff","ede7ff"],"radiant":["ffba25","ffffd9"],
	"thunder":["7596cf","caf5ff"],"water":["1c86ed","99edff"],"steel":["b0bccc","fff1d4"],
	"gold":["fb991f","ffe485"],"nature":["4e9a46","c5f17b"],"blood":["bb1235","ff7666"],
	"wind":["a2bec8","f2ffff"],"web":["93b4c9","ffffff"],"ink":["27214e","9172cd"],"sap":["a2632b","ffcc5f"]}
const SOLID=["arrow","knife","spear","blade","spike","shot","club","axe","rock","flask","fist","gore","shield","beak","bite","stomp","claw","flail"]
const PATHS=["bolt","glob","volley","web","swarm"]
static func center(u):
	return Vector2(u.pos)+Vector2.ONE*float(u.get("footprint",1))*.5

static func run(g,profile,actor,target,epoch,hit=true,targets=[],cells=[],origin=null,impact_cue="",target_pos=null,end_pos=null):
	if epoch!=g.generation:return
	var a=g.units[actor]
	var b=g.units[target] if target_pos==null else null
	var begin=center(a) if origin==null else Vector2(origin)+Vector2.ONE*.5
	var end=(Vector2(target_pos)+Vector2.ONE*.5) if target_pos!=null else center(b)
	if end_pos!=null:end=Vector2(end_pos)+Vector2.ONE*.5
	var target_cell: Vector2i = target_pos if target_pos!=null else b.pos
	if str(profile.get("title","")).to_lower().strip_edges()=="ice storm" and b!=null:
		await g.spell_effect("Ice Storm",a.pos,b.pos,cells,epoch,hit,{"targets":targets})
		return
	var form=profile.form
	var melee=profile.mode=="melee" and form not in ["bolt","glob","fireball","volley","web"]
	if profile.get("skin","")!="":melee=profile.mode=="melee"
	var time=.47 if melee else clampf(.52+begin.distance_to(end)*.028,.55,1.08)
	if form in ["breath","rain","wall","rune","swarm","drain","roots","pillar","vortex","cloud"]:time=.94
	if form=="fireball":time=FIRE_TOTAL
	if profile.get("duration",0)>0:time=profile.duration
	var rate=g.Catalogue.rate(g,actor)
	var points=[end]
	for idx in targets:
		if idx!=target:points.append(center(g.units[idx]))
	# Camera rule: follow ONLY long single projectiles (>=90 ft) as a tracer.
	# Melee, short shots, and multi-target volleys lock onto the target instead.
	var tiles:float=begin.distance_to(end)
	var follow:bool=(profile.get("title","")=="Goblin Launch") or ((not melee) and form not in ["breath","volley","swarm","rain","wall","rune","drain","roots","pillar","vortex","cloud","web"] and targets.size()<=1 and tiles>=18.0)
	var view=g.arena
	view.begin_flight({"phase":"monster_fx","pos":target_cell,"from":a.pos,"start":begin,"end":end,
		"points":points,"profile":profile,"cells":cells,"hit":hit,"duration":time,"speed":rate,
		"started":Time.get_ticks_msec(),"follow":follow,"melee":melee})
	g.play_sound(preload("res://monster_art.gd").sound(profile))
	time/=rate
	if impact_cue!="":
		var contact=time*(.61 if melee else .73)
		await g.get_tree().create_timer(contact).timeout
		if epoch!=g.generation:return
		g.play_sound(impact_cue)
		time-=contact
	await g.get_tree().create_timer(time).timeout
	if epoch!=g.generation:return
	view.finish_flight()
	if hit and cells:await g.Aoe.show(g,profile.title,cells,epoch,profile.tint,{"targets":targets})

# Shared, world-space travel curve for projectiles and the follow camera.
static func travel(f,t):
	if f.get("phase","")=="weapon":return t
	if f.get("phase","")=="spell_fx":
		if f.spell=="Fireball":return minf(1,t/FIRE_RATIO)
		if f.spell in RAYS:return minf(1,t/.46)
		return minf(1,t/(.73 if f.get("tint","")!="" else .78))
	if f.profile.form=="fireball":return minf(1,t/FIRE_RATIO)
	if f.profile.form in ["lightning","beam","eye","sound"]:return minf(1,t/.31)
	return minf(1,t/.73)

static func tip(f,t):
	var k=travel(f,t)
	var finish=f.end
	var form=f.get("profile",{}).get("form","")
	var d=(finish-f.start).normalized()
	if not f.hit:
		if f.phase=="weapon":finish+=d.orthogonal()*.43+d*.22
		elif f.phase=="monster_fx":finish+=d.orthogonal()*.72+d*.34
		elif f.spell not in RAYS and f.spell!="Fireball":finish+=d.orthogonal()*.5
	var pos=f.start.lerp(finish,k)
	if f.get("spell","")=="Fireball" or form=="fireball":pos.y-=sin(k*PI)*.64
	elif form=="glob":pos.y-=sin(k*PI)*.68
	elif f.get("profile",{}).get("skin","")!="":
		if f.profile.skin in preload("res://weapon_art.gd").TWIRL or f.profile.skin=="sling":pos.y-=sin(k*PI)*.72
	elif form in SPIN:pos.y-=sin(k*PI)*.72
	return pos

static func goblin_flight(v,a,b,s,t,fx):
	# Shadow on the ground projection; spinning goblin arcs above it.
	var k:float=clampf(travel(fx,t),0.0,1.0)
	var ground:Vector2=a.lerp(b,k)
	var height:float=sin(k*PI)
	var air:Vector2=ground+Vector2(0,-height*s*1.15)
	var shadow_r:float=s*.34*(1.0-height*.35)
	v.draw_circle(ground+Vector2(0,s*.06),shadow_r,Color(0,0,0,.38))
	v.draw_arc(ground+Vector2(0,s*.06),shadow_r,0,TAU,28,Color(0,0,0,.30),2.0,true)
	v.draw_line(ground,air+Vector2(0,s*.18),Color(0,0,0,height*.25),2.0,true)
	var body_r:float=s*.26*(1.0+height*.15)
	var ang:float=t*9.0
	v.draw_circle(air,body_r,Color("#5f8f3e"))
	v.draw_arc(air,body_r,0,TAU,28,Color("#2e4a1e"),3.0,true)
	for j in 4:
		var d:Vector2=Vector2.from_angle(ang+j*PI/2.0)
		v.draw_line(air+d*s*.10,air+d*s*.34,Color("#7fae56"),s*.07,true)
	v.draw_circle(air+Vector2(s*.08,-s*.07),s*.11,Color("#8fbf6a"))
	v.draw_circle(air+Vector2(s*.11,-s*.08),s*.025,Color("#141414"))
static func glow(v,p,r,c,q=1.0):
	for k in [2.2,1.5,1.0]:
		v.draw_circle(p,r*k,Color(c,q*(.11 if k>1 else .8)))

static func star(v,p,r,c,angle=0.0):
	var pts=PackedVector2Array()
	for i in 8:pts.append(p+Vector2.from_angle(angle+i*PI/4)*r*(.24 if i%2 else 1.0))
	v.draw_colored_polygon(pts,c)

static func spark(v,b,s,r,c,h,tint):
	var fade=1-r
	if r<=0 or fade<=0:return
	v.draw_arc(b,s*(.14+.49*r),0,TAU,28,Color(h,.77*fade),maxf(1,s*.06*fade),true)
	glow(v,b,s*.29*fade,c,fade)
	for j in 10:
		var d=Vector2.from_angle(2.4*j)
		var p=b+d*s*(.23+.7*absf(sin(j*8.2)))*r
		if tint in ["acid","poison","water","blood","sap","ink"]:
			v.draw_circle(p+Vector2.DOWN*s*r*r*.36,s*.078*fade,Color(h,fade))
		elif tint in ["radiant","gold","psychic"]:
			star(v,p,s*.16*fade,Color(h,fade),r*2)
		else:v.draw_line(p,p-d*s*.19,Color(h,fade),maxf(1,s*.055*fade),true)

static func beam(v,a,b,s,t,c,h,electric):
	var path=PackedVector2Array([a])
	var side=(b-a).normalized().orthogonal()
	if electric:
		for j in range(1,20):
			var p=a.lerp(b,j/20.0)+side*s*.22*sin(floor(t*19)*42+j*71)
			path.append(p)
			if j%4==1:
				var turn=p+side*s*.38*sin(j*3.2+1)
				v.draw_polyline(PackedVector2Array([p,turn,turn+(b-a)*.076+side*s*.16]),Color(h,.72),1.7,true)
	path.append(b)
	for pair in [[.33,Color(c,.23)],[.14,c],[.054,h]]:
		v.draw_polyline(path,pair[1],maxf(1,pair[0]*s),true)

static func missile(v,a,b,s,t,c,h,tint,form):
	var k=minf(1,t/.73)
	var d=(b-a).normalized()
	var side=d.orthogonal()
	var p=a.lerp(b,k)
	if form=="glob":p.y-=sin(k*PI)*s*.68
	var flame=tint=="fire"
	for j in range(15,-1,-1):
		var r=j/15.0
		var power=1-r
		var pos=p-d*minf(a.distance_to(p),s*1.27)*r+side*s*.14*r*sin(t*35+j*.73)
		if form=="glob":pos=p.lerp(a,r*.18)+side*s*.09*sin(j*7.1)*r
		var hue=c.lerp(h,power*.83) if flame else c
		v.draw_circle(pos,s*(.036+.14*power),Color(hue,.77*power))
		if flame or tint=="necrotic":
			var fleck=pos+side*s*.25*r*cos(j*2.09+t*50)-Vector2.DOWN*s*.24*r
			v.draw_line(fleck,fleck+d*s*.09,Color(h,power),2,true)
		if form=="glob" and j%3==0:v.draw_circle(pos+side*s*.22*sin(j),s*.068,Color(h,.69))
	glow(v,p,s*.18,c)
	if tint=="cold":
		for i in 6:
			var ray=Vector2.from_angle(t*4+i*PI/3)
			v.draw_line(p,p+ray*s*.32,h,2,true)
			for sign_ in [-1,1]:v.draw_line(p+ray*s*.16,p+ray.rotated(.36*sign_)*s*.25,h,1.4,true)
	elif tint=="necrotic":
		v.draw_circle(p,s*.155,Color("#160b2c"))
		v.draw_arc(p,s*.16,t*10,t*10+5,16,h,2,true)
	elif tint in ["radiant","force","gold","psychic"]:
		star(v,p,s*.4,h,t*5)
		v.draw_arc(p,s*.26,t*8,t*8+4.5,26,Color(h,.85),2,true)
	else:
		v.draw_circle(p,s*.12,h)
		v.draw_circle(p-d*s*.045,s*.061,Color.WHITE)

static func solid(v,a,b,s,t,c,h,form,melee,tint,title):
	var d=(b-a).normalized()
	var side=d.orthogonal()
	var k=minf(1,t/.73)
	var spin=form in SPIN
	var p=a.lerp(b,k)
	var angle=d.angle()
	var z=clampf(s/48.0,.52,1.65)
	if melee:
		var lunge=sin(PI*minf(.5,t*.69))*smoothstep(0,.18,1-t)
		p=a.lerp(b,lunge*.83)
		if form in ["blade","axe","club","flail"]:
			p=b-d*s*.42
			angle+=lerpf(-1.8,.85,t)
			v.draw_arc(p,s*.58,angle-.99,angle,14,Color(h,.53),s*.11,true)
	elif spin:
		p.y-=sin(k*PI)*s*.72
		angle+=k*TAU*(1 if form=="knife" else 1.75)
	if not melee:
		if tint!="steel":glow(v,p,s*.2,c,.72)
		v.draw_line(p-d*s*.5,p,Color(h,.38),maxf(2,s*.08),true)
	var steel=Color("#dce3e8") if tint=="steel" else h
	var wood=Color("#bb884d")
	if form in ["bite","beak","claw","stomp","gore"]:p=b
	v.draw_set_transform(p,angle,Vector2.ONE*z)
	match form:
		"arrow","spear","spike":
			var tail=-23 if form=="spear" else (-15 if form=="arrow" else -8)
			v.draw_line(Vector2(tail,0),Vector2(8,0),wood if form!="spike" else c,3,true)
			v.draw_colored_polygon(PackedVector2Array([Vector2(15,0),Vector2(4,-4),Vector2(4,4)]),steel)
			if form=="arrow":
				for j in [-1,1]:v.draw_line(Vector2(tail+3,0),Vector2(tail-4,4*j),h,2,true)
			if "trident" in title:
				for j in [-1,1]:v.draw_polyline(PackedVector2Array([Vector2.ZERO,Vector2(4,j*6),Vector2(13,j*6)]),steel,2,true)
		"rock":
			var r=6 if "sling" in title else (16 if "boulder" in title else 11)
			var pts=PackedVector2Array()
			for j in 8:pts.append(Vector2.from_angle(j*PI/4)*r*(1+.19*sin(j*17)))
			v.draw_colored_polygon(pts,Color("#756659") if tint=="steel" else c)
			v.draw_polyline(pts.slice(3,7),h,2.8,true)
		"shot":
			v.draw_line(Vector2(-33,0),Vector2.ZERO,h,2,true)
			v.draw_circle(Vector2.ZERO,4,steel)
		"flask":
			v.draw_circle(Vector2.ZERO,9,c)
			v.draw_arc(Vector2.ZERO,9,0,TAU,18,h,1.7,true)
			v.draw_line(Vector2(0,-7),Vector2(0,-15),h,6,true)
			v.draw_circle(Vector2(-3,-3),2,Color.WHITE)
		"axe","club","flail":
			v.draw_line(Vector2(-15,0),Vector2(15,0),wood,4,true)
			if form=="axe":
				v.draw_colored_polygon(PackedVector2Array([Vector2(7,-2),Vector2(3,-14),Vector2(20,-15),Vector2(24,-6),Vector2(16,3)]),steel)
			elif form=="flail":
				v.draw_line(Vector2(15,0),Vector2(23,8),c,2,true)
				v.draw_circle(Vector2(23,8),8,steel)
			elif "staff" in title:v.draw_line(Vector2(-21,0),Vector2(26,0),wood,5,true)
			else:v.draw_line(Vector2(13,-10),Vector2(13,10),steel if "hammer" in title else wood.lightened(.18),11,true)
		"knife","blade":
			var reach=15 if form=="knife" else 26
			v.draw_colored_polygon(PackedVector2Array([Vector2(-2,-3),Vector2(reach-7,-3),Vector2(reach,0),Vector2(reach-7,3),Vector2(-2,3)]),steel)
			v.draw_line(Vector2(-3,-6),Vector2(-3,6),Color("#f0c465"),3,true)
			v.draw_line(Vector2(-12,0),Vector2(-4,0),wood,4,true)
			if tint!="steel":v.draw_line(Vector2(1,1),Vector2(reach,0),c,2,true)
		"gore":
			for j in [-1,1]:
				v.draw_colored_polygon(PackedVector2Array([Vector2(-24,6*j),Vector2(-15,14*j),Vector2(11,7*j),Vector2(-13,8*j)]),h)
		"bite","beak":
			var jaw=17-14*sin(PI*t)
			for j in [-1,1]:
				var y=jaw*j
				if form=="beak":
					v.draw_colored_polygon(PackedVector2Array([Vector2(-17,y),Vector2(-14,y+9*j),Vector2(15,y*.33)]),Color("#ffc472"))
				else:
					v.draw_line(Vector2(-15,y),Vector2(15,y),c,4,true)
					for x in [-15,-7,1,9]:
						v.draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+6,y),Vector2(x+3,y-j*8)]),h)
		"claw":
			for y in [-9,0,9]:
				var slash=PackedVector2Array([Vector2(-18,y-9),Vector2(-18+18*k,y),Vector2(-18+39*k,y+5*k)])
				v.draw_polyline(slash,Color("#8e2828") if tint=="steel" else c,5,true)
				v.draw_polyline(slash,h,1.8,true)
		"stomp":
			v.draw_arc(Vector2.ZERO,6+15*k,0,TAU,28,Color(h,1-t),3,true)
			v.draw_arc(Vector2(-18+16*k,0),10,-2,2,16,c,6,true)
		"shield":
			v.draw_circle(Vector2.ZERO,16,c)
			v.draw_arc(Vector2.ZERO,15,0,TAU,26,h,3,true)
			v.draw_circle(Vector2.ZERO,5,h)
		"fist":
			v.draw_circle(Vector2(6,0),10,c)
			for j in [-6,0,6]:v.draw_line(Vector2(3,j),Vector2(13,j),h,4,true)
	v.draw_set_transform(Vector2.ZERO)

static func breath(v,a,points,s,t,c,h,tint):
	var reach=1.0
	var far=a
	for pt in points:
		if a.distance_to(pt)>reach:
			far=pt
			reach=a.distance_to(pt)
	for pt in points:
		var k=(t-.51*a.distance_to(pt)/reach)*2.12
		if k<=0 or k>=1:continue
		var strength=sin(PI*k)
		var d=(pt-a).normalized()
		var p=pt+d*s*(k-.5)*.7
		var j=pt.x*9.17+pt.y*13.18
		p+=d.orthogonal()*s*.15*sin(k*6+j)
		v.draw_circle(p,s*(.37+.28*k),Color(c,strength*.61))
		if tint in ["cold","steel"]:
			star(v,p,s*.38*strength,Color(h,strength),j+k*2)
		else:
			v.draw_circle(p-d*s*.2,s*.32*strength,Color(h,.69*strength))
			v.draw_circle(p+Vector2.from_angle(j)*s*.39,s*.11*strength,h)
	if tint=="lightning" and t<.78:beam(v,a,a.lerp(far,minf(1,t*2)),s,t,c,h,true)

static func paint(v,fx,start,s,elapsed):
	var a=start+fx.start*s
	var b=start+fx.end*s
	var t=clampf(elapsed/fx.duration,0,1)
	var p=fx.profile
	var form=p.form
	var tint=p.tint
	var colors=PALETTE[tint]
	var c=Color(colors[0])
	var h=Color(colors[1])
	var d=(b-a).normalized()
	var side=d.orthogonal()
	var k=travel(fx,t)
	var impact=clampf((t-.7)/.3,0,1)
	var title=p.title.to_lower()
	if not fx.hit:b+=side*s*.72+d*s*.34
	if form=="fireball":
		v.detonation(a,b,s,t)
		return
	if form=="breath":
		var pts=[]
		for cell in fx.cells:pts.append(start+(Vector2(cell)+Vector2.ONE*.5)*s)
		breath(v,a,pts,s,t,c,h,tint)
		return
	# Draw an impact only on actual recipients. No secondary blast on a miss.
	var targets=[b]
	for pt in fx.points.slice(1):targets.append(start+pt*s)
	if p.get("goblin_fly",false):
		goblin_flight(v,a,b,s,t,fx)
		return
	if p.get("skin","")!="":
		preload("res://weapon_art.gd").draw(v,a,b,s,t,p.skin,fx.melee,c,h,tint,fx.hit)
	elif form in SOLID:
		solid(v,a,b,s,t,c,h,form,fx.melee,tint,title)
	elif form in ["bolt","glob"]:
		if t<.81:missile(v,a,b,s,t,c,h,tint,form)
	elif form in ["beam","lightning","eye"]:
		if form=="eye":
			v.draw_arc(a,s*.38,0,TAU,36,c,3,true)
			v.draw_circle(a,s*.25,h)
			v.draw_line(a-Vector2.DOWN*s*.22,a+Vector2.DOWN*s*.22,Color("#281634"),s*.12,true)
		if t<.83:
			for dest in targets:
				var src=b if "chain" in title and dest!=b else a
				var tip=src.lerp(dest,k)
				beam(v,src,tip,s,t,c,h,form=="lightning")
				glow(v,tip,s*.19,h)
				if tint=="cold":star(v,tip,s*.41,h,t*6)
	elif form=="web":
		var pos=a.lerp(b,k)
		var r=s*(.12+.49*k*k)
		for j in 8:
			var direction=Vector2.from_angle(j*PI/4)
			v.draw_line(pos,pos+direction*r,h,1.6,true)
		for j in 3:v.draw_arc(pos,r*(.25+.35*j),0,TAU,8,c,2,true)
		if tint=="fire":glow(v,pos,s*.21,c)
	elif form=="volley":
		for j in range(-2,3):
			var pos=a.lerp(b,k)+side*s*j*(.075+.22*sin(k*PI))
			if "dagger" in title or "crossbow" in title:
				v.draw_set_transform(pos,d.angle()+(TAU*k if "dagger" in title else 0.0),Vector2.ONE*clampf(s/92.0,.4,1.22))
				if "dagger" in title:preload("res://weapon_art.gd").blade(v,"dagger",h,Color.WHITE)
				else:preload("res://weapon_art.gd").projectile(v,"crossbow",h)
				v.draw_set_transform(Vector2.ZERO)
			else:
				v.draw_line(pos-d*s*.39,pos,c,3,true)
				v.draw_line(pos,pos+d*s*.09,h,2,true)
	elif form=="lash":
		var line=PackedVector2Array()
		for j in 25:
			var u=j/24.0
			line.append(a.lerp(b,u*sin(PI*t))+side*s*sin(u*8-t*9)*sin(PI*u)*.38)
		v.draw_polyline(line,c,maxf(4,s*.16),true)
		v.draw_polyline(line,h,maxf(1,s*.044),true)
		for j in range(3,24,4):v.draw_circle(line[j],s*.06,h)
	elif form=="drain":
		for j in 13:
			var u=fposmod(t*1.38+j*.179,1.0)
			var pos=b.lerp(a,u)+side*s*sin(PI*u)*sin(j*7+t*13)*.48
			glow(v,pos,s*.09,c)
			v.draw_line(pos,pos+d*s*.19,h,1.6,true)
		glow(v,a,s*.32*t,c)
	elif form=="swarm":
		for j in 32:
			var pos=a.lerp(b,k)+Vector2.from_angle(t*8+j*11)*s*(.17+.56*absf(sin(j*11.3)))
			v.draw_circle(pos,s*.063,Color("#161318"))
			v.draw_line(pos,pos+Vector2(.08,.11*sin(t*58+j))*s,h,1.4,true)
	elif form=="sound":
		for j in 5:
			var u=fposmod(t*1.6+j*.2,1)
			var radius=u*a.distance_to(b)
			v.draw_arc(a,radius,d.angle()-.38,d.angle()+.38,24,Color(h,sin(u*PI)),maxf(2,s*.067),true)
	elif form=="spray":
		for j in 52:
			var u=fposmod(1.6*t+.618*j,1)
			var pos=a.lerp(b,u)+side*s*u*sin(j*73)*.62
			v.draw_circle(pos,s*(.046+.11*u),Color(c.lerp(h,absf(sin(j))),sin(PI*u)))
	else:
		for dest in targets:
			var strength=sin(PI*t)
			match form:
				"wall":
					for j in range(-2,3):
						var pt=dest+side*s*.34*j
						v.draw_line(pt,pt-Vector2.DOWN*s*strength*(.6+.25*cos(j+t*17)),c,s*.32,true)
						v.draw_line(pt,pt-Vector2.DOWN*s*strength*.44,h,s*.1,true)
				"rain":
					for j in 16:
						var u=fposmod(t*1.7+j*.618,1)
						var pt=dest+Vector2(sin(j*11)*.84,cos(j*17)*.33)*s+Vector2(.34,-2)*s*(1-u)
						v.draw_line(pt,pt+Vector2(.08,-.41)*s,c,s*.14,true)
						v.draw_circle(pt,s*.08,h)
				"pillar":
					var top=dest-Vector2.DOWN*s*3.8
					beam(v,top.lerp(dest,1-strength),dest,s*2,t,c,h,tint=="lightning")
					v.draw_arc(dest,s*.58*strength,0,TAU,30,h,2,true)
				"roots":
					for j in 6:
						var pt=dest+Vector2(sin(j*18)*.61,.54)*s
						var tip=pt+Vector2(sin(j*31+t*7)*.37,-1.1)*s*strength
						var mid=pt.lerp(tip,.6)+Vector2.RIGHT*s*.21*cos(j*9)
						v.draw_polyline(PackedVector2Array([pt,mid,tip]),c,s*.135,true)
						v.draw_line(mid,tip,h,2,true)
				"cloud","vortex":
					for j in 22:
						var pos=dest+Vector2.from_angle(t*5+j*2.4)*s*(.25+.038*j)*strength
						if form=="vortex":v.draw_arc(dest,s*(.29+.035*j),j+t*9,j+t*9+.82,11,Color(h,strength),2,true)
						else:v.draw_circle(pos,s*.38,Color(c.lerp(h,j/32.0),.33*strength))
				"rune","touch":
					glow(v,dest,s*.28*strength,c)
					for j in 2:v.draw_arc(dest,s*(.45+j*.13),t*6+j,t*6+j+TAU,6,Color(h,strength),2,true)
					star(v,dest,s*.55*strength,h,-t*5)
				"pulse":
					for j in 3:
						var u=fposmod(t+j*.333,1)
						v.draw_arc(dest,s*u*1.16,0,TAU,32,Color(c.lerp(h,u),1-u),maxf(1,s*.15*(1-u)),true)
	if fx.hit and impact>0:
		for dest in targets:spark(v,dest,s,impact,c,h,tint)

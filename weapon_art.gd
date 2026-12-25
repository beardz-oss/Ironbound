extends RefCounted
# Artwork only. Never use the silhouette to infer damage, reach or proficiency.
const WOOD=Color("#a66638")
const GRAIN=Color("#f2bb6e")
const GOLD=Color("#ffd681")
const SILVER=Color("#d4e1e8")
const SHADOW=Color("#56728d")
const WHITE=Color("#fcfcf4")
const EDGE=Color("#10172a")
const HAND=Color("#e4a36a")
const LEATHER=Color("#8e4633")
const POINTS=["rapier","dagger","spear","lance","trident","javelin","fist","spiked fist","pincer","stinger","shortsword","dart"]
const TWIRL=["handaxe","axe","greataxe","dagger","hammer","pick","club","mace","spiked club"]
const CARRIED=["mace","club","spiked club","hammer","staff","scepter","quarterstaff","axe","greataxe","handaxe","halberd","pick","morningstar","flail"]
const BLADES=["sword","shortsword","greatsword","scimitar","rapier","dagger","glaive","sickle","spectral sword"]
const FLIGHT=["shortbow","longbow","crossbow","arrow","javelin","spear","lance","trident","dart"]

static func skin(name,form):
	var s=name.strip_edges().to_lower()
	if s.begins_with("flurry ") or s=="unarmed strike":return "fist"
	if s=="spiritual weapon":return "spectral sword"
	if s in ["draining swipe","draining claw","numbing claws"]:return "claw"
	if "pincer" in s:return "pincer"
	if s=="dagger legs":return "dagger"
	if s=="vine staff":return "staff"
	if s=="divine weapon":return "spectral sword"
	if s in ["handaxe","hand axe"]:return "handaxe"
	if s in ["quarterstaff","shillelagh"]:return "quarterstaff"
	if s in ["gulthias staff","staff of frost"]:return "staff"
	if s=="gulthias battleaxe":return "axe"
	if s=="blood spear":return "spear"
	if s in ["sling","slingshot"]:return "sling"
	match form:
		"arrow":
			if "crossbow" in s:return "crossbow"
			if "shortbow" in s or "short bow" in s:return "shortbow"
			if "bow" in s:return "longbow"
			return "arrow"
		"axe":
			if "greataxe" in s or "great axe" in s:return "greataxe"
			if "pick" in s:return "pick"
			if "halberd" in s or "bill hook" in s:return "halberd"
			return "axe"
		"club":
			if "quarterstaff" in s:return "quarterstaff"
			if "staff" in s or "stick" in s:return "staff"
			if "scepter" in s or "rod" in s:return "scepter"
			if "maul" in s or "hammer" in s:return "hammer"
			if "mace" in s or "gada" in s:return "mace"
			if "spiked" in s or "thorn" in s:return "spiked club"
			return "club"
		"fist":
			if "slam" in s or "smash" in s:return "slam"
			if "spik" in s or "blade" in s:return "spiked fist"
			return "fist"
		"flail":return "morningstar" if "morningstar" in s else "flail"
		"claw":return "talon" if "talon" in s else "claw"
		"spear":
			if "javelin" in s:return "javelin"
			if "trident" in s or "fork" in s:return "trident"
			if "lance" in s or "pike" in s:return "lance"
			return "spear"
		"blade":
			if "greatsword" in s:return "greatsword"
			if "shortsword" in s or "short sword" in s:return "shortsword"
			if "glaive" in s:return "glaive"
			if "scythe" in s or "sickle" in s:return "sickle"
			if "scimitar" in s or "saber" in s or "sabre" in s or "khopesh" in s or "falchion" in s:return "scimitar"
			return "sword"
		"knife":return "rapier" if "rapier" in s else "dagger"
		"spike":
			if "dart" in s or "blowgun" in s:return "dart"
			if "sting" in s:return "stinger"
		"shield":return "shield"
		"bite":return "bite"
		"beak":return "beak"
		"stomp":return "wing" if "wing" in s else "hoof"
	return ""

static func line(v,a,b,c,w=1.4):
	v.draw_line(Vector2(a[0],a[1]),Vector2(b[0],b[1]),c,w,true)
static func poly(v,coords,c,outline=true):
	var pts=PackedVector2Array()
	for j in range(0,coords.size(),2):pts.append(Vector2(coords[j],coords[j+1]))
	v.draw_colored_polygon(pts,c)
	if outline:
		pts.append(pts[0])
		v.draw_polyline(pts,EDGE,1.35,true)
static func shaft(v,low,high,w=5.0):
	line(v,[low,0],[high,0],EDGE,w+2.5)
	line(v,[low,0],[high,0],WOOD,w)
	line(v,[low,-w*.23],[high,-w*.23],GRAIN,1.35)
	for x in range(low+3,low+11,3):line(v,[x,-w*.53],[x-1.0,w*.53],LEATHER,1.9)
	for x in [low+1,high-1]:line(v,[x,-w*.6],[x,w*.6],GOLD,2.4)

static func blade(v,key,metal,shine):
	var haft=-7 if key=="dagger" else -6
	var guard=6 if key=="dagger" else 9
	var end=-17 if key=="dagger" else -23 if key=="greatsword" else -19
	shaft(v,end,haft,4.0)
	v.draw_circle(Vector2(end,0),3.1,GOLD)
	var length={"dagger":13,"shortsword":20,"greatsword":35,"glaive":33,"rapier":32}.get(key,27)
	var thick={"rapier":1.9,"greatsword":5.6,"dagger":3.85}.get(key,4.0)
	if key=="glaive":shaft(v,-34,3)
	if key in ["scimitar","glaive","sickle"]:
		if key=="sickle":
			poly(v,[-6,-4,6,-7,17,-6,23,1,24,11,19,18,16,20,17,8,11,3,2,3,-7,4],metal)
			line(v,[19,-2],[23,9],shine,1.8)
		else:
			poly(v,[haft,-3,9,-4,18,-7,length,-14,length-1,-6,length-6,0,10,4,haft,3],metal)
			poly(v,[haft,0,13,-2,length-2,-9,length-6,-2,10,3,haft,3],SHADOW,false)
			line(v,[0,-2.5],[17,-5.5],shine,1.7)
	else:
		poly(v,[haft,-thick,length-9,-thick,length,0,length-9,thick,haft,thick],metal)
		poly(v,[haft,0,length-1,0,length-9,thick-.6,haft,thick-.6],SHADOW,false)
		line(v,[haft+1,-thick*.53],[length-8,-thick*.53],shine,1.3)
	if key=="rapier":v.draw_arc(Vector2(-10,0),7.5,-1.3,3.46,22,GOLD,2,true)
	line(v,[haft,-guard],[haft,guard],EDGE,4.8)
	line(v,[haft,-guard],[haft,guard],GOLD,2.7)
	v.draw_circle(Vector2(haft,0),2.0,Color("#9b2928"))

static func spikeball(v,center,metal):
	for j in 7:
		var d=Vector2.from_angle(j*TAU/7)
		v.draw_line(center+d*6,center+d*11,metal,2.75,true)
	v.draw_circle(center,7.8,EDGE)
	v.draw_circle(center,6.7,metal.darkened(.17))
	v.draw_circle(center-Vector2(1.7,2.6),2.6,WHITE)

static func hafted(v,key,metal,shine,c,t):
	var short_=key in ["handaxe","hammer","mace"]
	var low=-15 if short_ else -23
	var head=12 if short_ else 17
	if key in ["staff","quarterstaff","halberd"]:low=-31
	shaft(v,low,head)
	if key in ["axe","greataxe","handaxe","halberd","pick"]:
		if key=="halberd":poly(v,[14,-4,24,-3,32,0,24,3,14,4],metal)
		if key=="pick":
			poly(v,[11,8,9,-7,13,-16,20,-19,16,-11,17,8],metal)
			line(v,[13,-5],[14,-11],shine,1.65)
			return
		var f=.80 if key=="handaxe" else 1.09 if key=="greataxe" else 1.0
		for side in ([-1,1] if key=="greataxe" else [1]):
			var q=side*f
			poly(v,[head-6,-3*q,head+4,-4*q,head+10,11*q,head+6,15*q,head-3,18*q,head-14,16*q,head-18,10*q,head-8,9*q],metal)
			poly(v,[head-5,-2*q,head+3,-2*q,head+6,10*q,head-3,14*q,head-14,13*q,head-7,9*q],SHADOW,false)
			line(v,[head-13,14.5*q],[head-3,16*q],shine,1.6)
			line(v,[head-3,16*q],[head+6,13*q],shine,1.6)
		v.draw_circle(Vector2(head-2,0),3.4,EDGE)
		v.draw_circle(Vector2(head-2,0),2.2,GOLD)
	elif key in ["staff","quarterstaff","scepter"]:
		shaft(v,-7,29 if key=="quarterstaff" else 22,5.2)
		if key!="quarterstaff":
			poly(v,[14,0,22,-8,29,-5,24,-3,21,0,24,3,29,5,22,8],GOLD)
			v.draw_circle(Vector2(25,0),4.8,c if c!=SILVER else Color("#69cae0"))
			v.draw_circle(Vector2(24,-1),1.9,shine)
	elif key=="hammer":
		poly(v,[6,-15,18,-15,20,-11,17,-7,17,7,20,11,18,15,6,15,4,11,7,6,7,-6,4,-11],metal)
		poly(v,[10,-10,16,-10,15,10,10,10],SHADOW,false)
		line(v,[6,-12],[18,-12],shine,1.8)
		line(v,[6,11],[18,11],GOLD,2)
	elif key=="flail":
		var at=Vector2(9,0)
		for k in 5:
			var step=at+Vector2.from_angle(-1.28+1.81*t+.23*cos(k*.87+t*5))*3.6
			v.draw_line(at,step,GOLD if k%2 else SHADOW,3,true)
			at=step
		spikeball(v,at,metal)
	elif key=="morningstar":spikeball(v,Vector2(head,0),metal)
	elif key=="mace":
		for side in [-1,1]:
			poly(v,[4,0,7,8*side,14,11*side,21,6*side,23,0],metal)
			line(v,[9,2*side],[17,6*side],SHADOW,2)
		line(v,[5,0],[24,0],GOLD,3)
	else:
		poly(v,[-5,-3,7,-8,19,-9,25,-4,22,6,11,9,-5,3],WOOD)
		line(v,[4,-3],[19,-6],GRAIN,2.4)
		for x in [1,15]:line(v,[x,-7],[x,7],LEATHER,3.0)
		if key=="spiked club":
			for x in [4,11,19]:poly(v,[x-2,-6,x+2,-6,x+2,-14],metal)

static func projectile(v,key,metal):
	if key in ["spear","lance","javelin","trident"]:
		shaft(v,-24 if key=="javelin" else -32,13,3.3)
		poly(v,[9,-5,18,-4,30,0,18,4,9,5,12,0],metal)
		poly(v,[12,0,29,0,17,3,11,3],SHADOW,false)
		if key=="lance":poly(v,[-9,-8,27,0,-9,8],GOLD)
		if key=="trident":
			for side in [-1,1]:
				line(v,[7,side],[12,side*9],GOLD,3.4)
				line(v,[12,side*9],[24,side*9],metal,2.7)
				poly(v,[21,side*12,29,side*9,21,side*6],metal)
		return
	var tail=-13 if key=="crossbow" else -9 if key=="dart" else -21
	line(v,[tail,0],[8,0],EDGE,4.6)
	line(v,[tail,0],[8,0],GRAIN,2.3)
	var edge=5 if key=="crossbow" else 4
	poly(v,[3,-edge,17,0,3,edge,6,0],metal)
	for j in [-1,1]:poly(v,[tail+5,0,tail,0,tail-4,j*4,tail+2,j*4],GOLD if key=="crossbow" else WHITE)

static func bow(v,key,t):
	var tall=26 if key=="longbow" else 18
	var pull=-12*(1-smoothstep(0,.30,t))
	var x=10 if key=="crossbow" else 4
	if key=="crossbow":
		line(v,[-15,0],[15,0],EDGE,9)
		line(v,[-15,0],[15,0],WOOD,6)
		line(v,[-12,1],[15,1],GRAIN,1.9)
		poly(v,[-10,0,-6,11,0,10,-2,0],WOOD)
	for side in [-1,1]:
		var points=PackedVector2Array([Vector2(x,0),Vector2(x+2,side*tall*.36),Vector2(x-1,side*tall*.68),Vector2(x-9,side*tall)])
		v.draw_polyline(points,EDGE,5.5,true)
		v.draw_polyline(points,WOOD if key!="crossbow" else SILVER,3.2,true)
		line(v,[x-9,side*tall],[x-9+pull,0],WHITE,1.4)
		v.draw_circle(points[3],1.9,GOLD)
	line(v,[x,-5],[x,5],GOLD,3)

static func hand(v,key,metal):
	poly(v,[-19,-8,-6,-8,-3,-12,11,-11,15,-7,15,9,9,14,-5,12,-11,8,-19,8],HAND)
	for i in 4:
		var y=i*6-10
		poly(v,[4,y-1,13,y-1,16,y+1,16,y+4,13,y+5,5,y+5,2,y+3],HAND)
		line(v,[9,y+1],[13,y+1],GRAIN,1.55)
		if key=="spiked fist":poly(v,[15,y,23,y+2,15,y+4],metal)
	poly(v,[-9,-6,-4,-13,6,-14,8,-9,1,-4,-1,1,-6,0],HAND)
	poly(v,[-20,-11,-11,-10,-10,10,-19,11],LEATHER)
	line(v,[-13,-9],[-12,9],GOLD,1.8)

static func natural(v,key,t,metal,c):
	var bite=1-sin(PI*smoothstep(.15,.99,t))
	if key in ["claw","talon"]:
		var k=smoothstep(.12,.68,t)
		var x=-20+40*k
		var lift=9-17*k
		if t<.86:
			var hide=Color("#596e99") if key=="claw" else Color("#c48a39")
			var root=Vector2(x-16,lift-12)
			v.draw_circle(root,10,EDGE)
			v.draw_circle(root,8.8,hide)
			for finger in [-1,0,1]:
				var joint=root+Vector2(6-abs(finger)*2,10.5*finger)
				v.draw_line(root,joint,EDGE,10,true)
				v.draw_line(root,joint,hide,7,true)
				v.draw_circle(joint,5,EDGE)
				v.draw_circle(joint,3.8,hide.lightened(.21))
		for i in [-1,0,1]:
			var y=11*i
			var p=Vector2(-20+40*k,y+9-17*k)
			var spread=PackedVector2Array([Vector2(-23,y+11),Vector2(-19+16*k,y+7-8*k),p-Vector2(3,3),p+Vector2(1,2)])
			if k>.13:
				v.draw_polyline(spread.slice(0,3),LEATHER if key=="claw" else c,5,true)
				v.draw_polyline(spread.slice(0,3),WHITE,1.9,true)
			if t<.86:
				var a=p.x
				var b=p.y
				poly(v,[a-14,b-10,a-11,b-15,a-5,b-14,a-1,b-10,a+1,b-5,a,b+1,a-4,b-6,a-9,b-9],metal)
				line(v,[a-10,b-13],[a-5,b-11],WHITE,1.6)
		return
	if key in ["bite","beak","pincer"]:
		for sign_ in [-1,1]:
			var y=(6+bite*11)*sign_
			if key=="bite":
				poly(v,[-17,y-4*sign_,13,y-5*sign_,17,y+3*sign_,2,y+7*sign_,-17,y+5*sign_],LEATHER)
				for i in range(-14,14,7):
					poly(v,[i,y,i+6,y,i+3,y-(11 if abs(i)>=12 else 6)*sign_],WHITE)
			elif key=="pincer":
				poly(v,[-18,0,-11,y,4,y*1.27,20,y*.41,3,y*.59,-8,y*.44],metal)
			else:poly(v,[-15,y*.86,-8,y*1.15,19,y*.28,-14,y*.27],GOLD)
		return
	if key=="stinger":
		poly(v,[-19,-5,-5,-12,3,-7,7,-2,24,0,6,4,-5,8,-18,6],metal)
		line(v,[-8,-9],[-8,6],GOLD,3.5)
	elif key=="wing":
		for j in 5:
			var d=Vector2.from_angle(-1+j*.42)*(22-2*j)
			v.draw_line(Vector2(-18,0),d,metal,6,true)
	elif key=="hoof":
		poly(v,[-20,-5,-1,-6,7,-11,17,-8,17,8,7,11,-1,6,-20,5],WOOD)
		line(v,[14,-8],[14,8],SHADOW,5)
	elif key=="shield":
		poly(v,[-11,-17,9,-17,16,0,9,17,-11,17,-17,0],SHADOW)
		v.draw_arc(Vector2.ZERO,12,0,TAU,18,GOLD,2,true)
		v.draw_circle(Vector2.ZERO,6,metal)
	elif key=="sling":
		v.draw_circle(Vector2.ZERO,6,EDGE)
		v.draw_circle(Vector2.ZERO,5,SHADOW)
		v.draw_circle(Vector2(-1,-2),2,SILVER)
	else:hand(v,key,metal)


static func draw(v,a,b,s,t,key,melee,c,h,tint,hit):
	var delta=b-a
	var d=delta.normalized() if delta.length_squared()>.001 else Vector2.RIGHT
	var angle=d.angle()
	var k=clampf(s/49.0,.61,1.82)
	var active=clampf(t/.73,0,1)
	var point=a.lerp(b,active)
	var metal=SILVER if tint=="steel" else h.lerp(WHITE,.4)
	if melee:
		var lunge=smoothstep(.07,.63,t)*(1-smoothstep(.76,1,t))
		if key in ["bite","beak","claw","talon","pincer"]:
			point=b-d*s*.051
			if key in ["claw","talon"]:angle+=.68
		elif key in POINTS or key in ["shield","slam","hoof","wing"]:
			var reach=23 if key in ["trident","spear","javelin","lance","rapier"] else 11
			point=a.lerp(b-d*k*reach,.09+.91*lunge)
			if key in ["slam","hoof"]:point.y-=sin(t*PI)*s*.44*(1-smoothstep(.26,.58,t))
			if key=="slam":k*=1.24
			if t<.65:
				for q in [-1,1]:
					var off=d.orthogonal()*k*q*8
					v.draw_line(point+off,point+off-d*(s*.24*lunge),Color(h,.62),k*1.8,true)
		else:
			var lever=22.0 if key in CARRIED else 24.0
			if key in ["greatsword","quarterstaff","glaive","halberd"]:lever=30.0
			point=a.lerp(b-d*lever*k,.33+.67*smoothstep(.02,.53,t))
			var swing=lerpf(-1.8,1.05,smoothstep(.06,.96,t))
			angle+=swing
			if key=="quarterstaff":angle-=PI*(1-smoothstep(.0,.55,t))
			var pivot=point
			var r=lever*k
			if t>.12 and t<.95:
				v.draw_arc(pivot,r,angle-1.03,angle,18,Color(c,.27),maxf(1,r*.38),true)
				v.draw_arc(pivot,r*1.16,angle-.87,angle,18,Color(h,.67),maxf(1,k*1.55),true)
			if key in ["axe","handaxe","greataxe","hammer","pick"]:angle-=.71
	else:
		if key in ["crossbow","longbow","shortbow"] and t<.65:
			v.draw_set_transform(a+d*s*.28,d.angle(),Vector2.ONE*k*(1-smoothstep(.49,.68,t)))
			bow(v,key,t)
			v.draw_set_transform(Vector2.ZERO)
		if key in TWIRL or key=="sling":
			point.y-=sin(active*PI)*s*.72
			if key!="sling":angle+=active*TAU*(1.0 if key=="dagger" else 1.9)
		var tail=point-d*minf(delta.length()*active,s*.66)
		v.draw_line(tail,point,Color(h,.41),k*3,true)
		if active>=1 and t>.93:return
	if tint!="steel":
		v.draw_circle(point,s*.38,Color(c,.27))
		v.draw_circle(point,s*.26,Color(h,.19))
	v.draw_set_transform(point,angle,Vector2.ONE*k)
	if key in BLADES:blade(v,key,metal,h)
	elif key in CARRIED:hafted(v,key,metal,h,c,t)
	elif key in FLIGHT:projectile(v,key,metal)
	else:natural(v,key,t,metal,c)
	v.draw_set_transform(Vector2.ZERO)
	if hit and melee and key in ["fist","spiked fist","slam","hoof","shield"] and t>.53:
		var u=clampf((t-.53)/.45,0,1)
		v.draw_arc(b,(.14+.4*u)*s,0,TAU,25,Color(h,1-u),maxf(1,k*3),true)

# Reuse the same art for equipment lying on the ground.
static func ground(v,where,r,name):
	var key={"Javelin":"javelin","Spear":"spear","Blood Spear":"spear","Handaxe":"handaxe","Dagger":"dagger","Quarterstaff":"quarterstaff","Club":"club","Light Crossbow":"crossbow","Shortbow":"shortbow","Longbow":"longbow","Greatsword":"greatsword","Greataxe":"greataxe","Scimitar":"scimitar","Rapier":"rapier","Shortsword":"shortsword","Gulthias Battleaxe":"axe","Gulthias Staff":"staff","Staff of Frost":"staff"}.get(name,"sword")
	var k=r/(21 if key in ["handaxe","dagger"] else 30)
	v.draw_set_transform(where,-.79,Vector2.ONE*k)
	if key in CARRIED:hafted(v,key,SILVER,WHITE,SILVER,.5)
	elif key in ["longbow","shortbow","crossbow"]:bow(v,key,.1)
	elif key in FLIGHT:projectile(v,key,SILVER)
	else:blade(v,key,SILVER,WHITE)
	v.draw_set_transform(Vector2.ZERO)


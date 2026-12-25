extends RefCounted

# Ground, cliffs and solid landmarks share a world coordinate system with
# the party. All brush marks use their map position, never the encounter RNG.
const BASE={
	"oak":Color("#b58959"), "attic":Color("#94714f"), "plank":Color("#946343"), "rug":Color("#b59369"),
	"stone":Color("#8d8b7c"), "wall":Color("#85858b"), "roof":Color("#63717f"), "crypt":Color("#807d72"),
	"slate":Color("#8a9795"), "amber":Color("#756872"), "brick":Color("#a47659"), "earth":Color("#9e7f5c"),
	"cave":Color("#ad9773"), "damp":Color("#547984"), "ruin":Color("#8b8874"), "ice":Color("#abd4e2"),
	"cobble":Color("#99948a"), "sand":Color("#c3a575"),
	"grass":Color("#8ea45d"), "moor":Color("#9aa85d"), "bridge":Color("#849bad"), "mosaic":Color("#558e8a")
}
const STROKE=Color("#1c2128")
const SHADOW=Color("#10151b66")
const INK=Color("#14191d")
const GOLD=Color("#efc87a")
const SNOW=Color("#daeff6")
const NATURAL=["cave","earth","ruin","sand"]
const Art=preload("res://terrain_art.gd")
const PROP_KEYS={"altar":"A","bed":"B","crate":"C","dining table":"D","chair":"E","forge":"F","bookcase":"G","chest":"H","ice crystal":"I","chain":"J","barrel":"K","statue":"L","mushrooms":"M","anvil":"N","pew":"P","boulder":"S","counter":"U","brazier":"V","well":"W","hay":"X","sarcophagus":"Y","stalagmite":"Z","tree":"T","split rail":"R","post":"Q","water":"~","pit":"O","bell":"!","armor stand":"a","throne":"e","grave":"g","roots":"j","broken column":"k","minecart":"m","crystal":"n","obelisk":"s","bones":"u","cart":"v"}
const FIELD=["moor","grass","ice"]
const TIMBER=["oak","plank","attic"]
const WATER=Color("#337d93")
const SPRUCE=Color("#204640")

static func obstacle(c):
	var prop_name=PROP_KEYS.find_key(c)
	if prop_name!=null:return "The "+str(prop_name)
	return {"~":"Deep water","^":"A rock outcrop","o":"A pillar","t":"The old tree","r":"A standing stone","g":"A stone tomb","f":"A raised bed","b":"A wine vat"}.get(c,"Stone")

# Keep the antialias fringe in pixels at every zoom level.
static func rect(v,r,c,solid=true,w=-1):
	v.draw_rect(Rect2(r.position*v.tile,r.size*v.tile),c,solid,w*v.tile if not solid else -1)
static func curve(v,pts,c,w,aa):
	v.draw_polyline(Transform2D.IDENTITY.scaled(Vector2.ONE*v.tile)*pts,c,w*v.tile,aa)
static func stroke(v,a,b,c,w=.055):
	v.draw_line(a*v.tile,b*v.tile,c,w*v.tile,true)
static func fill(v,x,y,w,h,c):
	v.draw_rect(Rect2(x*v.tile,y*v.tile,w*v.tile,h*v.tile),c)
static func disk(v,p,r,c):
	v.draw_circle(p*v.tile,r*v.tile,c)
static func shape(v,pts,c):
	v.draw_colored_polygon(Transform2D.IDENTITY.scaled(Vector2.ONE*v.tile)*PackedVector2Array(pts),c)
static func ring(v,p,r,c,w=.05):
	v.draw_arc(p*v.tile,r*v.tile,0,TAU,24,c,w*v.tile,true)
static func pick(p,i=0):
	return float(hash(Vector3i(p.x,p.y,i)) & 65535)/65536.0

static func rock(v,p,s,base,r):
	var a=p+Vector2(-.55,.18)*s
	var b=p+Vector2(-.34,-.32-r*.17)*s
	var c=p+Vector2(.14,-.51)*s
	var d=p+Vector2(.51,-.12)*s
	var e=p+Vector2(.39,.35)*s
	var f=p+Vector2(-.13,.45)*s
	var g=p+Vector2(.06,.01)*s
	shape(v,[a,b,c,d,e,f],base.darkened(.32))
	shape(v,[a,b,c,g],base.lightened(.15))
	shape(v,[g,c,d,e],base)
	stroke(v,b,c,base.lightened(.38),.055*s)
	stroke(v,a,f,SHADOW,.07*s)

static func pine(v,p,s,c,snow=false):
	var up=Vector2.UP*s
	var w=Vector2.RIGHT*s*.44
	stroke(v,p,p+up*.45,Color("#28262a"),.12*s)
	for j in 3:
		var m=p+up*(.14+j*.25)
		var h=w*(1.0-.19*j)
		var top=m+up*.65
		shape(v,[m-h,top,m+h,m-up*.11],c.darkened(.23))
		shape(v,[m-h,top,m],c.lightened(.04+j*.06))
		if snow:shape(v,[m-h*.69+up*.21,top,m+h*.56+up*.27,m+up*.17],Color("#accbd6"))

static func river(v,lo,hi):
	# The bridge runs north-south over a glacial cleft at y = -8.
	for j in range(5,-1,-1):
		var band=PackedVector2Array()
		for x in range(lo.x-12,hi.x+13):
			var f=sin(x*.24+.6)*.58+sin(x*.73)*.12
			band.append(Vector2(x,-8+f+sin(x*2.49)*j*.03))
		curve(v,band,[Color("#38798c"),Color("#285b71"),Color("#1b3549"),Color("#375263"),Color("#526c7b"),Color("#7694a2")][j],2.8+j*1.05,true)
	for x in range(lo.x,hi.x):
		for j in 3:
			var p=Vector2(x+pick(Vector2i(x,j)),-8.9+j*.74+sin(x*.24+.6)*.58)
			var wave=PackedVector2Array([p,p+Vector2(.3,-.1),p+Vector2(.6,.03),p+Vector2(.81,-.02)])
			curve(v,wave,Color("#b2e3e977"),.045,true)
		for j in [-1,1]:
			var p=Vector2(x,-8+sin(x*.24+.6)*.58+j*3.6)
			rock(v,p,.5+pick(Vector2i(x,j))*.63,Color("#678597"),.6)
			stroke(v,p+Vector2(-.4,-.23),p+Vector2(.12,-.4),Color("#bbd8e3"),.085)

static func shore(v,points,ground):
	var outline=PackedVector2Array(points)
	outline.append(outline[0])
	curve(v,outline,Color("#183a43"),1.5,true)
	curve(v,outline,Color("#a69a72"),.62,true)
	shape(v,points,ground)
	curve(v,outline,Color("#d1c09866"),.08,true)

static func island_wall(v,points,gaps,stone=false):
	for i in points.size():
		var a:Vector2=points[i]
		var b:Vector2=points[(i+1)%points.size()]
		var steps=maxi(1,ceili(a.distance_to(b)*2))
		for j in steps:
			var p=a.lerp(b,float(j)/steps)
			var skip=false
			for gap in gaps:
				if gap.has_point(p):skip=true;break
			if skip:continue
			var q=a.lerp(b,float(j+1)/steps)
			stroke(v,p,q,Color("#292b25"),.43)
			stroke(v,p,q,Color("#92958a") if stone else Color("#957044"),.25)
			fill(v,p.x-.18,p.y-.23,.36,.46,Color("#777d79") if stone else Color("#685137"))
			stroke(v,p+Vector2(-.11,-.17),p+Vector2(.11,-.17),Color("#c0c4ad") if stone else Color("#c29a62"),.065)

static func island_backdrop(v,lo,hi):
	var style=v.g.active_module().dungeon_data[v.zone].map_style
	fill(v,lo.x,lo.y,hi.x-lo.x+1,hi.y-lo.y+1,Color("#285b6a"))
	for y in range(lo.y-2,hi.y+2,3):
		for x in range(lo.x-2,hi.x+2,4):
			var p=Vector2(x+sin(y*.47),y+sin(x*.31)*.4)
			stroke(v,p,p+Vector2(1.8,-.05),Color("#81bac039"),.05)
			stroke(v,p+Vector2(.3,.19),p+Vector2(1.2,.18),Color("#bed8d21c"),.035)
	# Mainland to the west, two islands, and two physically traversable bridges.
	var bank=[Vector2(lo.x-5,lo.y-4)]
	if lo.x<-20:
		for y in range(lo.y-4,hi.y+5):bank.append(Vector2(-22+sin(y*.17)*.6,y))
		bank.append(Vector2(lo.x-5,hi.y+4))
		shore(v,bank,Color("#354a34"))
	if hi.x>21:
		var east=[Vector2(hi.x+5,lo.y-4)]
		for y in range(lo.y-4,hi.y+5):east.append(Vector2(23+sin(y*.11)*1.1,y))
		east.append(Vector2(hi.x+5,hi.y+4))
		shore(v,east,Color("#354a34"))
	var main=[]
	var keep=[]
	for pair in style.mainland:main.append(Vector2(pair[0],pair[1]))
	for pair in style.keep_island:keep.append(Vector2(pair[0],pair[1]))
	shore(v,main,Color("#45543a"))
	shore(v,keep,Color("#4d5440"))
	# The outside approach connects the bridge to the westward regional road.
	if lo.x<-22:
		fill(v,lo.x-2,-1.6,-20-lo.x,3.2,Color("#786c50"))
		for x in range(lo.x-2,-21):stroke(v,Vector2(x,-.8),Vector2(x+.7,-.8),Color("#a99a6b44"),.09)
	for y in range(lo.y,hi.y+1,3):
		for x in range(lo.x,hi.x+1,3):
			var p=Vector2(x+.4,y+.3)
			if (x<-26 and abs(y)>4 or x>27) and pick(Vector2i(x,y),3)>.4:pine(v,p,1.5,Color("#264b39"))
			elif Geometry2D.is_point_in_polygon(p,PackedVector2Array(main)) or Geometry2D.is_point_in_polygon(p,PackedVector2Array(keep)):
				stroke(v,p,p+Vector2(.18,-.2),Color("#a3aa5d30"),.04)
	island_wall(v,main,[Rect2(-17,-2.7,6,5.4),Rect2(-2.3,11,4.6,10)])
	island_wall(v,keep,[Rect2(-2.3,24,4.6,7)],true)
	for p in [Vector2(-13,-20),Vector2(11,-14),Vector2(12,8),Vector2(-12,19),Vector2(-13,-3),Vector2(-13,3)]:
		fill(v,p.x-.6,p.y-.6,1.2,1.2,Color("#3e392d"))
		fill(v,p.x-.45,p.y-.45,.9,.9,Color("#98744a"))
		fill(v,p.x-.29,p.y-.29,.58,.58,Color("#554936"))
	for p in [Vector2(-12,30),Vector2(12,32),Vector2(-12,44),Vector2(10,45)]:
		fill(v,p.x-.6,p.y-.6,1.2,1.2,Color("#383e3d"))
		fill(v,p.x-.45,p.y-.45,.9,.9,Color("#9ca39a"))
		fill(v,p.x-.25,p.y-.25,.5,.5,Color("#515b58"))
	if v.tile<=10:
		var font=ThemeDB.fallback_font
		v.draw_string(font,Vector2(-14,-23.4)*v.tile,"NIGHTSTONE",HORIZONTAL_ALIGNMENT_CENTER,28*v.tile,12,Color("#f4dfaa"))
		if v.seen.has("nightstone_4") or v.seen.has("nightstone_area_9"):
			v.draw_string(font,Vector2(-14,49.5)*v.tile,"NANDAR KEEP",HORIZONTAL_ALIGNMENT_CENTER,28*v.tile,12,Color("#f4dfaa"))

static func backdrop(v,lo,hi):
	if v.island_village():
		island_backdrop(v,lo,hi)
		return
	var z=v.zone
	var floor_name=v.layer
	var high=z in ["pass","glass"] or (z=="temple" and floor_name=="Upper sanctum")
	var outside=z in ["hill","welton","mill"] or (z=="manor" and floor_name=="Manor grounds") or (z=="krezk" and floor_name=="Valley and abbey") or (z=="wines" and floor_name=="Ground floor")
	var lake=z=="tower"
	var hollow=z in ["den","kilns"] or z=="welton" or (z=="house" and floor_name in ["Dungeon","Lower dungeon"])
	var setting=""
	if v.portable:setting=v.g.active_module().dungeon_data[z].get("map_style",{}).get("setting","")
	outside=outside or setting in ["village","riverside","forest","ruins"]
	high=high or setting in ["mountain","iceberg","cloud"]
	lake=lake or setting in ["riverboat","ship","undersea"]
	hollow=hollow or setting in ["cavern","canyon"]
	var backdrop_color=Color("#101a21")
	if z=="castle":backdrop_color=Color("#141522")
	if z=="temple":backdrop_color=Color("#281f27")
	if z=="house" or z=="brew":backdrop_color=Color("#231d1c")
	if high:backdrop_color=Color("#40596d")
	if hollow:backdrop_color=Color("#25292a")
	if outside:backdrop_color=Color("#233a32")
	if lake:backdrop_color=Color("#1c414b")
	if setting=="village":backdrop_color=Color("#354333")
	if setting=="desert":backdrop_color=Color("#685a42")
	if setting=="foundry":backdrop_color=Color("#302320")
	if setting=="cloud":backdrop_color=Color("#718b9c")
	if setting=="iceberg":backdrop_color=Color("#294959")
	fill(v,lo.x,lo.y,hi.x-lo.x+1,hi.y-lo.y+1,backdrop_color)
	# Low contrast contour bands remain stationary when the map is dragged.
	for j in range(floori(lo.y*.38)-2,ceili(hi.y*.38)+2):
		var band=PackedVector2Array()
		for x in range(lo.x-4,hi.x+4):
			band.append(Vector2(x,j*2.65+sin(x*.22+j*.56)*1.15+sin(x*.53-j*.3)*.31))
		curve(v,band,Color("#d4d7ab08"),1.58,true)
		curve(v,band,Color("#bfdbda0e"),.048,true)
	if z=="hill":
		for j in 7:
			var edge=PackedVector2Array()
			for t in 97:
				var a=t*TAU/96
				var r=5.9+j*1.71+.43*sin(3*a+j*.13)+.21*cos(6*a)
				edge.append(Vector2(cos(a)*r,sin(a)*r*1.16).rotated(.24))
			curve(v,edge,Color("#112e24"),1.12,true)
			curve(v,edge,Color("#516036"),.8,true)
			curve(v,edge,Color("#899056"),.09,true)
	if z=="wines" and outside:
		for x in range(floori(lo.x/2.0),ceili(hi.x/2.0)):
			for j in range(floori(lo.y/4.0),ceili(hi.y/4.0)):
				var p=Vector2(x*2,j*4)
				stroke(v,p,p+Vector2.DOWN*3.55,Color("#3f5031"),.64)
				stroke(v,p,p+Vector2.DOWN*3.55,Color("#6b693d"),.09)
				for i in 5:disk(v,p+Vector2(sin(i*5)*.25,i*.68),.2,Color("#455f3a"))
	# Draw scenery in depth order. No location markers, clues or collision
	# info from rooms in the fog are consulted here.
	for y in range(floori(lo.y*.55)-1,ceili(hi.y*.55)+2):
		for x in range(floori(lo.x*.55)-1,ceili(hi.x*.55)+1):
			var k=Vector2i(x,y)
			var r=pick(k,11)
			var p=Vector2(k)*1.85+Vector2(pick(k,4),pick(k,6))*1.2
			var s=1.1+r*1.43
			if setting=="village":
				# Quiet grass verge behind the cutaway buildings and paved lanes.
				stroke(v,p,p+Vector2(.16,-.2),Color("#89925935"),.045)
				stroke(v,p+Vector2(.1,.04),p+Vector2(.31,-.12),Color("#89925935"),.035)
			elif setting=="iceberg":
				# Sea ice surrounds the lodges; no forest grows on this iceberg.
				rock(v,p,s*.9,Color("#9cbac8"),r)
				stroke(v,p+Vector2(-.45,.6),p+Vector2(.45,.55),Color("#bad9e144"),.055)
			elif setting=="cloud":
				disk(v,p,s*1.4,Color("#c6d5df11"))
			elif lake:
				if p.length()<6.8 and floor_name=="Lakeshore":
					disk(v,p,1.66,Color("#415442"))
					if p.length()>5.1:
						rock(v,p,.47+r*.53,Color("#566052"),r)
						stroke(v,p+Vector2(.34,.17),p+Vector2(.23,-.43),Color("#86824c"),.08)
						stroke(v,p+Vector2(.36,.15),p+Vector2(.49,-.34),Color("#95975d"),.07)
				else:
					stroke(v,p,p+Vector2(s*.65,0),Color("#a5d5c824"),.06)
					stroke(v,p+Vector2(.4,.14),p+Vector2(.88,.14),Color("#95cdd429"),.04)
			elif high:
				if z=="temple" and p.y<12:
					rock(v,p,s*1.3,Color("#39323a"),r)
				elif r<.42:
					pine(v,p,s*1.24,SPRUCE,true)
				else:
					rock(v,p,s,Color("#657e94") if r>.64 else Color("#435a72"),r)
					stroke(v,p+Vector2(-.35,-.4)*s,p+Vector2(.13,-.5)*s,SNOW,.1)
			elif outside and not (z=="welton" and p.y<9):
				if z=="hill" and p.length()<15.8:continue
				if z=="wines" and absf(p.x)<18:continue
				if r<.75:pine(v,p,s*1.12,Color("#2c5346").darkened(pick(k,5)*.28))
				else:rock(v,p,s*.6,Color("#414c3e"),r)
			elif hollow or z=="welton":
				var stone=Color("#353733").darkened(r*.34)
				rock(v,p,s*1.21,stone,r)
				if r<.66:rock(v,p+Vector2(.64,-.54),.44+r*.8,stone.darkened(.15),1-r)
			elif r>.56:
				stroke(v,p,p+Vector2(.52,.32),Color("#a8997512"),.06)
				disk(v,p+Vector2(.22,.25),.052,Color("#ddd3a027"))
	if setting=="village":
		# A perimeter beyond the walking grid establishes the walled village.
		# It is scenery only; it never conceals a usable lane or room threshold.
		var town_lo=Vector2i(999,999)
		var town_hi=Vector2i(-999,-999)
		for r in v.rooms.values():
			town_lo=Vector2i(mini(town_lo.x,int(r[0])-6),mini(town_lo.y,int(r[1])-6))
			town_hi=Vector2i(maxi(town_hi.x,int(r[0])+6),maxi(town_hi.y,int(r[1])+6))
		for y in range(maxi(lo.y,town_lo.y),mini(hi.y,town_hi.y)+1):
			for x in range(maxi(lo.x,town_lo.x),mini(hi.x,town_hi.x)+1):
				if x!=town_lo.x and x!=town_hi.x and y!=town_lo.y and y!=town_hi.y:continue
				var p=Vector2(x,y)
				fill(v,p.x-.49,p.y-.43,.98,.86,Color("#302a22"))
				for j in [-.28,0,.28]:
					fill(v,p.x+j-.1,p.y-.38,.2,.73,Color("#846140"))
					stroke(v,p+Vector2(j-.04,-.29),p+Vector2(j-.04,.27),Color("#b58b55"),.045)
	# Keep the silhouettes of the paths and walls legible against the scenery.
	if hollow:fill(v,lo.x,lo.y,hi.x-lo.x+1,hi.y-lo.y+1,Color("#10162072"))
	if high:fill(v,lo.x,lo.y,hi.x-lo.x+1,hi.y-lo.y+1,Color("#1c33434f"))
	if z=="pass" and floor_name=="Tsolenka Pass":river(v,lo,hi)

static func tile(v,k,mat,active,lane):
	var p=Vector2(k)
	var a=p-Vector2(.5,.5)
	var r=pick(k)
	var c=BASE[mat].darkened(r*.087)
	if lane:c=c.lightened(.09)
	if not active:c=c.darkened(.27)
	fill(v,a.x,a.y,1.009,1.009,c)
	var shine=c.lightened(.21)
	var line=c.darkened(.21)
	if mat in TIMBER:
		for j in 3:
			var y=a.y+j/3.0
			stroke(v,Vector2(a.x,y),Vector2(a.x+1,y),line,.044)
			var x=a.x+pick(k,j+1)
			stroke(v,Vector2(x,y+.12),Vector2(lerpf(x,a.x+1,.62),y+.12),shine,.022)
			if (k.x+j+k.y)%3==0:stroke(v,Vector2(x,y),Vector2(x,y+.33),line,.04)
	elif mat in FIELD or mat in NATURAL:
		var u=a+Vector2(.17+.55*r,.24+.59*pick(k,4))
		if mat=="ice":
			if r>.55:
				stroke(v,a+Vector2(.08,.1),u,shine,.068)
				stroke(v,u,a+Vector2(.78,.92),shine,.038)
				stroke(v,u,u+Vector2(.23,-.07),line,.03)
			else:
				disk(v,u,.095,shine)
				stroke(v,u+Vector2(.1,.15),u+Vector2(.25,.03),Color("#eaf6fc97"),.061)
		elif mat in FIELD:
			for j in [-1,0,1]:
				stroke(v,u,u+Vector2(.125*j,-.17+.05*abs(j)),line,.045)
			if r>.8:disk(v,u+Vector2(.06,-.18),.052,Color("#f0d686"))
		else:
			disk(v,u,.08,line)
			disk(v,u-Vector2(.02,.04),.043,shine)
			disk(v,u+Vector2(.12,.075),.045,line)
		rect(v,Rect2(a,Vector2.ONE),Color("#1b271e1a"),false,.036)
	else:
		var grout=.05 if mat!="amber" else .068
		rect(v,Rect2(a,Vector2.ONE),line,false,grout)
		stroke(v,a+Vector2(.09,.07),a+Vector2(.91,.07),shine,.035)
		if mat=="brick":
			stroke(v,a+Vector2(0,.5),a+Vector2(1,.5),line,.05)
			stroke(v,p,p+Vector2(0,.5),line,.055)
		elif mat in ["mosaic","amber"] and (k.x+k.y)%2==0:
			var tint=Color("#e2b566") if mat=="mosaic" else Color("#d18946")
			for d in [Vector2.UP,Vector2.DOWN]:
				var h=d.orthogonal()*.34
				stroke(v,p+h,p+d*.34,tint,.045)
				stroke(v,p-h,p+d*.34,tint,.045)
		elif mat=="damp" and r>.46:
			stroke(v,p-Vector2(.36,.01),p+Vector2(.13,-.05),Color("#8bbac3"),.052)
			stroke(v,p+Vector2(.12,.1),p+Vector2(.39,.09),Color("#91c9ca"),.04)
		elif mat=="bridge" and v.zone=="pass" and k.x!=-3:
			var side=signi(k.x+3)
			shape(v,[p+Vector2(.43*side,-.48),p+Vector2((.14+r*.23)*side,-.1),p+Vector2(.43*side,.49)],SNOW)
		elif mat=="roof":
			v.draw_arc((p+Vector2(0,-.1))*v.tile,.46*v.tile,0,PI,10,line,.067*v.tile,true)
		elif r>.76:
			stroke(v,a+Vector2(.25,0),p,line,.036)
			stroke(v,p,p+Vector2(-.1,.21),line,.032)

static func wall(v,k,d,mat,other):
	var n=Vector2(d)
	var mid=Vector2(k)+n*.5
	var t=n.orthogonal()
	var end=t*.51
	var p=mid-end
	var q=mid+end
	var r=pick(k,15+d.x+3*d.y)
	var outside=false
	if v.portable:
		var owner=v.owners.get(k,"")
		if owner!="" and v.rooms[owner].size()>8:outside=v.rooms[owner][8].get("exterior",false)
		if k in v.lanes and v.g.active_module().dungeon_data[v.zone].get("map_style",{}).get("setting","") in ["village","island_village"]:outside=true
	if outside and not other and mat not in ["ice","plank"]:
		stroke(v,p,q,Color("#242c26"),.13)
		stroke(v,p-n*.06,q-n*.06,BASE[mat].lightened(.2),.06)
		return
	if not other and mat in FIELD:
		var col=Color("#d5e3ef") if mat=="ice" else Color("#718045")
		stroke(v,p,q,col.darkened(.5),.22)
		stroke(v,p-n*.06,q-n*.06,col,.12)
		if r>.34:
			rock(v,mid+n*.22,.35+r*.39,col.darkened(.32),r)
		return
	if not other and mat in NATURAL:
		# Jagged faces break up the outline, but leave the tile center clear.
		var col=Color("#635a50") if mat!="ruin" else Color("#665f57")
		var depth=.27+r*.41
		stroke(v,p-n*.055,q-n*.055,SHADOW,.22)
		var a=p+t*.1+n*.22
		var b=mid+n*depth+t*(r-.5)*.44
		var c=q-t*.06+n*.21
		shape(v,[p,a,b,c,q],col.darkened(.3))
		shape(v,[a,b,mid],col.lightened(.08))
		shape(v,[mid,b,c],col.darkened(r*.32))
		stroke(v,p,mid+n*.08,INK,.084)
		stroke(v,mid+n*.08,q,INK,.081)
		stroke(v,a,b,col.lightened(.3),.06)
		if r>.6:rock(v,mid+n*depth,.5,col,r)
		return
	var width=.26 if not other else .16
	var color=Color("#817970")
	if mat in TIMBER or mat=="rug":color=Color("#694530")
	elif mat=="amber":color=Color("#865335")
	elif mat in ["bridge","ice"]:color=Color("#8092a0")
	elif mat=="crypt":color=Color("#565761")
	stroke(v,p-n*.085,q-n*.085,SHADOW,width+.2)
	stroke(v,p,q,INK,width+.105)
	stroke(v,p,q,color,width)
	var bright=SNOW if mat=="bridge" else color.lightened(.39)
	stroke(v,p-n*.05,q-n*.05,bright,.053)
	stroke(v,p-n*width*.55,p+n*width*.55,STROKE,.065)
	if mat in ["bridge","plank"] or (mat=="wall" and r<.28):
		disk(v,mid,.185,INK)
		disk(v,mid,.127,bright)
	if mat=="amber":
		stroke(v,p+n*.062,q+n*.062,Color("#efa64e"),.041)

static func feature(v,p,ch):
	var prop_name=PROP_KEYS.find_key(ch)
	if prop_name!=null and prop_name not in ["water","pit","bell"]:
		Art.prop(v,Rect2((p-Vector2.ONE*.5)*v.tile,Vector2.ONE*v.tile),prop_name)
		return
	if ch=="O":
		# The missing Nightstone monument leaves a clearly solid crater.
		disk(v,p,.48,Color("#4e4034"));disk(v,p,.36,Color("#171c21"))
		ring(v,p,.43,Color("#b5a28a"),.085)
		return
	if ch=="!":
		stroke(v,p+Vector2(-.36,.4),p+Vector2(-.36,-.4),Color("#67442d"),.14)
		stroke(v,p+Vector2(.36,.4),p+Vector2(.36,-.4),Color("#67442d"),.14)
		stroke(v,p+Vector2(-.4,-.4),p+Vector2(.4,-.4),Color("#a87844"),.14)
		shape(v,[p+Vector2(-.14,-.3),p+Vector2(.14,-.3),p+Vector2(.29,.15),p+Vector2(-.29,.15)],Color("#c9a35c"))
		disk(v,p+Vector2(0,.21),.07,Color("#edd69a"))
		return
	match ch:
		"~":
			fill(v,p.x-.504,p.y-.504,1.01,1.01,WATER)
			for i in 3:
				var a=p+Vector2(-.36,-.28+i*.26)
				stroke(v,a,a+Vector2(.43+(i%2)*.24,-.045),Color("#82c3ca"),.054)
			for d in v.DIR:
				if v.features.get(Vector2i(p)+d,"")!="~":
					var m=p+Vector2(d)*.44
					var h=Vector2(d).orthogonal()*.5
					stroke(v,m-h,m+h,Color("#233d49"),.115)
					stroke(v,m-h-Vector2(d)*.05,m+h-Vector2(d)*.05,Color("#b4dcd9"),.04)
		"^":rock(v,p,1.09,Color("#625958"),.7)
		"o","b":
			var stone=ch=="o"
			var c=Color("#a8a6a0") if stone else Color("#99532f")
			disk(v,p+Vector2(.08,.12),.51,SHADOW)
			disk(v,p,.5,INK)
			disk(v,p,.424,c.darkened(.3))
			ring(v,p,.34,c.lightened(.36),.085)
			disk(v,p-Vector2(.03,.02),.235,c if stone else Color("#642339"))
			if not stone:stroke(v,p-Vector2(.13,.06),p+Vector2(.03,-.1),Color("#d36c73"),.065)
		"r":
			rock(v,p,1.0,Color("#636657"),.75)
			stroke(v,p+Vector2(.1,-.26),p-Vector2(-.1,-.12),Color("#fbe7a5"),.064)
		"g":
			fill(v,p.x-.36,p.y-.46,.73,.93,INK)
			fill(v,p.x-.28,p.y-.38,.56,.76,Color("#747471"))
			stroke(v,p+Vector2(0,-.25),p+Vector2(0,.25),SNOW,.08)
			stroke(v,p+Vector2(-.16,-.1),p+Vector2(.16,-.1),SNOW,.08)
		"f":
			fill(v,p.x-.5,p.y-.38,1,.76,Color("#574333"))
			for i in [-.28,.24]:
				disk(v,p+Vector2(i,0),.24,SPRUCE)
				disk(v,p+Vector2(i,-.06),.17,Color("#689453"))
		"t":
			disk(v,p,.48,Color("#49302b"))
			ring(v,p,.31,Color("#7f4634"),.07)

static func carpet(v,p,r):
	var bounds=Rect2(p-Vector2(r.x,r.y),Vector2(r.x*2,r.y*2))
	rect(v,bounds,Color("#792931"))
	rect(v,bounds.grow(-.105),Color("#e2b86f"),false,.065)
	rect(v,bounds.grow(-.21),Color("#a45442"),false,.043)
	for i in range(-int(r.x*3),int(r.x*3)+1):
		for d in [-1,1]:
			var t=p+Vector2(i/3.0,r.y*d)
			stroke(v,t,t+Vector2(0,.12*d),GOLD,.05)
	ring(v,p,minf(.76,r.y*.74),GOLD,.052)
	for d in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
		shape(v,[p+d*.55,p+d.orthogonal()*.12,p-d.orthogonal()*.12],GOLD)

static func landmark(v,id,p,r):
	if r[4]=="rug":carpet(v,p,Vector2(minf(2.5,r[2]-.28),minf(1.3,r[3]-.28)))
	if r[5]=="circle":
		ring(v,p,r[3]-.98,Color("#3d4928bb"),.15)
		ring(v,p,r[3]-1.24,Color("#c8b979"),.066)
		ring(v,p,r[3]-1.68,Color("#736239"),.07)
	if id=="Y4":
		var root=p+Vector2(-1,-.6)
		for i in 15:
			var d=Vector2.from_angle(i*TAU/15)
			var join=root+d*.89
			var arm=join+d.rotated(sin(i*4)*.52)*.77
			stroke(v,root,join,Color("#371d1e"),.35)
			stroke(v,join,arm,Color("#5b2921"),.17)
			stroke(v,arm,arm+d.rotated(.61)*.5,Color("#662d22"),.105)
			stroke(v,arm,arm+d.rotated(-.84)*.32,Color("#8b3732"),.073)
			disk(v,arm,.11,Color("#c44f37"))
	if id=="Y2":
		for j in [-3,0,3]:
			for i in 5:
				var q=p+Vector2(j,.36)+Vector2.from_angle(i*2.38)*.47
				rock(v,q,.68,Color("#786e56"),.58)
	if id in ["T1","T3","T7","T9"]:
		for i in [-1,1]:
			var a=p+Vector2(i*2,0)
			rect(v,Rect2(a-Vector2.ONE*.52,Vector2.ONE*1.04),STROKE)
			rect(v,Rect2(a-Vector2.ONE*.4,Vector2.ONE*.8),Color("#556a79"))
			stroke(v,a-Vector2(.42,.36),a+Vector2(.43,-.36),SNOW,.14)
		if id=="T3" and not v.g.flag("flame"):
			for j in range(-5,6):
				var q=p+Vector2(j*.31,-.52)
				disk(v,q,.41,Color("#58f0a04a"))
				shape(v,[q-Vector2(.22,0),q+Vector2(.13,-.47-abs(sin(j*7))*.54),q+Vector2(.22,0)],Color("#148364"))
				shape(v,[q-Vector2(.09,0),q+Vector2(.08,-.43),q+Vector2(.1,0)],Color("#baff94"))
	if id=="V1":
		var a=p+Vector2(-1,.3)
		for d in [-1,1]:
			for i in [-1,1]:disk(v,a+Vector2(d*.73,i*.58),.24,INK)
		rect(v,Rect2(a-Vector2(1,.62),Vector2(2,1.24)),Color("#472828"))
		rect(v,Rect2(a-Vector2(.91,.51),Vector2(1.82,1.02)),Color("#843241"))
		for i in [-.75,-.3,.3,.75]:stroke(v,a+Vector2(i,-.51),a+Vector2(i,.51),GOLD,.08)
	if id in ["V4","V5","V6","V7"]:
		var bounds=Rect2(p-Vector2.ONE*1.23,Vector2.ONE*2.46)
		rect(v,bounds,Color("#201d21"))
		rect(v,bounds.grow(-.14),Color("#775742"))
		for i in range(-2,3):
			stroke(v,p+Vector2(i*.43,-1),p+Vector2(i*.43,1),Color("#ba8b56"),.3)
		for d in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			disk(v,p+d*1.15,.235,INK)
			disk(v,p+d*1.15,.145,Color("#ac9f8e"))
	if id in ["O1","O2"]:
		var a=p+Vector2(-1.15,.25)
		for i in 14:
			var d=Vector2.from_angle(TAU*i/14)
			stroke(v,a+d*1.18,a+d*1.51,Color("#392d23"),.28)
		disk(v,a,1.32,Color("#453329"))
		disk(v,a,1.15,Color("#92826d"))
		ring(v,a,.97,Color("#cbb893"),.078)
		stroke(v,a-Vector2(.54,1.14),a+Vector2(.54,1.14),Color("#493325"),.26)
		disk(v,a,.33,INK)
		disk(v,a,.18,GOLD)
	if id in ["X5","X33","X42","X40"]:
		for side in [-1,1]:
			var a=p+Vector2((r[2]-.73)*side,.1)
			disk(v,a,.94,Color("#ff92241e"))
			shape(v,[a+Vector2(-.33,.44),a+Vector2(-.42,-.37),a+Vector2(.09,-1.07),a+Vector2(.43,-.38),a+Vector2(.26,.44)],Color("#803411"))
			shape(v,[a+Vector2(-.33,.37),a+Vector2(-.36,-.31),a+Vector2(.09,-1.07),a+Vector2(.01,.28)],Color("#ed9635"))
			stroke(v,a+Vector2(-.3,-.27),a+Vector2(.08,-.96),Color("#ffdc80"),.07)
	if id in ["38","Z7","K15","K86"]:
		ring(v,p,1.72,Color("#433a37"),.24)
		ring(v,p,1.51,Color("#e6c484"),.08)
		ring(v,p,1.23,Color("#41373a"),.12)
	if id=="lab":
		for j in [-2.3,2.3]:
			ring(v,p+Vector2(j,0),1.1,Color("#5ce2e3"),.086)
			ring(v,p+Vector2(j,0),.88,Color("#28606c"),.12)
	if id=="parley":
		var a=p+Vector2(0,.6)
		disk(v,a,1.29,Color("#ee81282e"))
		disk(v,a,.72,Color("#5a3927"))
		for i in 8:rock(v,a+Vector2.from_angle(PI*i/4)*.69,.35,Color("#585047"),.6)
		disk(v,a,.51,Color("#f17932"))
		disk(v,a,.33,Color("#ffd477"))
	if id=="K84":
		# Sealed vaults are islands in the common floor. No text or props
		# on them until their individual threshold has been crossed.
		for j in 40:
			var key="Crypt "+str(j+1)
			if key in v.seen:continue
			var a=Vector2(v.center(key))
			fill(v,a.x-1.5,a.y-1.5,3,3,Color("#39343a"))
			rect(v,Rect2(a-Vector2(1.12,1.12),Vector2(2.24,2.24)),Color("#524b47"),false,.145)
			stroke(v,a-Vector2(.55,0),a+Vector2(.55,0),Color("#72645a"),.08)
			stroke(v,a-Vector2(0,.55),a+Vector2(0,.55),Color("#72645a"),.08)

static func paint(v):
	var zero=v.pos(Vector2i.ZERO)
	var lo=Vector2i((-zero/v.tile).floor())-Vector2i(2,2)
	var hi=Vector2i(((v.size-zero)/v.tile).ceil())+Vector2i(2,2)
	var bounds=Rect2i(lo,hi-lo)
	v.draw_set_transform(zero)
	backdrop(v,lo,hi)
	var visible=[]
	for k in v.finishes:
		if bounds.has_point(k):visible.append(k)
	for k in visible:
		var p=Vector2(k)-Vector2(.73,.65)
		fill(v,p.x,p.y,1.56,1.59,Color("#14171988"))
	for k in visible:
		var lane=k in v.lanes
		var active=v.lanes[k] if lane else v.owners[k]==v.here
		tile(v,k,v.finishes[k],active,lane)
	for k in v.features:
		if bounds.has_point(k) and not v.grouped_features.has(k):feature(v,Vector2(k),v.features[k])
	for group in v.feature_regions.values():
		var r=Rect2(group.rect)
		if bounds.intersects(r):Art.prop(v,Rect2((r.position-Vector2.ONE*.5)*v.tile,r.size*v.tile),group.kind)
	for id in v.seen:
		if bounds.grow(8).has_point(v.center(id)) or id=="K84":landmark(v,id,Vector2(v.center(id)),v.rooms[id])
	for k in visible:
		for d in v.DIR:
			var q=k+d
			if v.connections.has([k,q]):continue
			var other=v.finishes.has(q)
			if other:
				if k in v.lanes and q in v.lanes and v.paths[k]==v.paths[q]:continue
				if k in v.owners and q in v.owners and v.owners[k]==v.owners[q]:continue
				if d.x+d.y<0:continue
			wall(v,k,d,v.finishes[k],other)
	v.draw_set_transform(Vector2.ZERO)

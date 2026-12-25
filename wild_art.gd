extends RefCounted

# 1280 × 800 stage. The visual clock and trigonometric particle paths are
# deterministic. Neither a fast frame nor a slow one consumes combat RNG.
const STRIKE=1.38
const FACE=1.68
const GOLD=Color("#f6c678")
const IVORY=Color("#fff4ce")
const MINT=Color("#71ffea")
const LILAC=Color("#cf9bff")
const INK=Color("#0d0920")
const NIGHT=Color("#09071b")
const VIOLET=Color("#7d34ef")
const PINK=Color("#eb69e8")
const MID=Vector2(640,373)

static func tint(c,a):
	return Color(c,clampf(a,0,1))
static func ramp(t,start,length):
	var x=clampf((t-start)/length,0,1)
	return x*x*(3-2*x)
static func at(c,r,angle):
	return c+Vector2.from_angle(angle)*r
static func grain(n):
	return fposmod(sin(n*71.915+7.17)*21875.5,1.0)
static func star(v,c,s,color):
	var pts=[]
	for q in 8:
		pts.append(at(c,s*(1.0 if q%4==2 else .69 if q%2==0 else .21),q*PI/4))
	v.fill(pts,color)
static func diamond(v,p,s,edge,inside):
	var a=[p+Vector2(0,-s),p+Vector2(s,0),p+Vector2(0,s),p-Vector2(s,0)]
	v.fill(a,inside)
	v.stroke(a+[a[0]],edge,1.4)

# Build an icosahedron and a pentagonal trapezohedron. Rest each solid on
# the designated face normal, then rotate the actual vertices during the toss.
static func shape(twenty):
	var n=5
	var up=Vector3(0,0,1.0 if twenty else 1.16)
	var z=1.0/sqrt(5.0) if twenty else up.z*(1.0-cos(PI/5))/(1.0+cos(PI/5))
	var r=sqrt(1.0-z*z) if twenty else 1.0
	var pts=[]
	for k in 10:
		pts.append(Vector3(cos(k*PI/n)*r,sin(k*PI/n)*r,z if k%2==0 else -z))
	var faces=[]
	for i in n:
		var a=pts[i*2]
		var b=pts[i*2+1]
		var d=pts[(i*2+2)%10]
		var e=pts[(i*2+3)%10]
		if twenty:faces.append_array([[up,a,d],[d,a,b],[b,e,d],[-up,e,b]])
		else:faces.append_array([[up,a,b,d],[-up,e,d,b]])
	var f=faces[0]
	var front=(f[1]-f[0]).cross(f[2]-f[0]).normalized()
	if front.dot(up)<0:front=-front
	var right=front.cross(up).normalized()
	var basis=Basis(right,front.cross(right),front).transposed()
	for face in faces:
		for j in face.size():face[j]=basis*face[j]
	return faces
static var ten=shape(false)
static var twenty_sides=shape(true)

static func die(v,c,r,progress,result,kind):
	var is_d20=kind==20
	var faces=twenty_sides if is_d20 else ten
	var dark=Color("#180c3b") if kind!=1 else Color("#051e32")
	var light=Color("#9a5af7") if kind!=1 else Color("#1aa0a3")
	var rim=Color("#e3bbff") if kind!=1 else MINT
	var s=-1 if kind==10 else 1
	var turn=1.0-clampf(progress,0,1)
	var spin=turn*(.31+turn*.69)*TAU
	var rotation=Basis.from_euler(Vector3(spin*1.55,spin*s*1.35+.085*s,spin*.62*s))
	var center=c+Vector2(s*(r*1.45*turn*turn),-r*(.4*turn+absf(sin(turn*PI*2.5))*turn*.65))
	var scale_=r*(1.0-.27*turn+.07*sin(18*turn))
	v.glow(center,r*1.91,tint(light,.72))
	var sides=[]
	for i in faces.size():
		var f=faces[i]
		var pts=[]
		var middle=Vector3.ZERO
		for k in f:
			var p=rotation*k
			pts.append(center+Vector2(p.x,p.y)*scale_*2.64/(3.1-p.z))
			middle+=p/f.size()
		var normal=rotation*((f[1]-f[0]).cross(f[2]-f[0])).normalized()
		if normal.dot(middle)<0:normal=-normal
		if normal.dot(Vector3(0,0,3.1)-middle)<=.002:continue
		sides.append([middle.z,pts,normal,i])
	sides.sort_custom(func(a,b):return a[0]<b[0])
	for face in sides:
		var pts=face[1]
		var normal=face[2]
		var lit=clampf(.42+.43*normal.dot(Vector3(-.8,-.64,.26))+.065*sin(face[3]*15.0),.07,.98)
		var main=face[3]==0
		var col=dark.lerp(light,.36 if main else lit)
		v.fill(pts,col)
		var ctr=Vector2.ZERO
		for p in pts:ctr+=p/pts.size()
		if normal.z>.18:
			var inside=[]
			for p in pts:inside.append(ctr.lerp(p,.88))
			v.fill(inside,col.lerp(dark,.26))
			v.stroke(inside+[inside[0]],tint(rim,.43),1.0)
		v.stroke(pts+[pts[0]],tint(rim,.92 if main else .74),2.1 if main else 1.4)
		if main and turn<.105:
			var point=ctr+Vector2(0,r*(.062 if not is_d20 else .007))
			var digits=str(result) if kind!=10 else "%02d"%result
			var fs=r*(.50 if is_d20 else .67 if kind==10 else .81)
			v.words(point+Vector2(0,2),digits,fs,INK,r*.94,true)
			v.words(point,digits,fs,tint(IVORY,ramp(.105-turn,0,.07)),r*.94,true)
		elif normal.z>.42:
			star(v,ctr,maxf(1,r*.081*normal.z),tint(rim,.63))

static func check(v,m,t):
	var stop=.78
	var c=Vector2(640,110)
	var pulse=ramp(t,.68,.11)
	var win=m.d20==20
	var accent=GOLD if win and t>=stop else LILAC
	var y=-24*(1-ramp(t,0,.18))
	c.y+=y
	var frame=[c+Vector2(-320,0),c+Vector2(-275,-70),c+Vector2(275,-70),c+Vector2(320,0),c+Vector2(275,70),c+Vector2(-275,70)]
	v.glow(c,310,tint(VIOLET,.32))
	v.fill(frame,Color("#100923f8"))
	v.stroke(frame+[frame[0]],GOLD,2.0)
	for k in [-1,1]:star(v,c+Vector2(296*k,0),11,GOLD)
	v.box(c.x-104,c.y-43,1.2,86,tint(GOLD,.66))
	var loc=c+Vector2(-190,0)
	v.ring(loc,56,tint(accent,.65),1.2)
	v.ring(loc,61,tint(GOLD,.47),1)
	preload("res://twenty.gd").toss(v,v.regular,loc,-104,51,m.d20,clampf(t/stop,0,1),1.0,1.0,1,v.stage_transform)
	var label=c+Vector2(83,0)
	v.words(label+Vector2(0,-38),"WILD MAGE    /    "+m.who,19,GOLD,329,true)
	var verdict="d20   ·   rolling" if t<stop else "d20   ·   %d"%m.d20
	v.words(label,verdict,33,IVORY,310,true)
	v.words(label+Vector2(0,40),"Surge on a natural 20" if t<stop else "NATURAL 20     /     SURGE!" if win else "No surge    ·    20 needed",18,accent,320)
	if pulse>0 and win:
		v.glow(loc,104,tint(GOLD,pulse*(1-ramp(t,.8,.38))*.48))

static func channel(v,c,t,r,energy):
	# Two counter-rotating inscriptions, a star polygon and tiny ticks.
	for rad in [r-29,r-24,r-6,r]:
		v.ring(c,rad,tint(GOLD if rad<r-10 else LILAC,.27*energy),1.1)
	for j in 72:
		var a=t*.063+j*TAU/72.0
		var length=16 if j%6==0 else 9 if j%3==0 else 4
		v.stroke([at(c,r-23,a),at(c,r-23+length,a)],tint(GOLD,energy*(.66 if j%3==0 else .32)),1.25)
	for j in 12:
		var a=-t*.097+j*PI/6
		var x=at(c,r-41,a)
		v.stroke([x,at(c,r-41,a+PI*5/6)],tint(LILAC,.14*energy),1.35)
		v.ring(c,r+7,tint(LILAC,.68*energy),2,a+.035,PI/6-.07)
		diamond(v,at(c,r+7,a),5.3,tint(GOLD,.9*energy),INK)
		if j%3==0:star(v,at(c,r+7,a),13,IVORY)

static func bolt(v,c,angle,r,age,seed):
	var path=[at(c,60,angle)]
	var ray=Vector2.from_angle(angle)
	var p=ray.orthogonal()
	for k in 19:
		var u=float(k+1)/19.0
		var jitter=(grain(seed*777+k*11+floor(age*13))-0.5)*r*.14*sin(u*PI)
		path.append(c+ray*lerpf(60,r,u)+p*(jitter+sin(u*7+seed)*32))
	var alpha=clampf(.84-age*.86,0,1)
	v.stroke(path,tint(VIOLET,.25*alpha),11)
	v.stroke(path,tint(PINK if seed%2==0 else MINT,.65*alpha),3.3)
	v.stroke(path,tint(Color.WHITE,alpha),1.1)

static func border(v,t):
	for s in [-1,1]:
		var x=640+s*600
		v.box(x,77,1,646,tint(GOLD,.43))
		v.box(x+s*6,104,1,592,tint(LILAC,.33))
		star(v,Vector2(x,404),11,GOLD)
		for m in [-1,1]:
			var q=Vector2(x,400+m*360)
			var a=Vector2(-s,0)
			var b=Vector2(0,-m)
			var line=[q+a*480,q+a*38,q+b*38,q+b*107]
			v.stroke(line,tint(GOLD,.65),1.3)
			v.stroke([q+a*120+b*6,q+a*51+b*6,q+b*51+a*6,q+b*120+a*6],tint(GOLD,.44),1)
			star(v,q+Vector2(-s,-m)*12,13.5,GOLD)
			diamond(v,q+a*477,5,GOLD,INK)
	for y in [40,760]:
		for j in 5:
			star(v,Vector2(640+(j-2)*29,y),11 if j==2 else 5,GOLD if j==2 else LILAC)

static func paint(v,m,t):
	if m.check:
		check(v,m,t)
		return
	v.box(0,0,1280,800,Color("#09061aed"))
	var charge=ramp(t,0,.53)
	var impact=maxf(t-STRIKE,0)
	var ripple=ramp(impact,0,.68)
	var reveal=ramp(t,FACE,.32)
	var power=sin(PI*ripple)
	var goldrush=t>=STRIKE
	v.glow(MID+Vector2(-193,0),490,tint(VIOLET,.57))
	v.glow(MID+Vector2(201,10),500,Color("#103260aa"))
	v.glow(MID,310+power*193,tint(PINK,.26+.21*power))
	for j in 137:
		var c=Vector2(44+grain(8*j+1)*1192,fposmod(grain(7*j)*740-t*(5+13*grain(7*j+1)),740)+30)
		var k=1.25+.99*sin(t*2+19*j)
		if j%8==0:star(v,c,k*2.85,tint(LILAC if j%3 else GOLD,.88))
		else:v.disc(c,k*.72,tint(MINT if j%2 else IVORY,.58))
	channel(v,MID,t,227+(1-charge)*78+23*power,charge*.93)
	for s in [-1,1]:
		var side=MID+Vector2(595*s,0)
		v.glow(side,200,tint(VIOLET,.27))
		for k in 3:v.ring(side,132+25*k,tint(LILAC,.18),1.3,PI*.5*s,PI)
		for k in 18:
			var q=PI*.5*s+(k+.5)*PI/18
			var p=at(side,181,q)
			v.stroke([p,at(side,188+7*int(k%3==0),q)],tint(GOLD,.5))
		for k in 4:
			var a=PI*.5*s+(k+.5)*PI/4
			star(v,at(side,157,a),10,GOLD)
	if goldrush:
		for k in 3:
			var z=ramp(impact,k*.075,.88)
			if z>0 and z<1:v.ring(MID,80+560*z,tint(GOLD if k==1 else MINT,.65*(1-z)),2.8-1.6*z)
		if impact<.95:
			for k in 9:bolt(v,MID,k*TAU/9+.16,290+grain(k)*320,impact,k)
		for k in 106:
			var angle=k*2.39996
			var speed=230+grain(2*k)*460
			var life=impact/(.82+grain(k+1)*1.02)
			if life>=1:continue
			var p=at(MID,speed*(1-pow(1-life,3)),angle)
			p.y+=85*life*life
			v.stroke([p,p-Vector2.from_angle(angle)*(14-10*life)],tint(GOLD if k%3 else MINT,.96*(1-life)),2.25)
	border(v,t)
	v.box(314,56,652,157,Color("#0c092567"))
	var tag=m.origin+"     /     "+m.who
	v.words(Vector2(640,86),tag,21,IVORY,745)
	v.glow(Vector2(635,156),312,tint(VIOLET,.16*charge))
	var title_y=151+10*(1-charge)
	var fs=77+11*charge+7*power
	v.words(Vector2(640,title_y+5),"WILD MAGIC",fs,INK,944,true)
	v.words(Vector2(640,title_y+2),"WILD MAGIC",fs,Color("#905137"),944,true)
	v.words(Vector2(640,title_y),"WILD MAGIC",fs,GOLD.lerp(IVORY,.71+power*.27),944,true)
	for s in [-1,1]:
		var c=MID+Vector2(121*s,0)
		var col=LILAC if s<0 else MINT
		for k in 5:
			var angle=t*s*1.25+k*TAU/5
			v.ring(c,112,tint(col,.55),1.3,angle,.56)
			star(v,at(c,112,angle),6,col)
		var stop=1.12 if s<0 else STRIKE
		var p=clampf((t-.13)/float(stop-.13),0,1)
		var face=(floori(m.roll/10.0)%10)*10 if s<0 else m.roll%10
		if t>=.13:die(v,c,94,p,face,10 if s<0 else 1)
		v.words(c+Vector2(0,128),"T E N S" if s<0 else "O N E S",14,col,135)
	v.glow(MID,65,tint(IVORY,.25+.34*power))
	star(v,MID,8+12*power,IVORY)
	# Keep stage text off the illustrated parts of the seal.
	v.box(138,530,1004,184,Color("#0b081ef2"))
	for s in [-1,1]:
		v.stroke([Vector2(640+s*126,547),Vector2(640+s*407,547)],tint(GOLD,.64))
		diamond(v,Vector2(640+s*118,547),5.5,GOLD,INK)
		star(v,Vector2(640+s*416,547),8,GOLD)
	v.words(Vector2(640,546),"d100   •   %02d"%m.roll if goldrush else "Rolling d100",29,GOLD,215,true)
	if reveal>0:
		var y=594+13*(1-reveal)
		v.words(Vector2(640,y),m.title,45,tint(IVORY,reveal),940,true)
		if m.extra!="":
			var branch=ramp(t,FACE+.26,.26)
			v.words(Vector2(640,641),m.extra if branch>0 else "Rolling "+m.extra.get_slice(" ",0),23+6*sin(PI*branch),tint(MINT,reveal),945)
			reveal=ramp(t,FACE+.43,.19)
		if m.rows.size()==1:
			v.words(Vector2(640,680 if m.extra!="" else 661),m.rows[0],23,tint(Color("#ebe6ff"),reveal),947)
		else:
			for j in m.rows.size():v.words(Vector2(640,(654 if m.extra=="" else 672)+28*j),m.rows[j],22,tint(Color("#ebe6ff"),reveal),967)
	else:
		v.words(Vector2(640,630),"T H E    W E A V E    U N R A V E L S",18,tint(LILAC,.94),665)
	var help="Click to reveal" if t<FACE else "Click to continue"
	if not m.automatic:help+="     ·     Space to resume" if m.paused else "     ·     Space to pause"
	v.words(Vector2(640,733),help,16,Color("#b9abc9"),695)

extends RefCounted

# Unit solids in camera coordinates. Each face stores a frame for the ink
# and its final orientation. Rendering and motion never consume combat RNG.
const Twenty=preload("res://twenty.gd")
const CAM=6.0
const INK=Color("#11172b")
const PEARL=Color("#fff3cc")
const TINTS={4:["591a39","fc5c63","ffbfa6"],6:["a67648","ffebba","fffbe4"],
	8:["113765","48b8fa","aeedff"],10:["3d2065","b380ff","f4cdff"],12:["07493e","14bc9e","a7ffe0"]}
static var solids={}
static func shell(n):
	var faces=[]
	if n==4:
		var v=[Vector3(1,1,1),Vector3(-1,-1,1),Vector3(1,-1,-1),Vector3(-1,1,-1)]
		for i in 4:faces.append([v[i],v[(i+1)%4],v[(i+2)%4]])
	elif n==6:
		for axis in [Vector3.RIGHT,Vector3.DOWN,Vector3.BACK]:
			for sign_ in [1,-1]:
				var normal=axis*sign_
				var down=Vector3.DOWN if axis!=Vector3.DOWN else Vector3.BACK
				var right=down.cross(normal)
				faces.append([normal-right-down,normal+right-down,normal+right+down,normal-right+down])
	elif n==8:
		for x in [-1,1]:
			for y in [-1,1]:
				for z in [-1,1]:faces.append([Vector3(0,0,z),Vector3(x,0,0),Vector3(0,y,0)])
	elif n==10:
		# A pentagonal trapezohedron. The ring alternates above and below
		# the equator by the offset that keeps each kite planar.
		var ring=[]
		var h=1.23
		var z=h*(1-cos(PI/5))/(1+cos(PI/5))
		for i in 10:ring.append(Vector3(cos(i*PI/5),sin(i*PI/5),z if i%2==0 else -z))
		for i in 10:faces.append([Vector3(0,0,h if i%2==0 else -h),ring[i],ring[(i+1)%10],ring[(i+2)%10]])
	elif n==12:
		# The dual of the existing d20 gives twelve regular pentagons.
		var around={}
		for i in 20:
			for vertex in Twenty.mesh.faces[i]:
				if not around.has(vertex):around[vertex]=[]
				around[vertex].append(Twenty.mesh.normals[i])
		for vertex in around:
			var a=around[vertex][0]
			var right=(a-vertex*vertex.dot(a)).normalized()
			var down=vertex.cross(right)
			var pentagon=around[vertex]
			pentagon.sort_custom(func(u,v):return atan2(u.dot(down),u.dot(right))<atan2(v.dot(down),v.dot(right)))
			faces.append(pentagon)
	return faces

static func model(n):
	if solids.has(n):return solids[n]
	var raw=shell(n)
	var mesh={"faces":[],"frames":{}}
	for p in raw:
		var center=Vector3.ZERO
		for j in p.size():
			p[j]=p[j]/1.23 if n==10 else p[j].normalized()
			center+=p[j]
		center/=p.size()
		var normal=(p[1]-p[0]).cross(p[2]-p[0]).normalized()
		if normal.dot(center)<0:normal=-normal
		var top=(p[0]+p[1])*.5 if n==6 else p[0]
		var down=(center-top).normalized()
		var right=down.cross(normal).normalized()
		mesh.faces.append({"verts":p,"center":center,"normal":normal,"right":right,"down":down,"value":0})
	var label=1
	for f in mesh.faces:
		if f.value:continue
		f.value=label
		for other in mesh.faces:
			if f.normal.dot(other.normal)<-.999:other.value=n+1-label
		label+=1
	for f in mesh.faces:
		mesh.frames[f.value]=Basis(f.right,f.down,f.normal).transposed()
	solids[n]=mesh
	return mesh

static func project(p,c,r):
	return c+Vector2(p.x,p.y)*r*(CAM/(CAM-p.z))

static func pips(v,face,x,y,base,c,r,main):
	var a=face.value
	var points=[]
	if a%2:points.append(Vector2.ZERO)
	for sign_ in [-1,1]:
		if a>=2:points.append(Vector2(sign_,sign_))
		if a>=4:points.append(Vector2(sign_,-sign_))
		if a==6:points.append(Vector2(sign_,0))
	for pt in points:
		var at=base+(x*pt.x+y*pt.y)*.315
		var point=project(at,c,r)
		var factor=1.32 if a==1 else 1.0
		var dx=(project(at+x*.104,c,r)-point)*factor
		var dy=(project(at+y*.104,c,r)-point)*factor
		if absf(dx.cross(dy))<.09:continue
		v.draw_set_transform_matrix(Transform2D(dx,dy,point))
		v.draw_circle(Vector2(.05,.21),1.04,Color("#fff8d699"))
		v.draw_circle(Vector2.ZERO,1.0,Color("#b12f24") if a==1 and main else INK)
		v.draw_set_transform(Vector2.ZERO)

static func number(v,font,face,x,y,base,c,r,n,main):
	var size_={4:.83,8:.66,10:.53,12:.55}[n]
	if not main:size_*=.69
	var mid=project(base,c,r)
	var dx=(project(base+x*.3,c,r)-mid)*size_/9.6
	var dy=(project(base+y*.3,c,r)-mid)*size_/9.6
	if absf(dx.cross(dy))<.002:return
	v.draw_set_transform_matrix(Transform2D(dx,dy,mid))
	var label=str(face.value)
	var w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,32).x
	var at=Vector2(-w*.5,(font.get_ascent(32)-font.get_descent(32))*.5)
	var ink=PEARL if main else Color("#fff0dfb8")
	v.draw_string(font,at+Vector2(1.15,1.8),label,HORIZONTAL_ALIGNMENT_LEFT,-1,32,INK)
	v.draw_string(font,at,label,HORIZONTAL_ALIGNMENT_LEFT,-1,32,ink)
	if face.value in [6,9] and n>=10:v.draw_line(Vector2(-7,15),Vector2(7,15),ink,1.7,true)
	v.draw_set_transform(Vector2.ZERO)

static func draw(v,font,n,value,c,r,turn,accent=0.0):
	var shape=model(n)
	var transform=turn*shape.frames[value]
	if n==6:transform=Basis(Vector3.RIGHT,-.31)*Basis(Vector3.DOWN,.32)*transform
	var palette=TINTS[n]
	var deep=Color(palette[0])
	var bright=Color(palette[1])
	var rim=Color(palette[2])
	var lit=Vector3(-.36,-.55,.75).normalized()
	for face in shape.faces:
		var normal=transform*face.normal
		var base=transform*face.center
		if normal.z*CAM-normal.dot(base)<.024:continue
		var main=normal.z>.83
		var light=clampf(.20+.65*normal.dot(lit)+.24*normal.z,0,1)
		var color=deep.lerp(bright,light)
		if n!=6 and main:color=color.darkened(.23)
		color=color.lerp(PEARL,.16*accent)
		var poly=PackedVector2Array()
		var mid=project(base,c,r)
		for corner in face.verts:poly.append(project(transform*corner,c,r))
		v.draw_colored_polygon(poly,color)
		poly.append(poly[0])
		v.draw_polyline(poly,INK,maxf(.85,r*.049),true)
		for j in poly.size():poly[j]=mid.lerp(poly[j],.94)
		v.draw_polyline(poly,Color(rim,.44+.45*light),maxf(.72,r*.035),true)
		if normal.z<(.156 if n==6 else .31):continue
		var x=transform*face.right
		var y=transform*face.down
		if n==6:pips(v,face,x,y,base,c,r,main)
		else:number(v,font,face,x,y,base,c,r,n,main)

# Offset the launch, speed and axis of each die without changing its result.
# The parabolic arcs end exactly at zero rotation and the assigned slot.
static func flight(index,home,r,u,well):
	var sign_=1 if index%2==0 else -1
	var phase=index*2.39996
	var hop=Twenty.motion(u,sign_)
	var start=Vector2(well.position.x+r if sign_>0 else well.end.x-r,well.get_center().y+.21*well.size.y*cos(phase))
	var drift=Vector2(sin(phase+u*6.6)*.81,cos(phase*2.4+u*6.9)*.68)*r*sin(PI*u)
	var ground=start.lerp(home,hop.run)+drift
	var rise=r*hop.rise*(.75+.19*sin(phase+1.24))
	var roll=Basis(Vector3(.35*sin(phase),.7,.14).normalized(),3.1*(1-hop.run)*sin(phase))*hop.rot
	return {"ground":ground,"pos":ground-Vector2(0,rise),"rise":rise,"rot":roll}


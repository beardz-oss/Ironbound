extends RefCounted

# Unit icosahedron. Each number has a fixed face and its opposite sums to 21.
# The resolver gives us a natural die, never a total or a second random throw.
static var mesh=build()
static func build():
	var faces=[]
	var poles=Vector3(0,0,1)
	var band=[]
	for k in 10:
		var angle=k*PI/5
		band.append(Vector3(2*cos(angle),2*sin(angle),1 if k%2==0 else -1)/sqrt(5.0))
	for k in 5:
		var a=band[k*2]
		var b=band[k*2+1]
		var c=band[(k*2+2)%10]
		var d=band[(k*2+3)%10]
		faces.append_array([[poles,a,c],[c,a,b],[b,d,c],[-poles,d,b]])
	var labels=[]
	labels.resize(20)
	# Seed one hemisphere, then reflect each face through the origin.
	var values=[20,8,14,2,12,18,6,4,16,10]
	var next=0
	var frames={}
	var normals=[]
	labels.fill(0)
	for f in faces:normals.append((f[0]+f[1]+f[2]).normalized())
	for i in faces.size():
		if labels[i]!=0:continue
		labels[i]=values[next]
		next+=1
		for j in faces.size():
			if normals[i].dot(normals[j])<-.999:labels[j]=21-labels[i]
	for i in faces.size():
		var normal=normals[i]
		var down=-(faces[i][0]-normal*normal.dot(faces[i][0])).normalized()
		frames[labels[i]]=Basis(down.cross(normal),down,normal).transposed()
	return {"faces":faces,"normals":normals,"labels":labels,"frames":frames}

# Piecewise parabolic hops. Successive impacts reduce both horizontal
# velocity and spin. Rotation ends at the actual rolled face, upright.
static func motion(t,side=1.0):
	t=clampf(t,0,1)
	var times=[0,.407,.681,.856,.958,1]
	var distance=[0,.492,.784,.931,.989,1]
	var turns=[0,.46,.735,.9,.979,1]
	var travel=1.0
	var height=0.0
	var spin=0.0
	for i in 5:
		if t>times[i+1]:continue
		var span=times[i+1]-times[i]
		var u=(t-times[i])/span
		var run=1-pow(1-u,2) if i==4 else u
		height=35.5*span*span*u*(1-u)
		travel=lerpf(distance[i],distance[i+1],run)
		spin=(1-lerpf(turns[i],turns[i+1],run))*TAU*2.42
		break
	var tilt=Basis(Vector3(.44*side,1,.21*side).normalized(),-side*spin)
	tilt=Basis(Vector3.BACK,.68*side*sin(spin*.68)+side*.17*spin)*tilt
	return {"run":travel,"rise":height,"rot":tilt}

static func shadow(v,c,r,alpha):
	for k in [1.0,.77,.56]:
		var pts=PackedVector2Array()
		for i in 20:pts.append(c+Vector2.from_angle(TAU*i/20.0)*Vector2(1,.21)*r*k)
		v.draw_colored_polygon(pts,Color(0,0,0,alpha*.28))

static func toss(v,font,home,runway,r,value,t,side=1.0,alpha=1.0,palette=0,restore=Transform2D.IDENTITY):
	if alpha<.015:return
	var state=motion(t,side)
	var table=home+Vector2(runway*(1-state.run),r*.26*sin(state.run*PI*2)*side)
	var c=table+Vector2.UP*r*state.rise
	shadow(v,table+Vector2(2,r*.85),r*(.91+.15*state.rise),alpha/(1+state.rise*1.6))
	if state.rise<.055 and t>.35 and t<.99:
		v.draw_arc(table+Vector2.DOWN*r*.75,r*.78,PI*.08,PI*.92,20,Color(1,.85,.51,.46*alpha),1.3,true)
	var colors=[
		[Color("#12254d"),Color("#35bdee"),Color("#b8eeff")],
		[Color("#1d174c"),Color("#9f63ff"),Color("#ecceff")],
		[Color("#49201b"),Color("#e3512d"),Color("#ffc383")],
		[Color("#0c403c"),Color("#28e5ba"),Color("#b8ffe4")]]
	var ink=colors[palette]
	var transform=state.rot*mesh.frames[clampi(value,1,20)]
	var visible=[]
	for i in 20:
		var n=transform*mesh.normals[i]
		if n.z<.147:continue
		var p=[]
		for vert in mesh.faces[i]:
			var q=transform*vert
			p.append(c+Vector2(q.x,q.y)*r*(5.50/(5.50-q.z)))
		visible.append([n.z,i,p,n])
	visible.sort_custom(func(a,b):return a[0]<b[0])
	for face in visible:
		var idx=face[1]
		var pts=face[2]
		var front=face[3]
		var number=mesh.labels[idx]
		var main=number==value and t>.91
		var bright=clampf(.36+.47*front.dot(Vector3(-.62,-.75,.22))+.06*cos(idx*3),.04,1)
		var tint=ink[0].lerp(ink[1],.12 if main else bright)
		var edge=Color("#ffe4a4") if main else ink[2]
		v.draw_colored_polygon(PackedVector2Array(pts),Color(tint,alpha))
		var mid=(pts[0]+pts[1]+pts[2])/3
		var rim=PackedVector2Array([pts[0],pts[1],pts[2],pts[0]])
		v.draw_polyline(rim,Color(edge,alpha*(.99 if main else .64)),maxf(1,r*.029),true)
		if front.z>.42:
			var inner=PackedVector2Array()
			for point in rim:inner.append(mid.lerp(point,.855))
			v.draw_polyline(inner,Color(ink[0],alpha*.49),maxf(.7,r*.02),true)
		if front.z<.32:continue
		# Project the number into the moving triangular face. Retain the
		# local handedness even on the opposite side of the solid.
		var across=(pts[2]-pts[1])/1.33
		var down=(mid-pts[0])/.77
		if across.cross(down)<0:across=-across
		var scale_=1.0 if main else .74
		var basis=Transform2D(across*scale_/50.0,down*scale_/50.0,mid+down*.075)
		var text=str(number)
		var fs=25 if number>=10 else 29
		var w=font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
		var at=Vector2(-w*.5,(font.get_ascent(fs)-font.get_descent(fs))*.5)
		var color=Color("#fff3c3") if main else Color("#ecf6ff")
		v.draw_set_transform_matrix(restore*basis)
		v.draw_string(font,at+Vector2(.7,1.35),text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(.035,.045,.115,alpha*.96))
		v.draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color(color,alpha*(1.0 if main else .84)))
		if number in [6,9]:v.draw_line(Vector2(-5,15),Vector2(5,15),Color(color,alpha),1.5,true)
		v.draw_set_transform_matrix(restore)


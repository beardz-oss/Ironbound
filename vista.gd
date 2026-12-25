extends Control
var title_art:=false
var scene_id:=0
func _ready():
	mouse_filter=MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
func _draw():
	if not title_art:
		draw_rect(Rect2(Vector2.ZERO,size),Color("#101b22"))
		var inner=Rect2(Vector2(5,5),size-Vector2(10,10))
		draw_rect(inner,Color("#836b44"),false,1)
		draw_rect(inner.grow(-3),Color("#443d31"),false,1)
		for a in [0,1]:
			for b in [0,1]:
				var p=Vector2(size.x*a,size.y*b)
				var dx=Vector2.RIGHT*(1-a*2)
				var dy=Vector2.DOWN*(1-b*2)
				draw_line(p+dx*3+dy*21,p+dy*3+dx*21,Color("#bf9859"),1)
				draw_circle(p+dx*7+dy*7,2.3,Color("#deb673"))
		for y in [6.0,size.y-6.0]:
			var c=Vector2(size.x*.5,y)
			draw_colored_polygon(PackedVector2Array([c+Vector2(-9,0),c+Vector2(0,4),c+Vector2(9,0),c+Vector2(0,-4)]),Color("#b49057"))
		return
	var rng:=RandomNumberGenerator.new()
	rng.seed=107+scene_id
	var sky:=Color(["#365878","#765039","#326567","#773842"][scene_id])
	for i in 80: draw_rect(Rect2(0,size.y*i/80.0,size.x,size.y/80+1),Color("#0d1423").lerp(sky,i/80.0))
	for i in 130: draw_circle(Vector2(rng.randf()*size.x,rng.randf()*size.y*.47),rng.randf_range(.4,1.45),Color("#becbda"))
	var moon:=size*Vector2(.78,.28)
	for i in range(10,0,-1): draw_circle(moon,58+i*6,Color(1,.85,.58,.025))
	draw_circle(moon,58,Color("#fbe6b6"))
	for j in 4:
		var pts:=PackedVector2Array([Vector2(0,size.y)])
		for i in 81:
			var x:=size.x*i/80
			pts.append(Vector2(x,size.y*(.52+.115*j+.073*sin(x*.01+j*4)+.035*sin(x*.027+j)+rng.randf_range(-.025,.025))))
		pts.append(size)
		draw_colored_polygon(pts,sky.lerp(Color("#091321"),.32+.2*j))
	var ink:=Color("#0d1825")
	for i in 7:
		var x:=size.x*.656+i*43
		var y:float=size.y*.61-[32,78,51,130,82,40,17][i]
		draw_rect(Rect2(x,y,46,size.y-y),ink)
		draw_colored_polygon(PackedVector2Array([Vector2(x-5,y),Vector2(x+22,y-57),Vector2(x+50,y)]),ink)
		for n in 5:
			if rng.randf()>.4: draw_rect(Rect2(x+10+20*(n%2),y+12+16*floori(n/2.0),4,8),Color("#f1bc71"))
	for i in 90:
		var x:=rng.randf()*size.x
		var h:=rng.randf_range(45,160)+absf(x-size.x*.5)*.25
		for j in 4:
			var y:=size.y-h+h*.21*j
			var w:=h*(.08+j*.035)
			draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x-w,y+h*.4),Vector2(x+w,y+h*.4)]),Color("#07101a"))
	draw_rect(Rect2(Vector2(7,7),size-Vector2(14,14)),Color("#887150"),false,1)

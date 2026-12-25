extends Control
var pins:Array=[]
var picture:Texture2D
var area:String
var known:Array
var dungeon:=false
var bounds:=Rect2()
const ROOMS={"cellar":Rect2(.30,.56,.36,.38),"mosaic":Rect2(.15,.51,.69,.07),"store":Rect2(.21,.24,.16,.29),"well":Rect2(.58,.07,.26,.20),"lab":Rect2(.36,.25,.43,.28)}
const COLORS={"npc":"#efc879","go":"#88d8f5","item":"#91e0b2","danger":"#ff9572","done":"#b6bdb8"}
func setup(asset:String,place:String,visited:Array):
	area=place
	picture=load("res://art/"+asset)
	dungeon=asset=="a38.jpeg"
	known=visited
	size_flags_vertical=SIZE_EXPAND_FILL
	clip_contents=true
	resized.connect(layout)
func pin(p:Array,action:Callable):
	var b:=Button.new()
	b.flat=true
	b.mouse_default_cursor_shape=CURSOR_POINTING_HAND
	b.tooltip_text=p[0]
	b.pressed.connect(action)
	add_child(b)
	pins.append([p,b])
	b.mouse_entered.connect(queue_redraw)
	b.mouse_exited.connect(queue_redraw)
	layout()
func point(p:Array)->Vector2:
	return bounds.position+bounds.size*Vector2(p[2],p[3])*.01
func layout():
	if size.x<1:return
	var scale_factor:=minf(size.x/picture.get_width(),size.y/picture.get_height())
	var s:=picture.get_size()*scale_factor
	bounds=Rect2((size-s)*.5,s)
	var used:Array=[]
	for pair in pins:
		var p:Array=pair[0]
		var b:Button=pair[1]
		var w:=clampf(ThemeDB.fallback_font.get_string_size(p[0],0,-1,16).x+65,116,290)
		var at:=point(p)
		var dir:=1 if at.x<size.x*.5 else -1
		var center:=at+Vector2(-dir*(w/2+22),0)
		if dungeon:center.x=size.x*.5-dir*(s.x*.5+115)
		center.x=clampf(center.x,w*.5+10,size.x-w*.5-10)
		center.y=clampf(center.y,35,size.y-35)
		var r:=Rect2(center-Vector2(w/2,23),Vector2(w,46))
		for i in 18:
			var test:=r
			test.position.y+=ceilf(i*.5)*55*(1 if i%2 else -1)
			if test.position.y<5 or test.end.y>size.y-5:continue
			if not used.any(func(o):return o.intersects(test.grow(4))):
				r=test
				break
		b.position=r.position
		b.size=r.size
		used.append(r)
	queue_redraw()
func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("#111f29"))
	for i in range(0,int(size.x),30):draw_line(Vector2(i,0),Vector2(i,size.y),Color("#1a2933"))
	for i in range(0,int(size.y),30):draw_line(Vector2(0,i),Vector2(size.x,i),Color("#1a2933"))
	draw_texture_rect(picture,bounds,false)
	if dungeon:
		for k in ROOMS:
			var room:Rect2=ROOMS[k]
			var rect:=Rect2(bounds.position+room.position*bounds.size,room.size*bounds.size)
			if k!=area and not known.has(k):draw_rect(rect,Color("#17242b"))
			elif k==area:draw_rect(rect,Color("#ffe39d"),false,2)
	draw_rect(bounds,Color("#d7b87d"),false,2)
	for pair in pins:
		var p:Array=pair[0]
		var b:Button=pair[1]
		var c:=Color(COLORS[p[1]])
		var a:=point(p)
		var r:=b.get_rect()
		draw_line(a,r.get_center(),Color("#172130"),5,true)
		draw_line(a,r.get_center(),c,2,true)
		draw_circle(a,8,Color("#142331"))
		draw_circle(a,5,c)
	for pair in pins:
		var p:Array=pair[0]
		var b:Button=pair[1]
		var c:=Color(COLORS[p[1]])
		var r:=b.get_rect()
		draw_rect(r,Color("#305065") if b.is_hovered() else Color("#102331"))
		draw_rect(r,c,false,2)
		var a:=r.position+Vector2(24,23)
		match p[1]:
			"npc":
				draw_circle(a-Vector2(0,6),5,c)
				draw_arc(a+Vector2(0,10),9,PI,TAU,16,c,5)
			"go":
				draw_line(a-Vector2(10,0),a+Vector2(10,0),c,3)
				for sign_ in [-1,1]:draw_line(a+Vector2(10,0),a+Vector2(1,sign_*9),c,3)
			"item":
				draw_arc(a-Vector2(3,3),7,0,TAU,24,c,3)
				draw_line(a+Vector2(2,2),a+Vector2(10,10),c,4)
			"done":
				draw_polyline(PackedVector2Array([a-Vector2(10,0),a+Vector2(-2,7),a+Vector2(10,-8)]),c,3)
			_:draw_string(ThemeDB.fallback_font,a+Vector2(-4,8),"!",0,-1,25,c)
		draw_string(ThemeDB.fallback_font,r.position+Vector2(45,28),p[0],0,r.size.x-48,16,Color("#fff3d7"))

func _gui_input(event:InputEvent):
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		var nearest:=15.0
		var target:Button
		for pair in pins:
			var dist:float=event.position.distance_to(point(pair[0]))
			if dist<nearest:
				nearest=dist
				target=pair[1]
		if target:
			accept_event()
			target.pressed.emit()

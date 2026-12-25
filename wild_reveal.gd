extends Control

# The combat routine owns every random value. Skipping the presentation
# can only advance its clock, never pick a different effect or pay a cost.
const Art=preload("res://wild_art.gd")
const CHECK=preload("res://audio/wild_check.wav")
const RISE=preload("res://audio/wild_rise.wav")
const BLOOM=preload("res://audio/wild_bloom.wav")
var data={}
var clock=0.0
var duration=0.0
var landed=false
var rate=1.0
var title_font
var regular
var stage_transform=Transform2D.IDENTITY
var halo
var sounds=true
var paused=false

static func play(g,epoch,details):
	if g.generation!=epoch or not is_instance_valid(g.arena) or not g.is_inside_tree():return
	var v=load("res://wild_reveal.gd").new()
	v.name="WildMagicCheck" if details.check else "WildMagicSurge"
	v.data=details
	v.sounds=g.sound.effects
	v.z_index=4030
	v.mouse_filter=Control.MOUSE_FILTER_STOP
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.configure(g)
	g.add_child(v)
	v.cue(CHECK if details.check else RISE)
	var tree=g.get_tree()
	while is_instance_valid(g) and g.generation==epoch and is_instance_valid(v) and v.is_inside_tree() and v.clock<v.duration:
		await tree.process_frame
	if is_instance_valid(v) and v.is_inside_tree():
		v.get_parent().remove_child(v)
		v.queue_free()

func configure(g):
	regular=ThemeDB.fallback_font
	title_font=g.heading_font
	if not title_font or title_font==regular:
		var serif=SystemFont.new()
		serif.font_names=PackedStringArray(["Palatino Linotype","Georgia","DejaVu Serif","Times New Roman"])
		serif.font_weight=700
		title_font=serif
	var falloff=Gradient.new()
	falloff.offsets=PackedFloat32Array([0,.30,.70,1])
	falloff.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.53),Color(1,1,1,.10),Color.TRANSPARENT])
	halo=GradientTexture2D.new()
	halo.width=192
	halo.height=192
	halo.gradient=falloff
	halo.fill=GradientTexture2D.FILL_RADIAL
	halo.fill_from=Vector2(.5,.5)
	halo.fill_to=Vector2(1,.5)
	var choice=clampi(g.Catalogue.text_speed,0,3)
	rate=g.Catalogue.rate(g)
	duration=([1.76,1.42,1.24,1.10] if data.check else [7.7,5.75,4.7,3.65])[choice]
	data.automatic=g.auto_combat
	data.paused=false

func cue(stream):
	if not sounds:return
	var effect=AudioStreamPlayer.new()
	effect.stream=stream
	effect.pitch_scale=rate
	effect.volume_db=-5.0
	add_child(effect)
	effect.play()

func _process(delta):
	if not paused:clock+=delta*rate
	if not data.check and clock>=Art.STRIKE and not landed:
		landed=true
		cue(BLOOM)
	queue_redraw()

func _input(ev):
	var key=ev is InputEventKey and ev.pressed and not ev.echo
	var click=ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT
	var tap=ev is InputEventScreenTouch and ev.pressed
	if key and ev.keycode==KEY_SPACE and data.automatic:return
	if ev is InputEventMouseButton or ev is InputEventKey or ev is InputEventScreenTouch:
		get_viewport().set_input_as_handled()
	if data.check or clock<.28:return
	if key and ev.keycode==KEY_SPACE and not data.automatic:
		paused=not paused
		data.paused=paused
	elif click or tap or (key and ev.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_ESCAPE]):
		paused=false
		data.paused=false
		clock=Art.FACE+.36 if clock<Art.FACE else duration

func _draw():
	if data.is_empty():return
	var k=minf(size.x/1280.0,size.y/800.0)
	if k<=0:return
	if not data.check:draw_rect(Rect2(Vector2.ZERO,size),Color("#080517c9"))
	stage_transform=Transform2D(0.0,Vector2.ONE*k,0.0,size*.5-Vector2(640,400)*k)
	draw_set_transform_matrix(stage_transform)
	Art.paint(self,data,clock)

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),color)

func disc(c,r,color):
	draw_circle(c,r,color,true,-1,true)

func ring(c,r,color,width=1.0,start=0.0,length=TAU):
	draw_arc(c,r,start,start+length,maxi(8,int(absf(length)*r/6)),color,width,true)

func glow(c,r,color):
	draw_texture_rect(halo,Rect2(c-Vector2.ONE*r,Vector2.ONE*2*r),false,color)

func stroke(points,color,width=1.0):
	draw_polyline(PackedVector2Array(points),color,width,true)

func fill(points,color):
	draw_colored_polygon(PackedVector2Array(points),color)

func words(p,value,px,color,max_width=1200,heading=false):
	var font=title_font if heading else regular
	var fs=maxi(8,roundi(px))
	var width=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	if width>max_width:
		fs=maxi(8,floori(fs*max_width/width))
		width=font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	var at=p+Vector2(-width*.5,(font.get_ascent(fs)-font.get_descent(fs))*.5)
	draw_string(font,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,fs,color)

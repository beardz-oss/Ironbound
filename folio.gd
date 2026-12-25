extends RefCounted
# All skins are drawn once at native pixel scale. Nine-slice frames keep their
# corners when the player changes the window size or drags a combat splitter.
const INK=Color("#2f2019")
const WINE=Color("#6d291e")
const PINE=Color("#16463e")
const GOLD=Color("#eec77f")
const LEATHER=Color("#1c3034")
const PAPER=Color("#ead5a7")
static var swatches={}
static var buttons={}

static func pin(im,x,y,light,shadow):
	im.fill_rect(Rect2i(x-1,y-1,3,3),shadow)
	im.set_pixel(x-1,y,light.darkened(.27))
	im.set_pixel(x,y-1,light)
	im.set_pixel(x,y,light)
	im.set_pixel(x+1,y,light.darkened(.27))
	im.set_pixel(x,y+1,light.darkened(.42))

static func surface(fill,edge,kind):
	var key=fill.to_html()+edge.to_html()+kind
	if swatches.has(key):return swatches[key]
	var leaf=kind=="paper"
	var full=kind in ["paper","panel"]
	var w=168 if full else 84
	var h=114 if full else 40
	var img=Image.create(w,h,false,Image.FORMAT_RGBA8)
	var rnd=RandomNumberGenerator.new()
	rnd.seed=411
	var deep=Color("#482816") if leaf else Color("#0a1216")
	var height=13 if full else 5
	var light=edge.lightened(.34)
	for y in h:
		var dy=mini(y,h-1-y)
		var shade=0.0
		if leaf:
			shade=[-.41,-.29,.01,.12,.07,-.04,-.20,-.13,-.075,-.04,-.027,-.015,-.008][dy] if dy<height else 0.0
		else:
			shade=clampf(1.0-dy/float(height),0,1)*(.069 if y<h/2 else -.15)
		for x in w:
			var dx=mini(x,w-1-x)
			var n=rnd.randf_range(-.024,.024) if leaf else rnd.randf_range(-.012,.012)
			var a=shade+n
			if leaf:
				a+=.014*sin(x*.092+sin(y*.11))+.012*cos(y*.2+x*.05)-maxf(0,1-dx/12.0)*.21
				if rnd.randf()<.009:a-=.08
			var col=fill.lightened(a) if a>=0 else fill.darkened(-a)
			var d=mini(dx,dy)
			if d==0:col=deep
			elif d==1:col=edge.lerp(deep,.27 if y==h-2 or x==w-2 else .03)
			elif not leaf and d==2:col=deep.lerp(fill,.46)
			elif full and not leaf and d==4:col=edge.lerp(fill,.65)
			elif leaf and dx==6 and dy>6:col=Color("#a67540")
			elif not full and dy==3 and dx>2:col=col.lerp(light,.14) if y<5 else col.lerp(deep,.3)
			img.set_pixel(x,y,col)
	for sx in [-1,1]:
		var x=0 if sx==1 else w-1
		for sy in [-1,1]:
			var y=0 if sy==1 else h-1
			if full:
				for a in 9:
					img.set_pixel(x+sx*(3+a),y+sy*(11-a),edge)
					if not leaf:
						img.set_pixel(x+sx*(4+a),y+sy*(12-a),deep)
				pin(img,x+sx*5,y+sy*5,light,deep)
				if leaf:
					for i in 7:img.set_pixel(x+sx*2,y+sy*i,light)
			else:img.set_pixel(x+sx*2,y+sy*2,light)
	var t=ImageTexture.create_from_image(img)
	swatches[key]=t
	return t

static func frame(fill=LEATHER,px=12,py=8,kind="panel",edge=Color("#af8951")):
	var skin=StyleBoxTexture.new()
	skin.texture=surface(fill,edge,kind)
	skin.axis_stretch_horizontal=StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	skin.axis_stretch_vertical=StyleBoxTexture.AXIS_STRETCH_MODE_TILE_FIT
	skin.set_texture_margin_all(13 if kind in ["paper","panel"] else 5)
	skin.content_margin_left=px
	skin.content_margin_right=px
	skin.content_margin_top=py
	skin.content_margin_bottom=py
	return skin

static func leaf(x=16,y=13):
	return frame(PAPER,x,y,"paper",Color("#87613b"))

static func paper(content):
	content.set_meta("vellum",true)
	content.get_parent().add_theme_stylebox_override("panel",leaf())

static func text_color(parent,value,size):
	var node=parent
	while node and not (node is Window):
		if node.has_meta("vellum"):
			if not node.get_meta("vellum"):break
			if size>=21 or (value.r-value.b>.20):return WINE
			if value.g-value.r>.06 or value.b-value.r>.04:return PINE
			return INK
		node=node.get_parent()
	return value

static func button_surface(c,state,x=9,y=5):
	var key=c.to_html()+state+str(x)+"/"+str(y)
	if buttons.has(key):return buttons[key]
	var edge=Color("#957a51")
	match state:
		"disabled":
			c=c.lerp(Color("#1a2326"),.78)
			edge=Color("#4b5047")
		"pressed":
			c=c.darkened(.23)
			edge=Color("#f3ca81")
		"hover","hover_pressed":
			c=c.lerp(Color("#b9964d"),.21)
			edge=Color("#f5d58e")
		_:
			if c.r>c.b and c.r>.38:edge=Color("#d0a05b")
	var skin=frame(c,x,y,"button",edge)
	buttons[key]=skin
	return skin

static func action(b,c):
	for state in ["normal","hover","pressed","disabled","hover_pressed"]:
		b.add_theme_stylebox_override(state,button_surface(c,state,8,7))

static func line(c,thick=1):
	var bar=StyleBoxLine.new()
	bar.color=c
	bar.thickness=thick
	return bar

static func apply(t):
	var focus=StyleBoxFlat.new()
	focus.draw_center=false
	focus.border_color=Color("#ffdc89")
	focus.set_border_width_all(2)
	var hover=Color("#fff2c5")
	for kind in ["Button","OptionButton","MenuButton"]:
		for state in ["normal","hover","pressed","disabled","hover_pressed"]:
			t.set_stylebox(state,kind,button_surface(Color("#283e43"),state,10,5))
		t.set_stylebox("focus",kind,focus)
		t.set_color("font_color",kind,Color("#f8ebcd"))
		t.set_color("font_hover_color",kind,hover)
		t.set_color("font_pressed_color",kind,GOLD)
		t.set_color("font_disabled_color",kind,Color("#a2a69e"))
	for kind in ["CheckBox","CheckButton"]:
		t.set_color("font_color",kind,Color("#eee0c6"))
		t.set_color("font_pressed_color",kind,GOLD)
		t.set_color("font_hover_color",kind,hover)
		t.set_stylebox("focus",kind,focus)
		t.set_stylebox("hover",kind,button_surface(LEATHER,"hover",4,4))
	for kind in ["PanelContainer","Panel","PopupPanel","PopupMenu","AcceptDialog","TabContainer","Tree","ItemList"]:
		t.set_stylebox("panel",kind,frame(LEATHER,11,7))
	t.set_stylebox("hover","PopupMenu",button_surface(Color("#385553"),"hover",5,3))
	t.set_color("font_color","PopupMenu",Color("#fff0d0"))
	for kind in ["embedded_border","embedded_unfocused_border"]:
		var trim=frame(Color("#1e3033") if kind=="embedded_border" else LEATHER,7,7)
		trim.expand_margin_top=31
		trim.expand_margin_left=5
		trim.expand_margin_right=5
		trim.expand_margin_bottom=5
		t.set_stylebox(kind,"Window",trim)
	t.set_constant("title_height","Window",28)
	t.set_color("title_color","Window",GOLD)
	t.set_stylebox("panel","TooltipPanel",leaf(13,11))
	t.set_color("font_color","TooltipLabel",INK)
	t.set_color("font_shadow_color","TooltipLabel",Color.TRANSPARENT)
	t.set_stylebox("normal","LineEdit",button_surface(Color("#122429"),"normal",9,6))
	t.set_stylebox("focus","LineEdit",focus)
	t.set_color("font_color","LineEdit",Color("#fff0cb"))
	t.set_color("font_placeholder_color","LineEdit",Color("#b7b9ae"))
	t.set_color("caret_color","LineEdit",GOLD)
	t.set_color("selection_color","LineEdit",Color("#70462b"))
	for kind in ["TabBar","TabContainer"]:
		t.set_stylebox("tab_selected",kind,button_surface(Color("#81552c"),"pressed",9,6))
		t.set_stylebox("tab_unselected",kind,button_surface(Color("#213336"),"normal",9,6))
		t.set_stylebox("tab_hovered",kind,button_surface(Color("#325355"),"hover",9,6))
		t.set_color("font_selected_color",kind,hover)
		t.set_color("font_unselected_color",kind,Color("#e1d9c6"))
	for kind in ["HScrollBar","VScrollBar"]:
		for state in ["scroll","grabber","grabber_highlight","grabber_pressed"]:
			var bar=StyleBoxFlat.new()
			bar.bg_color=Color("#101d22") if state=="scroll" else (Color("#b38b54") if state=="grabber" else GOLD)
			bar.set_content_margin_all(5)
			bar.set_corner_radius_all(2)
			t.set_stylebox(state,kind,bar)
	t.set_stylebox("separator","HSeparator",line(Color("#987641")))
	t.set_constant("separation","HSeparator",7)
	t.set_color("default_color","RichTextLabel",Color("#ede6cd"))
	t.set_color("font_color","Label",Color("#ede5cc"))
	t.set_color("font_color","LinkButton",GOLD)
	return t

# A small heraldic rule automatically stretches to the available width.
class Ornament extends Control:
	func _init():
		custom_minimum_size.y=18
		mouse_filter=MOUSE_FILTER_IGNORE
		size_flags_horizontal=SIZE_EXPAND_FILL
	func _draw():
		var c=size*.5
		var gold=Color("#d7aa60")
		for sign_ in [-1,1]:
			var dir=Vector2(sign_,0)
			draw_line(c+dir*19,c+dir*c.x*.85,gold)
			draw_line(c+dir*30+Vector2(0,3),c+dir*c.x*.61+Vector2(0,3),gold.darkened(.4))
			draw_circle(c+dir*15,1.7,gold)
		for d in [8,4]:
			draw_colored_polygon(PackedVector2Array([c+Vector2.UP*d,c+Vector2.RIGHT*d,c+Vector2.DOWN*d,c+Vector2.LEFT*d]),gold if d==8 else Color("#663425"))

static func creation(g):
	var stage=g.creator_step
	var steps=["Identity","Ability scores","Background","Proficiencies","Review & spells" if g.Kit.caster(g.Training.initial(g,g.draft.class_id)) else "Review"]
	var top=HBoxContainer.new()
	g.root.add_child(top)
	var title=g.label(top,"Recruit a hero" if g.draft.has("replace_id") else "Create Character",30,GOLD)
	title.size_flags_stretch_ratio=2.0
	g.label(top,"Level %d"%(g.Records.starting(g) if g.draft.has("replace_id") else 1),18).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var strip=HBoxContainer.new()
	g.root.add_child(strip)
	for n in 5:
		var tab=g.label(strip,["I","II","III","IV","V"][n]+"   "+steps[n],16,INK if n==stage else (GOLD if n<stage else Color("#b4c3be")))
		tab.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		tab.add_theme_stylebox_override("normal",leaf(8,10) if n==stage else button_surface(LEATHER,"normal",8,10))

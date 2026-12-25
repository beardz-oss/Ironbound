extends Control
# Pins use percentages of the displayed map crop.
const PINS={
"village":{"E1":[49,61],"E2":[50,50],"E3":[44,67],"E4":[43,89],"E5":[27,30],"E6":[28,16],"E7":[85,45]},
"vallaki":{"N1":[38,51],"N2":[60,48],"N3":[57,65],"N4":[68,40],"N5":[87,65],"N6":[77,67],"N7":[63,59],"N8":[68,60],"N9":[8,85]},
"krezk":{"S1":[38,72],"S2":[51,62],"S3":[48,55],"S4":[45,30],"S5":[51,45]}
}
var picture:Texture2D
var pins=[]
var bounds=Rect2()
var hovered=-1
var active=""
var compact_width=205.0

static func mount(g,texture):
	var map=load("res://town_map.gd").new()
	map.name="TownMap"
	map.picture=texture
	map.size_flags_vertical=Control.SIZE_EXPAND_FILL
	map.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	map.clip_contents=true
	map.resized.connect(map.layout)
	g.root.add_child(map)
	return map

static func strahd(g):
	var area=g.campaign.location
	var crops={"village":[43,[8,7,80,79]],"vallaki":[98,[7,3.5,76,35.5]],"krezk":[145,[6,5,82,82]]}
	var src=crops[area]
	var map=mount(g,preload("res://vignette.gd").crop(g.Raven.page(src[0]),src[1]))
	if area=="krezk":map.active=g.Routes.current(g)
	for r in g.current_node().rooms:
		if not PINS[area].has(r[0]):continue
		var text=g.DM.name_for(r)
		if g.Raven.Cards.in_room(g,r[0])!="":text="★   "+text
		if g.Raven.Story.refused(g,r[0])!="":text="Locked  •  "+text
		var action=g.Raven.room.bind(g,r)
		if area=="krezk":action=visit_krezk.bind(g,r[0])
		if r[0]=="E7":
			text="Death House • Lv 1"
			action=g.go_room.bind("house")
		map.pin([text,"go",PINS[area][r[0]][0],PINS[area][r[0]][1],r[0]],action)
	var bar=HBoxContainer.new()
	g.root.add_child(bar)
	if area=="krezk":
		g.label(bar,"You are at "+g.Routes.name_for(g,g.Routes.current(g)),15)
		g.button(bar,"Look around",inspect_krezk.bind(g))
		if g.Routes.can_leave(g):g.button(bar,"Travel",g.Raven.travel.bind(g))
	else:
		g.button(bar,"People & events",g.Raven.events.bind(g))
		if area=="vallaki":g.button(bar,"Supplies",g.Raven.shop.bind(g))
		g.button(bar,"Travel",g.Raven.travel.bind(g))
	return map

static func visit_krezk(g,id):
	if g.DM.locked(g) or not g.party_conscious() or not PINS.krezk.has(id):return
	var why=g.Raven.Story.refused(g,id)
	if why!="":
		g.label(g.Scenes.sheet(g,"At the gate"),why,18)
		return
	var old=g.Routes.current(g)
	if old not in PINS.krezk:return
	preload("res://dialogue_blackboard.gd").advance(g,1)
	g.campaign.inside={"area":"krezk","room":id,"previous":old}
	if not g.campaign.has("walked"):g.campaign.walked={}
	g.campaign.walked[id]=true
	g.checkpoint()
	g.show_exploration()
	if id!="S5":inspect_krezk(g)

static func inspect_krezk(g):
	var id=g.Routes.current(g)
	var p=g.Scenes.sheet(g,g.Routes.name_for(g,id))
	g.remember_view("town_room",id)
	g.Raven.describe(g,p,g.Routes.record(g,id))
	g.Raven.rewards(g,p)

func pin(p,action):
	var b=Button.new()
	b.text=p[0]
	b.tooltip_text=p[0]
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size",14)
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	var index=pins.size()
	for state in ["normal","hover","pressed","focus"]:
		var style=StyleBoxFlat.new()
		style.bg_color=Color("#19333d") if state=="normal" else Color("#365e62")
		style.border_color=Color("#cdb57a")
		style.set_border_width_all(1 if state=="normal" else 2)
		style.set_corner_radius_all(3)
		style.set_content_margin_all(6)
		b.add_theme_stylebox_override(state,style)
	b.pressed.connect(action)
	b.mouse_entered.connect(func():hovered=index;queue_redraw())
	b.focus_entered.connect(func():hovered=index;queue_redraw())
	b.mouse_exited.connect(func():hovered=-1;queue_redraw())
	b.focus_exited.connect(func():hovered=-1;queue_redraw())
	add_child(b)
	pins.append({"data":p,"button":b})
	layout.call_deferred()

func point(p):
	return bounds.position+bounds.size*Vector2(p[2],p[3])*.01

func layout():
	if not picture or size.x<1 or size.y<1:return
	compact_width=clampf(size.x*.19,135,205)
	var available=Vector2(maxf(1,size.x-2*compact_width-54),maxf(1,size.y-20))
	var scale_=minf(available.x/picture.get_width(),available.y/picture.get_height())
	var extent=picture.get_size()*scale_
	bounds=Rect2((size-extent)*.5,extent)
	var columns=[[],[]]
	for i in pins.size():
		var p=pins[i].data
		columns[0 if p[2]<50 else 1].append(i)
	for side in 2:
		var ids=columns[side]
		ids.sort_custom(func(a,b):return pins[a].data[3]<pins[b].data[3])
		var previous=8.0
		var height=30.0
		var gap=6.0
		for k in ids.size():
			var item=pins[ids[k]]
			var desired=point(item.data).y-height*.5
			var bottom=size.y-8-height-(ids.size()-k-1)*(height+gap)
			var y=clampf(desired,previous,maxf(previous,bottom))
			var b=item.button
			b.position=Vector2(8 if side==0 else size.x-compact_width-8,y)
			b.size=Vector2(compact_width,height)
			previous=y+height+gap
	queue_redraw()

func _draw():
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101e26"))
	if not picture:return
	draw_texture_rect(picture,bounds,false)
	draw_rect(bounds,Color("#a38e60"),false,1)
	for i in pins.size():
		var item=pins[i]
		var pt=point(item.data)
		var rect=item.button.get_rect()
		var end=Vector2(rect.end.x if rect.get_center().x<size.x*.5 else rect.position.x,rect.get_center().y)
		var current=item.data.size()>4 and item.data[4] is String and item.data[4]==active
		var color=Color("#ffe4a2") if i==hovered else Color("#9cc1b5")
		draw_line(pt,end,Color("#cc0c1920"),3,true)
		draw_line(pt,end,color,2 if i==hovered else 1,true)
		draw_circle(pt,6 if current else 4,Color("#13252a"))
		draw_circle(pt,4 if current else 2,color)
		if current:draw_arc(pt,8,0,TAU,24,Color("#ffd47e"),2,true)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		for item in pins:
			if point(item.data).distance_to(event.position)<10:
				item.button.pressed.emit()
				accept_event()
				return

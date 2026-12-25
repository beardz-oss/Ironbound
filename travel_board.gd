extends Control
# Percentage coordinates allow any map aspect ratio. Unseen destinations
# behind a closed gate stay hidden, including their connecting roads.
const GOLD=Color("#f4cd82")
const MINT=Color("#86e2ce")
var g
var here
var places={}
var choices=[]
var backdrop
var bounds=Rect2()
var revealed=[]
static func render(game):
	game.reset_ui()
	var m=game.active_module()
	var node=game.current_node()
	var top=HBoxContainer.new()
	game.root.add_child(top)
	game.label(top,m.title,22,GOLD)
	game.label(top,"Day %d    /    %d GP    /    %s"%[game.campaign.days,game.party_gold,game.Progress.meter(game,game.adventure_members()[0])],15,MINT)
	if game.Records.town(game):game.button(top,"Party management",game.Records.manage.bind(game))
	game.Catalogue.menu(game,top)
	if node.has("floor"):
		preload("res://crawler.gd").mount(game)
	else:
		var body=HBoxContainer.new()
		body.size_flags_vertical=3
		body.add_theme_constant_override("separation",16)
		game.root.add_child(body)
		var map=load("res://travel_board.gd").new()
		map.name="WorldBoard"
		map.size_flags_horizontal=3
		map.clip_contents=true
		body.add_child(map)
		map.setup(game)
		var side=game.book_frame(body,Color("#1a2f33"))
		game.Folio.paper(side)
		side.get_parent().custom_minimum_size.x=clampi(game.get_viewport_rect().size.x*.34,345,460)
		side.get_parent().size_flags_horizontal=Control.SIZE_FILL
		# book_frame normally sizes itself to its text. A ScrollContainer
		# reports no minimum height and needs an explicit, expanding parent.
		side.get_parent().size_flags_vertical=Control.SIZE_EXPAND_FILL
		side.size_flags_vertical=Control.SIZE_EXPAND_FILL
		var p=game.adventure_scroll(side)
		p.get_parent().name="LocalActions"
		p.get_parent().follow_focus=true
		game.label(p,("TOWN" if game.Records.town(game) else "PARTY LOCATION")+"     /     LV "+str(node.level),14,MINT)
		game.label(p,node.name,25,GOLD)
		game.label(p,node.description,17)
		if game.exploration_message!="":game.label(p,game.exploration_message,16,GOLD)
		if node.get("safe",false):game.label(p,"Safe shelter • Short & long rest",14,MINT)
		if not node.get("npcs",[]).is_empty() or not node.get("actions",[]).is_empty():
			p.add_child(HSeparator.new())
		game.Modules.interactions(game,p)
		var tasks=game.Ledger.tasks(game)
		for q in tasks:
			if not q.done:
				game.label(p,q.title,17,GOLD)
				game.label(p,q.detail,15,MINT)
		game.label(p,"OPEN ROADS",15,MINT)
		for dest in map.choices:
			var d=m.locations[dest]
			var minutes=node.get("minutes",{}).get(dest,5)
			game.adventure_choice(p,"%s   /   Lv %s   •   %d min"%[d.name,d.level,minutes],map.choose.bind(dest))

	game.expedition_footer()

func setup(game):
	g=game
	here=g.campaign.location
	choices=g.driver().roads(g)
	var m=g.active_module()
	var image=m.map.get("background","")
	if image!="" and ResourceLoader.exists(image):backdrop=load(image)
	for key in m.map.pins:
		if key!=here and key not in g.campaign.visited and key not in choices and not m.locations[key].get("landmark",false):continue
		revealed.append(key)
		var b=g.button(self,m.locations[key].name,choose.bind(key))
		b.disabled=key not in choices
		b.tooltip_text=("You are here" if key==here else "Recommended level "+str(m.locations[key].level))
		b.add_theme_font_size_override("font_size",15)
		b.add_theme_color_override("font_disabled_color",MINT if key==here else Color("#b4c7c6"))
		b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		g.color_action(b,Color("#725239") if key in choices else Color("#1e3339"))
		places[key]=b
	resized.connect(layout)
	layout()

func choose(key):
	if not is_inside_tree() or g.campaign.location!=here or key not in g.driver().roads(g):return
	g.go_room(key)

func pin(key):
	var p=g.active_module().map.pins[key]
	return bounds.position+bounds.size*Vector2(p[0],p[1])*.01

func layout():
	bounds=Rect2(Vector2.ZERO,size)
	if backdrop:
		var s=backdrop.get_size()
		s*=minf(size.x/s.x,size.y/s.y)
		bounds=Rect2((size-s)*.5,s)
	for key in places:
		var b=places[key]
		var pt=pin(key)
		var w=clampf(get_theme_default_font().get_string_size(b.text,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+36,104,230)
		b.size=Vector2(w,34)
		b.position=Vector2(clampf(pt.x-w*.5,3,maxf(3,size.x-w-3)),clampf(pt.y+18,3,maxf(3,size.y-38)))
	queue_redraw()

func _draw():
	if not g or size.x<1:return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#101f27"))
	if backdrop:draw_texture_rect(backdrop,bounds,false)
	elif g.active_module().map.get("chart","")=="coast":coast()
	else:
		# The same seeded cartography stays fixed as new routes appear.
		var dice=RandomNumberGenerator.new()
		dice.seed=g.active_module().id.hash()
		for i in 48:
			var c=Vector2(dice.randf(),dice.randf())*size
			var r=dice.randf_range(24,120)
			draw_circle(c,r,Color("#25454455"))
			for j in 4:draw_arc(c,r+5*j,0,TAU,48,Color("#66948816"),1,true)
		var river=PackedVector2Array()
		for i in 81:river.append(Vector2(.1+.008*i+.055*sin(i*.31),i/80.0)*size)
		draw_polyline(river,Color("#122634"),16,true)
		draw_polyline(river,Color("#39788c"),9,true)
		for i in 90:
			var base=Vector2(dice.randf(),dice.randf())*size
			var d=dice.randf_range(5,15)
			draw_colored_polygon(PackedVector2Array([base-Vector2(d,0),base-Vector2(0,d*2),base+Vector2(d,0)]),Color("#0b2424aa"))
			draw_line(base-Vector2(d,0),base-Vector2(0,d*2),Color("#67928194"),1.6,true)
	for key in revealed:
		var p=pin(key)
		for dest in g.active_module().locations[key].roads:
			if dest not in revealed or (g.active_module().locations[dest].roads.has(key) and key>dest):continue
			if key!=here and dest!=here and (key not in g.campaign.visited or dest not in g.campaign.visited):continue
			if here in [key,dest] and (key if dest==here else dest) not in choices:continue
			var q=pin(dest)
			draw_line(p,q,Color("#1d292c"),8,true)
			draw_dashed_line(p,q,GOLD if here in [key,dest] else Color("#93a294"),3,8,true,true)
	for key in revealed:
		var p=pin(key)
		symbol(g.active_module().map.get("symbols",{}).get(key,""),p)
		var ink=MINT if key==here else GOLD
		draw_circle(p,10,Color("#11202b"))
		draw_circle(p,6,ink)
		if key==here:draw_arc(p,14,0,TAU,40,ink,3,true)
	draw_rect(Rect2(Vector2.ZERO,size),Color("#887446"),false,2)
	draw_rect(Rect2(9,8,270,27),Color("#12212ad9"))
	draw_string(get_theme_default_font(),Vector2(18,28),"◆  Party     •     Gold roads are open",HORIZONTAL_ALIGNMENT_LEFT,-1,15,MINT)

# Coastal chart. Keep the silhouette still as the party uncovers new roads.
func coast():
	var sea=Color("#1e4354")
	draw_rect(bounds,sea)
	var r=RandomNumberGenerator.new()
	r.seed=413
	for i in 155:
		var p=Vector2(r.randf(),r.randf())*size
		var a=r.randf_range(2,6)
		for j in 2:draw_arc(p+Vector2(2*a*j,0),a,.08,PI-.08,7,Color("#82b4ad55"),1,true)
	var bank=PackedVector2Array()
	var trees=[]
	for j in 81:
		var y=j/80.0
		var x=.45+.10*sin(y*12)+.036*sin(y*36)+.02*r.randf_range(-1,1)-.21*smoothstep(.59,.82,y)
		bank.append(Vector2(x,y)*size)
		if j%3==1:
			for k in 3:trees.append(Vector2(r.randf_range(0,x-.065),y)*size)
	var land=bank.duplicate()
	land.append(Vector2(0,size.y))
	land.append(Vector2.ZERO)
	draw_colored_polygon(land,Color("#34483c"))
	draw_polyline(bank,Color("#718370"),10,true)
	draw_polyline(bank,Color("#c2ae79"),4,true)
	var island=PackedVector2Array()
	for j in 49:
		var angle=TAU*j/48.0
		island.append(size*(Vector2(.814,.285)+Vector2.from_angle(angle)*Vector2(.127,.193)*(1+.12*cos(7*angle)+.06*sin(13*angle))))
	draw_colored_polygon(island,Color("#414d41"))
	draw_polyline(island,Color("#b49b66"),4,true)
	for p in trees:
		var a=r.randf_range(4,10)
		draw_rect(Rect2(p.x-1,p.y-3,3,6),Color("#202d26"))
		for j in 2:
			var b=p-Vector2(0,j*a*.8)
			draw_colored_polygon(PackedVector2Array([b-Vector2(a,0),b-Vector2(0,2*a),b+Vector2(a,0)]),Color("#18342a"))
			draw_line(b-Vector2(a,0),b-Vector2(0,2*a),Color("#779069"))
	# Compass on the open water.
	var center=size*Vector2(.84,.8)
	var d=minf(size.x,size.y)*.066
	draw_arc(center,d*.73,0,TAU,36,Color("#baaa75"),1.4,true)
	for j in 8:
		var dir=Vector2.from_angle(j*PI/4)
		var end=center+dir*d*(1 if j%2==0 else .53)
		for k in [-1,1]:
			draw_colored_polygon(PackedVector2Array([center,center+dir.orthogonal()*d*.11*k,end]),Color("#dfbe74") if k==1 else Color("#122633"))
	draw_string(ThemeDB.fallback_font,center-Vector2(5,d+5),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,13,GOLD)

func symbol(kind,anchor):
	if kind=="":return
	var p=anchor-Vector2(0,18)
	var dark=Color("#101a20")
	var sandstone=Color("#caaa72")
	var red=Color("#af5436")
	if kind in ["town","inn"]:
		for dx in ([-21,20,0] if kind=="town" else [0]):
			var a=p+Vector2(dx,-5 if dx==0 else 0)
			draw_rect(Rect2(a-Vector2(13,21),Vector2(26,22)),dark)
			draw_rect(Rect2(a-Vector2(11,19),Vector2(22,18)),sandstone)
			draw_rect(Rect2(a-Vector2(4,12),Vector2(8,12)),dark)
			var roof=PackedVector2Array([a+Vector2(-17,-18),a+Vector2(0,-34),a+Vector2(17,-18)])
			draw_colored_polygon(roof,red)
			draw_polyline(roof,dark,2,true)
			for k in [-1,1]:draw_rect(Rect2(a+Vector2(7*k-2,-13),Vector2(4,5)),Color("#ffe591"))
	elif kind=="tower":
		draw_colored_polygon(PackedVector2Array([p+Vector2(-14,0),p+Vector2(-8,-31),p+Vector2(8,-31),p+Vector2(14,0)]),sandstone)
		draw_rect(Rect2(p-Vector2(12,38),Vector2(24,10)),dark)
		draw_rect(Rect2(p-Vector2(8,36),Vector2(16,6)),GOLD)
		draw_colored_polygon(PackedVector2Array([p+Vector2(-14,-38),p+Vector2(0,-49),p+Vector2(14,-38)]),red)
		draw_rect(Rect2(p-Vector2(4,12),Vector2(8,12)),dark)
	elif kind=="flag":
		draw_line(p,p-Vector2(0,37),sandstone,3)
		draw_colored_polygon(PackedVector2Array([p-Vector2(0,36),p+Vector2(26,-28),p-Vector2(0,21)]),Color("#f0dec0"))
	elif kind=="bridge":
		for j in 7:draw_rect(Rect2(p+Vector2((j-3)*9,-9-sin(PI*j/6)*6),Vector2(8,14)),sandstone)

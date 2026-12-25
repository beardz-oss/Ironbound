extends PanelContainer

const A=preload("res://atmosphere.gd")
const F=preload("res://folio.gd")
const Changed=preload("res://npc_consequences.gd")
var heading
var words
var pane
var page

# The paper, heading and two end rollers stay put when a long scene scrolls.
func _init():
	name="SceneScroll"
	set_meta("vellum",true)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var spacing=StyleBoxEmpty.new()
	spacing.set_content_margin_all(21)
	add_theme_stylebox_override("panel",spacing)
	mouse_filter=Control.MOUSE_FILTER_PASS
	resized.connect(queue_redraw)

func _draw():
	if size.x<36 or size.y<36:return
	draw_style_box(F.leaf(),Rect2(6,5,size.x-12,size.y-10))
	var edge=Color("#5a321e")
	var brass=Color("#c69553")
	for y in [7.0,size.y-7.0]:
		draw_rect(Rect2(3,y-5,size.x-6,11),edge)
		for i in 8:
			var c=Color("#94582f").lerp(Color("#ffdf9c"),[.39,.79,1,.79,.59,.37,.14,.04][i])
			draw_rect(Rect2(11,y-4+i,size.x-22,1),c)
		for x in [7.0,size.x-7.0]:
			draw_circle(Vector2(x,y),7.0,edge)
			draw_circle(Vector2(x,y),5.0,brass)
			draw_circle(Vector2(x,y),3.0,Color("#754426"))
			draw_circle(Vector2(x-1,y-1),1.5,Color("#ffdd89"))

static func mount(g,parent,place,detail,side=false,face=""):
	var roll=load("res://scene_scroll.gd").new()
	if side:
		roll.custom_minimum_size.x=clampf(g.get_viewport_rect().size.x*.336,285,454)
		roll.size_flags_horizontal=Control.SIZE_FILL
		roll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	parent.add_child(roll)
	var col=VBoxContainer.new()
	col.add_theme_constant_override("separation",7)
	roll.add_child(col)
	roll.heading=g.label(col,place,16,F.WINE)
	roll.heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	roll.heading.add_theme_color_override("font_color",F.WINE)
	if g.heading_font:roll.heading.add_theme_font_override("font",g.heading_font)
	var line=ColorRect.new()
	line.color=Color("#937042")
	line.custom_minimum_size.y=1
	line.mouse_filter=Control.MOUSE_FILTER_IGNORE
	col.add_child(line)
	roll.page=col
	if side:
		roll.page=g.adventure_scroll(col)
		roll.pane=roll.page.get_parent()
	if face!="" and g.DM.FACES.has(face):
		g.DM.speak(g,roll.page,face,detail)
		roll.words=roll.page.get_child(-1).get_child(-1)
	else:
		roll.words=g.label(roll.page,detail,16 if side else 17,F.INK)
	roll.words.name="Observation"
	roll.words.add_theme_constant_override("line_spacing",3)
	roll.words.add_theme_color_override("font_color",F.INK)
	return roll

func update_scene(data):
	if words.text==data[1] and heading.text==data[0]:return
	heading.text=data[0]
	words.text=data[1]
	if pane:pane.scroll_vertical=0

static func paragraph(first,second):
	return first if second=="" or second in first else second if first=="" else first+"\n\n"+second

static func room(g,r):
	var k=r[0]
	var current=g.DM.room_text(g,r)
	if g.campaign.location in g.Routes.Depths.SITES:return current
	if Changed.scene(g,k)!="":return current
	if k=="E5" and g.flag("doru_1"):return "A snapped chain lies beside the open trapdoor. The priest has placed a candle on the lowest step. Wax runs down onto the stone."
	if k=="N8" and g.flag("festival"):return A.FESTIVAL.completed
	if k=="N3" and g.flag("festival"):return "The servant is gathering up the old festival signs. He turns them over one by one to see if the other side will take fresh paint."
	if k=="E7" and g.flag("escape"):return "The street is empty. A trail of plaster dust leads away from the house."
	if k=="20" and g.flag("dursts_rest"):return "There are two bare patches in the dust by the door. A little key lies across the floorboards. The attic is quiet."
	if k=="E2" and (g.flag("ismark") or g.flag("burial")):return "A log rolls in the hearth. Three women sit by the tavern door. Arik has wiped the spilled wine from the table at the back and set out clean glasses."
	if k in ["E2","E3","E4","N1","N2","N3","N4","N5","N7","N9","S3","W2"]:return A.ROOMS[k]
	return paragraph(current,A.ROOMS.get(k,""))

static func place(g,k):
	var loc=g.current_node()
	for r in loc.get("rooms",[]):
		if r[0]==k:
			var name_=g.DM.name_for(r)
			if name_!=loc.name:return loc.name+"  ·  "+name_.replace(" Of The "," of the ").replace("'S ","’s ")
	return loc.name

static func local(g,key,first):
	if g.flag("rescued") and key in ["Foreman","foreman","Well shaft","Coal chute"]:
		return "The last name on the slate has a tick beside it. Nell is out. The crew have hung a lantern where the light will reach down the shaft."
	if key=="Glowkindle" and g.flag("accepted"):
		return "The gnome closes his ledger. The crew have drawn close enough to hear your report. On the counter a scrap of paper lists the cellar, well, laboratory and store." + (" Nell stands by the hatch with her damp coat over her arm." if g.flag("rescued") else "")
	if key=="report" and g.flag("rescued"):return A.LOCAL.report+" Nell stands beside you, one hand on the invoice."
	if key=="Four panels" and g.flag("mosaic_safe"):return "The blades are locked in their slots. A line of fresh boot prints crosses the tiles to the well and the laboratory."
	if key=="Barrel stacks" and g.flag("cellar_clear"):return "You pass the broken barrels in silence. The tracks end at the hole in the wall."
	if key=="Blue vial" and g.flag("store_clear"):return "The vial lies in shards on the floor. A few bottles have survived on the upper shelves."
	if key=="Shepherds" and g.flag("ambush_clear"):return "The last ewe is back behind the hurdle. The shepherds have begun to right the fence."
	if key=="Bell ringer" and g.flag("bell"):return "The child stands under the great bell, looking down the road towards the ford. She twists the broken collar in her hands."
	return A.LOCAL.get(key,paragraph(first,A.OBJECTS.get(key,"")))

# A description is derived from the current world, never appended to NPC
# memory. Old conversations can be resumed without changing their history.
static func context(g,s,state=""):
	var k=s.key
	var loc=g.current_node()
	var title=loc.name
	var detail=""
	match s.kind:
		"world":
			detail=paragraph(loc.get("description",""),A.LOCAL.get(k,""))
		"room","folk":
			title=place(g,k)
			for r in loc.get("rooms",[]):
				if r[0]==k:
					detail=room(g,r)
					break
			if detail=="":detail=A.ROOMS.get(k,"")
		"special":
			title=place(g,{"bildrath":"E1","son":"E5"}.get(k,""))
			detail=A.MEET.get(k,"")
		"event":
			var id=""
			for e in loc.get("events",[]):
				if e.key==k:id=e.room
			if k=="final":id=g.campaign.fate[4]
			title=place(g,id)
			if k=="festival":detail=A.FESTIVAL.get(state,A.FESTIVAL.opening)
			elif g.flag(k) or state.begins_with("result_"):
				for r in loc.get("rooms",[]):
					if r[0]==id:detail=Changed.scene(g,id)
				if detail=="":detail=A.AFTER.get(k,A.LAND.get(g.campaign.location,""))
				if k=="children" and g.flag("dursts_rest"):detail="A small brass key lies in a pool of light. The door stands open. Nothing stirs when you cross the room."
				if k=="doru" and g.flag("doru_1"):detail="A single candle burns beside the broken chain. The priest sits on the lowest step with a lantern in his lap."
				if k=="burial":detail="A mound of wet earth covers the grave. The priest wipes the mud from his boots. Ireena folds the empty little bag and puts it away."
				if k=="mary" and g.flag("mary_0") and not g.flag("mary_news"):detail="The doll is in your keeping. Mary smooths the small hollow it left in the quilt."
			else:detail=A.MEET.get(k,g.DM.V.SCENES.get(k,[""])[0])
		"point":
			var region=g.active_module().parent.get(g.campaign.location,"")
			if region in g.active_module().locations:title=g.active_module().locations[region].name
			detail=local(g,k,g.DM.V.LOCAL.get(k,[""])[0])
	if detail=="":detail=A.LAND.get(g.campaign.location,"") if g.campaign.module=="strahd" else loc.get("description","")
	return [title,detail]

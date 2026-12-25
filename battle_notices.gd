extends Control

# A fixed HUD in arena coordinates. Knocking the camera around, zooming or
# resizing the split pane must never move a message past the edge of the map.
const EDGE := 8.0
const GUTTER := 10.0
const GAP := 3.0
const HOLD := 5.5
const FADE := 0.9
const LIMIT := 5
const PALETTE := {
	"cursor": Color("#a4c0ca"), "note": Color("#f1ce85"),
	"roll": Color("#aaceff"), "damage": Color("#ffac95"),
	"restore": Color("#99e2ba"), "status": Color("#cfbdf6")
}
var readout := ""
var rows: Array[Dictionary] = []
var visible_rows: Array[Dictionary] = []
var cursor_box: Dictionary = {}

func _ready():
	name="RollNotes"
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index=20
	clip_contents=true
	resized.connect(layout)
	set_process(false)

func set_readout(value:String):
	if value==readout:return
	readout=value
	layout()

func post(message:String,kind:String="note"):
	if message.strip_edges().is_empty():return
	# Adjacent modifiers raised in one frame share a line when there is room.
	# Their original, individual entries remain in the full log.
	var frame=Engine.get_process_frames()
	if kind=="note" and rows and rows.back().kind==kind and rows.back().frame==frame:
		var pair=rows.back().text+"   /   "+message
		if ThemeDB.fallback_font.get_string_size(pair,HORIZONTAL_ALIGNMENT_LEFT,-1,12).x<=minf(417,size.x-39):
			rows.back().text=pair
			layout()
			return
	rows.append({"text":message,"kind":kind,"age":0.0,"frame":frame})
	if rows.size()>LIMIT:rows.pop_front()
	layout()
	set_process(true)

func _process(delta:float):
	if not get_parent().active or not is_visible_in_tree():return
	if ability:
		ability.time+=delta
		if ability.time>=ability.seconds:ability.clear()
		queue_redraw()
	for row in rows:row.age+=delta*.74/preload("res://catalogue.gd").SPEED[preload("res://catalogue.gd").text_speed]
	if rows and rows[0].age>=HOLD+FADE:
		while rows and rows[0].age>=HOLD+FADE:rows.pop_front()
		layout()
	elif rows and rows[0].age>HOLD:
		queue_redraw()
	if rows.is_empty() and not ability:set_process(false)

func block(text:String,pt:int,available:float,lines:int)->Dictionary:
	var font=ThemeDB.fallback_font
	var width=clampf(ceilf(font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x)+2.0,1.0,maxf(1,available-GUTTER*2.0))
	var paragraph=TextParagraph.new()
	paragraph.width=width
	paragraph.break_flags=TextServer.BREAK_MANDATORY|TextServer.BREAK_WORD_BOUND|TextServer.BREAK_ADAPTIVE
	paragraph.alignment=HORIZONTAL_ALIGNMENT_LEFT
	paragraph.max_lines_visible=lines
	paragraph.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	paragraph.add_string(text,font,pt)
	var h=ceilf(paragraph.get_size().y)+6
	return {"rect":Rect2(EDGE,EDGE,width+GUTTER*2.0,h),"body":paragraph}

func layout():
	visible_rows.clear()
	cursor_box={}
	queue_redraw()
	if size.x<80 or size.y<48:return
	var available=minf(size.x-2.0*EDGE,440.0)
	var top=EDGE
	if readout!="":
		cursor_box=block(readout,11,available,2 if size.y>300 else 1)
		top=cursor_box.rect.end.y+GAP
	# Keep the newest resolution visible during a burst of saves. Never
	# replay a stale backlog on the next turn or after a window resize.
	var limit=minf(size.y-EDGE,top+clampf(size.y*.18,56.0,112.0))
	var height=0.0
	for i in range(rows.size()-1,-1,-1):
		var row=rows[i]
		var room=limit-top-height
		var pt=12
		var lines=floori((room-6.0)/ceilf(ThemeDB.fallback_font.get_height(pt)))
		if lines<1:break
		var part=block(row.text,pt,available,maxi(1,lines) if visible_rows.is_empty() else 12)
		if height+part.rect.size.y>limit-top:break
		part.entry=row
		visible_rows.push_front(part)
		height+=part.rect.size.y+GAP
	for part in visible_rows:
		part.rect.position.y=top
		top=part.rect.end.y+GAP

func paint(part:Dictionary,kind:String,opacity:float):
	var rect:Rect2=part.rect
	var accent:Color=PALETTE.get(kind,PALETTE.note)
	draw_rect(rect,Color(Color("#101c25"),0.95*opacity))
	draw_rect(rect,Color(accent,0.42*opacity),false,1)
	draw_rect(Rect2(rect.position,Vector2(3,rect.size.y)),Color(accent,opacity))
	var ink=accent if kind=="cursor" else Color("#fff1cf").lerp(accent,.54)
	part.body.draw(get_canvas_item(),rect.position+Vector2(GUTTER,3),Color(ink,opacity))

func _draw():
	if cursor_box:paint(cursor_box,"cursor",1.0)
	for part in visible_rows:
		paint(part,part.entry.kind,1.0-smoothstep(HOLD,HOLD+FADE,part.entry.age))

	if ability:draw_ability()

# A fixed, compact announcement lives on the HUD, outside the camera transform.
var ability={}
func announce(who:String,title:String,detail:String,seconds:float):
	ability={"who":who,"title":title.to_upper(),"detail":detail,"time":0.0,"seconds":seconds}
	set_process(true)
	queue_redraw()

func clear_ability():
	ability={}
	queue_redraw()
	if not rows:set_process(false)

func ability_box()->Rect2:
	var w=minf(424,maxf(1,size.x-24))
	var h=minf(86,maxf(1,size.y-16))
	return Rect2((size.x-w)*.5,maxf(0,size.y-h-14),w,h)

func draw_ability():
	if size.x<110 or size.y<96:return
	var rect=ability_box()
	var t=ability.time
	var a=smoothstep(0,.075,t)*(1.0-smoothstep(ability.seconds-.16,ability.seconds,t))
	var gold=Color(Color("#f4c075"),a)
	var flame=Color(Color("#e76948"),a)
	var font=ThemeDB.fallback_font
	draw_rect(rect.grow(3),Color(.05,.04,.07,.76*a))
	draw_rect(rect,Color(.115,.063,.116,.97*a))
	draw_rect(rect,gold,false,1.0)
	var mid=rect.get_center()
	var progress=clampf(1-t/ability.seconds,0,1)
	draw_line(Vector2(mid.x-rect.size.x*.5*progress,rect.end.y),Vector2(mid.x+rect.size.x*.5*progress,rect.end.y),flame,3.0)
	for side in [-1,1]:
		var at=mid+Vector2(side*(rect.size.x*.5-17),0)
		draw_set_transform(at,PI*.25)
		draw_rect(Rect2(-5,-5,10,10),gold,false,1.5)
		draw_rect(Rect2(-2,-2,4,4),flame)
		draw_set_transform(Vector2.ZERO)
	for row in [[ability.who,14,-26,gold],[ability.title,23,0,Color(1,.945,.84,a)],[ability.detail,14,26,Color(.94,.81,.78,a)]]:
		var w=rect.size.x-60
		var pt=int(row[1])
		while pt>11 and font.get_string_size(row[0],HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x>w:pt-=1
		var line=TextLine.new()
		line.add_string(row[0],font,pt)
		line.width=w
		line.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		line.alignment=HORIZONTAL_ALIGNMENT_CENTER
		line.draw(get_canvas_item(),mid+Vector2(-w*.5,row[2]-line.get_size().y*.5),row[3])

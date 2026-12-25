extends Control
# Persistent, inspectable adventure roll tray. Callers commit consequences only
# through the continuation; animation never consumes gameplay randomness.
signal accepted
const Dice=preload("res://dice_stage.gd")
var spec={}
var clock=0.0
var landed=false
var result_label
var continue_button
var equation_label
var toast=false
var notifications=[]
var notification_detail=[]

static func present(g,record,continuation:Callable):
	g.reset_ui()
	g.adventure_header(record.get("title","Adventure check"),g.module_title()+" • Check result")
	var p=g.adventure_scroll(g.root)
	g.label(p,record.hero+" • "+record.skill,22,Color("#efd298"))
	return mount(g,p,record,continuation)

static func mount(g,p,record,continuation:Callable):
	var tray=load("res://adventure_roll.gd").new()
	tray.name="AdventureD20Roll"
	tray.spec=Dice.build(int(record.get("first",record.die)),int(record.get("second",record.die)),int(record.get("mode",0)),int(record.bonus),int(record.dc),record.skill,"SUCCESS" if record.passed else "FAILURE",record.passed,record.get("kind","DC"))
	tray.custom_minimum_size=Vector2(0,240)
	tray.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	p.add_child(tray)
	tray.equation_label=g.label(p,"d20 %d %+d = %d vs %s %d • %s"%[record.die,record.bonus,record.die+record.bonus,record.get("kind","DC"),record.dc,"SUCCESS" if record.passed else "FAILURE"],21,Color("#88eddc") if record.passed else Color("#ff987e"))
	tray.equation_label.name="AdventureRollEquation";tray.equation_label.visible=false
	tray.result_label=g.label(p,record.message,19)
	tray.result_label.name="AdventureRollConsequence";tray.result_label.visible=false
	tray.continue_button=g.button(p,"Continue • apply outcome",func():
		if not tray.landed or tray.continue_button.disabled:return
		tray.continue_button.disabled=true
		tray.accepted.emit()
		if continuation.is_valid():continuation.call())
	tray.continue_button.name="AdventureRollContinue";tray.continue_button.disabled=true
	g.sound.cue("dice")
	return tray

static func wait_result(g,record):
	var page=g.Scenes.sheet(g,record.hero+" • "+record.skill,false)
	var tray=mount(g,page,record,Callable())
	await tray.accepted

# Keep an active conversation alive beneath the roll instead of replacing its
# Interaction node (which owns the suspended response coroutine).
static func wait_overlay(g,record):
	var shade=ColorRect.new()
	shade.name="AdventureRollOverlay"
	shade.color=Color("#e0080f17")
	shade.z_index=100
	g.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel=PanelContainer.new()
	shade.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var half=g.get_viewport_rect().size*.5-Vector2(20,20)
	panel.offset_left=-minf(380,half.x);panel.offset_right=-panel.offset_left
	panel.offset_top=-minf(300,half.y);panel.offset_bottom=-panel.offset_top
	var box=VBoxContainer.new();panel.add_child(box)
	g.label(box,record.hero+" • "+record.skill,22)
	var p=g.adventure_scroll(box)
	var tray=mount(g,p,record,Callable())
	await tray.accepted
	g.remove_child(shade);shade.queue_free()

# Automatic room searches are secret checks. Gameplay callers still resolve
# discovery and rewards; they do not emit a die, sound, DC or failure notice.
static func notify_roll(_g,_record):
	pass

static func mount_notification(g,record):
	if not is_instance_valid(g) or not g.in_exploration or g.adventure_battle:return
	if g.campaign.get("location","")!=record.location or g.campaign.get("module","")!=record.module:return
	var tray=g.get_node_or_null("AdventureRollNotification")
	if tray==null:
		tray=load("res://adventure_roll.gd").new();tray.name="AdventureRollNotification"
		tray.toast=true;tray.mouse_filter=Control.MOUSE_FILTER_IGNORE;tray.z_index=75
		g.add_child(tray)
		tray.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		tray.offset_left=-minf(430,g.get_viewport_rect().size.x-24);tray.offset_right=-12
		tray.offset_top=-330;tray.offset_bottom=-130
	tray.notifications.append(record)
	if tray.spec.is_empty():tray.next_notification(g)

func next_notification(g):
	if notifications.is_empty():queue_free();return
	var r=notifications.pop_front()
	spec=Dice.build(r.die,r.die,0,r.bonus,r.dc,r.hero+" • "+r.skill,r.get("verdict","SUCCESS" if r.passed else "FAILURE"),r.passed,"DC")
	notification_detail=r.get("detail",[])
	offset_top=-380 if notification_detail else -330
	clock=0.0;landed=false
	g.sound.cue("dice")

func _process(delta):
	clock+=delta
	if toast:
		landed=clock>=1.0
		if clock>=3.0:next_notification(get_parent())
		queue_redraw();return
	if not landed and clock>=1.0:
		landed=true
		result_label.visible=true
		equation_label.visible=true
		continue_button.disabled=false
	queue_redraw()

func _draw():
	if not spec or size.x<=20:return
	var extent=Vector2(size.x,200) if toast and notification_detail else size
	Dice.paint(self,ThemeDB.fallback_font,spec,extent,extent*.5,clock,landed,false)
	if toast and notification_detail and landed:
		var bounds=Rect2(12,179,size.x-24,64)
		draw_rect(bounds,Color("#0c1322f6"))
		draw_rect(bounds,Color("#e6c985"),false,1)
		for i in notification_detail.size():
			Dice.text(self,ThemeDB.fallback_font,Vector2(size.x*.5,196+i*26),notification_detail[i],15,Color("#fff2ce"),size.x-38)


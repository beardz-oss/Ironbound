extends PanelContainer
# The exploration party travels together. Select its individual tokens over the
# current map; no combat positions or artificial distances are introduced.
var g
var epoch=0
var valid:Callable
var callback:Callable
var chosen=[]
var low=1
var high=1
var done=false
var prompt:Label
var confirm:Button
var buttons={}
static func choose(game,title,eligible,apply,maximum=1):
	game.Scenes.close(game)
	var view=load("res://party_targets.gd").new()
	view.g=game;view.epoch=game.generation;view.valid=eligible;view.callback=apply;view.high=maximum
	game.add_child(view);view.name="PartyTargetPicker"
	game.root.process_mode=Node.PROCESS_MODE_DISABLED
	view.add_theme_stylebox_override("panel",game.Folio.frame(Color("#182d32"),12,10))
	var page=VBoxContainer.new();view.add_child(page)
	view.prompt=game.label(page,title+" • Click a party token",20,Color("#e9d4a3"))
	game.label(page,"Your party is travelling together. Highlighted companions are eligible.",14)
	var row=HBoxContainer.new();row.alignment=BoxContainer.ALIGNMENT_CENTER;page.add_child(row)
	for h in game.travellers():
		var b=Button.new();row.add_child(b);b.custom_minimum_size=Vector2(105,135)
		b.toggle_mode=maximum>1;b.tooltip_text="%s • %d/%d HP"%[h.name,h.hp,h.max_hp]
		var content=VBoxContainer.new();b.add_child(content);content.mouse_filter=Control.MOUSE_FILTER_IGNORE
		content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);content.offset_left=6;content.offset_right=-6;content.offset_top=5;content.offset_bottom=-5
		var portrait=TextureRect.new();content.add_child(portrait);portrait.texture=game.tokens.portrait(h)
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size=Vector2(92,92);portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var label=game.label(content,h.name,13);label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		b.disabled=not eligible.call(h);b.modulate=Color.WHITE if not b.disabled else Color(.5,.5,.5)
		view.buttons[h.id]=b;b.pressed.connect(view.pick.bind(h))
	var actions=HBoxContainer.new();page.add_child(actions)
	if maximum>1:view.confirm=game.button(actions,"Confirm targets",view.finish.bind(true));view.confirm.disabled=true
	game.button(actions,"Cancel • Esc",view.finish.bind(false))
	return view
func _process(_delta):
	if done:return
	if epoch!=g.generation or not g.in_exploration:finish(false);return
	position=Vector2(maxf(12,(g.get_viewport_rect().size.x-size.x)*.5),maxf(12,g.get_viewport_rect().size.y-size.y-22))
func _input(event):
	if not done and event.is_action_pressed("ui_cancel"):
		g.get_viewport().set_input_as_handled();finish(false)
func pick(h):
	if done or not valid.call(h):return
	if high==1:chosen=[h];finish(true);return
	if h in chosen:chosen.erase(h)
	elif chosen.size()<high:chosen.append(h)
	for id in buttons:
		buttons[id].set_pressed_no_signal(chosen.any(func(t):return t.id==id))
	confirm.disabled=chosen.is_empty()
	prompt.text="Choose party tokens • %d / %d selected"%[chosen.size(),high]
func finish(accept):
	if done:return
	var current=epoch==g.generation and g.in_exploration
	var selected=chosen.filter(valid) if current else []
	if accept and (not current or selected.size()<low or selected.size()>high):return
	done=true
	if current:g.root.process_mode=Node.PROCESS_MODE_INHERIT
	queue_free()
	if accept:callback.call(selected)

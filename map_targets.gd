extends PanelContainer
# Ephemeral battle UI. Callbacks and pending choices are never saved.
signal resolved(chosen)
var g
var actor=-1
var epoch=0
var stamp=0
var choice=""
var payment=""
var title=""
var predicate:Callable
var callback:Callable
var selected=[]
var minimum=1
var maximum=1
var immediate=true
var reach=0
var done=false
var info:Label
var confirm:Button
static func active(game):return is_instance_valid(game.map_selector) and not game.map_selector.done
static func single(game,label,valid,apply,range_=0):
	game.spell_choice="";game.targeting=false
	return begin(game,label,valid,func(ids):await apply.call(ids[0]),1,1,[],true,range_)
static func many(game,label,ids,low,high,defaults,apply,help=""):
	return begin(game,label,func(j):return j in ids,apply,low,high,defaults,false,0,help)
static func begin(game,label,valid,apply,low,high,defaults,instant,range_=0,help=""):
	if active(game):game.map_selector.finish(false)
	if game.finished or game.order.is_empty():return null
	var view=load("res://map_targets.gd").new()
	view.g=game;view.actor=game.order[game.turn];view.epoch=game.generation;view.stamp=game.turn_stamp
	view.choice=game.spell_choice;view.payment=game.spell_payment
	view.title=label;view.predicate=valid;view.callback=apply
	view.minimum=low;view.maximum=high;view.immediate=instant;view.reach=range_
	game.map_selector=view;game.add_child(view);view.name="MapTargetPicker"
	view.add_theme_stylebox_override("panel",game.Folio.frame(Color("#182d32"),10,8))
	var box=VBoxContainer.new();view.add_child(box)
	view.info=game.label(box,"",15,Color("#e9d4a3"))
	if help!="":game.label(box,help,13)
	var row=HBoxContainer.new();box.add_child(row)
	if not instant:view.confirm=game.button(row,"Confirm targets",view.finish.bind(true))
	game.button(row,"Cancel • Esc",view.finish.bind(false))
	for id in defaults:
		if view.valid(id) and id not in view.selected and view.selected.size()<high:view.selected.append(id)
	game.modal_pending=true;game.arena.active=true
	game.refresh_combat();view.update_prompt()
	return view
func context():
	return is_instance_valid(g) and epoch==g.generation and stamp==g.turn_stamp and not g.finished and not g.order.is_empty() and g.order[g.turn]==actor and g.spell_choice==choice and g.spell_payment==payment
func valid(j):
	return context() and j>=0 and j<g.units.size() and g.present(j) and not g.units[j].get("dead",false) and not g.units[j].has("swallowed_by") and predicate.call(j)
func candidates():
	var out=[]
	for j in g.units.size():
		if valid(j):out.append(j)
	return out
func _process(_delta):
	if done:return
	if not context():finish(false);return
	if is_instance_valid(g.arena):
		custom_minimum_size.x=minf(520,maxf(320,g.arena.size.x-24))
		reset_size()
		position=g.arena.global_position+Vector2(12,maxf(12,g.arena.size.y-size.y-12))
func update_prompt():
	selected=selected.filter(valid)
	info.text=title+" • "+("Click a highlighted token" if immediate else "%d / %d selected • click tokens to toggle"%[selected.size(),maximum])
	if candidates().is_empty():info.text=title+" • No eligible targets in range. Cancel to choose another action."
	if confirm:confirm.disabled=selected.size()<minimum or selected.size()>maximum
func pick(j):
	if not valid(j):
		info.text=title+" • That token is not eligible or is out of range."
		return
	if immediate:selected=[j];finish(true);return
	if j in selected:selected.erase(j)
	elif selected.size()<maximum:selected.append(j)
	elif maximum==1:selected=[j]
	else:info.text="Target limit reached • click a selected token to remove it.";return
	update_prompt();g.refresh_combat()
func finish(accept):
	if done:return
	var usable=context()
	var picks=selected.filter(valid)
	if accept and (not usable or picks.size()<minimum or picks.size()>maximum):update_prompt();return
	done=true
	if g.map_selector==self:
		g.map_selector=null;g.modal_pending=false
		if not accept and g.spell_choice==choice and g.spell_payment==payment:g.spell_choice="";g.targeting=false
	queue_free()
	if epoch==g.generation and is_instance_valid(g.arena) and g.arena.is_inside_tree() and not g.order.is_empty():g.refresh_combat()
	resolved.emit(picks if accept else [])
	if accept and callback.is_valid():await callback.call(picks)

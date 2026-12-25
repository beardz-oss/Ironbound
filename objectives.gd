extends RefCounted

var marks: Array = []
var progress := 0
var offered := false
var outcome := ""
var rules: Dictionary
var hud: Label

func configure(g):
	rules = g.encounter_rules()
	for p in rules.get("targets",[]):
		var cell := Vector2i(int(p[0]),int(p[1]))
		marks.append(cell)
		g.terrain.erase(cell)

func status(g) -> String:
	var text := str(rules.get("goal","Defeat the opposition"))
	if rules.has("required"): text += "   %d/%d"%[progress,int(rules.required)]
	if rules.has("morale"): text += "    •    Resolve %d%%"%resolve(g)
	return text

func resolve(g) -> int:
	var hp := 0
	var full := 0
	for u in g.units:
		if u.hero: continue
		hp+=int(u.get("saved_arrival_hp",u.hp) if u.get("pending_arrival",false) else max(0,u.hp))
		full+=int(u.max_hp)
	return ceili(100.0*hp/maxi(1,full))

func end_turn(g,unit:Dictionary,last:bool) -> bool:
	if not rules.has("required"): return false
	match str(rules.mode):
		"seal":
			if unit.hero and unit.hp>0 and marks.has(unit.pos):
				marks.erase(unit.pos)
				progress+=1
				g.write_log(unit.name+" activates a ward.")
		"hold":
			if last:
				var held:bool = g.units.any(func(u): return u.hero and u.hp>0 and marks.has(u.pos))
				progress = progress+1 if held else 0
				g.write_log("Refuge defended." if held else "The refuge is empty. Hold count reset.")
	if progress<int(rules.required): return false
	outcome = str(rules.resolution)
	finish(g)
	return true

func finish(g):
	g.finished = true
	g.auto_combat = false
	g.arena.active = false
	g.write_log(outcome)
	g.module_battle_result(true)

func negotiate(g) -> bool:
	if offered or not rules.has("morale") or resolve(g)>int(rules.morale): return false
	if not g.units.any(func(u): return not u.hero and u.hp>0): return false
	offered = true
	g.modal_pending = true
	g.auto_combat = false
	g.arena.active = false
	var d := ConfirmationDialog.new()
	d.title = "Resolve broken  •  %d%%"%resolve(g)
	d.dialog_text = str(rules.offer)+"\nSurvivors yield no loot or defeat XP."
	d.ok_button_text = "Accept surrender"
	d.cancel_button_text = "Fight on"
	g.add_child(d)
	d.confirmed.connect(func():
		d.hide()
		d.queue_free()
		g.modal_pending = false
		outcome = str(rules.peace)
		g.set_flag("mercy")
		finish(g))
	d.canceled.connect(func():
		d.queue_free()
		g.modal_pending = false
		g.arena.active = true
		g.begin_turn())
	g.popup_safe(d,Vector2i(610,240))
	return true

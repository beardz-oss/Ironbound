extends RefCounted
# A reminder is consumed only after the player deliberately chooses how to
# proceed. No action is replayed automatically after dismissing this dialog.
static func eligible(g):
	if g.in_exploration or g.auto_combat or g.busy or g.finished or g.modal_pending or g.order.is_empty():return false
	if not is_instance_valid(g.arena) or not g.arena.is_inside_tree() or not g.arena.is_visible_in_tree() or not g.arena.active:return false
	if g.turn<0 or g.turn>=g.order.size():return false
	var u=g.units[g.order[g.turn]]
	return u.hero and not u.has("guest_key") and u.hp>0 and not u.get("dead",false) and not u.get("incapacitated",false) and u.prone and int(u.get("prone_notice_turn",-1))!=g.turn_stamp
static func intercept(g,event):
	# Keyboard 1-6 / Enter / Space can be an action shortcut, a map click is move/attack.
	# End Turn (and any other button) must never trigger the full prone dialog:
	# request_end_turn() already shows its one single confirm. See prompt(g,kind).
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var eb=g.get("end_button")
		if eb!=null and is_instance_valid(eb) and eb.is_visible_in_tree() and eb.get_global_rect().has_point(event.position):return false
		var pb=g.get("prone_button")
		if pb!=null and is_instance_valid(pb) and pb.is_visible_in_tree() and pb.get_global_rect().has_point(event.position):return false
	if not eligible(g):return false
	if event is InputEventMouseButton:
		if not event.pressed or event.button_index!=MOUSE_BUTTON_LEFT:return false
		if is_instance_valid(g.prone_button) and g.prone_button.is_visible_in_tree() and not g.prone_button.disabled and g.prone_button.get_global_rect().has_point(event.position):return false
	elif event is InputEventKey:
		if not event.pressed or event.echo:return false
		if g.get_viewport().gui_get_focus_owner() is LineEdit or g.get_viewport().gui_get_focus_owner() is TextEdit:return false
		if not (event.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE] or event.keycode>=KEY_1 and event.keycode<=KEY_6):return false
	else:return false
	return prompt(g)
static func description(g,idx):
	var cost=g.stand_cost(idx);var remaining=int(g.units[idx].remaining)
	var text="Attack rolls have Disadvantage while prone; Advantage can cancel it. Spells that force saving throws do not use attack rolls.\n\nCrawling costs 10 ft of movement per 5-ft square, or 15 ft through difficult terrain. Nearby attacks against you (within 5 ft) have Advantage; more distant attacks have Disadvantage.\n\n"
	if g.can_stand(idx):text+="Stand up for %d ft of movement (%d ft available). Standing uses no action or bonus action."%[cost,remaining]
	elif g.effective_speed(idx)<=0:text+="You cannot stand while your Speed is 0. Deal with the effect preventing movement first."
	else:text+="Standing needs %d ft of movement, but only %d ft remains. You can still choose an action that is available to you."%[cost,remaining]
	return text+"\n\nYour attempted input has been paused. After choosing, select your action or destination again."
static func prompt(g,kind="action"):
	if kind not in ["move","attack","action"]:return false
	if not eligible(g):return false
	var idx=g.order[g.turn];var epoch=g.generation;var stamp=g.turn_stamp
	var d=AcceptDialog.new();d.name="ProneReminder";d.title=g.units[idx].name+" — PRONE";d.exclusive=true
	g.add_child(d);d.get_ok_button().hide();g.modal_pending=true
	var scroll=ScrollContainer.new();scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;d.add_child(scroll)
	var page=VBoxContainer.new();page.size_flags_horizontal=Control.SIZE_EXPAND_FILL;page.add_theme_constant_override("separation",12);scroll.add_child(page)
	g.label(page,"PRONE • Standing costs movement, not an action",24,Color("#efd090"))
	g.label(page,description(g,idx),17).name="ProneExplanation"
	var row=HBoxContainer.new();page.add_child(row)
	var stand=g.button(row,"Stand up • %d ft"%g.stand_cost(idx),decide.bind(g,d,idx,stamp,epoch,"stand"));stand.name="ProneStand";stand.disabled=not g.can_stand(idx)
	var stay=g.button(row,"Keep prone this turn",decide.bind(g,d,idx,stamp,epoch,"stay"));stay.name="ProneStay"
	g.button(row,"Cancel attempt",decide.bind(g,d,idx,stamp,epoch,"cancel")).name="ProneCancel"
	d.canceled.connect(decide.bind(g,d,idx,stamp,epoch,"cancel"))
	g.popup_safe(d,Vector2i(650,510))
	if not stand.disabled:stand.grab_focus()
	else:stay.grab_focus()
	return true
static func decide(g,d,idx,stamp,epoch,choice):
	if not is_instance_valid(d) or d.is_queued_for_deletion():return
	d.queue_free()
	if g.generation!=epoch:return
	g.modal_pending=false
	if g.finished or g.order.is_empty() or g.order[g.turn]!=idx or g.turn_stamp!=stamp:return
	var u=g.units[idx]
	if choice=="cancel":return
	if choice=="stand" and (not u.prone or not g.can_stand(idx)):return
	u.prone_notice_turn=stamp
	if choice=="stand":g.toggle_prone()
	else:
		g.combat_note(u.name+" chooses to remain prone this turn. Attack-roll disadvantage and crawling costs still apply.","status")
		g.refresh_combat()

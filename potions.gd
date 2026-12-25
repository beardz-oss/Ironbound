extends RefCounted

const HEAL="Potion of Healing"
const VEIL="Potion of Invisibility"
const VITAL="Potion of Vitality"
const TYPES=[HEAL,VEIL,VITAL]
const TIMERS=["potion_veil","potion_vital"]

static func carried(t):
	if not t.hero:return []
	return TYPES.filter(func(n):return n in t.get("pack",[]))

static func blocked(g,i,item):
	if i<0 or i>=g.units.size() or g.order.is_empty() or g.order[g.turn]!=i:return "Wait for this hero’s turn."
	var t=g.units[i]
	if not t.hero or t.has("guest_key") or g.auto_combat:return "Only a player-controlled hero can drink here."
	if g.busy or g.finished or g.modal_pending:return "Wait until the current action finishes."
	if t.hp<=0 or t.get("dead",false) or t.get("incapacitated",false) or t.get("lethargy",false) or not g.present(i):return "Unable to act."
	if g.Wild.active(t):return "Return to natural form to use your pack."
	if t.bonus_spent or t.get("spell_slow",false) and t.acted:return "Bonus action unavailable."
	if item not in TYPES or not item in t.pack:return "No potion left."
	if item==HEAL and t.has("chill_until"):return "Chill Touch prevents healing."
	if item==HEAL and not g.ExtendedSpecies.can_heal(t):return "Hunger for Flesh prevents healing until a recovery feeding."
	return unnecessary(t,item)

static func unnecessary(t,item):
	if item==HEAL and t.hp>=t.max_hp:return "Already at maximum HP."
	if item==VEIL and (t.has("potion_veil") or t.get("spell_invisible",false)):return "Already invisible."
	return ""

static func update(g,i):
	var b=g.potion_button
	var t=g.units[i]
	var stock=carried(t)
	b.visible=not stock.is_empty() and not t.has("guest_key")
	if not b.visible:return
	var count=0
	var lines=["Drink as a bonus action."]
	b.disabled=true
	for n in stock:
		var reason=blocked(g,i,n)
		count+=t.pack.count(n)
		if reason=="":b.disabled=false
		lines.append("%s ×%d • %s"%[n,t.pack.count(n),reason if reason else g.Bag.ITEMS[n][2]])
	b.text="Drink Potion (%d)"%count
	b.tooltip_text="\n".join(lines)

static func choose(g):
	var i=g.order[g.turn]
	var t=g.units[i]
	var stock=carried(t)
	if stock.size()==1:
		drink(g,i,stock[0])
		return
	if not stock or g.has_node("DrinkPotion"):return
	var dialog=AcceptDialog.new()
	dialog.name="DrinkPotion"
	dialog.title=t.name+"   /   Drink a potion"
	dialog.ok_button_text="Cancel"
	dialog.exclusive=true
	g.add_child(dialog)
	var box=VBoxContainer.new()
	dialog.add_child(box)
	g.label(box,"Bonus action   •   %d/%d HP"%[t.hp,t.max_hp],17)
	for n in stock:
		var reason=blocked(g,i,n)
		var b=g.button(box,n+"   ×"+str(t.pack.count(n)),pick.bind(g,i,n,dialog,g.generation,g.turn_stamp))
		b.disabled=reason!=""
		g.label(box,reason if reason else g.Bag.ITEMS[n][2],14)
	dialog.visibility_changed.connect(func():
		if not dialog.visible:dialog.queue_free())
	g.popup_safe(dialog,Vector2i(480,340))

static func pick(g,i,n,dialog,epoch,stamp):
	dialog.hide()
	if g.generation==epoch and g.turn_stamp==stamp:drink(g,i,n)

static func drink(g,i,n):
	if blocked(g,i,n)!="":return
	var t=g.units[i]
	t.bonus_spent=true
	if t.get("spell_slow",false):t.actions_left=0
	g.spell_choice=""
	g.targeting=false
	g.wall_points.clear()
	var old=t.hp
	var result=consume(g,t,n)
	if t.has("tally"):t.tally.potions=t.tally.get("potions",0)+1
	g.combat_note("%s • %s • Bonus action • %s • %d left."%[t.name,n,result,t.pack.count(n)],"restore")
	g.Effects.burst(g.arena,t,"+%d HP"%(t.hp-old) if n==HEAL else "INVISIBLE" if n==VEIL else "VITALITY",true)
	g.play_sound("heal" if n==HEAL else "spell")
	g.refresh_combat()
	if is_instance_valid(g.sheet) and g.sheet_index==i:
		g.sheet_summary.text=g.record_summary(i)
		g.sheet_summary.tooltip_text=g.record_tooltip(i)
		g.arena.active=false
		g.fill_equipment(g.equipment_view,i)

# Shared by the action bar, combat sheet and adventuring inventory.
static func consume(g,t,n):
	if n==HEAL and not g.ExtendedSpecies.can_heal(t):return "Hunger for Flesh prevents healing."
	t.pack.erase(n)
	g.Records.add(t,"potions")
	if n==HEAL:
		var a=g.rng.randi_range(1,4)
		var b=g.rng.randi_range(1,4)
		var hp=mini(t.max_hp-t.hp,a+b+2)
		t.hp+=hp
		if hp>0:g.ExtendedSpecies.magically_healed(t)
		g.Records.heal(t,t,hp)
		return "2d4 [%d, %d] + 2 = %d • restored %d HP • %d/%d HP"%[a,b,a+b+2,hp,t.hp,t.max_hp]
	if n==VEIL:
		t.potion_veil=3600
		return "Invisible for 1 hour or until attacking, dealing damage or casting a spell"
	for key in ["poisoned","poison_turns","venom_by","venoms","stench"]:t.erase(key)
	if g.ExtendedSpecies.can_heal(t):t.erase("exhaustion")
	t.potion_vital=86400
	return "Poison and exhaustion removed. Hit Dice spent to heal give maximum rolls for 24 hours"

static func reveal(g,t,reason):
	if t.erase("potion_veil"):g.combat_note(t.name+" • Potion of Invisibility ends • "+reason+".","status")

static func tick(g,t,seconds,i):
	g.ExtendedSpecies.tick(t,seconds)
	for key in TIMERS:
		if not t.has(key):continue
		t[key]-=seconds
		if t[key]<=0:
			t.erase(key)
			if i>=0:g.combat_note(t.name+" • "+(VEIL if key=="potion_veil" else VITAL)+" expires.","status")

static func settle(h,u):
	for key in TIMERS:
		if u.has(key):h[key]=u[key]
		else:h.erase(key)


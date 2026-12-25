extends RefCounted

# Count tenths of a pound. Stacked rings, potions and equipped gear count
# exactly the same way in a trade, a shop, a ground pickup and the UI.
const PACK="Explorer pack"
const SEARCH_BONUS=1
const WATCH_BONUS=2

static func capacity(h):
	var stats=h.get("wild_base",{}).get("stats",h.stats)
	return roundi(maxi(0,int(stats[0]))*15*preload("res://species_core.gd").carry_factor(h)*preload("res://extended_species.gd").carry_factor(h))

static func units(g,item):
	return roundi(g.Bag.weight(g,item)*10.0) if item!="" else 0

static func load_units(g,h):
	var n=0
	for item in h.get("equipment",{}).values():n+=units(g,item)
	for item in h.get("pack",[]):n+=units(g,item)
	return n

static func free_units(g,h):
	return capacity(h)*10-load_units(g,h)

static func line(g,h):
	return "%.1f / %d lb   ·   %.1f lb free"%[load_units(g,h)*.1,capacity(h),maxi(0,free_units(g,h))*.1]

static func fits(g,h,item):
	return units(g,item)<=free_units(g,h)

static func reason(g,h,item):
	var room=free_units(g,h)
	if units(g,item)<=room:return ""
	return "%s can't carry that much. %s weighs %.1f lb. Only %.1f lb free (limit %d lb)."%[h.name,item,g.Bag.weight(g,item),maxi(room,0)*.1,capacity(h)]

static func warn(g,message):
	var old=g.get_node_or_null("CarryWarning")
	if is_instance_valid(old) and old.visible:
		old.dialog_text=message
		return
	var d=AcceptDialog.new()
	d.name="CarryWarning"
	d.title="Carrying capacity"
	d.dialog_text=message
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
	g.add_child(d)
	d.popup_centered()

static func outfitter(g):
	for h in g.adventure_members():
		if h.hp>0 and not h.get("dead",false) and PACK in h.get("pack",[]):return h
	return {}

# Direct transfers never choose a different recipient. Only unassigned loot
# can go to another living party member. Overflow remains recoverable.
static func receive(g,h,item):
	if not fits(g,h,item):return false
	h.pack.append(item)
	return true

static func assign_item(g,item,preferred={}):
	var group=g.adventure_members()
	if preferred and preferred in group:
		group.erase(preferred)
		group.push_front(preferred)
	for h in group:
		if h.get("dead",false) or h.hp<=0:continue
		if receive(g,h,item):return h
	return {}

static func location(g):
	return "wilds@"+g.campaign.overworld.pos if g.campaign.get("location")=="wilds" and g.campaign.has("overworld") else g.campaign.get("location","")

static func set_down(g,items):
	if not items:return
	if not g.campaign:
		g.shared_storage.append_array(items)
		return
	var c=g.campaign
	if not c.has("dropped"):c.dropped={}
	var loc=location(g)
	if not c.dropped.has(loc):c.dropped[loc]=[]
	c.dropped[loc].append_array(items)

static func list_items(items):
	var counts={}
	for item in items:counts[item]=counts.get(item,0)+1
	var lines=[]
	for item in counts:lines.append(item+(" ×%d"%counts[item] if counts[item]>1 else ""))
	return ", ".join(lines)

static func overflow_text(items):
	if not items:return ""
	return "No one can carry the rest. Use Recover items here after freeing space. Left behind • "+list_items(items)+"."

static func award(g,items,preferred={}):
	var remaining=[]
	var received={}
	for item in items:
		var owner=assign_item(g,item,preferred)
		if not owner:
			remaining.append(item)
			continue
		if not received.has(owner.name):received[owner.name]=[]
		received[owner.name].append(item)
	set_down(g,remaining)
	var lines=[]
	for who in received:lines.append(who+" takes "+list_items(received[who])+".")
	if remaining:lines.append(overflow_text(remaining))
	return "\n".join(lines)

# When an older inventory or a loss of Strength exceeds the limit, protect
# worn gear first. Never destroy the excess or change the combat RNG.
static func excess(g,h):
	var room=free_units(g,h)
	var removed=[]
	if room>=0 or h.get("dead",false) or h.has("guest_key"):return removed
	var bag=h.pack.duplicate()
	bag.sort_custom(func(a,b):return units(g,a)>units(g,b))
	for item in bag:
		if room>=0:break
		h.pack.erase(item)
		removed.append(item)
		room+=units(g,item)
	if room<0:
		var slots=h.equipment.keys()
		slots.sort_custom(func(a,b):return units(g,h.equipment[a])>units(g,h.equipment[b]))
		for slot in slots:
			if room>=0:break
			var item=h.equipment[slot]
			if item=="":continue
			removed.append(item)
			room+=units(g,item)
			h.equipment[slot]=""
	return removed

static func fit_record(g,h):
	var removed=excess(g,h)
	if not removed:return
	set_down(g,removed)
	g.recalc_record_ac(h)
	var info=h.name+" • Over the carrying limit. "+list_items(removed)+" moved to "
	if g.campaign:
		g.note(info+"Recover items at this location.")
		g.campaign.message=g.exploration_message
	else:g.guild_status=info+"Shared Storage."

static func fit_battle(g,i):
	var h=g.units[i]
	if not h.hero or h.get("dead",false):return
	var removed=excess(g,h)
	if not removed:return
	# Saved with the combatant, separate from the pre-battle checkpoint.
	if not h.has("set_down"):h.set_down=[]
	h.set_down.append_array(removed)
	g.update_equipment_stats(i)
	g.combat_note(h.name+" can't carry that much. Set aside until victory • "+list_items(removed)+".","status")

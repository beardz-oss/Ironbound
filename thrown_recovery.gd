extends RefCounted

# Provenance stays on the saved combatant; ground_items remains compatible
# with the map renderer and old battle saves. Only real thrown items qualify.
const WEAPONS=["Javelin","Handaxe","Dagger","Spear","Trident","Light Hammer","Dart"]

static func is_thrown(g,h,item):
	return h.get("ranged",false) and g.Relics.base(item) in WEAPONS

static func dropped(h,cell,item):
	if not h.get("hero",false):return
	if not h.has("thrown_drops"):h.thrown_drops=[]
	h.thrown_drops.append({"cell":cell,"item":item})

static func picked(g,cell,item,collector):
	for owner in g.units:
		for entry in owner.get("thrown_drops",[]).duplicate():
			if entry.cell==cell and entry.item==item:
				owner.thrown_drops.erase(entry)
				if not collector.get("hero",false):
					if not collector.has("claimed_throws"):collector.claimed_throws=[]
					collector.claimed_throws.append({"owner":owner.get("id",-1),"item":item})
				return

static func recover(g):
	var pending=[]
	for h in g.units:
		for entry in h.get("thrown_drops",[]):
			var ground=g.ground_items.get(entry.cell,[])
			if entry.item not in ground:continue
			ground.erase(entry.item)
			if not ground:g.ground_items.erase(entry.cell)
			pending.append({"owner":h.get("id",-1),"item":entry.item})
		h.erase("thrown_drops")
		if h.get("hp",0)<=0 and not h.get("escaped",false):
			for entry in h.get("claimed_throws",[]):
				if entry.item in h.get("pack",[]):
					h.pack.erase(entry.item)
					pending.append(entry)
		h.erase("claimed_throws")
	var receipts={}
	var overflow=[]
	for entry in pending:
		var party=g.units.filter(func(u):return u.get("hero",false) and not u.get("dead",false))
		party.sort_custom(func(a,b):return a.get("id",-1)==entry.owner and b.get("id",-1)!=entry.owner)
		var placed=false
		for h in party:
			if g.Carry.receive(g,h,entry.item):
				if not receipts.has(h.name):receipts[h.name]=[]
				receipts[h.name].append(entry.item)
				placed=true
				break
		if not placed:overflow.append(entry.item)
	var lines=[]
	for who in receipts:lines.append("Recovered thrown weapons • %s: %s."%[who,g.Carry.list_items(receipts[who])])
	if overflow:
		# The campaign settlement moves these into recoverable location loot.
		var holder=g.units.filter(func(u):return u.get("hero",false))
		if holder:
			if not holder[0].has("set_down"):holder[0].set_down=[]
			holder[0].set_down.append_array(overflow)
		lines.append(g.Carry.overflow_text(overflow))
	var receipt="\n".join(lines)
	if receipt:g.combat_note(receipt,"status")
	return receipt

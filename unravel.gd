extends RefCounted

# A cast targets either one area/effect or all ongoing spells ON a
# creature. Dispel Magic never cancels a remote effect by hitting its owner.
static func make(g,kind,n,j,i=-1,key=""):
	var rank=int(g.Magic.ALL.get(n,{}).get("l",1))
	if i>=0:
		var f=g.units[i].get("focus",{})
		rank=int(f.get("level",f.get("rank",rank)))
	elif j>=0:rank=int(g.units[j].get("spell_ranks",{}).get(n,rank))
	return {"kind":kind,"name":n,"rank":rank,"j":j,"i":i,"key":key}

static func on_creature(g,j):
	var t=g.units[j]
	var all=[]
	for e in t.get("arc_states",[]):
		if e.spell=="Heat Metal":continue
		all.append({"kind":"arc","name":e.spell,"rank":e.level,"j":j,"i":e.owner,"effect":e})
	for n in g.Durations.SPELLS:
		if g.Durations.left(t,n)>0:all.append(make(g,"timed",n,j))
	if t.get("shielded",false):all.append(make(g,"flag","Shield",j,-1,"shielded"))
	if t.has("guiding_until"):all.append(make(g,"flag","Guiding Bolt",j,-1,"guiding_until"))
	if t.has("wisp_by"):all.append(make(g,"flag","Starry Wisp",j,-1,"wisp_by"))
	if t.has("chill_until"):all.append(make(g,"flag","Chill Touch",j,-1,"chill_until"))
	if t.has("haste_owner"):all.append(make(g,"focus","Haste",j,t.haste_owner))
	for c in t.get("enchantments",[]):all.append(make(g,"condition",c.spell,j,c.owner))
	for i in g.units.size():
		var f=g.units[i].get("focus",{})
		if not f:continue
		if f.get("contact",-1)==j or f.get("hex_target",-1)==j or f.get("mark",-1)==j or (j==i and f.spell in ["Fount of Moonlight","Spirit Guardians"]):
			all.append(make(g,"focus",f.spell,j,i))
	for key in t.get("focus_effects",{}):
		if key=="marked_by":continue
		for i in t.focus_effects[key].sources:
			var f=g.units[i].get("focus",{})
			if f and f.spell not in ["Web","Entangle","Ensnaring Strike"]:all.append(make(g,"layer",f.spell,j,i,key))
	return all

static func areas(g,p):
	var options=[]
	for i in g.units.size():
		var h=g.units[i]
		for slick in h.get("slicks",[]):
			if p in slick.cells:options.append({"kind":"slick","name":"Grease","rank":slick.level,"i":i,"effect":slick})
		var f=h.get("focus",{})
		if not f or f.spell=="Wall of Force":continue
		if p==f.get("ground",null) or p in f.get("cells",[]) or h.get("spirit",{}).get("pos",null)==p:
			options.append(make(g,"focus",f.spell,-1,i))
	return options

static func targets(g,p):
	var out=[]
	var j=g.occupant(p)
	if j>=0:
		var attached=on_creature(g,j)
		if attached:
			var labels=attached.map(func(row):return row.name+" L"+str(row.rank))
			out.append({"label":g.units[j].name+" • "+", ".join(labels),"items":attached})
	for effect in areas(g,p):
		out.append({"label":effect.name+" L"+str(effect.rank)+" • "+g.units[effect.i].name,"items":[effect]})
	return out

static func remove_layer(g,c):
	var t=g.units[c.j]
	var layer=t.get("focus_effects",{}).get(c.key,{})
	if not layer:return
	layer.sources.erase(c.i)
	if layer.sources:return
	t.focus_effects.erase(c.key)
	if layer.base==null:t.erase(c.key)
	else:t[c.key]=layer.base
	for other in g.units:
		for effect in other.get("focus_effects",{}).values():
			if effect.sources.has(c.i):return
	g.Focus.end(g,c.i)

static func cast(g,owner,items,level):
	var a=g.units[owner]
	var ability=g.Kit.STAT[g.Kit.index(a)]
	for c in items:
		if c.rank>level:
			var die=g.ControlMagic.check(g,owner,ability)
			var bonus=g.mod(a.stats[ability])
			var dc=10+c.rank
			g.combat_note("Dispel Magic • %s • %s check %d %+d = %d vs DC %d • %s"%[c.name,g.ControlMagic.ABILITIES[ability],die,bonus,die+bonus,dc,"passed" if die+bonus>=dc else "failed"],"roll")
			if die+bonus<dc:continue
		match c.kind:
			"slick":g.units[c.i].slicks.erase(c.effect)
			"arc":g.Charms.remove(g,c.j,c.effect)
			"timed":
				var t=g.units[c.j]
				var old=t.hp
				g.Durations.clear(t,c.name)
				if c.name=="Mage Armor":g.update_equipment_stats(c.j)
				if c.name=="Longstrider" and g.order[g.turn]==c.j:
					var cost=20 if t.get("haste",false) else 10
					t.turn_speed=maxi(0,t.turn_speed-cost)
					t.remaining=maxi(0,t.remaining-cost)
				if t.hp<=0 and old>0 and not g.Durations.intercept(g,t,old,c.j):
					t.prone=true
					t.reaction=false
					g.Focus.end(g,c.j)
			"flag":
				var t=g.units[c.j]
				if c.key=="shielded":t.shielded=false
				else:t.erase(c.key)
			"focus":g.Focus.end(g,c.i)
			"layer":remove_layer(g,c)
			"condition":
				var t=g.units[c.j]
				for e in t.get("enchantments",[]).duplicate():
					if e.owner==c.i:g.ControlMagic.release(g,c.j,e)
		g.combat_note("Dispel Magic • "+c.name+" ends.","status")

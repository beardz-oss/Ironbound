extends RefCounted
# Zones live in the caster's focus record, including their per-turn save stamps.
const W=preload("res://wild.gd")
static func open_pack(g,p):
	for q in [p,p+Vector2i.ONE,p+Vector2i.RIGHT,p+Vector2i.DOWN]:
		if not Rect2i(Vector2i.ZERO,g.map_size).has_point(q) or g.terrain.get(q,"") in ["wall","arcane"] or g.occupant(q)>=0:return false
	return true
static func inside(q,p,pack,aid=false):
	if pack:return Rect2i(p-Vector2i(2,2),Vector2i(6,6)).has_point(q)
	return q.distance_squared_to(p)<=(4 if aid else 1)
static func contains(g,j,p,pack,aid=true):
	for q in g.footprint_cells(j,g.units[j].pos):
		if inside(q,p,pack,aid) and g.visible_between(p,q):return true
	return false
static func preview(g,p,key)->Array[Vector2i]:
	var out:Array[Vector2i]=[]
	if key not in ["Land’s Aid","Guide pack","Move Moonbeam","Conjure Animals","Moonbeam"]:return [p]
	for x in range(-2,4):
		for y in range(-2,4):
			var q=p+Vector2i(x,y)
			if inside(q,p,key in ["Guide pack","Conjure Animals"],key=="Land’s Aid") and Rect2i(Vector2i.ZERO,g.map_size).has_point(q) and g.visible_between(p,q):out.append(q)
	return out
static func draw(v,start,s):
	for h in v.units:
		if h.get("focus",{}).has("center"):
			var f=h.focus
			var pack=f.spell=="Conjure Animals"
			var tint=Color("#80f7b8") if pack else Color("#afcfff")
			var center=start+(Vector2(f.center)+Vector2.ONE*(1.0 if pack else .5))*s
			for q in f.cells:v.draw_rect(Rect2(start+Vector2(q)*s,Vector2.ONE*s),Color(tint,.18))
			v.draw_arc(center,(2.85 if pack else 1.4)*s,0,TAU,48,tint,1.5,true)
			if pack:
				for offset in [Vector2.ZERO,Vector2(-.4,-.34),Vector2(.4,.28)]:
					var paw=center+s*offset
					v.draw_circle(paw,s*.14,tint)
					for x in 3:v.draw_circle(paw+s*Vector2((x-1)*.14,-.22+.045*abs(x-1)),s*.06,tint)
			else:
				v.draw_circle(center,s*.36,tint)
				v.draw_circle(center+Vector2(.12,-.08)*s,s*.3,Color("#334459"))
		if h.hp>0 and (h.has("wisp_by") or h.get("wild_form","")=="Giant Fire Beetle" or h.get("focus",{}).get("spell","")=="Fount of Moonlight"):
			var center=start+(Vector2(h.pos)+Vector2.ONE*.5*float(h.get("footprint",1)))*s
			var tint=Color("#f2dd77") if h.get("wild_form","")=="Giant Fire Beetle" else Color("#b6dcff")
			for ring in 5:v.draw_circle(center,s*(.6+.22*ring),Color(tint,.055))
			for ray in 9:
				var normal=Vector2.from_angle(ray*TAU/9)
				v.draw_line(center+normal*.42*s,center+normal*.54*s,tint,1.6,true)
		if h.has("familiar") and h.hp>0:
			var c=start+(Vector2(h.pos)+Vector2(.86,.14))*s
			v.draw_circle(c,s*.15,Color("#162e37"))
			v.draw_arc(c,s*.14,0,TAU,16,Color("#92ffb4"),1.5)
			var tex=v.battle.tokens.foe(h.familiar,"srd-2024")
			if tex:v.draw_texture_rect(tex,Rect2(c-Vector2.ONE*s*.13,Vector2.ONE*s*.26),false)
static func place(g,i,p,rank,epoch):
	var h=g.units[i]
	if not h.has("focus"):return
	var f=h.focus
	f.center=p
	f.rank=rank
	f.cells=g.Hazards.filter_cells(g,f.get("cast_origin",h.pos),rank,preview(g,p,f.spell))
	if not f.has("ticks"):f.ticks={}
	g.arena.queue_redraw()
	for j in g.units.size():
		await pulse(g,i,j,epoch)
		if epoch!=g.generation:return
static func pulse(g,i,j,epoch):
	var h=g.units[i]
	var t=g.units[j]
	var f=h.get("focus",{})
	if not f.has("center") or not g.present(j) or t.hp<=0 or t.has("swallowed_by"):return
	var pack=f.spell=="Conjure Animals"
	if not contains(g,j,f.center,pack,false) or not g.Zones.overlaps(g,j,t.pos,f.cells):
		if t.get("moon_lock",-1)==i:t.erase("moon_lock")
		return
	if pack and (t.hero or not g.visible_between(h.pos,t.pos) or g.Stealth.unseen(g,j,i)):return
	if f.ticks.get(j,-1)==g.turn_stamp:return
	f.ticks[j]=g.turn_stamp
	var dc=8+g.Magic.modifier(g,h,f.spell)+g.Progress.pb(h.level)
	var passed=await g.Aoe.save(g,j,1 if pack else 2,dc,f.spell,epoch)
	if epoch!=g.generation:return
	if passed and pack:return
	if not passed and not pack and W.active(t):
		W.leave(g,j,"Moonbeam")
		t.moon_lock=i
	var pool=[]
	var dmg=g.Magic.Origin.damage_penalty(g,h,g.Magic.dice(g,f.rank,10,pool))
	await g.Damage.play(g,epoch,f.spell,t.pos,pool,dmg,false,{"quick":true})
	if epoch!=g.generation:return
	if passed:dmg=floori(dmg*.5)
	await g.wizard_damage(j,g.element_damage(t,"slashing" if pack else "radiant",dmg),false,epoch,true,f.spell,i)
static func contact(g,j,epoch):
	for i in g.units.size():
		if g.units[i].get("focus",{}).has("center"):
			await pulse(g,i,j,epoch)
			if epoch!=g.generation:return
static func end_turn(g,j,epoch):
	await contact(g,j,epoch)
	if g.generation!=epoch:return
	var h=g.units[j]
	if h.has("swallowing"):
		var k=h.swallowing
		var t=g.units[k]
		var frog=h.wild_form=="Giant Frog"
		if not frog or t.swallow_turn!=g.turn_stamp:
			var pool=[]
			var dmg=g.Magic.dice(g,2,4,pool) if frog else g.Magic.dice(g,3,6,pool)
			await g.Damage.play(g,epoch,"Swallow",h.pos,pool,dmg,false,{"quick":true})
			if epoch!=g.generation:return
			await g.wizard_damage(k,g.element_damage(t,"acid",dmg),false,epoch,true,"Swallow",j)
			if epoch!=g.generation:return
			if h.has("swallowing") and (frog or t.hp<=0):g.Feral.disgorge(g,j)
	for i in g.units.size():
		var u=g.units[i]
		if u.get("wild_form","")=="Octopus" and i!=j and g.unit_distance(i,j,u.pos,h.pos)<=5:ink(g,u)
		if u.has("ink") and g.round_no>=u.ink.until:
			for p in u.ink.cells:
				if not g.units.any(func(o):return p in o.get("focus",{}).get("cells",[]) and o.focus.spell=="Fog Cloud"):g.fog.erase(p)
			u.erase("ink")
static func ink(g,h):
	if not h.reaction or h.get("wild_spent",false) or not g.Feral.wet(g,h):return
	h.reaction=false
	h.wild_spent=true
	h.ink={"until":g.round_no+10,"cells":[]}
	for q in g.footprint_cells(g.units.find(h),h.pos):
		g.fog[q]=true
		h.ink.cells.append(q)
	g.combat_note(h.name+" • Ink Cloud obscures the water.")
static func response(g,i,epoch):
	var h=g.units[i]
	if h.get("wild_form","")=="Giant Octopus":ink(g,h)
	if h.get("focus",{}).get("spell","")!="Fount of Moonlight" or not h.reaction:return
	var j=g.order[g.turn]
	var t=g.units[j]
	if t.hero or g.unit_distance(i,j,h.pos,t.pos)>60 or not g.visible_between(h.pos,t.pos) or g.Stealth.unseen(g,j,i):return
	if not await g.Triggers.take(g,h,"Fount of Moonlight","Try to blind "+t.name+" with a flash of light? This costs your reaction.",epoch):return
	if g.generation!=epoch:return
	h.reaction=false
	var saved=await g.Aoe.save(g,j,2,8+g.mod(h.stats[4])+g.Progress.pb(h.level),"Fount of Moonlight",epoch)
	if g.generation!=epoch:return
	if not saved:
		t.flash_by=i
		g.combat_note(t.name+" • Blinded by the flash")

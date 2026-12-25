extends RefCounted
# A single walkable surface per tile: raised fighting galleries, not stacked
# floors. Stairs connect heights; teleportation and flight use existing rules.
static func active(g):return g.adventure_battle and g.landscape.get("bryn_ramparts",false)
static func height(g,p):return int(g.landscape.get("elevation",{}).get(p,0)) if active(g) else 0
static func stairs(g,p):return g.landscape.get("siege_stairs",{}).has(p)
static func placement(g,index,p):
	if not active(g) or g.units[index].get("flying",false):return true
	var cells=g.footprint_cells(index,p);var low=height(g,p);var high=low
	for c in cells:low=mini(low,height(g,c));high=maxi(high,height(g,c))
	if low==high:return true
	# Larger creatures may straddle successive stair treads, never a cliff.
	return high-low<=5 and cells.all(func(c):return height(g,c)==high or stairs(g,c))
static func step(g,index,a,b):
	if not active(g) or g.units[index].get("flying",false):return true
	var rise=absi(height(g,a)-height(g,b))
	if rise==0:return true
	if a.x!=b.x or absi(a.y-b.y)!=1:return false
	return rise<=5 and (stairs(g,a) or stairs(g,b))
static func eye(g,p):
	var index=g.occupant(p);var body=4.0
	if index>=0 and "Giant" in g.units[index].get("race",""):body=15.0
	return height(g,p)+body
static func occludes(g,p,a,b,a_eye=null,b_eye=null):
	if not active(g) or height(g,p)<=0:return false
	var segment=Vector2(b-a);var ratio=clampf(Vector2(p-a).dot(segment)/maxf(1,segment.length_squared()),0,1)
	return height(g,p)>lerpf(eye(g,a) if a_eye==null else a_eye,eye(g,b) if b_eye==null else b_eye,ratio)
static func cover(g,a,b):
	# Battlements protect defenders from the snowy exterior, not from someone
	# who has climbed the stairs behind them. Cover never stacks with cover.
	return 2 if active(g) and height(g,b)>=10 and height(g,a)<height(g,b) and a.y>b.y else 0
static func save_cover(g,source,index,stat):
	var bonus=cover(g,source,g.units[index].pos) if stat==1 else 0
	if bonus:g.combat_note(g.units[index].name+" • Parapet half cover • +2 DEX save.","roll")
	return bonus
static func breached(g):
	if not active(g):return false
	var s:Dictionary=preload("res://campaigns/stormking/bryn_gate.gd").state(g)
	return not s.is_empty() and bool(s.get("breached",false))
static func defensive(g,index):
	if not active(g):return false
	var u:Dictionary=g.units[index]
	if not u.hero or not u.has("guest_key") or u.has("compulsion") or u.has("spell_fear"):return false
	# Rampart watchmen always hold the walls. Named leaders hold defended
	# ground only until the gate falls - then they charge out to melee.
	if u.get("rampart_watch",false):return true
	return not breached(g)
static func defended_cell(g,index,p):
	if not defensive(g,index):return true
	if g.units[index].get("rampart_watch",false):
		return g.footprint_cells(index,p).all(func(c):return height(g,c)>=10)
	return g.footprint_cells(index,p).all(func(c):return c.y<=8 or height(g,c)>=10)
static func station(g):
	if not active(g):return
	# Watchmen hold the towers: two archers per side (watch_1/watch_2 west,
	# watch_3/watch_4 east after muster). The named leaders wait in the
	# courtyard and charge out when the gate breaches (see defended_cell).
	var positions={"bryn_shander_watch_1":Vector2i(13,13),"bryn_shander_watch_2":Vector2i(11,10),"bryn_shander_watch_3":Vector2i(27,13),"bryn_shander_watch_4":Vector2i(29,10),"bryn_shander_watch_5":Vector2i(16,5),"bryn_shander_watch_6":Vector2i(24,5),"augrek":Vector2i(19,3),"markham":Vector2i(21,3),"baric":Vector2i(19,6),"beldora":Vector2i(21,6),"sirac":Vector2i(20,7),"duvessa":Vector2i(20,2)}
	for i in g.units.size():
		var u=g.units[i];var key=u.get("guest_key","")
		if not positions.has(key) or u.get("dead",false) or u.hp<=0:continue
		var at=positions[key]
		if g.footprint_clear(i,at,false):
			u.pos=at
			if key in ["bryn_shander_watch_1","bryn_shander_watch_2","bryn_shander_watch_3","bryn_shander_watch_4"]:
				u.rampart_watch=true
				u.rampart_defender=true
static func describe(g,p):
	if not active(g):return ""
	if p.x>=18 and p.x<=22 and p.y>=9 and p.y<=10:
		return " | "+preload("res://campaigns/stormking/bryn_gate.gd").status(g)
	if stairs(g,p):return " | STAIRS • %d FT HIGH • courtyard ↔ rampart"%height(g,p)
	if height(g,p)>0:return " | RAMPART +%d FT • exterior half cover +2 AC/DEX • use courtyard stairs"%height(g,p)
	return ""
static func draw(view,start,s):
	if not view.landscape.get("bryn_ramparts",false):return
	var raised=view.landscape.get("elevation",{})
	var steps=view.landscape.get("siege_stairs",{})
	for p in raised:
		var r=Rect2(start+Vector2(p)*s,Vector2.ONE*s)
		view.draw_rect(r,Color("#8a9291") if (p.x+p.y)%2 else Color("#959c99"))
		view.draw_line(r.position+Vector2(0,s*.48),r.position+Vector2(s,s*.48),Color("#69716e"),maxf(.6,s*.035))
		view.draw_line(r.position+Vector2(s*.52,0),r.position+Vector2(s*.52,s*.48),Color("#69716e"),maxf(.6,s*.035))
		view.draw_rect(r,Color("#596462"),false,maxf(.6,s*.025))
		if steps.has(p):
			for n in 4:
				var y=r.position.y+s*n/4.0
				view.draw_line(Vector2(r.position.x,y),Vector2(r.end.x,y),Color("#d0c9af"),maxf(1,s*.055))
			continue
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if raised.has(p+d) or steps.has(p+d):continue
			var mid=r.get_center()+Vector2(d)*s*.5;var arm=Vector2(d).orthogonal()*s*.5
			view.draw_line(mid-arm,mid+arm,Color("#2b3435"),maxf(2,s*.2))
			view.draw_line(mid-arm,mid+arm,Color("#b2b5a6"),maxf(1,s*.10))
			for q in [-.32,.32]:
				view.draw_rect(Rect2(mid+arm*q-Vector2.ONE*s*.12,Vector2.ONE*s*.24),Color("#c7c5b7"))
	for p in steps:
		if raised.has(p):continue
		var r=Rect2(start+Vector2(p)*s,Vector2.ONE*s)
		view.draw_rect(r,Color("#798584"))
		for n in 4:view.draw_line(r.position+Vector2(0,s*n/4.0),r.position+Vector2(s,s*n/4.0),Color("#c6c3ae"),maxf(1,s*.05))
	var gate=preload("res://campaigns/stormking/bryn_gate.gd").state(view.battle) if view.battle else {}
	var shake:Vector2=view.gate_shake_offset() if view.has_method("gate_shake_offset") else Vector2.ZERO
	var rect=Rect2(start+Vector2(18,9)*s+shake,Vector2(5,2)*s)
	if gate and not gate.get("breached",false):
		view.draw_rect(rect,Color("#694834"))
		for n in 15:
			var x=rect.position.x+rect.size.x*n/15.0
			view.draw_line(Vector2(x,rect.position.y),Vector2(x,rect.end.y),Color("#af8354"),maxf(.8,s*.04))
		for frac in [.2,.8]:view.draw_line(rect.position+Vector2(0,s*2*frac),rect.position+Vector2(s*5,s*2*frac),Color("#313b3d"),maxf(2,s*.17))
		view.draw_line(rect.get_center()-Vector2(0,s),rect.get_center()+Vector2(0,s),Color("#252c2d"),maxf(2,s*.1))
		# HP plate is drawn LAST in draw_gate_hp() (arena calls it after units)
		# so it stays visible in the middle of the gate even with soldiers against it.
	# Breach crumble: for ~0.9s the gate shears apart in chunks and drops,
	# dust bursting outward, before only the open road remains.
	var bp:float=view.gate_breach_progress() if view.has_method("gate_breach_progress") else 1.0
	if bp<1.0 and gate.get("breached",false):
		var rng:=RandomNumberGenerator.new();rng.seed=4242
		for j in 22:
			var fx0:float=rng.randf_range(0.0,5.0);var fy0:float=rng.randf_range(0.0,2.0)
			var drop:float=bp*bp*1.6+rng.randf_range(0.0,0.4)*bp
			var sway:float=sin(bp*20.0+float(j)*1.7)*0.06*(1.0-bp)
			var alpha:float=clampf(1.15-bp*1.3,0.0,1.0)
			var chunk:=Rect2(rect.position+Vector2((fx0+sway)*s,(fy0+drop)*s),Vector2(s*rng.randf_range(.5,1.1),s*rng.randf_range(.25,.5)))
			var col:=Color("#694834");col.a=alpha
			view.draw_rect(chunk,col)
			var edge:=Color("#af8354");edge.a=alpha*.8
			view.draw_line(chunk.position+Vector2(0,chunk.size.y*.5),chunk.position+Vector2(chunk.size.x,chunk.size.y*.5),edge,maxf(1.0,s*.05))
		for j in 26:
			var ang:float=rng.randf_range(0.0,TAU);var spd:float=rng.randf_range(.4,2.2)*(0.4+bp)
			var dp:Vector2=rect.get_center()+Vector2(cos(ang),sin(ang)*.6)*s*spd*bp+Vector2(0,s*bp*1.2)
			var da:float=clampf(.55*(1.0-bp),0.0,.55)
			var dc:=Color("#cbb99a");dc.a=da
			view.draw_circle(dp,s*rng.randf_range(.06,.16)*(0.5+bp),dc)
		if bp<0.25:
			var flash:=Color("#ffe9b0");flash.a=0.35*(1.0-bp*4.0)
			view.draw_rect(rect.grow(s*.15),flash,false,maxf(2.0,s*.08))
	var font=ThemeDB.fallback_font;var fs=maxi(9,int(s*.55))
	for pos in [Vector2(4,5),Vector2(33,5)]:
		view.draw_string(font,start+pos*s,"STAIRS ↓",HORIZONTAL_ALIGNMENT_LEFT,-1,fs,Color("#fff1b7"))
static func draw_gate_hp(view,start,s):
	# Topmost gate HP: centred on the gate, drawn after every unit so bodies
	# pressed against the gate can never cover it.
	if not view.landscape.get("bryn_ramparts",false):return
	var gate=preload("res://campaigns/stormking/bryn_gate.gd").state(view.battle) if view.battle else {}
	if gate.is_empty():return
	var shake:Vector2=view.gate_shake_offset() if view.has_method("gate_shake_offset") else Vector2.ZERO
	var rect=Rect2(start+Vector2(18,9)*s+shake,Vector2(5,2)*s)
	var centre:Vector2=rect.get_center()
	var frac:float=clampf(float(gate.hp)/maxf(1.0,float(gate.max_hp)),0.0,1.0)
	var bar_w:float=3.4*s
	var bar_h:float=maxf(6.0,s*.20)
	var bar=Rect2(centre+Vector2(-bar_w/2,-bar_h/2),Vector2(bar_w,bar_h))
	if gate.get("breached",false):
		view.draw_rect(bar,Color('#182229'))
		view.draw_rect(bar,Color('#e5b26b'),false,maxf(1.5,s*.045))
		var bl:="GATE BREACHED"
		var bs:int=maxi(10,int(s*.34))
		var bw:float=ThemeDB.fallback_font.get_string_size(bl,HORIZONTAL_ALIGNMENT_LEFT,-1,bs).x
		view.draw_string(ThemeDB.fallback_font,centre+Vector2(-bw/2,bs*.35),bl,HORIZONTAL_ALIGNMENT_LEFT,-1,bs,Color('#ffd9a0'))
		return
	view.draw_rect(bar.grow(2.0),Color('#000000b8'))
	view.draw_rect(bar,Color('#242b2b'))
	view.draw_rect(Rect2(bar.position,Vector2(bar.size.x*frac,bar.size.y)),Color('#91c77b') if frac>.3 else Color('#e26d5a'))
	view.draw_rect(bar,Color('#e5b26b'),false,maxf(1.5,s*.05))
	var hp_label:="%d/%d"%[int(gate.hp),int(gate.max_hp)]
	var hp_size:int=maxi(11,int(s*.52))
	var hp_width:float=ThemeDB.fallback_font.get_string_size(hp_label,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size).x
	var hp_pos:Vector2=centre+Vector2(-hp_width/2,hp_size*.35)
	view.draw_rect(Rect2(hp_pos+Vector2(-4,-hp_size),Vector2(hp_width+8,hp_size+4)),Color('#182229'))
	view.draw_string(ThemeDB.fallback_font,hp_pos,hp_label,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size,Color.WHITE)

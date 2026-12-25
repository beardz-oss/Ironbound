extends RefCounted

const WALL="Wall of Fire"
const CLOUD="Cloudkill"
const GLOBE="Globe of Invulnerability"
const STORM="Call Lightning"
const GREASE="Grease"
const NAMES=[WALL,CLOUD,GLOBE,STORM,GREASE]

static func inside(g,p):
	return Rect2i(Vector2i.ZERO,g.map_size).has_point(p)

static func floor_cell(g,p):
	return inside(g,p) and g.terrain.get(p,"") not in ["wall","arcane","river","pit","chasm"]

static func active(g):
	var fields=[]
	for t in g.units:
		fields.append_array(t.get("slicks",[]))
		var f=t.get("focus",{})
		if f.has("terrain_ready"):fields.append(f)
	return fields

static func covers(g,f,j,p=null):
	if p==null:p=g.units[j].pos
	return g.Zones.overlaps(g,j,p,f.cells)

static func slippery(g,i,p):
	if g.units[i].get("flying",false):return false
	for t in g.units:
		for f in t.get("slicks",[]):
			if covers(g,f,i,p):return true
	return false

static func dangerous(g,i,p,stop=false):
	for f in active(g):
		if f.spell==STORM or f.spell==GLOBE:continue
		if f.spell==GREASE and g.units[i].get("flying",false):continue
		if f.spell==WALL and stop and g.Zones.overlaps(g,i,p,f.hot):return true
		if covers(g,f,i,p):return true
	return false

static func obscured(g,p):
	for t in g.units:
		var f=t.get("focus",{})
		if f.get("spell","") in [WALL,CLOUD] and p in f.cells:return true
	return false

# Measure from the casting position. The Globe never follows its caster.
static func blocked(g,source,rank,p,report=false):
	if rank>5:return false
	for t in g.units:
		var f=t.get("focus",{})
		if f.get("spell","")!=GLOBE or source in f.cells or p not in f.cells:continue
		if report:g.combat_note("Globe of Invulnerability blocks the level %d spell."%rank,"status")
		return true
	return false

static func filter_cells(g,origin,level,cells):
	if level>5:return cells
	for t in g.units:
		var f=t.get("focus",{})
		if f.get("spell","")==GLOBE and origin not in f.cells:cells=cells.filter(func(p):return p not in f.cells)
	return cells

static func line(g,start,end):
	var d=end-start
	var count=maxi(absi(d.x),absi(d.y))
	var out:Array[Vector2i]=[]
	if count>11:return out
	for k in range(count+1):
		var p=Vector2i(Vector2(start).lerp(Vector2(end),k/float(maxi(1,count))).round())
		if not floor_cell(g,p):
			out.clear()
			return out
		out.append(p)
	return out

# A diameter of 20 feet occupies four squares. Anchor on the southeast of
# the four central tiles, like the other even-sized spell templates.
static func ring(g,p):
	var out:Array[Vector2i]=[]
	for dx in range(-2,2):
		for dy in range(-2,2):
			var q=p+Vector2i(dx,dy)
			if dx in [-1,0] and dy in [-1,0]:continue
			if not floor_cell(g,q):
				out.clear()
				return out
			out.append(q)
	return out

static func wall_cells(g,p,mode):
	if mode!=0:return ring(g,p)
	if not g.wall_points:return line(g,p,p)
	return line(g,g.wall_points[0],g.wall_points[1] if g.wall_points.size()>1 else p)

static func hot_side(g,wall,p,mode):
	var hot:Array[Vector2i]=[]
	if not wall:return hot
	var mid=Vector2(p)-Vector2.ONE*.5
	var axis=Vector2(wall[-1]-wall[0])
	var side=signf(axis.cross(Vector2(p-wall[0])))
	if wall.size()==1:
		axis=Vector2(p-wall[0]).normalized().orthogonal()
		side=signf(axis.cross(Vector2(p-wall[0])))
	for q in wall:
		for x in range(-2,3):
			for y in range(-2,3):
				var r=q+Vector2i(x,y)
				if r in wall or r in hot or not inside(g,r) or g.terrain.get(r,"") in ["wall","arcane"] or not g.visible_between(q,r):continue
				if mode:
					var inner=(Vector2(r)-mid).length()<1
					if inner!=(mode==1):continue
				elif side==0 or signf(axis.cross(Vector2(r-wall[0])))!=side:continue
				hot.append(r)
	return hot

static func valid_wall(g,i,p,mode):
	if g.wall_points.size()>=2 and mode==0:
		var a=g.wall_points[0]
		var b=g.wall_points[1]
		return p not in line(g,a,b) and (a==b or Vector2(b-a).cross(Vector2(p-a))!=0)
	var cells=wall_cells(g,p,mode)
	var h=g.units[i]
	return cells.size()>0 and cells.all(func(q):return g.distance_ft(h.pos,q)<=120 and g.visible_between(h.pos,q))

static func locate(g,i,n,p,l,plan):
	var h=g.units[i]
	var mode=plan.mode
	if n==WALL:
		if not mode and g.wall_points.size()<2:
			g.wall_points.append(p)
			g.combat_note("Wall of Fire • Now choose the last tile, up to 12 squares including the first." if g.wall_points.size()==1 else "Wall of Fire • Hover on the side to heat. Click to cast.","status")
			g.refresh_combat()
			return false
		plan.cells=wall_cells(g,p,mode)
		plan.hot=hot_side(g,plan.cells,p,mode)
		plan.aim=plan.cells[0]
	elif n==GREASE:plan.cells=g.Zones.cells(g,p,1,true).filter(func(q):return floor_cell(g,q))
	elif n==GLOBE:plan.cells=g.Zones.cells(g,h.pos,2)
	elif n==CLOUD:plan.cells=g.Zones.cells(g,p,4)
	elif n==STORM:plan.cells=g.Zones.cells(g,p,1)
	if n!=GLOBE:plan.cells=filter_cells(g,h.pos,l,plan.cells)
	if plan.has("hot"):plan.hot=filter_cells(g,h.pos,l,plan.hot)
	return true

static func wind(g,i):
	if g.landscape.get("weather","") not in ["strong wind","strong_wind","gale"] and not (g.adventure_battle and g.encounter_rules().get("strong_wind",false)):return false
	g.combat_note("Strong wind disperses Cloudkill.","status")
	g.Focus.end(g,i)
	return true

static func place(g,i,n,p,l,dc,plan,epoch):
	var h=g.units[i]
	var f={"spell":n,"expires":g.round_no+10,"level":l} if n==GREASE else h.focus
	f.dc=dc
	f.owner=i
	f.origin=h.pos
	f.anchor=p
	f.cells=plan.cells
	f.stamps={}
	f.careful=plan.get("careful",[])
	f.cast_turn=g.turn_stamp
	f.heightened=plan.get("heightened",-1)
	f.empowered=plan.get("empowered",false)
	if n==WALL:
		f.hot=plan.hot
		g.wall_points.clear()
	if n==GREASE:
		if not h.has("slicks"):h.slicks=[]
		h.slicks.append(f)
	if n==CLOUD:
		if wind(g,i):return
		f.direction=(p-h.pos).sign()
		if f.direction==Vector2i.ZERO:f.direction=Vector2i.UP
	if n==STORM:
		f.anchor=h.pos
		f.bonus=int(g.arena.outdoors and (g.landscape.get("weather","") in ["storm","thunderstorm"] or (g.adventure_battle and g.encounter_rules().get("storm",false))))
		f.cells=g.Zones.cells(g,h.pos,12)
		f.last_use=g.turn_stamp
	f.terrain_ready=true
	g.arena.queue_redraw()
	if n==GLOBE:return
	f.wild_save=h.erase("chaos_save")
	f.wild_max=n!=GREASE and h.erase("chaos_max")
	if n==STORM:
		await lightning(g,f,p,epoch)
		return
	var amount=await show_roll(g,f,p,epoch,true) if n in [WALL,CLOUD] else 0
	if epoch!=g.generation:return
	for j in g.units.size():
		if not covers(g,f,j):continue
		await contact(g,f,j,"cast",epoch,amount)
		if epoch!=g.generation or (n!=GREASE and h.get("focus",{}).get("spell","")!=n):return

static func show_roll(g,f,p,epoch,shared=false):
	var pool=[]
	var maximum=f.get("wild_max",false)
	var total=roll(g,f,pool)
	await g.Damage.play(g,epoch,f.spell,p,pool,total,false,{"shared":shared,"maxed":maximum,"quick":not shared})
	return total

static func roll(g,f,pool=null):
	var count=f.level
	if f.spell==WALL:count+=1
	if f.spell==STORM:count+=f.bonus
	var sides=10 if f.spell==STORM else 8
	var amount=0
	var retries=maxi(1,g.mod(g.units[f.owner].stats[5])) if f.get("empowered",false) else 0
	for k in count:
		var d=sides if f.get("wild_max",false) else g.rng.randi_range(1,sides)
		if d<=sides/2 and retries>0:
			d=g.rng.randi_range(1,sides)
			retries-=1
		g.Damage.record(pool,sides,d)
		amount+=d
	f.empowered=false
	f.wild_max=false
	if not f.get("bonus_used",false):
		var caster=g.units[f.owner]
		if f.spell==WALL:
			if caster.get("subclass","")=="Evoker" and caster.level>=10:amount+=g.mod(caster.stats[3])
			if caster.get("subclass","")=="Draconic Sorcery" and caster.level>=6 and caster.get("affinity","fire")=="fire":amount+=g.mod(caster.stats[5])
		f.bonus_used=true
	amount=g.Magic.Origin.damage_penalty(g,g.units[f.owner],amount)
	if pool==null:g.combat_note("%s • %dd%d = %d"%[f.spell,count,sides,amount],"damage")
	return amount

static func lightning(g,f,p,epoch):
	var layer=g.Aoe.scope(g)
	await _lightning(g,f,p,epoch)
	g.Aoe.close(layer)

static func _lightning(g,f,p,epoch):
	var cells=filter_cells(g,f.origin,f.level,g.Zones.cells(g,p,1))
	g.play_sound("spell")
	await g.spell_effect("Call Lightning",g.units[f.owner].pos,p,cells,epoch,true,{"player":true,"safe":f.careful if f.cast_turn==g.turn_stamp else []})
	if epoch!=g.generation:return
	var dmg=await show_roll(g,f,p,epoch,true)
	if epoch!=g.generation:return
	for j in g.units.size():
		if not g.Zones.overlaps(g,j,g.units[j].pos,cells):continue
		await contact(g,f,j,"bolt",epoch,dmg)
		if epoch!=g.generation or g.Focus.name_of(g,f.owner)!=STORM:return

static func contact(g,f,j,phase,epoch,amount=0):
	var t=g.units[j]
	var n=f.spell
	if not g.present(j) or t.has("swallowed_by") or t.hp<=0:return
	if n==GREASE and (t.get("flying",false) or "prone" in g.Charms.g_tags(t)):return
	if n==CLOUD or (n==WALL and phase=="entry"):
		if f.stamps.get(j,-1)==g.turn_stamp:return
		f.stamps[j]=g.turn_stamp
	var save_required=n!=WALL or phase=="cast"
	var stat=2 if n==CLOUD else 1
	var auto_save=(j in f.careful and f.cast_turn==g.turn_stamp) or (t.hero and n==WALL and g.Magic.safe_allies(g.units[f.owner],n) and phase=="cast")
	var unstable=f.get("wild_save",false) and phase in ["cast","bolt"] and f.cast_turn==g.turn_stamp
	var saved=save_required and (auto_save or await g.Charms.visible_save(g,j,stat,f.dc,n,epoch,false,j==f.heightened or unstable))
	if epoch!=g.generation:return
	if n==GREASE:
		if not saved:
			t.prone=true
			g.combat_note(t.name+" slips on Grease and falls prone.","status")
			await g.flash(t.pos,"ability","SLIPPED • PRONE",epoch,.48)
		return
	var dmg=amount if amount else await show_roll(g,f,t.pos,epoch)
	if epoch!=g.generation:return
	var element={WALL:"fire",STORM:"lightning",CLOUD:"poison"}[n]
	var evasion=stat==1 and save_required and g.class_index(j) in [3,8] and t.level>=7 and not t.get("incapacitated",false)
	if auto_save or (saved and evasion):dmg=0
	elif saved or evasion:dmg=floori(dmg*.5)
	if dmg>0:
		await g.wizard_damage(j,g.element_damage(t,element,dmg),false,epoch,true,n,f.owner,false)
		if epoch==g.generation:g.Kit.kill(g,g.units[f.owner],t)

static func step(g,j,before,epoch):
	var t=g.units[j]
	for f in active(g):
		if f.spell not in [GREASE,CLOUD,WALL] or not covers(g,f,j) or covers(g,f,j,before):continue
		await contact(g,f,j,"entry",epoch)
		if epoch!=g.generation or t.hp<=0:return

static func end_turn(g,j,epoch):
	var t=g.units[j]
	var fields=active(g)
	fields.sort_custom(func(a,b):return a.level>b.level)
	var applied=[]
	for f in fields:
		if f.spell not in [GREASE,CLOUD,WALL] or f.spell in applied:continue
		if covers(g,f,j) or (f.spell==WALL and g.Zones.overlaps(g,j,t.pos,f.hot)):
			applied.append(f.spell)
			await contact(g,f,j,"end",epoch)
			if epoch!=g.generation or t.hp<=0:return

static func drift(g,i,epoch):
	var h=g.units[i]
	var f=h.get("focus",{})
	if f.get("spell","")!=CLOUD or not f.has("terrain_ready"):return
	if wind(g,i):return
	var delta=(f.anchor-h.pos).sign()
	if delta!=Vector2i.ZERO:f.direction=delta
	for tick in 2:
		var prior=f.cells
		f.anchor+=f.direction
		f.cells=filter_cells(g,f.origin,f.level,g.Zones.cells(g,f.anchor,4))
		g.arena.queue_redraw()
		for j in g.units.size():
			if covers(g,f,j) and not g.Zones.overlaps(g,j,g.units[j].pos,prior):
				await contact(g,f,j,"entry",epoch)
				if epoch!=g.generation or g.Focus.name_of(g,i)!=CLOUD:return
	g.combat_note("Cloudkill drifts 10 ft away from "+h.name+".","status")
	if f.cells.is_empty():g.Focus.end(g,i)


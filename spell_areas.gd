extends RefCounted

# Areas overlay the board. Neither a spirit nor a thorn occupies a square.
const AURA="Spirit Guardians"
const SPIKES="Spike Growth"

static func cells(g,p,radius,cube=false)->Array[Vector2i]:
	var out:Array[Vector2i]=[]
	var limit=radius if cube else radius+1
	for x in range(-radius,limit):
		for y in range(-radius,limit):
			var q=p+Vector2i(x,y)
			if not Rect2i(Vector2i.ZERO,g.map_size).has_point(q):continue
			if not cube and x*x+y*y>radius*radius:continue
			if g.terrain.get(q,"") not in ["wall","arcane"] and g.visible_between(p,q):out.append(q)
	return out

static func overlaps(g,j,p,list):
	if g.units[j].get("footprint",1)==1:return p in list
	for q in g.footprint_cells(j,p):
		if q in list:return true
	return false

static func known_thorns(g,j,p,known_only=true):
	if g.units[j].get("flying",false):return false
	for a in g.units:
		var f=a.get("focus",{})
		if f.get("spell","")!=SPIKES:continue
		if known_only and j not in f.get("aware",[]):continue
		if overlaps(g,j,p,f.cells):return true
	return false

static func slowed(g,j,p):
	for a in g.units:
		var f=a.get("focus",{})
		if f.get("spell","")!=AURA or a.get("astral",false) or j in f.get("safe",[]):continue
		if overlaps(g,j,p,f.cells):return true
	return false

static func base_speed(t):
	return maxi(0,int(t.get("aura_base",t.get("turn_speed",t.get("fly_speed",t.speed) if t.get("flying",false) else t.speed))))

static func speed_at(g,j,p,base):
	return floori(base*.5) if slowed(g,j,p) else base

static func update_speed(g,j):
	var t=g.units[j]
	if not t.has("turn_speed") or t.hp<=0 or t.get("lethargy",false):return
	var speed=base_speed(t)
	var value=speed_at(g,j,t.pos,speed)
	if value==t.turn_speed and not t.has("aura_base"):return
	var diff=value-t.turn_speed
	if value<speed:t.aura_base=speed
	else:t.erase("aura_base")
	t.turn_speed=value
	if not (t.get("restrained",false) or t.get("adhered",false) or t.has("gripped_by") or g.ControlMagic.locked(t)):
		t.remaining=maxi(0,t.remaining+diff*(1+t.get("dash_count",0)))

static func start(g,i,p,rank,dc,exempt,element,epoch):
	var f=g.units[i].focus
	f.rank=rank
	f.dc=dc
	if f.spell==SPIKES:
		f.cells=g.Hazards.filter_cells(g,g.units[i].pos,rank,cells(g,p,4))
		f.aware=[i]
		for j in g.units.size():
			var t=g.units[j]
			if not g.present(j) or j==i or g.Charms.blind(t) or g.ControlMagic.state(t)=="Unconscious":continue
			if f.cells.any(func(q):return g.visible_between(t.pos,q) and not g.fog_between(t.pos,q)):f.aware.append(j)
		g.combat_note("Spike Growth • difficult terrain • 2d4 piercing for every 5 ft traveled.","status")
	else:
		f.safe=exempt.duplicate()
		if i not in f.safe:f.safe.append(i)
		f.element=element
		f.fey=element=="radiant" and g.units[i].get("spell_mode",0)==1
		f.cells=g.Hazards.filter_cells(g,g.units[i].pos,rank,cells(g,g.units[i].pos,3))
		f.stamps={}
		g.combat_note("Spirit Guardians • 15 ft • "+element+" • movement through the aura is possible.","status")
		g.arena.queue_redraw()
		for j in g.units.size():
			if epoch!=g.generation or not g.units[i].has("focus"):return
			if j not in f.safe and overlaps(g,j,g.units[j].pos,f.cells):
				update_speed(g,j)
				await pulse(g,j,epoch)

static func pulse(g,j,epoch):
	var t=g.units[j]
	if not g.present(j) or t.has("swallowed_by") or t.hp<=0:return
	var owner=-1
	# Identical overlapping spells do not stack. Use the strongest one.
	for i in g.units.size():
		var a=g.units[i]
		var f=a.get("focus",{})
		if f.get("spell","")!=AURA or not g.present(i) or j in f.get("safe",[]):continue
		if not overlaps(g,j,t.pos,f.cells):continue
		if f.stamps.get(j,-1)==g.turn_stamp:return
		if owner<0 or f.rank>g.units[owner].focus.rank:owner=i
	if owner<0:return
	var f=g.units[owner].focus
	f.stamps[j]=g.turn_stamp
	var saved=await g.ControlMagic.visible_save(g,j,f.dc,AURA,epoch)
	if epoch!=g.generation:return
	var pool=[]
	var dmg=g.Magic.dice(g,f.rank,8,pool)
	await g.Damage.play(g,epoch,AURA,t.pos,pool,dmg,false,{"quick":true})
	if epoch!=g.generation:return
	if saved:dmg=floori(dmg*.5)
	g.combat_note("%s • %dd8 %s%s • %d"%( [AURA,f.rank,f.element," halved" if saved else "",dmg]),"damage")
	await g.wizard_damage(j,g.element_damage(t,f.element,dmg),false,epoch,true,AURA,owner,f.element=="radiant")
	if epoch==g.generation:g.Kit.kill(g,g.units[owner],t)

static func moved(g,j,before,epoch,walk=true):
	var t=g.units[j]
	if before==t.pos:return
	await g.Hazards.step(g,j,before,epoch)
	if g.generation!=epoch or t.hp<=0:return
	var owner=-1
	var entered=false
	for i in g.units.size():
		var f=g.units[i].get("focus",{})
		match f.get("spell",""):
			SPIKES:
				if walk and not t.get("flying",false) and overlaps(g,j,t.pos,f.cells):
					if owner<0 or f.rank>g.units[owner].focus.rank:owner=i
			AURA:
				if i==j:
					var old=f.cells
					f.cells=g.Hazards.filter_cells(g,f.get("cast_origin",t.pos),f.rank,cells(g,t.pos,3))
					for k in g.units.size():
						var other=g.units[k]
						if k in f.safe or not g.present(k):continue
						update_speed(g,k)
						if overlaps(g,k,other.pos,f.cells) and not overlaps(g,k,other.pos,old):
							await pulse(g,k,epoch)
							if epoch!=g.generation or not t.has("focus"):return
				elif j not in f.safe and overlaps(g,j,t.pos,f.cells) and not overlaps(g,j,before,f.cells):
					entered=true
	if owner>=0:
		var f=g.units[owner].focus
		var pool=[]
		var dmg=g.Magic.dice(g,2,4,pool)
		await g.Damage.play(g,epoch,SPIKES,t.pos,pool,dmg,false,{"quick":true})
		if epoch!=g.generation:return
		g.combat_note("%s • Spike Growth • 5 ft • 2d4 piercing = %d"%[t.name,dmg],"damage")
		await g.wizard_damage(j,g.element_damage(t,"piercing",dmg),false,epoch,true,SPIKES,owner,false)
		if epoch!=g.generation:return
		g.Kit.kill(g,g.units[owner],t)
		if t.hp<=0:return
	update_speed(g,j)
	if entered:await pulse(g,j,epoch)

static func unknown(g,j):
	var t=g.units[j]
	var list=[]
	for a in g.units:
		var f=a.get("focus",{})
		if f.get("spell","")==SPIKES and f.has("aware") and j not in f.aware and f.cells.any(func(q):return g.visible_between(t.pos,q) and not g.fog_between(t.pos,q)):list.append(f)
	return list

static func investigate(g,j):
	var fields=unknown(g,j)
	if not fields:return false
	var t=g.units[j]
	if not g.Focus.spend(t,false):return false
	var die=g.ControlMagic.check(g,j,4)
	var bonus=g.Stealth.modifier(g,t,"Perception")
	if t.hero:bonus=maxi(bonus,g.skill_modifier(t,"Survival"))
	for f in fields:
		if die+bonus>=f.dc:f.aware.append(j)
		g.combat_note("%s • Search • WIS %d %+d vs DC %d • %s"%[t.name,die,bonus,f.dc,"Spikes detected" if j in f.aware else "Nothing found"],"roll")
	return true

static func search(g):
	if g.busy or g.finished or g.modal_pending:return
	var j=g.order[g.turn]
	if investigate(g,j):
		g.spell_choice=""
		g.targeting=false
		g.refresh_combat()

static func hint(g,cell):
	var lines=g.SpellArt.hints(g,cell)
	for h in g.units:
		var f=h.get("focus",{})
		if cell not in f.get("cells",[]):continue
		if f.spell==SPIKES and (g.order[g.turn] in f.aware or h.hero):lines.append("Spike Growth • difficult ground • 2d4 piercing / 5 ft")
		if f.spell==AURA:lines.append("Spirit Guardians • passable • half speed • %dd8 %s • WIS DC %d"%[f.rank,f.element,f.dc])
	return "   ".join(lines)

static func draw(v,start,s):
	var time=Time.get_ticks_msec()*.001
	for i in v.units.size():
		var h=v.units[i]
		var f=h.get("focus",{})
		if h.get("astral",false) or not f.has("rank"):continue
		if f.get("spell","")==SPIKES:
			if not h.hero and v.current not in f.get("aware",[]):continue
			for q in f.cells:
				var corner=start+Vector2(q)*s
				v.draw_rect(Rect2(corner,Vector2.ONE*s),Color(.44,.31,.10,.37))
				for k in 3:
					var c=corner+s*Vector2(.22+.26*k,.59+.14*sin(q.x*2+q.y+k*3.8))
					var skew=Vector2(.12*sin(k+q.y),-.32)*s
					v.draw_colored_polygon(PackedVector2Array([c+Vector2(-.095,.065)*s,c+skew,c+Vector2(.075,.03)*s]),Color("#593824"))
					v.draw_line(c+Vector2(.06,.03)*s,c+skew,Color("#efd795"),maxf(1,s*.025),true)
		if f.get("spell","")!=AURA:continue
		var center=start+(v.moving_center if v.walker==i else Vector2(h.pos)+Vector2.ONE*.5)*s
		var gold=Color("#ffe599") if f.element=="radiant" else Color("#d6a2ff")
		var glow=Color("#77e6e7") if f.element=="radiant" else Color("#cf6a96")
		if f.get("fey",false):
			gold=Color("#c7ffa2")
			glow=Color("#7cfadc")
		for q in f.cells:
			var top=start+Vector2(q)*s
			v.draw_rect(Rect2(top,Vector2.ONE*s),Color(glow,.12+.03*sin(time*2.4+q.distance_to(h.pos))))
			for dir in [Vector2i.RIGHT,Vector2i.LEFT,Vector2i.UP,Vector2i.DOWN]:
				if q+dir in f.cells:continue
				var a=top+(.5*Vector2.ONE+.48*Vector2(dir))*s
				var side=Vector2(dir).orthogonal()*.46*s
				v.draw_line(a-side,a+side,Color(gold,.64),maxf(1,s*.033),true)
		for band in 3:
			var r=s*(2.84+.08*band+.05*sin(time*2))
			v.draw_arc(center,r,0,TAU,96,Color(gold,.25 if band==1 else .1),maxf(1,s*.026),true)
		for k in 6:
			var angle=time*.49+k*TAU/6.0
			var dir=Vector2.from_angle(angle)
			var c=center+dir*s*(2.37+.105*sin(3*time+k))
			var q=Vector2i(((c-start)/s).floor())
			if q not in f.cells:continue
			for trail in 7:
				var a=angle-.037*trail
				v.draw_circle(center+Vector2.from_angle(a)*s*(2.37+.105*sin(3*time+k)),s*(.12-.012*trail),Color(glow,.32-.04*trail))
			v.draw_circle(c,s*.27,Color(gold,.11))
			v.draw_circle(c+Vector2(0,-.105)*s,.064*s,gold)
			v.draw_line(c+Vector2.UP*s*.03,c+Vector2.DOWN*.16*s,gold,maxf(1.5,s*.05),true)
			for sign_ in [-1,1]:
				var wing=PackedVector2Array([c+Vector2(0,.09)*s,c+Vector2(.12*sign_,-.02)*s,c+Vector2(.29*sign_,-.13+.07*sin(time*4+k))*s,c+Vector2(.17*sign_,.08)*s])
				if f.element=="necrotic":
					wing=PackedVector2Array([c+Vector2(.015*sign_,.06)*s,c+Vector2(.15*sign_,-.10)*s,c+Vector2(.3*sign_,-.2+.055*sin(time*4+k))*s,c+Vector2(.255*sign_,.09)*s,c+Vector2(.175*sign_,.04)*s,c+Vector2(.14*sign_,.15)*s])
					v.draw_line(c+Vector2(.04*sign_,-.12)*s,c+Vector2(.095*sign_,-.2)*s,gold,maxf(1,s*.026),true)
				elif f.get("fey",false):
					v.draw_circle(c+Vector2(.14*sign_,.115)*s,.081*s,Color(glow,.79))
				else:
					v.draw_line(c+Vector2(.08*sign_,-.218)*s,c+Vector2(0,-.218)*s,Color(gold,.91),maxf(1,s*.025),true)
				v.draw_colored_polygon(wing,Color(gold,.84))

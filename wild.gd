extends RefCounted
# On the road the guild record remains humanoid. In battle only the combat
# copy gets a physical overlay. HP, effects, focus and resources stay live.
const FORMS=preload("res://beast_book.gd").FORMS
const MOON="Circle of the Moon"
const LAND="Circle of the Land"
const FIRST=["Rat","Riding Horse","Spider","Wolf","Black Bear","Ape","Giant Spider","Dire Wolf"]
const PERSIST=["wild_form","wild_seconds","familiar","resurgence_slot","free_land","steps_left","wild_spent"]
const ATTS=["stats","speed","footprint","blindsight","fly_speed","flying","ranged","traits_list"]
const WARD={"Arid":"fire","Temperate":"lightning","Polar":"cold","Tropical":"poison"}

static func druid(h):return h.get("class","")=="Druid" and not h.has("guest_key")
static func trained(h,item):
	item=preload("res://overworld/relics.gd").base(item)
	if not druid(h):return true
	if item=="Chain mail":return false
	if item in ["Longsword","Shortsword","Scimitar","Rapier","Greatsword","Greataxe","Longbow","Gulthias Battleaxe","Shortsword +1","Silvered Shortsword","Chain Shirt"]:
		return h.get("primal","Warden")=="Warden"
	return true
static func moon(h):return druid(h) and h.level>=3 and h.get("subclass","")==MOON
static func land(h):return druid(h) and h.level>=3 and h.get("subclass","")==LAND
static func ward(h):return WARD.get(h.get("land","Arid"),"fire") if land(h) and h.level>=10 else ""
static func active(h):return h.get("wild_form","") in FORMS
static func body(h):return FORMS.get(h.get("wild_form",""),{})
static func has_trait(h,key):return key in body(h).get("traits",[])
static func limit(lv):return 0 if lv<2 else (4 if lv<4 else (6 if lv<8 else 8))
static func max_cr(h):
	if moon(h):return floori(h.level/3.0)
	return 1 if h.level>=8 else (.5 if h.level>=4 else .25)
static func cr(v):return {0.125:"⅛",0.25:"¼",0.5:"½"}.get(v,str(int(v)))
static func eligible(h,n):
	return druid(h) and h.level>=2 and n in FORMS and FORMS[n].cr<=max_cr(h) and (h.level>=8 or not FORMS[n].fly)
static func known(h):
	var out=[]
	if not druid(h):return out
	for n in h.get("forms",[])+FIRST:
		if out.size()>=limit(h.level):break
		if eligible(h,n) and n not in out:out.append(n)
	return out
static func rest(g,h):
	if not druid(h):return
	h.forms=known(h)
	for k in PERSIST:h.erase(k)
	h.steps_left=maxi(1,g.mod(h.stats[4]))
static func steps(g,h):return h.get("steps_left",maxi(1,g.mod(h.stats[4])))
static func clock(h):
	var secs=h.get("wild_seconds",0)
	return "%dh %02dm"%[floori(secs/3600.0),floori(secs/60.0)%60] if secs>=3600 else "%dm %02ds"%[floori(secs/60.0),int(secs)%60]
static func thp(h):return h.level*(3 if moon(h) else 1)
static func ac(g,h,n):
	return maxi(FORMS[n].ac,13+g.mod(h.stats[4]) if moon(h) else 0)
static func width(n):return {"Large":2,"Huge":3}.get(FORMS[n].size,1)
static func stat(h,i):
	if i==0 and active(h):return maxi(1,body(h).stats[0]-int(h.get("str_drain",0)))
	return body(h).stats[i] if i<3 and active(h) else h.stats[i]
static func skill(g,h,key,v):
	if not druid(h):return v
	if key in ["Arcana","Nature"] and h.get("primal","Warden")=="Magician":v+=maxi(1,g.mod(h.stats[4]))
	if active(h):v=maxi(v,body(h).skills.get(key,-99))
	return v
static func allowed(h,n):
	return not active(h) or (moon(h) and n in ["Cure Wounds","Moonbeam","Starry Wisp","Conjure Animals","Fount of Moonlight","Mass Cure Wounds"])
static func resist(h,kind):
	return (kind!="" and kind==ward(h)) or kind in body(h).get("resist",[]) or (kind=="radiant" and h.get("focus",{}).get("spell","")=="Fount of Moonlight")

static func terrain_ok(g,b,c,air):
	var tile=g.terrain.get(c,"")
	if tile in ["","rubble"]:return true
	if tile in ["wall","arcane"]:return false
	if air:return true
	if tile=="river":return b.swim>0 and g.landscape.get("cells",{}).get(c,"water") not in ["chasm","pit"]
	return b.climb>0 and tile in ["tree","barrel","boulder","table","bookcase"]
static func fits(g,i,n,p):
	var w=width(n) if n!="" else 1
	for x in w:
		for y in w:
			var c=p+Vector2i(x,y)
			if not Rect2i(Vector2i.ZERO,g.map_size).has_point(c):return false
			if n=="":
				if g.terrain.get(c,"") not in ["","rubble"]:return false
			elif not terrain_ok(g,FORMS[n],c,false):return false
			if g.occupant(c) not in [-1,i]:return false
	return true
static func anchor(g,i,n,arrival=false):
	var p=g.units[i].pos
	var w=width(n) if n!="" else 1
	var old=g.units[i].get("footprint",1)
	# Growth must overlap the current body. Deployment may adjust formation.
	for r in range(maxi(old,w)+(4 if arrival else 0)):
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				if maxi(absi(x),absi(y))!=r:continue
				if not arrival and (x<=-w or y<=-w or x>=old or y>=old):continue
				var q=p+Vector2i(x,y)
				if fits(g,i,n,q) and g.visible_between(p,q):return q
	return null
static func speed(g,i):
	var h=g.units[i]
	var b=body(h)
	var v=h.speed
	if active(h):
		if h.flying:v=b.fly
		elif h.get("wild_mode","")=="Swim":v=b.swim
		elif h.get("wild_mode","")=="Climb":v=b.climb
	return maxi(0,v+10*int(h.get("longstrider",false))-10*int(h.get("slow_active",false)))*(2 if h.get("haste",false) else 1)
static func stride(g,i):
	var h=g.units[i]
	if not h.has("turn_speed"):return
	var used=h.turn_speed-h.remaining+h.get("stride_debt",0)
	h.turn_speed=speed(g,i)
	h.stride_debt=maxi(0,used-h.turn_speed)
	h.remaining=maxi(0,h.turn_speed-used)
	if h.has("gripped_by") or h.get("restrained",false) or h.get("adhered",false) or h.hp<=0:h.remaining=0
static func overlay(g,i,n,p):
	var h=g.units[i]
	if not h.has("wild_base"):
		h.wild_base={}
		for k in ATTS:
			if h.has(k):h.wild_base[k]=h[k]
	h.pos=p
	h.wild_form=n
	var b=FORMS[n]
	h.stats=b.stats+h.stats.slice(3)
	h.stats[0]=maxi(1,h.stats[0]-h.get("str_drain",0))
	h.speed=b.speed
	h.footprint=width(n)
	h.blindsight=b.blind
	h.fly_speed=b.fly
	h.flying=false
	h.wild_mode="Walk"
	h.ranged=false
	h.beast=true
	h.traits_list=["pack"] if "Pack Tactics" in b.traits else []
	h.wild_attack="Multiattack" if b.multi else b.attacks.keys()[0]
	h.wild_charge=0
	h.erase("wild_direction")
	h.ac=ac(g,h,n)+2*int(h.get("haste",false))
	stride(g,i)
static func deploy(g):
	for i in g.units.size():
		var h=g.units[i]
		if not druid(h):continue
		h.forms=known(h)
		h.erase("beast")
		if not active(h):continue
		var n=h.wild_form
		var p=anchor(g,i,n,true)
		if p==null or h.hp<=0 or not eligible(h,n):
			h.erase("wild_form")
			h.erase("wild_seconds")
			h.no_space=n
			continue
		overlay(g,i,n,p)
static func refresh(g,i):
	var h=g.units[i]
	g.update_equipment_stats(i)
	stride(g,i)
	if is_instance_valid(g.arena) and g.arena.portraits.size()>i:
		g.arena.portraits[i]=g.tokens.portrait(h)
		g.arena.bloom(i)
		g.arena.queue_redraw()
static func leave(g,i,reason,forced=true):
	var h=g.units[i]
	if not active(h):return false
	var p=anchor(g,i,"")
	if p==null and not forced:return false
	if p==null:p=anchor(g,i,"",true)
	var old=h.wild_form
	g.Feral.release(g,i)
	for k in ATTS:
		if h.wild_base.has(k):h[k]=h.wild_base[k]
		else:h.erase(k)
	for k in ["wild_form","wild_seconds","wild_base","wild_mode","wild_attack","wild_charge","wild_direction","beast"]:h.erase(k)
	if p!=null:h.pos=p
	refresh(g,i)
	g.combat_note("%s • %s ends • %s. Back in natural form."%[h.name,old,reason],"status")
	return true
static func change(g,h,n,i=-1):
	if not druid(h) or h.hp<=0 or h.level<2:return false
	if i>=0 and (g.busy or g.finished or g.order[g.turn]!=i or h.bonus_spent or h.get("lethargy",false)):return false
	if n=="":
		if not active(h):return false
		if i>=0:
			if not leave(g,i,"bonus action",false):return false
			h.bonus_spent=true
		else:
			h.erase("wild_form")
			h.erase("wild_seconds")
		return true
	if n not in known(h) or h.power<=0 or h.has("moon_lock"):return false
	if i>=0:
		var p=anchor(g,i,n)
		if p==null:return false
		if active(h):g.Feral.release(g,i)
		overlay(g,i,n,p)
		h.bonus_spent=true
		h.buffer=maxi(h.get("buffer",0),thp(h))
		refresh(g,i)
		g.combat_note("%s • Wild Shape → %s • AC %d • %d temporary HP • bonus action"%[h.name,n,h.ac,h.buffer],"status")
		g.play_sound("heal")
	else:
		h.wild_form=n
		h.field_buffer=maxi(h.get("field_buffer",0),thp(h))
	h.power-=1
	h.wild_seconds=floori(h.level/2.0)*3600
	return true
static func advance(g,minutes):
	for h in g.adventure_members():
		if not active(h):continue
		h.wild_seconds-=int(minutes)*60
		if h.wild_seconds<=0 or h.hp<=0 or h.get("dead",false):
			g.note(h.name+" returns to natural form.")
			h.erase("wild_form")
			h.erase("wild_seconds")
static func settle(h,u):
	if not druid(u):return
	for k in PERSIST:
		if u.has(k):h[k]=u[k]
		else:h.erase(k)
	if u.get("buffer",0)>0:h.field_buffer=u.buffer
static func round_tick(g):
	for i in g.units.size():
		var h=g.units[i]
		if active(h):
			h.wild_seconds-=6
			if h.wild_seconds<=0:leave(g,i,"duration expired")

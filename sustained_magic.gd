extends RefCounted

# Keep ownership on the combatants so the existing battle save includes timers,
# area ownership and in-progress bonus actions, including on a suspended turn.
static func name_of(g,i):
	if i<0 or i>=g.units.size():return ""
	return g.units[i].get("focus",{}).get("spell",g.concentration if i==g.concentration_owner else "")

static func left(g,i):
	if i<0 or i>=g.units.size():return 0
	var duration=100 if name_of(g,i) in ["Fount of Moonlight","Conjure Animals","Spirit Guardians","Spike Growth","Cloudkill","Call Lightning"] else 10
	if name_of(g,i)=="Hex":duration=[0,600,2400,4800,4800,14400,14400][g.units[i].focus.get("level",1)]
	duration=int(g.units[i].get("focus",{}).get("duration",duration))
	return maxi(0,duration+int(g.units[i].get("focus",{}).get("start",g.concentration_round))-g.round_no)

static func warning(g,i,action):
	var old=name_of(g,i)
	var text="%s will end %s’s concentration on %s."%[action,g.units[i].name,old]
	if old=="Haste":
		for t in g.units:
			if t.get("haste_owner",-1)==i:
				text+="\n%s will be unable to move or act through the end of their next turn."%t.name
				if t!=g.units[i] and t.has("focus"):text+=" This also ends "+t.focus.spell+"."
	elif old=="Spiritual Weapon":text+=" The spectral weapon will disappear."
	return text+"\nContinue?"

# Retain the old save fields as a projection, never as the party's one slot.
static func mirror(g,i):
	g.concentration_owner=i
	var f=g.units[i].get("focus",{}) if i>=0 else {}
	g.concentration=f.get("spell","")
	g.concentration_round=f.get("start",0)
	g.mark_target=f.get("mark",-1)

static func begin(g,i,n):
	if g.units[i].has("focus"):end(g,i)
	g.units[i].focus={"spell":n,"start":g.round_no,"cells":[]}
	mirror(g,i)

static func mark(g,i,j):
	g.units[i].focus.mark=j
	g.mark_target=j
	apply(g.units[j],"marked_by",i,i)

static func apply(t,key,value,i):
	if i>=0:
		if not t.has("focus_effects"):t.focus_effects={}
		if not t.focus_effects.has(key):
			t.focus_effects[key]={"base":t.get(key),"sources":{}}
		t.focus_effects[key].sources[i]=value
	elif t.has("focus_effects"):t.focus_effects.erase(key)
	t[key]=value

static func area(g,i,kind,cells):
	if i<0 or not g.units[i].has("focus"):return
	g.units[i].focus.area=kind
	g.units[i].focus.cells=cells.duplicate()

static func end(g,i):
	if i<0 or i>=g.units.size():return
	var h=g.units[i]
	if not h.has("focus"):return
	var f=h.focus
	h.erase("focus")
	g.Charms.clear(g,i,f)
	if f.spell in ["Hideous Laughter","Hold Person","Hold Monster","Sleep","Hypnotic Pattern"]:g.ControlMagic.clear_owner(g,i)
	if f.spell=="Spirit Guardians":
		for j in g.units.size():
			if g.units[j].has("aura_base"):g.Zones.update_speed(g,j)
	if g.concentration_owner==i:
		mirror(g,-1)
		for j in g.units.size():
			if g.units[j].has("focus"):
				mirror(g,j)
				break
	if h.has("spirit") and not h.has("war_spirit_until"):
		h.erase("spirit")
		if g.spell_payment=="spirit" and g.order[g.turn]==i:g.spell_choice=""
	g.combat_note("%s • Concentration ends on %s."%[h.name,f.spell],"status")
	for t in g.units:
		if t.get("moon_lock",-1)==i:t.erase("moon_lock")
		var layers=t.get("focus_effects",{})
		for key in layers.keys():
			var layer=layers[key]
			if not layer.sources.erase(i):continue
			if layer.sources:
				if key=="marked_by":t[key]=layer.sources.values().back()
				continue
			layers.erase(key)
			if layer.base==null:t.erase(key)
			else:t[key]=layer.base
			if key=="longstrider":t.longstrider=g.Durations.left(t,"Longstrider")>0 or t.get("longstrider",false)
			if key=="restrained" and (t.get("burning_web",false) or t.get("entangled_rope",false)):t.restrained=true
		if t.get("haste_owner",-1)==i:
			t.erase("haste_owner")
			t.erase("haste")
			t.haste_action=false
			t.lethargy=true
			t.erase("swings")
			t.erase("breath_extra")
			t.remaining=0
			t.turn_speed=0
			t.actions_left=0
			t.acted=true
			t.bonus_spent=true
			t.other_spent=true
			t.reaction=false
			g.update_equipment_stats(g.units.find(t))
			g.combat_note(t.name+" • Haste fades. Lethargy prevents movement and actions through the next turn.","status")
			if t.has("focus"):end(g,g.units.find(t))
	for p in f.get("cells",[]):
		var kind=f.get("area","")
		if g.units.any(func(o):return o.get("focus",{}).get("area","-")==kind and p in o.focus.cells):continue
		match kind:
			"wall":
				if g.terrain.get(p)=="arcane":g.terrain.erase(p)
			"fog":g.fog.erase(p)
			"snare":g.vines.erase(p)
	if is_instance_valid(g.arena):g.arena.queue_redraw()

static func haste(g,i,j,mid_turn=true):
	var t=g.units[j]
	t.haste_owner=i
	t.haste=true
	g.update_equipment_stats(j)
	if mid_turn and i==j and not t.get("lethargy",false):
		if not t.get("restrained",false) and not t.get("adhered",false):t.remaining+=t.turn_speed
		t.turn_speed*=2
		t.haste_action=true
		t.actions_left+=1
		t.acted=false

static func normal(t):
	return maxi(0,t.actions_left-int(t.get("haste_action",false)))

static func spend(t,allowed):
	if allowed and t.get("haste_action",false):
		t.haste_action=false
	elif normal(t)<=0:return false
	t.actions_left-=1
	t.acted=t.actions_left<=0
	return true

static func save_die(g,i,stat,extra_dis=false,trace=null):
	if stat in [0,1] and g.ControlMagic.helpless(g.units[i]):
		if trace!=null:trace.auto=true
		else:g.combat_note(g.units[i].name+" • Automatic "+("STR" if stat==0 else "DEX")+" save failure.","roll")
		return 0
	var forced=g.NewPaths.portent(g,i)
	if forced>=0:return forced
	var a=g.ExtendedSpecies.save_reroll(g,g.units[i],stat,g.lucky_d20(i))
	var t=g.units[i]
	var context=trace if trace is Dictionary else {}
	var adv=g.SpeciesCore.save_advantage(t,stat,context) or g.ExtendedSpecies.save_advantage(t,stat,context) or t.has("zealous_by") or (t.get("revised","")=="Berserker" and t.hp*2<=t.max_hp) or (stat==1 and t.get("haste",false))
	var dis=(stat==0 and t.get("enfeebled",false)) or extra_dis or (stat==1 and (t.get("dance_charm",false) or t.get("restrained",false)))
	var balanced=g.NewPaths.balance(g,i,adv,dis)
	adv=balanced[0];dis=balanced[1]
	if adv==dis:return a
	var b=g.ExtendedSpecies.save_reroll(g,g.units[i],stat,g.lucky_d20(i))
	if trace!=null:trace.merge({"first":a,"second":b,"mode":1 if adv else -1})
	else:g.combat_note("%s • %s save • %s [%d, %d]"%[t.name,g.ABILITY_NAMES[stat],"advantage" if adv else "disadvantage",a,b],"roll")
	return maxi(a,b) if adv else mini(a,b)

static func restore(g):
	restore_old_focus(g)
	# 3.21 field Haste had no owner or timer. Never turn a staged buff
	# back on after an interrupted cast in a 3.22 save.
	for j in g.units.size():
		var t=g.units[j]
		if not t.get("haste",false) or t.has("haste_owner"):continue
		t.erase("haste")
		t.longstrider=g.Durations.left(t,"Longstrider")>0
		var owner=legacy_owner(g)
		if owner>=0 and g.round_no<=10:
			begin(g,owner,"Haste")
			g.units[owner].focus.start=1
			mirror(g,owner)
			haste(g,owner,j,false)
		if j==g.order[g.turn]:restore_speed(t)

static func legacy_owner(g):
	for i in g.units.size():
		var h=g.units[i]
		if h.hero and h.hp>0 and "Haste" in h.get("prepared",[]) and not h.has("focus") and not h.has("field_focus"):return i
	return -1

static func restore_speed(t):
	var old=t.get("turn_speed",t.speed+10)
	var haste_active=t.get("haste",false)
	t.turn_speed=maxi(0,old-10)*(2 if haste_active else 1)
	if not t.get("restrained",false) and not t.get("adhered",false):t.remaining=maxi(0,t.remaining+t.turn_speed-old)
	if not haste_active:t.actions_left=mini(t.actions_left,1)
	t.haste_action=haste_active and t.actions_left>0

static func restore_old_focus(g):
	# Older saves used a single, unowned list of effects.
	var i=g.concentration_owner
	if i<0 or g.units[i].has("focus") or g.concentration=="":return
	var n=g.concentration
	if n=="Spiritual Weapon":
		# The old spell was instantaneous and left no square to restore.
		mirror(g,-1)
		return
	var start=g.concentration_round
	var target=g.mark_target
	begin(g,i,n)
	g.units[i].focus.start=start
	g.concentration_round=start
	if target>=0:mark(g,i,target)
	for j in g.units.size():
		var t=g.units[j]
		for key in t.get("focus_keys",[]):
			if key=="haste":
				haste(g,i,j,false)
				if j==g.order[g.turn]:restore_speed(t)
			elif key=="longstrider" and n=="Haste":
				t.longstrider=g.Durations.left(t,"Longstrider")>0
			elif t.has(key):
				var value=t[key]
				t.erase(key)
				apply(t,key,value,i)
		t.erase("focus_keys")
	if g.vines:
		area(g,i,"snare",g.vines.keys())
		for t in g.units:
			if t.get("restrained",false) and not t.get("burning_web",false) and not t.get("entangled_rope",false):
				t.restrained=false
				apply(t,"restrained",true,i)
	elif g.fog:area(g,i,"fog",g.fog.keys())
	else:area(g,i,"wall",g.terrain.keys().filter(func(p):return g.terrain[p]=="arcane"))

static func restraint_dc(g,t):
	var owners=t.get("focus_effects",{}).get("restrained",{}).get("sources",{})
	return 11 if not owners else 8+g.Magic.modifier(g,g.units[owners.keys()[0]])+g.Progress.pb(g.units[owners.keys()[0]].level)

# Field buffs are staged for the next encounter. Save stable hero IDs since the
# party order can change or a travelling companion can leave before that battle.
static func field_replace(g,h,n):
	if not g.Magic.ALL[n].con:return
	for t in g.travellers():
		var sources=t.get("field_sources",{})
		for key in sources.keys():
			if sources[key]==h.id:
				if key.begins_with("skill:"):t.get("skill_magic",[]).erase(key.trim_prefix("skill:"))
				else:t.erase(key)
				sources.erase(key)
	h.erase("field_focus")
	h.erase("field_focus_rank")
	h.erase("journey_focus")

static func field_link(h,t,n):
	if n in ["Divine Favor","Mage Armor","Longstrider"]:return
	var x=preload("res://spell_index.gd").ALL[n]
	var key={"swift":"field_haste" if n=="Haste" else "field_speed","armor":"field_guard","ward":"field_buffer","bless":"field_bless"}.get(x.k,"skill:"+("scout" if x.k=="light" else x.k))
	if not x.con:
		t.get("field_sources",{}).erase(key)
		return
	h.field_focus=n
	if not t.has("field_sources"):t.field_sources={}
	t.field_sources[key]=h.id

static func field_ask(g,h,n,callback):
	if not g.Magic.ALL[n].con or not h.has("field_focus"):return false
	var d=ConfirmationDialog.new()
	d.title="Replace concentration?"
	d.dialog_text="Casting %s will end %s’s concentration on %s. Continue?"%[n,h.name,h.field_focus]
	d.ok_button_text="Replace"
	g.add_child(d)
	d.confirmed.connect(func():d.queue_free();callback.call())
	d.canceled.connect(d.queue_free)
	d.popup_centered()
	return true

static func load_field(g):
	for i in g.units.size():
		g.Charms.restore_field(g,i)
		resume_focus(g,i)
	var keys={"field_speed":"longstrider","field_guard":"guard","field_bless":"blessed","field_buffer":"buffer"}
	for j in g.units.size():
		var t=g.units[j]
		if not t.hero:continue
		if t.get("field_haste",false) and not t.get("field_sources",{}).has("field_haste"):
			# 3.21 recorded only the recipient. Prefer an actual party caster.
			t.longstrider=g.Durations.left(t,"Longstrider")>0
			t.field_sources=t.get("field_sources",{})
			var caster=legacy_owner(g)
			if caster>=0:
				t.field_sources.field_haste=g.units[caster].id
				g.units[caster].field_focus="Haste"
		for key in t.get("field_sources",{}):
			if key!="field_haste" and not keys.has(key):continue
			var owner=-1
			for i in g.units.size():
				var h=g.units[i]
				if h.hero and h.hp>0 and h.get("id",-1)==t.field_sources[key] and h.has("field_focus"):
					owner=i
					break
			if key in keys:t[keys[key]]=false if key=="field_speed" else 0
			if owner<0:continue
			if not g.units[owner].has("focus"):
				var caster=g.units[owner]
				begin(g,owner,caster.field_focus)
				caster.focus.level=caster.get("field_focus_rank",g.Magic.ALL[caster.field_focus].l)
			if key=="field_haste":haste(g,owner,j,false)
			else:apply(t,keys[key],t[key],owner)

# Never persist an arena index, position, or turn stamp in a journey.
static func carry_focus(g,h,u):
	h.erase("journey_focus")
	h.erase("field_focus_rank")
	if h.get("field_focus","") in ["Hex","Spirit Guardians","Greater Invisibility"]:h.erase("field_focus")
	var f=u.get("focus",{})
	if u.hp<=0 or f.get("spell","") not in ["Hex","Spirit Guardians","Greater Invisibility"]:return
	if f.spell=="Hex" and not f.has("hex_dropped"):return
	var seconds=left(g,g.units.find(u))*6
	if seconds<=0:return
	var record={"spell":f.spell,"level":f.level,"seconds":seconds}
	if f.spell=="Greater Invisibility":
		for t in g.units:
			if t.hero and t.has("id") and t.get("arc_states",[]).any(func(c):return c.spell==f.spell and c.owner==g.units.find(u)):record.recipient=t.id
		if not record.has("recipient"):return
	elif f.spell=="Hex":
		record.ability=f.ability
	else:
		record.exempt=[]
		for j in f.safe:
			var t=g.units[j]
			if t.hero and t.has("id"):record.exempt.append(int(t.id))
		record.dc=f.dc
		record.element=f.element
		record.fey=f.get("fey",false)
	h.journey_focus=record
	h.field_focus=f.spell

static func resume_focus(g,i):
	var h=g.units[i]
	var record=h.get("journey_focus",{})
	if not record:return
	h.erase("journey_focus")
	if not h.hero or h.hp<=0 or record.seconds<=0 or h.get("field_focus","")!=record.spell:return
	begin(g,i,record.spell)
	var f=h.focus
	f.duration=ceili(record.seconds/6.0)
	f.level=int(record.level)
	if f.spell=="Greater Invisibility":
		for j in g.units.size():
			var t=g.units[j]
			if t.hero and t.has("id") and int(t.id)==int(record.recipient) and not t.get("dead",false):
				g.Charms.restore_invisibility(g,i,j,f.level,f.duration)
				return
		h.erase("focus")
		mirror(g,-1)
	elif f.spell=="Hex":
		f.hex_target=-1
		f.hex_dropped=-1
		f.ability=int(record.ability)
	else:
		f.rank=f.level
		f.dc=int(record.dc)
		f.element=record.element
		f.fey=record.get("fey",false)
		f.stamps={}
		f.cells=g.Zones.cells(g,h.pos,3)
		f.safe=[i]
		for j in g.units.size():
			var t=g.units[j]
			if j!=i and t.hero and t.has("id") and record.exempt.any(func(id):return int(t.id)==int(id)):f.safe.append(j)


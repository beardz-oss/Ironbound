extends RefCounted

# A hit is one event for temporary HP, death prevention, records, and
# concentration. Group like types before rounding resistance or vulnerability.
static func part(g,t,parts,kind,points):
	if points<=0:return 0
	if parts==null:return g.Kit.absorb(g,t,g.element_damage(t,kind,points))
	parts[kind]=parts.get(kind,0)+points
	return 0

static func resolve(g,t,parts,dodge=false):
	var total=0
	var radiant=false
	var report=[]
	var necrotic=0
	for kind in parts:
		var points=parts[kind]
		if dodge:points=g.adjust(t,"Uncanny Dodge • "+kind,points,floori(points*.5))
		points=g.element_damage(t,kind,points)
		if kind=="necrotic":necrotic=points
		if kind=="radiant" and points>0:radiant=true
		report.append("%d %s"%[points,kind])
		total+=points
	if report:g.combat_note(t.name+" • "+" + ".join(report)+" = %d damage"%total,"damage")
	return {"damage":g.Kit.absorb(g,t,total),"radiant":radiant,"necrotic":necrotic}

static func after(g,j,previous,points,crit,radiant,epoch):
	var t=g.units[j]
	if points<=0 or previous<=0 or t.get("dead",false):return
	if g.Durations.intercept(g,t,previous,j):
		await g.flash(t.pos,"ability","DEATH WARD • 1 HP",epoch,.87)
		return
	if radiant and t.get("radiant_stops_regen",false) and t.hp>0:
		t.regen_blocked=true
		g.combat_note(t.name+" • Radiant damage stops regeneration on its next turn.","status")
	if t.hp>0 or not g.has_trait(j,"fortitude") or t.get("fortitude_spent",false):return
	if crit or radiant:
		var reason="critical hit and radiant damage" if crit and radiant else ("critical hit" if crit else "radiant damage")
		g.combat_note(t.name+" • Undead Fortitude bypassed by "+reason+".","status")
		await g.flash(t.pos,"ability","FORTITUDE BYPASSED",epoch,.52)
		return
	if t.get("fortitude_daily",false):
		t.fortitude_spent=true
		t.hp=1
		t.prone=true
		t.stunned_once=true
		t.reaction=false
		g.combat_note(t.name+" • Undead Fortitude • once per day • prone and stunned at 1 HP.")
		await g.flash(t.pos,"ability","UNDEAD FORTITUDE • 1 HP",epoch,.55)
		return
	var dc=5+points
	await g.announce(j,"Undead Fortitude",epoch,"CON save • DC %d"%dc,1.15)
	if epoch!=g.generation:return
	var bonus=g.saving_bonus(j,2)
	var die=g.rng.randi_range(1,20)
	var save=die+bonus
	g.combat_note("%s • Undead Fortitude • CON d20 [%d] %+d = %d vs DC %d • %s"%[t.name,die,bonus,save,dc,"survives at 1 HP" if save>=dc else "failed"],"roll")
	await g.check_animation(t.pos,save,dc,bonus,epoch,"UNDEAD FORTITUDE • CON SAVE")
	if epoch!=g.generation:return
	if save>=dc:
		t.hp=1
		await g.flash(t.pos,"ability","UNDEAD FORTITUDE • 1 HP",epoch,.55)

static func regeneration(g,t,enabled):
	if not t.get("regen_blocked",false):return enabled
	t.erase("regen_blocked")
	if enabled:g.combat_note(t.name+" • Regeneration suppressed by radiant damage.")
	return false

# Read the selected bestiary entry. Monsters sharing a display name can
# have different traits in different source books.
static func source_traits(u,source):
	u.condition_immunities=source.get("condition_immunities_display","")+" "+str(source.get("condition_immunities",[]))
	u.creature_type=str(source.get("type",u.race))
	var armor=str(source.get("armor_detail","")).to_lower().get_slice(",",0)
	if armor not in ["","natural armor"]:u.metal_armor=armor
	if source.get("skill_bonus_athletics")!=null:u.athletics=int(source.skill_bonus_athletics)
	if source.get("truesight_range")!=null:u.truesight=int(source.truesight_range)
	if source.get("blindsight_range")!=null:u.blindsight=int(source.blindsight_range)
	u.hover="hover" in str(source.get("speed",source.get("speed_display",""))).to_lower()
	for trait_ in source.get("traits",[]):
		var text=str(trait_.get("desc","")).to_lower()
		if "magic resistance" in trait_.get("name","").to_lower():u.magic_resistance=true
		if "doesn’t need to sleep" in text or "can't put" in text and "sleep" in text or "doesn't require sleep" in text:u.sleepless=true
	var reactions=preload("res://interrupts.gd")
	var dc_regex=RegEx.new()
	dc_regex.compile("save dc (\\d+)")
	for item in source.get("traits",[])+source.get("actions",[]):
		var desc=str(item.get("desc","")).to_lower()
		if "spellcast" in item.get("name","").to_lower():
			var found=dc_regex.search(desc)
			if found:u.interrupt_dc=int(found.get_string(1))
	for code in u.get("powers",[]):
		var spec=u.get("abilities",{}).get(code,[])
		if not spec:continue
		if spec[0] in reactions.SPELLS:reactions.register(u,spec[0].to_lower(),"")
		if str(code)==str(code).to_lower() or preload("res://monster_art.gd").source_info(source,spec[0],"power").get("spell",false):
			if not u.has("spell_powers"):u.spell_powers=[]
			u.spell_powers.append(code)
	var missile=false
	for item in source.get("traits",[])+source.get("actions",[]):
		var key=item.get("name","").to_lower()
		var desc=str(item.get("desc","")).to_lower()
		preload("res://interrupts.gd").register(u,key,desc)
		if key.begins_with("undead fortitude"):
			if "fortitude" not in u.traits_list:u.traits_list.append("fortitude")
			u.fortitude_daily="1/day" in key and "prone" in desc
		if key=="regeneration" and "radiant" in desc:
			if "regen" not in u.traits_list:u.traits_list.append("regen")
			u.radiant_stops_regen=true
			for amount in [30,20,15,10,5]:
				if "regains "+str(amount)+" " in desc:u.regen_amount=amount
		if key=="magic missile" or ("spellcasting" in key and "magic missile" in desc):missile=true
	if missile:
		u.powers=u.get("powers",[]).duplicate()
		if "Missiles" not in u.powers:u.powers.append("Missiles")

static func shard_cells(g,p)->Array[Vector2i]:
	var cells:Array[Vector2i]=[]
	for y in range(maxi(0,p.y-1),mini(g.map_size.y,p.y+2)):
		for x in range(maxi(0,p.x-1),mini(g.map_size.x,p.x+2)):
			var q=Vector2i(x,y)
			if g.terrain.get(q,"") not in ["wall","arcane"] and g.visible_between(p,q):cells.append(q)
	return cells

static func shatter(g,i,p,level,dc,epoch,protected_count,maximum=false,unstable=false):
	var layer=g.Aoe.scope(g)
	await _shatter(g,i,p,level,dc,epoch,protected_count,maximum,unstable)
	g.Aoe.close(layer)

static func _shatter(g,i,p,level,dc,epoch,protected_count,maximum=false,unstable=false):
	var pool=[]
	var points=g.Magic.dice(g,level+1,6,pool,maximum)
	var cells=g.Hazards.filter_cells(g,g.units[i].pos,level,shard_cells(g,p))
	g.combat_note("Ice Knife bursts • %dd6 = %d cold within 5 ft."%[level+1,points],"damage")
	await g.flash(p,"ability","SHATTER",epoch,.35)
	if g.generation!=epoch:return
	await g.Aoe.show(g,"Ice Knife",cells,epoch,"cold",{"player":true,"protect":protected_count})
	if epoch!=g.generation:return
	await g.Damage.play(g,epoch,"Ice Knife • shatter",p,pool,points,false,{"shared":true,"maxed":maximum})
	if g.generation!=epoch:return
	for j in g.units.size():
		var t=g.units[j]
		if not g.present(j) or t.hp<=0 or not g.footprint_cells(j,t.pos).any(func(q):return q in cells):continue
		if t.hero and protected_count>0:
			protected_count-=1
			g.combat_note(t.name+" • Careful Spell • protected")
			continue
		var bonus=g.saving_bonus(j,1)
		var trace={}
		var die=g.Focus.save_die(g,j,1,unstable,trace)
		var saved=die>0 and die+bonus>=dc
		await g.Aoe.reveal(g,j,1,dc,"Ice Knife",epoch,trace,die,bonus,saved)
		if epoch!=g.generation:return
		if saved:continue
		await g.wizard_damage(j,g.element_damage(t,"cold",points),false,epoch,true,"Ice Knife",i)
		if g.generation!=epoch:return
		g.Kit.kill(g,g.units[i],t)

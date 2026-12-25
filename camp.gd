extends RefCounted
const SpeciesCore=preload("res://species_core.gd")
const Night=preload("res://night_watch.gd")

static func rest_minutes(party):
	var living=party.filter(func(h):return not h.get("dead",false))
	return 240 if not living.is_empty() and living.all(func(h):return SpeciesCore.has(h,"Trance")) else 480

static func choices(g,h:Dictionary)->Array:
	if g.Kit.index(h) not in [1,2,6,7,9]:return []
	return g.Magic.available(g,h,false).filter(func(n):return g.Magic.ALL[n].l>0 and not g.Magic.always(h,n))

static func ready(h:Dictionary,spell:String)->bool:
	var n=spell.replace("’","'")
	return n in h.get("prepared",[]) or preload("res://grimoire.gd").always(h,n)

static func show(g,home:=false,individual:=-1,saved:Dictionary={}):
	if not home and (g.DM.locked(g) or not g.overnight_safe()):return
	g.reset_ui()
	g.sound.change(22 if home or g.campaign.get("free_bed",false) else 24)
	g.adventure_header("Guild preparations" if home else "Make camp","Prepare your spells" if home else ("Long rest   /   Four hours of trance" if rest_minutes(g.travellers())==240 else "Long rest   /   Eight hours until dawn"))
	var page=g.adventure_scroll(g.root)
	var draft:={}
	if not home:
		g.remember_view("camp","")
		var risky=Night.exposed(g)
		var refuge=g.Shelter.Refuges.description(g)
		if refuge!="":g.label(page,refuge,16,Color("#99d8c8"))
		g.label(page,"Open country   •   The party will take turns on watch. An attack interrupts rest until camp is safe." if risky else "Sheltered   •   The party will keep watch overnight. You can rest here in safety.",16,Color("#f4cb90") if risky else Color("#99d8c8"))
		if risky:g.label(page,Night.watch_line(g),16,Color("#a1dfd3"))
		g.resume_view.draft=draft
		g.resume_view.free=g.campaign.get("free_bed",false)
		if not g.resume_view.free and g.DM.cost(g)>0:g.label(page,"Beds are charged at dawn   •   %.2f GP"%g.DM.cost(g),16)
	var party:Array=g.travellers() if not home else g.party_ids.map(func(id):return g.guild_find(id))
	if individual!=-1:party=[g.guild_find(individual)]
	for h in party:
		var box=g.book_frame(page,Color("#26363d"))
		g.label(box,"%s   /   %s   •   %d of %d HP"%[h.name,h["class"],h.hp,h.max_hp],19,Color("#efd294"))
		if h.get("dead",false):
			g.label(box,"Fallen • cannot recover by resting.")
			continue
		if SpeciesCore.has(h,"Trance"):g.label(box,"Trance • four hours of conscious meditation; cannot be magically put to sleep.",15)
		SpeciesCore.utility_ui(g,box,h)
		g.Grove.camp(g,box,h,draft,saved)
		if h.get("subclass","")=="Circle of the Land":
			var land_key="land"+str(h.id)
			var land=OptionButton.new()
			var names=["Arid","Polar","Temperate","Tropical"]
			for n in names:land.add_item(n+"   •   "+", ".join(g.Magic.LANDS[n].filter(func(s):return s in g.Catalogue.LIVE or s in g.Catalogue.SCENE)))
			draft[land_key]=saved.get(land_key,h.get("land","Arid"))
			land.select(names.find(draft[land_key]))
			land.item_selected.connect(func(j):draft[land_key]=names[j])
			box.add_child(land)
		if g.Kit.index(h) in [5,10,11]:
			g.label(box,"Spells stay prepared until level-up. Rest restores your slots.",15)
			continue
		var wizard=g.Kit.index(h)==1
		var single=g.Kit.index(h) in [2,9]
		if wizard:
			g.label(box,"Spellbook   •   Prepare from your own pages. You may also exchange one cantrip.",15)
			cantrip_change(g,h,box,draft,saved)
		var options:=choices(g,h)
		if options.is_empty():continue
		var limit=mini(options.size(),g.Magic.limits(h)[1])
		var original=h.get("prepared",[]).filter(func(n):return n in options)
		draft[h.id]=saved.get(str(h.id),saved.get(h.id,original)).filter(func(n):return n in options).slice(0,limit)
		if single and not legal_swap(original,draft[h.id]):draft[h.id]=original.duplicate()
		var count=g.label(box,"Prepared %d / %d"%[draft[h.id].size(),limit],15)
		g.label(box,"Exchange one spell at dawn. Uncheck it first, then choose its replacement." if single else "Choose spells for tomorrow. Granted spells are always ready.",15)
		var grid:=GridContainer.new()
		grid.columns=3
		var controls=HBoxContainer.new()
		box.add_child(controls)
		var search=LineEdit.new()
		search.placeholder_text="Filter by spell name"
		search.size_flags_horizontal=3
		controls.add_child(search)
		search.text_changed.connect(func(value):
			for entry in grid.get_children():entry.visible=value.is_empty() or entry.text.to_lower().contains(value.to_lower()))
		for on in ([] if single else [false]):
			g.button(controls,"Prepare visible" if on else "Clear visible",func():
				for entry in grid.get_children():
					if entry.visible:entry.button_pressed=on)
		box.add_child(grid)
		for spell in options:
			var b:=CheckBox.new()
			b.text="L%d   %s"%[g.Magic.ALL[spell].l,spell]
			b.tooltip_text=g.Magic.Table.tip(g,spell)
			b.button_pressed=draft[h.id].has(spell)
			b.custom_minimum_size.x=215
			grid.add_child(b)
			b.toggled.connect(func(on):
				if on and draft[h.id].size()>=limit:
					b.set_pressed_no_signal(false)
					count.text="Limit %d • Uncheck a spell first."%limit
					return
				if single and not on and spell in original and original.any(func(n):return n not in draft[h.id]):
					b.set_pressed_no_signal(true)
					count.text="One exchange only. Restore your original spell first."
					return
				toggle(on,draft[h.id],spell)
				count.text="Prepared %d / %d"%[draft[h.id].size(),limit])
	var row:=HBoxContainer.new()
	g.root.add_child(row)
	g.button(row,"Rules",g.Progress.browse_rules.bind(g))
	g.button(row,"Cancel" if home else "Break camp without resting",g.show_party if home else g.show_exploration)
	var warning=g.label(row,"",14,Color("#f5bc86"))
	g.button(row,"Confirm preparations" if home else "Begin night watch",func():
		for h in party:
			if not valid_draft(g,h,draft):
				warning.text=h.name+(" • Choose both forms for the exchange." if not g.Grove.swap_ok(h,draft) else " • Complete your selections first.")
				return
		finish(g,party,draft,home))

static func legal_swap(before,after):
	return before.filter(func(n):return n not in after).size()<=1 and after.filter(func(n):return n not in before).size()<=1

static func cantrip_change(g,h,box,draft,saved):
	var row=HBoxContainer.new()
	box.add_child(row)
	var current=h.prepared.filter(func(n):return g.Magic.ALL[n].l==0)
	var others=g.Magic.choices(g,h).filter(func(n):return g.Magic.ALL[n].l==0 and n not in current)
	for name_ in ["Keep cantrips","Choose replacement"]:
		var key=name_+str(h.id)
		var values=[""]+(current if name_=="Keep cantrips" else others)
		var opt=OptionButton.new()
		row.add_child(opt)
		for n in values:opt.add_item(n if n!="" else name_)
		var idx=maxi(0,values.find(saved.get(key,"")))
		opt.select(idx)
		draft[key]=values[idx]
		opt.item_selected.connect(func(i):draft[key]=values[i])

static func valid_draft(g,h,draft):
	if not h.get("dead",false) and not g.Grove.swap_ok(h,draft):return false
	if not draft.has(h.id) or h.get("dead",false):return true
	var options=choices(g,h)
	var picks=draft[h.id]
	if picks.size()!=mini(options.size(),g.Magic.limits(h)[1]) or picks.any(func(n):return n not in options or picks.count(n)>1):return false
	var before=h.prepared.filter(func(n):return n in options)
	if g.Kit.index(h) in [2,9] and not legal_swap(before,picks):return false
	var drop=draft.get("Keep cantrips"+str(h.id),"")
	var learn=draft.get("Choose replacement"+str(h.id),"")
	if drop=="" and learn=="":return true
	return g.Kit.index(h)==1 and drop in h.prepared and g.Magic.ALL[drop].l==0 and learn in g.Magic.choices(g,h) and g.Magic.ALL[learn].l==0 and learn not in h.prepared

static func toggle(on:bool,list:Array,spell:String):
	if on and not list.has(spell):list.append(spell)
	elif not on:list.erase(spell)

static func refresh_member(g,h):
	if h.get("dead",false):return
	g.Bestiary.rest(h)
	g.Durations.reset(g,h)
	for key in ["field_sources","field_focus","field_haste","field_buffer","field_guard","field_bless","skill_magic"]:h.erase(key)
	h.recovered_today=false
	# Provisioned camps include the species-appropriate recovery meal before healing.
	g.ExtendedSpecies.feed(h,10,1)
	if g.ExtendedSpecies.can_heal(h):h.hp=h.max_hp
	h.hit_dice=h.level
	g.restore_resources(h,true)

static func finish(g,party:Array,draft:Dictionary,home:bool):
	for h in party:
		if not valid_draft(g,h,draft):return
	if not home:
		if not g.overnight_safe():return
		var price:float=0.0 if g.campaign.get("free_bed",false) else g.DM.cost(g)
		if price>g.party_gold:return
		Night.begin(g,draft,price)
		return
	apply_rest(g,party,draft,true)

static func apply_rest(g,party:Array,draft:Dictionary,home:bool):
	if not home and not g.overnight_safe():return
	var minutes=rest_minutes(party)
	if home:preload("res://ravenloft_finale.gd").tick(g,minutes)
	if g.Delve.active(g) and not home:
		if not g.Delve.can_rest(g,true):return
		g.campaign.delve.supplies-=1
	if not home:g.Shelter.Refuges.consume(g)
	if g.campaign:g.campaign.relic_spent={}
	for member in party:preload("res://overworld/relics.gd").rest(member)
	for h in party:
		if h.get("dead",false):continue
		g.Grove.swap_ok(h,draft,true)
		if draft.has("land"+str(h.id)):h.land=draft["land"+str(h.id)]
		if draft.has(h.id) and g.Kit.index(h) in [1,2,6,7,9]:
			var tricks=h.prepared.filter(func(n):return g.Magic.ALL[n].l==0)
			var drop=draft.get("Keep cantrips"+str(h.id),"")
			if drop!="":tricks[tricks.find(drop)]=draft["Choose replacement"+str(h.id)]
			h.prepared=g.Magic.capped(g,h,tricks+draft[h.id],true)
		refresh_member(g,h)
		if home:
			g.Potions.tick(g,h,minutes*60,-1)
			if not g.campaign:
				for device in h.get("clockwork_devices",[]):device.expires-=minutes
	for h in party:g.NewPaths.resilience(g,h)
	if home:
		g.guild_status="Rested and prepared for departure."
		g.save_guild()
		g.show_party()
	else:
		preload("res://dialogue_blackboard.gd").advance(g,minutes)
		if g.rules().get("rest_days",true):g.campaign.days+=1
		g.note("Dawn • The party restored its resources and prepared spells."+(" Defeat recovery point updated to this long rest." if not g.Delve.active(g) else ""))
		g.resume_view={}
		g.campaign.erase("view")
		g.Journeys.rest_checkpoint(g,"rest")
		g.checkpoint()
		g.show_exploration()

static func valid(h:Dictionary,t:Dictionary,spell:String)->bool:
	if h.hp<=0 or h.get("dead",false) or t.get("dead",false) or not ready(h,spell):return false
	if spell=="Mage Armor":
		return h["class"]=="Wizard" and h.wizard_slots[0]>0 and t.equipment.get("Armor","")=="" and not t.get("field_armor",false)
	if h["class"]!="Ranger" or h.slots<1:return false
	if spell=="Cure Wounds":return t.hp<t.max_hp and preload("res://extended_species.gd").can_heal(t)
	return spell=="Longstrider" and not t.get("field_speed",false)

static func field(g):
	g.Field.casters(g)

static func cast(g,h:Dictionary,t:Dictionary,spell:String):
	if not valid(h,t,spell):return
	g.Records.cast(h,1,true)
	var msg:String=h.name+" casts "+spell+" on "+t.name
	if spell=="Mage Armor":
		h.wizard_slots[0]-=1
		g.Durations.apply(g,t,spell)
	else:
		h.slots-=1
		if spell=="Longstrider":g.Durations.apply(g,t,spell)
		else:
			var gain:=mini(t.max_hp-t.hp,maxi(1,g.rng.randi_range(1,8)+g.rng.randi_range(1,8)+g.mod(h.stats[4])))
			t.hp+=gain
			if gain>0:g.ExtendedSpecies.magically_healed(t)
			g.Records.heal(h,t,gain)
			msg+="   •   +%d HP"%gain
	g.note(msg)
	g.checkpoint()
	g.play_sound("heal" if spell=="Cure Wounds" else "spell")
	var page=g.Scenes.sheet(g,"Field magic")
	g.label(page,msg,20)
	g.button(page,"Cast again",field.bind(g))
	g.exploration_message=""

static func heal_party(g,h:Dictionary,spell:String,tier:int):
	if h.hp<=0 or not ready(h,spell) or h["class"]!="Ranger":return
	if tier==1:
		if h.slots<1:return
	elif h.ranger_slots[tier-1]<1:return
	var hurt:Array=g.travellers().filter(func(t):return not t.get("dead",false) and t.hp<t.max_hp and g.ExtendedSpecies.can_heal(t))
	if hurt.is_empty():return
	if tier==1:h.slots-=1
	else:h.ranger_slots[tier-1]-=1
	g.Records.cast(h,tier,true)
	var total:=0
	hurt.sort_custom(func(a,b):return a.hp<b.hp)
	for t in hurt:
		var gain:=mini(t.max_hp-t.hp,10-total if tier==1 else (5 if tier==2 else g.rng.randi_range(1,8)+g.rng.randi_range(1,8)+g.mod(h.stats[4])))
		t.hp+=maxi(0,gain)
		if gain>0:g.ExtendedSpecies.magically_healed(t)
		g.Records.heal(h,t,gain)
		total+=maxi(0,gain)
		if tier==2 and hurt.find(t)==2:break
	g.note("%s • %d HP restored across the party."%[spell,total])
	g.checkpoint()
	g.show_exploration()

static func potion(g,h,t):
	if not h.pack.has("Potion of Healing") or t.hp>=t.max_hp or t.get("dead",false) or not g.ExtendedSpecies.can_heal(t):return
	h.pack.erase("Potion of Healing")
	var gain:=mini(t.max_hp-t.hp,g.rng.randi_range(1,4)+g.rng.randi_range(1,4)+2)
	t.hp+=gain
	if gain>0:g.ExtendedSpecies.magically_healed(t)
	g.Records.add(h,"potions")
	g.Records.heal(h,t,gain)
	g.note("%s drinks a potion and recovers %d HP."%[t.name,gain])
	g.checkpoint()
	g.show_exploration()

extends RefCounted
# Species rules use exact catalog traits, never substring matching a race name.
# Sources: D&D Beyond Basic Rules (2024), Character Origins; Basic Rules (2014), Races.
const Ancestry=preload("res://ancestry.gd")
const GIANTS=["Cloud","Fire","Frost","Hill","Stone","Storm"]
const GIANT_NAMES={"Cloud":"Cloud’s Jaunt","Fire":"Fire’s Burn","Frost":"Frost’s Chill","Hill":"Hill’s Tumble","Stone":"Stone’s Endurance","Storm":"Storm’s Thunder"}
const TEXT={
"Adrenaline Rush":"Bonus action: Dash, gaining movement equal to your current speed, and temporary HP equal to proficiency bonus. Temporary HP do not add together. Proficiency-bonus uses; all return after a short or long rest.",
"Relentless Endurance":"Once per long rest, damage that would reduce you to 0 HP instead leaves you at 1 HP. Does not prevent instant death from massive damage.",
"Dwarven Toughness":"Your maximum HP increases by 1 per character level.",
"Dwarven Resilience":"Resistance halves poison damage. Advantage on saving throws against poison (2014) or to avoid/end Poisoned (2024).",
"Fey Ancestry":"Advantage on saves against being Charmed. Legacy elves and half-elves also cannot be magically put to sleep; 2024 elves gain that protection from Trance.",
"Trance":"Magic cannot put you to sleep. You remain conscious during meditation; an elf can complete a long rest with four hours of trance.",
"Gnomish Cunning":"Roll Intelligence, Wisdom and Charisma saving throws with advantage. This is a second d20, not a flat bonus.",
"Gnome Cunning":"Advantage on Intelligence, Wisdom and Charisma saving throws against magic only.",
"Brave":"Advantage on saving throws to avoid or end Frightened.",
"Luck":"Whenever a d20 test rolls a natural 1, reroll that die once and use the replacement, even if it is another 1.",
"Lucky":"Reroll a natural 1 on attacks, ability checks and saving throws once; use the replacement die.",
"Halfling Nimbleness":"Move through creatures larger than you, including enemies. You cannot finish movement in another creature’s space.",
"Naturally Stealthy":"A larger creature can provide enough concealment for your Hide action.",
"Resourceful":"After each long rest, gain Heroic Inspiration. Spend it to reroll a die. You can hold only one Inspiration.",
"Skillful":"Choose one additional skill proficiency during creation.",
"Versatile":"Choose one additional Origin feat during creation.",
"Skill Versatility":"Choose two additional skill proficiencies during creation.",
"Menacing":"Proficiency in Intimidation.",
"Keen Senses":"Proficiency in Perception (2014); choose Insight, Perception or Survival for a 2024 elf.",
"Savage Attacks":"On a critical hit with a melee weapon, roll one extra weapon damage die.",
"Powerful Build":"Advantage on ability checks to escape Grappled, and double carrying capacity.",
"Large Form":"At level 5, bonus action to become Large for 10 minutes, with advantage on Strength checks and +10 ft speed. Needs a clear 10 ft square. Once per long rest.",
"Elven Lineage":"Your selected lineage grants cantrips and level 3/5 spells. Leveled spells each have one free cast per long rest and can also use spell slots. Drow see 120 ft in darkness; Wood Elves have 35 ft speed.",
"Gnomish Lineage":"Forest: Minor Illusion and Speak with Animals (proficiency-bonus free casts per long rest). Rock: Mending, Prestidigitation and up to three temporary clockwork devices.",
"Fiendish Legacy":"Abyssal grants poison resistance; Chthonic necrotic; Infernal fire. The selected lineage grants a cantrip and level 3/5 spells, each with one free cast per long rest.",
"Otherworldly Presence":"Know Thaumaturgy, using the spellcasting ability selected for your Fiendish Legacy.",
"Hellish Resistance":"Resistance to fire damage: halve incoming fire damage, rounding down.",
"Infernal Legacy":"Thaumaturgy; at level 3, Hellish Rebuke cast at 2nd level once per long rest; at level 5, Darkness once per long rest. Charisma is the spellcasting ability.",
"Draconic Ancestry":"Choose a dragon color. Its damage type determines breath damage and your resistance.",
"Damage Resistance":"Halve damage of the element selected by your draconic ancestry, rounding down.",
"Draconic Flight":"At level 5, bonus action for a fly speed equal to your speed for 10 minutes. Ends if incapacitated. Once per long rest.",
"Dwarven Combat Training":"Proficiency with battleaxes, handaxes, light hammers and warhammers.",
"Elf Weapon Training":"Proficiency with longswords, shortswords, shortbows and longbows.",
"Tool Proficiency":"Choose smith’s tools, brewer’s supplies or mason’s tools. Tool tasks are resolved outside the tactical combat map.",
"Artificer's Lore":"Double proficiency bonus on History checks about magic items, alchemical objects or technological devices.",
"Tinker":"Use tinker’s tools, 10 gp and 1 hour to build a Tiny clockwork toy, fire starter or music box; at most three, lasting 24 hours. These utility objects do not make combat attacks.",
"Cantrip":"Choose one wizard cantrip; Intelligence is its spellcasting ability.",
"Extra Language":"Know one extra language. Languages affect conversation, not attack or damage rolls."
}
static func entry(h):return Ancestry.entry(h.get("race",h.get("species","")))
static func modern(h):return entry(h).get("source","")=="srd-2024"
static func has(h,trait_name):return trait_name in str(entry(h).get("traits","")).split(", ")
static func pb(h):return 2+floori((maxi(1,int(h.get("level",1)))-1)/4.0)
static func active(h):return h.get("hero",true) and h.get("wild_form","")==""
static func lucky(h):return active(h) and (has(h,"Luck") or has(h,"Lucky"))
static func save_advantage(h,stat,context={}):
	if not active(h):return false
	var condition=str(context.get("condition","")).to_lower()
	if stat>=3 and (has(h,"Gnomish Cunning") or (has(h,"Gnome Cunning") and context.get("magical",false))):return true
	if condition in ["charm","charmed"] and has(h,"Fey Ancestry"):return true
	if condition in ["fear","frightened"] and has(h,"Brave"):return true
	if has(h,"Dwarven Resilience"):
		if condition in ["poison","poisoned"]:return true
		if not modern(h) and context.get("element","")=="poison":return true
	return false
static func condition_immune(h,condition,magical=true):
	if not active(h):return false
	return magical and condition in ["sleep","asleep"] and (has(h,"Trance") or (not modern(h) and has(h,"Fey Ancestry")))
static func resistance(h,element):
	if not active(h):return false
	if has(h,"Dwarven Resilience") and element=="poison":return true
	if has(h,"Hellish Resistance") and element=="fire":return true
	if has(h,"Fiendish Legacy"):return element=={"Abyssal":"poison","Chthonic":"necrotic","Infernal":"fire"}.get(h.get("species_lineage","Infernal"),"fire")
	return false
static func darkvision(h):
	if not active(h) or not has(h,"Darkvision"):return 0
	if modern(h) and (entry(h).get("base","") in ["Dwarf","Orc"] or h.get("species_lineage","")=="Drow"):return 120
	return 60
static func size(h):
	if h.get("large_form_rounds",0)>0:return 2
	if h.get("footprint",1)>1:return int(h.footprint)
	if str(h.get("race","")).begins_with("Tiny"):return -1
	if str(h.get("race","")).begins_with("Small"):return 0
	if entry(h).get("base","") in ["Halfling","Gnome"]:return 0
	if preload("res://extended_species.gd").supported(h) and preload("res://extended_species.gd").size(h)=="Small":return 0
	return 1
static func pass_through(h,t):return active(h) and has(h,"Halfling Nimbleness") and size(h)<size(t)
static func hide_behind(h,t):return active(h) and has(h,"Naturally Stealthy") and size(h)<size(t)
static func carry_factor(h):return 2 if has(h,"Powerful Build") else 1
static func check_advantage(h,stat,context=""):
	return active(h) and ((stat==0 and h.get("large_form_rounds",0)>0) or (has(h,"Powerful Build") and context=="escape_grapple"))
static func check_bonus(h,skill,context=""):
	if has(h,"Stonecunning") and not modern(h) and skill=="History" and context=="stonework":return pb(h)*2
	if has(h,"Artificer's Lore") and skill=="History" and context in ["magic_item","alchemy","technology"]:return pb(h)*2
	return 0
static func weapon_proficient(h,weapon):
	return (has(h,"Dwarven Combat Training") and weapon in ["Battleaxe","Handaxe","Light Hammer","Warhammer"]) or (has(h,"Elf Weapon Training") and weapon in ["Longsword","Shortsword","Shortbow","Longbow"])
static func speed_bonus(h):return (10 if h.get("large_form_rounds",0)>0 else 0)-(10 if h.get("frost_chill_source",-1)>=0 else 0)
static func init(h):
	if not h.has("species_lineage"):
		h.species_lineage={"Elf":"High Elf","Gnome":"Rock Gnome","Tiefling":"Infernal"}.get(entry(h).get("base",""),"")
	if not h.has("species_ability"):h.species_ability=5 if entry(h).get("base","")=="Tiefling" else 3
	if not h.has("giant_ancestry"):h.giant_ancestry="Stone"
static func restore(h,full):
	h.adrenaline_used=0
	if entry(h).get("source","")=="srd-2014" and entry(h).get("base","")=="Dragonborn":h.breaths=0
	if not full:return
	for key in ["stonecunning_used","giant_used","large_form_used","draconic_flight_used","breaths"]:h[key]=0
	for key in ["stonecunning_rounds","large_form_rounds","draconic_flight_rounds","frost_chill_source","giant_armed"]:h.erase(key)
	if has(h,"Resourceful") and modern(h):h.heroic_inspiration=true
static func turn_start(g,h):
	for other in g.units:
		if other.get("frost_chill_source",-1)==g.units.find(h):other.erase("frost_chill_source")
	for key in ["stonecunning_rounds","large_form_rounds","draconic_flight_rounds"]:
		if h.get(key,0)>0:h[key]-=1
	if h.has("large_form_previous") and h.get("large_form_rounds",0)<=0:
		h.footprint=h.large_form_previous;h.erase("large_form_previous")
	if h.has("draconic_flight_previous") and (h.get("draconic_flight_rounds",0)<=0 or h.get("incapacitated",false)):
		h.flying=h.draconic_flight_previous;h.fly_speed=h.get("draconic_flight_previous_speed",h.speed);h.erase("draconic_flight_previous");h.erase("draconic_flight_previous_speed");h.erase("draconic_flight_rounds")
static func trait_rows(h):
	var rows=[]
	for trait_name in str(entry(h).get("traits","")).split(", ",false):
		var text=TEXT.get(trait_name,"")
		if trait_name=="Darkvision":text="See through darkness within %d ft. Darkness is treated as dim light, which still hinders sight-based checks."%darkvision(h)
		if trait_name=="Stonecunning":text="Bonus action: sense grounded creatures through stone within 60 ft for 10 minutes. Proficiency-bonus uses per long rest; needs a stone surface." if modern(h) else "On History checks about stonework, count as proficient and use double your proficiency bonus."
		if trait_name=="Breath Weapon":text="Replace one attack: 15 ft cone or 30 ft line, Dexterity save for half. 1d10 at level 1; 2d10/3d10/4d10 at 5/11/17. Proficiency-bonus uses per long rest." if modern(h) else "Action: ancestry fixes the cone/line and Dexterity/Constitution save. 2d6 at level 1; 3d6/4d6/5d6 at 6/11/16. One use per short or long rest."
		if trait_name=="Giant Ancestry":text=giant_description(h)
		if text!="":rows.append({"name":trait_name,"text":text,"tooltip":text})
	return rows
static func giant_description(h):
	var detail={"Cloud":"Bonus action: teleport to a visible empty space within 30 ft.","Fire":"Arm before an attack; your next damaging hit deals +1d10 fire.","Frost":"Arm before an attack; your next damaging hit deals +1d6 cold and slows the target by 10 ft until your next turn.","Hill":"Arm before an attack; your next damaging hit knocks a Large or smaller target Prone.","Stone":"Arm the reaction; when damaged, spend your reaction to reduce damage by 1d12 + Constitution modifier.","Storm":"Arm the reaction; when damaged by a creature within 60 ft, spend your reaction to deal 1d8 thunder to it."}.get(h.get("giant_ancestry","Stone"),"")
	return detail+" Proficiency-bonus uses per long rest."
static func picker(g,page):
	var h={"race":g.draft.species};init(h)
	if not modern(h):return
	var base=entry(h).get("base","")
	var options={"Elf":["High Elf","Drow","Wood Elf"],"Gnome":["Rock Gnome","Forest Gnome"],"Tiefling":["Infernal","Abyssal","Chthonic"],"Goliath":GIANTS}.get(base,[])
	if options.is_empty():return
	var key="giant_ancestry" if base=="Goliath" else "species_lineage"
	g.label(page,"Giant ancestry" if base=="Goliath" else "Species lineage",16)
	var box=g.Training.select_box(page,options)
	var chosen=g.draft.get(key,h.get(key,options[0]))
	box.select(maxi(0,options.find(chosen)));g.draft[key]=options[box.selected]
	box.item_selected.connect(func(i):g.draft[key]=options[i])
	if base!="Goliath":
		g.label(page,"Species spellcasting ability",16)
		var ability=g.Training.select_box(page,["Intelligence","Wisdom","Charisma"])
		ability.select(clampi(int(g.draft.get("species_ability",h.species_ability))-3,0,2));g.draft.species_ability=ability.selected+3
		ability.item_selected.connect(func(i):g.draft.species_ability=i+3)
static func apply_draft(g,h):
	init(h)
	for key in ["species_lineage","species_ability","giant_ancestry"]:
		if g.draft.has(key):h[key]=g.draft[key]
	if modern(h) and entry(h).get("base","")=="Elf" and h.species_lineage=="Wood Elf":h.speed=35
static func actions(h):
	if not active(h):return []
	var list=[]
	if has(h,"Adrenaline Rush"):list.append("Adrenaline Rush")
	if has(h,"Stonecunning") and modern(h):list.append("Stonecunning")
	if has(h,"Giant Ancestry"):list.append("Giant Ancestry")
	if has(h,"Large Form") and h.get("level",1)>=5:list.append("Large Form")
	if has(h,"Draconic Flight") and h.get("level",1)>=5:list.append("Draconic Flight")
	return list
static func build(g,parent):
	var inspire=g.button(parent,"Heroic Inspiration",inspiration_toggle.bind(g));inspire.name="SpeciesInspiration"
	var device=g.button(parent,"Clockwork device",use_device.bind(g));device.name="SpeciesDevice"
	for name in ["Adrenaline Rush","Stonecunning","Giant Ancestry","Large Form","Draconic Flight"]:
		var b=g.button(parent,name,use.bind(g,name));b.name="Species"+name.replace(" ","")
static func refresh(g,h):
	var inspire=g.class_box.get_node_or_null("SpeciesInspiration")
	if inspire!=null:
		inspire.visible=h.get("heroic_inspiration",false)
		inspire.disabled=g.end_button.disabled
		inspire.text="Heroic Inspiration • "+("off" if h.get("inspiration_threshold",0)==0 else "reroll ≤%d"%h.inspiration_threshold)
		inspire.tooltip_text="No action. Click to cycle automatic reroll: off, 5 or lower, 10 or lower, 15 or lower. After seeing an eligible d20, automatically spend Inspiration and keep the replacement even if lower. Only one Inspiration can be held."
	var device=g.class_box.get_node_or_null("SpeciesDevice")
	if device!=null:
		device.visible=not devices(g,h).is_empty()
		device.disabled=g.end_button.disabled or h.bonus_spent
		device.text="Clockwork • "+(str(devices(g,h)[0].effect) if device.visible else "device")
		device.tooltip_text="Bonus action: touch and activate your first clockwork device. A fire starter lights your carried torch; a snuffer extinguishes it. A cleaning device cleans your equipment."
	for name in ["Adrenaline Rush","Stonecunning","Giant Ancestry","Large Form","Draconic Flight"]:
		var b=g.class_box.get_node_or_null("Species"+name.replace(" ",""))
		if b==null:continue
		b.visible=name in actions(h)
		if not b.visible:continue
		var key={"Adrenaline Rush":"adrenaline_used","Stonecunning":"stonecunning_used","Giant Ancestry":"giant_used","Large Form":"large_form_used","Draconic Flight":"draconic_flight_used"}[name]
		var limit=1 if name in ["Large Form","Draconic Flight"] else pb(h)
		b.text=(GIANT_NAMES.get(h.get("giant_ancestry","Stone"),name) if name=="Giant Ancestry" else name)+" • %d/%d"%[maxi(0,limit-int(h.get(key,0))),limit]
		b.tooltip_text=giant_description(h) if name=="Giant Ancestry" else TEXT.get(name,"Sense grounded creatures through stone within 60 ft for 10 minutes. Bonus action; PB uses per long rest.")
		var bonus=name!="Giant Ancestry" or h.get("giant_ancestry","Stone")=="Cloud"
		b.disabled=g.end_button.disabled or h.get(key,0)>=limit or (bonus and h.bonus_spent)
		if name=="Giant Ancestry" and h.get("giant_armed",false):b.text+=" • armed"
static func use(g,name):
	if g.busy or g.finished or g.modal_pending:return
	var h=g.units[g.order[g.turn]]
	if not activate(g,h,name):return
	g.refresh_combat()
static func dash_speed(h):
	if h.get("restrained",false) or h.get("adhered",false) or h.has("gripped_by") or h.get("paralyzed",false) or h.get("incapacitated",false):return 0
	return maxi(0,int(h.get("turn_speed",h.get("speed",30))))
static func stone_contact(g,h,where=null):
	if h.get("flying",false):return false
	if where==null:where=h.pos
	var tile=g.terrain.get(where,"")
	var skin=g.landscape.get("cells",{}).get(where,"")
	if tile in ["river","tree"] or skin in ["wood","wood_floor","bridge","water","grass","mud","snow","sand"]:return false
	if tile in ["rubble","boulder"] or skin in ["stone","stone_floor","cobbles","cobblestone","rock"]:return true
	return str(g.landscape.get("kind","keep")).to_lower() in ["keep","cave","crypt","ruins","dungeon","mine","sewer","temple","mountain","pass"]
static func activate(g,h,name):
	if name not in actions(h):return false
	var key={"Adrenaline Rush":"adrenaline_used","Stonecunning":"stonecunning_used","Giant Ancestry":"giant_used","Large Form":"large_form_used","Draconic Flight":"draconic_flight_used"}[name]
	var limit=1 if name in ["Large Form","Draconic Flight"] else pb(h)
	if h.get(key,0)>=limit:return false
	if name=="Giant Ancestry":
		if h.get("giant_ancestry","Stone")!="Cloud":h.giant_armed=not h.get("giant_armed",false);return true
		if h.bonus_spent:return false
		g.Paths.aim(g,"Cloud’s Jaunt");return true
	if h.bonus_spent:return false
	match name:
		"Adrenaline Rush":
			h.remaining+=dash_speed(h);h.dash_count=h.get("dash_count",0)+1
			h.buffer=maxi(int(h.get("buffer",0)),pb(h))
			g.combat_note("%s • Adrenaline Rush • Dash +%d ft, %d temporary HP."%[h.name,dash_speed(h),pb(h)])
		"Stonecunning":
			if not stone_contact(g,h):g.combat_note("Stonecunning needs contact with stone.");return false
			h.stonecunning_rounds=100
		"Large Form":
			var old=h.get("footprint",1);h.footprint=2
			if not g.footprint_clear(g.units.find(h),h.pos,false):h.footprint=old;g.combat_note("Large Form needs a clear 10 ft square.");return false
			h.large_form_previous=old;h.large_form_rounds=100;h.turn_speed+=10;h.remaining+=10
		"Draconic Flight":h.draconic_flight_previous_speed=h.get("fly_speed",h.speed);h.draconic_flight_previous=h.get("flying",false);h.draconic_flight_rounds=100;h.flying=true;h.fly_speed=h.speed
	h[key]=int(h.get(key,0))+1;h.bonus_spent=true
	return true
static func cloud_valid(g,h,p):
	return active(h) and has(h,"Giant Ancestry") and h.get("giant_ancestry","Stone")=="Cloud" and not h.bonus_spent and h.get("giant_used",0)<pb(h) and p!=h.pos and g.distance_ft(h.pos,p)<=30 and g.visible_between(h.pos,p) and g.footprint_clear(g.units.find(h),p,false)
static func cloud_step(g,h,p):
	if not cloud_valid(g,h,p):return
	h.pos=p;h.bonus_spent=true;h.giant_used=h.get("giant_used",0)+1;g.spell_choice=""
	g.combat_note(h.name+" • Cloud’s Jaunt.");g.refresh_combat()
static func extra_on_hit(g,a,t,crit=false):
	var result={"amount":0,"element":"","prone":false}
	if not active(a) or not has(a,"Giant Ancestry") or not a.get("giant_armed",false) or a.get("giant_used",0)>=pb(a):return result
	var giant=a.get("giant_ancestry","Stone")
	if giant not in ["Fire","Frost","Hill"]:return result
	if giant=="Hill" and (t.get("footprint",1)>2 or str(t.get("race","")).begins_with("Huge") or str(t.get("race","")).begins_with("Gargantuan")):return result
	a.giant_armed=false;a.giant_used=a.get("giant_used",0)+1
	if giant=="Hill":t.prone=true;result.prone=true
	else:
		result.amount=g.Magic.dice(g,2 if crit else 1,10 if giant=="Fire" else 6)
		result.element="fire" if giant=="Fire" else "cold"
		if giant=="Frost":
			if t.get("frost_chill_source",-1)<0:t.remaining=maxi(0,int(t.get("remaining",0))-10)
			t.frost_chill_source=g.units.find(a)
	g.combat_note(a.name+" • "+GIANT_NAMES[giant],"damage")
	return result
static func reaction_reduce(g,t,amount):
	if amount<=0 or not active(t) or not has(t,"Giant Ancestry") or t.get("giant_ancestry","Stone")!="Stone" or not t.get("giant_armed",false) or not t.get("reaction",false) or t.get("giant_used",0)>=pb(t):return amount
	t.reaction=false;t.giant_armed=false;t.giant_used=t.get("giant_used",0)+1
	var block=maxi(0,g.rng.randi_range(1,12)+g.mod(t.stats[2]))
	g.combat_note("%s • Stone’s Endurance reduces damage by %d."%[t.name,block])
	return maxi(0,amount-block)
static func storm_retaliation(g,t,attacker):
	if attacker<0 or not active(t) or not has(t,"Giant Ancestry") or t.get("giant_ancestry","")!="Storm" or not t.get("giant_armed",false) or not t.get("reaction",false) or t.get("giant_used",0)>=pb(t):return 0
	if g.distance_ft(t.pos,g.units[attacker].pos)>60:return 0
	t.reaction=false;t.giant_armed=false;t.giant_used=t.get("giant_used",0)+1
	return g.rng.randi_range(1,8)

# The roller is synchronous, so the player explicitly selects a trigger before rolling.
static func inspiration_toggle(g):
	if g.busy or g.finished or g.modal_pending:return
	var h=g.units[g.order[g.turn]]
	if not h.get("heroic_inspiration",false):return
	var choices=[0,5,10,15]
	h.inspiration_threshold=choices[(choices.find(h.get("inspiration_threshold",0))+1)%choices.size()]
	g.refresh_combat()
static func inspiration_die(g,h,die):
	if not h.get("heroic_inspiration",false) or h.get("inspiration_threshold",0)<die:return die
	h.heroic_inspiration=false;h.inspiration_threshold=0
	var replacement=g.rng.randi_range(1,20)
	g.combat_note("%s • Heroic Inspiration rerolls %d → %d."%[h.name,die,replacement],"roll")
	return replacement
static func tinker(h):
	return has(h,"Tinker") or (modern(h) and entry(h).get("base","")=="Gnome" and h.get("species_lineage","Rock Gnome")=="Rock Gnome")
static func device_clock(g):return int(g.campaign.get("dialogue_world",{}).get("minutes",0)) if g.campaign else 0
static func devices(g,h):
	var available=[]
	for device in h.get("clockwork_devices",[]):
		if int(device.get("expires",0))>device_clock(g):available.append(device)
	h.clockwork_devices=available
	return available
static func craft_device(g,h,effect):
	if not tinker(h) or devices(g,h).size()>=3:return false
	if effect not in (["Fire starter"] if has(h,"Tinker") else ["Fire starter","Candle snuffer","Cleaning device"]):return false
	if has(h,"Tinker") and g.party_gold<10:return false
	if has(h,"Tinker"):g.party_gold-=10
	var minutes=60 if has(h,"Tinker") else 10
	if g.campaign:preload("res://dialogue_blackboard.gd").advance(g,minutes)
	h.clockwork_devices.append({"effect":effect,"expires":device_clock(g)+(1440 if has(h,"Tinker") else 480),"hp":1,"ac":5})
	return true
static func activate_device(g,h,index=0):
	var list=devices(g,h)
	if index<0 or index>=list.size():return false
	match list[index].effect:
		"Fire starter":
			if not h.get("pack",[]).any(func(item):return str(item).to_lower().contains("torch") or item=="Explorer pack"):return false
			h.torch_lit=true
		"Candle snuffer":h.torch_lit=false
		"Cleaning device":h.soiled=false
	return true
static func use_device(g):
	if g.busy or g.finished or g.modal_pending:return
	var h=g.units[g.order[g.turn]]
	if h.bonus_spent or not activate_device(g,h):return
	h.bonus_spent=true;g.combat_note(h.name+" activates a clockwork "+devices(g,h)[0].effect.to_lower()+".");g.refresh_combat()
static func utility_ui(g,parent,h):
	if not tinker(h):return
	var panel=VBoxContainer.new();parent.add_child(panel)
	_device_panel(g,panel,h)
static func _device_panel(g,panel,h):
	for child in panel.get_children():panel.remove_child(child);child.queue_free()
	var list=devices(g,h)
	g.label(panel,"Clockwork devices • %d/3"%list.size(),16)
	for effect in (["Fire starter"] if has(h,"Tinker") else ["Fire starter","Candle snuffer","Cleaning device"]):
		var b=g.button(panel,"Build "+effect.to_lower(),func():
			if craft_device(g,h,effect):g.save_guild();_device_panel(g,panel,h))
		b.disabled=list.size()>=3 or (has(h,"Tinker") and g.party_gold<10)
		b.tooltip_text="Spend %s to make a Tiny device (AC 5, 1 HP). %s Touch it as a bonus action to activate. At most three devices. Fire starters require a torch or Explorer pack."%["1 hour and 10 gp" if has(h,"Tinker") else "10 minutes","Lasts 24 hours." if has(h,"Tinker") else "Lasts 8 hours."]
	for i in list.size():
		var row=HBoxContainer.new();panel.add_child(row)
		g.button(row,"Activate "+list[i].effect.to_lower(),func():activate_device(g,h,i);g.save_guild())
		g.button(row,"Dismantle",func():h.clockwork_devices.remove_at(i);g.save_guild();_device_panel(g,panel,h))

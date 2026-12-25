extends RefCounted

# Opt in by spell name, never by the broad tags in the source catalogue.
const LIVE=["Thorn Whip","Ray of Sickness","Ray of Enfeeblement",
"Lesser Restoration","Greater Restoration","Shillelagh", "True Strike", "Chromatic Orb", "Ensnaring Strike", "Grease", "Hideous Laughter", "Searing Smite", "Mirror Image", "Heat Metal", "Blindness/Deafness", "Call Lightning", "Fear", "Slow", "Banishment", "Greater Invisibility", "Wall of Fire", "Fire Shield", "Cloudkill", "Globe of Invulnerability", "Irresistible Dance",
"Hex","Command","Dissonant Whispers","Sleep","Aid","Hold Person","Spike Growth","Dispel Magic","Hypnotic Pattern","Spirit Guardians","Death Ward","Hold Monster",
"Acid Splash","Chill Touch","Sorcerous Burst","Thunderwave","Eldritch Blast","Fire Bolt","Poison Spray","Ray of Frost","Sacred Flame","Shocking Grasp","Starry Wisp","Vicious Mockery",
"Bane","Bless","Burning Hands","Cure Wounds","Divine Favor","Divine Smite","Entangle","Faerie Fire","False Life","Feather Fall","Fog Cloud","Guiding Bolt","Healing Word","Hellish Rebuke","Hunter's Mark","Ice Knife","Inflict Wounds","Longstrider","Mage Armor","Magic Missile","Shield","Shield of Faith",
"Darkness","Misty Step","Moonbeam","Scorching Ray","Shatter","Spiritual Weapon","Web",
"Conjure Animals","Counterspell","Fireball","Haste","Lightning Bolt","Mass Healing Word","Revivify",
"Blight","Dimension Door","Fount of Moonlight","Ice Storm",
"Cone of Cold","Flame Strike","Mass Cure Wounds","Wall of Force","Wall of Stone",
"Chain Lightning","Circle of Death","Disintegrate","Harm","Heal","Spare the Dying"]
# These are offered only by written scene/skill hooks. They never enter
# the generic field buff or enemy debuff branches.
const SCENE=["Druidcraft","Prestidigitation","Minor Illusion","Thaumaturgy","Enthrall","Guidance","Mage Hand","Light","Dancing Lights","Mending","Message","Animal Friendship","Comprehend Languages","Detect Magic","Detect Poison and Disease","Identify","Purify Food and Drink","Speak with Animals","Charm Person","Charm Monster","Calm Emotions","Darkvision","Detect Thoughts","Find Traps","Gentle Repose","Invisibility","Knock","Levitate","Locate Animals or Plants","Locate Object","Pass without Trace","See Invisibility","Silence","Spider Climb","Suggestion","Clairvoyance","Fly","Speak with Dead","Speak with Plants","Tongues","Water Breathing","Water Walk","Arcane Eye","Locate Creature","Legend Lore","Telekinesis","True Seeing"]
const RULES={
"Thorn Whip":"Melee spell attack within 30 ft. 1d6 piercing (2d6 at level 5, 3d6 at level 11). On a hit, optionally pull a Large or smaller target up to 10 ft toward you through clear spaces.",
"Ray of Sickness":"Ranged spell attack: 2d8 poison, +1d8 per higher slot. On a hit, Poisoned until the end of the caster's next turn. Poison immunity is respected.",
"Ray of Enfeeblement":"CON save. Failure: concentration up to 1 minute, disadvantage on Strength D20 Tests and subtract 1d8 from all damage rolls; repeat CON save at each turn end. Success: disadvantage on the next attack before the caster's next turn starts.",
"Druidcraft":"Adventure interaction: weather signs and small natural effects can assist a Survival check (+3 to the next check at this location).",
"Prestidigitation":"Adventure interaction: minor sensory effects and cleaning can assist Sleight of Hand or Performance (+3 to the next check here).",
"Minor Illusion":"Adventure interaction: a small image or sound distracts a witness, assisting a Stealth or Deception check (+3 to the next check here).",
"Thaumaturgy":"Adventure interaction: supernatural voice and signs assist an Intimidation or Performance check (+3 to the next check here).",
"Enthrall":"Adventure interaction: a distracting performance assists a Stealth or Deception check (+3 to the next check here); uses concentration and a spell resource.",
"Lesser Restoration":"Touch a creature to end paralysis, poison, blindness or deafness. Choose one condition.",
"Greater Restoration":"Touch a creature to reverse Strength drain or maximum HP drain. Choose one if both apply. Restoring maximum HP does not refill it.",
"Shillelagh":"Imbue a held Club or Quarterstaff for 1 minute. Use your casting ability and choose force or normal damage. d8 becomes d10 at level 5 and d12 at 11. Letting go ends the spell.",
"True Strike":"Make one weapon attack using your casting ability. Choose radiant or weapon damage. Add 1d6 radiant at level 5, 2d6 at level 11.",
"Chromatic Orb":"Choose one of six damage types. Ranged spell attack for 3d8, +1d8 per higher slot. Matching dice let you leap to a new enemy within 30 ft. One possible leap per slot level.",
"Ensnaring Strike":"After a weapon hit on your turn, spend a bonus action. STR save or restrained for up to 1 minute. Large or larger saves with advantage. 1d6 piercing per slot level at turn start. Athletics action to escape.",
"Grease":"Nonflammable, slippery 10 ft square. Difficult terrain for 1 minute. DEX save or fall prone when it appears, on entry and at turn end.",
"Hideous Laughter":"WIS save or fall prone and become incapacitated. Save again at turn end and with advantage on damage. One additional target per higher slot. Up to 1 minute.",
"Searing Smite":"After a hit with a melee weapon or unarmed strike. Bonus action for 1d6 fire per slot level, repeated at each turn start before a CON save ends the flames. Up to 1 minute.",
"Mirror Image":"Three moving duplicates for 1 minute. When hit, roll a d6 per copy. Any 3+ destroys one copy instead. Blind attackers, Blindsight and Truesight bypass images.",
"Heat Metal":"Heat visible metal gear within 60 ft. 2d8 fire, +1d8 per higher slot. Repeat as a bonus action on later turns. CON save or drop it if possible. Keeping it gives disadvantage on attacks and checks.",
"Blindness/Deafness":"CON save or become blinded or deafened for 1 minute. Repeat save at turn end. Blindness affects attacks and sight. Deafness prevents hearing. One extra target per higher slot.",
"Call Lightning":"Call a strike in a 5 ft radius under a fixed 60 ft storm cloud overhead. DEX save halves 3d10 lightning. +1d10 per higher slot and in a storm outdoors. Repeat as an action for up to 10 minutes.",
"Fear":"WIS save or drop held items and flee using Dash by the safest route. Save again at turn end out of sight of the caster. Up to 1 minute.",
"Slow":"Choose up to six foes. WIS save or half speed, −2 AC and DEX saves, no reactions, one action or bonus action, one attack. Somatic spells may fail. Save again at turn end.",
"Banishment":"CHA save or disappear until concentration ends. After a full minute, Aberrations, Celestials, Elementals, Fey and Fiends stay banished. One extra target per higher slot.",
"Greater Invisibility":"Touch an ally or yourself. Invisible for up to 1 minute, even after attacking and casting. Special senses, revealing light and area effects can still matter.",
"Wall of Fire":"Draw a line up to 60 ft or a ring up to 20 ft across. Choose the hot side. DEX save for half on creation. 5d8 fire on first entry each turn and at turn end in the flames or within 10 ft on the hot side. +1d8 per higher slot.",
"Fire Shield":"For 10 minutes, warm protects against cold and returns 2d8 fire. Chill protects against fire and returns 2d8 cold. Triggers on melee hits from within 5 ft.",
"Cloudkill":"Heavy fog drifts 10 ft away from you each turn. CON save halves 5d8 poison on contact, entry or turn end, once per turn. +1d8 per higher slot. Up to 10 minutes.",
"Globe of Invulnerability":"Stationary 10 ft barrier. Spells of level 5 or lower cast from outside cannot affect the interior for up to 1 minute. Movement and weapons pass through.",
"Irresistible Dance":"WIS save. Success still costs movement through the next turn. Failure charms, consumes movement, imposes disadvantage on attacks and DEX saves and grants advantage to attackers. Spend an action to retry.",
"Hex":"Curse one foe. Each hit you land with an attack roll adds 1d6 necrotic. Choose an ability for disadvantage on checks. After the foe drops, transfer on a later turn for a bonus action. 1/4/8/24 hours at tiers 1/2/3–4/5+.",
"Command":"WIS save or follow your command next turn. Choose Approach, Drop, Flee, Grovel or Halt. One target plus one per higher slot.",
"Dissonant Whispers":"WIS save for half of 3d6 psychic. On failure the target must use an available reaction to flee by the safest route, risking opportunity attacks. +1d6 per higher slot.",
"Sleep":"Choose foes in a 5 ft radius. Failed WIS save incapacitates. A second failure at the end of the next turn puts them to sleep. Damage or an adjacent action wakes them. Up to 1 minute.",
"Aid":"Raise current and maximum HP of up to three allies by 5 for 8 hours, plus 5 per higher slot. Does not stack with itself.",
"Hold Person":"Humanoids only. WIS save or paralyzed for up to 1 minute. Repeat at turn end. Hits from within 5 ft are critical. One additional target per higher slot.",
"Spike Growth":"A 20 ft radius of camouflaged difficult ground. Each 5 ft traveled into or through the spikes deals 2d4 piercing to friend or foe. No save. Up to 10 minutes.",
"Dispel Magic":"Choose a creature or magical effect. End each spell at or below the slot level. For each higher spell, roll a spellcasting ability check against DC 10 + its level.",
"Hypnotic Pattern":"Everyone who sees the pattern in a 30 ft cube must save (WIS) or become charmed, incapacitated and unable to move for up to 1 minute. Damage or an ally’s action ends the effect.",
"Spirit Guardians":"Passable 15 ft aura. Hostile speed is halved inside. WIS save for half of 3d8 on entry, contact or ending a turn inside, once per turn. +1d8 per higher slot. Up to 10 minutes.",
"Death Ward":"For 8 hours the first drop to 0 HP leaves the target at 1 HP instead. Also prevents one instant death effect. The ward is consumed on use.",
"Hold Monster":"WIS save or paralyzed for up to 1 minute. Repeat at turn end. Hits from within 5 ft are critical. One additional creature per higher slot.",
"Chill Touch":"Melee spell attack. Deal 1d10 necrotic and prevent healing until the end of your next turn.","Thunderwave":"Aim a 15 ft cube from your square. CON save for half of 2d8 thunder. A failed save also pushes the creature 10 ft.","Sorcerous Burst":"Choose a damage type. Each 8 rolled adds another d8, up to your spellcasting modifier.","Bless":"Add a fresh d4 to attacks and saves for up to three allies, plus one per higher tier.","Bane":"Charisma save or subtract a fresh d4 from attacks and saves. Three foes plus one per higher tier.","False Life":"Gain 2d4 + 4 temporary HP, plus 5 per higher tier. Does not stack.","Guiding Bolt":"4d6 radiant spell attack. The next attack against the target has advantage through your next turn.","Faerie Fire":"Dexterity save or glow. Attacks against outlined creatures have advantage and hiding fails.","Shield of Faith":"+2 AC while the caster maintains concentration."}
const CONFIG="user://notifications.cfg"
const SPEED=[1.05,.74,.52,.32]
const LABELS=["Leisurely","Classic","Brisk","Rapid"]
static var speed=2
static var text_speed=1
static var damage_dice=true
static var movement_hazards=false
static var opening_banner=false
static var flanking=0
const RATES=[.75,1.0,1.5,2.0,3.0]
const TRACKS=["Heroes","Enemies","Auto-Combat"]
static var tempo=[1,1,2]
static var forms=true
static var pauses=true

static func rate(g,i=-1):
	if g.auto_combat:return RATES[tempo[2]]
	if i<0 and not g.order.is_empty() and g.turn>=0 and g.turn<g.order.size():i=g.order[g.turn]
	if i<0 or i>=g.units.size():return 1.0
	return RATES[tempo[0 if g.units[i].hero else 1]]


static func load_config():
	var c=ConfigFile.new()
	damage_dice=true
	movement_hazards=false
	opening_banner=false
	tempo=[1,1,2]
	forms=true
	pauses=true
	if c.load(CONFIG)==OK:
		for k in 3:tempo[k]=clampi(int(c.get_value("animation",TRACKS[k],tempo[k])),0,RATES.size()-1)
		forms=bool(c.get_value("rules","formation",true))
		pauses=bool(c.get_value("rules","pause",true))
		damage_dice=bool(c.get_value("display","damage_dice",true))
		movement_hazards=bool(c.get_value("display","movement_hazards",false))
		opening_banner=bool(c.get_value("display","opening_banner",false))
		flanking=clampi(int(c.get_value("rules","flanking",0)),0,2)
		speed=clampi(int(c.get_value("display","abilities",2)),0,3)
		text_speed=clampi(int(c.get_value("display","results",1)),0,3)

static func save_config():
	var c=ConfigFile.new()
	for k in 3:c.set_value("animation",TRACKS[k],tempo[k])
	c.set_value("rules","formation",forms)
	c.set_value("rules","pause",pauses)
	c.set_value("rules","flanking",flanking)
	c.set_value("display","abilities",speed)
	c.set_value("display","results",text_speed)
	c.set_value("display","damage_dice",damage_dice)
	c.set_value("display","movement_hazards",movement_hazards)
	c.set_value("display","opening_banner",opening_banner)
	c.save(CONFIG)

static func menu(g,host=null):
	var line=HBoxContainer.new()
	if host==null:
		g.add_child(line)
		line.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		line.grow_horizontal=Control.GROW_DIRECTION_BEGIN
		line.offset_right=-22
		line.offset_top=16
	else:host.add_child(line)
	for name in ["Playtest","Options"]:
		var b=g.button(line,name,open.bind(g,name))
		b.add_theme_font_size_override("font_size",15)
		b.tooltip_text="Review spells awaiting implementation" if name=="Playtest" else "Set flanking, damage dice, movement hazard squares and combat timing"
	return line

static func open(g,name):
	if g.modal_pending:return
	var d=AcceptDialog.new()
	d.title="Ironbound   /   "+name
	d.exclusive=true
	d.ok_button_text="Done"
	g.add_child(d)
	d.visibility_changed.connect(func():
		if not d.visible:d.queue_free())
	var box=g.adventure_scroll(d) if name=="Options" else VBoxContainer.new()
	if name!="Options":d.add_child(box)
	if name=="Options":
		g.label(box,"Flanking",23,Color("#efcd89"))
		var rule=g.Training.select_box(box,["Standard   /   No flanking Advantage","Easy   /   Party flanking only","Classic   /   Both sides can flank"])
		rule.select(flanking)
		rule.item_selected.connect(func(index):
			flanking=index
			save_config()
			if is_instance_valid(g.arena) and g.arena.is_inside_tree():g.refresh_combat())
		g.label(box,"Pack Tactics and class features work in all modes.",15)
		g.label(box,"Combat notifications",23,Color("#efcd89"))
		for kind in ["Monster abilities","Combat result text"]:
			g.label(box,kind,17)
			var sel=g.Training.select_box(box,LABELS)
			sel.select(speed if kind=="Monster abilities" else text_speed)
			sel.item_selected.connect(func(index):
				if kind=="Monster abilities":speed=index
				else:text_speed=index
				save_config())
		g.label(box,"Brisk speeds up enemy turns. The combat log always keeps the full result.",15)
		var toggle=CheckButton.new()
		toggle.name="ShowDamageDice"
		toggle.text="Show damage dice"
		toggle.add_theme_font_size_override("font_size",18)
		toggle.button_pressed=damage_dice
		toggle.toggled.connect(func(enabled):
			damage_dice=enabled
			save_config())
		box.add_child(toggle)
		g.label(box,"Off skips the damage animation. The log still shows every roll and total. Attack and save dice stay visible.",15)
		var hazards=CheckButton.new()
		hazards.name="ShowMovementHazards"
		hazards.text="Show movement hazard squares"
		hazards.add_theme_font_size_override("font_size",18)
		hazards.button_pressed=movement_hazards
		hazards.toggled.connect(func(enabled):
			movement_hazards=enabled
			save_config()
			if is_instance_valid(g.arena):g.arena.queue_redraw())
		box.add_child(hazards)
		g.label(box,"Colored terrain and opportunity-attack warning squares. Off by default. Movement rules and hover details still apply.",15)
		var opening=CheckButton.new()
		opening.name="ShowOpeningBanner"
		opening.text="Show combat-opening banner"
		opening.add_theme_font_size_override("font_size",18)
		opening.button_pressed=opening_banner
		opening.toggled.connect(func(enabled):
			opening_banner=enabled
			save_config())
		box.add_child(opening)
		g.label(box,"Optional large surprise/initiative panel. Off by default; results remain in the combat log.",15)
		g.label(box,"Animation speed",19,Color("#efcd89"))
		var row=HBoxContainer.new()
		box.add_child(row)
		for k in 3:
			var col=VBoxContainer.new()
			col.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			row.add_child(col)
			g.label(col,TRACKS[k],15)
			var pick=g.Training.select_box(col,["0.75×","1×","1.5×","2×","3×"])
			pick.name="Speed"+str(k)
			pick.select(tempo[k])
			pick.item_selected.connect(func(ix):
				tempo[k]=ix
				save_config())
		for k in 2:
			var b=CheckButton.new()
			b.name=["AutoPause","ShowFormations"][k]
			b.text=["Pause Auto-Combat on crises or reinforcements","Arrange party before battles when possible"][k]
			b.button_pressed=pauses if k==0 else forms
			box.add_child(b)
			b.toggled.connect(func(on):
				if k==0:pauses=on
				else:forms=on
				save_config())
		g.popup_safe(d,Vector2i(592,724))
		return
	var pending=[]
	for n in g.Magic.ALL:
		if n not in LIVE and n not in SCENE:pending.append(n)
	pending.sort()
	g.label(box,"Spells awaiting implementation   •   "+str(pending.size()),20,Color("#efcd89"))
	g.label(box,"Unavailable for learning or casting. Switch to adventure spells to see those offered only during relevant scenes.",15)
	var sel=g.Training.select_box(box,["Not implemented","Adventure interactions only","Combat and reactions"])
	var search=LineEdit.new()
	search.placeholder_text="Search by spell, class or school"
	box.add_child(search)
	var list=RichTextLabel.new()
	list.size_flags_vertical=Control.SIZE_EXPAND_FILL
	list.bbcode_enabled=true
	list.selection_enabled=true
	box.add_child(list)
	var draw=func(_value):
		var lines=[]
		for tier in 7:
			var hdr=false
			for n in [pending,SCENE,LIVE][sel.selected]:
				var s=g.Magic.ALL[n]
				var info=n+"    •    "+s.school.capitalize()+"    /    "+", ".join(s.c)
				if s.l!=tier or not search.text.to_lower() in info.to_lower():continue
				if not hdr:lines.append("\n[color=#eacf89][b]"+("Level "+str(tier) if tier else "Cantrips")+"[/b][/color]")
				hdr=true
				lines.append(info)
		list.text="\n".join(lines) if lines else "No matching spells."
		list.scroll_to_line(0)
	sel.item_selected.connect(draw)
	search.text_changed.connect(draw)
	draw.call(0)
	g.popup_safe(d,Vector2i(760,630))

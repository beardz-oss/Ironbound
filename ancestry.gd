extends RefCounted
# Open5e species identifiers and traits, with Ironbound skill adaptations.
const SOURCES={"campaign":"Campaign species","srd-2024":"2024 SRD","srd-2014":"2014 SRD","open5e":"Open5e Originals","toh":"Tome of Heroes"}
const DATA={
"Tabaxi":{"source":"campaign","base":"Tabaxi","skill":"Perception","speed":30,"traits":"Darkvision, Feline Agility, Cat’s Claws (1d6 slashing); climbing uses the map’s normal movement rules","tough":false,"endure":false},
"Dragonborn":{"source": "srd-2024", "base": "Dragonborn", "skill": "Athletics", "speed": 30, "traits": "Draconic Ancestry, Breath Weapon, Damage Resistance, Darkvision, Draconic Flight", "tough": false, "endure": false},
"Dwarf":{"source": "srd-2024", "base": "Dwarf", "skill": "Survival", "speed": 30, "traits": "Darkvision, Dwarven Resilience, Dwarven Toughness, Stonecunning", "tough": true, "endure": false},
"Elf":{"source": "srd-2024", "base": "Elf", "skill": "Perception", "speed": 30, "traits": "Darkvision, Elven Lineage, Fey Ancestry, Keen Senses, Trance", "tough": false, "endure": false},
"Gnome":{"source": "srd-2024", "base": "Gnome", "skill": "Arcana", "speed": 30, "traits": "Darkvision, Gnomish Cunning, Gnomish Lineage", "tough": false, "endure": false},
"Goliath":{"source": "srd-2024", "base": "Goliath", "skill": "Athletics", "speed": 35, "traits": "Giant Ancestry, Large Form, Powerful Build", "tough": false, "endure": false},
"Halfling":{"source": "srd-2024", "base": "Halfling", "skill": "Stealth", "speed": 30, "traits": "Brave, Halfling Nimbleness, Luck, Naturally Stealthy", "tough": false, "endure": false},
"Human":{"source": "srd-2024", "base": "Human", "skill": "Insight", "speed": 30, "traits": "Resourceful, Skillful, Versatile", "tough": false, "endure": false},
"Orc":{"source": "srd-2024", "base": "Orc", "skill": "Intimidation", "speed": 30, "traits": "Adrenaline Rush, Darkvision, Relentless Endurance", "tough": false, "endure": true},
"Tiefling":{"source": "srd-2024", "base": "Tiefling", "skill": "Intimidation", "speed": 30, "traits": "Darkvision, Fiendish Legacy, Otherworldly Presence", "tough": false, "endure": false},
"Dragonborn (2014)":{"source": "srd-2014", "base": "Dragonborn", "skill": "Athletics", "speed": 30, "traits": "Draconic Ancestry, Breath Weapon, Damage Resistance", "tough": false, "endure": false},
"Dwarf (2014)":{"source": "srd-2014", "base": "Dwarf", "skill": "Survival", "speed": 25, "traits": "Darkvision, Dwarven Resilience, Dwarven Combat Training, Tool Proficiency, Stonecunning", "tough": false, "endure": false},
"Dwarf • Hill Dwarf":{"source": "srd-2014", "base": "Dwarf", "skill": "Survival", "speed": 25, "traits": "Darkvision, Dwarven Resilience, Dwarven Combat Training, Tool Proficiency, Stonecunning, Dwarven Toughness", "tough": true, "endure": false},
"Elf (2014)":{"source": "srd-2014", "base": "Elf", "skill": "Perception", "speed": 30, "traits": "Darkvision, Keen Senses, Fey Ancestry, Trance", "tough": false, "endure": false},
"Elf • High Elf":{"source": "srd-2014", "base": "Elf", "skill": "Perception", "speed": 30, "traits": "Darkvision, Keen Senses, Fey Ancestry, Trance, Elf Weapon Training, Cantrip, Extra Language", "tough": false, "endure": false},
"Gnome (2014)":{"source": "srd-2014", "base": "Gnome", "skill": "Arcana", "speed": 25, "traits": "Darkvision, Gnome Cunning", "tough": false, "endure": false},
"Gnome • Rock Gnome":{"source": "srd-2014", "base": "Gnome", "skill": "Investigation", "speed": 25, "traits": "Darkvision, Gnome Cunning, Artificer's Lore, Tinker", "tough": false, "endure": false},
"Half-Elf":{"source": "srd-2014", "base": "Half-Elf", "skill": "Perception", "speed": 30, "traits": "Darkvision, Fey Ancestry, Skill Versatility", "tough": false, "endure": false},
"Half-Orc":{"source": "srd-2014", "base": "Half-Orc", "skill": "Intimidation", "speed": 30, "traits": "Darkvision, Menacing, Relentless Endurance, Savage Attacks", "tough": false, "endure": true},
"Halfling (2014)":{"source": "srd-2014", "base": "Halfling", "skill": "Stealth", "speed": 25, "traits": "Lucky, Brave, Halfling Nimbleness", "tough": false, "endure": false},
"Halfling • Lightfoot":{"source": "srd-2014", "base": "Halfling", "skill": "Stealth", "speed": 25, "traits": "Lucky, Brave, Halfling Nimbleness, Naturally Stealthy", "tough": false, "endure": false},
"Human (2014)":{"source": "srd-2014", "base": "Human", "skill": "Insight", "speed": 30, "traits": "", "tough": false, "endure": false},
"Tiefling (2014)":{"source": "srd-2014", "base": "Tiefling", "skill": "Intimidation", "speed": 30, "traits": "Darkvision, Hellish Resistance, Infernal Legacy", "tough": false, "endure": false},
"Halfling • Stoor Halfling":{"source": "open5e", "base": "Halfling", "skill": "Survival", "speed": 25, "traits": "Lucky, Brave, Halfling Nimbleness, Stoor Hardiness", "tough": false, "endure": false},
"Alseid":{"source": "toh", "base": "Alseid", "skill": "Survival", "speed": 40, "traits": "Darkvision, Alseid Weapon Training, Light Hooves, Quadruped, Woodfriend", "tough": false, "endure": false},
"Catfolk":{"source": "toh", "base": "Catfolk", "skill": "Perception", "speed": 30, "traits": "Darkvision, Cat's Claws, Hunter's Senses", "tough": false, "endure": false},
"Catfolk • Malkin":{"source": "toh", "base": "Catfolk", "skill": "Insight", "speed": 30, "traits": "Darkvision, Cat's Claws, Hunter's Senses, Curiously Clever, Charmed Curiosity", "tough": false, "endure": false},
"Catfolk • Pantheran":{"source": "toh", "base": "Catfolk", "skill": "Acrobatics", "speed": 30, "traits": "Darkvision, Cat's Claws, Hunter's Senses, Hunter's Charge, One With the Wilds", "tough": false, "endure": false},
"Darakhul":{"source": "toh", "base": "Darakhul", "skill": "Intimidation", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace", "tough": false, "endure": false},
"Darakhul • Derro Heritage":{"source": "toh", "base": "Darakhul", "skill": "Arcana", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Calculating Insanity", "tough": false, "endure": false},
"Darakhul • Dragonborn Heritage":{"source": "toh", "base": "Darakhul", "skill": "Intimidation", "speed": 25, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Corrupted Bite", "tough": false, "endure": false},
"Darakhul • Drow Heritage":{"source": "toh", "base": "Darakhul", "skill": "Stealth", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Poison Bite", "tough": false, "endure": false},
"Darakhul • Dwarf Heritage":{"source": "toh", "base": "Darakhul", "skill": "Survival", "speed": 25, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Dwarven Stoutness", "tough": true, "endure": false},
"Darakhul • Elf/Shadow Fey Heritage":{"source": "toh", "base": "Darakhul", "skill": "Perception", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Supernatural Senses", "tough": false, "endure": false},
"Darakhul • Gnome Heritage":{"source": "toh", "base": "Darakhul", "skill": "Arcana", "speed": 25, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Magical Hunger", "tough": false, "endure": false},
"Darakhul • Halfling Heritage":{"source": "toh", "base": "Darakhul", "skill": "Acrobatics", "speed": 25, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Ill Fortune", "tough": false, "endure": false},
"Darakhul • Human/Half-Elf Heritage":{"source": "toh", "base": "Darakhul", "skill": "Insight", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Versatility", "tough": false, "endure": false},
"Darakhul • Kobold Heritage":{"source": "toh", "base": "Darakhul", "skill": "Stealth", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Devious Bite", "tough": false, "endure": false},
"Darakhul • Ravenfolk":{"source": "toh", "base": "Darakhul", "skill": "Perception", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Sudden Bite and Flight", "tough": false, "endure": false},
"Darakhul • Tiefling Heritage":{"source": "toh", "base": "Darakhul", "skill": "Intimidation", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Necrotic Rebuke", "tough": false, "endure": false},
"Darakhul • Trollkin Heritage":{"source": "toh", "base": "Darakhul", "skill": "Survival", "speed": 30, "traits": "Darkvision, Hunger for Flesh, Imperfect Undeath, Powerful Jaw, Sunlight Sensitivity, Undead Resilience, Undead Vitality, Heritage Subrace, Regenerative Bite", "tough": false, "endure": false},
"Derro":{"source": "toh", "base": "Derro", "skill": "Arcana", "speed": 30, "traits": "Superior Darkvision, Eldritch Resilience, Sunlight Sensitivity", "tough": false, "endure": false},
"Derro • Far-Touched":{"source": "toh", "base": "Derro", "skill": "Arcana", "speed": 30, "traits": "Superior Darkvision, Eldritch Resilience, Sunlight Sensitivity, Insanity, Mad Fervor", "tough": false, "endure": false},
"Derro • Mutated":{"source": "toh", "base": "Derro", "skill": "Athletics", "speed": 30, "traits": "Superior Darkvision, Eldritch Resilience, Sunlight Sensitivity, Athletic Training, Otherworldly Influence", "tough": false, "endure": false},
"Derro • Uncorrupted":{"source": "toh", "base": "Derro", "skill": "Insight", "speed": 30, "traits": "Superior Darkvision, Eldritch Resilience, Sunlight Sensitivity, Psychic Barrier, Studied Insight", "tough": false, "endure": false},
"Drow":{"source": "toh", "base": "Drow", "skill": "Stealth", "speed": 30, "traits": "Superior Darkvision, Fey Ancestry, Mind of Steel, Sunlight Sensitivity", "tough": false, "endure": false},
"Drow • Delver":{"source": "toh", "base": "Drow", "skill": "Investigation", "speed": 30, "traits": "Superior Darkvision, Fey Ancestry, Mind of Steel, Sunlight Sensitivity, Rapport with Insects, Specialized Training, Martial Excellence", "tough": false, "endure": false},
"Drow • Fever-Bit":{"source": "toh", "base": "Drow", "skill": "Intimidation", "speed": 30, "traits": "Superior Darkvision, Fey Ancestry, Mind of Steel, Sunlight Sensitivity, Deathly Resilience, Iron Constitution, Near-Death Experience", "tough": false, "endure": false},
"Drow • Purified":{"source": "toh", "base": "Drow", "skill": "Persuasion", "speed": 30, "traits": "Superior Darkvision, Fey Ancestry, Mind of Steel, Sunlight Sensitivity, Innate Spellcasting, Born Leader", "tough": false, "endure": false},
"Erina":{"source": "toh", "base": "Erina", "skill": "Perception", "speed": 25, "traits": "Darkvision, Hardy, Spines, Keen Senses, Digger", "tough": false, "endure": false},
"Gearforged":{"source": "toh", "base": "Gearforged", "skill": "Investigation", "speed": 30, "traits": "Construct Resilience, Construct Vitality, Living Construct, Race Chassis", "tough": false, "endure": false},
"Gearforged • Dwarf Chassis":{"source": "toh", "base": "Gearforged", "skill": "Athletics", "speed": 25, "traits": "Construct Resilience, Construct Vitality, Living Construct, Race Chassis, Always Armed, Remembered Training", "tough": false, "endure": false},
"Gearforged • Gnome Chassis":{"source": "toh", "base": "Gearforged", "skill": "Investigation", "speed": 25, "traits": "Construct Resilience, Construct Vitality, Living Construct, Race Chassis, Mental Fortitude, Quick Fix", "tough": false, "endure": false},
"Gearforged • Human Chassis":{"source": "toh", "base": "Gearforged", "skill": "Investigation", "speed": 30, "traits": "Construct Resilience, Construct Vitality, Living Construct, Race Chassis, Adaptable Acumen, Inspired Ingenuity", "tough": false, "endure": false},
"Gearforged • Kobold Chassis":{"source": "toh", "base": "Gearforged", "skill": "Acrobatics", "speed": 30, "traits": "Construct Resilience, Construct Vitality, Living Construct, Race Chassis, Clutch Aide, Resourceful", "tough": false, "endure": false},
"Minotaur":{"source": "toh", "base": "Minotaur", "skill": "Athletics", "speed": 30, "traits": "Darkvision, Natural Attacks, Charge, Labyrinth Sense", "tough": false, "endure": false},
"Minotaur • Bhain Kwai":{"source": "toh", "base": "Minotaur", "skill": "Athletics", "speed": 30, "traits": "Darkvision, Natural Attacks, Charge, Labyrinth Sense, Strong Back, Wetland Dweller", "tough": false, "endure": false},
"Minotaur • Boghaid":{"source": "toh", "base": "Minotaur", "skill": "Survival", "speed": 30, "traits": "Darkvision, Natural Attacks, Charge, Labyrinth Sense, Highlander, Storied Culture, Wooly", "tough": false, "endure": false},
"Mushroomfolk":{"source": "toh", "base": "Mushroomfolk", "skill": "Survival", "speed": 30, "traits": "Darkvision, Fungoid Form, Hardy Survivor", "tough": false, "endure": false},
"Mushroomfolk • Acid Cap":{"source": "toh", "base": "Mushroomfolk", "skill": "Athletics", "speed": 30, "traits": "Darkvision, Fungoid Form, Hardy Survivor, Acid Cap Resistance, Acid Spores, Clan Athlete", "tough": false, "endure": false},
"Mushroomfolk • Favored":{"source": "toh", "base": "Mushroomfolk", "skill": "Persuasion", "speed": 30, "traits": "Darkvision, Fungoid Form, Hardy Survivor, Blessed Help, Clan Leader, Restful Spores", "tough": false, "endure": false},
"Mushroomfolk • Morel":{"source": "toh", "base": "Mushroomfolk", "skill": "Stealth", "speed": 35, "traits": "Darkvision, Fungoid Form, Hardy Survivor, Adaptable Camouflage, Clan Scout", "tough": false, "endure": false},
"Satarre":{"source": "toh", "base": "Satarre", "skill": "Arcana", "speed": 30, "traits": "Darkvision, A Friend to Death, Keeper of Secrets, Carrier of Rot", "tough": false, "endure": false},
"Shade":{"source": "toh", "base": "Shade", "skill": "Stealth", "speed": 30, "traits": "Darkvision, Ghostly Flesh, Imperfect Undeath, Life Drain, Spectral Resilience, Living Origin", "tough": false, "endure": false},
}
static func entry(n):
	return DATA.get({"High elf":"Elf • High Elf","Small Halfling":"Halfling"}.get(n,n),{})
static func tough(n):return int(entry(n).get("tough",false))
static func summary(n):
	var x=entry(n)
	if x.is_empty():return n
	var info=SOURCES[x.source]+"   •   %d ft   •   +2 %s"%[x.speed,x.skill]
	if x.tough:info+="   •   +1 HP per level"
	if x.endure:info+="   •   Survive a lethal hit at 1 HP once per long rest"
	if x.base=="Halfling":info+="   •   Luck reroll"
	if x.base=="Gnome":info+="   •   Advantage on mental saves"+(" against magic" if x.source=="srd-2014" else "")
	if x.base=="Dragonborn":info+="   •   Choose your breath and resistance on the next page"
	if x.traits!="":info+="\nTrait reference   /   "+x.traits
	return info
static func picker(g,page,on_change: Callable):
	var row=HBoxContainer.new()
	page.add_child(row)
	var sources=OptionButton.new()
	var options=OptionButton.new()
	options.name="Species"
	options.fit_to_longest_item=false
	options.clip_text=true
	options.size_flags_horizontal=3
	row.add_child(sources)
	row.add_child(options)
	for src in SOURCES:sources.add_item(SOURCES[src])
	var info=g.label(page,"",16,Color("#b5dfc6"))
	var pick=func(i):
		var old_species=g.draft.species
		g.draft.species=options.get_item_text(i)
		options.tooltip_text=g.draft.species
		if old_species!=g.draft.species:on_change.call(g.draft.species)
		info.text=summary(g.draft.species)
	var build=func(i):
		options.clear()
		var pos=0
		for n in DATA:
			if DATA[n].source==SOURCES.keys()[i]:
				if n==g.draft.species:pos=options.item_count
				options.add_item(n)
		options.select(pos)
		pick.call(pos)
	sources.select(SOURCES.keys().find(entry(g.draft.species).get("source","srd-2024")))
	sources.item_selected.connect(build)
	options.item_selected.connect(pick)
	build.call(sources.selected)
static func reduce_hit(g,t,damage):
	if t.hero and t.hp>0 and damage>=t.hp and damage<t.hp+t.get("max_hp",t.hp) and not t.get("endured",false) and entry(t.race).get("endure",false):
		t.endured=true
		g.write_log(t.name+" • Relentless Endurance leaves 1 HP.")
		return t.hp-1
	return damage

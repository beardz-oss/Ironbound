extends Control
var tokens = preload("res://tokens.gd").new()
const SiegeHeight=preload("res://siege_height.gd")
const BrynGate=preload("res://campaigns/stormking/bryn_gate.gd")
const TownDefenses=preload("res://campaigns/stormking/defenses.gd")
const Destructibles=preload("res://destructibles.gd")
const ProneNotice=preload("res://prone_notice.gd")
const CreatureCards=preload("res://creature_cards.gd")
const TWO_HANDED = ["Greatsword","Greataxe","Longbow","Shortbow","Greatclub","Light Crossbow"]
const Bag=preload("res://satchel.gd")
const ExtendedSpecies=preload("res://extended_species.gd")
var direct_sunlight=false
const SpeciesCore=preload("res://species_core.gd")
const Origin=preload("res://origin_feats.gd")
const SpeciesUI=preload("res://species_ui.gd")
const TempHP=preload("res://temporary_hp.gd")
const Throws=preload("res://thrown_recovery.gd")
var equipment_view: VBoxContainer
var sheet_summary: Label
var sheet_index: int = -1
var equipment_session_changed: bool = false
var maneuver_button: Button
var escape_button: Button
const Stealth=preload("res://stealth.gd")
const Craft=preload("res://spellcraft.gd")
const Charms=preload("res://enchantments.gd")
const Hazards=preload("res://spell_terrain.gd")
const SpellArt=preload("res://spell_art.gd")
var wall_points=[]
var repeat_button:Button
const Arcana=preload("res://battle_spells.gd")
const ControlMagic=preload("res://spell_conditions.gd")
const Zones=preload("res://spell_areas.gd")
const Unravel=preload("res://unravel.gd")
var stabilize_button:Button
const FirstAid=preload("res://first_aid.gd")
var wake_button:Button
var notice_spikes:Button
const Focus=preload("res://sustained_magic.gd")
const Spirit=preload("res://spiritual_weapon.gd")
var relic_power_button:Button
var spirit_button:Button
var utilize_button:Button
var spell_button: Button
const MapTargets=preload("res://map_targets.gd")
var map_selector
var spell_choice := ""
var spell_menu: AcceptDialog
var spell_payment := "slot"
var modal_pending := false
var slot_level := 1
var slot_cast_this_turn := false
var vines: Dictionary = {}
var fog: Dictionary = {}
var concentration := ""
var concentration_round := 0
var mark_target := -1
var mark_charges := 2
var potion_button: Button
const Potions=preload("res://potions.gd")
var second_wind_button: Button
var action_surge_button: Button
const Arena = preload('res://arena.gd')
var rng := RandomNumberGenerator.new()
var units: Array = []
var terrain: Dictionary = {}
var ground_items: Dictionary = {}
var map_size := Vector2i(12,12)
var map_title := "Ruined Hall"
var arena: Arena
var info: VBoxContainer
var root: VBoxContainer
var count := 3
var roster: Array[String] = ["Goblin","Goblin","Goblin"]
const MONSTERS = {"Giant Centipede": {"kind": "Giant Centipede", "race": "Small Beast", "cr": "1/4", "hp": 4, "max_hp": 4, "ac": 13, "natural_ac": 13, "speed": 30, "stats": [5, 14, 12, 1, 7, 3], "melee": ["Bite", 1, 4, 4, 2], "ranged_attack": [], "traits_list": ["centipede_venom"]}, "Giant Inferno Spider": {"kind": "Giant Inferno Spider", "race": "Large Monstrosity", "cr": "1", "hp": 32, "max_hp": 32, "ac": 14, "natural_ac": 14, "speed": 30, "stats": [14, 14, 12, 2, 11, 4], "melee": ["Flaming Bite", 1, 8, 5, 2], "ranged_attack": [], "traits_list": ["inferno_bite", "burning_web"]}, "Wolf": {"kind": "Wolf", "race": "Medium Beast", "cr": "1/4", "hp": 11, "max_hp": 11, "ac": 12, "natural_ac": 12, "speed": 40, "stats": [14, 15, 12, 3, 12, 6], "melee": ["Bite", 1, 6, 4, 2], "ranged_attack": [], "traits_list": ["pack", "prone"]}, "Giant Rat": {"kind": "Giant Rat", "race": "Small Beast", "cr": "1/8", "hp": 7, "max_hp": 7, "ac": 13, "natural_ac": 13, "speed": 30, "stats": [7, 16, 11, 2, 10, 4], "melee": ["Bite", 1, 4, 5, 3], "ranged_attack": [], "traits_list": ["pack"]}, "Skeleton": {"kind": "Skeleton", "race": "Medium Undead", "cr": "1/4", "hp": 13, "max_hp": 13, "ac": 14, "natural_ac": 14, "speed": 30, "stats": [10, 16, 15, 6, 8, 5], "melee": ["Shortsword", 1, 6, 5, 3], "ranged_attack": ["Shortbow", 1, 6, 5, 3, 80, 320], "traits_list": ["undead"]}, "Zombie": {"kind": "Zombie", "race": "Medium Undead", "cr": "1/4", "hp": 22, "max_hp": 22, "ac": 8, "natural_ac": 8, "speed": 20, "stats": [13, 6, 16, 3, 6, 5], "melee": ["Slam", 1, 6, 3, 1], "ranged_attack": [], "traits_list": ["fortitude"]}, "Bandit": {"kind": "Bandit", "race": "Medium Humanoid", "cr": "1/8", "hp": 11, "max_hp": 11, "ac": 12, "natural_ac": 12, "speed": 30, "stats": [11, 12, 12, 10, 10, 10], "melee": ["Scimitar", 1, 6, 3, 1], "ranged_attack": ["Light Crossbow", 1, 8, 3, 1, 80, 320], "traits_list": []}, "Kobold Warrior": {"kind": "Kobold Warrior", "race": "Small Dragon", "cr": "1/8", "hp": 5, "max_hp": 5, "ac": 12, "natural_ac": 12, "speed": 30, "stats": [7, 15, 9, 8, 7, 8], "melee": ["Dagger", 1, 4, 4, 2], "ranged_attack": ["Sling", 1, 4, 4, 2, 30, 120], "traits_list": ["pack"]}, "Ogre": {"kind": "Ogre", "race": "Large Giant", "cr": "2", "hp": 68, "max_hp": 68, "ac": 11, "natural_ac": 11, "speed": 40, "stats": [19, 8, 16, 5, 7, 7], "melee": ["Greatclub", 2, 8, 6, 4], "ranged_attack": ["Javelin", 2, 6, 6, 4, 30, 120], "traits_list": []}, "Black Bear": {"kind": "Black Bear", "race": "Medium Beast", "cr": "1/2", "hp": 19, "max_hp": 19, "ac": 11, "natural_ac": 11, "speed": 30, "stats": [15, 10, 14, 2, 12, 7], "melee": ["Rend", 1, 6, 4, 2], "ranged_attack": [], "traits_list": ["multi"]}, "Noble": {"kind": "Noble", "race": "Medium Humanoid", "cr": "1/8", "hp": 9, "max_hp": 9, "ac": 15, "natural_ac": 15, "speed": 30, "stats": [11, 12, 11, 12, 14, 16], "melee": ["Rapier", 1, 8, 3, 1], "ranged_attack": [], "traits_list": ["parry"]}, "Dire Wolf": {"kind": "Dire Wolf", "race": "Large Beast", "cr": "1", "hp": 22, "max_hp": 22, "ac": 14, "natural_ac": 14, "speed": 50, "stats": [17, 15, 15, 3, 12, 7], "melee": ["Bite", 1, 10, 5, 3], "ranged_attack": [], "traits_list": ["pack", "prone"]}, "Giant Spider": {"kind": "Giant Spider", "race": "Large Beast", "cr": "1", "hp": 26, "max_hp": 26, "ac": 14, "natural_ac": 14, "speed": 30, "stats": [14, 16, 12, 2, 11, 4], "melee": ["Bite", 1, 8, 5, 3], "ranged_attack": [], "traits_list": ["poison_bite"]}, "Brown Bear": {"kind": "Brown Bear", "race": "Large Beast", "cr": "1", "hp": 34, "max_hp": 34, "ac": 11, "natural_ac": 11, "speed": 40, "stats": [17, 12, 15, 2, 13, 7], "melee": ["Rend", 2, 6, 5, 3], "ranged_attack": [], "traits_list": ["multi"]}, "Bugbear Warrior": {"kind": "Bugbear Warrior", "race": "Medium Fey", "cr": "1", "hp": 27, "max_hp": 27, "ac": 16, "natural_ac": 16, "speed": 30, "stats": [15, 14, 13, 8, 11, 9], "melee": ["Morningstar", 2, 8, 4, 2], "ranged_attack": [], "traits_list": []}, "Hobgoblin Warrior": {"kind": "Hobgoblin Warrior", "race": "Medium Fey", "cr": "1/2", "hp": 11, "max_hp": 11, "ac": 18, "natural_ac": 18, "speed": 30, "stats": [13, 12, 12, 10, 10, 9], "melee": ["Longsword", 1, 8, 3, 1], "ranged_attack": ["Longbow", 1, 8, 3, 1, 150, 600], "traits_list": ["martial"]}, "Orc": {"kind": "Orc", "race": "Medium Humanoid", "cr": "1/2", "hp": 15, "max_hp": 15, "ac": 13, "natural_ac": 13, "speed": 30, "stats": [16, 12, 16, 7, 11, 10], "melee": ["Greataxe", 1, 12, 5, 3], "ranged_attack": ["Javelin", 1, 6, 5, 3, 30, 120], "traits_list": []}, "Ghoul": {"kind": "Ghoul", "race": "Medium Undead", "cr": "1", "hp": 22, "max_hp": 22, "ac": 12, "natural_ac": 12, "speed": 30, "stats": [13, 15, 10, 7, 10, 6], "melee": ["Claw", 2, 4, 4, 2], "ranged_attack": [], "traits_list": []}, "Wight": {"kind": "Wight", "race": "Medium Undead", "cr": "3", "hp": 45, "max_hp": 45, "ac": 14, "natural_ac": 14, "speed": 30, "stats": [15, 14, 16, 10, 13, 15], "melee": ["Longsword", 1, 8, 4, 2], "ranged_attack": ["Longbow", 1, 8, 4, 2, 150, 600], "traits_list": ["multi"]}, "Mimic": {"kind": "Mimic", "race": "Medium Monstrosity", "cr": "2", "hp": 58, "max_hp": 58, "ac": 12, "natural_ac": 12, "speed": 15, "stats": [17, 12, 15, 5, 13, 8], "melee": ["Bite", 1, 8, 5, 3], "ranged_attack": [], "traits_list": []}, "Troll": {"kind": "Troll", "race": "Large Giant", "cr": "5", "hp": 84, "max_hp": 84, "ac": 15, "natural_ac": 15, "speed": 30, "stats": [18, 13, 20, 7, 9, 7], "melee": ["Claw", 2, 6, 7, 4], "ranged_attack": [], "traits_list": ["multi", "regen"]}, "Owlbear": {"kind": "Owlbear", "race": "Large Monstrosity", "cr": "3", "hp": 59, "max_hp": 59, "ac": 13, "natural_ac": 13, "speed": 40, "stats": [20, 12, 17, 3, 12, 7], "melee": ["Rend", 2, 8, 7, 5], "ranged_attack": [], "traits_list": ["multi"]}, "Minotaur": {"kind": "Minotaur", "race": "Large Monstrosity", "cr": "3", "hp": 76, "max_hp": 76, "ac": 14, "natural_ac": 14, "speed": 40, "stats": [18, 11, 16, 6, 16, 9], "melee": ["Gore", 2, 8, 6, 4], "ranged_attack": [], "traits_list": ["prone"]}, "Green Dragon Wyrmling": {"kind": "Green Dragon Wyrmling", "race": "Medium Dragon", "cr": "2", "hp": 38, "max_hp": 38, "ac": 17, "natural_ac": 17, "speed": 30, "stats": [15, 12, 13, 14, 11, 13], "melee": ["Bite", 1, 10, 4, 2], "ranged_attack": [], "traits_list": ["breath"], "fly_speed": 60, "breath_range": 15, "breath_dice": 6, "breath_sides": 6, "breath_dc": 11, "breath_stat": 2, "breath_name": "Poison Breath"}, "Young Red Dragon": {"kind": "Young Red Dragon", "race": "Large Dragon", "cr": "10", "hp": 178, "max_hp": 178, "ac": 18, "natural_ac": 18, "speed": 40, "stats": [23, 10, 21, 14, 11, 19], "melee": ["Rend", 2, 10, 10, 6], "ranged_attack": [], "traits_list": ["multi", "breath"], "fly_speed": 80, "breath_range": 30, "breath_dice": 16, "breath_sides": 6, "breath_dc": 17, "breath_stat": 1, "breath_name": "Fire Breath"}, "Armored Wolf": {"kind": "Armored Wolf", "race": "Medium Beast", "cr": "1/4", "hp": 11, "max_hp": 11, "ac": 13, "natural_ac": 13, "speed": 40, "stats": [14, 15, 12, 3, 12, 6], "melee": ["Bite", 1, 6, 4, 2], "ranged_attack": [], "traits_list": ["pack", "prone"]}, "Wounded Owlbear": {"kind": "Wounded Owlbear", "race": "Large Monstrosity", "cr": "3", "hp": 40, "max_hp": 40, "ac": 13, "natural_ac": 13, "speed": 40, "stats": [20, 12, 17, 3, 12, 7], "melee": ["Rend", 2, 8, 7, 5], "ranged_attack": [], "traits_list": ["multi"]}, "Flame": {"kind": "Flame", "race": "Large Beast", "cr": "2", "hp": 47, "max_hp": 47, "ac": 14, "natural_ac": 14, "speed": 50, "stats": [17, 15, 15, 12, 14, 8], "melee": ["Bite", 1, 6, 5, 3], "ranged_attack": [], "traits_list": ["pack", "prone", "breath"], "breath_range": 15, "breath_dice": 2, "breath_sides": 8, "breath_dc": 13, "breath_stat": 1, "breath_name": "Fire Breath", "breath_line": false}, "Bolt": {"kind": "Bolt", "race": "Large Beast", "cr": "2", "hp": 47, "max_hp": 47, "ac": 14, "natural_ac": 14, "speed": 50, "stats": [17, 15, 15, 12, 14, 8], "melee": ["Bite", 1, 6, 5, 3], "ranged_attack": [], "traits_list": ["pack", "prone", "breath"], "breath_range": 30, "breath_dice": 2, "breath_sides": 8, "breath_dc": 13, "breath_stat": 1, "breath_name": "Lightning Breath", "breath_line": true}}
var selected := -1
var sheet: AcceptDialog
var seed_label: Label
var seed_value := 0
var order: Array = []
var tracker: HBoxContainer
var log_text: RichTextLabel
var turn := 0
var round_no := 1
var busy := false
const HeroPlan=preload("res://hero_plan.gd")
var auto_combat := false
var auto_action_epoch := -1
var deck
const Reports=preload("res://battle_report.gd")
var watch=preload("res://combat_watch.gd").new()
var auto_button: Button
var finished := false
var generation := 0
var turn_label: Label
var end_button: Button
var disengage_button: Button
var attack_button: Button
var dodge_button: Button
var dash_button: Button
var search_button:Button
var hide_button: Button
var targeting := false
var jumping := false
var jump_button: Button
var bonus_status: Label
var swap_button: Button
var prone_button: Button
var log_history := ""
var log_view: AcceptDialog
var other_status: Label
const SOUNDS = {
	"ice_storm":preload("res://audio/ice_storm.wav"),
	"fireball":preload("res://audio/fireball.wav"),
 "burning_web": preload("res://audio/burning_web.wav"),
 "lightning_breath": preload("res://audio/lightning_breath.wav"),
 "fire_breath": preload("res://audio/fire_breath.wav"),
 "poison_breath": preload("res://audio/poison_breath.wav"),
 "fire_bolt": preload("res://audio/fire_bolt.wav"),
 "ray_of_frost": preload("res://audio/ray_of_frost.wav"),
 "shocking_grasp": preload("res://audio/shocking_grasp.wav"),
 "magic_missile": preload("res://audio/magic_missile.wav"),
 "burning_hands": preload("res://audio/burning_hands.wav"),
 "thunderwave": preload("res://audio/thunderwave.wav"),
 "mage_armor": preload("res://audio/mage_armor.wav"),
 "scorching_ray": preload("res://audio/scorching_ray.wav"),
 "shatter": preload("res://audio/shatter.wav"),
 "cure_wounds": preload("res://audio/cure_wounds.wav"),
 "longstrider": preload("res://audio/longstrider.wav"),
 "entangle": preload("res://audio/entangle.wav"),
 "fog_cloud": preload("res://audio/fog_cloud.wav"),
 "hunters_mark": preload("res://audio/hunters_mark.wav"),

 "heal": preload("res://audio/heal.wav"),
 "spell": preload("res://audio/spell.wav"),
 "critical": preload("res://audio/critical.wav"),
 "hit": preload("res://audio/hit.wav"),
 "miss": preload("res://audio/miss.wav"),
 "death": preload("res://audio/death.wav"),
 "footstep": preload("res://audio/footstep.wav"),
 "swing": preload("res://audio/swing.wav"),
 "arrow": preload("res://audio/arrow.wav"),
 "throw": preload("res://audio/throw.wav"),
 "bell": preload("res://audio/quest_complete.wav")
}
func play_sound(kind: String):
	if not sound.effects: return
	var player := AudioStreamPlayer.new()
	player.stream = SOUNDS[kind]
	player.volume_db = -12.0 if kind == "footstep" else -5.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

var rogue_buttons: Array[Button] = []
var turn_stamp: int = 0
var active_summary: Label
var class_box: VBoxContainer
var action_status: Label
var heroes := [
	{'name':'Durgan Ironveil','race':'Dwarf','background':'Soldier','stats':[16,12,16,10,13,8],'hp':34,'ac':19,'speed':25,'style':'Defense','weapon':'Longsword +5, 1d8+3 slashing','gear':'Chain mail, shield, longsword, explorer pack','skills':'Athletics +5, Intimidation +1, Perception +3, Survival +3','traits':'Darkvision 60 ft.; Dwarven Resilience; Dwarven Toughness; Stonecunning (exploration pending)'},
	{'name':'Kaelen Stormward','race':'Human','background':'Sage','stats':[8,14,14,17,12,10],'hp':20,'ac':12,'speed':30,'style':'Evocation','weapon':'Dagger +4, 1d4+2 piercing','gear':'Dagger, spellbook, arcane focus','skills':'Arcana +7, History +5, Investigation +5, Insight +3','traits':'Resourceful; Skillful; Versatile (origin feat pending)'},
	{'name':'Sylas Thornbrook','race':'High elf','background':'Outlander','stats':[10,17,14,12,13,8],'hp':28,'ac':15,'speed':30,'style':'Archery','weapon':'Rapier +5, 1d8+3 piercing; longbow +7','gear':'Studded leather, longbow, rapier, 20 arrows','skills':'Perception +3, Athletics +2, Survival +3, Acrobatics +5, Insight +3','traits':'Darkvision 60 ft.; Fey Ancestry; Trance; Minor Illusion cantrip'},
	{'name':'Pippa Quickshadow','race':'Small Halfling','background':'Criminal','stats':[8,17,14,12,13,10],'hp':24,'ac':15,'speed':30,'style':'Thief','weapon':'Shortsword +5, 1d6+3 piercing','gear':'Studded leather, shortsword, daggers, shortbow','skills':'Stealth +7, Sleight of Hand +7, Acrobatics +5, Perception +3, Investigation +3, Deception +2','traits':'Luck; Brave; Halfling Nimbleness and Naturally Stealthy (reference only)'}]
func load_adventure_font(bold: bool = false) -> Font:
	# Load the user's locally installed Dalelands Uncial font; no font is bundled.
	var preferred: String = "dalelandsuncialbold-" if bold else "dalelandsuncial-"
	for folder in ["res://", "res://fonts/"]:
		if not DirAccess.dir_exists_absolute(folder): continue
		for filename in DirAccess.get_files_at(folder):
			if not filename.to_lower().begins_with(preferred) or not filename.to_lower().ends_with(".ttf"): continue
			var path: String = folder + filename
			if ResourceLoader.exists(path):
				var imported := load(path) as Font
				if imported != null: return imported
			var raw := FontFile.new()
			if raw.load_dynamic_font(path) == OK: return raw
	if bold: return load_adventure_font(false)
	return ThemeDB.fallback_font

const Folio=preload("res://folio.gd")
const SceneScroll=preload("res://scene_scroll.gd")
var heading_font: Font

var sound=preload("res://soundscape.gd").new()
const Delve=preload("res://delve/run.gd")
var delve_setup=false

const Relics=preload("res://overworld/relics.gd")

func _ready():
	Relics.install(self)
	Delve.Loot.install(self)
	Catalogue.load_config()
	get_tree().auto_accept_quit=false
	add_child(sound)
	rng.randomize()
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	var theme_new := Theme.new()
	theme_new.default_font_size = 14
	var adventure_font: Font = load_adventure_font()
	heading_font = load_adventure_font(true)
	theme_new.set_font("font", "Label", adventure_font)
	theme_new.set_font("font", "Button", adventure_font)
	theme_new.set_font("font", "CheckBox", adventure_font)
	theme_new.set_font("font", "CheckButton", adventure_font)
	theme_new.set_font("font", "OptionButton", adventure_font)
	theme_new.set_font("font", "TabContainer", adventure_font)
	theme = Folio.apply(theme_new)
	load_modules()
	load_guild()
	show_start()
func reset_ui(menu:=false,creating:=false):
	if MapTargets.active(self):map_selector.finish(false)
	resume_view={}
	Engine.max_fps=60
	OS.low_processor_usage_mode=false
	OS.low_processor_usage_mode_sleep_usec=6900
	auto_combat = false
	watch.reason=""
	modal_pending = false
	generation += 1
	busy = false
	targeting = false
	for child in get_children():
		if child==sound: continue
		remove_child(child)
		child.queue_free()
	var bg=preload("res://vista.gd").new()
	bg.scene_id=3 if adventure_battle else (int(rules().get("background",2)) if in_exploration else 0)
	if creating:sound.change(sound.CREATION)
	elif in_exploration and not campaign.is_empty():
		sound.location(campaign)
	elif not adventure_battle and not skirmish.active:sound.change(13 if menu else 22)
	add_child(bg)
	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ['left','right','top','bottom']: margins.add_theme_constant_override('margin_'+side,16)
	add_child(margins)
	root = VBoxContainer.new()
	root.clip_contents = true
	root.add_theme_constant_override('separation',5)
	margins.add_child(root)
func label(parent: Node, value: String, font_size := 17, color := Color('#e6e0d2')) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override('font_size',font_size)
	if font_size >= 22 and heading_font != null: l.add_theme_font_override('font',heading_font)
	l.add_theme_color_override('font_color',Folio.text_color(parent,color,font_size))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	if parent is HBoxContainer:
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 80
		l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l
var decision_snapshot=PackedByteArray()
var decision_frame=-1
func button(parent: Node, title: String, callback: Callable) -> Button:
	var b: Button = preload("res://trait_chip.gd").new()
	b.text = title
	b.tooltip_text={
		"Expand":"Open the full combat log, including dice and damage.",
		"Restart from map":"Return to the choice or step that led to this encounter.",
		"Rules":"Browse the offline rules and spell reference.",
		"Journal":"Browse locations, discoveries, next steps and the journey log.",
		"Field magic":"Choose a conscious caster and a prepared spell with a valid target.",
		"Prepare Spells":"Choose which spells to ready at the next long rest.",
		"Short Rest":"Spend Hit Dice to heal and recover short-rest abilities.",
		"Long Rest":"Prepare spells and recover health, spell slots and class resources.",
		"Begin night watch":"Commit to camp. Spells and resources refresh at dawn, after any interruption.",
		"Travel":"Follow a road to an adjoining location.",
		"Save & Main Menu":"Save this party and its current position, then return to the title screen.",
		"Prophecy":"Read your party’s clues and recorded deeds.",
		"Cast Spell":"Browse prepared spells and choose a casting level.",
		"Prepare visible":"Prepare all spells matching this filter.",
		"Clear visible":"Uncheck all spells matching this filter."
	}.get(title,"")
	b.pressed.connect(sound.cue.bind("select"))
	if in_exploration:b.pressed.connect(Journeys.mark.bind(self,true))
	b.pressed.connect(func():
		var meth=callback.get_method()
		if meth=="toggle_prone" or meth=="request_end_turn":callback.call()
		elif meth=="toggle_attack" and ProneNotice.prompt(self,"attack"):pass
		elif meth in ["dash","disengage","dodge","hide_action","toggle_jump"] and ProneNotice.prompt(self,"action"):pass
		else:callback.call())
	if parent is HBoxContainer: b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(b)
	return b
func popup_safe(window: Window, desired: Vector2i = Vector2i(720, 520), margin_ratio: float = 0.90):
	var view: Vector2 = get_viewport_rect().size
	var width: int = mini(int(desired.x), int(view.x * margin_ratio))
	var height: int = mini(int(desired.y), int(view.y * margin_ratio))
	window.popup_centered(Vector2i(width, height))
func center_menu() -> VBoxContainer:
	var center := CenterContainer.new()
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(center)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 520
	box.add_theme_constant_override('separation',14)
	center.add_child(box)
	return box
const Ancestry=preload("res://ancestry.gd")
const Field=preload("res://field_magic.gd")
const SpellsInScene=preload("res://scene_magic.gd")
const Heritage=preload("res://heritage.gd")
const Surge=preload("res://surges.gd")
const BoyzTraits=preload("res://boyz_traits.gd")
const NewPaths=preload("res://new_paths.gd")
const Paths=preload("res://paths.gd")
const Catalogue=preload("res://catalogue.gd")
const Reactions=preload("res://interrupts.gd")
const Triggers=preload("res://triggers.gd")
const Durations=preload("res://durations.gd")
const Impact=preload("res://impact.gd")
const Wild=preload("res://wild.gd")
const Grove=preload("res://grove.gd")
const Feral=preload("res://feral.gd")
const Trail=preload("res://trail.gd")
const Kit=preload("res://kit.gd")
const Magic=preload("res://grimoire.gd")
const CLASSES=Kit.NAMES
var kit_button:Button
var technique:Button
const Progress=preload("res://progression.gd")
const XP_LEVELS = [0,300,900,2700,6500,14000,23000,34000,48000,64000,85000,100000]
const Modules=preload("res://modules.gd")
const Journeys=preload("res://journeys.gd")
var journey_id=""
var journey_label=""
var drivers={}
var module_errors=[]

func driver():
	return drivers.get(campaign.get("module",""))
func rules()->Dictionary:
	var config=active_module().get("rules",{})
	var result=config.duplicate()
	if campaign.has("options"):result.merge(campaign.options,true)
	# Existing saves may still contain the old milestone choice. North always uses earned XP.
	if campaign.get("module","")=="stormking":
		result.progression="xp"
		result.bounty=config.get("bounty",{})
		result.story_percent=clampi(int(result.get("story_percent",100)),0,100)
		result.story_cap_percent=10
		result.story_cap_per_hero=true
	return result
func world_mode()->bool:
	return active_module().get("driver","")=="world"
func foe_data(kind:String)->Dictionary:
	if adventure_battle and active_module().get("foes",{}).has(kind):return active_module().foes[kind]
	if MONSTERS.has(kind):return MONSTERS[kind]
	for m in modules.values():
		if kind in m.get("foes",{}):return m.foes[kind]
	return {}
var guild: Array = []
var party_ids: Array = []
var templates: Array = []
var next_id: int = 1
var guild_status := ""
var spell_reference_index: int = -1
var concentration_owner: int = -1

func class_index(idx: int) -> int:
	if idx < 0 or idx >= units.size() or not units[idx].hero: return -1
	return CLASSES.find(str(units[idx].get("class","Fighter")))
func hero_level(idx: int) -> int:
	return int(units[idx].get("level",1))
func caster_index() -> int:
	return spell_reference_index if spell_reference_index >= 0 else int(order[turn])
func wizard_bonus() -> int:
	return Progress.pb(hero_level(caster_index()))+mod(units[caster_index()].stats[3])
func ranger_dc() -> int:
	return 8+Progress.pb(hero_level(caster_index()))+mod(units[caster_index()].stats[4])
func make_record(template: int, name_text: String, species: String, stats: Array) -> Dictionary:
	var h: Dictionary = templates[[0,1,2,3,0,3,0,2,3,0,1,1][template]].duplicate(true)
	h.merge({"id":next_id,"name":name_text,"race":species,"class":CLASSES[template],"level":1,"xp":0,"stats":stats.duplicate(),"speed":30,"hp":Kit.DIE[template]+mod(int(stats[2]))+Ancestry.tough(species)},true)
	h.max_hp = h.hp
	h.style=Kit.STYLE[template]
	if template==7:h.primal="Warden"
	h.subclass = ""
	h.equipment = {"Headgear":"","Cloak":"","Armor":Kit.ARMOR[template],"Gloves":"","Footwear":"Travel boots","Amulet":"","Ring 1":"","Ring 2":"","Main hand":Kit.MELEE[template],"Off hand":"Shield" if template in [0,6,7,9] else "","Instrument":""}
	h.pack = [["Javelin","Explorer pack"],["Light Crossbow","Spellbook","Arcane focus","Explorer pack"],["Longbow","20 arrows","Explorer pack"],["Shortbow","20 arrows","Dagger","Dagger","Explorer pack"]][template] if template<4 else [Kit.RANGED[template],"Explorer pack"]
	if template==7:h.pack.append("Quarterstaff")
	h.ac = 19 if template == 0 else (10 if template == 1 else 11)+mod(int(stats[1]))
	h.skills=", ".join(CREATOR_SKILLS[template].slice(0,2))
	h.weapon=Kit.MELEE[template]
	h.gear=", ".join(h.pack)
	restore_resources(h,true)
	recalc_record_ac(h)
	h.traits=Ancestry.summary(species)
	h.speed=Ancestry.entry(species).get("speed",30)
	SpeciesCore.init(h)
	if ExtendedSpecies.has(h,"Dwarven Stoutness"):h.stoutness_applied=true
	if ExtendedSpecies.supported(h):h.speed=ExtendedSpecies.speed(h)
	ExtendedSpecies.ensure(h)
	Origin.ensure(h)
	Magic.init_list(self,h)
	next_id += 1
	h.token=tokens.Doll.encode(tokens.Doll.randomize_look(species,CLASSES[template]))
	return h
var party_gold: float = 0.0
var adventure_history: Array = []

var shared_storage: Array = []
var home_shop: bool = false
var modules: Dictionary = {}
var shop_character: int = -1

func save_guild()->bool:
	return Journeys.put(self)
func load_guild():
	Journeys.load_current(self)

const Friends=preload("res://fellowship.gd")
func guild_find(id: int) -> Dictionary:
	if id<=-100:return Friends.find(self,id)
	for h in guild:
		if int(h.id) == id: return h
	return {}
var has_journey:=false
var resume_view:Dictionary={}
var skirmish=preload("res://skirmish.gd").new()
func show_start():
	sound.stop_prophecy()
	Journeys.forget(self)
	skirmish.restore(self)
	in_exploration=false
	adventure_battle=false
	archive_completed()
	if modules.is_empty():load_modules()
	reset_ui(true)
	Engine.max_fps=30
	OS.low_processor_usage_mode=true
	OS.low_processor_usage_mode_sleep_usec=33333
	get_child(1).title_art=true
	Catalogue.menu(self)
	var left:=MarginContainer.new()
	left.add_theme_constant_override("margin_left",75)
	left.size_flags_vertical=Control.SIZE_EXPAND_FILL
	root.add_child(left)
	var box:=VBoxContainer.new()
	box.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	box.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	box.custom_minimum_size.x=480
	box.add_theme_constant_override("separation",12)
	left.add_child(box)
	label(box,"IRONBOUND",54,Color("#e7c783")).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(box,"A D V E N T U R E    E N G I N E      /      5.1.18",15).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(Folio.Ornament.new())
	button(box,"Dungeon Delve",Delve.menu.bind(self)).custom_minimum_size.y=52
	button(box,"SUMMON THE BOYZ",preload("res://boyz.gd").summon.bind(self)).custom_minimum_size.y=52
	var start:=button(box,"Start New Adventure",request_new)
	var premade:=button(box,"Premade Heroes — 4 random adventurers",preload("res://premade_party.gd").create.bind(self))
	var onward:=button(box,"Journey Onward",continue_adventure)
	onward.disabled=not has_journey
	var info:="No saved journey"
	if has_journey:
		info="Adventurers’ Guild   •   %d / 4 active"%party_ids.size()
		if not campaign.is_empty():
			info=module_title()+"   •   "+str(current_node().get("name",campaign.location))
			if campaign.has("battle"):info+="   /   In combat"
	if has_journey:info=journey_label.left(23)+"   /   "+info
	label(box,info,16,Color("#ffe1a8")).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var playtests:=button(box,"Playtest Town Defenses",show_defense_playtest)
	playtests.tooltip_text="Jump into the Bryn Shander, Goldenfields or Triboar set-piece assaults."
	var runs:=button(box,"Saved Journeys",Journeys.library.bind(self))
	var leave:=button(box,"Exit Game",exit_game)
	var random_button=button(box,"RANDOM ENCOUNTER",skirmish.launch.bind(self))
	box.move_child(random_button,leave.get_index())
	random_button.disabled=party_ids.is_empty() or not FileAccess.file_exists("res://creatures.txt")
	random_button.tooltip_text="Battle with copies of your active party. Any threat, no rewards or saved losses." if not random_button.disabled else "Add adventurers to your active party and install creatures.txt."
	for b in [start,premade,onward,playtests,runs,leave,random_button]:
		b.custom_minimum_size.y=52
		b.add_theme_font_size_override("font_size",20)
	color_action(onward if has_journey else start,Color("#76562f"))
	(onward if has_journey else start).grab_focus()

func show_defense_playtest():
	reset_ui(true)
	var page:=adventure_scroll(root)
	var f:=book_frame(page,Color("#253b30"))
	label(f,"TOWN DEFENSE PLAYTESTS",32,Color("#e7c783")).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(f,"Jump straight into a set-piece assault. Uses your active party (or a fresh premade party) with the town's full defenders. No journey progress is saved.",16).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var rows=[
		["defend_bryn_shander","Bryn Shander -- The Snowy Gate","Frost giants + winter wolves batter the southwest gate. Watchmen hold the towers; leaders charge on breach. Kill Drufi and watch the rout flee south.","bryn_shander"],
		["defend_goldenfields","Goldenfields -- The Orchard Raid","Goblins launch over the orchard, giants arrive in round 3. Break the hucker/loader crew to stop the launches.","goldenfields"],
		["defend_triboar","Triboar -- The Caravan Dig","Fire giants excavate the Vonindod fragment. Drive both giants to 81 HP before the dig completes (8-10 actions).","triboar"]]
	for row in rows:
		var b:=button(f,row[1],launch_defense_playtest.bind(row[0],row[3]))
		b.custom_minimum_size.y=54
		b.tooltip_text=row[2]
		label(f,row[2],14,Color("#b8c5ca"))
	button(f,"Back",show_start)
func launch_defense_playtest(room:String,city:String):
	# Sandbox set-piece: fresh stormking campaign shell, full-strength party,
	# prepared defenses (works+watch) so Bryn gate is 240HP and guards muster.
	if campaign.get("module","")!="stormking":
		reset_play_state()
		if party_ids.is_empty():
			if not preload("res://premade_party.gd").fill_empty(self):return
		campaign={"party":party_ids.duplicate(),"module":"stormking","location":city,"visited":[city],"flags":{},"journal":[],"dropped":{},"shop":{},"days":1,"deeds":{},"scouted":{}}
		if modules.is_empty():load_modules()
		var m:Dictionary=modules.get("stormking",{})
		if not m.is_empty():campaign.merge(m.get("initial",{}).duplicate(true))
		for h in adventure_members():
			if not h.has("hit_dice"):h.hit_dice=int(h.get("level",1))
			if not h.has("dead"):h.dead=false
			restore_resources(h,true)
			if int(h.get("hp",0))<=0:h.hp=int(h.get("max_hp",1))
		campaign.location=city
		set_flag("scene/welcome_"+city)
		set_flag("defense_prep/"+city+"/works")
		set_flag("defense_prep/"+city+"/watch")
		campaign["playtest_defense"]=room
	launch_module_encounter(room)
func remember_view(type:String,key:String):
	resume_view={"type":type,"key":key,"location":campaign.location}

func request_new():
	fresh_start()

func fresh_start():
	reset_play_state()
	journey_id=Journeys.allocate()
	journey_label="Journey %02d"%(Journeys.ids().size()+1)
	has_journey=false
	save_guild()
	show_party()

func reset_play_state():
	delve_setup=false
	sound.stop_prophecy()
	Journeys.forget(self)
	generation+=1
	in_exploration=false
	adventure_battle=false
	finished=false
	encounter_parley_accepted=false
	encounter_parley_offered=false
	resume_view={}
	show_data_exploration_map_only=false
	guild=[]
	party_ids=[]
	heroes=templates.duplicate(true)
	next_id=1
	campaign={}
	shared_storage=[]
	adventure_history=[]
	party_gold=0
	shop_character=-1
	home_shop=false
	guild_status=""
	exploration_message=""
	draft={}
	units=[]
	order=[]
	terrain={}
	ground_items={}
	objectives=null
	log_history=""
	module_encounter=""
	roster=["Goblin","Goblin","Goblin"]

func show_party():
	archive_completed()
	if not campaign.is_empty():
		show_start()
		return
	var valid_ids: Array = []
	for id in party_ids:
		if valid_ids.size() < 4 and not valid_ids.has(int(id)) and not guild_find(int(id)).is_empty(): valid_ids.append(int(id))
	party_ids = valid_ids
	in_exploration=false
	adventure_battle=false
	reset_ui()
	Hall.home(self)
func start_test_setup():
	adventure_battle = false
	heroes.clear()
	for id in party_ids:
		var h := guild_find(int(id))
		if not h.is_empty(): heroes.append(h.duplicate(true))
	if heroes.size() >= 1 and heroes.size() <= 4: show_enemies()
const CREATOR_ARRAYS = [[15,13,14,8,12,10],[8,13,14,15,12,10],[10,15,13,8,14,12],[8,15,14,12,13,10], [15,14,13,8,12,10],[8,14,13,12,10,15],[13,10,14,8,15,12],[8,14,13,12,15,10],[10,15,13,8,14,12],[15,10,13,8,12,14],[8,14,13,12,10,15],[8,14,13,12,10,15]]
const CREATOR_SKILLS = [["Acrobatics","Animal Handling","Athletics","History","Insight","Intimidation","Perception","Persuasion","Survival"],["Arcana","History","Insight","Investigation","Medicine","Nature","Religion"],["Animal Handling","Athletics","Insight","Investigation","Nature","Perception","Stealth","Survival"],["Acrobatics","Athletics","Deception","Insight","Intimidation","Investigation","Perception","Persuasion","Sleight of Hand","Stealth"],["Animal Handling", "Athletics", "Intimidation", "Nature", "Perception", "Survival"], ["Acrobatics", "Animal Handling", "Arcana", "Athletics", "Deception", "History", "Insight", "Intimidation", "Investigation", "Medicine", "Nature", "Perception", "Performance", "Persuasion", "Religion", "Sleight of Hand", "Stealth", "Survival"], ["History", "Insight", "Medicine", "Persuasion", "Religion"], ["Animal Handling", "Arcana", "Insight", "Medicine", "Nature", "Perception", "Religion", "Survival"], ["Acrobatics", "Athletics", "History", "Insight", "Religion", "Stealth"], ["Athletics", "Insight", "Intimidation", "Medicine", "Persuasion", "Religion"], ["Arcana", "Deception", "Insight", "Intimidation", "Persuasion", "Religion"], ["Arcana", "Deception", "History", "Intimidation", "Investigation", "Nature", "Religion"]]
const CREATOR_BG = preload("res://backgrounds.gd").DATA
const ABILITY_NAMES = ["Strength","Dexterity","Constitution","Intelligence","Wisdom","Charisma"]
var draft: Dictionary = {}
var creator_step: int = 0
var selected_score: int = -1
func create_character(replacing:int=-1):
	draft = {"name":"","class_id":0,"species":"Human","scores":CREATOR_ARRAYS[0].duplicate(),"background":"Soldier","boost":0,"minor":2,"skills":[],"expertise":[]}
	draft.token=tokens.Doll.encode(tokens.Doll.randomize_look(draft.species,CLASSES[0]))
	if replacing>=0:draft.replace_id=replacing
	creator_step = 0
	selected_score = -1
	creator_screen()
func creator_pick_class(ci: int):
	draft.erase("initial_magic")
	draft.class_id = ci
	var look=tokens.Doll.decode(draft.get("token",""))
	if not look.is_empty():
		var style=tokens.Doll.class_style(CLASSES[ci]);look.headwear=style[0];look.outfit=style[1];look.gear=style[2];draft.token=tokens.Doll.encode(look)
	draft.scores = CREATOR_ARRAYS[ci].duplicate()
	draft.background = ["Soldier","Sage","Soldier","Criminal","Soldier","Acolyte","Acolyte","Acolyte","Soldier","Soldier","Acolyte","Acolyte"][ci]
	var allowed: Array = CREATOR_BG[draft.background][0]
	var ranked: Array = allowed.duplicate()
	ranked.sort_custom(func(a,b): return int(draft.scores[a]) > int(draft.scores[b]))
	draft.boost = ranked[0]
	draft.minor = ranked[1]
	draft.skills = []
	draft.expertise = []
	selected_score = -1
	creator_screen()
func creator_swap(i: int):
	if selected_score == -1: selected_score = i
	else:
		var old: int = draft.scores[i]
		draft.scores[i] = draft.scores[selected_score]
		draft.scores[selected_score] = old
		selected_score = -1
	creator_screen()
func creator_toggle(key: String,value: String,limit: int,checked: bool):
	var values: Array = draft[key]
	if checked and values.size() < limit and not values.has(value): values.append(value)
	if not checked: values.erase(value)
	if key == "skills": draft.expertise = []
	creator_screen()
func creator_final_stats() -> Array:
	var scores: Array = draft.scores.duplicate()
	scores[int(draft.boost)] += 2
	scores[int(draft.minor)] += 1
	return scores
func creator_all_skills() -> Array:
	var skills: Array = CREATOR_BG[draft.background][1].duplicate()
	for sk in draft.skills:
		if not skills.has(sk): skills.append(sk)
	return skills
func creator_next():
	if creator_step < 4:
		creator_step += 1
		creator_screen()
		return
	var initial=Training.initial(self,draft.class_id)
	if Kit.caster(initial) and not Training.valid_start(self,initial):return
	var h := make_record(int(draft.class_id),str(draft.name).strip_edges(),str(draft.species),creator_final_stats())
	SpeciesCore.apply_draft(self,h)
	ExtendedSpecies.apply_draft(self,h)
	if draft.has("origin_preview"):Origin.copy_choices(draft.origin_preview,h)
	if Heritage.drake(self,h):h.dragon=draft.get("dragon","Red")
	if Wild.druid(h):
		h.primal=initial.primal
		if h.primal=="Magician":
			h.equipment["Main hand"]="Dagger"
			h.weapon="Dagger"
	if Kit.caster(h):
		h.prepared=draft.initial_magic[0]+draft.initial_magic[1]
		if Kit.index(h)==1:h.wizard_book=draft.initial_magic[1]+draft.initial_magic[2]
		h.picked_spells=true
	h.token = tokens.choice(draft)
	h.background = draft.background
	h.origin_feat = CREATOR_BG[draft.background][2]
	h.tool_proficiency = CREATOR_BG[draft.background][3]
	Origin.ensure(h)
	h.standard_array = draft.scores.duplicate()
	var skills: Array = creator_all_skills()
	for i in range(skills.size()):
		if draft.expertise.has(skills[i]): skills[i] += " (Expertise)"
	h.skills = ", ".join(PackedStringArray(skills))
	recalc_record_ac(h)
	Carry.fit_record(self,h)
	guild.append(h)
	if draft.has("replace_id"):
		Records.replace(self,draft.replace_id,h.id)
		return
	if party_ids.size()<4:party_ids.append(h.id)
	save_guild()
	show_party()
func creator_screen():
	reset_ui(false,true)
	Folio.creation(self)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation",10)
	scroll.add_child(page)
	var footer := HBoxContainer.new()
	root.add_child(footer)
	button(footer,"Cancel",show_exploration if draft.has("replace_id") else show_party)
	var back := button(footer,"Back",func(): creator_step -= 1; creator_screen())
	back.disabled = creator_step == 0
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	var next := button(footer,"Finish & Save" if creator_step == 4 else "Next →",creator_next)
	next.custom_minimum_size = Vector2(180,44)
	color_action(next,Color("#73512a"))
	if creator_step>0:
		page=book_frame(page,Color("#25393d"))
	var ci: int = draft.class_id
	match creator_step:
		0:
			var layout := HBoxContainer.new()
			layout.add_theme_constant_override("separation",16)
			page.add_child(layout)
			var identity := book_frame(layout,Color("#263b43"))
			Folio.paper(identity)
			var gallery := book_frame(layout,Color("#1e333f"))
			var picker = tokens.Picker.new()
			gallery.add_child(picker)
			draft.token = tokens.choice(draft)
			picker.setup(self,CLASSES[ci],draft.token,draft.species)
			picker.chosen.connect(func(key): draft.token = key)
			label(identity,"Name",18)
			var name_edit := LineEdit.new()
			name_edit.text = draft.name
			name_edit.placeholder_text = "Character name"
			name_edit.max_length = 40
			identity.add_child(name_edit)
			next.disabled = str(draft.name).strip_edges().is_empty()
			name_edit.text_changed.connect(func(value): draft.name = value; next.disabled = value.strip_edges().is_empty())
			label(identity,"Class",18)
			var classes := OptionButton.new()
			for c in CLASSES: classes.add_item(c)
			classes.name = "Profession"
			classes.select(ci)
			identity.add_child(classes)
			classes.item_selected.connect(creator_pick_class)
			label(identity,Kit.STYLE[ci]+"   /   Level 3 • "+" or ".join(Paths.PAIRS[ci]),16)
			if ci==7:
				label(identity,"Primal Order",17)
				var primal=Training.select_box(identity,["Warden","Magician"])
				primal.select(int(draft.get("primal","Warden")=="Magician"))
				primal.item_selected.connect(func(j):
					draft.primal=["Warden","Magician"][j]
					draft.erase("initial_magic"))
				label(identity,"Warden trains with martial weapons and medium armor. Magician learns an extra cantrip and adds Wisdom to Arcana and Nature.",14)
			label(identity,"Species",18)
			Ancestry.picker(self,identity,picker.suggest)
			SpeciesCore.picker(self,identity)
			ExtendedSpecies.picker(self,identity)
		1:
			Heritage.picker(self,page)
			label(page,"Recommended standard array for "+CLASSES[ci]+". Click two scores to swap them. No manual editing.",17)
			var grid := GridContainer.new()
			grid.columns = 3
			page.add_child(grid)
			for i in range(6):
				var tile := button(grid,"%s\n%d (%s)"%[ABILITY_NAMES[i],draft.scores[i],signed(mod(draft.scores[i]))],creator_swap.bind(i))
				tile.custom_minimum_size = Vector2(190,90)
				tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				if selected_score == i: color_action(tile,Color("#85703b"))
			button(page,"Restore recommended array",func(): draft.scores = CREATOR_ARRAYS[ci].duplicate(); selected_score = -1; creator_screen())
		2:
			label(page,"Choose a background — SRD and Ironbound origins",20)
			label(page,"Acolyte, Criminal, Sage and Soldier are SRD choices. All others are Ironbound variants with the listed feats and skills.",14)
			for bg in CREATOR_BG:
				var data: Array = CREATOR_BG[bg]
				var pick := button(page,("SELECTED • " if draft.background == bg else "")+bg+"  |  "+", ".join(PackedStringArray(data[1]))+"  |  "+data[2],creator_background.bind(bg))
				if draft.background == bg: color_action(pick,Color("#526c46"))
			label(page,"Background ability increases (+2 and +1 to different abilities)",17)
			for key in ["boost","minor"]:
				var opts := OptionButton.new()
				for stat in CREATOR_BG[draft.background][0]: opts.add_item(("+2 " if key == "boost" else "+1 ")+ABILITY_NAMES[stat],stat)
				opts.select(opts.get_item_index(int(draft[key])))
				page.add_child(opts)
				opts.item_selected.connect(creator_boost.bind(opts,key))
			label(page,"Final scores: "+str(creator_final_stats()),16)
		3:
			var limit: int = [2,2,3,4,2,3,2,2,2,2,2,2][ci]
			var granted: Array = CREATOR_BG[draft.background][1]
			label(page,"Background skills: "+", ".join(PackedStringArray(granted)),16)
			label(page,"Choose %d class skills (%d selected)"%[limit,draft.skills.size()],18)
			var choices := GridContainer.new()
			choices.columns = 3
			page.add_child(choices)
			for sk in CREATOR_SKILLS[ci]:
				if granted.has(sk): continue
				var check := CheckBox.new()
				check.text = sk
				check.button_pressed = draft.skills.has(sk)
				check.disabled = not check.button_pressed and draft.skills.size() >= limit
				choices.add_child(check)
				check.toggled.connect(func(on): creator_toggle("skills",sk,limit,on))
			next.disabled = draft.skills.size() != limit
			if ci == 3:
				label(page,"Expertise — choose two trained skills",18)
				for sk in creator_all_skills():
					var check := CheckBox.new()
					check.text = sk
					check.button_pressed = draft.expertise.has(sk)
					check.disabled = not check.button_pressed and draft.expertise.size() >= 2
					page.add_child(check)
					check.toggled.connect(func(on): creator_toggle("expertise",sk,2,on))
				next.disabled = next.disabled or draft.expertise.size() != 2
		4:
			var review := tokens.header(page,tokens.hero(tokens.choice(draft),CLASSES[ci]),80)
			label(review,str(draft.name)+" • "+str(draft.species)+" • "+CLASSES[ci]+" 1",25,Color("#e7c783"))
			label(review,"Background: "+str(draft.background)+" | Origin feat: "+str(CREATOR_BG[draft.background][2]),17)
			label(page,"Scores: "+str(creator_final_stats()),18)
			label(page,"Skills: "+", ".join(PackedStringArray(creator_all_skills())),17)
			label(page,"Class starting equipment is applied automatically. Review your inherited skills and Origin feat choices below.",15)
			var signature=str(draft.species)+"/"+str(draft.background)
			if draft.get("origin_preview_key","")!=signature:
				draft.origin_preview={"race":draft.species,"background":draft.background,"origin_feat":CREATOR_BG[draft.background][2],"level":1,"skills":", ".join(creator_all_skills())}
				draft.origin_preview_key=signature
			for key in ["species_lineage","species_ability"]:
				if draft.has(key):draft.origin_preview[key]=draft[key]
			Origin.page(self,page,draft.origin_preview)
			var initial=Training.initial(self,ci)
			if Kit.caster(initial):Training.starting(self,page,initial,next)
func creator_background(bg: String):
	draft.background = bg
	var ranked: Array = CREATOR_BG[bg][0].duplicate()
	ranked.sort_custom(func(a,b): return int(draft.scores[a]) > int(draft.scores[b]))
	draft.boost = ranked[0]
	draft.minor = ranked[1]
	draft.skills = []
	draft.expertise = []
	creator_screen()
func creator_boost(i: int,opts: OptionButton,key: String):
	var other: String = "minor" if key == "boost" else "boost"
	var old: int = draft[key]
	draft[key] = opts.get_item_id(i)
	if draft[key] == draft[other]: draft[other] = old
	creator_screen()
func guild_record(id: int):
	manage_adventure_inventory(id,false)
const Training=preload("res://training.gd")
func guild_level_up(id:int):
	Training.open(self,guild_find(id),in_exploration)
var monster_sort := "NAME"
var monster_ascending := true
const ENCOUNTER_LIMIT = 12
func monster_entry(key: String) -> Dictionary:
	return {"race":"Small Fey (goblinoid)","cr":"1/4","hp":10,"ac":15,"melee":["Scimitar",1,6,4,2]} if key == "Goblin" else foe_data(key)
func cr_value(value: String) -> float:
	if value=="adapted":return -1.0
	var parts := value.split("/")
	return float(parts[0])/float(parts[1]) if parts.size() == 2 else float(value)
func monster_sort_value(key: String):
	var m: Dictionary = monster_entry(key)
	match monster_sort:
		"CR": return cr_value(str(m.cr))
		"TYPE": return str(m.race).get_slice(" ",1)
		"SIZE": return ["Tiny","Small","Medium","Large","Huge","Gargantuan"].find(str(m.race).get_slice(" ",0))
	return key
func sort_monsters(a: String,b: String) -> bool:
	var av = monster_sort_value(a)
	var bv = monster_sort_value(b)
	if av == bv: return a < b
	return av < bv if monster_ascending else av > bv
func change_monster_sort(key: String):
	if monster_sort == key: monster_ascending = not monster_ascending
	else:
		monster_sort = key
		monster_ascending = true
	show_enemies()
func add_monsters(key: String,quantity: SpinBox):
	for i in range(mini(int(quantity.value),ENCOUNTER_LIMIT-roster.size())): roster.append(key)
	show_enemies()
func remove_monster(index: int):
	roster.remove_at(index)
	show_enemies()
func show_enemies():
	reset_ui()
	label(root,"ENCOUNTER BUILDER",30,Color("#e7c783"))
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(split)
	var left := panel(split)
	left.get_parent().size_flags_horizontal = Control.SIZE_FILL
	left.custom_minimum_size.x = 210
	label(left,"SELECTED (%d/%d)"%[roster.size(),ENCOUNTER_LIMIT],18)
	for i in range(roster.size()):
		var line := HBoxContainer.new()
		left.add_child(line)
		var summary_box := tokens.header(line,tokens.foe(roster[i]),22)
		summary_box.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label(summary_box,roster[i],13)
		button(line,"−",remove_monster.bind(i))
	button(left,"Clear",func(): roster.clear(); show_enemies())
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(scroll)
	var right := panel(scroll)
	right.get_parent().size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label(right,"AVAILABLE MONSTERS",18,Color("#e7c783"))
	var table := GridContainer.new()
	table.columns = 9
	table.add_theme_constant_override("h_separation",8)
	table.add_theme_constant_override("v_separation",3)
	right.add_child(table)
	for key in ["NAME","CR","TYPE","SIZE"]:
		var header := button(table,key+(" ↑" if monster_ascending else " ↓") if monster_sort == key else key,change_monster_sort.bind(key))
		header.add_theme_font_size_override("font_size",12)
	for key in ["HP","AC","MAIN ATTACK","QTY","ADD"]: label(table,key,12,Color("#e7c783"))
	var names: Array = ["Goblin"] + MONSTERS.keys()
	for m in modules.values():
		for key in m.get("foes",{}):
			if not names.has(key): names.append(key)
	names.sort_custom(sort_monsters)
	for key in names:
		var m: Dictionary = monster_entry(key)
		var w: Array = m.melee
		var summary_box := tokens.header(table,tokens.foe(key),30)
		label(summary_box,key,12).autowrap_mode = TextServer.AUTOWRAP_OFF
		for value in [m.cr,str(m.race).get_slice(" ",1),str(m.race).get_slice(" ",0),m.hp,m.ac,"%s %s to hit • %s"%[w[0],signed(int(w[3])),dice_range(int(w[1]),int(w[2]),int(w[4]))]]:
			var cell := label(table,str(value),12)
			cell.autowrap_mode = TextServer.AUTOWRAP_OFF
		var qty := SpinBox.new()
		qty.min_value = 1
		qty.max_value = maxi(1,ENCOUNTER_LIMIT-roster.size())
		qty.value = 1
		qty.custom_minimum_size.x = 65
		qty.get_line_edit().add_theme_font_size_override("font_size",12)
		table.add_child(qty)
		button(table,"+",add_monsters.bind(key,qty)).disabled = roster.size() >= ENCOUNTER_LIMIT
	button(root,"Generate Battlefield",new_battle).disabled = roster.is_empty()
	button(root,"Back",show_party)
func mod(score: int) -> int:
	return floori((score-10)/2.0)
func signed(value: int) -> String:
	return ('+' if value >= 0 else '') + str(value)
var landscape:Dictionary={}
const Deployment=preload("res://deployment.gd")
var opening={}
# Simulation callers can opt out of the interactive pre-battle phase.
var interactive_opening=true
func new_battle():
	wall_points.clear()
	landscape={}
	seed_value = rng.randi()
	var map_rng := RandomNumberGenerator.new()
	map_rng.seed = seed_value
	terrain.clear()
	ground_items.clear()
	vines.clear()
	fog.clear()
	concentration = ""
	spell_choice = ""
	mark_target = -1
	mark_charges = 2
	concentration_owner = -1
	spell_reference_index = -1
	var variant: int = map_rng.randi_range(0,8)
	var dimensions: Array[Vector2i] = [Vector2i(12,12),Vector2i(23,8),Vector2i(28,22),Vector2i(26,18),Vector2i(34,26),Vector2i(76,44),Vector2i(38,24),Vector2i(24,20),Vector2i(40,14)]
	map_size = dimensions[variant] + Vector2i(map_rng.randi_range(-2,4),map_rng.randi_range(0,4))
	if roster.any(func(k): return MONSTERS.has(k) and str(MONSTERS[k].race).begins_with("Large")):
		map_size.x = maxi(map_size.x,18)
		map_size.y = maxi(map_size.y,10)
		map_size.x = maxi(map_size.x, 8 + 2 * ceili(roster.size()/4.0))
	map_title = ["Ruined Hall","Long Corridor","Woodland Clearing","River Crossing","Ruined Castle","The Great Battlefield","Forest Road Ambush","Bandit Encampment","Rocky Mountain Pass"][variant]
	if variant in [0,1,4]:
		for y in range(map_size.y):
			for x in range(map_size.x):
				if x == 0 or y == 0 or x == map_size.x-1 or y == map_size.y-1:
					if variant != 4 or map_rng.randf() < .75: terrain[Vector2i(x,y)] = 'wall'
	if variant == 0 or variant == 1:
		for i in range(5):
			var p := Vector2i(map_rng.randi_range(4,map_size.x-5),map_rng.randi_range(2,map_size.y-3))
			terrain[p] = 'wall' if i < 3 else 'table'
	elif variant == 3:
		var bridge_y: int = map_rng.randi_range(4,map_size.y-5)
		var middle: int = floori(map_size.x/2.0)
		for y in range(map_size.y):
			for x in range(middle-1,middle+2):
				if absi(y-bridge_y)>1: terrain[Vector2i(x,y)] = 'river'
		for i in range(12):
			var p := Vector2i(map_rng.randi_range(4,map_size.x-5),map_rng.randi_range(1,map_size.y-2))
			if absi(p.x-middle)>4: terrain[p] = 'boulder'
	elif variant == 4:
		# Broken room partitions with wide gateways and a central courtyard.
		for x in [floori(map_size.x*.30),floori(map_size.x*.70)]:
			var gate: int = map_rng.randi_range(4,map_size.y-5)
			for y in range(2,map_size.y-2):
				if absi(y-gate)>1 and map_rng.randf()<.85: terrain[Vector2i(x,y)] = 'wall'
		for i in range(35):
			var p := Vector2i(map_rng.randi_range(4,map_size.x-5),map_rng.randi_range(2,map_size.y-3))
			if not terrain.has(p): terrain[p] = 'table' if i%4==0 else 'boulder'
	else:
		var obstacles: int = {2:65,5:100,6:130,7:42,8:90}[variant]
		var mid_y: int = floori(map_size.y/2.0)
		for i in range(obstacles):
			var p := Vector2i(map_rng.randi_range(4,map_size.x-5),map_rng.randi_range(1,map_size.y-2))
			if variant in [6,8] and absi(p.y-mid_y)<=2: continue
			if variant == 7:
				terrain[p] = 'wall' if i%5==0 else ('table' if i%2==0 else 'tree')
			elif variant == 8: terrain[p] = 'boulder'
			else: terrain[p] = 'tree' if i%3!=0 else 'boulder'
	# Ensure a traversable lane between the sides (bridge map already has its own crossing).
	if variant != 3:
		for x in range(1,map_size.x-1):
			for dy in [0,1]: terrain.erase(Vector2i(x,floori(map_size.y/2.0)+dy))
	# Clear spawn columns, including the second column used by large enemy groups.
	for y in range(1,map_size.y-1):
		for x in [1,2,3,map_size.x-4,map_size.x-3,map_size.x-2]: terrain.erase(Vector2i(x,y))
	units.clear()
	for i in range(heroes.size()):
		var u: Dictionary = heroes[i].duplicate(true)
		u.merge({'hero':true,'max_hp':u.get('max_hp',u.hp),'pos':Vector2i(2,floori(map_size.y/2.0)-1+i)})
		units.append(u)
	count = roster.size()
	var goblin_roll := rng.randi_range(1,20)
	for i in range(count):
		units.append({'name':'Goblin %d'%(i+1),'hero':false,'race':'Small Fey (goblinoid)','stats':[8,15,10,10,8,8],'hp':10,'max_hp':10,'ac':15,'speed':30,'pos':Vector2i(map_size.x-3-int(i/float(map_size.y-2)),1+(floori(map_size.y/2.0)-1+i-int(count/2.0))%(map_size.y-2)),'roll':goblin_roll})
		var kind: String = roster[i]
		if skirmish.active or kind != "Goblin":
			var monster: Dictionary = skirmish.enemy.duplicate(true) if skirmish.active else foe_data(kind).duplicate(true)
			if skirmish.active:Planner.prepare(monster,skirmish.source)
			Bestiary.configure(monster,skirmish.source.get("document","") if skirmish.active else "story")
			if adventure_battle:driver().monster(self,kind,monster)
			monster.merge({"name":monster.get("display_name",kind+" "+str(i+1)),"hero":false,"pos":units.back().pos,"roll":rng.randi_range(1,20)},true)
			units[units.size()-1] = monster
		if adventure_battle and Delve.active(self) and i==0 and encounter_rules().has("delve_boss"):units.back().name=encounter_rules().delve_boss
		# Scripted defense roles (Goblin loaders/payloads, Ogre huckers) set
		# their own token_kind in monster(); do not clobber it with roster kind.
		if units.back().get("token_kind","")=="":units.back().token_kind = kind
		units.back().token_source = units.back().get("token_source","story") if not skirmish.active else str(skirmish.source.document)
	for i in range(units.size()):
		units[i].flying = int(units[i].get("fly_speed",0)) > 0
		units[i].breath_ready = not skirmish.active or has_trait(i,"breath")
		units[i].sneak_stamp = -1
		units[i].footprint = {"Large":2,"Huge":3,"Gargantuan":4}.get(str(units[i].race).get_slice(" ",0),1)
	if adventure_battle:
		build_module_battlefield()
		Friends.deploy(self)
	elif skirmish.active:skirmish.build(self)
	else: place_monsters()
	Wild.deploy(self)
	opening={"layout":Deployment.CLASSIC,"roll":"","surprised":false,"can_place":false,"ambush":false}
	if interactive_opening:
		opening=Deployment.prepare(self)
		if Catalogue.forms and opening.can_place:
			var editor=Deployment.new()
			if editor.show_editor(self):return
			editor.free()
	finish_placement()

func finish_placement():
	order.clear()
	for i in range(units.size()):
		var u: Dictionary = units[i]
		if u.hero:
			u.roll = rng.randi_range(1,20)
			if adventure_battle:driver().initiative(self,u)
		var ambusher=opening.surprised and not u.hero
		u.damage_at_entry=u.get("career",{}).get("damage",0)
		var concealed=u.get("hidden",false) or u.get("invisible",false)
		var alert=Origin.initiative_advantage(u) or ExtendedSpecies.initiative_advantage(u) or concealed or u.get("subclass","") in ["Champion","Assassin"] or (class_index(i)==4 and u.level>=7)
		var first_die=int(u.roll)
		var second=first_die
		if ambusher or alert:
			second=rng.randi_range(1,20)
			u.roll=maxi(u.roll,second)
		u.erase("alert_initiative_roll")
		if Origin.initiative_advantage(u):u.alert_initiative_roll=[first_die,second]
		if concealed and not ambusher:u.surprise_roll="Invisible • advantage • higher of [%d, %d]"%[first_die,second]
		if ambusher:u.surprise_roll="Advantage on initiative • higher of [%d, %d]"%[first_die,second]
		NewPaths.initiative(self,u)
		if u.hero:
			ExtendedSpecies.ensure(u)
			Origin.ensure(u)
		u.erase("alert_swapped")
		u.erase("alert_window_closed")
		u.initiative = u.roll + mod(u.stats[1]) + (Origin.initiative(u) if u.hero else 0)
		if Paths.path(u)=="Gloom Stalker":u.initiative+=mod(u.stats[4])
		if BoyzTraits.swash(u):u.initiative+=mod(u.stats[5])
		order.append(i)
	order.sort_custom(func(a,b): return units[a].initiative > units[b].initiative if units[a].initiative != units[b].initiative else a < b)
	for u in units:
		u.merge({"reaction":true,"remaining":0,"acted":false,"disengaged":false,"dodging":false,"hidden":false,"stealth_roll":0,"bonus_spent":false,"prone":false,"ranged":false,"other_spent":false,"actions_left":1,"second_wind":2 if u.hero and u.name.begins_with("Durgan") else 0,"action_surge":1 if u.hero and u.name.begins_with("Durgan") else 0,"superiority":4 if u.hero and u.name.begins_with("Durgan") else 0,"maneuver":"","sap":false,"slow":false,"vex":{},"slots":3 if u.name.begins_with("Sylas") else 0,"longstrider":false,"wizard_slots":[4,2] if u.name.begins_with("Kaelen") else [0,0]})
	for u in units:
		u.merge({"dead":false,"stable":false,"death_success":0,"death_failure":0},true)
	for i in range(units.size()):
		var u: Dictionary = units[i]
		if u.hero:
			u.second_wind = 2 if class_index(i) == 0 else 0
			u.action_surge = 1 if class_index(i) == 0 and hero_level(i) >= 2 else 0
			u.superiority = (5 if hero_level(i)>=7 else 4) if class_index(i) == 0 and hero_level(i) >= 3 else 0
			u.ranger_slots = Progress.slots(hero_level(i),true)
			u.slots = Progress.slots(hero_level(i),true)[0] if class_index(i) == 2 else 0
			u.wizard_slots = (Progress.slots(hero_level(i)) if class_index(i) == 1 else [0,0]).duplicate()
			u.mark_charges = 2
			Kit.restore(self,u,true)
			u.hp = u.max_hp
			u.erase("trigger_slot_turn")
			if not adventure_battle:
				u.smite_used=false
				Paths.reset(u)
			if adventure_battle:
				var saved: Dictionary = heroes[i]
				u.hp = int(saved.hp)
				u.carried=saved.get("dead",false)
				for key in ["power","second_wind","action_surge","superiority","slots","wizard_slots","ranger_slots","mark_charges","dead"]:
					if saved.has(key): u[key] = saved[key]
				if u.hp == 0: u.stable = not u.dead
				u.longstrider=u.get("field_speed",false)
				u.erase("haste")
				u.mage_armor=u.get("field_armor",false)
				u.buffer=u.get("field_buffer",0)
				if Bag.worn(u,"Ferryman’s Knot") and not u.dead:u.buffer=maxi(u.buffer,3)
				u.guard=u.get("field_guard",0)
				u.blessed=u.get("field_bless",0)
				Durations.load_battle(u)
			update_equipment_stats(i)
		else:
			init_inventory(i)
			Tactics.setup(self,u,i)
	if adventure_battle and encounter_rules().get("adhesive_door",false):
		for i in heroes.size():
			if units[i].id==campaign.get("door_hand",-1):
				var pos=units[i].pos
				units[i].pos=units[0].pos
				units[0].pos=pos
				units[i].adhered=true
				break
	prepare_encounter_events()
	TownDefenses.setup(self)
	if TownDefenses.active(self):call_deferred("town_intro_box")
	turn = 0
	round_no = 1
	if adventure_battle:Focus.load_field(self)
	finished = false
	while not present(order[turn]): turn += 1
	selected = order[turn]
	direct_sunlight=bool(encounter_rules().get("direct_sunlight",adventure_battle and campaign.get("module","")=="stormking" and landscape.get("kind","") in ["town","farm","forest","wild","river","pass"]))
	show_battle()
	for i in units.size():Carry.fit_battle(self,i)
	Reports.start(self)
	for actor in units:
		if actor.has("alert_initiative_roll"):combat_note("%s • Alert (house rule) • Advantage [%d, %d], keeps %d • Initiative %d"%[actor.name,actor.alert_initiative_roll[0],actor.alert_initiative_roll[1],maxi(actor.alert_initiative_roll[0],actor.alert_initiative_roll[1]),actor.initiative],"roll")
		if actor.has("no_space"):combat_note(actor.name+" • No space to deploy "+actor.no_space+". Returned to natural form.")
	if opening.roll:combat_note(opening.roll+" • "+("SURPRISED! Monsters have Advantage on initiative." if opening.surprised else "Spotted in time. Normal initiative."),"roll")
	write_log("Starting positions • "+opening.layout)
	if units.any(func(unit):return unit.has("surprise_roll") or unit.get("adhered",false)):
		for u in units:
			if u.has("surprise_roll"):combat_note("%s • Surprise • %s %+d = initiative %d"%[u.name,u.surprise_roll,mod(u.stats[1]),u.initiative],"roll")
			if u.get("adhered",false):combat_note(u.name+" • Adhered • Speed 0. Use Break Free or defeat the mimic.","status")
	if opening.roll:
		var epoch=generation
		busy=true
		refresh_combat()
		await Deployment.banner(self,opening)
		if generation!=epoch:return
		busy=false
	begin_turn()
func show_battle():
	reset_ui()
	sound.battle(units,adventure_battle and rules().get("dark_score",false))
	var header := HBoxContainer.new()
	root.add_child(header)
	var title := label(header,map_title.to_upper(),26,Color('#e7c783'))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	auto_button = button(header,'Auto-Combat: OFF',toggle_auto_combat)
	auto_button.tooltip_text = 'Use weapons and prepared cantrips. Save spell slots, Rage and limited abilities. Space stops Auto-Combat.'
	if adventure_battle:
		if not Delve.active(self):button(header,"Restart encounter",reload_encounter)
		save_turn_button=button(header,"Save & Main Menu",suspend_turn)
		save_turn_button.tooltip_text="Available between actions on your turn."
	elif skirmish.active:
		button(header,"Stat block",skirmish.inspect.bind(self))
		button(header,"Reroll",skirmish.launch.bind(self))
		button(header,"Main Menu",show_start)
	else:
		button(header,'New Arena',new_battle)
		button(header,'Setup',show_party)
		button(header,'Main Menu',show_start)
	title.clip_text=true
	Catalogue.menu(self,header)
	if adventure_battle:
		objectives.hud = label(root,objectives.status(self),16,Color("#f1d18c"))
	var body := HSplitContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(body)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.custom_minimum_size.x = 400
	body.add_child(left)
	var tools := HBoxContainer.new()
	left.add_child(tools)
	seed_label = label(tools,'Seed %d  •  %d × %d  •  5 ft / tile'%[seed_value,map_size.x,map_size.y],14)
	seed_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(tools,'−',func(): arena.change_zoom(0.85,arena.size/2))
	button(tools,'+',func(): arena.change_zoom(1.18,arena.size/2))
	button(tools,'Fit Map',func(): arena.fit_map())
	button(tools,'Focus',func(): arena.focus_cell(units[order[turn]].pos))
	arena = Arena.new()
	arena.sight_test = visible_between
	arena.cover_test = cover_between
	arena.fog_test = fog_between
	arena.wizard_preview = wizard_preview
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena.terrain = terrain
	arena.ground_items = ground_items
	arena.map_size = map_size
	arena.landscape=landscape
	arena.outdoors = not adventure_battle and not map_title in ["Ruined Hall","Long Corridor","Ruined Castle"]
	arena.vines = vines
	arena.fog = fog
	arena.units = units
	arena.battle=self
	for unit in units: arena.portraits.append(tokens.portrait(unit))
	arena.picked.connect(inspect)
	arena.tile_clicked.connect(func(cell):
		if MapTargets.active(self):map_selector.pick(occupant(cell))
		elif spell_choice != "": cast_at(cell)
		elif targeting and Destructibles.is_destructible(self,cell): request_smash(cell)
		else: request_move(cell))
	arena.attack_clicked.connect(token_clicked)
	arena.shortcut_attack.connect(player_attack)
	arena.cancel_targeting.connect(cancel_targeting)
	left.add_child(arena)
	arena.lens=preload("res://combat_preview.gd").new()
	arena.lens.build(self,arena)
	arena.call_deferred("fit_map")
	label(left,'WASD / wheel • Amber ! reaction • Red ! hazard • Right-click attack • Double-click sheet',14)
	var right_scroll := ScrollContainer.new()
	right_scroll.custom_minimum_size.x = 400
	right_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(right_scroll)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.add_child(right)
	active_summary = label(panel(right),'',15,Color('#e7c783'))
	deck=preload("res://combat_deck.gd").new()
	deck.build(self,left,right)
	label(right,'INSPECTED COMBATANT',13,Color('#a8d9f6'))
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size.y = 100
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(scroll)
	info = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(info)
	var actions_box := panel(right)
	label(actions_box,'STANDARD ACTIONS',14,Color('#93d8a1'))
	action_status = label(actions_box,'',13)
	var controls := GridContainer.new()
	controls.columns = 3
	controls.add_theme_constant_override('h_separation',6)
	controls.add_theme_constant_override('v_separation',6)
	actions_box.add_child(controls)
	attack_button = button(controls,'Attack',toggle_attack)
	disengage_button = button(controls,'Disengage',disengage)
	dodge_button = button(controls,'Dodge',dodge)
	dash_button = button(controls,'Dash',dash)
	hide_button = button(controls,'Hide',hide_action)
	jump_button = button(controls,'Jump',toggle_jump)
	jump_button.tooltip_text="Action \u2022 5e Long Jump: distance = your Strength score in feet, halved if you moved more than 10 ft this turn; a standing jump covers half that. Click a highlighted square to leap there. Jumping off a rampart drops you \u2014 falling damage and prone on landing apply."
	potion_button=button(controls,"Drink Potion",Potions.choose.bind(self))
	potion_button.name="DrinkPotionButton"
	potion_button.add_theme_font_size_override("font_size",14)
	color_action(potion_button,Color("#794552"))
	repeat_button=button(controls,"Call Lightning",Craft.repeat.bind(self))
	stabilize_button=button(controls,"Stabilize",FirstAid.choose.bind(self))
	stabilize_button.tooltip_text="Help action • Adjacent dying ally • DC 10 Wisdom (Medicine). Stops death saves; leaves them unconscious at 0 HP. Damage ends stability."
	wake_button=button(controls,"Shake awake",ControlMagic.choose_wake.bind(self))
	wake_button.tooltip_text="Action • Wake an adjacent ally affected by Sleep or Hypnotic Pattern."
	notice_spikes=button(controls,"Search ground",Zones.search.bind(self))
	notice_spikes.tooltip_text="Action • Search for camouflaged Spike Growth using Perception or Survival."
	search_button=button(controls,'Search',search_hidden)
	search_button.tooltip_text='Action • Roll Wisdom (Perception) against hidden opponents’ Stealth.'
	escape_button = button(controls,'Escape Vines',escape_vines)
	color_action(escape_button,Color('#316b46'))
	escape_button.tooltip_text = 'Action: attempt a Strength check to escape Entangle.'
	escape_button.hide()
	for b in [attack_button,disengage_button,dodge_button,dash_button,hide_button,jump_button]:
		color_action(b,Color('#316b46'))
		b.custom_minimum_size = Vector2(104,36)
		b.focus_mode = Control.FOCUS_ALL
	class_box = panel(right)
	label(class_box,"CLASS FEATURES",14,Color("#d0b6ff"))
	spell_button = button(controls,"Cast Spell",choose_spell)
	kit_button=button(class_box,"Ability",Kit.power.bind(self))
	kit_button.custom_minimum_size=Vector2(0,34)
	color_action(spell_button,Color("#655087"))
	color_action(kit_button,Color("#426779"))
	technique=button(class_box,"Technique",Kit.technique.bind(self))
	color_action(technique,Color("#426779"))
	maneuver_button = button(class_box,'Maneuver: Off',cycle_maneuver)
	maneuver_button.tooltip_text = 'Choose Trip, Precision or Menacing Attack for the next attack. Uses one superiority die when triggered.'
	action_surge_button = button(class_box,'Action Surge',use_action_surge)
	color_action(action_surge_button,Color('#655087'))
	action_surge_button.tooltip_text = 'Gain one additional action this turn. No action or bonus action required. Once per short or long rest.'
	bonus_status = label(class_box,'BONUS ACTION',13,Color('#80baff'))
	spirit_button=button(class_box,"Spiritual Weapon",Spirit.select.bind(self))
	color_action(spirit_button,Color("#226570"))
	second_wind_button = button(class_box,'Second Wind',use_second_wind)
	color_action(second_wind_button,Color('#285b91'))
	second_wind_button.tooltip_text = 'Bonus action: regain 1d10+3 (4–13) HP, up to maximum HP. Two uses; regain one on a short rest, all on a long rest.'
	rogue_buttons.clear()
	Heritage.build(self,class_box)
	SpeciesCore.build(self,class_box)
	ExtendedSpecies.build(self,class_box)
	Feral.build_lunar(self,class_box)
	relic_power_button=button(class_box,"Item powers",Relics.open.bind(self))
	relic_power_button.tooltip_text="Activate equipped relics; charges recover after a long rest."
	for action in ["Dash","Disengage","Hide","Fast Hands"]:
		var rb := button(class_box,"Cunning Action: "+action if action != "Fast Hands" else action,rogue_action.bind(action))
		color_action(rb,Color("#285b91"))
		rb.tooltip_text = {"Dash":"Bonus action • Add your speed to movement this turn.","Disengage":"Bonus action • Avoid opportunity attacks this turn.","Hide":"Bonus action • Hide in heavy obscurement or substantial cover. Stealth DC 15.","Fast Hands":"Bonus action • Restore your equipment interaction."}[action]
		rogue_buttons.append(rb)
	label(right,'REACTION — automatic unless hidden' ,13,Color('#e8b36a'))
	utilize_button=button(right,"Haste • Utilize",utilize)
	color_action(utilize_button,Color("#226570"))
	utilize_button.tooltip_text="Spend the extra Haste action to ready another equipment interaction this turn."
	other_status = label(right,'OTHER / MOVEMENT',13,Color('#d0b6ff'))
	var other := HBoxContainer.new()
	right.add_child(other)
	swap_button = button(other,'Switch Loadout',switch_loadout)
	prone_button = button(other,'Go Prone',toggle_prone)
	color_action(swap_button,Color('#655087'))
	color_action(prone_button,Color('#655087'))
	end_button = button(right,'End Turn',request_end_turn)
	color_action(end_button,Color('#7a4a2a'))
	end_button.custom_minimum_size=Vector2(0,44)
	end_button.add_theme_font_size_override("font_size",18)
	var log_frame := PanelContainer.new()
	log_frame.add_theme_stylebox_override("panel",Folio.frame(Color("#141e24"),9,7))
	right.add_child(log_frame)
	var log_panel := VBoxContainer.new()
	log_frame.add_child(log_panel)
	var log_header := HBoxContainer.new()
	log_panel.add_child(log_header)
	var log_title := label(log_header,'COMBAT LOG',18,Color('#e7c783'))
	log_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button(log_header,'Expand',open_log)
	log_text = RichTextLabel.new()
	log_text.custom_minimum_size.y = 76
	log_history = 'Arena generated.\nInitiative rolled.\nCombat begins.'
	log_text.text = log_history
	log_panel.add_child(log_text)
	log_text.scroll_following = true
	log_text.add_theme_constant_override("line_separation",3)
	for idx in order:
		var u: Dictionary = units[idx]
		write_log('%s initiative: d20 %d %s = %d'%[u.name,u.roll,signed(u.initiative-u.roll),u.initiative])
	turn_label = label(root,'INITIATIVE',16,Color('#e7c783'))
	var track_scroll := ScrollContainer.new()
	track_scroll.custom_minimum_size.y = 43
	track_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(track_scroll)
	tracker = HBoxContainer.new()
	track_scroll.add_child(tracker)
	refresh_tracker()
	inspect(selected,false)
func refresh_tracker():
	for child in tracker.get_children():
		tracker.remove_child(child)
		child.queue_free()
	for offset in range(order.size()):
		var position: int = (turn+offset)%order.size()
		if offset > 0 and position == 0: round_marker()
		var idx: int = order[position]
		var u: Dictionary = units[idx]
		if not present(idx): continue
		var b := button(tracker,'%d | %s'%[u.initiative,u.name],func(): inspect(idx,false))
		tokens.icon(b,u,20)
		b.custom_minimum_size = Vector2(118,29)
		b.add_theme_font_size_override("font_size",10)
		b.add_theme_color_override('font_color',Color('#a8d9f6') if u.hero else Color('#f5aaa0'))
		if TempHP.value(u)>0:b.text+=" / +%d TEMP"%TempHP.value(u)
		b.tooltip_text="HP %d/%d%s\n%s"%[u.hp,u.max_hp,TempHP.suffix(u),TempHP.HELP]
		if u.hp == 0: b.text += " / " + down_status(u)
		if offset == 0:
			b.text += ' / ACTIVE'
			color_action(b,Color('#316b46'))
	if turn == 0: round_marker()
	var scroller := tracker.get_parent() as ScrollContainer
	if scroller != null: scroller.set_deferred("scroll_horizontal",0)
func round_marker():
	var marker := Label.new()
	marker.text = 'END ROUND %d'%round_no
	marker.add_theme_font_size_override('font_size',10)
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	marker.custom_minimum_size = Vector2(100,29)
	marker.add_theme_color_override("font_color",Color('#f5d18b'))
	var style := StyleBoxFlat.new()
	style.bg_color = Color('#493c27')
	style.border_color = Color('#e7c783')
	style.set_border_width_all(2)
	marker.add_theme_stylebox_override("normal",style)
	tracker.add_child(marker)
func inspect(index: int, double_click: bool):
	selected = index
	arena.selected = index
	arena.queue_redraw()
	for child in info.get_children():
		info.remove_child(child)
		child.queue_free()
	var u: Dictionary = units[index]
	var card={} if u.hero else CreatureCards.for_unit(self,u)
	if u.hero:
		label(info,u.name,19,Color('#a8d9f6'))
		label(info,u.race+' • '+class_name_for(index))
	else:
		var heading=label(info,card.title,19,Color('#f5aaa0'))
		heading.mouse_filter=Control.MOUSE_FILTER_PASS
		heading.tooltip_text=card.text
		label(info,card.identity,15,Color('#afdad1'))
	label(info,'HP %d / %d   |   AC %d'%[u.hp,u.max_hp,displayed_ac(u)],17).tooltip_text = ac_breakdown(index)
	TempHP.badge(self,info,u)
	var hp := ProgressBar.new()
	hp.max_value = u.max_hp
	hp.value = u.hp
	hp.show_percentage = false
	info.add_child(hp)
	if not u.hero:
		var inspect_button=button(info,'Open Full Sheet',func(): open_sheet(index))
		inspect_button.disabled=busy
		label(info,card.text,15,Color("#f1e7d0"))
	label(info,'Speed %d ft.  |  Initiative %s'%[u.speed,signed(mod(u.stats[1]))])
	label(info,'Initiative roll: %d %s = %d'%[u.roll,signed(u.initiative-u.roll),u.initiative])
	label(info,ability_text(u),17)
	var equipped_attack: Dictionary = weapon_data(index)
	label(info,'Loadout: '+str(equipped_attack.name)+'  |  '+dice_range(int(equipped_attack.dice),int(equipped_attack.sides),int(equipped_attack.damage))+'  |  '+('PRONE' if u.prone else 'Standing'),15)
	if u.hero and u.hp == 0: label(info,down_status(u),16,Color("#e7c783"))
	label(info,'Position: (%d, %d)  |  %s'%[u.pos.x+1,u.pos.y+1,down_status(u) if u.hp <= 0 else 'Ready'],15)
	var states=Effects.list(self,index)
	if states:
		var summary=label(info," • ".join(states.map(func(row):return "[%s] %s"%[row[0],row[1]])),14,Color("#f0d18e"))
		summary.mouse_filter=Control.MOUSE_FILTER_PASS
		summary.tooltip_text=Effects.text(states)
	label(info,'Bonus action: '+('Spent' if u.bonus_spent else 'Ready')+(' • Nimble Escape' if is_goblin(index) else ''),14,Color('#80baff'))
	var reaction_state="Ready" if u.reaction else ("Blocked" if Effects.costs_reaction(u.get("slow_source","")) else "Spent")
	label(info,'Movement: %d ft  |  Action: %s  |  Reaction: %s'%[u.remaining,'%d ready'%u.actions_left if u.actions_left > 0 else 'Spent',reaction_state],15)
	if u.hero:
		var sheet_button := button(info,'Open Full Sheet',func(): open_sheet(index))
		sheet_button.disabled = busy
	if double_click and not busy: open_sheet(index)
func ability_text(u: Dictionary) -> String:
	var lines: Array[String] = []
	for i in range(6):
		lines.append('%s   %d  (%s)'%[['STR','DEX','CON','INT','WIS','CHA'][i],u.stats[i],signed(mod(u.stats[i]))])
	return '\n'.join(lines)
func open_sheet(index: int,preferred=""):
	if busy or is_instance_valid(sheet): return
	if units[index].has("guest_key"):
		if not has_node("CompanionRecord"):Friends.record(self,units[index],true)
		return
	var u: Dictionary = units[index]
	sheet_index = index
	equipment_session_changed = false
	sheet = AcceptDialog.new()
	var card={} if u.hero else CreatureCards.for_unit(self,u)
	var display_name:String=u.name if u.hero else card.title
	sheet.title = display_name.to_upper() + (' / CHARACTER RECORD' if u.hero else ' / CREATURE RECORD')
	sheet.ok_button_text = 'Close Record'
	add_child(sheet)
	arena.active = false
	var content := VBoxContainer.new()
	content.custom_minimum_size = Vector2(700,480)
	content.add_theme_constant_override('separation',10)
	sheet.add_child(content)
	var identity := tokens.header(content,tokens.portrait(u),88)
	label(identity,display_name.to_upper(),30,Color('#e7c783'))
	label(identity,u.race+'  •  '+class_name_for(index) if u.hero else card.identity)
	sheet_summary = label(identity,record_summary(index),20)
	sheet_summary.mouse_filter = Control.MOUSE_FILTER_STOP
	sheet_summary.tooltip_text = record_tooltip(index)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_child(tabs)
	var record := sheet_page(tabs,'Character')
	if not u.hero:CreatureCards.add_note(self,record,card)
	equipment_view = sheet_page(tabs,'Inventory')
	var active_effects=Effects.list(self,index)
	if active_effects:
		var effects_page=sheet_page(tabs,"Effects")
		for row in active_effects:
			label(effects_page,"[%s]  %s"%[row[0],row[1]],18,Color(row[3]))
			label(effects_page,row[2],16)
	if u.hero:Records.page(self,tabs,u)
	var stats_grid := GridContainer.new()
	stats_grid.columns = 3
	stats_grid.add_theme_constant_override('h_separation',8)
	stats_grid.add_theme_constant_override('v_separation',8)
	record.add_child(stats_grid)
	for i in range(6):
		var tile := panel(stats_grid)
		var title_label := label(tile,['STRENGTH','DEXTERITY','CONSTITUTION','INTELLIGENCE','WISDOM','CHARISMA'][i],14,Color('#9acfb0'))
		title_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		var score_label := label(tile,'%d   (%s)'%[u.stats[i],signed(mod(u.stats[i]))],25)
		var stat_tip: String = ["Strength: melee attacks, carrying capacity and Athletics.","Dexterity: initiative, finesse and ranged attacks, some armor classes.","Constitution: hit points and concentration saves.","Intelligence: Wizard spellcasting and knowledge skills.","Wisdom: Ranger spellcasting, perception and insight.","Charisma: social skills and force of personality."][i] + "\nModifier = floor((score - 10) / 2): " + signed(mod(u.stats[i]))
		for entry in [title_label,score_label]:
			entry.mouse_filter = Control.MOUSE_FILTER_STOP
			entry.tooltip_text = stat_tip
	if u.hero:watch.sheet(self,record,u,index)
	var details := panel(record)
	label(details,'IDENTITY & PROFICIENCIES' if u.hero else 'COMBAT ABILITIES',19,Color('#e7c783'))
	if u.hero:
		label(details,"Background: %s | Level %d"%[u.background,u.level])
		label(details,"Saving throw modifiers are calculated from class and ability scores.")
		label(details,'Skills: '+u.skills)
		label(details,'Armor: none | Weapons: simple' if class_index(index) == 1 else 'Armor and weapon proficiencies: see class')
		var features := panel(record)
		label(features,'CLASS FEATURES',19,Color('#e7c783'))
		label(features,feature_summary(u))
		if Heritage.drake(self,u):label(features,Heritage.description(self,u),16)
		if Kit.status(u)!="":label(features,Kit.status(u),16)
		if class_index(index) == 0: label(features,'Second Wind %d/2 | Action Surge %d/1 | Superiority %d'%[u.second_wind,u.action_surge,u.superiority],15)
		if Magic.caster(self,u):
			var spells := sheet_page(tabs,'Spellcasting')
			Magic.list_spells(self,spells,u)
		Grove.sheet(self,tabs,u)
		Triggers.sheet(self,tabs,u)
		label(features,'ANCESTRY TRAITS',18,Color('#9acfb0'))
		SpeciesUI.show(self,features,u)
		Origin.page(self,features,u)
	elif is_goblin(index) and not u.has("melee"):
		label(details,'Stealth +6 • Passive Perception 9 • Darkvision 60 ft.\nLanguages: Common, Goblin • Hit dice: 3d6')
		label(panel(record),'NIMBLE ESCAPE\nHide or Disengage as a bonus action.',18,Color('#e7c783'))
	else:
		for row in CreatureCards.combat_lines(self,u):label(details,row)
		for n in u.get("interrupts",{}):label(details,"Reaction   •   %s   /   %d uses left"%[n,u.interrupts[n]],16,Color("#efcb86"))
	label(record,'Initiative %s  |  Status: %s'%[signed(mod(u.stats[1])),down_status(u) if u.hp <= 0 else 'Ready'])
	fill_equipment(equipment_view,index)
	if preferred!="" and tabs.has_node(NodePath(preferred)):tabs.current_tab=tabs.get_node(NodePath(preferred)).get_index()
	sheet.confirmed.connect(close_sheet)
	sheet.canceled.connect(close_sheet)
	sheet.close_requested.connect(close_sheet)
	var bounds=Vector2i(minf(920,get_viewport_rect().size.x*.94),minf(790,get_viewport_rect().size.y*.94))
	sheet.popup_centered(bounds)
	# The first layout pass can measure a wrapping heading at one character
	# per line. After layout, keep long descriptions in the scrollable tab.
	if sheet.size.y>bounds.y or sheet.size.x>bounds.x:
		var pending=sheet
		await get_tree().process_frame
		if is_instance_valid(pending) and pending==sheet and sheet.visible:
			sheet.size=bounds
			sheet.move_to_center()
func sheet_page(tabs: TabContainer,title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = title
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(scroll)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override('separation',10)
	scroll.add_child(page)
	return page
func record_summary(index: int) -> String:
	var u: Dictionary = units[index]
	return 'HP %d/%d%s     AC %d     SPEED %d ft.     PROF +%d'%[u.hp,u.max_hp,TempHP.suffix(u),displayed_ac(u),u.speed,Progress.pb(u.get("level",1))]
func close_sheet():
	if is_instance_valid(sheet):
		if equipment_session_changed and not finished and sheet_index == order[turn]:
			units[sheet_index].other_spent = true
			write_log(units[sheet_index].name+' finishes equipment session (free interaction spent).')
		sheet.hide()
		sheet.queue_free()
		sheet = null
		sheet_index = -1
		equipment_session_changed = false
		arena.active = true
		refresh_combat()

func write_log(message: String):
	log_history += '\n\n' + message
	log_text.add_text('\n\n' + message)
	if is_instance_valid(log_view):
		var full: RichTextLabel = log_view.get_node('FullLog')
		full.text = log_history
func in_reach(a: Vector2i,b: Vector2i) -> bool:
	return a != b and maxi(absi(a.x-b.x),absi(a.y-b.y)) <= 1 and absi(SiegeHeight.height(self,a)-SiegeHeight.height(self,b))<=5
func corner_blocked(a: Vector2i,b: Vector2i) -> bool:
	return a.x != b.x and a.y != b.y and (terrain.has(Vector2i(a.x,b.y)) or terrain.has(Vector2i(b.x,a.y)))
func occupant(p: Vector2i) -> int:
	for i in range(units.size()):
		if present(i) and not units[i].has("swallowed_by") and footprint_cells(i,units[i].pos).has(p): return i
	return -1
func step_cost(idx: int, p: Vector2i) -> int:
	var difficult:bool = Zones.known_thorns(self,idx,p,false) or Hazards.slippery(self,idx,p)
	for c in footprint_cells(idx,p):
		var other := occupant(c)
		var h=units[idx]
		if Wild.active(h) and not h.flying:
			var ground=terrain.get(c,"")
			if ground=="river" and h.wild_mode!="Swim":difficult=true
			if ground in ["tree","barrel","boulder","table","bookcase"] and h.wild_mode!="Climb":difficult=true
			if ground in ["","rubble"] and h.wild_mode in ["Swim","Climb"] and Wild.body(h).speed<h.turn_speed:difficult=true
		var web_immune=vines.has(c) and Wild.has_trait(h,"Web Walker") and units.any(func(s):return s.get("focus",{}).get("spell","")=="Web" and c in s.focus.get("cells",[]))
		var digs=Wild.active(h) and Wild.body(h).burrow>0 and landscape.get("cells",{}).get(c,"") in ["mud","bank","scree","snowdrift"]
		if not h.get("flying",false) and ((vines.has(c) and not web_immune) or (terrain.get(c,"")=="rubble" and not digs) or (other>=0 and other!=idx)):difficult=true
	var surface=str(landscape.get("cells",{}).get(p,terrain.get(p,"")))
	var racial_cost=ExtendedSpecies.terrain_cost(units[idx],surface)
	if racial_cost==1:difficult=false
	elif racial_cost==2:difficult=true
	return (10 if difficult else 5) + (5 if units[idx].prone else 0)
func paths(idx: int, budget: int, avoid_hazards=false) -> Dictionary:
	var start: Vector2i = units[idx].pos
	if Charms.dancing(units[idx]) or ControlMagic.locked(units[idx]) or units[idx].get("restrained",false) or units[idx].get("adhered",false) or units[idx].has("gripped_by"): return {}
	var check_aura=units.any(func(o):return o.get("focus",{}).get("spell","")=="Spirit Guardians")
	var speeds={}
	var start_speed:int=Zones.speed_at(self,idx,start,Zones.base_speed(units[idx])) if check_aura else 0
	var best: Dictionary = {}
	best[start] = {"cost":0,"path":[],"diagonals":0}
	var pending: Array = [start]
	var costs: Dictionary = {}
	var offsets: Array[Vector2i] = [Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1),Vector2i(0,-1),Vector2i(-1,0),Vector2i(1,0),Vector2i(0,1)]
	while not pending.is_empty():
		pending.sort_custom(func(a,b): return best[a].cost < best[b].cost if best[a].cost != best[b].cost else best[a].diagonals < best[b].diagonals)
		var p: Vector2i = pending.pop_front()
		for offset in offsets:
			var n: Vector2i = p + offset
			if not costs.has(n):
				var legal=footprint_clear(idx,n,true) and SiegeHeight.defended_cell(self,idx,n)
				if legal and avoid_hazards and (Zones.known_thorns(self,idx,n) or Hazards.dangerous(self,idx,n)):legal=false
				costs[n]=step_cost(idx,n) if legal else -1
			if costs[n]<0 or not SiegeHeight.step(self,idx,p,n):continue
			var fear_idx: int = units[idx].get("spell_fear",units[idx].get("fear",-1))
			if fear_idx >= 0 and units[fear_idx].hp > 0 and distance_ft(n,units[fear_idx].pos) < distance_ft(p,units[fear_idx].pos): continue
			var cost: int = best[p].cost + costs[n]
			if Wild.active(units[idx]) and not units[idx].flying and units[idx].wild_mode=="Swim" and terrain.get(n,"")!="river" and terrain.get(p,"")!="river" and landscape.get("cells",{}).get(n,"")!="shallow water":continue
			var diagonals: int = best[p].diagonals + (1 if offset.x != 0 and offset.y != 0 else 0)
			var allowed=budget
			if check_aura:
				if not speeds.has(p):speeds[p]=Zones.speed_at(self,idx,p,Zones.base_speed(units[idx]))
				allowed+=(speeds[p]-start_speed)*(1+units[idx].get("dash_count",0)+int(budget>units[idx].remaining))
			if cost>allowed:continue
			if best.has(n) and (best[n].cost < cost or (best[n].cost == cost and best[n].diagonals <= diagonals)): continue
			var route: Array = best[p].path.duplicate()
			route.append(n)
			best[n] = {"cost":cost,"path":route,"diagonals":diagonals}
			if not pending.has(n): pending.append(n)
	best.erase(start)
	for cell in best.keys():
		if not footprint_clear(idx,cell,false):best.erase(cell)
	return best
func color_action(b: Button, color: Color):
	Folio.action(b,color)
# A paid Attack action leaves weapon strikes, never additional general
# actions. Keep the counter on the combatant so suspend/resume preserves it.
func pending_swings(h)->int:
	return maxi(0,int(h.get("swings",0)))+maxi(0,int(h.get("breath_extra",0)))

func take_swing(h):
	if h.get("swings",0)>0:h.swings-=1
	elif h.get("breath_extra",0)>0:h.breath_extra-=1

func swings_available(i:int)->int:
	var h=units[i]
	if not h.hero or h.hp<=0 or h.get("incapacitated",false) or h.get("lethargy",false):return 0
	return pending_swings(h)+int(h.get("rampage_attack",false))+attacks_per_action(i)*Focus.normal(h)+int(h.get("haste_action",false))

func toggle_attack():
	spell_choice = ""
	if busy or finished or modal_pending or auto_combat or swings_available(order[turn])<=0:return
	targeting = not targeting
	if targeting:
		arena.track_actor(order[turn])
		arena.track_prompt=true
	else:
		arena.track_prompt=false
	refresh_combat()
func toggle_jump():
	spell_choice = ""
	if busy or finished or modal_pending or auto_combat:return
	var idx: int = order[turn]
	if not units[idx].hero or units[idx].hp <= 0 or units[idx].get("incapacitated",false) or units[idx].get("restrained",false) or units[idx].get("gripped_by") or units[idx].get("flying",false):return
	if units[idx].actions_left <= 0 and not units[idx].get("haste_action",false):return
	if units[idx].prone:return
	jumping = not jumping
	if jumping:targeting = false
	if jumping:
		arena.track_actor(idx)
		arena.track_prompt=true
	else:
		arena.track_prompt=false
	refresh_combat()
func jump_distance(idx: int) -> int:
	var u: Dictionary = units[idx]
	var reach: int = int(u.stats[0])
	if u.longstrider:reach += 10
	# 5e: running long jump needs at least 10 ft of movement first.
	var moved: int = maxi(0,int(u.get("turn_speed",u.speed)) - int(u.remaining))
	return floori(float(reach) * (0.5 if moved < 10 else 1.0))
func jump_cells(idx: int) -> Dictionary:
	var u: Dictionary = units[idx]
	var budget: int = jump_distance(idx)
	var out: Dictionary = {}
	if budget <= 0 or u.get("flying",false):return out
	var max_sq: int = budget * budget
	for y in range(u.pos.y - 20, u.pos.y + 21):
		for x in range(u.pos.x - 20, u.pos.x + 21):
			var p := Vector2i(x, y)
			if p == u.pos:continue
			var d: int = u.pos.distance_squared_to(p) * 25
			var straight_cells: int = maxi(absi(p.x - u.pos.x), absi(p.y - u.pos.y))
			var clearance: bool = true
			# A jump arcs over intervening squares, but the landing square and
			# the flight line must not pass through solid walls or the gate.
			for s in range(1, straight_cells):
				var mid: Vector2i = Vector2i(((Vector2(u.pos).lerp(Vector2(p), float(s) / float(straight_cells)) + Vector2(0.5, 0.5)).floor()))
				if terrain.has(mid) and terrain[mid] == "wall":clearance = false;break
			if not clearance or d > max_sq:continue
			if not footprint_clear(idx, p, true):continue
			if not SiegeHeight.placement(self, idx, p):continue
			out[p] = {"cost": 0, "path": []}
	return out
func request_jump(cell: Vector2i):
	var idx: int = order[turn]
	var u: Dictionary = units[idx]
	jumping = false
	if busy or finished or modal_pending or not u.hero or u.hp <= 0:return
	if not jump_cells(idx).has(cell):
		combat_note(u.name+" cannot reach that square with a jump (%d ft)."%jump_distance(idx),"status")
		refresh_combat()
		return
	player_jump(idx, cell)
func player_jump(idx: int, dest: Vector2i):
	if busy or finished or idx != order[turn]:return
	var u: Dictionary = units[idx]
	if not Focus.spend(u, false):return
	targeting = false
	jumping = false
	busy = true
	var epoch := generation
	var drop: int = maxi(0, SiegeHeight.height(self, u.pos) - SiegeHeight.height(self, dest))
	var from: Vector2i = u.pos
	refresh_combat()
	# Single graceful arc along arena step animation, no pathing/reactions.
	u.pos = dest
	Records.add(u, "feet", maxi(0, u.pos.distance_squared_to(from)) )
	arena.follow_step(idx, from, clampf(0.22 + float(distance_ft(from, dest)) * 0.004, 0.22, 0.5) / Catalogue.rate(self, idx))
	await get_tree().create_timer(0.3 / Catalogue.rate(self, idx)).timeout
	if epoch != generation:return
	arena.settle_step()
	play_sound("footstep")
	write_log("%s leaps (%d,%d) \u2192 (%d,%d) \u2014 %d ft jump."%[u.name, from.x + 1, from.y + 1, dest.x + 1, dest.y + 1, distance_ft(from, dest)])
	if drop >= 5:
		var dice: int = drop / 10
		var fell: int = 0
		var pool: Array = []
		for n in dice:
			var face: int = rng.randi_range(1, 6)
			fell += face
			Damage.record(pool, 6, face)
		if fell > 0:
			await Damage.play(self, epoch, "Falling %d ft"%drop, dest, pool, fell, false, {"quick": true})
			if epoch != generation:return
			await wizard_damage(idx, element_damage(u, "bludgeoning", fell), false, epoch, true, "%d ft fall"%drop, idx)
			if epoch != generation:return
		if u.hp > 0:
			u.prone = true
			combat_note(u.name+" lands prone after the %d ft fall."%drop,"status")
	busy = false
	if not check_end() and u.hp <= 0:advance_turn()
	else:refresh_combat()

func threats(idx: int, a: Vector2i, b: Vector2i) -> Array:
	var result: Array = []
	if units[idx].disengaged or units[idx].get("flying",false) or Wild.has_trait(units[idx],"Agile"): return result
	for j in range(units.size()):
		var enemy: Dictionary = units[j]
		if BoyzTraits.avoids(self,idx,j):continue
		var taunter=BoyzTraits.panache_owner(self,j)
		if taunter>=0 and taunter!=idx:continue
		if not present(j) or (Stealth.sense(self,j,idx,a)!="Blindsight" and (Charms.blind(enemy) or fog_between(enemy.pos,a))):continue
		if enemy.hp > 0 and enemy.hero != units[idx].hero and enemy.reaction and not enemy.get("flying",false) and not enemy.ranged and not Stealth.unseen(self,idx,j,a) and visible_between(enemy.pos,a) and unit_distance(j,idx,enemy.pos,a) <= melee_reach(j) and unit_distance(j,idx,enemy.pos,b) > melee_reach(j): result.append(j)
	return result
func refresh_combat():
	watch.check(self)
	if adventure_battle and is_instance_valid(save_turn_button):
		save_turn_button.disabled=not can_suspend()
		if can_suspend():store_turn.call_deferred(generation)
	if adventure_battle and objectives!=null and is_instance_valid(objectives.hud):
		objectives.hud.text = objectives.status(self)
		arena.objective_cells = objectives.marks
	var idx: int = order[turn]
	var u: Dictionary = units[idx]
	arena.current = idx if not finished else -1
	arena.locked = busy or finished or auto_combat or u.has("guest_key") or u.get("lethargy",false) or Surge.transformed(u)
	arena.reachable = jump_cells(idx) if jumping else (paths(idx,u.remaining) if not u.get("restrained",false) and not busy and not finished and u.hero and not u.has("guest_key") and u.hp > 0 and not targeting else {})
	arena.targets.clear()
	arena.range_normal = 0
	arena.range_long = 0
	arena.spell_cells.clear()
	arena.spell_mode = spell_choice
	arena.spell_range = 0
	arena.danger=false
	arena.target_prompt=""
	arena.selected_targets=[]
	if MapTargets.active(self):
		arena.locked=false;arena.reachable.clear()
		arena.targets.assign(map_selector.candidates())
		arena.selected_targets.assign(map_selector.selected)
		arena.target_prompt=map_selector.title
		arena.spell_mode=map_selector.title
		arena.spell_range=map_selector.reach
		for j in arena.targets:
			for cell in footprint_cells(j,units[j].pos):arena.spell_cells[cell]=true
	elif Spirit.aiming(self):
		arena.reachable.clear()
		if not busy and Spirit.available(self,idx):
			arena.spell_cells=Spirit.moves(self,idx)
			arena.targets.assign(Spirit.targets(self,idx))
	elif spell_choice!="" and spell_payment in ["breath","step"]:
		arena.danger=spell_payment=="breath"
		arena.spell_range=(15 if spell_choice=="Cone" else 30) if arena.danger else 60
	elif spell_choice!="" and spell_payment=="monk":
		for j in units.size():
			if Kit.eligible(self,j):arena.targets.append(j)
	elif spell_choice!="" and spell_payment=="index":
		var spell_spec=Magic.ALL[spell_choice]
		arena.spell_range=15 if spell_choice=="Thunderwave" else spell_spec.r
		if spell_choice=="True Strike":arena.spell_range=weapon_data(idx).long
		if spell_choice=="Call Lightning":arena.spell_range=0 if slot_level==-4 else 60
		arena.danger=spell_choice in ["Fear","Grease","Hypnotic Pattern"] or (spell_spec.k=="damage" and spell_spec.s!="" and not Magic.safe_allies(u,spell_choice))
	elif spell_choice != "" and class_index(idx) == 1:
		var data: Array = wizard_data()
		if not data.is_empty() and data[3] in ["attack","rays","missile"] and int(data[2]) > 5: arena.spell_range = int(data[2])
	if spell_choice != "" and not busy and not Spirit.aiming(self) and not MapTargets.active(self):
		for y in range(map_size.y):
			for x in range(map_size.x):
				var p := Vector2i(x,y)
				if valid_spell_cell(p): arena.spell_cells[p] = true
		arena.reachable.clear()
	if targeting and not busy and not finished and not MapTargets.active(self):
		if u.ranged:
			var ranges: Dictionary = weapon_data(idx)
			arena.range_normal = int(ranges.normal)
			arena.range_long = int(ranges.long)
		for j in range(units.size()):
			if units[j].hp > 0 and units[j].hero != u.hero and legal_attack(idx,j): arena.targets.append(j)
	arena.queue_redraw()
	turn_label.text = 'ROUND %d  |  %s  |  %d ft remaining  |  %s'%[round_no,u.name,u.remaining,'%d action(s) ready'%u.actions_left if u.actions_left > 0 else 'Action spent'] if not finished else 'ENCOUNTER COMPLETE'
	end_button.disabled = busy or finished or auto_combat or u.has("guest_key") or not u.hero or u.hp <= 0 or MapTargets.active(self)
	var can_end=not end_button.disabled
	if Surge.transformed(u):end_button.disabled=true
	Potions.update(self,idx)
	var spent=end_button.disabled or Focus.normal(u)<=0
	if is_instance_valid(auto_button):
		auto_button.text = "Auto-Combat: ON (Space to stop)" if auto_combat else "Auto-Combat: OFF"
		if watch.reason and not auto_combat:auto_button.text="Resume Auto-Combat"
		auto_button.disabled = finished or (busy and not auto_combat) or modal_pending
	disengage_button.disabled = end_button.disabled or u.actions_left <= 0
	attack_button.disabled = disengage_button.disabled
	attack_button.tooltip_text = "Prone: attack rolls have disadvantage." if u.prone else "Select an enemy to attack."
	dodge_button.disabled = spent
	dash_button.disabled = disengage_button.disabled
	if is_instance_valid(jump_button):
		jump_button.disabled = end_button.disabled or u.actions_left <= 0 or u.prone or u.get("restrained",false) or u.get("gripped_by") or u.get("flying",false)
		jump_button.text = "Cancel Jump" if jumping else "Jump"
		jump_button.tooltip_text = "Action \u2022 5e Long Jump %d ft (Strength %d, standing if <10 ft moved). Click a highlighted square. Leaping off a rampart: falling damage + prone on landing."%[jump_distance(idx),int(u.stats[0])] if u.hero else jump_button.tooltip_text
	escape_button.visible = u.hero and bool(u.get("restrained",false))
	escape_button.text = "Escape Burning Web" if u.get("burning_web",false) else ("Break Rope" if u.get("entangled_rope",false) else "Escape Vines")
	escape_button.tooltip_text="Action • Strength check against DC 16 to break the rope." if u.get("entangled_rope",false) else "Action • Attempt a Strength check to escape restraint."
	if u.get("adhered",false):
		escape_button.visible=true
		escape_button.text="Break Free"
		escape_button.tooltip_text="Action • Athletics or Acrobatics against DC 13, with disadvantage on the sticky hide. The mimic has advantage against you until you escape."
	if u.hero and (u.has("gripped_by") or u.has("wild_web")):
		escape_button.visible=true
		escape_button.text="Cut Web" if u.has("wild_web") else "Escape Grapple"
		escape_button.tooltip_text="Attack the web (AC 10, %d HP)."%u.wild_web if u.has("wild_web") else "Action • Athletics or Acrobatics against DC %d."%u.grip_dc
	escape_button.disabled = spent
	repeat_button.visible=u.hero and u.get("focus",{}).get("spell","") in ["Call Lightning","Heat Metal"]
	if repeat_button.visible:
		repeat_button.text="Call lightning again" if u.focus.spell=="Call Lightning" else "Heat metal again"
		repeat_button.tooltip_text=("Magic action • strike under the cloud" if u.focus.spell=="Call Lightning" else "Bonus action • object must still be worn or held within 60 ft")+" • no additional slot"
		repeat_button.disabled=busy or finished or auto_combat or not Craft.can_repeat(self,idx)
	stabilize_button.visible=u.hero and not FirstAid.targets(self,idx).is_empty()
	stabilize_button.disabled=spent
	wake_button.visible=u.hero and not ControlMagic.shake_targets(self,idx).is_empty()
	wake_button.disabled=spent
	notice_spikes.visible=u.hero and not Zones.unknown(self,idx).is_empty()
	notice_spikes.disabled=spent
	search_button.visible=units.any(func(e):return not e.hero and e.hp>0 and e.hidden)
	search_button.disabled = spent or not Stealth.candidates(self,idx)
	search_button.tooltip_text="Action • Roll Perception against hidden opponents’ saved Stealth. Walls block searches. Search close by in fog."
	hide_button.disabled = disengage_button.disabled or not can_hide(idx)
	hide_button.tooltip_text = "Action • "+Stealth.hint(self,idx)
	attack_button.text = 'Cancel Attack' if targeting else ('Attack (Ranged)' if u.ranged else 'Attack (Melee)')
	swap_button.text = 'Equip Melee' if u.ranged else 'Equip Ranged'
	swap_button.disabled = end_button.disabled or u.other_spent
	prone_button.text = 'Stand Up' if u.prone else 'Go Prone'
	prone_button.disabled = end_button.disabled or (u.prone and not can_stand(idx))
	utilize_button.visible=u.hero and u.get("haste_action",false) and u.other_spent
	utilize_button.disabled=end_button.disabled or not utilize_button.visible
	other_status.text = 'OTHER — '+('Spent' if u.other_spent else 'Ready')+'  /  MOVEMENT'
	action_status.text = 'ACTION • ' + ('%d ready'%u.actions_left if u.actions_left > 0 else 'Spent') + (' — select highlighted enemy' if targeting else '')
	bonus_status.text = 'BONUS ACTION — '+('Spent' if u.bonus_spent else 'Ready')
	active_summary.text = "%s • %s\nHP %d/%d%s  |  AC %d  |  %s"%[u.name,class_name_for(idx),u.hp,u.max_hp,TempHP.suffix(u),displayed_ac(u),weapon_data(idx).name]
	active_summary.tooltip_text=TempHP.HELP
	active_summary.tooltip_text = ac_breakdown(idx)
	if campaign.get("module","")=="strahd" and flag("final") and not flag("coffin"):
		preload("res://ravenloft_finale.gd").ensure_hunt(self)
		active_summary.text+="\nCOFFIN PURSUIT • %d beats remain"%campaign.coffin_clock
	var effects=Kit.status(u)
	if effects!="":active_summary.text+="\n"+effects
	if u.has("focus"):
		active_summary.text+="\nConcentration • %s • %d rounds"%[u.focus.spell,Focus.left(self,idx)]
		active_summary.tooltip_text+="\nConcentrating on "+u.focus.spell
	if u.get("haste_action",false):
		action_status.text="HASTE • 1 strike, Dash, Disengage or Hide" if spent else "ACTION • %d ready  +  Haste"%Focus.normal(u)
	class_box.visible = u.hero
	Feral.refresh_lunar(self,u)
	relic_power_button.visible=u.hero and Relics.worn(u).any(func(n):return Relics.data[n].has("power"))
	relic_power_button.disabled=end_button.disabled
	second_wind_button.visible = u.hero and class_index(idx) == 0
	action_surge_button.visible = u.hero and class_index(idx) == 0 and hero_level(idx) >= 2
	second_wind_button.text = 'Second Wind (%d/2)'%u.second_wind if u.hero else 'Second Wind — unavailable'
	second_wind_button.disabled = end_button.disabled or u.bonus_spent or u.second_wind <= 0 or u.hp >= u.max_hp
	action_surge_button.text = 'Action Surge (%d/1)'%u.action_surge if u.hero else 'Action Surge — unavailable'
	action_surge_button.disabled = end_button.disabled or u.action_surge <= 0 or u.get("lethargy",false)
	technique.visible=u.hero and ((class_index(idx)==4 and u.level>=2) or class_index(idx)==8 or (class_index(idx)==10 and u.level>=2) or (class_index(idx)==11 and u.level>=2))
	technique.text={4:"Reckless Attack"+("  ✓" if u.get("reckless",false) or u.get("reckless_pending",false) else ""),8:"Unarmed Strike",10:"Recover slot • %d SP"%u.get("sp",0),11:"Magical Cunning"}.get(class_index(idx),"")
	technique.disabled=end_button.disabled or (u.bonus_spent if class_index(idx)!=11 else (spent or u.get("cunning_used",false)))
	kit_button.visible=u.hero and Kit.POWER[class_index(idx)]!="" and Kit.charges(self,u,u.level)>0
	kit_button.text=Kit.POWER[class_index(idx)]+" (%d)"%u.get("power",0)
	kit_button.disabled=end_button.disabled or u.bonus_spent or u.get("power",0)<=0 or (class_index(idx) in [4,7,10] and (u.get("rage",false) or u.get("beast",false) or u.get("innate",false)))
	spell_button.visible=u.hero and Magic.caster(self,u)
	spell_button.text="Cancel Spell" if spell_choice!="" else "Cast Spell"
	if spell_choice!="":action_status.text="Target • "+spell_choice+"   /   Esc to cancel"
	spell_button.disabled=end_button.disabled or (spent and u.bonus_spent and spell_choice=="")


	spell_button.tooltip_text = "Cancel targeting without using a slot." if spell_choice!="" else "Prepared spells, available slots and casting costs. Bonus spells use a bonus action."
	Spirit.update(self,idx)
	kit_button.tooltip_text=preload("res://ability_help.gd").power(self,u)
	if class_index(idx)==4:technique.disabled=end_button.disabled or u.get("attack_started",false)
	technique.tooltip_text=preload("res://ability_help.gd").technique(self,u)
	if Wild.druid(u):
		kit_button.disabled=end_button.disabled or u.get("lethargy",false)
		kit_button.text="Wild Shape  •  %d   /   Druid"%u.get("power",0)
		kit_button.tooltip_text=preload("res://ability_help.gd").power(self,u)
		if Wild.active(u):
			swap_button.disabled=true
			swap_button.text="Gear merged"
			attack_button.text="Cancel Attack" if targeting else u.wild_attack
			if u.get("rampage_attack",false):attack_button.disabled=end_button.disabled
			if not Wild.moon(u) and spell_choice=="":spell_button.disabled=true
			spell_button.tooltip_text="Circle spells only while shifted." if Wild.moon(u) else "Revert to cast spells. Existing concentration continues."
			attack_button.tooltip_text=Grove.info(self,u,u.wild_form)
	if Kit.guides_pack(u):
		kit_button.visible=true
		kit_button.text="Guide pack"
		kit_button.tooltip_text="Free • While concentrating on Conjure Animals, after you move\nMove the pack center up to 30 ft from its current center, to a visible valid square. No additional slot. Move again to guide it again."
		kit_button.disabled=end_button.disabled or not u.get("pack_move",false)
	if spell_choice=="Flurry":kit_button.text="Cancel Flurry"
	if spell_choice=="Unarmed Strike":technique.text="Cancel Strike"
	disengage_button.tooltip_text="Action • Move without provoking opportunity attacks this turn."
	dash_button.tooltip_text="Action • Gain extra movement equal to your speed this turn."
	dodge_button.tooltip_text="Action • Visible foes attack you with disadvantage until your next turn."
	swap_button.tooltip_text="Use your equipment interaction to switch between melee and ranged gear."
	prone_button.tooltip_text="Spend half your speed to stand." if u.prone else "Drop prone. Distant attacks have disadvantage. Nearby attacks have advantage."
	end_button.tooltip_text="Pass play to the next combatant. Unspent actions and movement expire."
	second_wind_button.tooltip_text="Bonus action • Spend 1 use • Self\nHeal 1d10 + %d Fighter level HP, capped at maximum. Requires missing HP. Two uses maximum; recover one on a short rest, all on a long rest.\n%d uses remaining."%[u.get("level",1),u.get("second_wind",0)]
	action_surge_button.tooltip_text="Free • Spend 1 use • Self\nGain one additional action this turn. Cannot use while lethargic after Haste. One use returns on a short or long rest.\n%d uses remaining."%u.get("action_surge",0)
	maneuver_button.tooltip_text="Free selection • Battle Master\nChoose Trip, Precision or Menacing Attack before attacking. One superiority die is spent only when triggered; no extra action cost. Selection resets each turn. Dice recover on a short or long rest. Hover over each option for its effect.\n%d d%d dice remaining."%[u.get("superiority",0),10 if u.get("level",1)>=10 else 8]
	maneuver_button.text = 'Maneuver: %s (%d)'%[u.maneuver if u.maneuver != '' else 'Off',u.superiority]
	maneuver_button.visible = u.hero and class_index(idx) == 0 and hero_level(idx) >= 3 and u.get("subclass","")=="Battle Master"
	maneuver_button.disabled = end_button.disabled or u.superiority <= 0 or u.actions_left <= 0
	for rb in rogue_buttons:
		if rb.text.ends_with("Hide"):
			rb.visible=Stealth.bonus_hide(self,idx)
			rb.tooltip_text="Bonus action • "+Stealth.hint(self,idx)
		else:rb.visible=u.hero and class_index(idx)==3 and hero_level(idx)>=2 and (rb.text!="Fast Hands" or Paths.path(u)=="Thief")
		rb.disabled = end_button.disabled or u.bonus_spent or (rb.text.ends_with("Hide") and not can_hide(idx)) or (rb.text == "Fast Hands" and not u.other_spent)
	Heritage.refresh(self,u)
	SpeciesCore.refresh(self,u)
	ExtendedSpecies.refresh(self,u)
	end_button.disabled=not can_end
	if u.hero and pending_swings(u)>0 and swings_available(idx)>0:
		var hits=swings_available(idx)
		attack_button.disabled=end_button.disabled
		maneuver_button.disabled=end_button.disabled or u.superiority<=0
		attack_button.text="Cancel Attack" if targeting else "Attack ×%d"%hits
		attack_button.tooltip_text="Choose another target. You can move between strikes."
		if spell_choice=="":action_status.text="%d attacks left   •   Includes 1 from Haste"%hits if u.get("haste_action",false) else "%d strike%s left   •   Move or attack again"%[hits,"" if hits==1 else "s"]
	if Surge.transformed(u):action_status.text="WILD MAGIC • Unable to act. End turn."
	action_status.add_theme_color_override('font_color',Color('#93d8a1'))
	deck.refresh(idx)
	arena.lens.rebuild()
	refresh_tracker()
	inspect(selected,false)
func begin_turn():
	watch.check(self)
	auto_action_epoch=-1
	wall_points.clear()
	turn_stamp += 1
	var acting=units[order[turn]]
	acting.erase("prone_notice_turn")
	acting.erase("breath_extra")
	acting.erase("swings")
	acting.has_acted=true
	Feral.began(self,order[turn])
	NewPaths.start(self,acting)
	if acting.hero and not acting.dead:Records.add(acting,"turns" if acting.hp>0 else "down_turns")
	slot_cast_this_turn = false
	spell_choice = ""
	targeting = false
	var idx: int = order[turn]
	var u: Dictionary = units[idx]
	# Expire before allocating the turn, including when the caster is the target.
	if u.has("focus") and Focus.left(self,idx)==0:end_concentration(idx)
	Charms.expire(self,idx)
	var defense_epoch=generation
	await TownDefenses.turn_hazard(self,idx,defense_epoch)
	if generation!=defense_epoch:return
	if check_end():return
	if u.has("spirit"):
		u.spirit.strike=false
		u.spirit.meta=""
	u.feline_moved=false
	u.erase("aura_base")
	u.dash_count=0
	Origin.start_turn(self,idx)
	SpeciesCore.turn_start(self,u)
	ExtendedSpecies.start_turn(self,u)
	u.turn_speed = maxi(0,int(u.get("fly_speed",u.speed) if u.get("flying",false) else u.speed) + (10 if u.longstrider else 0) - (10 if u.slow else 0) + SpeciesCore.speed_bonus(u))
	if class_index(idx)==8 and u.level>=2 and u.equipment.Armor=="":u.turn_speed+=15 if u.level>=6 else 10
	if class_index(idx)==4 and u.level>=5 and u.equipment.Armor!="Chain mail":u.turn_speed+=10
	if round_no==1 and Paths.path(u)=="Gloom Stalker":u.turn_speed+=10
	if NewPaths.path(u)=="Scout" and u.level>=9:u.turn_speed+=10
	if u.get("haste",false):u.turn_speed*=2
	if Wild.active(u):
		u.slow_active=u.slow
		u.turn_speed=Wild.speed(self,idx)
	if u.get("spell_slow",false):u.turn_speed=floori(u.turn_speed*.5)
	u.remaining = 0 if ControlMagic.locked(u) or u.get("restrained",false) or u.get("adhered",false) or u.has("gripped_by") else u.turn_speed
	if u.has("gripped_by"):u.grip_budget=u.turn_speed
	Zones.update_speed(self,idx)
	u.reckless=false
	u.reckless_pending=false
	u.attack_started=false
	Effects.start_speed_turn(u)
	u.acted = false
	u.haste_action = u.get("haste",false)
	u.actions_left = 1 + int(u.haste_action)
	u.maneuver = ""
	u.bonus_spent = false
	u.other_spent = false
	if u.get("shielded",false):combat_note(u.name+" • Shield expires • −5 AC.")
	u.shielded=false
	u.reaction = u.hp > 0
	if u.has("arc_reaction"):u.arc_reaction=u.reaction
	if u.get("incapacitated",false):
		u.prior_reaction=u.reaction
		ControlMagic.refresh(u)
		u.actions_left=0
		u.bonus_spent=true
		u.other_spent=true
	u.disengaged = false
	u.dodging = false
	for other in units:
		if other.get("fear",-1) == idx: other.fear = -1
	selected = idx
	write_log('ROUND %d — %s begins turn.'%[round_no,u.name])
	var monster_epoch=generation
	busy=true
	await ExtendedSpecies.start_damage(self,idx,monster_epoch)
	if generation!=monster_epoch:return
	await Bestiary.start_turn(self,idx,monster_epoch)
	if generation!=monster_epoch:return
	busy=false
	if check_end():return
	if u.hp>0 and u.has("slow_active_source"):
		combat_note("%s • %s • %s"%[u.name,u.slow_active_source,Effects.penalty_text("slow_active",u.slow_active_source)],"status")
	if u.has("arc_states") or Focus.name_of(self,idx)=="Cloudkill":
		var effect_epoch=generation
		busy=true
		await Hazards.drift(self,idx,effect_epoch)
		if generation!=effect_epoch:return
		if u.hp>0:await Charms.start_turn(self,idx,effect_epoch)
		if generation!=effect_epoch:return
		busy=false
		if check_end():return
		if not u.hero and u.hp<=0:
			advance_turn.call_deferred()
			return
	if u.has("chaos_clock") or u.get("surge_return",0)>0:
		var magic_epoch=generation
		busy=true
		await Surge.begin(self,idx,magic_epoch)
		if generation!=magic_epoch:return
		busy=false
		if check_end():return
		if Surge.transformed(u):
			u.reaction=false
			combat_note(u.name+" cannot act in this form.")
			advance_turn.call_deferred()
			return
	if u.get("lethargy",false):
		u.recover_at_end=true
		u.remaining=0
		u.turn_speed=0
		u.haste_action=false
		u.actions_left=0
		u.bonus_spent=true
		u.other_spent=true
		u.reaction=false
	if u.get("stunned_once",false):
		u.erase("compulsion")
		u.erase("stunned_once")
		combat_note(u.name+" • Stunned by Undead Fortitude • turn skipped.")
		advance_turn.call_deferred()
		return
	if u.get("bound",false) and u.hp>0:
		Wild.leave(self,idx,"incapacitated")
		u.bound=false
		combat_note(u.name+" loses this turn and breaks free.", "status")
		advance_turn.call_deferred()
		return
	refresh_combat()
	if is_instance_valid(arena) and not u.get("waiting_outside",false):
		arena.track_prompt=false
		arena.focus_cell(u.pos)
	if u.get("burning_web",false) and u.hp > 0:
		var burn_epoch=generation
		busy=true
		var burn: int = rng.randi_range(1,6)
		await Damage.play(self,burn_epoch,"Burning Web",u.pos,[[6,burn]],burn,false,{"quick":true})
		if burn_epoch!=generation:return
		combat_note("Burning Web: 1d6 [%d] fire damage to %s."%[burn,u.name], "damage")
		burn=Kit.absorb(self,u,element_damage(u,"fire",burn))
		var prior=u.hp
		u.hp = maxi(0,u.hp-burn)
		await Impact.after(self,idx,prior,burn,false,false,burn_epoch)
		if burn_epoch!=generation:return
		Records.damage({},u,prior)
		if u.hp == 0:
			u.prone = true
			u.burning_web = false
			u.restrained = false
		await damage_aftermath(idx,prior,burn,false,burn_epoch)
		if burn_epoch!=generation:return
		busy=false
		refresh_combat()
		if check_end(): return
	if u.hero and u.hp == 0:
		u.erase("compulsion")
		death_turn(idx,generation)
		return
	if u.get("lethargy",false):
		skip_lethargy(idx,generation)
		return
	if u.hero and u.has("spell_fear") and not u.get("incapacitated",false):
		var fear_epoch=generation
		busy=true
		var fled=await Charms.act(self,idx,fear_epoch)
		if generation!=fear_epoch:return
		busy=false
		if fled:
			advance_turn.call_deferred()
			return
	if u.hero and u.get("incapacitated",false):
		busy=true
		var held_epoch=generation
		await flash(u.pos,"ability",ControlMagic.state(u).to_upper(),held_epoch,.5)
		if held_epoch!=generation:return
		busy=false
		advance_turn.call_deferred()
		return
	if u.hero and u.has("dropped_weapon"):
		ControlMagic.retrieve(self,idx)
		refresh_combat()
	if not u.hero: enemy_turn(generation)
	elif auto_combat or u.has("guest_key"): auto_hero_turn(generation)

func skip_lethargy(idx:int,epoch:int):
	busy=true
	refresh_combat()
	combat_note(units[idx].name+" • Lethargy • Cannot move or act this turn.","status")
	await flash(units[idx].pos,"ability","LETHARGY",epoch,1.0)
	if generation!=epoch:return
	busy=false
	advance_turn()

const Effects=preload("res://battle_effects.gd")
const Aoe=preload("res://area_traces.gd")
const Dice=preload("res://dice_stage.gd")
const Damage=preload("res://damage_roll.gd")
const Carry=preload("res://carrying.gd")
const Inspect=preload("res://item_details.gd")
const AttackArt=preload("res://monster_art.gd")
const MonsterFX=preload("res://monster_fx.gd")

func attack_profile(actor,title,mode,element=""):
	var u=units[actor]
	var source=skirmish.source if skirmish.active and not u.hero else {}
	if u.has("revised") and element=="" and mode in ["melee","ranged"]:element=Bestiary.TYPED.get(title,"")
	return AttackArt.profile(title,mode,source,u.get("kind",""),element)

func check_end() -> bool:
	watch.check(self)
	if finished: return true
	TownDefenses.update(self)
	var heroes_alive: bool = false
	var enemies_alive: bool = false
	for u in units:
		if u.get("waiting_outside",false):continue
		if u.get("surrendered",false):continue
		if u.hp > 0 or u.get("pending_arrival",false):
			if u.hero:
				if not TownDefenses.active(self) or not u.has("guest_key"):heroes_alive = true
			else: enemies_alive = true
	if not heroes_alive or not enemies_alive or TownDefenses.lost(self):
		for u in units:
			if TownDefenses.active(self) and u.hero and u.hp<=0:u.defense_downed=true
		finished = true
		auto_combat = false
		var victory: bool = heroes_alive and not enemies_alive and not TownDefenses.lost(self)
		write_log('VICTORY — opposition defeated or driven off.' if victory else 'DEFEAT — town objective lost or all player heroes downed.' if TownDefenses.active(self) else 'DEFEAT — all heroes downed.')
		call_deferred("show_battle_result",victory,generation)
	return finished

func show_battle_result(victory: bool,epoch: int):
	if epoch != generation or not finished: return
	if adventure_battle:
		module_battle_result(victory)
		return
	var recovered:Array[int]=[]
	if victory:recovered=recover_survivors()
	var recovered_weapons=Throws.recover(self) if victory else ""
	sound.result(victory)
	modal_pending = true
	arena.active = false
	var dialog := AcceptDialog.new()
	dialog.title = "ENCOUNTER COMPLETE"
	dialog.ok_button_text = "End Battle"
	add_child(dialog)
	var content := book_frame(adventure_scroll(dialog),Color("#253b30") if victory else Color("#452a2d"))
	var heading := label(content,"VICTORY" if victory else "DEFEAT",42,Color("#e7c783") if victory else Color("#ef9990"))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var message := label(content,"All enemies have been defeated!" if victory else "All heroes are downed. The encounter is lost.",19)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label(content,"Rounds: %d • Test arena: 0 XP / 0 GP • No saved changes"%round_no,15).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if victory:Reports.show(self,content,Reports.build(self,map_title,[],recovered_weapons))
	content.add_child(HSeparator.new())
	for i in units.size():
		if units[i].hero:result_row(content,i,recovered)
	add_result_log(dialog)
	dialog.dialog_close_on_escape = false
	dialog.confirmed.connect(func():
		if epoch == generation: show_start())
	dialog.canceled.connect(func():
		if epoch == generation: popup_safe(dialog, Vector2i(820,690) if victory else Vector2i(640,520)))
	dialog.close_requested.connect(func():
		if epoch == generation: popup_safe(dialog, Vector2i(820,690) if victory else Vector2i(640,520)))
	popup_safe(dialog, Vector2i(820,690) if victory else Vector2i(640,520))

func request_end_turn():
	if busy or finished or modal_pending or auto_combat: return
	var u: Dictionary = units[order[turn]]
	# This confirm IS the one prone warning for ending the turn prone; mark it
	# decided so no second prompt (map click / shortcut) can fire this turn.
	if u.prone:u.prone_notice_turn=turn_stamp
	if not u.hero or u.hp <= 0: return
	if pending_swings(u)>0 and u.hp>0 and not u.get("incapacitated",false):
		confirm_combat("End turn early?","%d weapon attack(s) left. End turn and give them up?"%pending_swings(u)+(" You will remain prone." if u.prone else ""),advance_turn)
	elif u.prone:
		confirm_combat("End turn while prone?", "You are prone. Attacks against you from within 5 ft have advantage; attacks from farther away have disadvantage. Remain prone and end your turn?",advance_turn)
	else: advance_turn()
func advance_turn():
	if busy or finished: return
	if check_end():
		refresh_combat()
		return
	watch.check(self)
	var outgoing: int = order[turn]
	units[outgoing].erase("swings")
	units[outgoing].erase("breath_extra")
	var prior_epoch=generation
	Surge.end(self,outgoing)
	for person in units:
		if person.get("guide",-1)==outgoing and person.get("guiding_until",99999)<=round_no:person.erase("guiding_until")
		if person.get("chill_by",-1)==outgoing and person.get("chill_until",99999)<=round_no:person.erase("chill_until")
	busy=true
	Origin.end_turn(self,outgoing)
	await ExtendedSpecies.end_turn(self,outgoing,prior_epoch)
	if generation!=prior_epoch:return
	await NewPaths.end_turn(self,outgoing,prior_epoch)
	if generation!=prior_epoch:return
	await Hazards.end_turn(self,outgoing,prior_epoch)
	if generation!=prior_epoch:return
	Charms.end_turn(self,outgoing)
	await Zones.pulse(self,outgoing,prior_epoch)
	if generation!=prior_epoch:return
	await ControlMagic.end_turn(self,outgoing,prior_epoch)
	if generation!=prior_epoch:return
	await Feral.Zones.end_turn(self,outgoing,prior_epoch)
	if generation!=prior_epoch:return
	await preload("res://ravenloft_finale.gd").legendary(self,outgoing,prior_epoch)
	if generation!=prior_epoch:return
	busy=false
	if check_end():return
	BoyzTraits.end_turn(units[outgoing])
	units[outgoing].erase("moon_adv")
	if units[outgoing].get("recover_at_end",false):
		units[outgoing].erase("lethargy")
		units[outgoing].erase("recover_at_end")
		units[outgoing].reaction=units[outgoing].hp>0
		combat_note(units[outgoing].name+" recovers from lethargy.","status")
	Effects.expire_vex(units[outgoing])
	Effects.end_poison_turn(self,outgoing)
	Bestiary.end_turn(self,outgoing)
	Effects.clear_penalty(units[outgoing],"slow_active")
	units[outgoing].disengaged=false
	if adventure_battle and objectives.rules.get("mode")=="seal" and objectives.end_turn(self,units[outgoing],false): return
	
	while true:
		turn = (turn+1)%order.size()
		if turn == 0:
			if adventure_battle and objectives.rules.get("mode")=="hold" and objectives.end_turn(self,units[outgoing],true): return
			round_no += 1
			preload("res://ravenloft_finale.gd").tick(self,1)
			for absent in order:
				if not present(absent):Charms.expire(self,absent)
			Wild.round_tick(self)
			Durations.round_tick(self)
			arrive_reinforcements()
		if present(order[turn]): break
	if offer_combat_parley(): return
	if adventure_battle and objectives.negotiate(self): return
	begin_turn()
func disengage():
	var u: Dictionary = units[order[turn]]
	if busy or finished or not u.hero or u.actions_left <= 0: return
	targeting = false
	Focus.spend(u,true)
	u.disengaged = true
	combat_note(u.name+' takes Disengage.', "status")
	await player_ability('DISENGAGE')
func can_hide(idx: int) -> bool:
	return Stealth.eligible(self,idx)
func visible_between(a: Vector2i,b: Vector2i) -> bool:
	var eye_a=SiegeHeight.eye(self,a) if SiegeHeight.active(self) else 0.0
	var eye_b=SiegeHeight.eye(self,b) if SiegeHeight.active(self) else 0.0
	var steps: int = maxi(absi(a.x-b.x),absi(a.y-b.y))*4
	for k in range(1,steps):
		var p: Vector2i = Vector2i((Vector2(a).lerp(Vector2(b),float(k)/steps)+Vector2(0.5,0.5)).floor())
		if blocks_sight(p) or SiegeHeight.occludes(self,p,a,b,eye_a,eye_b): return false
	return true
func blocks_sight(p:Vector2i)->bool:
	var kind=terrain.get(p,"")
	# Open air above a pit is not a wall. Keep magical walls opaque even
	# when cast over an open gap; physical movement uses its own tile rules.
	if kind=="arcane":return true
	if kind in ["pit","chasm","river"]:return false
	if landscape.get("cells",{}).get(p,"") in ["pit","chasm"]:return false
	return kind=="wall"
func use_action(limited:bool=false) -> bool:
	spell_choice = ""
	var u: Dictionary = units[order[turn]]
	if busy or finished or not u.hero or u.actions_left <= 0: return false
	if not Focus.spend(u,limited):return false
	targeting = false
	return true
func utilize():
	var u=units[order[turn]]
	if not u.other_spent or not u.get("haste_action",false) or not use_action(true):return
	u.other_spent=false
	combat_note(u.name+" • Haste • Utilize • equipment interaction ready.","status")
	refresh_combat()

func dodge():
	if not use_action(): return
	units[order[turn]].dodging = true
	combat_note(units[order[turn]].name + ' takes Dodge until their next turn.', "status")
	await player_ability('DODGE')
func dash():
	if not use_action(true): return
	var u: Dictionary = units[order[turn]]
	var extra: int = effective_speed(order[turn])
	u.dash_count=u.get("dash_count",0)+1
	u.remaining += extra
	combat_note(u.name + ' takes Dash: +%d ft movement.' % extra, "status")
	arena.track_actor(order[turn])
	await player_ability('DASH')
func hide_action():
	var idx: int = order[turn]
	if modal_pending or not can_hide(idx) or not use_action(true): return
	busy = true
	refresh_combat()
	var epoch := generation
	await flash(units[idx].pos,'ability','HIDE',epoch,0.55)
	if epoch != generation: return
	await attempt_hide(idx)
	if epoch != generation: return
	busy = false
	refresh_combat()
func attempt_hide(idx: int):
	await Stealth.hide_unit(self,idx)
func flanked(actor: int,target: int) -> bool:
	return flank_from(actor,target,units[actor].pos)
func flank_from(actor: int,target: int,position: Vector2i) -> bool:
	if Catalogue.flanking==0 or Catalogue.flanking==1 and not units[actor].hero:return false
	if units[actor].get("incapacitated",false) or units[actor].prone or units[actor].hp <= 0 or not melee_allowed(actor,target): return false
	if unit_distance(actor,target,position,units[target].pos) != 5: return false
	var center: Vector2 = Vector2(units[target].pos)+Vector2.ONE*float(units[target].footprint)/2.0
	var first: Vector2 = Vector2(position)+Vector2.ONE*float(units[actor].footprint)/2.0-center
	for j in range(units.size()):
		if j == actor or not present(j) or units[j].has("swallowed_by") or units[j].hp <= 0 or units[j].get("incapacitated",false) or units[j].hero != units[actor].hero or units[j].prone or units[j].get("flying",false): continue
		if unit_distance(j,target,units[j].pos,units[target].pos) != 5: continue
		var second: Vector2 = Vector2(units[j].pos)+Vector2.ONE*float(units[j].footprint)/2.0-center
		if first.normalized().dot(second.normalized()) < -0.95: return true
	return false
func request_move(cell: Vector2i):
	if jumping:request_jump(cell);return
	if ProneNotice.prompt(self,"move"):return
	if busy or modal_pending or finished or not units[order[turn]].hero or not arena.reachable.has(cell): return
	var idx: int = order[turn]
	var route: Array = arena.reachable[cell].path.duplicate()
	var p: Vector2i = units[idx].pos
	var names: Array[String] = []
	for n in route:
		for j in threats(idx,p,n):
			if not names.has(units[j].name): names.append(units[j].name)
		p = n
	var notice=Stealth.route_warning(self,idx,route)
	if names:
		if notice!="":notice+="\n"
		notice+="This route may provoke a reaction from "+", ".join(names)+"."
		if units[idx].has("focus"):notice+="\nTaking damage could break concentration on "+units[idx].focus.spell+"."
	if notice!="":
		confirm_combat("Movement warning",notice+"\nContinue movement?",player_move.bind(idx,route))
	else: player_move(idx,route)
func player_move(idx: int, route: Array):
	if busy or finished or idx != order[turn]: return
	busy = true
	var epoch := generation
	refresh_combat()
	await move_route(idx,route,epoch)
	if epoch != generation: return
	busy = false
	if not check_end() and units[idx].hp <= 0: advance_turn()
	else: refresh_combat()
func move_route(idx: int, route: Array, epoch: int):
	var u: Dictionary = units[idx]
	var origin_pos: Vector2i = u.pos
	if u.get("adhered",false) or ControlMagic.locked(u):return
	for p in route:
		var cost: int = step_cost(idx,p)
		if cost > u.remaining: break
		if not SiegeHeight.step(self,idx,u.pos,p) or not footprint_clear(idx,p,true) or maxi(absi(p.x-u.pos.x),absi(p.y-u.pos.y)) != 1: break
		var blocking := occupant(p)
		if blocking >= 0 and units[blocking].hero != u.hero: break
		for j in threats(idx,u.pos,p):
			if units[j].hp <= 0 or not units[j].reaction: continue
			var info=u.name+" leaves your reach. Spend your reaction to strike?"
			if units[j].hidden:info+=" Attacking ends Hidden even on a miss."
			var take=await Triggers.take(self,units[j],"Opportunity attack",info,epoch,units[j].hidden)
			if epoch!=generation:return
			if not take:continue
			units[j].reaction = false
			combat_note(units[j].name+" uses Opportunity Attack.", "status")
			if units[j].hero:await flash(units[j].pos,"ability","OPPORTUNITY ATTACK",epoch,0.45)
			else:await announce(j,"Opportunity Attack",epoch,u.name,1.1)
			if epoch != generation: return
			await resolve_attack(j,idx,true,epoch)
			if epoch != generation or u.hp <= 0 or u.get("lethargy",false) or u.has("gripped_by") or u.get("incapacitated",false):return
		u.feline_moved=true
		u.remaining = maxi(0,u.remaining - cost)
		Records.add(u,"feet",5)
		var contacts=Stealth.new_sight(self,idx,p)
		var last_cell:Vector2i=u.pos
		u.pos = p
		Bestiary.moved(self,idx,p-last_cell)
		Feral.step(self,idx,p-last_cell)
		await Zones.moved(self,idx,last_cell,epoch)
		if generation!=epoch or u.hp<=0:return
		await Feral.Zones.contact(self,idx,epoch)
		if generation!=epoch or u.hp<=0:return
		for spot in contacts:
			arena.focus_point(MonsterFX.center(units[spot[0]]))
			await announce(spot[0],spot[2],epoch,units[spot[1]].name+" sees you • Hide remains active",1.45)
			if epoch!=generation:return
		if not Wild.active(u):
			for c in footprint_cells(idx,p): collect_ground(idx,c)
		play_sound("footstep")
		var seconds:float=.10/Catalogue.rate(self,idx)
		arena.follow_step(idx,last_cell,seconds)
		await get_tree().create_timer(seconds).timeout
		if epoch != generation: return
		arena.settle_step()
	write_log('%s moves (%d,%d) → (%d,%d); %d ft left.'%[u.name,origin_pos.x+1,origin_pos.y+1,u.pos.x+1,u.pos.y+1,u.remaining])
func request_smash(cell: Vector2i):
	var actor:int=order[turn]
	if busy or finished or modal_pending or auto_combat:return
	var u:Dictionary=units[actor]
	if not u.hero or swings_available(actor)<=0 or not Destructibles.is_destructible(self,cell):return
	var origin:Vector2i=Destructibles.nearest_origin(self,actor,cell)
	var dist:int=distance_ft(origin,cell)
	if u.ranged:
		if dist>int(weapon_data(actor).long):return
		if not visible_between(origin,cell):return
	else:
		if dist>melee_reach(actor):return
		if not visible_between(origin,cell):return
	if not Focus.spend(u,false):return
	u.swings=attacks_per_action(actor)-1
	targeting=false
	busy=true
	var epoch:int=generation
	refresh_combat()
	await Destructibles.attack(self,actor,cell,epoch)
	if epoch!=generation:return
	busy=false
	check_end()
	refresh_combat()
func token_clicked(idx: int):
	if MapTargets.active(self):map_selector.pick(idx);return
	if spell_payment=="monk" and spell_choice!="":Kit.hit(self,idx);return
	if spell_choice != "":
		cast_at(arena.hover if footprint_cells(idx,units[idx].pos).has(arena.hover) else units[idx].pos)
		return
	if targeting and arena.targets.has(idx):
		player_attack(idx)
	else: inspect(idx,false)
func player_attack(idx: int, confirmed: bool = false):
	if ProneNotice.prompt(self,"attack"):return
	if spell_choice != "": return
	var actor: int = order[turn]
	if busy or finished or auto_combat or swings_available(actor)<=0 or units[idx].hero or units[idx].hp<=0 or not legal_attack(actor,idx):return
	if modal_pending: return
	if not confirmed:
		var reasons: Array[String] = []
		if units[actor].prone: reasons.append("You are prone. This attack has disadvantage.")
		if units[actor].ranged and threatened(actor): reasons.append("A hostile creature is within 5 ft. Your ranged attack has disadvantage.")
		if units[actor].hidden and not Stealth.unseen(self,actor,idx):
			reasons.append(units[idx].name+" can see you. Hidden grants no Advantage against this target.")
		if not reasons.is_empty():
			confirm_combat("Confirm attack", "\n".join(reasons)+"\nContinue?", func(): player_attack(idx,true))
			return
	targeting = false
	var limited=units[actor].get("haste_action",false) and (Focus.normal(units[actor])==0 or attacks_per_action(actor)==1)
	var h=units[actor]
	var chain=Wild.active(h)
	if pending_swings(h)>0:
		take_swing(h)
		chain=false
	elif h.get("rampage_attack",false):h.erase("rampage_attack")
	else:
		if not Focus.spend(h,limited):return
		if not limited and not chain:h.swings=attacks_per_action(actor)-1
		if limited and not chain:combat_note(h.name+" • Haste • one additional attack.","status")
	busy=true
	var epoch=generation
	refresh_combat()
	if chain:await attack_sequence(actor,idx,epoch,limited)
	else:await resolve_attack(actor,idx,false,epoch)
	if epoch != generation: return
	busy = false
	check_end()
	refresh_combat()
func flash(pos: Vector2i, phase: String, text: String, epoch: int, duration: float):
	if epoch != generation: return
	arena.fx = {"pos":pos,"phase":phase,"text":text}
	arena.queue_redraw()
	await get_tree().create_timer((duration)/Catalogue.rate(self)).timeout
	if epoch == generation:
		arena.fx.clear()
		arena.queue_redraw()
func commit_reckless(actor:int):
	var a=units[actor]
	if class_index(actor)!=4 or a.level<2 or a.get("attack_started",false) or order[turn]!=actor:return
	a.attack_started=true
	if a.get("reckless_pending",false):
		a.reckless_pending=false
		a.reckless=true
		combat_note(a.name+" • Reckless Attack • Advantage on Strength attacks and attacks against you until your next turn.")

func attack_roll_reasons(actor: int,target: int,ranged_attack: bool,normal_range: int,weapon_attack: bool, origin=null) -> Dictionary:
	var a: Dictionary = units[actor]
	var t: Dictionary = units[target]
	var adv: Array[String] = []
	var dis: Array[String] = []
	Paths.reasons(self,actor,target,adv,dis)
	Feral.reasons(self,actor,target,adv,dis)
	if Bag.covered(self,a,t):dis.append("Icon of Ravenloft")
	var source=a.pos if origin==null else origin
	var distance: int = unit_distance(actor,target,source,t.pos)
	if t.hero and t.hp == 0: adv.append("Target unconscious")
	elif ControlMagic.helpless(t):adv.append("Target "+ControlMagic.state(t).to_lower())
	Charms.reasons(self,actor,target,adv,dis)
	if fog_between(source,t.pos):
		if Stealth.sense(self,target,actor)!="Blindsight":adv.append("Fog: attacker unseen")
		if Stealth.sense(self,actor,target)!="Blindsight":dis.append("Fog: target unseen")
	if t.get("reckless",false):adv.append("Reckless defender")
	if (a.get("reckless",false) or (a.get("reckless_pending",false) and not a.get("attack_started",false) and order[turn]==actor)) and weapon_attack and weapon_data(actor).name not in ["Shortsword","Dagger","Light Crossbow","Rapier","Scimitar","Shortbow","Longbow"]:adv.append("Reckless Attack")
	if a.vex.has(target): adv.append("Vex mastery")
	if weapon_attack and not ranged_attack and flanked(actor,target): adv.append("Flanking")
	if Stealth.unseen(self,actor,target): adv.append("Hidden attacker")
	if t.get("adhered",false) and a.get("kind","")=="Mimic":adv.append("Adhesive grip")
	if t.get("restrained",false): adv.append("Target restrained")
	if t.prone:
		if distance <= 5: adv.append("Target prone within 5 ft")
		else: dis.append("Target prone beyond 5 ft")
	if a.sap: dis.append(Effects.attack_penalty(a))
	if Bestiary.poisoned(a):dis.append("Poisoned")
	if a.has("fire_aversion"):dis.append("Aversion to Fire")
	if a.get("revised","")=="Berserker" and a.hp*2<=a.max_hp:adv.append("Bloodied Frenzy")
	if a.get("revised","")=="Mimic" and t.get("gripped_by",-1)==actor:adv.append("Held by mimic")
	if weapon_attack and has_trait(actor,"pack") and ally_near_target(actor,target):adv.append("Pack Tactics")
	if t.dodging and Charms.visible(self,target,actor) and visible_between(t.pos,source): dis.append("Target dodging")
	if a.get("fear",-1) >= 0 and units[a.fear].hp > 0 and visible_between(a.pos,units[a.fear].pos): dis.append("Frightened attacker")
	if Stealth.unseen(self,target,actor): dis.append("Target hidden")
	if a.get("restrained",false): dis.append("Attacker restrained")
	if a.prone: dis.append("Attacker prone")
	if ranged_attack:
		if distance > normal_range: dis.append("Long range (%d ft; normal %d ft)" % [distance,normal_range])
		if threatened(actor): dis.append("Hostile creature within 5 ft of ranged attacker")
	if a.get("enfeebled",false) and weapon_attack and weapon_data(actor).name not in ["Whip","Shortsword","Dagger","Light Crossbow","Rapier","Scimitar","Shortbow","Longbow"]:dis.append("Ray of Enfeeblement • Strength")
	ExtendedSpecies.attack_reasons(self,actor,target,adv,dis)
	return {"adv":adv,"dis":dis}

func log_roll_reasons(reasons: Dictionary):
	if not reasons.adv.is_empty(): combat_note("Advantage sources: "+", ".join(reasons.adv))
	if not reasons.dis.is_empty(): combat_note("Disadvantage sources: "+", ".join(reasons.dis))
	if not reasons.adv.is_empty() and not reasons.dis.is_empty(): combat_note("Advantage and disadvantage cancel: normal roll.")

func dice_range(count: int,sides: int,bonus: int = 0) -> String:
	if count == 0: return str(bonus)
	return "%dd%d%s (%d–%d)" % [count,sides,("+%d"%bonus if bonus > 0 else (str(bonus) if bonus < 0 else "")),maxi(0,count+bonus),maxi(0,count*sides+bonus)]

func resolve_attack(actor: int,target: int,reaction: bool,epoch: int,follow: Dictionary = {}):
	var a: Dictionary = units[actor]
	if a.hp <= 0 or Stealth.unseen(self,target,actor): return
	if a.get("incapacitated",false):return
	if not a.ranged and not melee_allowed(actor,target):
		write_log(a.name+" cannot make a melee attack while either creature is flying.")
		return
	var t: Dictionary = units[target]
	if reaction and Bestiary.claw_choice(self,actor,target):
		follow=Bestiary.alternate("Claw",Bestiary.CLAW[a.revised])
	var w: Dictionary = weapon_data(actor) if follow.is_empty() else follow
	if not a.hero and ((skirmish.active and AttackArt.source_info(skirmish.source,w.name,"ranged" if a.ranged else "melee").get("spell",false)) or w.name in Magic.ALL):
		if Craft.gesture(self,a,w.name):return
		if await Reactions.counter(self,actor,w.name,epoch) or epoch!=generation:return
		if Hazards.blocked(self,a.pos,Magic.ALL.get(w.name,{}).get("l",1),t.pos,true):return
	if class_index(actor)==2 and hero_level(actor)>=2 and a.get("style","")!="Defense" and w.name in ["Shortbow","Longbow","Light Crossbow"]:combat_note(a.name+" • Archery +2 to hit")
	if a.get("style","")=="Dueling" and w.name not in TWO_HANDED and not a.ranged and w.name in WEAPONS:combat_note(a.name+" • Dueling +2 damage")
	var bonus: int = w.bonus
	bonus+=attack_buffs(a)
	var dice: int = w.dice
	var sides: int = w.sides
	var damage_bonus: int = w.damage
	var parts={}
	if Wild.active(a):
		if a.wild_form=="Blood Hawk" and t.hp*2<=t.max_hp:sides=8
		if Feral.charge(self,actor,target):
			if a.wild_form=="Giant Seahorse":sides=8
			if a.wild_form=="Goat":
				dice=1
				sides=4
				damage_bonus=0
	if adventure_battle and a.hero:
		var modified=driver().attack(self,a,bonus,damage_bonus)
		bonus=modified[0]
		damage_bonus=modified[1]
		if modified.size()>2:parts=modified[2]
	var weapon: String = w.name
	if weapon in Bag.PLUS:combat_note("%s • +%d to hit and damage included."%[weapon,Bag.PLUS[weapon]],"status")
	if not a.hero:
		var style=attack_profile(actor,weapon,"ranged" if a.ranged else "melee")
		if style.form in ["bolt","beam","lightning","pulse","sound","fireball","burst","drain","web"] and a.get("announced_"+weapon,-1)!=turn_stamp:
			a["announced_"+weapon]=turn_stamp
			await announce(actor,weapon,epoch,t.name+" • attack",1.4)
			if epoch!=generation:return
	var thrown: bool = Throws.is_thrown(self,a,a.equipment.get("Main hand",""))
	var thrown_item:String=a.equipment.get("Main hand","")
	var close: bool = unit_distance(actor,target,a.pos,t.pos) == 5
	var cover: int = cover_between(a.pos,t.pos)
	var defense: int = effective_ac(t,cover)
	if not reaction:commit_reckless(actor)
	var reasons: Dictionary = attack_roll_reasons(actor,target,a.ranged,int(w.normal),true)
	if await Paths.flare(self,actor,target,epoch):reasons.dis.append("Warding Flare")
	if epoch!=generation:return
	var balanced=NewPaths.balance(self,actor,not reasons.adv.is_empty(),not reasons.dis.is_empty())
	var forced=NewPaths.portent(self,actor)
	var advantage: bool = balanced[0] and forced<0
	var disadvantage: bool = balanced[1] and forced<0
	write_log('%s defense: %s%s = %d AC'%[t.name,ac_breakdown(target),' + cover %d'%cover if cover else '',defense])
	if a.ranged: write_log('%s uses %s at %d ft.'%[a.name,weapon,unit_distance(actor,target,a.pos,t.pos)])
	Effects.clear_penalty(a,"sap")
	a.vex.erase(target)
	Paths.consume(self,a)
	Feral.consume(a,t)
	if "Pack Tactics" in reasons.adv:
		await announce(actor,"Pack Tactics",epoch,"Advantage on the attack",1.1)
		if epoch!=generation:return
	if not a.ranged and flanked(actor,target):
		write_log(a.name + " gains flanking advantage.")
		await flash(a.pos,"ability","FLANKING",epoch,0.45)
		if epoch != generation: return
	log_roll_reasons(reasons)
	var mode: int = int(advantage)-int(disadvantage)
	var roll1: int = forced if forced>=0 else lucky_d20(actor)
	var roll2: int = lucky_d20(actor) if mode != 0 else roll1
	var roll: int = maxi(roll1,roll2) if mode > 0 else (mini(roll1,roll2) if mode < 0 else roll1)
	roll=ExtendedSpecies.attack_die(self,target,roll)
	if advantage and disadvantage:write_log("Advantage and disadvantage cancel.")
	Stealth.reveal_attack(self,a,weapon)
	var critical: bool = roll == 20 or (roll==19 and a.get("subclass","")=="Champion") or (roll != 1 and roll+bonus >= defense and close and t.hero and t.hp == 0)
	if not critical and roll!=1:bonus+=await Paths.bend(self,actor,target,roll+bonus,defense,epoch)
	if epoch!=generation:return
	var hit: bool = roll != 1 and (critical or roll+bonus >= defense)
	var parry_bonus=int(t.get("parry_bonus",2))
	if has_trait(target,"parry") and t.reaction and not a.ranged and hit and not critical and roll+bonus < defense+parry_bonus and (t.get("kind","")!="Erinyes" or not t.ranged):
		t.reaction = false
		defense += parry_bonus
		hit = false
		combat_note(t.name+" uses Parry: +%d AC."%parry_bonus)
		await announce(target,"Parry",epoch,"+%d AC"%parry_bonus,1.15)
		if epoch != generation: return
	var maneuver: String = a.maneuver if a.superiority > 0 and not reaction and not conserving() else ""
	a.maneuver = ""
	if maneuver == "Precision" and not hit and roll != 1:
		var extra: int = rng.randi_range(1,10 if hero_level(actor)>=10 else 8)
		a.superiority -= 1
		bonus += extra
		hit = roll + bonus >= defense
		combat_note("Precision Attack: +%d to attack (superiority die)."%extra)
		await flash(a.pos,"ability","PRECISION ATTACK",epoch,0.55)
		if epoch != generation: return
	if hit and not critical:
		if await Triggers.shield(self,actor,target,weapon,roll+bonus,defense,epoch):
			defense+=5
			hit=false
		if epoch!=generation:return
	var intercepted=hit and Craft.images(self,actor,target)
	if intercepted:hit=false;critical=false
	if hit and close and ControlMagic.helpless(t):critical=true
	BoyzTraits.attacked(self,actor,target)
	BoyzTraits.break_panache(self,actor,target)
	Records.attack(a,hit,critical,roll)
	if reaction:Records.add(a,"opportunities")
	var verdict="IMAGE SHATTERED" if intercepted else "CRITICAL HIT!" if critical else "HIT!" if hit else "MISS"
	var natural=str(roll) if mode==0 else "[%d, %d] → %d"%[roll1,roll2,roll]
	var action="opportunity attacks" if reaction else "attacks"
	var report="%s %s %s (%s): d20 %s %+d = %d vs AC %d — %s"%[a.name,action,t.name,weapon,natural,bonus,roll+bonus,defense,verdict]
	var art=attack_profile(actor,weapon,"ranged" if a.ranged else "melee")
	var ranged_spell:bool=a.ranged and (art.spell or Magic.ALL.has(weapon) or a.has("true_strike"))
	var cue="" if ranged_spell else ("critical" if critical else "hit" if hit else "miss")
	var roll_view=Dice.build(roll1,roll2,mode,bonus,defense,art.display+"  →  "+t.name,verdict,hit,"AC",critical)
	if is_instance_valid(arena):arena.focus_cell(t.pos)
	await Dice.play(self,epoch,roll_view,t.pos,report)
	if epoch!=generation:return
	# All attackers resolve the weapon name, delivery and any secondary
	# element through the same visual path. Damage still uses weapon_data.
	await MonsterFX.run(self,art,actor,target,epoch,hit,[],[],null,cue)
	if epoch!=generation:return
	if thrown: drop_thrown(actor,t.pos,thrown_item)
	if hit:
		var pool=[]
		var smite_dice=0
		if not reaction:
			var chosen=await Craft.strike(self,actor,target,weapon,critical,epoch,parts,pool)
			if chosen!=null:smite_dice=chosen
			if epoch!=generation:return
		var dodge=await Triggers.dodge(self,target,weapon,"Hidden attacker" not in reasons.adv and Charms.visible(self,target,actor),epoch)
		if epoch!=generation:return
		var rolls: Array[String] = []
		var damage: int = damage_bonus
		if class_index(actor) == 3 and a.sneak_stamp != turn_stamp and weapon in ["Shortsword","Shortsword +1","Silvered Shortsword","Rapier","Whip","Dagger","Shortbow","Light Crossbow","Longbow"] and mode >= 0 and (mode > 0 or ally_near_target(actor,target) or BoyzTraits.duel(self,actor,target)):
			var use_sneak=await Triggers.take(self,a,"Sneak Attack","Add %dd6 to the hit on %s? This is available once per turn."%[ceili(hero_level(actor)/2.0)*(2 if critical else 1),t.name],epoch)
			if epoch!=generation:return
			if use_sneak:
				a.sneak_stamp = turn_stamp
				var sneak_damage: int = 0
				var sneak_rolls: Array[String] = []
				for k in range(ceili(hero_level(actor)/2.0)*(2 if critical else 1)):
					var sneak_die: int = rng.randi_range(1,6)
					sneak_rolls.append(str(sneak_die))
					Damage.record(pool,6,sneak_die)
					sneak_damage += sneak_die
				if round_no==1 and Paths.path(a)=="Assassin":damage=adjust(a,"Assassinate",damage,damage+a.level)
				damage += sneak_damage
				combat_note("Sneak Attack: %dd6 [%s] = +%d damage%s."%[sneak_rolls.size(),", ".join(sneak_rolls),sneak_damage," (critical)" if critical else ""])
				await flash(a.pos,"ability","SNEAK ATTACK",epoch,0.5)
				if epoch != generation: return
		if has_trait(actor,"martial") and ally_near_target(actor,target):
			await announce(actor,"Martial Advantage",epoch,"Extra damage",1.1)
			if epoch != generation: return
			damage=adjust(a,"Martial Advantage",damage,damage+Magic.dice(self,2,6,pool))
		if is_goblin(actor) and mode > 0:
			var sneak: int = Magic.dice(self,2 if critical else 1,4,pool)
			damage += sneak
			combat_note("Goblin advantage damage: +%d"%sneak)
			await announce(actor,"Sneak Attack",epoch,"+%d damage"%sneak,1.1)
			if epoch != generation: return
		var rerolls: Array[String] = []
		var weapon_faces=[]
		for k in range(dice*(2 if critical else 1)):
			var d := rng.randi_range(1,sides)
			if a.hero and a.get("style", "") == "Great Weapon Fighting" and weapon in ["Greatsword","Greataxe"] and d <= 2:
				var old := d
				d = 3
				rerolls.append('%d→%d'%[old,d])
			weapon_faces.append([sides,d])
		if a.hero:damage+=Origin.savage(self,a,weapon_faces,3 if a.get("style","")=="Great Weapon Fighting" and weapon in ["Greatsword","Greataxe"] else 1)
		else:
			for face in weapon_faces:damage+=int(face[1])
		for face in weapon_faces:rolls.append(str(face[1]))
		if critical and not a.ranged and dice>0 and SpeciesCore.has(a,"Savage Attacks"):
			var savage_die=rng.randi_range(1,sides)
			damage+=savage_die;Damage.record(pool,sides,savage_die)
			combat_note("Savage Attacks • one extra weapon die: %d."%savage_die,"damage")
		if not rerolls.is_empty():
			combat_note(a.name+" • Great Weapon Fighting "+", ".join(rerolls))
			await flash(a.pos,"ability","GREAT WEAPON FIGHTING",epoch,0.45)
			if epoch != generation: return
		if maneuver in ["Trip","Menacing"]:
			a.superiority -= 1
			var die_size:=10 if hero_level(actor)>=10 else 8
			var extra_damage: int = Magic.dice(self,2 if critical else 1,die_size,pool)
			damage += extra_damage
			var save_stat: int = 0 if maneuver == "Trip" else 4
			var save_bonus: int = saving_bonus(target,save_stat)
			var trace={"who":target}
			var save_die: int = Focus.save_die(self,target,save_stat,false,trace)
			var save_roll: int = save_die + save_bonus
			var dc: int = 10 + maxi(mod(a.stats[0]),mod(a.stats[1]))
			combat_note("%s Attack • +%d damage."%[maneuver,extra_damage])
			await flash(a.pos,"ability",maneuver.to_upper()+" ATTACK",epoch,0.55)
			if epoch != generation: return
			await check_animation(t.pos,save_roll,dc,save_bonus,epoch,"TRIP ATTACK • STR SAVE" if maneuver == "Trip" else "MENACING ATTACK • WIS SAVE",{},trace)
			if epoch != generation: return

			if save_roll < dc:
				if maneuver == "Trip": await knock_prone(target)
				else: t.fear = actor
				await flash(t.pos,"ability","KNOCKED PRONE" if maneuver == "Trip" else "FRIGHTENED",epoch,0.45)
				if epoch != generation: return
		if a.hero and class_index(actor) != 1:
			if weapon == "Longsword":
				Effects.apply_penalty(t,"sap","Sap mastery")
				combat_note("Weapon Mastery: Sap.")
				await flash(a.pos,"ability","SAP",epoch,0.45)
				if epoch != generation: return
			if weapon in ["Whip","Javelin","Longbow"] and not t.slow:
				Effects.apply_penalty(t,"slow","Slow mastery")
				combat_note("Weapon Mastery: Slow.")
				await flash(a.pos,"ability","SLOW",epoch,0.45)
				if epoch != generation: return
				if target == order[turn]:
					t.remaining = maxi(0,t.remaining-10)
					t.turn_speed = maxi(0,int(t.get("turn_speed",t.speed))-10)
		if Paths.path(a)=="Hunter" and t.hp<t.max_hp and a.get("hunter_stamp",-1)!=turn_stamp:
			a.hunter_stamp=turn_stamp
			var colossus:int=Magic.dice(self,2 if critical else 1,8,pool)
			damage+=colossus
			combat_note("Colossus Slayer +%d"%colossus)
		await Feral.damage(self,actor,target,w,damage,w.get("element",art.element),critical,epoch,parts,pool)
		if epoch!=generation:return
		TownDefenses.weapon_bonus(self,actor,target,critical,parts,pool)
		Bag.rider(self,a,t,weapon,parts,critical,pool)
		Triggers.radiant(self,a,t,weapon,critical,smite_dice,parts,pool)
		var rider=Planner.rider_for(a,weapon) if not a.hero else []
		if adventure_battle and encounter_rules().get("adhesive_door",false) and a.get("kind","")=="Mimic":rider=[1,8,"acid"]
		if rider:
			var count_rider=int(rider[0])*(2 if critical else 1)
			var additional=Magic.dice(self,count_rider,rider[1],pool)
			combat_note("%s • %dd%d %s = %d"%[weapon,count_rider,rider[1],rider[2],additional], "damage")
			Impact.part(self,t,parts,rider[2],additional)
		var giant=SpeciesCore.extra_on_hit(self,a,t,critical)
		if giant.amount>0:Impact.part(self,t,parts,giant.element,giant.amount)
		var extra_hex=ControlMagic.hex_damage(self,actor,target,critical,pool)
		if extra_hex:Impact.part(self,t,parts,"necrotic",extra_hex)
		# Ray of Enfeeblement reduces the whole damage roll once, not every die/type.
		if a.get("enfeebled",false):
			var raw_total=0
			for value in parts.values():raw_total+=value
			var reduction=raw_total-Origin.damage_penalty(self,a,raw_total)
			for kind in parts:
				var reduce=mini(reduction,int(parts[kind]));parts[kind]-=reduce;reduction-=reduce
		# Bring the actual weapon and bonus dice together before any defenses.
		var faces=Damage.same(sides,rolls)
		faces.append_array(pool)
		var rolled=0
		for points in parts.values():rolled+=points
		await Damage.play(self,epoch,art.display,t.pos,faces,rolled,critical)
		if epoch!=generation:return
		t.species_incoming_weapon={"magical":w.get("magical",false) or w.has("relic") or weapon in Bag.PLUS or a.has("true_strike") or a.get("magic_weapons",false),"silvered":"Silver" in weapon}
		var result=Impact.resolve(self,t,parts,dodge)
		t.erase("species_incoming_weapon")
		damage=result.damage
		var previous_hp: int = t.hp
		t.hp = maxi(0,t.hp-damage)
		if Wild.active(a):await Feral.struck(self,actor,target,w,previous_hp)
		if a.hero and class_index(actor)!=1 and damage>0 and t.hp>0 and weapon in ["Rapier","Handaxe","Shortsword","Shortsword +1","Silvered Shortsword","Shortbow","Dart","Hand Crossbow"]:
			a.vex[target]=2 if actor==order[turn] else 1
			combat_note("%s • Vex on %s • Advantage on next attack against this target through the end of the attacker’s next turn."%[a.name,t.name])
		if a.ranged and a.has("poison_dc") and t.hp>0 and not t.get("poisoned",false) and "poison" not in t.get("defenses",[[]])[0]:
			await Tactics.poison(self,actor,target,epoch)
			if epoch!=generation:return
		await Bestiary.contact(self,actor,target,weapon,result,epoch)
		if epoch!=generation:return
		if Bestiary.knockdown(self,actor,target,weapon) and t.hp > 0 and not t.get("flying",false):
			write_log(a.name+" uses knockdown.")
			await announce(actor,"Knockdown",epoch,t.name+" falls prone",1.2)
			if epoch != generation: return
			await knock_prone(target)
			combat_note(t.name+" knocked prone by "+weapon+".", "status")
			await flash(t.pos,"ability","KNOCKED PRONE",epoch,0.45)
			if epoch != generation: return
		if (has_trait(actor,"inferno_bite") or has_trait(actor,"centipede_venom")) and t.hp > 0:
			var extra: int = await module_bite(actor,target,epoch)
			if epoch != generation: return
			extra=Kit.absorb(self,t,extra)
			if extra>0:combat_note("%s • Bite adds %d %s damage."%[t.name,extra,"fire" if has_trait(actor,"inferno_bite") else "poison"],"damage")
			damage += extra
			t.hp = maxi(0,t.hp-extra)
		if has_trait(actor,"poison_bite") and t.hp > 0:
			var poison_bonus: int = saving_bonus(target,2)
			var poison_trace={"element":"poison"}
			var poison_save: int = Focus.save_die(self,target,2,false,poison_trace)+poison_bonus
			await announce(actor,"Venomous Bite",epoch,t.name+" • CON save • DC 11",1.3)
			if epoch != generation: return
			var bite_result={"tag":"HALF","detail":"Half of the extra 2d8 poison damage."} if poison_save>=11 else {"tag":"VENOM","detail":"An extra 2d8 poison damage before defenses."}
			await check_animation(t.pos,poison_save,11,poison_bonus,epoch,"Venomous Bite • CON save",bite_result,poison_trace)
			if epoch != generation: return
			var poison_pool=[]
			var venom:int=Magic.dice(self,2,8,poison_pool)
			await Damage.play(self,epoch,"Venomous Bite",t.pos,poison_pool,venom,false,{"quick":true})
			if epoch!=generation:return
			if poison_save >= 11: venom = adjust(t,"Venom save",venom,floori(venom/2.0))
			venom=Kit.absorb(self,t,element_damage(t,"poison",venom))
			damage += venom
			t.hp = maxi(0,t.hp-venom)
			combat_note("%s • Venomous Bite adds %d poison damage."%[t.name,venom],"damage")
		await Impact.after(self,target,previous_hp,damage,critical,result.radiant,epoch)
		if epoch!=generation:return
		Kit.kill(self,a,t)
		Bag.on_hit(self,a,t,weapon,previous_hp-t.hp)
		arena.fx = {"pos":t.pos,"phase":"damage","text":"−%d"%damage,"speed":Catalogue.rate(self),"started":Time.get_ticks_msec(),"fallen":target if t.hp == 0 else -1}
		await get_tree().create_timer((0.65)/Catalogue.rate(self)).timeout
		if epoch != generation: return
		combat_note("%s takes %d damage from %s • %d/%d HP"%[t.name,damage,weapon,t.hp,t.max_hp],"damage")
		Records.damage(a,t,previous_hp)
		await damage_aftermath(target,previous_hp,damage,critical,epoch,actor,true,"piercing" if parts.has("piercing") else "slashing" if parts.has("slashing") else "bludgeoning")
		if epoch!=generation:return
		await ExtendedSpecies.on_hit(self,actor,target,w,mode>0,critical,mini(previous_hp,damage),epoch)
		if epoch!=generation:return
		await NewPaths.after_weapon(self,a,epoch)
		if epoch != generation: return
		if close and not a.ranged:
			await Craft.shield_hit(self,actor,target,epoch)
			if epoch!=generation:return
	if not hit and not intercepted and a.hero and class_index(actor) != 1 and weapon == "Greatsword":
		var graze: int = maxi(0,mod(a.stats[0]))
		var previous_graze_hp: int = t.hp
		graze=Kit.absorb(self,t,element_damage(t,"slashing",graze))
		t.hp = maxi(0,t.hp-graze)
		combat_note("Graze: %d damage on miss."%graze)
		await flash(a.pos,"ability","GRAZE −%d"%graze,epoch,0.55)
		if epoch != generation: return
		await Impact.after(self,target,previous_graze_hp,graze,false,false,epoch)
		if epoch!=generation:return
		Records.damage(a,t,previous_graze_hp)
		await damage_aftermath(target,previous_graze_hp,graze,false,epoch,actor)
		if epoch != generation: return
	if not hit:
		await ExtendedSpecies.missed(self,actor,target,epoch)
		if epoch!=generation:return
	if thrown:
		auto_melee(actor)
		await flash(a.pos,"ability","EQUIP "+str(weapon_data(actor).name).to_upper(),epoch,0.4)
		if epoch != generation: return
	arena.fx.clear()
	arena.queue_redraw()
const Bestiary=preload("res://monster_rules.gd")
const Planner=preload("res://enemy_plan.gd")
const Tactics=preload("res://enemy_tactics.gd")
func enemy_turn(epoch: int):
	busy = true
	refresh_combat()
	await get_tree().create_timer((0.35)/Catalogue.rate(self)).timeout
	if epoch != generation: return
	var idx: int = order[turn]
	var u: Dictionary = units[idx]
	if not u.get("incapacitated",false) and not u.has("compulsion") and not u.has("spell_fear") and not Charms.dancing(u) and await Feral.escape(self,idx):
		if epoch!=generation:return
		busy=false
		advance_turn()
		return
	var regen=has_trait(idx,"regen")
	if adventure_battle:regen=driver().regen(self,u,regen)
	regen=Impact.regeneration(self,u,regen)
	if regen and u.has("chill_until"):
		regen=false
		combat_note(u.name+" • Chill Touch suppresses regeneration.")
	if regen and u.hp>0 and u.hp<u.max_hp:
		var recovery=int(u.get("regen_amount",10))
		await announce(idx,"Regeneration",epoch,"Recover %d HP"%mini(recovery,u.max_hp-u.hp),1.2)
		if epoch!=generation:return
		u.hp=adjust(u,"Regeneration • HP",u.hp,mini(u.max_hp,u.hp+recovery))
		play_sound("heal")
	if await Charms.act(self,idx,epoch):
		if epoch!=generation:return
		busy=false
		advance_turn()
		return
	if epoch!=generation:return
	if await ControlMagic.act(self,idx,epoch):
		if epoch!=generation:return
		busy=false
		advance_turn()
		return
	if epoch!=generation:return
	ControlMagic.retrieve(self,idx)
	if has_trait(idx,"breath"):
		if not u.breath_ready:
			var recharge: int = rng.randi_range(1,6)
			u.breath_ready = recharge >= 5

			await check_animation(u.pos,recharge,5,0,epoch,"BREATH RECHARGE • d6")
			if epoch != generation: return
	if u.get("surrendered",false) and not u.hero:
		busy=true
		if not check_end():advance_turn()
		return
	# Goldenfields huckers sit off-screen ~300 ft out: their turn is scripted
	# (loader feeds, hucker lobbing goblin) and they never take generic AI moves.
	if u.get("waiting_outside",false) and u.get("defense_role","")=="hucker":
		busy=true
		await TownDefenses.enemy_action(self,idx,epoch)
		busy=false
		if epoch!=generation:return
		if not check_end():advance_turn()
		return
	# Victory rout: giants/wolves that survive Drufi's fall panic south.
	if u.get("routing_east",false) and not u.hero and await TownDefenses.gf_flee_east(self,idx,epoch):
		busy=false
		if epoch!=generation:return
		if not check_end():advance_turn()
		return
	if TownDefenses.routing(self) and u.get("routing",false) and not u.hero:
		busy=true
		await TownDefenses.rout_turn(self,idx,epoch)
		busy=false
		if epoch!=generation:return
		if not check_end():advance_turn()
		return
	var gate_team:bool=BrynGate.closed(self) and (u.get("defense_role","") in ["drufi","bodyguard"] or u.get("kind","")=="Winter Wolf")
	if not gate_team and not u.hero and Triggers.capable(u) and u.actions_left>0:
		var smash:Dictionary=Destructibles.smash_target(self,idx)
		if not smash.is_empty() and await Destructibles.attack(self,idx,smash.cell,epoch):
			if epoch!=generation:return
			busy=false
			if not check_end():advance_turn()
			return
	if await BrynGate.turn(self,idx,epoch):
		if epoch!=generation:return
		busy=false
		if not check_end():advance_turn()
		return
	if not Stealth.seen_foes(self,idx) and Stealth.opponents(self,idx):
		await Stealth.investigate(self,idx,epoch)
		if epoch!=generation:return
		busy=false
		advance_turn()
		return
	if adventure_battle and encounter_rules().get("rout_rats",false) and u.get("kind","") == "Giant Rat":
		if await flee_cellar_rat(idx,epoch):
			if epoch != generation: return
			busy = false
			if not check_end(): advance_turn()
			return
	if await TownDefenses.enemy_action(self,idx,epoch):
		if epoch!=generation:return
		busy=false
		if not check_end():advance_turn()
		return
	if await scripted_retreat(idx,epoch):
		if epoch != generation: return
		busy = false
		if not check_end(): advance_turn()
		return
	if has_trait(idx,"burning_web"):
		if await try_burning_web(idx,epoch):
			if epoch != generation: return
			busy = false
			if not check_end(): advance_turn()
			return
		if epoch != generation: return
	if u.get("restrained",false) and not u.has("nature_wrath"):
		var trace={"who":idx}
		var escape: int = ControlMagic.check(self,idx,0,false,false,trace) + mod(u.stats[0])
		var escape_dc=Focus.restraint_dc(self,u)

		await check_animation(u.pos,escape,escape_dc,mod(u.stats[0]),epoch,"ESCAPE VINES • STR CHECK",{},trace)
		if epoch != generation: return
		if escape >= escape_dc:
			u.restrained = false
			await flash(u.pos,"ability","RESTRAINT ENDED",epoch,0.55)
			if epoch != generation: return
		u.actions_left = 0
		busy = false
		advance_turn()
		return
	if u.prone and can_stand(idx):
		u.remaining -= stand_cost(idx)
		u.prone = false
		combat_note(u.name + " stands up.", "status")
		await flash(u.pos,"ability","STAND UP",epoch,0.4)
		if epoch != generation: return
	await Planner.play(self,idx,epoch)
	if epoch!=generation:return
	busy = false
	if finished or check_end(): refresh_combat()
	else: advance_turn()

func nimble_disengage(idx: int):
	var u: Dictionary = units[idx]
	if not is_goblin(idx) or u.bonus_spent: return
	u.bonus_spent = true
	u.disengaged = true
	combat_note(u.name+' uses Nimble Escape (bonus action): Disengage.', "status")
	var epoch: int = generation
	await announce(idx,"Nimble Escape",epoch,"Disengage",1.1)
	if epoch != generation: return
	arena.fx.clear()
	refresh_combat()

func panel(parent: Node) -> VBoxContainer:
	# BG-style framed panel: dark leather with gold edge (folio skin).
	var frame := PanelContainer.new()
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel",Folio.frame(Color("#1c3034"),10,7))
	parent.add_child(frame)
	var content := VBoxContainer.new()
	frame.add_child(content)
	return content
func open_log(result:AcceptDialog=null):
	if is_instance_valid(log_view) and log_view.visible:return
	log_view = AcceptDialog.new()
	log_view.title = 'FULL BATTLE LOG'
	log_view.ok_button_text = 'Close Log'
	if result:result.add_child(log_view)
	else:add_child(log_view)
	var full := RichTextLabel.new()
	full.name = 'FullLog'
	full.text = log_history
	full.add_theme_constant_override("line_separation",5)
	full.scroll_following = true
	log_view.add_child(full)
	arena.active = false
	log_view.confirmed.connect(close_log)
	log_view.canceled.connect(close_log)
	log_view.close_requested.connect(close_log)
	log_view.popup_centered(Vector2i(get_viewport_rect().size * 0.98))
func close_log():
	if is_instance_valid(log_view): log_view.queue_free()
	log_view=null
	if is_instance_valid(arena) and not finished:arena.active=true
func distance_ft(a: Vector2i,b: Vector2i) -> int:
	return maxi(maxi(absi(a.x-b.x),absi(a.y-b.y))*5,absi(SiegeHeight.height(self,a)-SiegeHeight.height(self,b)))
func weapon_data(idx: int) -> Dictionary:
	var w=base_weapon_data(idx)
	if units[idx].get("ranged",false) and units[idx].has("ranged_element"):w.element=units[idx].ranged_element
	if not units[idx].get("ranged",false) and units[idx].has("melee_element"):w.element=units[idx].melee_element
	if w.name in ["Warhammer","Club","Quarterstaff","Gulthias Staff","Staff of Frost"]:w.element="bludgeoning"
	return Craft.weapon(self,idx,w)
func base_weapon_data(idx: int) -> Dictionary:
	var u: Dictionary = units[idx]
	if Wild.active(u):return Feral.weapon(u)
	if u.has("melee"):
		var attack: Array = u.ranged_attack if u.ranged and not u.ranged_attack.is_empty() else u.melee
		if u.equipment.get("Main hand", "") == "":
			return {"name":"Unarmed strike","dice":0,"sides":1,"bonus":mod(u.stats[0])+2,"damage":maxi(0,1+mod(u.stats[0])),"normal":5,"long":5}
		return {"name":attack[0],"dice":attack[1],"sides":attack[2],"bonus":attack[3],"damage":attack[4],"normal":attack[5] if attack.size()>5 else 5,"long":attack[6] if attack.size()>6 else 5}
	return gear_weapon(u)

# The inventory can ask the same question as combat without changing the
# selected combatant, rolling dice or touching short-lived attack bonuses.
func gear_weapon(u: Dictionary) -> Dictionary:
	var natural=ExtendedSpecies.natural_weapon(self,u) if not Wild.active(u) else {}
	if natural:return natural
	var relic_name=u.equipment.get("Main hand","")
	if Relics.base(relic_name)!=relic_name:
		var copy=u.duplicate();copy.equipment=u.equipment.duplicate();copy.equipment["Main hand"]=Relics.base(relic_name)
		var w=gear_weapon(copy);var plus=int(Relics.data[relic_name].get("plus",0))
		w.bonus+=plus;w.damage+=plus;w.relic=relic_name
		return w
	var role=Kit.index(u) if u.get("hero",true) else -1
	var level=int(u.get("level",1))
	var name: String = u.equipment.get('Main hand','')
	var data: Dictionary = {
		'Warhammer':[1,8 if u.equipment['Off hand'] else 10,5,5], 'Whip':[1,4,10,10], 'Quarterstaff':[1,6 if u.equipment['Off hand'] else 8,5,5], 'Club':[1,4,5,5], 'Shortsword':[1,6,5,5], 'Longsword':[1,8,5,5], 'Greatsword':[2,6,5,5], 'Greataxe':[1,12,5,5], 'Rapier':[1,8,5,5],
		'Javelin':[1,6,30,120], 'Handaxe':[1,6,20,60], 'Longbow':[1,8,150,600],
		'Dagger':[1,4,20 if u.get("ranged",false) else 5,60 if u.get("ranged",false) else 5], 'Light Crossbow':[1,8,80,320], 'Scimitar':[1,6,5,5], 'Shortbow':[1,6,80,320]}
	if name in Bag.WEAPON_DICE:
		var stat=mod(u.stats[1] if name in ["Silvered Shortsword","Shortsword +1"] else u.stats[0])
		var plus=int(Bag.PLUS.get(name,0))
		return {"name":name,"bonus":stat+Progress.pb(level)+plus,"damage":stat+plus+2*int(u.get("style","")=="Dueling"),"dice":1,"sides":Bag.WEAPON_DICE[name],"normal":5,"long":5}
	if role==8 and name in ["","Shortsword","Dagger"]:
		return {"name":name if name!="" else "Unarmed strike","dice":1,"sides":10 if u.level>=11 else (8 if u.level>=5 else 6),"bonus":mod(u.stats[1])+Progress.pb(u.level),"damage":mod(u.stats[1]),"normal":5,"long":5}
	if not data.has(name):
		if BoyzTraits.cat(u):return {'name':"Cat's Claws",'bonus':mod(u.stats[0])+Progress.pb(u.level),'dice':1,'sides':6,'damage':mod(u.stats[0]),'normal':5,'long':5,'element':'slashing'}
		return {'name':'Unarmed strike','bonus':mod(u.stats[0])+2,'dice':0,'sides':1,'damage':maxi(0,1+mod(u.stats[0])),'normal':5,'long':5}
	var stats: Array = data[name]
	var dex: bool = name in ['Whip','Shortsword','Dagger','Light Crossbow','Rapier','Scimitar','Shortbow','Longbow']
	var ability: int = mod(u.stats[1] if dex else u.stats[0])
	return {'name':name,'bonus':ability+Progress.pb(level)+(2 if role == 2 and level >= 2 and u.get("style","")!="Defense" and name in ["Shortbow","Longbow","Light Crossbow"] else 0),'dice':stats[0],'sides':stats[1],'damage':ability+(2 if u.get('style','')=='Dueling' and name not in TWO_HANDED and not u.get("ranged",false) else 0),'normal':stats[2],'long':stats[3]}

func melee_allowed(actor: int,target: int) -> bool:
	return not units[actor].get("flying",false) and not units[target].get("flying",false)

func ground_clear(idx: int,p: Vector2i) -> bool:
	for c in footprint_cells(idx,p):
		if terrain.has(c) and terrain.get(c,"") != "rubble": return false
	return footprint_clear(idx,p,false)

func land_creature(idx: int,forced: bool = false) -> bool:
	var u: Dictionary = units[idx]
	if not u.get("flying",false): return true
	if not ground_clear(idx,u.pos):
		if not forced: return false
		# Flat-map abstraction: resolve a forced fall to the closest legal ground footprint.
		var best := Vector2i(-1,-1)
		var cost: int = 999999
		for y in range(map_size.y):
			for x in range(map_size.x):
				var cell := Vector2i(x,y)
				var d: int = distance_ft(u.pos,cell)
				if d < cost and ground_clear(idx,cell):
					best = cell
					cost = d
		if best.x >= 0: u.pos = best
		else: write_log(u.name+" falls onto obstructed terrain; no legal landing square.")
	var spent: int = maxi(0,int(u.get("turn_speed",u.speed))-int(u.remaining))
	u.flying = false
	if Wild.active(u):u.wild_mode="Walk"
	u.turn_speed = maxi(0,int(u.speed)+(10 if u.longstrider else 0)-(10 if u.slow else 0))
	u.remaining = maxi(0,u.turn_speed-spent) if not forced else 0
	combat_note(u.name+(" falls to the ground — FLYING ENDED." if forced else " lands — FLYING ENDED."), "status")
	arena.queue_redraw()
	return true

func knock_prone(idx: int):
	if units[idx].get("flying",false):
		var epoch=generation
		var safe=await Reactions.feather(self,idx,epoch)
		if epoch!=generation:return
		if safe:
			land_creature(idx,false)
			return
		land_creature(idx,true)
		var fall=rng.randi_range(1,6)
		await Damage.play(self,epoch,"10 ft fall",units[idx].pos,[[6,fall]],fall,false,{"quick":true})
		if epoch!=generation:return
		await wizard_damage(idx,element_damage(units[idx],"bludgeoning",fall),false,epoch,true,"10 ft fall",idx)
		if epoch!=generation:return
	land_creature(idx,true)
	units[idx].prone = true

func melee_reach(idx:int)->int:
	return 10 if units[idx].get("hero",false) and units[idx].get("equipment",{}).get("Main hand","")=="Whip" else int(units[idx].get("reach",5))
func legal_attack(idx: int,target: int) -> bool:
	var a: Dictionary = units[idx]
	var t: Dictionary = units[target]
	if t.has("swallowed_by") or a.has("swallowing"):return false
	if a.hp <= 0 or not present(target) or Stealth.unseen(self,target,idx) or not visible_between(a.pos,t.pos): return false
	if Wild.active(a):return (a.ranged or melee_allowed(idx,target)) and unit_distance(idx,target,a.pos,t.pos)<=Feral.weapon(a).long
	return unit_distance(idx,target,a.pos,t.pos) <= int(weapon_data(idx).long) if a.ranged else melee_allowed(idx,target) and unit_distance(idx,target,a.pos,t.pos) <= melee_reach(idx)
func threatened(idx: int) -> bool:
	var u: Dictionary = units[idx]
	for j in range(units.size()):
		var e: Dictionary = units[j]
		if present(j) and e.hp > 0 and not e.get("incapacitated",false) and e.hero != u.hero and (not Charms.blind(e) or Stealth.sense(self,j,idx)=="Blindsight") and not Stealth.unseen(self,idx,j) and melee_allowed(idx,j) and unit_distance(j,idx,e.pos,u.pos) == 5 and visible_between(e.pos,u.pos) and (not fog_between(e.pos,u.pos) or Stealth.sense(self,j,idx)=="Blindsight"): return true
	return false
func cover_between(a: Vector2i,b: Vector2i,moving: int = -1) -> int:
	var rampart_cover=SiegeHeight.cover(self,a,b)
	if Stealth.high_cover(self,a,b):return 5
	var steps: int = distance_ft(a,b)*2
	var origin: int = moving if moving>=0 else occupant(a)
	var dest: int = occupant(b)
	var previous := Vector2i(-999,-999)
	for k in range(1,steps):
		var p := Vector2i((Vector2(a).lerp(Vector2(b),float(k)/steps)+Vector2(0.5,0.5)).floor())
		if p==previous:continue
		previous=p
		if terrain.get(p,'') in ['table','tree','boulder','barrel','bookcase','well']:return 2
		if p!=a and p!=b:
			var body:=occupant(p)
			if body>=0 and body!=origin and body!=dest:return 2
	return rampart_cover
func set_loadout(idx: int,ranged: bool):
	var u: Dictionary = units[idx]
	if Wild.active(u):return
	if (u.ranged == ranged and u.equipment["Main hand"] != "") or u.other_spent: return
	if u.has("melee"):
		if ranged and u.ranged_attack.is_empty(): return
		var desired_monster: String = u.ranged_attack[0] if ranged else u.melee[0]
		if not u.pack.has(desired_monster): return
		var previous_weapon: String = u.equipment["Main hand"]
		if previous_weapon != "": u.pack.append(previous_weapon)
		u.pack.erase(desired_monster)
		u.equipment["Main hand"] = desired_monster
		u.ranged = ranged
		u.other_spent = true
		return
	var desired: String = (Kit.RANGED[class_index(idx)] if ranged else Kit.MELEE[class_index(idx)]) if u.hero else ('Shortbow' if ranged else 'Scimitar')
	if not ranged and Wild.druid(u) and not Wild.trained(u,desired):desired="Dagger"
	if u.hero and ranged and u.equipment["Main hand"] in Bag.WEAPON_DICE:u.last_relic=u.equipment["Main hand"]
	if not ranged and u.get("last_relic","") in u.pack:desired=u.last_relic
	if not u.pack.has(desired): return
	var old: String = u.equipment['Main hand']
	if old != '': u.pack.append(old)
	u.pack.erase(desired)
	u.equipment['Main hand'] = desired
	if desired in TWO_HANDED and u.equipment['Off hand'] != '':
		u.pack.append(u.equipment['Off hand'])
		u.equipment['Off hand'] = ''
	elif not ranged and (class_index(idx) == 0 or not u.hero) and u.pack.has('Shield') and u.equipment['Off hand'] == '':
		u.pack.erase('Shield')
		u.equipment['Off hand'] = 'Shield'
	u.other_spent = true
	update_equipment_stats(idx)
	write_log(u.name+' equips '+str(weapon_data(idx).name)+' (AC %d).'%u.ac)
func switch_loadout():
	var idx: int = order[turn]
	if busy or finished or units[idx].other_spent or not units[idx].hero: return
	set_loadout(idx,not units[idx].ranged)
	targeting = false
	await player_ability('EQUIP ' + str(weapon_data(idx).name).to_upper())
func effective_speed(idx: int) -> int:
	var u: Dictionary = units[idx]
	if Charms.dancing(u) or ControlMagic.locked(u):return 0
	if u.get("restrained",false) or u.get("adhered",false) or u.has("gripped_by"): return 0
	return maxi(0,int(u.get("turn_speed",int(u.speed)+(10 if u.longstrider else 0))))
func stand_cost(idx: int) -> int:
	return floori(float(effective_speed(idx))/2.0)
func can_stand(idx: int) -> bool:
	return effective_speed(idx) > 0 and units[idx].remaining >= stand_cost(idx)
func toggle_prone():
	var idx: int = order[turn]
	var u: Dictionary = units[idx]
	if busy or finished or not u.hero: return
	if u.prone:
		if not can_stand(idx): return
		u.remaining -= stand_cost(idx)
		u.prone = false
		write_log(u.name+' stands up (%d ft).'%stand_cost(idx))
	else:
		u.prone = true
		targeting = false
		spell_choice = ""
		combat_note(u.name+' drops prone (0 ft).', "status")
	await player_ability('GO PRONE' if u.prone else 'STAND UP')
func exposed_at(idx: int,p: Vector2i) -> bool:
	for e in units:
		if e.hp > 0 and e.hero != units[idx].hero and visible_between(p,e.pos): return true
	return false
func saving_bonus(idx: int, stat: int,preview: bool=false) -> int:
	var u: Dictionary = units[idx]
	if stat in [0,1] and ControlMagic.helpless(u):return 0
	var bonus: int = mod(u.stats[stat])+NewPaths.saving(self,u,stat)
	if u.has("saves") and u.saves[stat]!=null:bonus=int(u.saves[stat])
	if stat==2 and Wild.active(u) and Wild.moon(u) and u.level>=6:
		var extra=maxi(0,mod(u.stats[4]))
		bonus=bonus+extra if preview else adjust(u,"Increased Toughness",bonus,bonus+extra)
	if u.hero and stat in Kit.SAVES[class_index(idx)]:bonus+=Progress.pb(hero_level(idx))
	if u.hero and Bag.save_bonus(u)>0:
		bonus=bonus+Bag.save_bonus(u) if preview else adjust(u,"Protective items • save",bonus,bonus+Bag.save_bonus(u))
	if stat==1 and u.get("spell_slow",false):bonus-=2
	if u.get("blessed",0) and not preview:bonus=adjust(u,"Bless • d4 save",bonus,bonus+rng.randi_range(1,4))
	if u.get("bane",false) and not preview:bonus=adjust(u,"Bane • d4 save",bonus,bonus-rng.randi_range(1,4))
	if u.get("weakened",0):bonus=bonus-u.weakened if preview else adjust(u,"Weakened save",bonus,bonus-u.weakened)
	if u.hero:
		var aura=0
		for pal in units:
			if Kit.index(pal)==9 and pal.hp>0 and not pal.get("incapacitated",false) and pal.level>=6 and distance_ft(pal.pos,u.pos)<=10:aura=maxi(aura,mod(pal.stats[5]))
		if aura:bonus=bonus+aura if preview else adjust(u,"Aura of Protection",bonus,bonus+aura)
	return bonus
func check_animation(pos: Vector2i,total: int,dc: int,bonus: int,epoch: int,title: String,feedback:Dictionary={},trace:Dictionary={}):
	if epoch!=generation:return
	var who=trace.get("who",occupant(pos))
	var passed=not trace.get("auto",false) and trace.get("passed",total>=dc)
	var automatic=trace.get("auto",false)
	var die=total-bonus
	var sides=0 if automatic else (6 if "d6" in title else 20)
	var mode=trace.get("mode",0)
	var first=trace.get("first",die)
	var second=trace.get("second",die)
	var subject=units[who].name+" • " if who>=0 else ""
	var dice_text=str(die) if mode==0 else "[%d, %d] → %d"%[first,second,die]
	var roll=subject+title+" • "+("Automatic failure" if automatic else "d%d %s %+d = %d vs DC %d"%[sides,dice_text,bonus,total,dc])
	var verdict="SUCCESS" if passed else "FAILED"
	if feedback:
		verdict="SAVED" if passed else "FAILED"
		if feedback.tag!=verdict:verdict+=" • "+feedback.tag
		roll+=" • "+verdict
		if feedback.detail!="":roll+=" • "+feedback.detail
	else:roll+=" • "+("SUCCESS" if passed else "FAILURE")
	var display=Dice.build(first,second,mode,bonus,dc,subject+title,verdict,passed,"DC",false,sides)
	var area=Aoe.focus(arena,who) if trace.get("area",false) else {}
	if area.has("incoming"):display.incoming=area.incoming
	var mark=func():Aoe.result(area,who,passed)
	await Dice.play(self,epoch,display,pos,roll,"",null,mark)
	if epoch!=generation:return
	if feedback and who>=0 and feedback.get("burst",true):
		Effects.burst(arena,units[who],feedback.tag,feedback.get("good",passed))

func player_ability(title: String):
	busy = true
	var epoch := generation
	refresh_combat()
	await flash(units[order[turn]].pos,'ability',title,epoch,0.65)
	if epoch != generation: return
	arena.fx.clear()
	busy = false
	refresh_combat()
const ITEM_WEIGHTS = {'Warhammer':2.0,'Whip':3.0,'Quarterstaff':4.0,'Club':2.0,'Shortsword':2.0,'Dagger':1.0,'Light Crossbow':5.0,'Spellbook':3.0,'Arcane focus':1.0,'Chain mail':55.0,'Studded leather':13.0,'Leather armor':10.0,'Shield':6.0,'Longsword':3.0,'Greatsword':6.0,'Greataxe':7.0,'Rapier':2.0,'Javelin':2.0,'Handaxe':2.0,'Longbow':2.0,'Shortbow':2.0,'Scimitar':3.0,'20 arrows':1.0,'Explorer pack':59.0,'Travel boots':2.0}
const WEAPONS = ['Warhammer','Whip','Quarterstaff','Club','Shortsword','Dagger','Light Crossbow','Longsword','Greatsword','Greataxe','Rapier','Javelin','Handaxe','Longbow','Shortbow','Scimitar']
func init_inventory(idx: int):
	var u: Dictionary = units[idx]
	u.equipment = {'Headgear':'','Cloak':'','Armor':('Studded leather' if class_index(idx) in [2,3] else ('' if class_index(idx) == 1 else 'Chain mail')) if u.hero else 'Leather armor','Gloves':'','Footwear':'Travel boots' if u.hero else '','Amulet':'','Ring 1':'','Ring 2':'','Main hand':Kit.MELEE[class_index(idx)] if u.hero else 'Scimitar','Off hand':'Shield' if class_index(idx) == 0 or not u.hero else '','Instrument':''}
	u.pack = [(Kit.RANGED[class_index(idx)] if u.hero else 'Shortbow')]
	if u.hero: u.pack.append('Explorer pack')
	if class_index(idx) == 1: u.pack.append_array(['Spellbook','Arcane focus'])
	if class_index(idx) in [2,3] or not u.hero: u.pack.append('20 arrows')
	if class_index(idx) == 3: u.pack.append_array(['Dagger','Dagger'])
	if u.has("melee"):
		u.equipment["Main hand"] = u.melee[0]
		u.equipment["Off hand"] = ""
		u.equipment["Armor"] = ""
		u.pack = [u.ranged_attack[0]] if not u.ranged_attack.is_empty() else []
		if u.get("kind", "") == "Ogre": u.pack.append("Javelin")
	update_equipment_stats(idx)
func update_equipment_stats(idx: int):
	var u: Dictionary = units[idx]
	Charms.lost_weapon(u)
	if Wild.active(u):
		u.ac=Wild.ac(self,u,u.wild_form)+2*int(u.get("haste",false))
		return
	if u.hero and Durations.donned(u):combat_note(u.name+" • Donning armor ends Mage Armor.")
	if u.has("natural_ac"):
		u.ac = maxi(u.natural_ac,13+mod(u.stats[1])) if u.has("guest_key") and u.get("mage_armor",false) else u.natural_ac
		if u.get("haste",false):u.ac+=2
		u.ranged = not u.get("ranged_attack",[]).is_empty() and u.equipment.get("Main hand", "") == u.ranged_attack[0]
		return
	gear_ac(u,true)
	u.ranged = u.equipment['Main hand'] in RANGED_GEAR

const RANGED_GEAR=['Javelin','Handaxe','Longbow','Shortbow','Light Crossbow']
func gear_ac(h:Dictionary,battle:bool):
	var armor: String = Relics.base(h.equipment.Armor)
	var dex: int = mod(int(h.stats[1]))
	var shield=2*int(Relics.base(h.equipment["Off hand"])=="Shield")
	var defense=int(armor!="" and (h.get("class","")=="Fighter" or h.get("style","")=="Defense"))
	var base=(13 if h.get("mage_armor" if battle else "field_armor",false) else 10)+dex
	match armor:
		"Chain mail":base=16
		"Studded leather":base=12+dex
		"Leather armor":base=11+dex
		"Chain Shirt":base=13+mini(2,dex)
	h.ac=base+shield+defense
	Kit.armor(self,h)
	h.ac+=Bag.ac(h)+ExtendedSpecies.ac_bonus(h)
	if battle and h.get("haste",false):h.ac+=2

func inventory_editable(idx: int) -> bool:
	return not Wild.active(units[idx]) and not busy and units[idx].hero and not units[idx].has("guest_key") and units[idx].hp > 0 and (finished or (order[turn] == idx and not units[idx].other_spent))
func inventory_allowed(data: Dictionary,destination: String,idx: int) -> bool:
	if not inventory_editable(idx) or data.get('idx',-1) != idx: return false
	var u: Dictionary = units[idx]
	var source: String = data.get('source','')
	var item: String = data.get('item','')
	if source == destination: return false
	if source == 'BACKPACK':
		if not u.pack.has(item): return false
	elif u.equipment.get(source,'') != item: return false
	if destination == 'BACKPACK': return source != 'BACKPACK'
	if not Wild.trained(u,item):return false
	if destination=="Off hand" and Relics.base(u.equipment["Main hand"]) in TWO_HANDED:return false
	if destination=="Main hand" and Relics.base(item) in TWO_HANDED and u.equipment["Off hand"]!="":return false
	if item in Bag.ITEMS:
		return destination==Bag.slot(self,u,item) and u.equipment.has(destination)
	if destination == 'Main hand':
		return item in WEAPONS and (not item in TWO_HANDED or u.equipment['Off hand'] == '')
	if destination == 'Off hand': return item == 'Shield' and u.equipment['Main hand'] not in TWO_HANDED
	if destination == 'Armor': return item in ['Chain mail','Studded leather','Leather armor']
	if destination == 'Footwear': return item == 'Travel boots'
	return false
func inventory_drop(data: Dictionary,destination: String,idx: int):
	if not inventory_allowed(data,destination,idx): return
	var u: Dictionary = units[idx]
	var source: String = data.source
	var item: String = data.item
	if source == 'BACKPACK': u.pack.erase(item)
	else: u.equipment[source] = ''
	if destination == 'BACKPACK': u.pack.append(item)
	else:
		var old: String = u.equipment[destination]
		if old != '': u.pack.append(old)
		u.equipment[destination] = item
	if not finished: equipment_session_changed = true
	update_equipment_stats(idx)
	write_log('%s moves %s to %s.'%[u.name,item,destination])
	refresh_combat()
	arena.active = false
	sheet_summary.text = record_summary(idx)
	sheet_summary.tooltip_text = record_tooltip(idx)
	fill_equipment(equipment_view,idx)
func fill_equipment(parent: VBoxContainer,idx: int):
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
	Bag.draw_list(self,parent,units[idx],null,false,idx)

func use_action_surge():
	var u: Dictionary = units[order[turn]]
	if busy or finished or not u.hero or u.action_surge <= 0 or u.get("lethargy",false): return
	u.action_surge -= 1
	u.actions_left += 1
	u.acted = false
	targeting = false
	combat_note('%s uses Action Surge (0/1 charges): %d actions available.'%[u.name,u.actions_left], "status")
	await player_ability('ACTION SURGE • +1 ACTION')

func use_second_wind():
	var u: Dictionary = units[order[turn]]
	if busy or finished or not u.hero or u.bonus_spent or u.second_wind <= 0 or u.hp >= u.max_hp: return
	u.second_wind -= 1
	u.bonus_spent = true
	targeting = false
	busy = true
	var epoch: int = generation
	refresh_combat()
	write_log('%s uses Second Wind (bonus action; %d/2 charges).'%[u.name,u.second_wind])
	await flash(u.pos,'ability','SECOND WIND',epoch,0.65)
	if epoch != generation: return
	var die: int = rng.randi_range(1,10)
	var total: int = die + int(u.level)
	var healed: int = mini(total,u.max_hp-u.hp)
	arena.fx = {'pos':u.pos,'phase':'heal_roll','roll':total,'rolling':true,'speed':Catalogue.rate(self),'started':Time.get_ticks_msec(),'bonus':int(u.level),'max_roll':10}
	await get_tree().create_timer((0.48)/Catalogue.rate(self)).timeout
	if epoch != generation: return
	arena.fx.rolling = false
	await get_tree().create_timer((0.3)/Catalogue.rate(self)).timeout
	if epoch != generation: return
	u.hp += healed
	Records.heal(u,u,healed)
	play_sound("heal")
	combat_note('Second Wind: d10 (%d) + %d = %d; restored %d HP. %s: %d/%d HP.'%[die,u.level,total,healed,u.name,u.hp,u.max_hp], "restore")
	arena.fx = {'pos':u.pos,'phase':'heal','text':'+%d'%healed,'speed':Catalogue.rate(self),'started':Time.get_ticks_msec()}
	await get_tree().create_timer((0.65)/Catalogue.rate(self)).timeout
	if epoch != generation: return
	arena.fx.clear()
	busy = false
	refresh_combat()

func cycle_maneuver():
	var idx: int = order[turn]
	var u: Dictionary = units[idx]
	if busy or finished or not u.hero or u.superiority <= 0 or modal_pending: return
	var dialog := AcceptDialog.new()
	dialog.title = "COMBAT SUPERIORITY"
	dialog.ok_button_text = "Cancel"
	add_child(dialog)
	modal_pending = true
	arena.active = false
	var content := book_frame(dialog,Color("#252735"))
	content.custom_minimum_size.x = 510
	label(content,"SELECT MANEUVER",24,Color("#e7c783"))
	label(content,"%s  •  %d superiority dice (d%d)"%[u.name,u.superiority,10 if hero_level(idx)>=10 else 8],16)
	var options: Array = [["","Off","Make a normal attack. No superiority die spent."],["Trip","Trip Attack","On a hit, add a superiority die to damage. A Large or smaller target must make a Strength save or fall prone."],["Precision","Precision Attack","When you miss, add a superiority die to the attack roll to try to turn it into a hit."],["Menacing","Menacing Attack","On a hit, add a superiority die to damage. The target makes a Wisdom save or becomes frightened until the end of your next turn."]]
	var epoch: int = generation
	var close_menu := func():
		modal_pending = false
		if epoch == generation: arena.active = true
		dialog.queue_free()
	for entry in options:
		var option: Array = entry
		var key: String = option[0]
		var choice := button(content,("✓  " if u.maneuver == key else "")+str(option[1]),func():
			if epoch == generation and order[turn] == idx:
				u.maneuver = key
				refresh_combat()
			close_menu.call())
		color_action(choice,Color("#655087") if key != "" else Color("#40515d"))
		choice.tooltip_text = str(option[2])+ ("\nFree selection; no action cost. Spend one d%d superiority die only when triggered. Use your normal weapon range. Selection resets each turn. Dice recover on a short or long rest."%(10 if u.level>=10 else 8) if key!="" else "\nFree selection; cancels the armed maneuver.")
	label(content,"Selection resets to Off at the beginning of every turn. Dice are spent only when a maneuver triggers.",14)
	dialog.confirmed.connect(close_menu)
	dialog.canceled.connect(close_menu)
	dialog.popup_centered(Vector2i(570,390))

const SPELL_BOOK = [
	["Cure Wounds","Magic action","No concentration • Instantaneous","Touch • Restore 2d8 + Wisdom HP to a creature.","+2d8 (2–16) healing per slot level above 1."],
	["Longstrider","Magic action","No concentration • 1 hour","Touch • Increase a creature’s Speed by 10 ft.","One additional creature per slot level above 1."],
	["Entangle","Magic action","Concentration • Up to 1 minute","90 ft • A 20-ft square becomes difficult terrain. Creatures in the area make a Strength save or become restrained; they can use an action to attempt escape.","No additional effect."],
	["Fog Cloud","Magic action","Concentration • Up to 1 hour","120 ft • Create a 20-ft-radius heavily obscured sphere of fog.","Radius increases by 20 ft per slot level above 1."],
	["Hunter’s Mark","Bonus action","Concentration • Up to 1 hour","90 ft • Mark a visible creature. Deal an extra 1d6 (1–6) force damage on a hit; transfer the mark after the target falls.","Level 3–4: up to 8 hours; level 5+: up to 24 hours."]
]
func confirm_combat(title_text: String, message: String, callback: Callable):
	if modal_pending: return
	modal_pending = true
	arena.active = false
	var dialog := ConfirmationDialog.new()
	dialog.title = title_text
	dialog.dialog_text = message
	dialog.ok_button_text = "Continue"
	add_child(dialog)
	var epoch: int = generation
	dialog.confirmed.connect(func():
		modal_pending = false
		dialog.queue_free()
		if epoch == generation:
			arena.active = true
			if callback.is_valid():callback.call())
	dialog.canceled.connect(func():
		modal_pending = false
		dialog.queue_free()
		if epoch == generation: arena.active = true)
	dialog.popup_centered(Vector2i(520,180))
	return dialog
# Blocking narration box: tolls + narrates, waits for the player to continue.
func narrate(title_text: String, message: String, callback: Callable = Callable(), sound_key: String = "bell"):
	play_sound(sound_key)
	confirm_combat(title_text,message,callback)
func town_intro_box():
	if TownDefenses.active(self):TownDefenses.intro_box(self)
func _town_intro():town_intro_box()
func book_frame(parent: Node, tint: Color) -> VBoxContainer:
	var frame := PanelContainer.new()
	var style=Folio.frame(tint.lerp(Color("#0c2024"),.40),16,14)
	frame.add_theme_stylebox_override("panel",style)
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	parent.add_child(frame)
	var content := VBoxContainer.new()
	content.set_meta("vellum",false)
	content.add_theme_constant_override("separation",10)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	if parent is AcceptDialog:
		frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
		frame.custom_minimum_size = Vector2(minf(760.0, get_viewport_rect().size.x * 0.72), minf(520.0, get_viewport_rect().size.y * 0.62))
		var scroll := ScrollContainer.new()
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		frame.add_child(scroll)
		scroll.add_child(content)
	else:
		frame.custom_minimum_size.x = 0
		frame.add_child(content)
	return content

func spell_ready(data: Array) -> bool:
	var u: Dictionary = units[caster_index()]
	if not Camp.ready(u,data[0]):return false
	if data[0]=="Cure Wounds" and u.actions_left>0 and not slot_cast_this_turn and (u.ranger_slots[1]>0 or u.ranger_slots[2]>0):return true
	var mark: bool = data[0] == "Hunter’s Mark"
	var transfer: bool = mark and concentration_owner == caster_index() and concentration == data[0] and mark_target >= 0 and units[mark_target].hp <= 0
	if mark and u.bonus_spent: return false
	if not mark and u.actions_left <= 0: return false
	return (mark and (units[caster_index()].mark_charges > 0 or transfer)) or (u.slots > 0 and not slot_cast_this_turn)
func book_cell(parent: Node,value: String,width: int,heading: bool = false) -> Label:
	var l := label(parent,value,13 if not heading else 14,Color("#f0d097") if heading else Color("#e6e0d2"))
	l.custom_minimum_size.x = width
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL if width >= 300 else Control.SIZE_FILL
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l
func slot_glyphs(current: int,total: int) -> String:
	var out: Array[String] = []
	for i in range(total): out.append("⚡" if i < current else "•")
	return " ".join(out)

func spell_chip(parent: Node,title: String,detail: String,tint: Color) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = tint.lerp(Color("#0a1d29"),0.45).darkened(0.35)
	style.border_color = tint.lightened(0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: style.set_content_margin(side,8)
	panel.add_theme_stylebox_override("panel",style)
	panel.custom_minimum_size = Vector2(170,56)
	parent.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation",2)
	panel.add_child(box)
	label(box,title,13,Color("#f0d097"))
	label(box,detail,15,Color("#ffffff"))
	return panel

func add_spell_header(parent: Node,caster_name: String,subtitle: String,slot_panels: Array,accent: Color):
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation",8)
	parent.add_child(top)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(left)
	label(left,"FIELD GRIMOIRE",26,Color("#f0d097"))
	label(left,caster_name+" • "+subtitle,15,accent)
	var slots := HBoxContainer.new()
	slots.alignment = BoxContainer.ALIGNMENT_END
	slots.add_theme_constant_override("separation",8)
	top.add_child(slots)
	for entry in slot_panels:
		spell_chip(slots,str(entry[0]),str(entry[1]),Color(str(entry[2])))

func spellbook_row(parent: Node,spell_name: String,meta: String,desc: String,buttons: Array,disabled_row: bool = false):
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#252424") if not disabled_row else Color("#2f2929")
	style.border_color = Color("#8c744d")
	style.set_border_width_all(2)
	style.set_corner_radius_all(7)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: style.set_content_margin(side,10)
	panel.add_theme_stylebox_override("panel",style)
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	panel.add_child(row)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation",4)
	row.add_child(left)
	label(left,spell_name,18,Color("#f0d097"))
	label(left,meta,13,Color("#b8d5ef"))
	var desc_box := PanelContainer.new()
	var desc_style := StyleBoxFlat.new()
	desc_style.bg_color = Color("#1f1f1f")
	desc_style.border_color = Color("#4f4a44")
	desc_style.set_border_width_all(1)
	desc_style.set_corner_radius_all(3)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: desc_style.set_content_margin(side,8)
	desc_box.add_theme_stylebox_override("panel",desc_style)
	left.add_child(desc_box)
	var desc_label := label(desc_box,desc,13,Color("#e7e0d2"))
	desc_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 184
	right.add_theme_constant_override("separation",6)
	row.add_child(right)
	for spec in buttons:
		var b := button(right,str(spec[0]),spec[1])
		b.custom_minimum_size = Vector2(150,38)
		b.add_theme_font_size_override("font_size",14)
		color_action(b,Color(str(spec[4]) if spec.size() > 4 else "#4a5e6a"))
		b.disabled = bool(spec[2])
		b.tooltip_text = str(spec[3])

func open_ranger_spellbook(interactive: bool):
	spell_menu = AcceptDialog.new()
	spell_menu.title = str(units[caster_index()].name).to_upper()+" / FIELD GRIMOIRE"
	spell_menu.ok_button_text = ("Close Spellbook" if interactive else "Close")
	add_child(spell_menu)
	if interactive:
		modal_pending = true
		arena.active = false
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1000,580)
	spell_menu.add_child(scroll)
	var content := book_frame(scroll,Color("#2f2721"))
	add_spell_header(content,str(units[caster_index()].name),"Ranger • Spell Save DC %d • Spell Attack %+d"%[ranger_dc(),ranger_dc()-8],[["LEVEL I",slot_glyphs(units[caster_index()].slots,Progress.slots(hero_level(caster_index()),true)[0]),"#4465a8"],["FREE MARKS",slot_glyphs(units[caster_index()].mark_charges,2),"#507442"],["CONCENTRATION",(concentration if concentration != "" else "None"),"#7b5f34"]],Color("#b4d7ae"))
	var section := PanelContainer.new()
	var ss := StyleBoxFlat.new()
	ss.bg_color = Color("#201c18")
	ss.border_color = Color("#977849")
	ss.set_border_width_all(2)
	ss.set_corner_radius_all(6)
	for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: ss.set_content_margin(side,10)
	section.add_theme_stylebox_override("panel",ss)
	content.add_child(section)
	var sec_box := VBoxContainer.new()
	sec_box.add_theme_constant_override("separation",8)
	section.add_child(sec_box)
	label(sec_box,"Level 1 Spells",20,Color("#f0d097"))
	for data in SPELL_BOOK:
		if not Camp.ready(units[caster_index()],data[0]):continue
		var name_text: String = data[0]
		var action_text: String = str(data[1])
		var conc_text: String = ("Concentration" if str(data[2]).begins_with("Concentration") else "No concentration")
		var duration_text: String = str(data[2]).get_slice(" • ",1)
		var meta := "Level 1  |  %s  |  %s" % [action_text, conc_text]
		var desc := "%s\nDuration: %s\nAt Higher Levels: %s" % [str(data[3]), duration_text, str(data[4])]
		var buttons: Array = []
		if interactive:
			var ready: bool = spell_ready(data)
			var mark: bool = name_text == "Hunter’s Mark"
			var transfer: bool = mark and concentration_owner == caster_index() and concentration == name_text and mark_target >= 0 and units[mark_target].hp <= 0
			if mark:
				buttons.append(["FREE (%d/2)"%units[caster_index()].mark_charges, select_spell.bind(name_text,"free",1), not ready or units[caster_index()].mark_charges <= 0 or transfer, "Cast using Favored Enemy free use.", "#507442"])
				if transfer:
					buttons.append(["TRANSFER", select_spell.bind(name_text,"transfer",1), false, "Move your existing mark to a new target.", "#76624b"])
			buttons.append(["L1 (%d)"%units[caster_index()].slots, select_spell.bind(name_text,"slot",1), not ready or units[caster_index()].slots <= 0 or slot_cast_this_turn or transfer, "Spend a 1st-level spell slot.", "#4465a8"])
			if name_text=="Cure Wounds":
				for lv in [2,3]:
					var left:int=units[caster_index()].ranger_slots[lv-1]
					if left>0:buttons.append(["L%d (%d)"%[lv,left],select_spell.bind(name_text,"slot",lv),not ready,"%dd8 + Wisdom"%(lv*2),"#4465a8"])
		else:
			buttons.append(["L1 (%d)"%units[caster_index()].slots, func(): return, true, "Reference only.", "#4465a8"])
		spellbook_row(sec_box,name_text,meta,desc,buttons,not interactive)
	if interactive:
		spell_menu.confirmed.connect(close_spellbook)
		spell_menu.canceled.connect(close_spellbook)
		spell_menu.popup_centered(Vector2i(1140,700))
	else:
		spell_menu.confirmed.connect(spell_menu.queue_free)
		spell_menu.canceled.connect(spell_menu.queue_free)
		spell_menu.popup_centered(Vector2i(1080,720))

func wizard_slot_effect(data: Array,level: int) -> String:
	var extra: int = maxi(0,level-int(data[1]))
	var mode: String = str(data[3])
	if mode == "missile": return "%d darts; 1d4+1 (2–5) each; total %d–%d" % [3+extra,(3+extra)*2,(3+extra)*5]
	if mode == "rays": return "%d rays; 2d6 (2–12) each; total %d–%d if all hit" % [3+extra,(3+extra)*2,(3+extra)*12]
	if mode in ["cone","cube","sphere"]: return dice_range(int(data[4])+extra,int(data[5]))+" damage; save for half."
	return str(data[6])

func open_wizard_spellbook(interactive: bool):
	spell_menu = AcceptDialog.new()
	spell_menu.title = str(units[caster_index()].name).to_upper()+" / FIELD GRIMOIRE"
	spell_menu.ok_button_text = ("Close Spellbook" if interactive else "Close")
	add_child(spell_menu)
	if interactive:
		modal_pending = true
		arena.active = false
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1000,580)
	spell_menu.add_child(scroll)
	var content := book_frame(scroll,Color("#282235"))
	add_spell_header(content,str(units[caster_index()].name),"Wizard • Spell Save DC %d • Spell Attack %+d"%[8+wizard_bonus(),wizard_bonus()],[["CANTRIPS","∞","#655087"],["LEVEL I",slot_glyphs(units[caster_index()].wizard_slots[0],Progress.slots(hero_level(caster_index()))[0]),"#4465a8"],["LEVEL II",slot_glyphs(units[caster_index()].wizard_slots[1],Progress.slots(hero_level(caster_index()))[1]),"#5b58a8"]],Color("#cdbbff"))
	var crystals=preload("res://slot_gems.gd").new()
	content.add_child(crystals)
	crystals.set_hero(self,units[caster_index()])
	var grouped := {"Cantrips": []}
	for n in range(1,7):grouped["Level "+str(n)]=[]
	for data in WIZARD_SPELLS:
		if not Camp.ready(units[caster_index()],data[0]):continue
		if int(data[1]) > Progress.tier(hero_level(caster_index())): continue
		grouped["Cantrips" if int(data[1]) == 0 else "Level "+str(data[1])].append(data)
	for key in grouped:
		if grouped[key].is_empty(): continue
		var section := PanelContainer.new()
		var ss := StyleBoxFlat.new()
		ss.bg_color = Color("#1e1a26")
		ss.border_color = Color("#866db4")
		ss.set_border_width_all(2)
		ss.set_corner_radius_all(6)
		for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: ss.set_content_margin(side,10)
		section.add_theme_stylebox_override("panel",ss)
		content.add_child(section)
		var sec_box := VBoxContainer.new()
		sec_box.add_theme_constant_override("separation",8)
		section.add_child(sec_box)
		label(sec_box,key,20,Color("#f0d097"))
		for data in grouped[key]:
			var name_text: String = data[0]
			var level_num: int = int(data[1])
			var meta := "%s  |  Magic action  |  No concentration" % [("Cantrip" if level_num == 0 else "Level %d"%level_num)]
			var range_text := "Self" if int(data[2]) == 0 else str(data[2])+" ft"
			var desc := "%s\nRange: %s\nAt Higher Levels: %s" % [str(data[6]), range_text, str(data[7])]
			if level_num == 1 and hero_level(caster_index()) >= 3: desc += "\nLevel 2: "+wizard_slot_effect(data,2)
			var buttons: Array = []
			if interactive:
				if level_num == 0:
					buttons.append(["CANTRIP", select_spell.bind(name_text,"cantrip",0), units[caster_index()].actions_left <= 0, "Unlimited casting.", "#655087"])
				else:
					for level in range(level_num,Progress.tier(hero_level(caster_index()))+1):
						buttons.append(["L%d (%d)"%[level,units[caster_index()].wizard_slots[level-1]], select_spell.bind(name_text,"slot",level), units[caster_index()].actions_left <= 0 or slot_cast_this_turn or units[caster_index()].wizard_slots[level-1] <= 0, (str(data[6]) if level == level_num else wizard_slot_effect(data,level)), "#4465a8" if level == 1 else "#5b58a8"])
			else:
				if level_num == 0:
					buttons.append(["CANTRIP", func(): return, true, "Reference only.", "#655087"])
				else:
					for level in range(level_num,Progress.tier(hero_level(caster_index()))+1):
						buttons.append(["L%d (%d)"%[level,units[caster_index()].wizard_slots[level-1]], func(): return, true, (str(data[6]) if level == level_num else wizard_slot_effect(data,level)), "#4465a8" if level == 1 else "#5b58a8"])
			spellbook_row(sec_box,name_text,meta,desc,buttons,not interactive)
	if interactive:
		spell_menu.confirmed.connect(close_spellbook)
		spell_menu.canceled.connect(close_spellbook)
		spell_menu.popup_centered(Vector2i(1160,700))
	else:
		spell_menu.confirmed.connect(spell_menu.queue_free)
		spell_menu.canceled.connect(spell_menu.queue_free)
		spell_menu.popup_centered(Vector2i(1100,730))

func can_open_spellbook(idx: int) -> bool:
	if class_index(idx) == 1: return units[idx].actions_left > 0
	if class_index(idx) == 2:
		for data in SPELL_BOOK:
			if spell_ready(data): return true
	return false

func select_spell(name_text: String,payment: String,level: int):
	close_spellbook()
	spell_choice = name_text
	spell_payment = payment
	slot_level = level
	targeting = false
	refresh_combat()

func choose_spell():
	if busy or finished or modal_pending:return
	if spell_choice!="":cancel_targeting()
	elif Magic.caster(self,units[order[turn]]):Magic.book(self,units[order[turn]],false)









func close_spellbook():
	spell_reference_index = -1
	modal_pending = false
	if is_instance_valid(spell_menu): spell_menu.queue_free()
	arena.active = true

func valid_spell_cell(p: Vector2i) -> bool:
	if MapTargets.active(self):return map_selector.valid(occupant(p))
	if Spirit.aiming(self):return arena.targets.has(occupant(p)) or arena.spell_cells.has(p)
	if spell_payment in ["breath","step"]:return Heritage.valid(self,p)
	if spell_payment=="wild":return Feral.valid_for(self,order[turn],spell_choice,p)
	if spell_payment=="monk":return arena.targets.has(occupant(p))
	if spell_payment=="index" and Magic.ALL.has(spell_choice):return Magic.valid(self,p)
	if class_index(order[turn]) == 1: return wizard_valid(p)
	if p.x < 0 or p.y < 0 or p.x >= map_size.x or p.y >= map_size.y: return false
	var u: Dictionary = units[caster_index()]
	var distance: int = distance_ft(u.pos,p)
	if not visible_between(u.pos,p): return false
	var idx: int = occupant(p)
	if spell_choice in ["Cure Wounds","Longstrider"]: return distance <= 5 and idx >= 0 and units[idx].hero and not units[idx].dead
	if spell_choice == "Hunter’s Mark": return distance <= 90 and idx >= 0 and not units[idx].hero and not units[idx].hidden
	return distance <= (90 if spell_choice == "Entangle" else 120) and terrain.get(p,"") != "wall"
func end_concentration(idx:int=-1):
	Focus.end(self,idx if idx>=0 else concentration_owner)

func cast_at(p: Vector2i, confirmed: bool = false):
	var layer=Aoe.scope(self)
	await _cast_at(p,confirmed)
	Aoe.close(layer)

func _cast_at(p: Vector2i, confirmed: bool = false):
	if MapTargets.active(self):map_selector.pick(occupant(p));return
	if Spirit.aiming(self):await Spirit.command(self,p);return
	if spell_payment in ["breath","step"] and spell_choice!="":await Heritage.cast(self,p);return
	if spell_payment=="wild" and spell_choice!="":await Feral.activate(self,p);return
	if spell_payment=="monk" and spell_choice!="":await Kit.hit(self,occupant(p));return
	if spell_payment=="index" and Magic.ALL.has(spell_choice):await Magic.cast(self,p,confirmed);return
	if class_index(order[turn]) == 1:
		await wizard_cast(p,confirmed)
		return
	if busy or finished or modal_pending or class_index(order[turn]) != 2 or spell_choice == "" or not valid_spell_cell(p): return
	var u: Dictionary = units[caster_index()]
	var spell: String = spell_choice
	var target: int = occupant(p)
	var bonus: bool = spell == "Hunter’s Mark"
	var transfer: bool = bonus and concentration_owner == caster_index() and concentration == "Hunter’s Mark" and mark_target >= 0 and units[mark_target].hp <= 0
	if spell_payment == "transfer" and not transfer: return
	if spell_payment == "free" and (not bonus or units[caster_index()].mark_charges <= 0): return
	if spell_payment=="slot":
		if slot_cast_this_turn or slot_level<1 or slot_level>3:return
		if slot_level==1 and u.slots<=0:return
		if slot_level>1 and (spell!="Cure Wounds" or u.ranger_slots[slot_level-1]<=0):return
	if bonus and u.bonus_spent: return
	if not bonus and Focus.normal(u)<=0: return
	if not confirmed and not transfer:
		var warnings=[]
		if u.has("focus") and spell in ["Entangle","Fog Cloud","Hunter’s Mark"]:warnings.append(Focus.warning(self,caster_index(),"Casting "+spell))
		if Stealth.spell_warning(u,spell)!="":warnings.append(Stealth.spell_warning(u,spell))
		if warnings:
			confirm_combat("Confirm casting", "\n".join(warnings),func(): cast_at(p,true))
			return
	if not transfer:
		Records.cast(u,slot_level if spell_payment=="slot" else -1)
		Stealth.cast(self,u,spell)
	if bonus: u.bonus_spent = true
	else: u.actions_left -= 1
	if spell_payment == "slot":
		if slot_level==1:u.slots-=1
		else:u.ranger_slots[slot_level-1]-=1
		slot_cast_this_turn = true
	elif spell_payment == "free": units[caster_index()].mark_charges -= 1
	spell_choice = ""
	busy = true
	var epoch: int = generation
	refresh_combat()
	combat_note("%s casts %s; %d slots, %d/2 free marks."%[u.name,spell,u.slots,u.mark_charges], "status")
	await flash(u.pos,"ability",spell.to_upper(),epoch,0.7)
	if epoch != generation: return
	await spell_effect(spell,u.pos,p,[],epoch)
	if epoch != generation: return
	if spell == "Cure Wounds":
		var total:int=mod(u.stats[4])
		for n in 2*slot_level:total+=rng.randi_range(1,8)
		var healed:int=mini(units[target].max_hp-units[target].hp,maxi(1,total))
		units[target].hp += healed
		Records.heal(u,units[target],healed)
		if healed > 0 and units[target].hp == healed:
			revive(target)
		play_sound("heal")
		combat_note("Cure Wounds • %dd8 %+d restores %d HP."%[slot_level*2,mod(u.stats[4]),healed], "restore")
		arena.fx = {"pos":p,"phase":"heal","text":"+%d"%healed,"speed":Catalogue.rate(self),"started":Time.get_ticks_msec()}
		await get_tree().create_timer((0.65)/Catalogue.rate(self)).timeout
	elif spell == "Longstrider":
		if not units[target].longstrider:
			Durations.apply(self,units[target],"Longstrider",target)
			if target == caster_index():
				u.turn_speed += 10
				if not u.get("restrained",false): u.remaining += 10
		combat_note(units[target].name+" gains 10 ft Speed.", "status")
	elif spell == "Hunter’s Mark":
		if not transfer:Focus.begin(self,caster_index(),spell)
		Focus.mark(self,caster_index(),target)
		combat_note(units[target].name+" is marked.", "status")
	else:
		Focus.begin(self,caster_index(),spell)
		var cells: Array[Vector2i] = []
		if spell == "Entangle":
			for y in range(p.y,p.y+4):
				for x in range(p.x,p.x+4): cells.append(Vector2i(x,y))
		else:
			for y in range(p.y-4,p.y+5):
				for x in range(p.x-4,p.x+5):
					if Vector2(x-p.x,y-p.y).length() <= 4: cells.append(Vector2i(x,y))
		for c in cells:
			if c.x < 0 or c.y < 0 or c.x >= map_size.x or c.y >= map_size.y or terrain.get(c,"") == "wall": continue
			if spell == "Entangle": vines[c] = true
			else: fog[c] = true
		Focus.area(self,caster_index(),"snare" if spell=="Entangle" else "fog",cells)
		await Aoe.show(self,spell,cells.filter(func(c):return terrain.get(c,"")!="wall"),epoch,"",{"safe":[caster_index()]})
		if epoch!=generation:return
		if spell == "Entangle":
			for i in range(units.size()):
				if i == caster_index() or units[i].hp <= 0 or not footprint_cells(i,units[i].pos).any(func(c): return vines.has(c)): continue
				var d: int = rng.randi_range(1,20)
				var b: int = saving_bonus(i,0)
				if d+b<ranger_dc():Focus.apply(units[i],"restrained",true,caster_index())

				await check_animation(units[i].pos,d+b,ranger_dc(),b,epoch,"ENTANGLE • STR SAVE",{},{"area":true,"who":i})
				if epoch != generation: return
	if epoch != generation: return
	arena.fx.clear()
	busy = false
	refresh_combat()

func escape_vines():
	var who:int=order[turn]
	if units[who].has("gripped_by") or units[who].has("wild_web"):
		if use_action():
			var stamp=generation
			busy=true
			refresh_combat()
			if units[who].has("wild_web"):await Feral.escape(self,who)
			else:await Bestiary.escape(self,who)
			if stamp!=generation:return
			busy=false
		refresh_combat()
		return
	if units[order[turn]].get("adhered",false):
		if use_action():
			busy=true
			var stamp=generation
			await DM.Observations.break_free(self,order[turn])
			if stamp!=generation:return
			busy=false
		refresh_combat()
		return
	if units[order[turn]].get("burning_web",false):
		await escape_burning_web()
		return
	var u: Dictionary = units[order[turn]]
	var dc: int = Focus.restraint_dc(self,u)
	if u.get("entangled_rope",false):dc=16
	if not u.get("restrained",false) or not use_action(): return
	var trace={"who":who}
	var d: int = ControlMagic.check(self,who,0,false,false,trace)
	var b: int = mod(u.stats[0])
	busy = true
	var epoch: int = generation
	refresh_combat()
	await check_animation(u.pos,d+b,dc,b,epoch,"BREAK ROPE" if u.get("entangled_rope",false) else "ESCAPE VINES",{},trace)
	if epoch != generation: return
	if d+b >= dc:
		u.restrained = false
		u.entangled_rope=false
		u.remaining = effective_speed(order[turn])
		await flash(u.pos,"ability","RESTRAINT ENDED",epoch,0.55)
		if epoch != generation: return
	combat_note("%s escape check %d vs DC %d."%[u.name,d+b,dc], "roll")
	busy = false
	refresh_combat()

func class_name_for(idx: int) -> String:
	if units[idx].has("guest_key"):return "NPC • "+units[idx].role
	return "%s %d"%[units[idx].get("class","Fighter"),hero_level(idx)] if units[idx].hero else str(units[idx].get("kind","Goblin"))
func displayed_ac(u:Dictionary)->int:
	return effective_ac(u,0,true)
func ac_breakdown(idx: int) -> String:
	var u:Dictionary=units[idx]
	var msg=base_ac_breakdown(idx)
	if u.get("spell_slow",false):msg+=" − Slow 2"
	if u.get("guard",0):msg+=" + Guard "+str(u.guard)
	if u.get("shielded",false):msg+=" + Shield 5"
	if u.get("flourish_ac",0):msg+=" + Defensive Flourish "+str(u.flourish_ac)
	if NewPaths.shield_bonus(self,u)>0:msg+=" + War God’s Blessing 2"
	if u.ac!=displayed_ac(u):msg+=" = %d AC"%displayed_ac(u)
	return msg
func base_ac_breakdown(idx: int) -> String:
	var u: Dictionary = units[idx]
	if Wild.active(u):return u.wild_form+" • "+("Lunar defense" if Wild.moon(u) else "Natural armor")+" • AC "+str(u.ac)
	if u.has("natural_ac"): return "Stat-block AC %d"%u.natural_ac+(" + Haste 2" if u.get("haste",false) else "")
	var armor: String = u.equipment.Armor
	var dex: int = mod(u.stats[1])
	var result: String = "Chain mail 16" if armor == "Chain mail" else ("Studded leather 12" if armor == "Studded leather" else ("Leather armor 11" if armor == "Leather armor" else ("Mage Armor 13" if u.get("mage_armor",false) else "Unarmored 10"))) + " + DEX %s"%signed(dex)
	if armor=="Chain Shirt":result="Chain shirt 13 + DEX "+signed(mini(dex,2))
	if Bag.ac(u):result+=" + protective items "+str(Bag.ac(u))
	if armor == "Chain mail": result += " (heavy armor: DEX +0)"
	if Relics.base(u.equipment["Off hand"]) == "Shield": result += " + shield 2"
	if (class_index(idx) == 0 or u.get("style","")=="Defense") and armor != "": result += " + Defense 1"
	if armor=="" and class_index(idx) in [4,8,10]:result+=" (includes class defense when higher)"
	if u.get("haste",false):result+=" + Haste 2"
	return result + " = %d AC"%u.ac
func record_tooltip(idx: int) -> String:
	var u: Dictionary = units[idx]
	return "ARMOR CLASS %d\n%s\n\nHP: %d / %d\nBase Speed: %d ft\nInitiative modifier: %s\nProficiency: +%d" % [displayed_ac(u),ac_breakdown(idx),u.hp,u.max_hp,u.speed,signed(mod(u.stats[1])),Progress.pb(hero_level(idx))]

func item_tooltip(item: String) -> String:
	return Inspect.generic(self,item)
func fog_between(a: Vector2i,b: Vector2i) -> bool:
	var obscuring=[]
	for actor in units:
		var f=actor.get("focus",{})
		if f.get("spell","") in ["Wall of Fire","Cloudkill"] and f.get("terrain_ready",false):obscuring.append(f.cells)
	if not obscuring and not fog:return false
	var steps: int = maxi(1,distance_ft(a,b))
	for k in range(steps+1):
		var p: Vector2i = Vector2i((Vector2(a).lerp(Vector2(b),float(k)/steps)+Vector2(.5,.5)).floor())
		if fog.has(p):return true
		for cells in obscuring:
			if p in cells:return true
	return false
func cancel_targeting():
	if MapTargets.active(self):map_selector.finish(false);return
	if jumping:
		jumping = false
		refresh_combat()
		return
	if busy or modal_pending or not (targeting or spell_choice != ""): return
	targeting = false
	wall_points.clear()
	spell_choice = ""
	refresh_combat()
func _input(event: InputEvent):
	if MapTargets.active(self) and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		map_selector.finish(false)
		return
	if ProneNotice.intercept(self,event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE and auto_combat:
		get_viewport().set_input_as_handled()
		stop_auto_combat()
func _unhandled_key_input(event: InputEvent):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode>=KEY_1 and event.keycode<=KEY_6 and is_instance_valid(deck) and deck.is_inside_tree() and deck.available():
		if not get_viewport().gui_get_focus_owner() is LineEdit:
			get_viewport().set_input_as_handled()
			deck.use(event.keycode-KEY_1,event.shift_pressed)
			return
	if event.is_action_pressed("ui_cancel") and has_node("Interaction"):
		for btn in get_node("Interaction").find_children("*","Button",true,false):
			if btn.text=="Back to map":
				get_viewport().set_input_as_handled()
				Scenes.close(self)
				return
	if event.is_action_pressed("ui_cancel") and not in_exploration and is_instance_valid(arena) and arena.is_inside_tree(): cancel_targeting()
func fill_spell_reference(parent: VBoxContainer):
	label(parent,"SPELL REFERENCE",22,Color("#e7c783"))
	for data in SPELL_BOOK:
		label(parent,str(data[0])+" — "+str(data[3]),15)

func is_goblin(idx: int) -> bool:
	return not units[idx].hero and (not units[idx].has("melee") or has_trait(idx,"nimble"))
func has_trait(idx: int, trait_name: String) -> bool:
	return units[idx].get("traits_list",[]).has(trait_name)

func drop_thrown(idx: int,cell: Vector2i,item: String):
	var u: Dictionary = units[idx]
	u.equipment["Main hand"] = ""
	if not ground_items.has(cell): ground_items[cell] = []
	ground_items[cell].append(item)
	Throws.dropped(u,cell,item)
	write_log("%s throws %s; it lands at (%d,%d)."%[u.name,item,cell.x+1,cell.y+1])
	arena.queue_redraw()
func collect_ground(idx: int,cell: Vector2i):
	if not ground_items.has(cell):return
	var h=units[idx]
	var items: Array = ground_items[cell]
	var left={}
	for item in items.duplicate():
		if h.hero and not Carry.receive(self,h,item):
			if not left.has(item):combat_note(Carry.reason(self,h,item)+" It stays on the ground.","status")
			left[item]=true
			continue
		if not h.hero:h.pack.append(item)
		items.erase(item)
		Throws.picked(self,cell,item,h)
		write_log("%s picks up %s (backpack)."%[h.name,item])
	if items.is_empty():ground_items.erase(cell)
	arena.queue_redraw()

func present(idx: int) -> bool:
	var u: Dictionary = units[idx]
	if u.get("waiting_outside",false) and u.hp>0:return true
	return not u.get("banished",false) and not u.get("astral",false) and not u.get("pending_arrival",false) and (u.hp > 0 or (u.hero and not u.get("dead",false)))
func down_status(u: Dictionary) -> String:
	if not u.hero or u.get("dead",false): return "DEAD"
	if u.get("stable",false): return "STABLE"
	return "DOWNED %d✓ / %d✗" % [u.death_success,u.death_failure]
func recover_survivors()->Array[int]:
	var recovered:Array[int]=[]
	for i in units.size():
		var u=units[i]
		if not u.hero or u.hp!=0 or u.get("dead",false):continue
		u.hp=1
		revive(i,true)
		recovered.append(i)
	if recovered:
		arena.queue_redraw()
		refresh_tracker()
	return recovered

func result_row(parent:Control,i:int,recovered:Array[int]):
	var u=units[i]
	var status="%d / %d HP"%[u.hp,u.max_hp]
	if u.get("dead",false):status="Fallen"
	elif i in recovered:status+="   •   Regained consciousness (+1 HP)"
	elif u.hp==0:status+="   •   Unconscious"
	label(parent,"%s   •   %s"%[u.name,status],16,Color("#ef9990") if u.hp==0 else (Color("#8fe1ca") if i in recovered else Color("#b4d7ae")))

func add_result_log(dialog:AcceptDialog):
	dialog.add_button("Combat Log",true,"battle_log")
	dialog.custom_action.connect(func(action):
		if action=="battle_log":open_log(dialog))

func revive(idx: int,after_victory:bool=false):
	var u: Dictionary = units[idx]
	u.death_success = 0
	u.death_failure = 0
	u.stable = false
	u.prone = false
	combat_note(u.name+(" regains consciousness after victory • +1 HP." if after_victory else " regains consciousness and stands."),"restore")
func damage_aftermath(idx: int, previous_hp: int, damage: int, critical: bool, epoch: int, owner:int=-1,weapon_attack:bool=false,element:String=""):
	# Species reactions share the same final damage event as other reactions.
	var u: Dictionary = units[idx]
	if owner>=0 and owner<units.size():BoyzTraits.break_panache(self,owner,idx)
	var injury=damage+int(u.get("absorbed_hit",0))
	if injury>0 and owner>=0 and owner<units.size() and owner!=idx:
		units[owner].erase("chaos_invisible")
		Potions.reveal(self,units[owner],"dealt damage")
	if u.hp<=0:u.erase("chaos_plant");u.erase("chaos_goat")
	u.erase("absorbed_hit")
	if u.hp<=0 and Wild.active(u):Wild.leave(self,idx,"incapacitated")
	if injury<=0 and not u.get("dead",false):return
	ControlMagic.wake(self,idx)
	Charms.damaged(self,idx)
	if u.hp<=0:ControlMagic.fallen(self,idx)
	watch.check(self)
	if injury>0 and u.hp>0:
		var storm=SpeciesCore.storm_retaliation(self,u,owner)
		if storm>0:
			await wizard_damage(owner,element_damage(units[owner],"thunder",storm),false,epoch,true,"Storm’s Thunder",idx)
			if epoch!=generation:return
	if u.hp>0:await ExtendedSpecies.on_damaged(self,idx,owner,injury,element,weapon_attack,epoch)
	if epoch!=generation:return
	if u.hp>0:await Reactions.rebuke(self,idx,owner,epoch)
	if epoch!=generation:return
	if u.hp>0:await Feral.Zones.response(self,idx,epoch)
	if generation!=epoch:return
	if u.has("focus"):
		if u.hp == 0:
			end_concentration(idx)
			await flash(u.pos,"ability","CONCENTRATION ENDED",epoch,0.55)
		else:
			var die: int = rng.randi_range(1,20)
			var trace={"who":idx}
			if "Eldritch Mind" in u.get("invocations",[]):
				var other=rng.randi_range(1,20)
				trace.merge({"first":die,"second":other,"mode":1})
				die=maxi(die,other)
			var bonus: int = saving_bonus(idx,2)
			var dc: int = mini(30,maxi(10,floori(injury/2.0)))
			var spell=Focus.name_of(self,idx)
			var held=die+bonus>=dc
			var feedback={"tag":"HELD" if held else "LOST","detail":spell+(" remains active." if held else " ends."),"burst":false}
			await check_animation(u.pos,die+bonus,dc,bonus,epoch,"Concentration • CON save",feedback,trace)
			if epoch != generation: return
			if die+bonus < dc:
				end_concentration(idx)
				await flash(u.pos,"ability","CONCENTRATION LOST",epoch,0.55)
			else: await flash(u.pos,"ability","CONCENTRATION HELD",epoch,0.45)
		if epoch != generation: return
	if u.hp > 0: return
	Feral.release(self,idx)
	if u.hero and not u.get("dead",false):
		if damage-previous_hp >= u.max_hp:
			u.dead = true
			combat_note(u.name+" dies instantly from massive damage.", "status")
		elif previous_hp == 0:
			u.stable = false
			u.death_failure += 2 if critical else 1
			combat_note("%s takes damage at zero HP • %d failed death saves."%[u.name,u.death_failure],"damage")
			u.dead = u.death_failure >= 3
		else:
			u.prone = true
			u.hidden = false
			u.dodging = false
			u.reaction = false
			u.remaining = 0
			u.actions_left = 0
			u.bonus_spent = true
			combat_note(u.name+" falls unconscious.", "status")
		if not u.dead:
			await flash(u.pos,"ability",down_status(u),epoch,0.65)
			return
	if u.max_hp>0 and u.stats[0]>0 and Surge.returns(self,idx):return
	Records.add(u,"deaths")
	play_sound("death")
	combat_note(u.name+" is dead.", "status")
	await flash(u.pos,"death","DEFEATED",epoch,0.65)
func death_turn(idx: int, epoch: int):
	var u: Dictionary = units[idx]
	busy = true
	refresh_combat()
	if not u.stable:
		var die: int = lucky_d20(idx)
		if ExtendedSpecies.save_advantage(u,2,{"condition":"death"}):
			var other=lucky_d20(idx)
			combat_note("Deathly Resilience • Death save advantage [%d, %d]."%[die,other],"roll")
			die=maxi(die,other)
		Records.add(u,"saves")
		await check_animation(u.pos,die,10,0,epoch,"DEATH SAVE")
		if epoch != generation: return
		if die == 20:
			u.hp = 1
			u.remaining = u.turn_speed
			revive(idx)
			await flash(u.pos,"heal","+1 HP",epoch,0.55)
		elif die == 1: u.death_failure += 2
		elif die >= 10: u.death_success += 1
		else: u.death_failure += 1
		if epoch != generation: return
		if u.hp == 0:
			if u.death_failure >= 3:
				u.dead = true
				Records.add(u,"deaths")
				if Surge.returns(self,idx):
					busy=false
					refresh_combat()
					return
				play_sound("death")
			elif u.death_success >= 3:
				u.stable = true
				u.death_success = 0
				u.death_failure = 0
			combat_note(u.name+": "+down_status(u), "status")
			await flash(u.pos,"death" if u.dead else "ability",down_status(u),epoch,0.65)
	if epoch != generation: return
	busy = false
	if u.hp > 0:
		if u.get("lethargy",false):skip_lethargy(idx,epoch);return
		u.reaction = true
		refresh_combat()
		if auto_combat or u.has("guest_key"): auto_hero_turn(epoch)
	else: advance_turn()
func auto_melee(idx: int):
	if Wild.active(units[idx]):return
	var u: Dictionary = units[idx]
	var desired: String = u.melee[0] if u.has("melee") else (Kit.MELEE[class_index(idx)] if u.hero else "Scimitar")
	if Wild.druid(u) and not Wild.trained(u,desired):desired="Dagger"
	if u.pack.has(desired):
		if desired in TWO_HANDED and u.equipment["Off hand"] != "":
			u.pack.append(u.equipment["Off hand"])
			u.equipment["Off hand"] = ""
		u.pack.erase(desired)
		u.equipment["Main hand"] = desired
	update_equipment_stats(idx)
	write_log(u.name+" automatically equips "+str(weapon_data(idx).name)+" after throwing.")


func toggle_auto_combat():
	if auto_combat:
		stop_auto_combat()
		return
	if busy or finished or modal_pending or not is_instance_valid(arena): return
	if is_instance_valid(sheet) and sheet.visible: return
	if is_instance_valid(spell_menu) and spell_menu.visible: return
	watch.arm(self)
	auto_combat = true
	targeting = false
	spell_choice = ""
	wall_points.clear()
	write_log("AUTO-COMBAT • Attacks and cantrips. Saving spell slots and limited abilities. Space to stop.")
	refresh_combat()
	if units[order[turn]].hero: auto_hero_turn(generation)

func stop_auto_combat():
	auto_combat = false
	write_log("AUTO-COMBAT STOPPED — manual control resumes after the current action.")
	refresh_combat()

func ai_dash(idx: int,epoch: int):
	var u: Dictionary = units[idx]
	var extra: int = effective_speed(idx)
	if u.actions_left <= 0 or extra <= 0: return
	Focus.spend(u,true)
	u.dash_count=u.get("dash_count",0)+1
	u.remaining += extra
	combat_note("%s uses Dash (Action): +%d ft movement."%[u.name,extra], "status")
	arena.track_actor(idx)
	await flash(u.pos,"ability","DASH",epoch,0.55)

func auto_target(idx: int) -> int:
	return HeroPlan.choose(self,idx,true).get("target",-1)

func auto_route(idx: int) -> Array:
	return HeroPlan.route(self,idx)

func conserving()->bool:
	# Stopping mid-animation must not turn a free attack into a paid Smite.
	return auto_combat or auto_action_epoch==generation

func automation(idx:int)->bool:
	return auto_combat or units[idx].has("guest_key")

func auto_hero_turn(epoch: int):
	if busy or finished or epoch != generation or not automation(order[turn]): return
	var idx: int = order[turn]
	var u: Dictionary = units[idx]
	if not u.hero or u.hp <= 0: return
	if u.has("guest_key") and u.ranged and not u.other_spent and units.any(func(t):return not t.hero and t.hp>0 and unit_distance(idx,units.find(t),u.pos,t.pos)<=melee_reach(idx)):set_loadout(idx,false)
	busy = true
	refresh_combat()
	await get_tree().create_timer((0.2)/Catalogue.rate(self)).timeout
	if epoch != generation: return
	if TownDefenses.hold_position(self,idx):
		busy=false
		if not check_end():advance_turn()
		return
	if automation(idx) and Focus.normal(u)>0 and not Stealth.seen_foes(self,idx):
		await Stealth.investigate(self,idx,epoch)
		if epoch!=generation:return
	if automation(idx) and u.prone and can_stand(idx):
		u.remaining -= stand_cost(idx)
		u.prone = false
		write_log(u.name + " stands up.")
		await flash(u.pos,"ability","STAND UP",epoch,0.4)
	if epoch != generation: return
	if automation(idx) and u.get("adhered",false) and Focus.normal(u)>0 and HeroPlan.choose(self,idx).is_empty():
		u.actions_left-=1
		await DM.Observations.break_free(self,idx)
		if generation!=epoch:return
	if automation(idx) and u.get("restrained",false) and Focus.normal(u)>0:
		var trace={"who":idx}
		var die: int = ControlMagic.check(self,idx,0,false,false,trace)
		var bonus: int = mod(u.stats[0])
		u.actions_left -= 1
		var web: bool = u.get("burning_web",false)
		var dc: int = 12 if web else (Focus.restraint_dc(self,u))
		if u.get("entangled_rope",false):dc=16
		await check_animation(u.pos,die+bonus,dc,bonus,epoch,"ESCAPE BURNING WEB" if web else ("BREAK ROPE" if u.get("entangled_rope",false) else "ESCAPE VINES"),{},trace)
		if epoch != generation: return
		if die+bonus >= dc:
			u.restrained = false
			u.burning_web = false
			u.entangled_rope=false
			u.remaining=effective_speed(idx)
			combat_note(u.name + " escapes restraint.", "status")
			await flash(u.pos,"ability","RESTRAINT ENDED",epoch,0.55)
	if epoch != generation: return
	if auto_combat:auto_action_epoch=epoch
	while automation(idx) and Triggers.capable(u) and (u.actions_left>0 or pending_swings(u)>0) and not finished:
		var plan=HeroPlan.choose(self,idx,pending_swings(u)>0)
		if not plan and class_index(idx) in [2,3] and not threatened(idx):
			plan=HeroPlan.draw_bow(self,idx)
		if not plan and u.remaining>0:
			var route=auto_route(idx)
			if route:await move_route(idx,route,epoch)
			if epoch!=generation:return
			if not automation(idx) or not Triggers.capable(u) or finished:break
			plan=HeroPlan.choose(self,idx,pending_swings(u)>0)
		if not plan:plan=HeroPlan.draw_bow(self,idx)
		if not plan and pending_swings(u)>0:
			u.erase("swings")
			u.erase("breath_extra")
			continue
		if not plan:
			var extra=0 if SiegeHeight.defensive(self,idx) else effective_speed(idx)
			var dash_route=HeroPlan.route(self,idx,u.remaining+extra) if extra>0 and not u.get("restrained",false) else []
			if dash_route:
				await ai_dash(idx,epoch)
				if epoch!=generation:return
				if not automation(idx):break
				await move_route(idx,dash_route,epoch)
				if epoch!=generation:return
			elif Focus.normal(u)>0 and not u.dodging:
				busy=false
				await dodge()
				if epoch!=generation:return
				busy=true
			break
		var used=await HeroPlan.commit(self,idx,plan,epoch)
		if epoch!=generation:return
		if not used or check_end():break
	if automation(idx) and not finished:
		await HeroPlan.monk_bonus(self,idx,epoch)
		if epoch!=generation:return
	auto_action_epoch=-1
	busy = false
	if check_end(): refresh_combat()
	elif automation(idx) or u.hp <= 0: advance_turn()
	else: refresh_combat()

func footprint_cells(idx: int,p: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var n: int = int(units[idx].get("footprint",1))
	for y in range(n):
		for x in range(n): cells.append(p+Vector2i(x,y))
	return cells

func footprint_clear(idx: int,p: Vector2i,through_allies: bool) -> bool:
	if not SiegeHeight.placement(self,idx,p):return false
	for c in footprint_cells(idx,p):
		if Wild.active(units[idx]):
			if not Rect2i(Vector2i.ZERO,map_size).has_point(c) or not Wild.terrain_ok(self,Wild.body(units[idx]),c,units[idx].flying):return false
		elif c.x < 0 or c.y < 0 or c.x >= map_size.x or c.y >= map_size.y or (terrain.has(c) and terrain.get(c,"") != "rubble" and not units[idx].get("flying",false)): return false
		for j in range(units.size()):
			if j == idx or units[j].has("swallowed_by") or not present(j) or not footprint_cells(j,units[j].pos).has(c): continue
			if through_allies and SpeciesCore.pass_through(units[idx],units[j]):continue
			return false
	return true

func unit_distance(a: int,b: int,pa: Vector2i,pb: Vector2i) -> int:
	var sa: int = units[a].get("footprint",1)-1
	var sb: int = units[b].get("footprint",1)-1
	var dx: int = maxi(pa.x-pb.x-sb,pb.x-pa.x-sa)
	var dy: int = maxi(pa.y-pb.y-sb,pb.y-pa.y-sa)
	return maxi(maxi(0,maxi(dx,dy))*5,absi(SiegeHeight.height(self,pa)-SiegeHeight.height(self,pb)))

func place_monsters():
	var occupied: Dictionary = {}
	for i in range(heroes.size()): occupied[units[i].pos] = true
	var unplaced: Array[int] = []
	for i in range(heroes.size(),units.size()):
		var found: bool = false
		for x in range(map_size.x-2,0,-1):
			if found: break
			for y in range(1,map_size.y-1):
				var p: Vector2i = Vector2i(x,y)
				var ok: bool = true
				for c in footprint_cells(i,p):
					if c.x >= map_size.x-1 or c.y >= map_size.y-1 or occupied.has(c): ok = false
					if terrain.get(c,"") == "river": ok = false
				if not ok: continue
				units[i].pos = p
				for c in footprint_cells(i,p):
					terrain.erase(c)
					occupied[c] = true
				found = true
				break

		if not found: unplaced.append(i)
	for k in range(unplaced.size()-1,-1,-1):
		push_warning("No legal spawn for "+str(units[unplaced[k]].name))
		units.remove_at(unplaced[k])

# name, level, range, resolution, dice, sides, description, upcast
const WIZARD_SPELLS = [
	["Chromatic Orb", 1, 90, "attack", 3, 8, "Adapted • attack • 3d8 • attack roll • immediate damage only", "+1 die per slot"],
	["Ice Knife", 1, 60, "attack", 1, 10, "Adapted • attack • 1d10 • attack roll • immediate damage only", "+1 die per slot"],
	["Witch Bolt", 1, 60, "attack", 2, 12, "Adapted • attack • 2d12 • attack roll • immediate damage only", "+1 die per slot"],
	["Acid Arrow", 2, 90, "attack", 4, 4, "Adapted • attack • 4d4 • attack roll • immediate damage only", "+1 die per slot"],
	["Fireball", 3, 150, "sphere", 8, 6, "Adapted • sphere • 8d6 • save for half • immediate damage only", "+1 die per slot"],
	["Lightning Bolt", 3, 100, "line", 8, 6, "Adapted • line • 8d6 • save for half • immediate damage only", "+1 die per slot"],
	["Vampiric Touch", 3, 5, "attack", 3, 6, "Adapted • attack • 3d6 • attack roll • immediate damage only • drain half", "+1 die per slot"],
	["Blight", 4, 30, "single", 8, 8, "Adapted • single • 8d8 • save for half • immediate damage only", "+1 die per slot"],
	["Ice Storm", 4, 300, "sphere", 6, 8, "Adapted • sphere • 6d8 • save for half • immediate damage only", "+1 die per slot"],
	["Phantasmal Killer", 4, 120, "single", 4, 10, "Adapted • single • 4d10 • save for half • immediate damage only", "+1 die per slot"],
	["Cone of Cold", 5, 60, "cone", 8, 8, "Adapted • cone • 8d8 • save for half • immediate damage only", "+1 die per slot"],
	["Cloudkill", 5, 120, "sphere", 5, 8, "Adapted • sphere • 5d8 • save for half • immediate damage only", "+1 die per slot"],
	["Chain Lightning", 6, 150, "chain", 10, 8, "Adapted • chain • 10d8 • save for half • immediate damage only", "+1 die per slot"],
	["Disintegrate", 6, 60, "single", 10, 6, "Adapted • single • 10d6 + 40 • save for half • immediate damage only", "+1 die per slot"],
	["Circle of Death", 6, 150, "sphere", 8, 6, "Adapted • sphere • 8d6 • save for half • immediate damage only", "+1 die per slot"],

	["Fire Bolt",0,120,"attack",1,10,"Ranged spell attack; 1d10 (1–10) fire damage. Potent Cantrip: half on miss.","Cantrip scales at character level 5."],
	["Ray of Frost",0,60,"attack",1,8,"1d8 (1–8) cold damage; on hit, Speed reduced by 10 ft until your next turn.","Cantrip scales at character level 5."],
	["Shocking Grasp",0,5,"attack",1,8,"Melee spell attack; 1d8 (1–8) lightning damage; target cannot make opportunity attacks until its next turn.","Cantrip scales at character level 5."],
	["Magic Missile",1,120,"missile",3,4,"Three force darts, 1d4+1 (2–5) each; total 6–15; all assigned to one target in this prototype.","One extra dart, 1d4+1 (2–5), per slot level."],
	["Burning Hands",1,15,"cone",3,6,"15-ft cone; 3d6 (3–18) fire damage; Dexterity save for half.","+1d6 (1–6) per slot level."],
	["Thunderwave",1,0,"cube",2,8,"15-ft cube originating from caster; 2d8 (2–16) thunder damage; Constitution save for half; failed save pushes 10 ft.","+1d8 (1–8) per slot level."],
	["Mage Armor",1,5,"armor",0,1,"Unarmored willing target: base AC 13 + Dexterity for 8 hours.","No additional effect."],
	["Scorching Ray",2,120,"rays",2,6,"Three ranged spell attacks; 2d6 (2–12) fire each; total 6–36. One target in this prototype.","One extra ray, 2d6 (2–12), per slot level."],
	["Shatter",2,60,"sphere",3,8,"10-ft-radius sphere; 3d8 (3–24) thunder damage; Constitution save for half.","+1d8 (1–8) per slot level."]
]
func wizard_data() -> Array:
	for data in WIZARD_SPELLS:
		if data[0] == spell_choice: return data
	return []

func fill_wizard_reference(parent: VBoxContainer):
	label(parent,"SPELL REFERENCE",22,Color("#e7c783"))
	for data in WIZARD_SPELLS:
		if int(data[1]) > Progress.tier(hero_level(sheet_index)): continue
		label(parent,str(data[0])+" — "+str(data[6]),15)

func choose_wizard_spell():
	open_wizard_spellbook(true)

func wizard_valid(p: Vector2i) -> bool:
	var data: Array = wizard_data()
	if data.is_empty() or p.x < 0 or p.y < 0 or p.x >= map_size.x or p.y >= map_size.y: return false
	var u: Dictionary = units[caster_index()]
	var idx: int = occupant(p)
	var mode: String = data[3]
	if mode == "cube": return p == u.pos
	if mode == "cone": return distance_ft(u.pos,p) == 5 and visible_between(u.pos,p)
	if mode=="line":return p!=u.pos and distance_ft(u.pos,p)<=int(data[2]) and visible_between(u.pos,p)
	if mode == "sphere": return distance_ft(u.pos,p) <= int(data[2]) and visible_between(u.pos,p)
	if Destructibles.is_destructible(self,p) and visible_between(u.pos,p) and distance_ft(u.pos,p) <= int(data[2]): return true
	if idx < 0 or not present(idx) or not visible_between(u.pos,p): return false
	if data[0] == "Shocking Grasp" and not melee_allowed(1,idx): return false
	if mode == "armor": return units[idx].hero and units[idx].equipment.Armor == "" and distance_ft(u.pos,p) <= 5
	return units[idx].hero == false and units[idx].hp > 0 and not units[idx].hidden and distance_ft(u.pos,p) <= int(data[2])

func wizard_area(p: Vector2i,mode: String) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var origin: Vector2i = units[caster_index()].pos
	if mode=="single":cells.append(p)
	elif mode=="chain":
		cells.append(p)
		for u in units:
			if cells.size()<4 and not u.hero and u.hp>0 and distance_ft(u.pos,p)<=30 and not footprint_cells(units.find(u),u.pos).has(p):cells.append(u.pos)
	elif mode=="line":
		var ray:=Vector2(p-origin).normalized()
		for n in range(1,21):
			var at:=origin+Vector2i((ray*n).round())
			if terrain.get(at)=="wall":break
			cells.append(at)
	elif mode == "sphere":
		var rad:=2 if spell_choice=="Shatter" else (12 if spell_choice=="Circle of Death" else 4)
		for y in range(-rad,rad+1):
			for x in range(-rad,rad+1):
				if Vector2(x,y).length() <= rad: cells.append(p+Vector2i(x,y))
	elif mode == "cube":
		for y in range(-1,2):
			for x in range(-1,2): cells.append(origin+Vector2i(x,y))
	elif mode == "cone":
		var direction: Vector2 = Vector2(p-origin).normalized()
		var length:=12 if spell_choice=="Cone of Cold" else 3
		for y in range(-length,length+1):
			for x in range(-length,length+1):
				var v := Vector2(x,y)
				if v.length() > 0 and v.normalized().dot(direction) >= .707 and maxi(absi(x),absi(y)) <= length: cells.append(origin+Vector2i(x,y))
	return cells

func wizard_damage(target: int,amount: int,critical: bool,epoch: int,quick: bool = false,source:String="spell",owner:int=-1,radiant_hit=null,necrotic_drain:int=-1):
	if amount <= 0 or not present(target): return
	var t: Dictionary = units[target]
	var previous: int = t.hp
	amount+=NewPaths.spell_damage(self,order[turn] if owner<0 else owner,target,source)
	amount=Kit.absorb(self,t,amount)
	t.hp = maxi(0,t.hp-amount)
	if necrotic_drain>=0:Bestiary.drain(self,target,necrotic_drain,source)
	if radiant_hit==null:radiant_hit=Magic.ALL.get(source,{}).get("el","")=="radiant"
	await Impact.after(self,target,previous,amount,critical,radiant_hit,epoch)
	if epoch!=generation:return
	var responsible=units[order[turn] if owner<0 else owner]
	Records.damage(responsible,t,previous)
	if previous>t.hp:Reports.target(responsible,t,source)
	combat_note("%s takes %d %s damage • HP %d/%d."%[t.name,amount,source,t.hp,t.max_hp], "damage")
	arena.fx = {"pos":t.pos,"phase":"damage","text":"−%d"%amount,"speed":Catalogue.rate(self),"started":Time.get_ticks_msec(),"fallen":target if t.hp == 0 else -1}
	await get_tree().create_timer((.16 if quick else .55)/Catalogue.rate(self)).timeout
	if epoch != generation: return
	await damage_aftermath(target,previous,amount,critical,epoch,order[turn] if owner<0 else owner)

func wizard_cast(p: Vector2i,confirmed=false):
	var layer=Aoe.scope(self)
	await _wizard_cast(p,confirmed)
	Aoe.close(layer)

func _wizard_cast(p: Vector2i,confirmed=false):
	if busy or finished or modal_pending or not wizard_valid(p): return
	var data: Array = wizard_data()
	var u: Dictionary = units[caster_index()]
	if Focus.normal(u)<=0: return
	var level: int = slot_level
	if not Camp.ready(u,spell_choice) or level<int(data[1]) or level>Progress.tier(u.level):return
	if level > 0 and (slot_cast_this_turn or u.wizard_slots[level-1] <= 0): return
	if not confirmed and Stealth.spell_warning(u,spell_choice)!="":
		confirm_combat("Leave hiding?",Stealth.spell_warning(u,spell_choice),wizard_cast.bind(p,true))
		return
	Stealth.cast(self,u,spell_choice)
	Records.cast(u,level)
	u.actions_left -= 1
	if level > 0:
		u.wizard_slots[level-1] -= 1
		slot_cast_this_turn = true
	var mode: String = data[3]
	var name_text: String = data[0]
	var target: int = occupant(p)
	var cells: Array[Vector2i] = wizard_area(p,mode)
	spell_choice = ""
	busy = true
	var epoch: int = generation
	refresh_combat()
	combat_note("%s casts %s (%s)."%[u.name,name_text,"cantrip" if level == 0 else "level %d"%level], "status")
	await flash(u.pos,"ability",name_text.to_upper(),epoch,.6)
	if epoch != generation: return
	if mode == "armor":
		await spell_effect(name_text,u.pos,p,[],epoch)
		if epoch != generation: return
		Durations.apply(self,units[target],"Mage Armor",target)
		await flash(units[target].pos,"ability","MAGE ARMOR",epoch,.5)
	elif mode == "missile":
		var blocked=await Triggers.missiles(self,caster_index(),target,2+level,epoch)
		if epoch!=generation:return
		for j in range(0 if blocked else 2+level):
			if units[target].hp <= 0: break
			await spell_effect(name_text,u.pos,units[target].pos,[],epoch)
			if epoch != generation: return
			var d: int = rng.randi_range(1,4)
			await Damage.play(self,epoch,"Magic Missile  %d/%d"%[j+1,2+level],units[target].pos,[[4,d]],d+1,false,{"quick":true})
			if epoch!=generation:return
			await wizard_damage(target,element_damage(units[target],"force",d+1),false,epoch,true)
			if epoch != generation: return
	elif mode in ["attack","rays"]:
		for j in range(1+level if mode == "rays" else 1):
			if units[target].hp <= 0: break
			var t: Dictionary = units[target]
			var reasons: Dictionary = attack_roll_reasons(caster_index(),target,name_text != "Shocking Grasp",int(data[2]),false)
			var adv: bool = not reasons.adv.is_empty()
			var dis: bool = not reasons.dis.is_empty()
			log_roll_reasons(reasons)
			Effects.clear_penalty(u,"sap")
			u.vex.erase(target)
			Stealth.reveal_attack(self,u,name_text)
			var r1: int = rng.randi_range(1,20)
			var r2: int = rng.randi_range(1,20) if adv != dis else r1
			var die: int = maxi(r1,r2) if adv and not dis else (mini(r1,r2) if dis and not adv else r1)
			var dc: int = effective_ac(t,cover_between(u.pos,t.pos))
			var hit: bool = die == 20 or (die != 1 and die+wizard_bonus() >= dc)
			if hit and die!=20:
				if await Triggers.shield(self,caster_index(),target,name_text,die+wizard_bonus(),dc,epoch):
					dc+=5
					hit=false
				if epoch!=generation:return
			Records.attack(u,hit,die==20,die)
			var report="%s → %s • %s attack: d20 [%d,%d] %+d = %d vs AC %d — %s"%[u.name,t.name,name_text,r1,r2,wizard_bonus(),die+wizard_bonus(),dc,"HIT" if hit else "MISS"]
			await spell_effect(name_text,u.pos,t.pos,[],epoch,hit)
			if epoch != generation: return
			await wizard_attack_animation(t.pos,r1,r2,die,dc,adv,dis,hit,epoch,name_text,wizard_bonus(),false,name_text!="Shocking Grasp",report)
			if epoch != generation: return
			var damage: int = 0
			var damage_dice: Array[String] = []
			for d in range(int(data[4])*(Progress.pb(hero_level(caster_index()))-1 if level==0 else 1)*(2 if die == 20 else 1)):
				var value: int = rng.randi_range(1,int(data[5]))
				damage_dice.append(str(value))
				damage += value
			if hit or (level==0 and hero_level(caster_index())>=3):
				await Damage.play(self,epoch,name_text,t.pos,Damage.same(int(data[5]),damage_dice),damage,die==20,{"quick":mode=="rays"})
				if epoch!=generation:return
			if not hit and level == 0 and hero_level(caster_index()) >= 3:
				damage=adjust(t,"Potent Cantrip",damage,floori(damage/2.0))
				await flash(u.pos,"ability","POTENT CANTRIP",epoch,.5)
			elif not hit: damage = 0
			if name_text=="Vampiric Touch":
				var before=u.hp
				u.hp=adjust(u,"Vampiric Touch • HP",u.hp,mini(u.max_hp,u.hp+floori(damage/2.0)))
				Records.heal(u,u,u.hp-before)
			if epoch != generation: return
			if hit and Destructibles.is_destructible(self,p):
				Destructibles.damage(self,p,element_damage(t,Magic.ALL.get(name_text,{}).get("el",""),damage),Magic.ALL.get(name_text,{}).get("el",""))
				return
			damage=element_damage(t,Magic.ALL.get(name_text,{}).get("el",""),damage)
			await wizard_damage(target,damage,die == 20,epoch,false,name_text)
			if epoch != generation: return
			if hit and name_text == "Ray of Frost":Effects.apply_penalty(t,"slow",name_text)
			if hit and name_text == "Shocking Grasp": t.reaction = false
	else:
		await spell_effect(name_text,u.pos,p,cells,epoch)
		if epoch != generation: return
		var damage: int = 0
		var damage_dice: Array[String] = []
		if name_text=="Disintegrate":damage=40
		for d in range(int(data[4])+level-int(data[1])):
			var value: int = rng.randi_range(1,int(data[5]))
			damage_dice.append(str(value))
			damage += value
		await Damage.play(self,epoch,name_text,p,Damage.same(int(data[5]),damage_dice),damage,false,{"shared":true})
		if epoch!=generation:return
		for i in range(units.size()):
			if i == caster_index() or not present(i) or not footprint_cells(i,units[i].pos).any(func(c): return cells.has(c) and visible_between(p,c)): continue
			var stat: int = 1 if name_text in ["Fireball","Lightning Bolt","Disintegrate","Chain Lightning","Ice Storm","Burning Hands"] else (4 if name_text=="Phantasmal Killer" else 2)
			var bonus: int = saving_bonus(i,stat)+SiegeHeight.save_cover(self,u.pos if mode in ["line","cone","cube"] else p,i,stat)
			var trace={"who":i,"area":true}
			var die: int = Focus.save_die(self,i,stat,false,trace)

			await check_animation(units[i].pos,die+bonus,8+wizard_bonus(),bonus,epoch,name_text+" • "+Aoe.STATS[stat]+" save",{},trace)
			if epoch != generation: return
			var dealt: int = damage
			var passed=die>0 and die+bonus>=8+wizard_bonus()
			if stat==1 and class_index(i)==3 and hero_level(i)>=7:dealt=adjust(units[i],"Evasion",damage,0 if passed else floori(damage/2.0))
			elif passed:dealt=adjust(units[i],"Successful save",damage,floori(damage/2.0))
			if hero_level(caster_index())>=10 and dealt>0:dealt=adjust(u,"Empowered Evocation",dealt,dealt+maxi(0,mod(u.stats[3])))
			dealt=element_damage(units[i],Magic.ALL.get(name_text,{}).get("el",""),dealt)
			await wizard_damage(i,dealt,false,epoch,false,name_text)
			for cell in cells:
				if Destructibles.is_destructible(self,cell):
					Destructibles.damage(self,cell,element_damage(units[i],Magic.ALL.get(name_text,{}).get("el",""),dealt),Magic.ALL.get(name_text,{}).get("el",""))
			if epoch != generation: return
			if mode == "cube" and die+bonus < 8+wizard_bonus() and units[i].hp > 0:
				var delta: Vector2i = units[i].pos-u.pos
				var direction: Vector2i = Vector2i(signi(delta.x),signi(delta.y))
				for step in range(2):
					var dest: Vector2i = units[i].pos+direction
					if footprint_clear(i,dest,false) and SiegeHeight.step(self,i,units[i].pos,dest): units[i].pos = dest
					else: break
	if epoch != generation: return
	arena.fx.clear()
	busy = false
	check_end()
	refresh_combat()

func wizard_preview(p: Vector2i) -> Array[Vector2i]:
	if Spirit.aiming(self):return [p]
	if spell_payment in ["breath","step"]:return Heritage.preview(self,p)
	if spell_payment=="wild":return Feral.Zones.preview(self,p,spell_choice)
	if spell_payment=="index" and Magic.ALL.has(spell_choice):return Magic.preview(self,p)
	if order.is_empty() or class_index(order[turn]) != 1: return []
	var data: Array = wizard_data()
	if data.is_empty(): return []
	return wizard_area(p,str(data[3]))

func wizard_attack_animation(pos: Vector2i,r1: int,r2: int,die: int,dc: int,adv: bool,dis: bool,hit: bool,epoch: int,name_text: String,bonus:int,critical_hit:bool,ranged:bool,report="",intercepted=false):
	var mode=int(adv)-int(dis)
	critical_hit=hit and (critical_hit or die==20)
	var verdict="IMAGE SHATTERED" if intercepted else ("CRITICAL HIT!" if critical_hit else "HIT!" if hit else "MISS")
	var cue="" if ranged else ("critical" if critical_hit else "hit" if hit else "miss")
	var data=Dice.build(r1,r2,mode,bonus,dc,name_text,verdict,hit,"AC",critical_hit)
	await Dice.play(self,epoch,data,pos,report,cue)

func spell_effect(spell: String, source: Vector2i, target: Vector2i, cells: Array, epoch: int, hit: bool = true, area_options:Dictionary={}):
	if epoch != generation: return
	var key: String = spell.to_lower().replace(" ","_").replace("’", "").replace("'", "")
	var duration: float = .18 if spell == "Magic Missile" else (.48 if spell in ["Scorching Ray","Fire Bolt","Ray of Frost","Shocking Grasp"] else .72)
	if spell=="Fireball":duration=MonsterFX.FIRE_TOTAL
	if spell=="Ice Storm":duration=preload("res://ice_storm.gd").DURATION
	play_sound(key if SOUNDS.has(key) else "spell")
	arena.begin_flight({"phase":"spell_fx","pos":target,"from":source,"spell":spell,"cells":cells,"hit":hit,"duration":duration,"speed":Catalogue.rate(self),"started":Time.get_ticks_msec()})
	await get_tree().create_timer((duration)/Catalogue.rate(self)).timeout
	if epoch!=generation:return
	arena.finish_flight()
	if hit and spell!="Ice Knife" and Aoe.is_area(self,spell) and (cells.size()>1 or area_options):
		await Aoe.show(self,spell,cells,epoch,"",area_options)

func lucky_d20(idx: int) -> int:
	var tides=units[idx].get("tides",false)
	if tides:Paths.consume(self,units[idx])
	var die: int = rng.randi_range(1,20)
	if tides:die=adjust(units[idx],"Tides of Chaos • advantage",die,maxi(die,rng.randi_range(1,20)))
	if units[idx].hero and not Wild.active(units[idx]) and SpeciesCore.lucky(units[idx]) and die == 1:
		die = rng.randi_range(1,20)
		combat_note("Halfling Luck: reroll natural 1 -> %d."%die)
	return SpeciesCore.inspiration_die(self,units[idx],die)

func ally_near_target(actor: int,target: int) -> bool:
	for j in range(units.size()):
		if j != actor and present(j) and not units[j].get("incapacitated",false) and not units[j].has("swallowed_by") and units[j].hero == units[actor].hero and units[j].hp > 0 and melee_allowed(j,target) and unit_distance(j,target,units[j].pos,units[target].pos) <= 5: return true
	return false

func rogue_action(action: String):
	var idx: int = order[turn]
	if busy or finished or modal_pending or units[idx].bonus_spent:return
	if action=="Hide":
		if not Stealth.bonus_hide(self,idx):return
	elif class_index(idx)!=3 or hero_level(idx)<(3 if action=="Fast Hands" else 2):return
	if action == "Hide" and not can_hide(idx): return
	var u: Dictionary = units[idx]
	u.bonus_spent = true
	busy = true
	var epoch: int = generation
	combat_note(u.name+" uses "+("Fast Hands" if action == "Fast Hands" else "Cunning Action: "+action), "status")
	refresh_combat()
	if action=="Dash":arena.track_actor(idx)
	await flash(u.pos,"ability",("FAST HANDS" if action == "Fast Hands" else "CUNNING ACTION: "+action.to_upper()),epoch,0.55)
	if epoch != generation: return
	match action:
		"Dash": u.remaining += effective_speed(idx)
		"Disengage": u.disengaged = true
		"Hide": await attempt_hide(idx)
		"Fast Hands": u.other_spent = false
	if epoch != generation: return
	busy = false
	refresh_combat()

func dragon_breath(idx: int,epoch: int,aim: int = -1) -> bool:
	var layer=Aoe.scope(self)
	var value=await _dragon_breath(idx,epoch,aim)
	Aoe.close(layer)
	return value

func _dragon_breath(idx: int,epoch: int,aim: int = -1) -> bool:
	var u: Dictionary = units[idx]
	var best_cells: Array = []
	var best_targets: Array[int] = []
	var origin: Vector2 = Vector2(u.pos)+Vector2.ONE*float(u.footprint)*0.5
	for j in range(heroes.size()):
		if units[j].hp <= 0 or Stealth.unseen(self,j,idx) or (aim>=0 and aim!=j): continue
		var direction: Vector2 = (Vector2(units[j].pos)+Vector2.ONE*0.5-origin).normalized()
		var cells: Array[Vector2i] = []
		var radius: int = ceili(float(u.breath_range)/5.0)+int(u.footprint)
		for y in range(maxi(0,u.pos.y-radius),mini(map_size.y,u.pos.y+radius+1)):
			for x in range(maxi(0,u.pos.x-radius),mini(map_size.x,u.pos.x+radius+1)):
				var c := Vector2i(x,y)
				if footprint_cells(idx,u.pos).has(c): continue
				var delta: Vector2 = Vector2(c)+Vector2.ONE*0.5-origin
				var forward: float = delta.dot(direction)
				if forward > 0 and forward <= float(u.breath_range)/5.0+float(u.footprint)*0.5 and absf(delta.cross(direction)) <= (0.5 if u.get("breath_line",false) else forward*0.5) and visible_between(u.pos,c): cells.append(c)
		var targets: Array[int] = []
		for k in range(units.size()):
			if k != idx and present(k) and footprint_cells(k,units[k].pos).any(func(c): return cells.has(c)): targets.append(k)
		var heroes_hit: int = 0
		for k in targets:
			if units[k].hero and units[k].hp > 0: heroes_hit += 1
		var best_hits: int = 0
		for k in best_targets:
			if units[k].hero and units[k].hp > 0: best_hits += 1
		if targets.any(func(k): return not units[k].hero and units[k].hp>0): continue
		if heroes_hit > best_hits:
			best_cells = cells
			best_targets = targets
	if best_targets.is_empty(): return false
	Stealth.reveal(self,u,"loud breath • "+u.breath_name)
	u.breath_ready = false
	u.actions_left = 0
	combat_note(u.name+" uses "+u.breath_name+".", "status")
	await announce(idx,u.breath_name,epoch,"%d targets • DC %d"%[best_targets.size(),u.breath_dc])
	if epoch != generation: return true
	var breath=attack_profile(idx,u.breath_name,"breath")
	await MonsterFX.run(self,breath,idx,best_targets[0],epoch,true,best_targets,best_cells)
	if epoch != generation: return true
	var damage: int = 0
	var rolls: Array[String] = []
	for k in range(int(u.breath_dice)):
		var d: int = rng.randi_range(1,u.breath_sides)
		damage += d
		rolls.append(str(d))
	await Damage.play(self,epoch,u.breath_name,units[best_targets[0]].pos,Damage.same(u.breath_sides,rolls),damage,false,{"shared":true})
	if epoch!=generation:return true
	for k in best_targets:
		if units[k].get("breath_name","") == u.breath_name: continue
		var bonus: int = saving_bonus(k,u.breath_stat)+SiegeHeight.save_cover(self,u.pos,k,u.breath_stat)
		var trace={"who":k,"area":true}
		var die: int = Focus.save_die(self,k,u.breath_stat,false,trace)
		var title=u.breath_name+" • "+["STR","DEX","CON","INT","WIS","CHA"][u.breath_stat]+" save"
		await check_animation(units[k].pos,die+bonus,u.breath_dc,bonus,epoch,title,Effects.damage_result(die>0 and die+bonus>=u.breath_dc),trace)
		if epoch != generation: return true
		var amount: int = adjust(units[k],"Breath save",damage,floori(damage/2.0)) if die>0 and die+bonus >= u.breath_dc else damage
		amount=element_damage(units[k],breath.element,amount)
		await wizard_damage(k,amount,false,epoch,false,u.breath_name,idx,breath.element=="radiant")
		if epoch != generation: return true
	return true

func feature_summary(u: Dictionary) -> String:
	if NewPaths.path(u) in NewPaths.HELP:return NewPaths.path(u)+"   •   "+NewPaths.HELP[NewPaths.path(u)]
	if Paths.path(u) in Paths.HELP:return Paths.path(u)+"   •   "+Paths.HELP[Paths.path(u)]
	var level_num:int=u.level
	var text:=base_summary(u)+"  •  Proficiency +%d"%Progress.pb(level_num)
	match str(u["class"]):
		"Fighter":
			if level_num>=5:text+="  •  %d attacks per Attack action"%(3 if level_num>=11 else 2)
			if level_num>=10 and u.get("subclass","")=="Battle Master":text+="  •  d10 superiority dice"
		"Rogue":
			if level_num>=5:text+="  •  Automatic Uncanny Dodge"
			if level_num>=7:text+="  •  Evasion against wizard effects"
		"Wizard":
			text+="  •  Spell tier %d"%Progress.tier(level_num)
			if level_num>=10:text+="  •  Empowered area damage"
		"Ranger":
			if level_num>=3:text+="  •  Colossus Slayer"
			if level_num>=5:text+="  •  Extra Attack"
	if Wild.druid(u):return Grove.brief(self,u)
	if level_num>=3:text+="  •  "+Kit.NOTES[Kit.index(u)] if u.get("subclass","")!="Battle Master" else ""
	return text
func base_summary(u: Dictionary) -> String:
	var lv: int = int(u.level)
	match str(u["class"]):
		"Fighter": return "Defense; Second Wind; Weapon Mastery" + ("; Action Surge" if lv >= 2 else "") + ("; "+str(u.get("subclass","Champion")) if lv >= 3 else "")
		"Wizard": return "Spellcasting; Ritual Adept; Arcane Recovery at short rest" + ("; Scholar" if lv >= 2 else "") + ("; Evoker: Potent Cantrip" if lv >= 3 else "")
		"Ranger": return "Spellcasting; Favored Enemy; Weapon Mastery" + ("; "+("Defense" if u.get("style","")=="Defense" else "Archery") if lv >= 2 else "") + ("; Hunter (partial)" if lv >= 3 else "")
		"Rogue": return "Expertise; Sneak Attack %dd6; Weapon Mastery"%ceili(lv/2.0) + ("; Cunning Action" if lv >= 2 else "") + ("; "+Paths.HELP.get(Paths.path(u),Paths.path(u)) if lv >= 3 else "")
		_:return Kit.STYLE[Kit.index(u)]+(" • "+str(u.get("subclass","")) if lv>=3 else "")

# Adventure runtime: one checkpoint, stored together with guild records.
var campaign: Dictionary = {}
var adventure_battle := false
var in_exploration := false
var module_encounter := ""
var exploration_message := ""
const SALE_VALUES = {"Wolf pelt":2,"Owlbear feather":5,"Rat tail":0.1,"Centipede chitin":0.5,"Spider silk":2,"Inferno silk":5,"Silver tableware":50,"Potion of Healing":50,"Potion of Invisibility":150,"Potion of Vitality":200,"Recovered spellbook":50,"Dagger":2,"Shortsword":10,"Longsword":15,"Shield":10,"Leather armor":10,"Studded leather":45,"Chain mail":75,"Shortbow":25,"Longbow":50,"Torch":0.01,"Explorer pack":10,"Ration":0.5}
const SHOP_STOCK = {"Explorer pack":10,"Quarterstaff":0.2,"Club":0.1,"Potion of Healing":50,"Torch":1,"Ration":1,"Dagger":2,"Shield":10,"Leather armor":10,"Studded leather":45,"Chain Shirt":50,"Shortsword":10,"Shortbow":25,"Longbow":50}
const Hall=preload("res://hall.gd")
func choose_adventure():
	Hall.board(self)
func continue_adventure():
	if Delve.closed(self):
		Delve.finish(self,campaign.delve.get("status","")=="won",campaign.delve.get("reason","Expedition ended."))
		Delve.hall(self)
		return
	if not has_journey:return
	if campaign.is_empty():
		show_party()
		return
	for id in campaign.party:
		if guild_find(int(id)).is_empty():
			var d:=AcceptDialog.new()
			d.dialog_text="This save is missing a party member. Restore a backup or start a new journey."
			add_child(d)
			d.confirmed.connect(d.queue_free)
			d.canceled.connect(d.queue_free)
			d.popup_centered()
			return
	exploration_message=campaign.get("message","")
	if Routes.active(self) and not campaign.has("inside"):
		var old_view=campaign.get("view",{})
		var prior=old_view.get("key","")
		if old_view.get("type","")=="event":
			for e in current_node().events:
				if e.key==prior:prior=e.room
		if Routes.graph(self,campaign.location).has(prior):campaign.inside={"area":campaign.location,"room":prior}
	if campaign.has("camp_watch"):Camp.Night.install(self)
	if campaign.has("battle") and restore_turn():return
	if Delve.active(self) and campaign.delve.get("engaged","")!="":
		Delve.begin_battle(self,campaign.delve.engaged)
		return
	var view:Dictionary=campaign.get("view",{})
	campaign.erase("view")
	# Auto-opening a scene here would overwrite a saved reply and its actor.
	show_data_exploration_map_only=campaign.has("dialogue_session") or view.get("type","")=="camp"
	show_exploration()
	show_data_exploration_map_only=false
	if DM.locked(self) or campaign.has("room_arrival"):return
	if campaign.get("module","")=="stormking" and (campaign.has("north_cinema") or campaign.has("north_roll") or campaign.has("north_entry")):return
	if preload("res://conversation.gd").resume(self):return
	if campaign.has("last_exchange"):
		DM.Talk.outcome(self)
		return
	if view.get("location")!=campaign.location:return
	match view.get("type",""):
		"talk":Scenes.Story.question(self,view.key,Scenes.Story.point_for(self,view.key))
		"town_room","star","room","people":Scenes.reopen_place(self,view)
		"eva":Raven.reading(self)
		"festival":
			for e in current_node().events:
				if e.key=="festival":DM.Talk.festival(self,e,int(view.key))
		"reply":
			var bits=view.key.split("|")
			DM.reply(self,bits[0],int(bits[1]))
		"merchant":DM.bildrath(self)
		"visit":DM.visit(self,view.key)
		"hatch","below":
			for e in current_node().events:
				if e.key=="doru" and not flag("doru"):
					if view.type=="below":DM.below(self,e)
					else:DM.hatch(self,e)
		"event":
			for e in current_node().get("events",[]):
				if e.key==view.key and not flag(e.key):Raven.scene(self,e)
		"point":
			for point in active_module().points.get(campaign.location,[]):
				if point[0]==view.key:Scenes.interact(self,point)
		"camp":
			campaign.free_bed=view.get("free",false)
			Camp.show(self,false,-1,view.get("draft",{}))
	checkpoint()

# Keep map coordinates and numeric keys intact. Only encode data, never nodes or scripts.
const BATTLE_FIELDS=["units","heroes","order","turn","round_no","turn_stamp","selected","terrain","ground_items","map_size","map_title","seed_value","module_encounter","encounter_parley_offered","encounter_parley_accepted","vines","fog","concentration","concentration_owner","concentration_round","mark_target","mark_charges","slot_cast_this_turn","log_history"]
var save_turn_button:Button
func can_suspend()->bool:
	return adventure_battle and not finished and not busy and not auto_combat and not modal_pending and not order.is_empty() and units[order[turn]].hero and not units[order[turn]].has("guest_key") and units[order[turn]].hp>0

func store_turn(epoch:int):
	if epoch!=generation or not can_suspend():return
	var state:={"opening":opening,"landscape":landscape,"random":rng.state,"enemies":roster,"marks":objectives.marks,"progress":objectives.progress,"offered":objectives.offered,"outcome":objectives.outcome}
	for field in BATTLE_FIELDS:state[field]=get(field)
	var encoded:=Marshalls.raw_to_base64(var_to_bytes(state))
	if campaign.get("battle","")!=encoded:
		campaign.battle=encoded
		if not save_guild():campaign.erase("battle")

func suspend_turn():
	if not can_suspend():return
	store_turn(generation)
	if campaign.has("battle"):show_start()
	else:write_log(guild_status)

func reload_encounter():
	if Delve.active(self):return
	if finished or not adventure_battle:return
	Journeys.rewind_choice(self,module_encounter)
	continue_adventure()

func restore_turn()->bool:
	var state=bytes_to_var(Marshalls.base64_to_raw(campaign.battle))
	if not state is Dictionary or not BATTLE_FIELDS.all(func(k):return state.has(k)):return false
	for field in BATTLE_FIELDS:set(field,state[field])
	opening=state.get("opening",{})
	wall_points.clear()
	Focus.restore(self)
	for u in units:
		if u.hero and u.has("id"):
			var h=guild_find(u.id)
			if h.has("decisions"):u.decisions=h.decisions.duplicate(true)
	if not DM.locked(self) and module_encounter!="":
		campaign.engaged=[module_encounter,"The confrontation resumes. "+encounter_name(module_encounter)+"."]
	# The first time we open a pre-4.16 battle, preserve its saved party and scene.
	Journeys.capture_before_combat(self,module_encounter)

	landscape=state.get("landscape",{})
	direct_sunlight=bool(encounter_rules().get("direct_sunlight",campaign.get("module","")=="stormking" and landscape.get("kind","") in ["town","farm","forest","wild","river","pass"]))
	roster.assign(state.enemies)
	rng.state=state.random
	in_exploration=false
	adventure_battle=true
	finished=false
	spell_choice=""
	spell_reference_index=-1
	objectives=preload("res://objectives.gd").new()
	objectives.rules=encounter_rules()
	for field in ["marks","progress","offered","outcome"]:objectives.set(field,state[field])
	show_battle()
	log_history=state.log_history
	log_text.text=log_history
	for i in units.size():Carry.fit_battle(self,i)
	refresh_combat()
	arena.call_deferred("focus_cell",units[order[turn]].pos)
	return true

var shutting_down:=false

func save_on_close():
	if not has_journey:return
	# The window can close between check_end and the deferred result dialog.
	if adventure_battle and finished and not units.any(func(u):return u.hero and not u.get("waiting_outside",false) and (u.hp>0 or u.get("pending_arrival",false))):
		if Delve.active(self):Delve.finish(self,false,"Defeated in "+encounter_name(module_encounter))
		else:Journeys.rewind(self,module_encounter)
	elif adventure_battle:store_turn(generation)
	elif in_exploration:
		campaign.view=resume_view
		checkpoint()

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST:exit_game()

func exit_game():
	if shutting_down:return
	shutting_down=true
	save_on_close()
	generation+=1
	process_mode=Node.PROCESS_MODE_DISABLED
	sound.effects=false
	sound.stop_prophecy()
	sound.stop()
	sound.stream=null
	for node in find_children("*","AudioStreamPlayer",true,false):
		node.stop()
		node.stream=null
	# Allow the mixer to release pending playback references before shutdown.
	var deadline:=Time.get_ticks_msec()+200
	while Time.get_ticks_msec()<deadline:await get_tree().process_frame
	get_tree().quit()

func flag(key: String) -> bool:
	return bool(campaign.flags.get(key,false))
func set_flag(key: String):
	var first=not flag(key)
	campaign.flags[key] = true
	if first and campaign.get("module")=="strahd" and key in Raven.Cards.MILESTONES and flag("reading"):
		sound.prophecy()
func note(message: String):
	exploration_message = message
	campaign.journal.append(message)
	Ledger.record(self,message)
func checkpoint():
	Quests.sync(self)
	if not campaign.is_empty():campaign.message=exploration_message
	save_guild()
func go_room(room: String):
	if DM.locked(self):return
	if world_mode() and not Routes.Stairways.allowed(self,campaign.location,room):return
	Journeys.mark(self)
	if room not in active_module().locations or not driver().depart(self,room):return
	if world_mode():Routes.Stairways.land(self,campaign.location,room)
	campaign.location = room
	set_flag("visited/"+room)
	if not campaign.visited.has(room): campaign.visited.append(room)
	exploration_message = ""
	checkpoint()
	show_exploration()
func adventure_members() -> Array:
	var out: Array = []
	for id in campaign.get("party",[]):
		var h := guild_find(int(id))
		if not h.is_empty(): out.append(h)
	return out
func travellers() -> Array:
	var result=adventure_members()
	var npc=Friends.guest(self)
	if npc:result.append(npc)
	return result

func party_conscious() -> bool:
	for h in adventure_members():
		if int(h.hp)>0 and not h.get("dead",false): return true
	return false
const Ledger=preload("res://ledger.gd")
const Quests=preload("res://quest_tracker.gd")
func show_journal():
	Ledger.open(self)
func adventure_header(title_text: String,subtitle: String):
	Quests.present.call_deferred(self)
	var header := book_frame(root,Color("#202b34"))
	Folio.paper(header)
	header.add_theme_constant_override("separation",3)
	header.get_parent().size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	label(header,title_text,28,Color("#e7c783"))
	label(header,subtitle+"  |  PARTY GOLD: %.2f GP"%party_gold,14,Color("#b8c5ca"))

func adventure_scroll(parent: Node) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(sc)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation",8)
	sc.add_child(page)
	return page

func show_exploration():
	if campaign.is_empty():
		show_start()
		return
	campaign.erase("free_bed")
	show_data_exploration()

func adventure_choice(parent: Node,title_text: String,callback: Callable) -> Button:
	var b := button(parent,title_text,callback)
	b.custom_minimum_size.y = 42
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	color_action(b,Color("#394952"))
	return b
func skill_modifier(h: Dictionary,skill: String) -> int:
	var stat: int = {"Athletics":0,"Acrobatics":1,"Sleight of Hand":1,"Stealth":1,"Arcana":3,"History":3,"Investigation":3,"Nature":3,"Religion":3,"Deception":5,"Intimidation":5,"Performance":5,"Persuasion":5}.get(skill,4)
	var trained: bool = str(h.get("skills","")).contains(skill) or Origin.skill(h,skill) or (not Wild.active(h) and skill in ExtendedSpecies.skills(h)) or (not Wild.active(h) and ((SpeciesCore.has(h,"Menacing") and skill=="Intimidation") or (SpeciesCore.has(h,"Keen Senses") and not SpeciesCore.modern(h) and skill=="Perception")))
	var result=Magic.skill(h,skill)+(floori(Progress.pb(h.level)/2.0) if h["class"]=="Bard" and h.level>=2 and not trained else 0)+mod(int(Wild.stat(h,stat)))+Progress.pb(h.level)*(2 if trained and (str(h.get("skills","")).contains(skill+" (Expertise)") or skill in ExtendedSpecies.expertise(h)) else (1 if trained else 0))
	return NewPaths.skill(self,h,skill,Wild.skill(self,h,skill,result))
func restore_resources(h: Dictionary,full: bool):
	if full:
		TempHP.rest(h)
		Bestiary.rest(h)
		Wild.rest(self,h)
	elif Wild.druid(h):h.erase("wild_spent")
	var lv: int = int(h.level)
	var ci: int = CLASSES.find(h["class"])
	h.resources_initialized = true
	if full:
		h.recovered_today=false
		h.smite_used=false
		Paths.reset(h)
		Durations.reset(self,h)
		h.endured=false
		h.cunning_used=false
		h.sp=h.level if ci==10 and h.level>=2 else 0
	if full:
		h.second_wind = 2 if ci==0 else 0
		h.slots = Progress.slots(lv,true)[0] if ci==2 else 0
		h.ranger_slots=Progress.slots(lv,true)
		h.wizard_slots = (Progress.slots(lv) if ci==1 else [0,0]).duplicate()
		h.mark_charges = 2 if ci==2 else 0
	else: h.second_wind = mini(2,int(h.get("second_wind",0))+1) if ci==0 else 0
	h.action_surge = 1 if ci==0 and lv>=2 else 0
	h.superiority = (5 if lv>=7 else 4) if ci==0 and lv>=3 else 0
	Kit.restore(self,h,full)
	NewPaths.rest(self,h,full)
	SpeciesCore.restore(h,full)
	ExtendedSpecies.rest(self,h,full)
	if full:Origin.long_rest(h)
const Shelter=preload("res://shelter.gd")
func rest_safe() -> bool:
	if Shelter.Refuges.pending(self) or not party_conscious():return false
	if Shelter.Refuges.overworld(self):return true
	if Delve.active(self):return Delve.can_rest(self)
	if Shelter.Refuges.corridor(self):return false
	return Shelter.tier(self)>0
func overnight_safe() -> bool:
	if Shelter.Refuges.pending(self) or not party_conscious():return false
	if Delve.active(self):return Delve.can_rest(self,true)
	if Shelter.Refuges.corridor(self):return false
	return Shelter.tier(self)==2 or Camp.Night.exposed(self)
func short_rest():
	if not rest_safe(): return
	Shelter.Refuges.stop_map(self)
	var d := AcceptDialog.new()
	d.title = "SHORT REST • One hour"
	d.ok_button_text = "Spend selected Hit Dice & rest"
	add_child(d)
	var b := book_frame(d,Color("#253b30"))
	label(b,"Choose how many Hit Dice each character spends. Each die adds Constitution modifier; healing cannot exceed maximum HP.",16)
	var selections: Array = []
	for h in travellers():
		var ci: int = CLASSES.find(h["class"])
		var die: int = 8 if h.has("guest_key") else Kit.DIE[ci]
		var row := HBoxContainer.new()
		b.add_child(row)
		var available: int = int(h.get("hit_dice",h.level))
		label(row,"%s • %d/%d HP • %d d%d remaining"%[h.name,h.hp,h.max_hp,available,die],15).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var spin := SpinBox.new()
		spin.min_value = 0
		spin.max_value = 0 if h.get("dead",false) or not ExtendedSpecies.can_heal(h) else available
		spin.step = 1
		if h.has("guest_key"):
			spin.value=mini(available,ceili((h.max_hp-h.hp)/maxf(1,4.5+mod(h.stats[2]))))
			spin.editable=false
			spin.tooltip_text="Your companion chooses their own Hit Dice."
		row.add_child(spin)
		selections.append([h,spin,die,Grove.recovery(self,b,h)])
	d.confirmed.connect(func():
		if not rest_safe():d.queue_free();return
		var lines: Array[String] = []
		for entry in selections:
			var h: Dictionary = entry[0]
			if h.get("dead",false): continue
			var amount: int = int(entry[1].value)
			var heals: Array[String] = []
			for k in range(amount):
				if h.has("guest_key") and h.hp==h.max_hp:
					amount=k
					break
				var roll: int = int(entry[2]) if h.has("potion_vital") else rng.randi_range(1,int(entry[2]))
				var heal: int = maxi(0,roll+mod(int(h.stats[2])))
				h.hp = mini(int(h.max_hp),int(h.hp)+heal)
				heals.append("[%d]%+d"%[roll,mod(int(h.stats[2]))])
			var spores=ExtendedSpecies.rest_healing(self,h,amount>0)
			if spores>0:
				h.hp=mini(h.max_hp,h.hp+spores)
				heals.append("Restful Spores +%d"%spores)
			h.hit_dice = int(h.get("hit_dice",h.level))-amount
			restore_resources(h,false)
			if Wild.druid(h) and h.level>=2:lines.append("%s • Wild Shape %d / %d"%[h.name,h.power,Kit.charges(self,h,h.level)])
			if h["class"]=="Sorcerer" and h.level>=5 and h.sp<h.level and not h.get("recovered_today",false):
				var recovered=mini(h.level-h.sp,floori(h.level/2.0))
				h.sp+=recovered
				h.recovered_today=true
				lines.append(h.name+" • Sorcerous Restoration +%d SP"%recovered)
			var regained=Grove.recover(h,entry[3])
			if regained!="":lines.append(regained)
			if h["class"]=="Wizard" and not h.get("recovered_today",false):
				var budget:=ceili(h.level/2.0)
				var cap:=Progress.slots(h.level)
				for j in range(4,-1,-1):
					while budget>=j+1 and h.wizard_slots[j]<cap[j]:
						h.wizard_slots[j]+=1
						budget-=j+1
						h.recovered_today=true
				if h.get("recovered_today",false):lines.append(h.name+" • Arcane Recovery restored spell slots.")
			lines.append("%s: %s → %d/%d HP."%[h.name,", ".join(heals) if amount>0 else "no dice spent",h.hp,h.max_hp])
		preload("res://dialogue_blackboard.gd").advance(self,60)
		note("Short rest complete.\n"+"\n".join(lines))
		checkpoint()
		show_exploration())
	d.canceled.connect(d.queue_free)
	popup_safe(d, Vector2i(860, 420))
const Records=preload("res://hero_records.gd")
const DM=preload("res://director.gd")
const Camp=preload("res://camp.gd")
func long_rest():
	Camp.show(self)
func manage_adventure_inventory(id: int,from_adventure: bool,reopen_pack:=false,scroll_to:=0,preferred=""):
	var h := guild_find(id)
	if h.has("guest_key"):
		Friends.record(self,h)
		return
	if h.is_empty(): return
	var d := AcceptDialog.new()
	d.title = str(h.name)+" • CHARACTER SHEET"
	add_child(d)
	var outer := VBoxContainer.new()
	outer.custom_minimum_size = Vector2(800,540)
	d.add_child(outer)
	var identity := tokens.header(outer,tokens.portrait(h),80)
	var row_head := identity.get_parent() as HBoxContainer
	if not Wild.active(h):button(row_head,"Change token",tokens.edit.bind(self,h,row_head))
	label(identity,str(h.name),28,Color("#e7c783"))
	label(identity,"%s  •  %s %d   |   HP %d/%d   |   AC %d"%[h.race,h["class"],h.level,h.hp,h.max_hp,Wild.ac(self,h,h.wild_form) if Wild.active(h) else h.ac],17)
	TempHP.badge(self,identity,h,true)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(tabs)
	var record := sheet_page(tabs,"Character")
	var inventory := sheet_page(tabs,"Inventory")
	var skills := sheet_page(tabs,"Skills")
	var features := sheet_page(tabs,"Features")
	Records.page(self,tabs,h)
	if Progress.ready(self,h):
		var up=button(record,"↑  LEVEL UP   •   Review level %d"%(h.level+1),func():
			d.hide()
			d.queue_free()
			Training.open(self,h,from_adventure))
		color_action(up,Color("#187540"))
	label(record,Progress.meter(self,h)+"  •  %d Hit Dice"%int(h.get("hit_dice",h.level)),18,Color("#e7c783"))
	label(record,"Background: "+str(h.get("background","Unknown")),16)
	if h.get("biography","")!="":label(record,h.biography,16)
	var grid := GridContainer.new()
	grid.columns = 3
	record.add_child(grid)
	for i in range(6):
		var tile := book_frame(grid,Color("#283942"))
		label(tile,ABILITY_NAMES[i],15)
		label(tile,"%d (%s)"%[Wild.stat(h,i),signed(mod(int(Wild.stat(h,i))))],23,Color("#e7c783"))
	watch.sheet(self,record,h)
	for skill in ["Acrobatics","Animal Handling","Arcana","Athletics","Deception","History","Insight","Intimidation","Investigation","Medicine","Nature","Perception","Performance","Persuasion","Religion","Sleight of Hand","Stealth","Survival"]:
		label(skills,skill+"  "+signed(skill_modifier(h,skill)),16)
	label(features,feature_summary(h),17)
	if Heritage.drake(self,h):label(features,Heritage.description(self,h),16)
	for entry in h.get("advancements",[]):label(features,entry,15)
	label(features,"Origin feat: "+str(h.get("origin_feat","Not selected")),16)
	label(features,"Tool proficiency: "+str(h.get("tool_proficiency","Not selected")),16)
	SpeciesUI.show(self,features,h)
	Origin.page(self,features,h)
	if from_adventure:ExtendedSpecies.field_build(self,features,h)
	if Magic.caster(self,h):
		var spells=sheet_page(tabs,"Spellcasting")
		Magic.list_spells(self,spells,h)
	Grove.sheet(self,tabs,h)
	Triggers.sheet(self,tabs,h)







	if not from_adventure:
		Hall.character(self,record,h)
		var remove := button(record,"Delete Character",delete_guild_record.bind(d,id))
		remove.disabled = campaign.get("party",[]).has(id)
		remove.tooltip_text = "Characters in a saved campaign cannot be deleted." if remove.disabled else "Permanently remove this character."
	Bag.draw_list(self,inventory,h,d,from_adventure)
	inventory.get_parent().name="Inventory"
	if reopen_pack:
		tabs.current_tab=inventory.get_parent().get_index()
	elif preferred!="" and tabs.has_node(NodePath(preferred)):tabs.current_tab=tabs.get_node(NodePath(preferred)).get_index()
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
	popup_safe(d, Vector2i(1030, 790))
	fit_personal_sheet(d,scroll_to)
func fit_personal_sheet(d:AcceptDialog,scroll_to:int):
	# Header labels know their wrapping width only after the first layout.
	await get_tree().process_frame
	if not is_instance_valid(d) or not d.visible:return
	var bounds=get_viewport_rect().size
	d.size=Vector2i(mini(1030,int(bounds.x*.94)),mini(790,int(bounds.y*.94)))
	d.move_to_center()
	var scroller=d.find_child("Inventory",true,false)
	if scroller:scroller.set_deferred("scroll_vertical",scroll_to)
func delete_guild_record(sheet_dialog: AcceptDialog,id: int):
	var confirm := ConfirmationDialog.new()
	confirm.dialog_text = "Permanently delete this character? This cannot be undone."
	add_child(confirm)
	confirm.confirmed.connect(func():
		if campaign.get("party",[]).has(id):
			confirm.queue_free()
			return
		for h in guild.duplicate():
			if int(h.id)==id: guild.erase(h)
		party_ids.erase(id)
		save_guild()
		sheet_dialog.queue_free()
		show_party())
	confirm.canceled.connect(confirm.queue_free)
	confirm.popup_centered()
func recalc_record_ac(h: Dictionary):
	Durations.donned(h)
	gear_ac(h,false)
func inventory_record_action(d: AcceptDialog,id: int,item: String,slot: String,action: String,from_adventure: bool):
	var h := guild_find(id)
	if h.has("guest_key") or Wild.active(h):return
	var page=d.find_child("Inventory",true,false)
	var old_scroll=int(page.scroll_vertical) if page is ScrollContainer else 0
	if action=="unequip":
		if h.equipment.get(slot,"")!=item: return
		h.equipment[slot]=""
		h.pack.append(item)
	else:
		if not h.pack.has(item): return
		match action:
			"equip":
				var dest:String=Bag.slot(self,h,item)
				if dest=="" or not h.equipment.has(dest):return
				if dest=="Off hand" and h.equipment["Main hand"] in TWO_HANDED: return
				if h.equipment[dest]!="": h.pack.append(h.equipment[dest])
				h.equipment[dest]=item
				if item in TWO_HANDED and h.equipment["Off hand"]!="":
					h.pack.append(h.equipment["Off hand"])
					h.equipment["Off hand"]=""
				h.pack.erase(item)
			"drink":
				if h.get("dead",false) or item not in Potions.TYPES or Potions.unnecessary(h,item)!="":return
				var result=Potions.consume(self,h,item)
				note("%s • %s • %s"%[h.name,item,result])
			"drop":
				if from_adventure:
					var loc: String = Carry.location(self)
					if not campaign.dropped.has(loc): campaign.dropped[loc]=[]
					campaign.dropped[loc].append(item)
				h.pack.erase(item)
	recalc_record_ac(h)
	checkpoint()
	d.hide()
	d.queue_free()
	if from_adventure: show_exploration()
	manage_adventure_inventory(id,from_adventure,true,old_scroll)
func transfer_item_dialog(d: AcceptDialog,id: int,item: String):
	d.hide()
	d.queue_free()
	var choose := AcceptDialog.new()
	choose.title = "Transfer "+item
	add_child(choose)
	var b := book_frame(choose,Color("#28333b"))
	for h in adventure_members():
		if int(h.id)==id: continue
		button(b,str(h.name),transfer_item.bind(choose,id,int(h.id),item))
	choose.confirmed.connect(choose.queue_free)
	choose.canceled.connect(choose.queue_free)
	choose.popup_centered()
func transfer_item(d: AcceptDialog,source: int,dest: int,item: String):
	var a := guild_find(source)
	var b := guild_find(dest)
	if not a or not b or a==b or item not in a.pack:return
	if not Carry.receive(self,b,item):
		d.dialog_text=Carry.reason(self,b,item)
		return
	a.pack.erase(item)
	checkpoint()
	d.hide()
	d.queue_free()
	show_exploration()
	manage_adventure_inventory(source,true,true)
func recover_dropped():
	var items=campaign.dropped.get(Carry.location(self),[])
	if not items:return
	campaign.dropped[Carry.location(self)]=[]
	var receipt=Carry.award(self,items)
	note(receipt)
	var more=Carry.overflow_text(campaign.dropped[Carry.location(self)])
	checkpoint()
	show_exploration()
	if more and not has_node("Interaction"):Carry.warn(self,more)
const Trade=preload("res://trade_goods.gd")
func shop_sell(id,item):shop_trade(id,item,false)
func shop_usable(h: Dictionary,item: String) -> bool:
	if not Wild.trained(h,item):return false
	item=Relics.base(item)
	if item=="Chain Shirt":return h["class"] in ["Fighter","Cleric","Ranger","Barbarian","Paladin","Druid"]
	if Wild.druid(h):return true
	var cls: String = str(h["class"])
	if item in ["Leather armor","Studded leather"]: return cls not in ["Wizard","Monk","Sorcerer"]
	if item == "Shield": return cls in ["Fighter","Ranger","Paladin","Cleric","Barbarian","Druid"]
	if item == "Chain mail": return cls in ["Fighter","Paladin","Cleric"]
	if item == "Longbow": return cls in ["Fighter","Ranger","Paladin","Barbarian"]
	if item == "Shortsword": return cls in ["Fighter","Ranger","Paladin","Barbarian","Rogue","Monk"]
	return true

func select_shop_character(id: int):
	shop_character = id
	show_shop()

func show_shop():
	if home_shop and guild.is_empty():
		show_party()
		return
	var members: Array = guild if home_shop else adventure_members()
	if members.is_empty(): return
	if not members.any(func(h): return int(h.id)==shop_character): shop_character = int(members[0].id)
	var h := guild_find(shop_character)
	var host:VBoxContainer
	if home_shop:
		reset_ui()
		adventure_header("TRAVELLING SUPPLY MERCHANT","TRADE  /  Shopping for "+str(h.name))
		host=root
	else:
		host=Scenes.sheet(self,"Merchant   •   "+str(h.name)+"   /   %.2f GP"%party_gold)
	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	host.add_child(cols)
	if not home_shop:cols.custom_minimum_size.y=388
	var left := adventure_scroll(cols)
	var sales := book_frame(left,Color("#29352e"))
	Trade.sales(self,sales,members,shop_sell)
	var right := adventure_scroll(cols)
	var stock := book_frame(right,Color("#302b23"))
	label(stock,"BUY • MERCHANT STOCK",22,Color("#e7c783"))
	var stock_items:Dictionary=DM.stock(self)
	Trade.pitch(self,stock,Trade.specials(self))
	for item in stock_items:
		var price: float = float(stock_items[item])
		var usable: bool = shop_usable(h,str(item))
		var affordable: bool = party_gold+0.0001 >= price
		var reason: String = "  •  Not proficient" if not usable else ("  •  Too expensive" if not affordable else "")
		var burden=Carry.reason(self,h,item)
		if usable and burden:reason="  •  Too heavy"
		var btn := button(stock,("RARE • " if item in Trade.specials(self) else "")+"%s\n%.2f GP%s"%[item,price,reason],shop_trade.bind(shop_character,str(item),true))
		btn.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		btn.disabled = not usable or not affordable or burden!=""
		btn.add_theme_color_override("font_disabled_color",Color("#f19a91"))
		btn.tooltip_text = (burden if burden else reason.strip_edges() if btn.disabled else "Buy for "+str(h.name))+"\n"+Inspect.tip(Inspect.view(self,h,item,true,false))
	var party_row := HBoxContainer.new()
	host.add_child(party_row)
	for member in members:
		var choose := button(party_row,str(member.name)+"  •  "+str(member["class"]),select_shop_character.bind(int(member.id)))
		choose.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choose.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		if int(member.id)==shop_character: color_action(choose,Color("#705c35"))
	var footer := HBoxContainer.new()
	host.add_child(footer)
	button(footer,"Return",close_shop)
	label(footer,"PARTY GOLD: %.2f GP"%party_gold,20,Color("#e7c783"))
func sell_price(item: String) -> float:
	if item in Trade.PRICES:return float(Trade.PRICES[item])*.25
	if item in Delve.Loot.values:return float(Delve.Loot.values[item])
	if item in Trade.ORDINARY:return float(Trade.ORDINARY[item])*.5
	return float(SALE_VALUES.get(item,0.0))*(1.0 if item in ["Silver tableware","Rat tail","Centipede chitin","Spider silk","Inferno silk","Wolf pelt","Owlbear feather"] else 0.5)
func shop_trade(id: int,item: String,buy: bool):
	var members= guild if home_shop else adventure_members()
	if not members.any(func(h):return int(h.id)==id):return
	var h := guild_find(id)
	if h.is_empty(): return
	if buy:
		var stock_items:Dictionary=DM.stock(self)
		if not stock_items.has(item) or not shop_usable(h,item): return
		var price: float = float(stock_items[item])
		if party_gold+0.0001<price: return
		if not Carry.receive(self,h,item):
			Carry.warn(self,Carry.reason(self,h,item))
			return
		party_gold = snappedf(maxf(0,party_gold-price),0.01)
		Trade.mark_sold(self,item)
	else:
		if not h.pack.has(item) or not Trade.sellable(self,item): return
		h.pack.erase(item)
		party_gold = snappedf(party_gold+sell_price(item),0.01)
	checkpoint()
	show_shop()
func launch_module_encounter(room: String):
	Journeys.capture_before_combat(self,room)
	exploration_message=""
	module_encounter = room
	adventure_battle = true
	in_exploration = false
	heroes.clear()
	for h in adventure_members()+Friends.battle_members(self,room): heroes.append(h.duplicate(true))
	roster.clear()
	var selected=driver().encounter_roster(self,room) if driver().has_method("encounter_roster") else active_module().encounters[room].monsters
	for kind in selected:roster.append(str(kind))
	Tactics.reinforce(self)
	new_battle()

func build_module_battlefield():
	build_data_battlefield()

func module_battle_result(victory: bool):
	var defense_failure=TownDefenses.failure_text(self) if not victory else ""
	if not victory and Delve.active(self):
		Delve.lost(self)
		return
	# Scripted objectives and surrenders may skip show_battle_result.
	# Apply recovery before copying the party to the guild and checkpoint.
	var recovered:Array[int]=[]
	if victory:recovered=recover_survivors()
	var recovered_weapons=Throws.recover(self) if victory else ""
	sound.result(victory)
	var room: String = module_encounter
	var restored:=true
	if not victory:
		restored=Journeys.rewind(self,room)
	else:
		for key in ["battle","battle_origin","engaged","pending_scene","withdraw_available"]:campaign.erase(key)
	var loot: Array[String] = []
	var receipt=""
	var set_aside=[]
	var report=""
	var recap={}
	if victory:
		for u in units:
			if u.hero:
				var h := guild_find(int(u.id))
				if not u.get("carried",false):h.battles=int(h.get("battles",0))+1
				for key in ["hp","max_hp","equipment","pack","second_wind","action_surge","superiority","slots","wizard_slots","ranger_slots","mark_charges","dead"]: h[key]=u[key]
				h.relic_spent=u.get("relic_spent",{}).duplicate(true)
				h.power=u.get("power",0)
				h.endured=u.get("endured",false)
				h.smite_used=u.get("smite_used",false)
				Paths.sync(h,u)
				h.sp=u.get("sp",0)
				h.cunning_used=u.get("cunning_used",false)
				for key in ["field_sources","field_focus","field_haste","field_buffer","field_guard","field_bless"]:h.erase(key)
				Wild.settle(h,u)
				Bestiary.settle(h,u)
				Potions.settle(h,u)
				if u.has("pack_order"):h.pack_order=u.pack_order.duplicate()
				set_aside.append_array(u.get("set_down",[]))
				Durations.settle(self,h,u)
				TempHP.settle(h,u)
				SpeciesUI.settle(h,u)
				ExtendedSpecies.sync(h,u)
			elif not u.get("exiled",false) and not u.get("reinforcement",false) and not u.get("escaped",false) and not u.get("pending_arrival",false) and u.hp<=0:
				var drops=active_module().drops
				if drops and not room.begins_with("roam_") and rng.randf()<float(drops.chance):
					var drop=drops.items.get(u.get("kind",""),drops.get("fallback",""))
					if drop!="":loot.append(drop)
		if not flag(room+"_clear") or encounter_rules().get("repeat_loot",false):
			if room in active_module().prizes:loot.append(active_module().prizes[room])
			for item in encounter_rules().get("loot",[]):loot.append(item)
		if campaign.get("module")=="strahd" and room.begins_with("roam_hex_"):
			loot.append_array(preload("res://overworld/content.gd").travel_loot(self))
		var coins=Trade.battle_gold(self,room)
		report=Records.settle(self)
		if coins>0:report+="\nRecovered coin • %d GP"%coins
		write_log(report)
		set_flag(room+"_clear")
		if room==Camp.Night.ENCOUNTER and campaign.has("camp_watch"):campaign.camp_watch.secured=true
		var story_items=Reports.pending_story_items(self)
		var scene_result:String=driver().victory(self,room)
		if objectives.outcome!="":
			note(objectives.outcome)
			set_flag(room+"_alternative")
		if is_data_module() and not preload("res://wander.gd").patrol(room):
			campaign.location = driver().battle_destination(self,room)
			set_flag("visited/"+campaign.location)
			if not campaign.visited.has(campaign.location): campaign.visited.append(campaign.location)
		receipt=Carry.award(self,set_aside+loot)
		if recovered_weapons:receipt=recovered_weapons+("\n"+receipt if receipt else "")
		# Story effects already delivered these items; include them in the report only.
		loot.append_array(story_items)
		note("Victory in "+encounter_name(room)+"."+("  "+receipt if receipt else ""))
		exploration_message="The camp is secure. Finish your long rest." if room==Camp.Night.ENCOUNTER else driver().aftermath(self,room,DM.after(self,room,scene_result))
		campaign.journal.append(exploration_message)
		recap=Reports.build(self,encounter_name(room),loot,receipt,room=="final" or room.begins_with("boss_") or room.begins_with("ward_") or objectives.outcome!="")
		if recap.save:Reports.remember(self,recap)
		checkpoint()
	if victory and Delve.active(self) and campaign.delve.get("victory_pending",false):Delve.finish(self,true,"The Unwritten King was defeated.")
	var d := AcceptDialog.new()
	d.title="VICTORY & SPOILS" if victory else "DEFEAT"
	d.ok_button_text=("Return to camp" if room==Camp.Night.ENCOUNTER else "Return to exploration") if victory else "Journey Onward"
	add_child(d)
	var b := book_frame(adventure_scroll(d),Color("#253b30") if victory else Color("#452a2d"))
	if victory and objectives.outcome!="": label(b,objectives.outcome,18,Color("#b4d7ae"))
	label(b,"VICTORY" if victory else "DEFEAT",38,Color("#e7c783"))
	label(b,encounter_name(room)+" cleared" if victory else (defense_failure if defense_failure!="" else "Your party fell in "+encounter_name(room)+".")+" "+Journeys.recovery_message(self),18)
	if not restored:label(b,guild_status,16,Color("#ef9990"))
	if victory:
		Reports.show(self,b,recap)
		if recap.save:label(b,"Saved in Journal   /   Battles",15,Color("#90e0cc"))
		else:
			var save_report=button(b,"Save report to journal",func():pass)
			save_report.pressed.connect(func():
				if save_report.disabled:return
				Reports.remember(self,recap)
				checkpoint()
				save_report.text="Saved in Journal   /   Battles"
				save_report.disabled=true)
		var loot_box := book_frame(b,Color("#302b23"))
		label(loot_box,"LOOT & SPOILS",25,Color("#e7c783"))
		var counts: Dictionary = {}
		for item in loot: counts[item] = int(counts.get(item,0))+1
		if counts.is_empty():
			label(loot_box,"No recoverable loot this time.",15)
		else:
			var grid := GridContainer.new()
			grid.columns = 3
			grid.add_theme_constant_override("h_separation",16)
			grid.add_theme_constant_override("v_separation",6)
			loot_box.add_child(grid)
			for heading in ["ITEM","QTY","SALE VALUE"]:
				label(grid,heading,14,Color("#e7c783")).size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var total_value: float = 0.0
			var names: Array = counts.keys()
			names.sort()
			for item in names:
				var value: float = sell_price(str(item))*int(counts[item])
				total_value += value
				label(grid,str(item),16).tooltip_text=Bag.ITEMS[item][2] if item in Bag.ITEMS else item_tooltip(item)
				label(grid,str(counts[item]),16)
				label(grid,"%.2f GP"%value,16,Color("#b4d7ae"))
			loot_box.add_child(HSeparator.new())
			label(loot_box,"Total estimated sale value: %.2f GP"%total_value,16,Color("#e7c783"))
			for treasure in counts:
				if treasure in Bag.ITEMS:label(loot_box,treasure+"  •  "+Bag.ITEMS[treasure][2],15,Color("#9cd9c5"))
		if receipt:label(loot_box,receipt,15,Color("#f6d38f"))
	if report!="":label(b,report,15,Color("#97d6bd"))
	if victory and ("Story reward" in exploration_message or room.begins_with("boss_")):label(b,exploration_message,15,Color("#f3db96"))
	label(b,"PARTY STATUS",19,Color("#e7c783"))
	for i in units.size():
		if units[i].hero:result_row(b,i,recovered)
	add_result_log(d)
	if victory:
		d.confirmed.connect(show_exploration)
		d.canceled.connect(show_exploration)
	else:
		d.confirmed.connect(continue_adventure)
		d.add_button("Main Menu",true,"menu")
		d.custom_action.connect(func(action):
			if action=="menu":show_start())
		d.canceled.connect(show_start)
	popup_safe(d, Vector2i(850, 718) if victory else Vector2i(760,560))
func module_bite(actor: int,target: int,epoch: int) -> int:
	var fire: bool = has_trait(actor,"inferno_bite")
	var title="Flaming Bite" if fire else "Venom"
	await announce(actor,title,epoch,units[target].name+" • CON save • DC 11",1.25)
	if epoch!=generation:return 0
	var bonus: int = saving_bonus(target,2)
	var trace={"element":"fire" if fire else "poison"}
	var roll: int = Focus.save_die(self,target,2,false,trace)
	var dc: int = 11
	var extra="2d6 fire" if fire else "3d6 poison"
	var feedback={"tag":"SAVED","detail":"Avoided the extra "+extra+" damage."} if roll+bonus>=dc else {"tag":"FIRE" if fire else "VENOM","detail":"An extra "+extra+" damage before defenses."}
	await check_animation(units[target].pos,roll+bonus,dc,bonus,epoch,title+" • CON save",feedback,trace)
	if epoch!=generation or roll+bonus>=dc:return 0
	var sides: int = 6
	var a: int = rng.randi_range(1,sides)
	var b: int = rng.randi_range(1,sides)
	var c: int = 0 if fire else rng.randi_range(1,sides)
	await Damage.play(self,epoch,title,units[target].pos,Damage.same(6,[a,b] if fire else [a,b,c]),a+b+c,false,{"quick":true})
	if epoch!=generation:return 0
	return element_damage(units[target],"fire" if fire else "poison",a+b+c)
func try_burning_web(idx: int,epoch: int) -> bool:
	var u: Dictionary = units[idx]
	if not u.breath_ready:
		var charge: int = rng.randi_range(1,6)
		u.breath_ready=charge>=5
		combat_note("Burning Web recharge: d6 [%d]."%charge, "roll")
	if not u.breath_ready or u.prone or u.get("restrained",false): return false
	var target: int = -1
	for i in range(units.size()):
		if units[i].hero and units[i].hp>0 and not Stealth.unseen(self,i,idx) and not units[i].get("burning_web",false) and unit_distance(idx,i,u.pos,units[i].pos)<=60 and visible_between(u.pos,units[i].pos): target=i; break
	if target<0: return false
	u.breath_ready=false
	var t: Dictionary=units[target]
	await announce(idx,"Burning Web",epoch,t.name+" • ranged attack")
	if epoch!=generation:return true
	var attack=await visible_attack(idx,target,"Burning Web",5,true,30,epoch)
	if attack.is_empty():return true
	var hit=attack.hit
	await MonsterFX.run(self,attack_profile(idx,"Burning Web","ranged","fire"),idx,target,epoch,hit)
	if epoch!=generation: return true
	if hit and Wild.has_trait(t,"Web Walker"):
		combat_note(t.name+" • Web Walker • Threads slide off without sticking.")
	elif hit:
		t.burning_web=true
		t.restrained=true
		await flash(t.pos,"ability","BURNING WEB • RESTRAINED",epoch,0.6)
	return true
func escape_burning_web():
	var idx: int=order[turn]
	if busy or not use_action(): return
	busy=true
	var epoch: int=generation
	var u: Dictionary=units[idx]
	var bonus: int=mod(u.stats[0])
	var roll: int=lucky_d20(idx)
	await check_animation(u.pos,roll+bonus,12,bonus,epoch,"ESCAPE BURNING WEB • STR")
	if epoch!=generation: return
	if roll+bonus>=12:
		u.burning_web=false
		u.restrained=false
		u.remaining=effective_speed(idx)
		combat_note(u.name+" breaks free of the burning web.", "status")
	busy=false
	refresh_combat()
func flee_cellar_rat(idx: int,epoch: int) -> bool:
	var fallen: int = 0
	for member in units:
		if not member.hero and member.hp<=0 and not member.get("escaped",false): fallen+=1
	if fallen<5: return false
	var u: Dictionary = units[idx]
	var exit_cell := Vector2i(4,1)
	if u.pos!=exit_cell:
		var options: Dictionary = paths(idx,u.remaining*2)
		var route: Array = []
		var nearest: int = distance_ft(u.pos,exit_cell)
		for cell in options:
			var dist: int = distance_ft(cell,exit_cell)
			if dist<nearest:
				nearest=dist
				route=options[cell].path
		if route.is_empty(): return false # blocked rats can fight their way clear
		if not route.is_empty():
			await ai_dash(idx,epoch)
			if epoch!=generation: return true
			await move_route(idx,route,epoch)
			if epoch!=generation: return true
	if u.hp>0 and u.pos==exit_cell:
		u.hp=0
		u.escaped=true
		combat_note(u.name+" flees through the breach and falls victim to the mosaic trap.", "status")
	return true

# Data-driven adventure runtime (JSON location graph and encounter records).
const Routes=preload("res://routes.gd")
const Raven=preload("res://raven.gd")
func load_modules():
	Modules.register_all(self)
func active_module() -> Dictionary:
	return modules.get(campaign.get("module",""),{})
func is_data_module() -> bool:
	return not campaign.is_empty() and active_module().has("locations")
func module_title() -> String:
	return str(active_module().get("title","A Most Potent Brew"))
func current_node() -> Dictionary:
	return active_module().get("locations",{}).get(str(campaign.get("location","")),{})
func encounter_name(room: String) -> String:
	return str(active_module().get("encounters",{}).get(room,{}).get("name",room))
func archive_completed():
	if campaign.is_empty() or not campaign.get("flags",{}).get("paid",false): return
	var id: String = str(campaign.module)
	var names: Array = []
	for h in adventure_members(): names.append(str(h.name))
	adventure_history.append({"ids":campaign.party.duplicate(),"module":id,"title":str(modules.get(id,{}).get("title",id)),"party":names,"outcome":campaign.get("outcome","Contract fulfilled"),"journal":campaign.get("journal",[]).duplicate(true)})
	campaign = {}
	save_guild()
func select_module(id: String,options:Dictionary={}):
	if not campaign.is_empty() or not Hall.ready(self): return
	if not modules.has(id) or not Hall.ready(self): return
	var m:Dictionary=modules[id]
	campaign={"party":party_ids.duplicate(),"module":id,"location":m.start,"visited":[m.start],"flags":{},"journal":[],"dropped":{},"shop":{},"days":1,"deeds":{},"scouted":{}}
	campaign.merge(m.get("initial",{}).duplicate(true))
	if options:campaign.options=options.duplicate()
	Records.depart(self)
	for h in adventure_members():
		if not h.has("adventure_started"):
			party_gold += 10
			h.adventure_started = true
		if not h.has("hit_dice"): h.hit_dice = h.level
		if not h.has("dead"): h.dead = false
		if not h.has("resources_initialized"): restore_resources(h,true)
	set_flag("visited/"+m.start)
	driver().start(self)
	exploration_message=""
	Journeys.rest_checkpoint(self,"start")
	checkpoint()
	show_exploration()
func show_chronicle():
	archive_completed()
	reset_ui()
	adventure_header("ADVENTURE CHRONICLE","Completed expeditions")
	var page := adventure_scroll(root)
	if adventure_history.is_empty(): label(page,"No completed adventures yet.",18)
	for h in adventure_history:
		var card := book_frame(page,Color("#293b30"))
		label(card,str(h.title),26,Color("#e7c783"))
		label(card,str(h.outcome)+" • "+", ".join(h.party),16)
		for entry in h.get("journal",[]): label(card,str(entry),13)
	button(root,"Back",show_party)
func open_home_shop():
	home_shop = true
	show_shop()
func close_shop():
	if home_shop:
		home_shop = false
		show_party()
	else: show_exploration()
func show_storage():
	reset_ui()
	adventure_header("GUILD STORAGE","Shared equipment and recovered treasure")
	var page := adventure_scroll(root)
	if guild.is_empty():
		button(root,"Back",show_party)
		return
	if guild_find(shop_character).is_empty(): shop_character = int(guild[0].id)
	var h := guild_find(shop_character)
	var cols := HBoxContainer.new()
	page.add_child(cols)
	var left := book_frame(cols,Color("#29352e"))
	var right := book_frame(cols,Color("#302b23"))
	label(left,"BACKPACK • "+str(h.name),20,Color("#e7c783"))
	label(left,Carry.line(self,h),15)
	for item in h.pack: button(left,"Store "+str(item),storage_transfer.bind(str(item),true))
	label(right,"SHARED STORAGE",20,Color("#e7c783"))
	for item in shared_storage:
		var why=Carry.reason(self,h,item)
		var take=button(right,"Withdraw "+str(item)+("  •  Too heavy" if why else ""),storage_transfer.bind(str(item),false))
		take.disabled=why!=""
		take.tooltip_text=why if why else Inspect.tip(Inspect.view(self,h,item,true,false))
	var row := HBoxContainer.new()
	root.add_child(row)
	var picker := OptionButton.new()
	row.add_child(picker)
	for member in guild:
		picker.add_item(str(member.name),int(member.id))
		if int(member.id)==shop_character: picker.select(picker.item_count-1)
	picker.item_selected.connect(func(i): storage_select(picker.get_item_id(i)))
	button(root,"Back to Guild",show_party)
func storage_select(id: int):
	shop_character = id
	show_storage()
func storage_transfer(item: String,deposit: bool):
	var h := guild_find(shop_character)
	if h.is_empty(): return
	if deposit and h.pack.has(item):
		h.pack.erase(item)
		shared_storage.append(item)
	elif not deposit and shared_storage.has(item):
		if not Carry.receive(self,h,item):
			Carry.warn(self,Carry.reason(self,h,item))
			return
		shared_storage.erase(item)
	save_guild()
	show_storage()
var show_data_exploration_map_only:=false
const Scenes=preload("res://expedition.gd")
func show_data_exploration():
	Quests.sync(self)
	adventure_battle=false
	in_exploration=true
	Records.rank(self)
	if DM.arrival(self):return
	driver().render(self)
func expedition_footer():
	Quests.mount(self)
	preload("res://background_moments.gd").offer(self,root)
	var row := HBoxContainer.new()
	root.add_child(row)
	var compact=Friends.active(self)!=""
	for h in travellers():
		var npc=h.has("guest_key")
		var box := book_frame(row,Color("#273d40") if npc else Color("#253039"))
		var ready=not npc and Progress.ready(self,h)
		box.add_theme_constant_override("separation",3)
		box.get_parent().get_theme_stylebox("panel").set_content_margin_all(9)
		if compact:
			box.get_parent().size_flags_horizontal=Control.SIZE_EXPAND_FILL
			box.add_theme_constant_override("separation",1)
			var border=box.get_parent().get_theme_stylebox("panel")
			border.set_content_margin_all(6)
		var tab=button(box,("↑ LEVEL UP  •  " if ready else "Lv %d  •  "%h.level)+str(h.name),manage_adventure_inventory.bind(int(h.id),true))
		tokens.icon(tab,h,18 if compact else 22)
		if Wild.active(h):tab.text=h.name+" • "+h.wild_form
		tab.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		if compact:
			tab.add_theme_font_size_override("font_size",14)
			tab.custom_minimum_size=Vector2(0,24)
		if npc:
			tab.text="NPC  •  "+h.name
			tab.tooltip_text="Independent companion • Inspect or part ways"
			color_action(tab,Color("#36565c"))
		if ready:
			color_action(tab,Color("#187540"))
			tab.tooltip_text="Open the character sheet to review the next level."
		if compact:
			label(box,("Fallen" if h.get("dead",false) else "HP %d/%d"%[h.hp,h.max_hp])+"   •   "+(h.role if npc else h["class"]),13)
		else:label(box,"%s %d • HP %d/%d • "%[h["class"],h.level,h.hp,h.max_hp]+Progress.meter(self,h),13)
		TempHP.badge(self,box,h)
	var footer := HBoxContainer.new()
	root.add_child(footer)
	var rest := button(footer,"Short Rest",short_rest)
	rest.disabled = not rest_safe()
	if rest.disabled:rest.tooltip_text=Shelter.reason(self)
	if Shelter.tier(self)==2 or Camp.Night.exposed(self) or Shelter.Refuges.overworld(self) or not Shelter.Refuges.row(self).is_empty():
		var camp_button=button(footer,"Make camp / Long rest",Shelter.Refuges.begin.bind(self))
		camp_button.disabled=not overnight_safe()
		camp_button.tooltip_text=Shelter.reason(self) if camp_button.disabled else ("Choose spells and take watch. There is a risk of attack." if Camp.Night.exposed(self) else "Arrange shelter and prepare spells for tomorrow.")
	button(footer,"Rules",Progress.browse_rules.bind(self))
	button(footer,"Field magic",Camp.field.bind(self))
	if adventure_members().any(func(h):return Wild.druid(h) and h.hp>0):
		var wild=button(footer,"Druid",Grove.field.bind(self))
		wild.disabled=DM.locked(self)
		wild.tooltip_text="Wild Shape, Wild Companion and exploration abilities"
	button(footer,"Journal",show_journal)
	if not campaign.dropped.get(Carry.location(self),[]).is_empty():
		var recover=button(footer,"Recover items",recover_dropped)
		recover.tooltip_text="Pick up what the party can carry. Here • "+Carry.list_items(campaign.dropped[Carry.location(self)])
	button(footer,"Save & Main Menu",func(): checkpoint(); show_start())
func data_choice(c: Dictionary):
	if not choice_available(c) or not party_conscious(): return
	Journeys.mark(self)
	if driver().choice(self,c):return
	if c.has("set"): set_flag(str(c.set))
	if c.has("encounter"):
		checkpoint()
		DM.erupt(self,str(c.encounter))
	elif c.has("check"):
		data_check(c.check)
	elif c.get("action","")=="shop":
		home_shop = false
		show_shop()
	elif c.get("to","")!="": go_room(str(c.to))
func data_check(check: Dictionary):
	var page=Scenes.sheet(self,str(check.skill)+"   •   DC "+str(check.dc))
	SpellsInScene.aid(self,page,check.skill,data_check.bind(check))
	for h in adventure_members():
		var btn := button(page,"%s • %+d"%[h.name,skill_modifier(h,str(check.skill))],resolve_data_check.bind(int(h.id),check))
		btn.disabled = int(h.hp)<=0 or h.get("dead",false)
	
func resolve_data_check(id: int,check: Dictionary):
	var h := guild_find(id)
	var die: int = ExtendedSpecies.check_roll(self,h,str(check.skill),check).die
	var bonus: int = skill_modifier(h,str(check.skill))+SpellsInScene.consume(self,str(check.skill))
	bonus+=driver().check_bonus(self,check)
	await preload("res://storyteller.gd").roll(self,h.name,check.skill,die,bonus,int(check.dc))
	var ok: bool = die+bonus>=int(check.dc)
	driver().check_result(self,ok)
	var dest: String = str(check.success if ok else check.failure)
	campaign.location = dest
	if not campaign.visited.has(dest): campaign.visited.append(dest)
	note("%s: %s d20 [%d] %+d = %d vs DC %d — %s"%[h.name,check.skill,die,bonus,die+bonus,int(check.dc),"SUCCESS" if ok else "FAILURE"])
	checkpoint()
	show_exploration()
const Standing = preload("res://standing.gd")
func build_data_battlefield():
	var e: Dictionary = active_module().encounters[module_encounter]
	preload("res://barovia_battles.gd").adapt(self,e)
	map_size = Vector2i(int(e.size[0]),int(e.size[1]))
	map_title = str(e.name)
	terrain.clear()
	if e.has("tiles"):
		for x in range(map_size.x):
			for y in range(map_size.y):
				if x==0 or y==0 or x==map_size.x-1 or y==map_size.y-1: terrain[Vector2i(x,y)]="wall"
		for t in e.tiles: terrain[Vector2i(int(t[0]),int(t[1]))]=str(t[2])
		for i in range(units.size()):
			if units[i].has("guest_key"):continue
			var a: Array = e.hero_spawns[i] if i<heroes.size() else e.enemy_spawns[i-heroes.size()]
			units[i].pos=Vector2i(int(a[0]),int(a[1]))
			for cell in footprint_cells(i,units[i].pos): terrain.erase(cell)
		return
	preload("res://fields.gd").new().generate(self)

func guild_rest():
	if not campaign.is_empty():
		guild_status = "Finish your active expedition before resting at the Guild."
		show_party()
		return
	Camp.show(self,true)
func choice_available(c: Dictionary) -> bool:
	if c.has("min_pack") and Standing.pack(self)<int(c.min_pack): return false
	if c.has("requires") and not flag(str(c.requires)):
		if not flag(rules().get("bypass",{}).get(c.get("to",""),"")):return false
	if c.has("unless") and flag(str(c.unless)): return false
	for key in c.get("unless_any",[]):
		if flag(str(key)): return false
	for key in c.get("all_flags",[]):
		if not flag(str(key)): return false
	if c.has("encounter") and flag(str(c.encounter)+"_clear"): return false
	return true
func map_destinations() -> Array:
	var out: Array = []
	if not party_conscious(): return out
	for c in current_node().get("choices",[]):
		if choice_available(c) and not c.has("encounter") and not c.has("check") and not c.has("action") and c.get("to","")!="": out.append(str(c.to))
	return out
func map_travel(dest: String):
	for c in current_node().get("choices",[]):
		if str(c.get("to",""))==dest and map_destinations().has(dest) and choice_available(c):
			data_choice(c)
			return
var encounter_parley_accepted: bool = false
var encounter_parley_offered: bool = false
func encounter_rules() -> Dictionary:
	if not adventure_battle or not is_data_module(): return {}
	return active_module().get("encounters",{}).get(module_encounter,{})
var objectives = null
func prepare_encounter_events():
	objectives = preload("res://objectives.gd").new()
	objectives.configure(self)
	encounter_parley_accepted=false
	encounter_parley_offered=false
	var rules := encounter_rules()
	if not rules.has("reinforce_round"): return
	for i in range(heroes.size()+int(rules.reinforce_from),units.size()):
		units[i].pending_arrival=true
		units[i].saved_arrival_hp=units[i].hp
		units[i].hp=0
func arrive_reinforcements():
	var rules := encounter_rules()
	if round_no<int(rules.get("reinforce_round",999999)): return
	for i in range(units.size()):
		var u: Dictionary=units[i]
		if not u.get("pending_arrival",false) or u.get("waiting_outside",false): continue
		if TownDefenses.active(self) and u.get("defense_role","") in ["ammunition","gang","hungry_giant"]: continue
		var found: bool=false
		for x in range(map_size.x-3,0,-1):
			if found: break
			for y in range(1,map_size.y-2):
				var p:=Vector2i(x,y)
				if footprint_clear(i,p,false):
					u.pos=p
					u.pending_arrival=false
					watch.pause(self,"Reinforcements arrived • "+u.name)
					u.hp=u.saved_arrival_hp
					combat_note(u.name+" arrives as reinforcements!", "status")
					found=true
					break
func offer_combat_parley() -> bool:
	if encounter_parley_offered or not encounter_rules().has("parley"): return false
	var bolt: bool=false
	var trigger: bool=false
	var losses: int=0
	for u in units:
		if u.get("pending_arrival",false): continue
		if u.hero and u.hp<=0: trigger=true
		if not u.hero and u.hp<=0: losses+=1
		if u.get("kind","") in ["Flame","Bolt"] and u.hp>0 and u.hp*2<u.max_hp: trigger=true
		if u.get("kind","")=="Bolt" and u.hp>0: bolt=true
	if not bolt or not (trigger or losses>=4 or (Standing.pack(self)>=1 and losses>=2)): return false
	encounter_parley_offered=true
	modal_pending=true
	arena.active=false
	var d:=ConfirmationDialog.new()
	d.title="BOLT • A CALL FOR PEACE"
	d.dialog_text="Bolt calls for an end to the fighting. Hear his proposal?"
	d.ok_button_text="Listen"
	d.cancel_button_text="Continue fighting"
	add_child(d)
	d.confirmed.connect(func():
		d.hide()
		encounter_parley_accepted=true
		objectives.outcome="Bolt calls a truce. Both sides stand down."
		modal_pending=false
		d.queue_free()
		finished=true
		auto_combat=false
		module_battle_result(true))
	d.canceled.connect(func():
		modal_pending=false
		arena.active=true
		d.queue_free()
		begin_turn())
	popup_safe(d,Vector2i(620,240))
	return true
func scripted_retreat(idx: int,epoch: int) -> bool:
	var rules := encounter_rules()
	if not rules.has("retreat_after") or round_no<int(rules.retreat_after): return false
	var u: Dictionary=units[idx]
	if u.get("kind","")!="Wolf" or u.get("restrained",false): return false
	var exit_cell:=Vector2i(map_size.x-2,clampi(u.pos.y,1,map_size.y-2))
	var options: Dictionary=paths(idx,u.remaining*2)
	var route: Array=[]
	var best: int=distance_ft(u.pos,exit_cell)
	for cell in options:
		var dist: int=distance_ft(cell,exit_cell)
		if dist<best:
			best=dist
			route=options[cell].path
	if not route.is_empty():
		await ai_dash(idx,epoch)
		if epoch!=generation: return true
		await move_route(idx,route,epoch)
		if epoch!=generation: return true
	if u.hp>0 and u.pos.x>=map_size.x-2:
		u.escaped=true
		u.hp=0
		combat_note(u.name+" retreats into the woods.", "status")
		return true
	return not route.is_empty()

func attacks_per_action(actor:int)->int:
	if units[actor].get("spell_slow",false):return 1
	if Wild.active(units[actor]) and units[actor].wild_attack in ["Multiattack","Rend + Roar"]:return Wild.body(units[actor]).multi.size()
	var count:=1
	if class_index(actor) in [0,2,4,8,9] and hero_level(actor)>=5:count=2
	if Paths.path(units[actor]) in ["College of Valor","College of Swords"] and hero_level(actor)>=6:count=2
	if class_index(actor)==0 and hero_level(actor)>=11:count=3
	if units[actor].has("guest_key"):count=units[actor].get("guest_ranged_attacks",units[actor].guest_attacks) if units[actor].ranged else units[actor].guest_attacks
	return count

func attack_sequence(actor:int,target:int,epoch:int,limited:bool=false):
	if Wild.active(units[actor]):
		await Feral.sequence(self,actor,target,epoch,limited)
		return
	if not limited and NewPaths.path(units[actor])=="College of Swords" and units[actor].get("swords_turn",-1)!=turn_stamp:
		units[actor].swords_turn=turn_stamp;units[actor].remaining+=10;units[actor].turn_speed+=10
	var count=1 if limited else attacks_per_action(actor)
	if limited:combat_note(units[actor].name+" • Haste • one additional attack.","status")
	for n in count:
		if epoch!=generation or finished or units[actor].hp<=0:break
		if n and units[actor].hero and not automation(actor):
			units[actor].swings=count-n
			break
		if units[target].hp<=0 or not legal_attack(actor,target):
			if n==0 or not units[actor].hero or not automation(actor):break
			target=auto_target(actor)
			if target<0:
				units[actor].swings=count-n
				break
		await resolve_attack(actor,target,false,epoch)

# Write once to the complete battle history, then mirror that exact line.
func announce(idx:int,title:String,epoch:int,detail:String="",seconds:float=1.65):
	if epoch!=generation or not is_instance_valid(arena):return
	var who=units[idx].name
	write_log("%s • %s%s"%[who,title," • "+detail if detail!="" else ""])
	if not units[idx].hero and title!="Spotted":seconds=maxf(.34,seconds*Catalogue.SPEED[Catalogue.speed])
	arena.notices.announce(who,title,detail,seconds)
	await get_tree().create_timer(seconds/Catalogue.rate(self,idx)).timeout
	if epoch==generation and is_instance_valid(arena):arena.notices.clear_ability()

func combat_note(message:String,kind:String="note"):
	write_log(message)
	if is_instance_valid(arena) and arena.is_inside_tree():
		arena.notices.post(message,kind)

func adjust(t:Dictionary,why:String,before:int,after:int)->int:
	combat_note("%s  •  %s   %d → %d"%[t.name,why,before,after])
	return after

func attack_buffs(a:Dictionary)->int:
	var sum=0
	for key in ["inspired","blessed","weakened","bane"]:
		var value=int(a.get(key,0))*(-1 if key=="weakened" else 1)
		if value and key in ["blessed","bane"]:value=rng.randi_range(1,4)*(-1 if key=="bane" else 1)
		if value:combat_note("%s  •  %s  %+d to hit"%[a.name,key.capitalize(),value])
		sum+=value
	a.inspired=0
	return sum

func effective_ac(t:Dictionary,cover:int,preview=false)->int:
	var defense=int(t.ac)-2*int(t.get("spell_slow",false))+int(t.get("flourish_ac",0))+NewPaths.shield_bonus(self,t)
	if t.get("chaos_shield",false):defense=defense+2 if preview else adjust(t,"Spectral Shield",defense,defense+2)
	if not preview and t.get("haste",false):combat_note(t.name+" • Haste +2 AC included • AC "+str(defense))
	for part in [["Cover",cover],["Guard",int(t.get("guard",0))],["Shield",5*int(t.get("shielded",false))]]:
		if part[1]:defense=defense+part[1] if preview else adjust(t,part[0]+" • AC",defense,defense+part[1])
	return defense

func visible_attack(actor:int,target:int,title:String,base:int,ranged:bool,reach:int,epoch:int,seeking=false,origin=null)->Dictionary:
	var a=units[actor]
	var t=units[target]
	var ac=effective_ac(t,cover_between(a.pos,t.pos) if ranged else 0)
	var bonus=base+attack_buffs(a)
	commit_reckless(actor)
	var why=attack_roll_reasons(actor,target,ranged,reach,false,origin)
	if a.get("innate",false) and title!="Unarmed Strike" and not title.begins_with("Flurry"):
		why.adv.append("Innate Sorcery")
	if origin==null and not ranged and flanked(actor,target):why.adv.append("Flanking")
	if await Paths.flare(self,actor,target,epoch):why.dis.append("Warding Flare")
	if epoch!=generation:return {}
	log_roll_reasons(why)
	var balanced=NewPaths.balance(self,actor,not why.adv.is_empty(),not why.dis.is_empty())
	var forced=NewPaths.portent(self,actor)
	var adv=balanced[0] and forced<0
	var dis=balanced[1] and forced<0
	Stealth.reveal_attack(self,a,title)
	Effects.clear_penalty(a,"sap")
	a.vex.erase(target)
	Paths.consume(self,a)
	Feral.consume(a,t)
	var ill_fortune_applied=false
	for attempt in 2:
		if attempt>0:forced=-1
		var d1=forced if forced>=0 else lucky_d20(actor)
		var d2=lucky_d20(actor) if adv!=dis else d1
		var die=maxi(d1,d2) if adv else mini(d1,d2)
		die=ExtendedSpecies.attack_die(self,target,die)
		ill_fortune_applied=ill_fortune_applied or t.get("ill_fortune_reroll",false)
		var crit=die==20
		if not crit and die!=1:bonus+=await Paths.bend(self,actor,target,die+bonus,ac,epoch)
		if epoch!=generation:return {}
		var hit=crit or (die!=1 and die+bonus>=ac)
		if hit and not crit:
			if await Triggers.shield(self,actor,target,title,die+bonus,ac,epoch):
				ac+=5
				hit=false
			if epoch!=generation:return {}
		var intercepted=hit and Craft.images(self,actor,target)
		if intercepted:hit=false;crit=false
		if hit and ControlMagic.helpless(t) and unit_distance(actor,target,a.pos,t.pos)<=5:crit=true
		Records.attack(a,hit,crit,die)
		var rolls="%d"%die if adv==dis else "[%d, %d] → %d"%[d1,d2,die]
		var report="%s → %s • %s • d20 %s %+d = %d vs AC %d • %s"%[a.name,t.name,title,rolls,bonus,die+bonus,ac,"IMAGE SHATTERED" if intercepted else "CRITICAL HIT" if crit else ("HIT" if hit else "MISS")]
		await wizard_attack_animation(t.pos,d1,d2,die,ac,adv,dis,hit,epoch,title+"  →  "+t.name,bonus,crit,ranged,report,intercepted)
		if epoch!=generation:return {}
		if hit or not seeking or attempt==1:
			if not hit and ill_fortune_applied:
				t.ill_fortune_reroll=true
				await ExtendedSpecies.missed(self,actor,target,epoch)
				if epoch!=generation:return {}
			else:t.erase("ill_fortune_reroll")
			return {"hit":hit,"critical":crit,"rerolled":attempt==1}
		combat_note(a.name+" • Seeking Spell • reroll")
		adv=false
		dis=false
	return {}

func fire_damage(idx:int,value:int)->int:
	return element_damage(units[idx],"fire",value)

func search_hidden():
	await Stealth.search(self)

func element_damage(t,element,value):
	if value<=0:return 0
	var defenses=t.get("defenses",[[],[],[]])
	if element=="lightning" and t.get("revised","") in ["Shambling Mound","Flesh Golem"]:
		var healed=mini(value,t.max_hp-t.hp) if not t.has("chill_until") else 0
		t.hp+=healed
		Bestiary.note(self,t,"ABSORBED","Lightning Absorption • %d HP restored."%healed,true)
		return 0
	if element in defenses[0]:return adjust(t,element+" immunity",value,0)
	var raging=t.get("rage",false) and element in AttackArt.PHYSICAL
	if t.get("rage",false) and Paths.path(t)=="Path of the Wild Heart" and element not in ["force","necrotic","psychic","radiant"]:raging=true
	var fireproof=(Heritage.drake(self,t) and Heritage.element(t)==element) or (element=="fire" and "inferno_bite" in t.get("traits_list",[]))
	if (element in AttackArt.PHYSICAL and t.has("species_incoming_weapon") and ExtendedSpecies.physical_resistance(t,t.species_incoming_weapon.magical,t.species_incoming_weapon.silvered)) or ExtendedSpecies.resists(t,element) or SpeciesCore.resistance(t,element) or NewPaths.resists(self,t,element) or Craft.resists(self,t,element) or raging or t.get("chaos_resist",false) or (fireproof and not Wild.active(t)) or Wild.resist(t,element) or Bag.resistance(t,element) or element in defenses[1]:
		value=adjust(t,("Rage • " if raging else "")+str(element)+" resistance",value,floori(value*.5))
		Effects.resisted(arena,t)
	if element in defenses[2] or t.get("chaos_plant",false) or (element=="piercing" and t.get("chaos_pierce",false)):value=adjust(t,element+" vulnerability",value,value*2)
	if element=="fire" and value>0 and t.get("revised","")=="Flesh Golem":
		t.fire_aversion=turn_stamp
		Bestiary.note(self,t,"RECOILS","Aversion to Fire • Disadvantage on attacks and ability checks through the end of its next turn.")
	return value

func movement_and_breath(u:Dictionary)->Array:
	var lines=[]
	if u.get("revised","") in Bestiary.HINTS:lines.append(Bestiary.HINTS[u.revised])
	if int(u.get("fly_speed",0))>0:lines.append("Flying speed: %d ft"%u.fly_speed)
	if u.get("breath_name","")!="":
		var parts=[str(u.breath_name)]
		if int(u.get("breath_dice",0))>0 and int(u.get("breath_sides",0))>0:
			parts.append(dice_range(int(u.breath_dice),int(u.breath_sides)))
		if int(u.get("breath_dc",0))>0:parts.append("DC %d"%u.breath_dc)
		lines.append("Breath: "+" • ".join(parts))
	return lines

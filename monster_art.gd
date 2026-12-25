extends RefCounted
# Build once per attack. Damage type governs rules, tint can also show secondary
# damage, and shape describes the means of delivery (e.g. a flaming sword).
const Weapons=preload("res://weapon_art.gd")
const PHYSICAL=["bludgeoning","slashing","piercing"]
const ELEMENTS=["acid","fire","cold","lightning","poison","radiant","psychic","necrotic","force","thunder"]
const WEAPON_TYPES={
	"piercing":"arrow|bow|javelin|spear|trident|swordfish|rapier|shortsword|dagger|knife|sting|dart|bite|teeth|fang|thorn|gore|beak|peck|needle|harpoon|pike|lance|clamp|mandible|tusk|quill|horn|talon|proboscis|morningstar|fork|shiv|spike|pick|dirk|barb|spine|shot|pistol|musket",
	"slashing":"sword|axe|glaive|slash|claw|scimitar|blade|sickle|saber|sabre|razor|cleaver|rend|shred|scythe|whip|lash|rake|halberd|cut|swipe|falchion|khopesh|katar"
}
const ELEMENT_WORDS={
	"acid":"acid|corrosi|dissolv|vitriol",
	"lightning":"lightning|electric|shocking|spark|jolt|charged|thunderbolt",
	"cold":"frost|ice |ice-|icy|cold|rime |freez|frozen|snow|icicle|glacial|chill|winter|wintry|north wind",
	"poison":"poison|toxi|noxious|venom|plague|spore|diseas|rotting breath|swarming insects|ink |cloudkill|pollen",
	"fire":"fire|flam|ember|burn|magma|molten|scorch|blaz|lava|cinder|searing|heat|fiery|hellish|inferno|singe|ignit|incendiary",
	"necrotic":"necrotic|dark bolt|shadow|death|grave|rot|wither|enervat|spectral|drain|umbral|void|blight|decay|unholy|siphon|nightmare|ghostly",
	"radiant":"radiant|holy|sacred|sun|moon|guiding|divine|celestial|light |of light|judgment|dawn|solar|lunar|star",
	"psychic":"psychic|mind|dream|madden|psion|horror|terrifying|confusion|mockery|whisper|phrenic|hex|curse|gaze|dread|charm|fear|choir",
	"thunder":"thunder|concussive|sonic|scream|screech|shatter|howl|deafening|roar|shriek|cacophony|echo",
	"force":"force|arcane|eldritch|magic missile|energy|rune|warping|gravity|pulse|blast|bolt|ray"
}
# Native module templates share the short action label "Strike".
const STRIKES={
	"Amber Golem":"Slam","Animated Armor":"Slam","Arcanaloth":"Claw","Baba Lysaga":"Staff",
	"Barovian Witch":"Dagger","Berserker":"Greataxe","Creeping Hut":"Root","Cult Fanatic":"Dagger",
	"Dretch":"Claws","Druid":"Quarterstaff","Exethanter":"Chilling Touch","Flameskull":"Fiery Bite",
	"Flesh Golem":"Slam","Gargoyle":"Claws","Ghast":"Claws","Guard":"Spear","Izek Strazni":"Battleaxe",
	"Kiril":"Claws","Lorghoth":"Vine Lash","Mad Mage":"Staff","Mongrelfolk":"Claws","Needle Blight":"Claws",
	"Night Hag":"Claws","Phantom Warrior":"Spectral Sword","Rahadin":"Scimitar","Revenant":"Fist",
	"Roc":"Talons","Scarecrow":"Claws","Shadow":"Strength Drain","Specter":"Life Drain",
	"Strahd Zombie":"Slam","Strahd von Zarovich":"Draining Claw","The Abbot":"Radiant Mace",
	"Twig Blight":"Claws","Vampire Spawn":"Claw","Vine Blight":"Tendril","Vrock":"Beak",
	"Werewolf":"Claws","Wintersplinter":"Slam"
}
static func has_word(s,terms):
	for part in terms.split("|"):
		if part in s:return true
	return false

static func infer(s,table):
	for key in table:
		if has_word(s,table[key]):return key
	return ""

static func source_info(source,title,mode):
	for list in ["actions","traits"]:
		for action in source.get(list,[]):
			if action.name!=title:continue
			var desc=str(action.get("desc","")).to_lower()
			var data={"type":"","extra":"","spell":"spell attack" in desc,"desc":desc}
			for row in action.get("attacks",[]):
				if mode=="ranged" and not row.get("range") and action.attacks.size()>1:continue
				if mode=="melee" and not row.get("reach") and action.attacks.size()>1:continue
				data.type=str(row.get("damage_type",""))
				data.extra=str(row.get("extra_damage_type",""))
				data.spell=data.spell or row.get("attack_type")=="SPELL"
				break
			var at=desc.length()
			for element in ELEMENTS+PHYSICAL:
				var where=desc.find(element+" damage")
				if where>=0 and where<at:
					if data.type not in ELEMENTS+PHYSICAL:data.type=element
					elif element!=data.type and data.extra not in ELEMENTS:data.extra=element
					at=where
			return data
	return {}

static func shape(s,mode,element,spell):
	if mode=="breath":return "breath"
	if has_word(s,"water bolt|holy fire bolt"):return "bolt"
	if s.strip_edges() in ["fireball","delayed blast fireball","alchemical fireball"]:return "fireball"
	if has_word(s,"wall |blade barrier"):return "wall"
	if has_word(s,"shards of ice|spiteful hail"):return "rain"
	if has_word(s,"deafening boom|horn blast|croak|killing joke"):return "sound"
	if has_word(s,"dust devil|cyclone|sirocco|singularity"):return "vortex"
	if has_word(s,"harrowing|mind spike|heat metal|weird |presage |imprison|conjure celestial|baleful command|visions|soul wrack"):return "rune"
	if has_word(s,"gout of|thorn spray|bile spray|control water|scald "):return "spray"
	if has_word(s,"earthstrike|pillar of |eye flare|holy fire |divine wrath"):return "pillar"
	if has_word(s,"bursting pod|explosive core"):return "flask"
	if has_word(s,"leaves |thorn burst|filaments"):return "lash" if "filament" in s else "volley"
	if has_word(s,"ink cloud|fiery sands|drought"):return "cloud"
	if has_word(s,"hungry|hungering serpents|biting arms"):return "bite"
	if has_word(s,"wrap up|drag through"):return "lash"
	if has_word(s,"mocking slap|hungering strike|tooth-rattling pound"):return "fist"
	if has_word(s,"wallowing rampage|vanishing tantrum"):return "stomp"
	if has_word(s,"air weapons|reflective carapace|deflect missile|artistic flourish"):return "blade"
	if has_word(s,"grasping hands|heated body|fire hazard|heated body|chemical burn|molten shell|acidic coating|singe "):return "touch"
	if has_word(s,"magma ball|spurt magma|ink splash|acid splash|lantern splash"):return "glob"
	if has_word(s,"web| net |net cannon|snare|lasso|entangling rope"):return "web"
	if has_word(s,"gaze|glare|stare|glance|visage|extract eye|freezing eye"):return "eye"
	if has_word(s,"swarm|insect|vermin|infestation|spirit guardians") and not "meteor" in s:return "swarm"
	if has_word(s,"thorn burst|needle volley|volley|barrage|flurry|shrapnel|hail of|quills|throw leaves|hurl thorns|shard spray"):return "volley"
	if has_word(s,"grasping thorns|roots|briar|black tentacles|rock spire|reaching phantasms"):return "roots"
	if has_word(s,"screech|noise|hoot|song|mock|thunderwave|scream|word |screaming |chortle|chitter|thrum|shriek|melody|roar|howl|yowl|wail|chorus|voice|yawp|bell |bellow|refrain|tune|whisper|choir|sonic|resonat|cacophony|thunder clap|ululations|trill|bleat|horn of blasting| lament|moan|discord|bray|yip") and not has_word(s,"flail|blade|sword|ray"):return "sound"
	if has_word(s,"drain|siphon|absorb|thirst|consume memories|trap life|steal joy|kiss") and not has_word(s,"fist|claw|hair"):return "drain"
	if has_word(s,"lash|whip|tendril|tentacle|tail|tongue|chain|pseudopod|constrict|filament|hair|thread|strangle|hooked wire| vine|swingline|antennae|razor line|embrace") and not has_word(s,"divine|slash|tail spike|chain lightning|whip-claw|flail"):return "lash"
	if has_word(s,"swallow|devour|gnash|fang|bite|teeth|maw-|maw |gorge|ingest|mandible|hungr") and not has_word(s,"claw|disgorge"):return "bite"
	if has_word(s,"beak|peck|pincer"):return "beak"
	if has_word(s,"claw|rend |talon|scratch|rake|shred|gouge|swipe"):return "claw"
	if has_word(s,"horn|tusk|gore|headbutt|head smash|head bash|head slam| ram ") and not has_word(s,"thorn|horn bolt|blast"):return "gore"
	if has_word(s," arrow|bow |bow barrage|bow attack|bow shot|hunter's aim|deadly precision"):return "arrow"
	if has_word(s,"hammer|maul|club|mace|cudgel|staff|scepter|gada|nabboot|aklys|bashing rod|stick |barstool|branch|paddles"):return "club"
	if has_word(s,"flail|morningstar|censer"):return "flail"
	if has_word(s,"axe|ax arm|halberd|cleaver|pick |bill hook"):return "axe"
	if has_word(s,"shield|bash |spiked wheel|disk blade"):return "shield"
	if has_word(s,"hoof|hooves|kick|stomp|foreleg|leg |legs |trample|wing buffet|wing slap"):return "stomp"
	if has_word(s,"fist|slam|unarmed|punch|slap|knuckles|gauntlet|crush|smash|crushing hand|tankard"):return "fist"
	if has_word(s,"spear|harpoon|javelin|trident| pike |lance |fork |assegai|polearm") and not "mind spear" in s:return "spear"
	if has_word(s,"dagger|shiv|knife|dirk|rapier|mambele|jambiya|chisel|jab |pierce|stabbing"):return "knife"
	if has_word(s,"sword|scimitar|glaive|sickle|sabre|saber|blade|cut |slash|scythe|razor|khopesh|falchion|crystal edge|saw |parry"):return "blade"
	if has_word(s,"spine|quill|dart|needle|thorn|shard|icicle|blowgun|spike|stinger|sting |stings|barb |proboscis|spur |skewer|spiny |spined |sharp") and not has_word(s,"lightning dart|mind spike"):return "spike"
	if has_word(s,"boulder|rock |stone |stones |sling|snowball|throw debris|trash lob|telekinetic throw|hurl object|spare part|pinecone|improvised|broken branch|sack of coins|snack|pumpkin head"):return "rock"
	if has_word(s,"pistol|musket|steel shot|bullet"):return "shot"
	if has_word(s,"vial|flask|concoction|bomb |bursting pod"):return "flask"
	if has_word(s,"touch|grasp|grab |seize|smother|attach |hands |envelop|engulf"):return "touch"
	if has_word(s,"spit|lob |glob|mucus|bile|slime|nodule|ink |ink'|milk|paste|splash|throw |vomit|hurl sap|hurl tar|mud ball|ooz|spew|ichor|bog |disgorge|vile |blood ball") and not "throw lightning" in s:return "glob"
	if has_word(s,"sacred flame|flame strike|column|moonbeam|lunar beam|from heaven|light of judgment|divine radiance|call lightning|lightning strike|hellish rebuke|light of dawn|geyser|lunarbeam"):return "pillar"
	if has_word(s,"storm of|ice storm|meteor|bombardment|fire storm|lightning storm|ash storm|hail |shards of ice"):return "rain"
	
	if has_word(s,"cloud|spore|gas |musk|pollen|vapors|stench|dust |gravedust|mist |haboob|infectious"):return "cloud"
	if has_word(s,"spray|breath|cone |steam |wave |gale |tsunami|gust|flood|scalding stream|fumarole|wash "):return "spray"
	if has_word(s,"wind|whirl|vortex|maelstrom|cyclone|dust devil|twirl|tempest"):return "vortex"
	if element=="lightning" or has_word(s,"lightning|electric| jolt |shock |thunderbolt"):return "lightning"
	if has_word(s,"ray |beam|jet |disintegrate|finger of death|stream|stroke|line of"):return "beam"
	if has_word(s,"hex |curse|mockery|visions|geas |phantasm|dream|madness|blight |harm |torment|terror|nightmares|haunt|pain |contagion|fear|enchant|confus|consume |mark |mind |bewitch|sleep |hate |insanity|visage|alter fate"):return "rune"
	if has_word(s,"pulse|quake|shatter|burst|nova |aura|ring of|circle of|surge |thunder|blast of|shockwave|explosion|nimbus|discharge|detonate|form "):return "pulse"
	if mode=="melee" and not spell and element in PHYSICAL:return {"piercing":"spike","slashing":"claw","bludgeoning":"fist"}[element]
	if mode=="ranged" and not spell and element in PHYSICAL:return {"piercing":"spike","slashing":"blade","bludgeoning":"rock"}[element]
	return "bolt"

static func profile(title:String,mode:String,source:Dictionary={},kind:String="",power_type:String="")->Dictionary:
	var attr=source_info(source,title,mode)
	var display=STRIKES.get(kind,title) if title=="Strike" and source.is_empty() else title
	var s=" "+str(display).to_lower().strip_edges()+" "
	var named=infer(s,ELEMENT_WORDS)
	var element=attr.get("type","")
	if power_type in ELEMENTS+PHYSICAL:element=power_type
	if element not in ELEMENTS+PHYSICAL:
		element=infer(s,WEAPON_TYPES)
		if mode in ["power","breath"] or attr.get("spell",false) or element=="" and named!="":element=named
		if element=="":element="force" if mode in ["power","breath"] else "bludgeoning"
	if kind=="Giant Inferno Spider" and title=="Flaming Bite":element="piercing"
	if mode=="power" and power_type in ["slow","sap"]:
		if has_word(s,"thorn|web"):element="piercing"
		if "root" in s:element="bludgeoning"
		if "grave chill" in s:element="necrotic"
		if "screech" in s:element="thunder"
		if "hex" in s:element="necrotic"
	var form=shape(s,mode,element,attr.get("spell",false))
	var tint=element if element in ELEMENTS else (attr.extra if attr.get("extra","") in ELEMENTS else named)
	if has_word(s,"blood|sanguine") and not "freezing" in s:tint="blood"
	elif has_word(s,"water|tidal|tsunami|ocean|torrential|flood|steam|scald"):tint="water"
	elif has_word(s,"coin |midas|golden"):tint="gold"
	elif has_word(s,"root|vine |thorn|leaf|leaves|briar|nature's") and tint=="":tint="nature"
	elif has_word(s,"wind |gale|whirlwind|gust ") and not tint in ["cold","lightning"]:tint="wind"
	elif "ink " in s:tint="ink"
	elif "disintegrat" in s:tint="acid"
	if form=="web" and not tint in ["fire","lightning","poison"]:tint="web"
	if form=="drain" and tint=="":tint="necrotic"
	if form=="sound" and tint=="":tint="thunder"
	if form=="eye" and tint=="":tint="psychic"
	if form=="roots" and tint=="":tint="nature"
	if tint=="" and form=="glob":tint="sap"
	if "flame bolt" in s or "fire bolt" in s:tint="fire"
	if s==" web ":tint="web"
	if tint=="":tint="steel"
	var look=Weapons.skin(display,form)
	if look=="crossbow" and s==" light crossbow " and tint=="radiant" and attr.get("extra","")!="radiant":tint="steel"
	if look=="morningstar" and tint=="radiant" and attr.get("extra","")!="radiant":tint="steel"
	if look=="spectral sword":tint="force"
	return {"form":form,"tint":tint,"element":element,"title":title,"display":display,"skin":look,"mode":mode,"spell":attr.get("spell",false)}

static func sound(p):
	if p.get("skin","")=="spectral sword":return "spell"
	if p.get("skin","")=="fist":return "swing"
	if p.form=="fireball":return "fireball"
	if p.form=="web":return "burning_web" if p.tint=="fire" else "entangle"
	if p.form=="arrow":return "arrow"
	if p.mode=="melee" and p.form in ["fist","claw","knife","gore","stomp","beak","blade","club","spear","bite","axe","shield","lash","flail"]:return "swing"
	if p.form=="roots":return "entangle"
	if p.form=="sound":return "thunderwave"
	match p.tint:
		"fire":return "fire_breath" if p.mode=="breath" else ("scorching_ray" if p.form=="beam" else "fire_bolt")
		"lightning":return "lightning_breath" if p.mode=="breath" else "shocking_grasp"
		"cold":return "ray_of_frost"
		"acid","poison":return "poison_breath"
		"thunder":return "shatter"
		"force":return "magic_missile"
	if p.form in ["knife","rock","spike","blade","club","spear","axe","shot","flask","volley"]:return "throw"
	return "spell"

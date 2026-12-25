extends RefCounted

# The inspection uses a disposable snapshot. Never equip an item on the real
# hero to compute a preview, trigger reactions or expire a spell.
const ARMOR={
	"Chain mail":"Heavy armor   •   16 AC, no Dexterity bonus",
	"Chain Shirt":"Medium armor   •   13 + DEX (maximum +2)",
	"Studded leather":"Light armor   •   12 + DEX",
	"Leather armor":"Light armor   •   11 + DEX",
	"Shield":"Off hand   •   +2 AC while equipped"
}
const SPECIAL={
	"Shortsword +1":"Finesse   •   +1 to hit and damage included",
	"Silvered Shortsword":"Finesse   •   +1d4 piercing against werewolves",
	"Gulthias Battleaxe":"+1 included   •   +1d8 slashing against plants",
	"Blood Spear":"+2 included   •   A kill grants 2d6 temporary HP",
	"Gulthias Staff":"First damaging hit heals up to 1d6 HP per battle",
	"Staff of Frost":"Resist cold   •   +1d6 cold damage on a hit"
}
const EXPLORER="Torches grant +1 Investigation on room searches. At exposed camps, a rope and tarp screen the fire and lower the night event chance by 10 percentage points. One conscious carrier covers the party. Extra packs do not stack."
const MISC={
	"Spellbook":"Your collection of arcane notes and spells.",
	"Arcane focus":"A conduit for arcane spellcasting.",
	"Travel boots":"Sturdy walking boots.",
	"20 arrows":"A full quiver of arrows.",
	"Silver tableware":"Tarnished silver worth 50 GP at a merchant.",
	"Recovered spellbook":"A spellbook recovered from the brewery."
}

static func category(g,item):
	if item in g.WEAPONS or item in g.Bag.WEAPON_DICE:return "Main hand"
	if item=="Shield":return "Off hand"
	if item in ARMOR:return "Armor"
	if item in g.Bag.ITEMS:return g.Bag.ITEMS[item][0]
	return ""

static func description(g,item):
	if item==g.Carry.PACK:return EXPLORER
	if item in ARMOR:return ARMOR[item]
	if item in SPECIAL:return SPECIAL[item]
	if item in MISC:return MISC[item]
	if item in g.Bag.ITEMS:return g.Bag.ITEMS[item][2]
	return "Trade goods" if item in g.SALE_VALUES else "Adventuring gear"

static func base_type(g,item,ranged):
	if item in ["Warhammer","Club","Quarterstaff","Gulthias Staff","Staff of Frost"]:return "bludgeoning"
	return g.AttackArt.profile(item,"ranged" if ranged else "melee").element

static func wield(g,h):
	var w=g.gear_weapon(h)
	w.element=base_type(g,w.name,h.ranged)
	w=g.Craft.held_weapon(g,h,w)
	var minimum=w.dice
	var traits=[]
	if h.get("rage",false) and not h.ranged:
		var rage=3 if h.level>=9 else 2
		w.damage+=rage
		traits.append("Rage +%d included"%rage)
	if w.name in g.TWO_HANDED:
		traits.append("Two-handed")
		if h.get("style","")=="Great Weapon Fighting" and w.name in ["Greatsword","Greataxe"]:
			minimum*=3
			traits.append("Minimum 3 per die")
	elif w.name in ["Quarterstaff","Warhammer"]:traits.append("Versatile • "+("one hand" if h.equipment["Off hand"] else "two hands"))
	elif w.name in ["Javelin","Handaxe"]:traits.append("Thrown")
	elif w.name in ["Shortsword","Scimitar","Rapier","Dagger","Whip"]:traits.append("Finesse")
	elif w.name not in SPECIAL:traits.append("One-handed")
	if w.name=="Whip":traits.append("Reach • 10 ft")
	if h.ranged:traits.append("%d/%d ft"%[w.normal,w.long])
	if w.name in SPECIAL:traits.append(SPECIAL[w.name])
	var low=maxi(0,minimum+w.damage)
	var high=maxi(0,w.dice*w.sides+w.damage)
	var expr="%dd%d"%[w.dice,w.sides]+(g.signed(w.damage) if w.damage else "") if w.dice else str(w.damage)
	var text="%s %s (%d–%d)   •   %+d to hit"%[expr,w.element,low,high,w.bonus]
	var extra=0
	# Keep a permanent damage rider in the range comparison. Conditional
	# targets and resource spends are described separately from a normal hit.
	if w.name=="Staff of Frost":extra=1
	if h.has("true_strike") and h.level>=5:
		var count=2 if h.level>=11 else 1
		extra+=count
		traits.append("True Strike +%dd6 radiant"%count)
	return {"text":text,"traits":"   ·   ".join(traits),"hit":w.bonus,"low":low+extra,"high":high+6*extra,"weapon":w}

static func snapshot(g,h,battle,item="",slot=""):
	var a=h.duplicate()
	a.equipment=h.equipment.duplicate()
	a.stats=h.get("wild_base",{}).get("stats",h.stats)
	a.erase("wild_form")
	if slot!="":
		a.equipment[slot]=item
		if slot=="Main hand" and g.Relics.base(item) in g.TWO_HANDED:a.equipment["Off hand"]=""
	a.ranged=a.equipment["Main hand"] in g.RANGED_GEAR
	g.gear_ac(a,battle)
	return a

static func card(g,h,item,slot):
	var info={"name":item if item else "Empty slot","weight":g.Bag.weight(g,item),"text":"","traits":""}
	if slot=="Main hand":
		info.merge(wield(g,h),true)
		if not item:info.name="Unarmed strike"
	elif slot in ["Off hand","Armor"]:
		info.name=item if item else ("Unarmored" if slot=="Armor" else "Free hand")
		info.text="AC %d   •   %s"%[h.ac,ARMOR.get(item,"No "+slot.to_lower()+" equipped")]
		var traits=[]
		if g.Relics.base(h.equipment["Off hand"])=="Shield" and slot!="Off hand":traits.append("Shield +2")
		if h.equipment.Armor and (h.get("class","")=="Fighter" or h.get("style","")=="Defense"):traits.append("Defense +1")
		if h.equipment.Armor=="" and (h.get("mage_armor",false) or h.get("field_armor",false)):traits.append("Mage Armor")
		if g.Bag.ac(h):traits.append("Magic items +%d"%g.Bag.ac(h))
		if h.get("haste",false):traits.append("Haste +2")
		info.traits="   ·   ".join(traits)
	else:info.text=description(g,item)
	return info

static func view(g,h,item,backpack,battle):
	var slot=category(g,item)
	var compare=backpack and slot in ["Main hand","Armor","Off hand"]
	var before=snapshot(g,h,battle)
	var after=snapshot(g,h,battle,item,slot) if compare else before
	var own=card(g,after,item,slot)
	var result={"chosen":own,"current":{},"change":"","warning":false}
	if not compare:return result
	var old=card(g,before,before.equipment.get(slot,""),slot)
	result.current=old
	if not g.Wild.trained(h,item):
		result.change="This character lacks the training to equip "+item+"."
		result.warning=true
		return result
	if slot=="Off hand" and g.Relics.base(before.equipment["Main hand"]) in g.TWO_HANDED:
		result.chosen.text=ARMOR[item]
		result.change="Stow the two-handed weapon before equipping a shield."
		result.warning=true
		return result
	var parts=[]
	if slot=="Main hand":
		parts.append("Damage %d–%d → %d–%d"%[old.low,old.high,own.low,own.high])
		parts.append("Hit %+d → %+d"%[old.hit,own.hit])
	if after.ac!=before.ac or slot!="Main hand":
		parts.append("AC %d → %d (%+d)"%[before.ac,after.ac,after.ac-before.ac])
	if g.Relics.base(before.equipment["Off hand"])=="Shield" and not after.equipment["Off hand"]:parts.append("Stows shield")
	if slot=="Off hand" and after.equipment["Main hand"]=="Quarterstaff":
		var x=wield(g,before)
		var y=wield(g,after)
		if x.high!=y.high:parts.append("Staff %d–%d → %d–%d"%[x.low,x.high,y.low,y.high])
	if slot=="Armor" and (before.get("field_armor",false) or before.get("mage_armor",false)):parts.append("Ends Mage Armor")
	result.change="   •   ".join(parts)
	return result

static func heading(info):
	return "%s   ·   %.1f lb"%[info.name,info.weight]

static func tip(data):
	var body=data.chosen.text
	if body==EXPLORER:body=body.replace(". At",".\nAt").replace(". One",".\nOne")
	var lines=[heading(data.chosen),body]
	if data.chosen.traits:lines.append(data.chosen.traits)
	if data.current:
		lines.append("\nEquipped   •   "+heading(data.current))
		lines.append(data.current.text)
		if data.current.traits:lines.append(data.current.traits)
		lines.append(data.change)
	return "\n".join(lines)

static func generic(g,item):
	if not item:return ""
	if category(g,item)=="Main hand":
		var h={"class":"Fighter","level":1,"stats":[10,10,10,10,10,10],"equipment":{"Main hand":item,"Off hand":""},"ranged":item in g.RANGED_GEAR}
		var w=wield(g,h)
		var formula="%dd%d"%[w.weapon.dice,w.weapon.sides]+(g.signed(w.weapon.damage) if w.weapon.damage else "")
		return "%s   •   %s %s   •   %.1f lb\n%s"%[item,formula,w.weapon.element,g.Bag.weight(g,item),w.traits]
	return "%s   •   %.1f lb\n%s"%[item,g.Bag.weight(g,item),description(g,item)]

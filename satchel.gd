extends RefCounted

# The same equipped and packed strings travel with the hero into combat.
# Slot, weight, tooltip. Adapted effects intentionally fit a single item slot.
static var ITEMS={
	"Cloak of Protection":["Cloak",1.0,"+1 AC and +1 to combat saving throws."],
	"Chain Shirt":["Armor",20.0,"Medium armor. AC 13 plus Dexterity, capped at +2."],
	"Silvered Shortsword":["Main hand",2.0,"1d6 piercing. Finesse. Deals an extra 1d4 against werewolves."],
	"Blood Spear":["Main hand",3.0,"1d6 piercing, +2 to hit and damage. A killing blow grants 2d6 temporary HP."],
	"Gulthias Staff":["Main hand",4.0,"1d6 bludgeoning. The first damaging strike each battle heals up to 1d6 HP, limited by damage dealt."],
	"Staff of Frost":["Main hand",4.0,"1d6 bludgeoning. Resist cold while wielding it. Melee hits add 1d6 cold."],
	"Icon of Ravenloft":["Amulet",2.0,"Attacks by undead against the wearer or an ally within 30 feet of the conscious wearer have disadvantage."],
	"Shortsword +1":["Main hand",2.0,"1d6 piercing. Finesse. +1 to hit and damage."],
	"Gulthias Battleaxe":["Main hand",4.0,"1d8 slashing. +1 to hit and damage. An extra 1d8 against plants."],
	"Ferryman’s Knot":["Amulet",0.2,"Take 3 temporary HP into battle. Temporary HP do not stack."],
	"Ring of the Quiet Choir":["Ring 1",0.1,"+1 on combat saving throws."],
	"Cinder Mantle":["Cloak",2.0,"Resistance to fire damage while worn."],
	"Northglass Ring":["Ring 1",0.1,"+1 AC and cold resistance."],
	"Potion of Healing":["",0.5,"Restore 2d4 + 2 HP, up to your current maximum."],
	"Potion of Vitality":["",0.5,"End poison and exhaustion. Maximize Hit Dice for 24 hours."],
	"Potion of Invisibility":["",0.5,"Invisible for 1 hour or until you attack, deal damage or cast."],
	"20 arrows":["",1.0,"A quiver of arrows."],
	"Travel boots":["Footwear",2.0,"A well-worn pair of walking boots."]
}
# Weights for provisions, adventure finds and merchant stock outside the core gear list.
const SUPPLIES={
	"Torch":1.0,"Ration":2.0,"Rope":5.0,"Crowbar":5.0,"Lantern":2.0,"Oil":1.0,
	"Healer’s kit":3.0,"Chalk":0.1,"Tinderbox":1.0,"Mess kit":1.0,"Alchemist’s fire":1.0,
	"Bullseye lantern":2.0,"Thieves’ tools":1.0,"Yellow spellbook":3.0,"Recovered spellbook":3.0,
	"Gertruda's doll":0.5,"Silver tableware":5.0,"Wolf pelt":3.0,"Owlbear feather":0.1,
	"Rat tail":0.1,"Centipede chitin":0.5,"Spider silk":0.5,"Inferno silk":0.5
}
const WEAPON_DICE={"Gulthias Staff":6,"Staff of Frost":6,"Blood Spear":6,"Shortsword +1":6,"Silvered Shortsword":6,"Gulthias Battleaxe":8}
const PLUS={"Blood Spear":2,"Shortsword +1":1,"Gulthias Battleaxe":1}
const GOLD=Color("#f0d094")
const MINT=Color("#93dfbc")
const PALE=Color("#e1e1d3")

static func available(g,id):
	if id not in g.active_module().get("caches",{}) or g.DM.locked(g) or g.flag("cache_"+id):return false
	if g.world_mode():
		if g.campaign.location!=id:return false
	elif not g.Routes.active(g) or g.Routes.current(g)!=id:return false
	var flag=g.active_module().caches[id][1]
	return flag=="" or g.flag(flag)
static func offer(g,page,id):
	if available(g,id):g.adventure_choice(page,g.active_module().caches[id][2],take.bind(g,id))
static func take(g,id):
	if not available(g,id) or not g.party_conscious():return
	var item=g.active_module().caches[id][0]
	var h=g.Carry.assign_item(g,item)
	if not h:
		g.Carry.warn(g,"No one can carry "+item+" (%.1f lb). Free some space and collect it here."%weight(g,item))
		return
	g.set_flag("cache_"+id)
	g.note(g.active_module().caches[id][3]+"\n"+h.name+" takes the "+item+". "+ITEMS.get(item,["",0,""])[2])
	g.checkpoint()
	g.show_exploration()
	if preload("res://overworld/relics.gd").unique(item):preload("res://overworld/relics.gd").award_panel(g,[item],h.name+" takes "+item+".")

static func worn(u,item):
	return not u.has("wild_form") and u.get("equipment",{}).values().any(func(n):return preload("res://delve/loot.gd").base(n)==item)
static func ac(u):
	return int(worn(u,"Cloak of Protection"))+int(worn(u,"Northglass Ring"))+preload("res://overworld/relics.gd").bonus(u,"ac")
static func save_bonus(u):
	return int(worn(u,"Cloak of Protection"))+int(worn(u,"Ring of the Quiet Choir"))+preload("res://overworld/relics.gd").bonus(u,"save")
static func covered(g,a,t):
	if not t.hero or a.hero or "undead" not in a.race.to_lower():return false
	for h in g.units:
		if h.hero and h.hp>0 and worn(h,"Icon of Ravenloft") and g.distance_ft(h.pos,t.pos)<=30:return true
	return false
static func resistance(t,kind):
	if preload("res://overworld/relics.gd").resist(t,kind):return true
	if kind=="fire":return worn(t,"Cinder Mantle")
	if kind=="cold":return worn(t,"Northglass Ring") or worn(t,"Staff of Frost")
	return false
static func rider(g,a,t,weapon,parts=null,crit=false,pool=null):
	if not a.hero:return 0
	var kind=t.get("kind","")
	var extra=0
	var element="piercing"
	if weapon=="Silvered Shortsword" and kind in ["Kiril","Werewolf"]:extra=g.Magic.dice(g,2 if crit else 1,4,pool)
	if weapon=="Gulthias Battleaxe" and ("plant" in t.race.to_lower() or "Blight" in kind or kind=="Wintersplinter"):
		extra=g.Magic.dice(g,2 if crit else 1,8,pool)
		element="slashing"
	if weapon=="Staff of Frost":
		extra=g.Magic.dice(g,2 if crit else 1,6,pool)
		element="cold"
	if extra==0:return 0
	g.combat_note("%s • +%d %s damage"%[weapon,extra,element],"damage")
	return g.Impact.part(g,t,parts,element,extra)
static func on_hit(g,a,t,weapon,loss):
	preload("res://overworld/relics.gd").on_hit(g,a,t,loss)
	if not a.hero or t.hero or loss<=0:return
	if weapon=="Blood Spear" and t.hp==0:
		var hp=g.rng.randi_range(1,6)+g.rng.randi_range(1,6)
		a.buffer=g.adjust(a,"Blood Spear • temporary HP",a.get("buffer",0),maxi(a.get("buffer",0),hp))
		g.combat_note("%s • Blood Spear rolled %d temporary HP. Current total %d."%[a.name,hp,a.buffer],"status")
	if weapon=="Gulthias Staff" and not a.get("staff_fed",false):
		a.staff_fed=true
		var hp=mini(a.max_hp-a.hp,mini(loss,g.rng.randi_range(1,6)))
		a.hp+=hp
		g.Records.heal(a,a,hp)
		g.combat_note("%s • Gulthias Staff restores %d HP."%[a.name,hp],"status")

static func slot(g,h,item):
	if not g.Wild.trained(h,item):return ""
	if item in ITEMS:
		var dest=ITEMS[item][0]
		if dest=="Ring 1" and h.equipment.get("Ring 1","")!="" and h.equipment.get("Ring 2","")=="":return "Ring 2"
		return dest
	if item in g.WEAPONS:return "Main hand"
	if item=="Shield":return "Off hand"
	if item in ["Chain mail","Leather armor","Studded leather"]:return "Armor"
	return ""

static func entries(h):
	var rows=[]
	for k in h.equipment:
		if h.equipment[k]!="":rows.append([h.equipment[k],k,1])
	var pack={}
	for name_ in h.pack:pack[name_]=pack.get(name_,0)+1
	var names=pack.keys()
	names.sort()
	for name_ in names:rows.append([name_,"",pack[name_]])
	return rows
static func weight(g,item):
	return ITEMS[item][1] if item in ITEMS else float(g.ITEM_WEIGHTS.get(item,SUPPLIES.get(item,1.0))) if item else 0.0
static func cell(g,box,s,width,ink):
	var l=g.label(box,s,15,ink)
	l.custom_minimum_size.x=width
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL if width==168 else Control.SIZE_FILL
	l.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_PASS
	return l
static func action(g,row,word,call,tip):
	var b=g.button(row,word,call)
	b.add_theme_font_size_override("font_size",14)
	b.custom_minimum_size.y=25
	b.focus_mode=Control.FOCUS_ALL
	b.tooltip_text=tip
	return b
static func draw_list(g,parent,h,dialog=null,adventure=false,index=-1):
	var view=preload("res://party_inventory.gd").new()
	parent.add_child(view)
	view.setup(g,h,dialog,adventure,index)

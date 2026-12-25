extends RefCounted
const New=preload("res://new_paths.gd")

const PAIRS=[
["Champion","Battle Master","Samurai"],["Evoker","Abjurer","Diviner"],["Hunter","Gloom Stalker","Fey Wanderer"],["Thief","Assassin","Swashbuckler","Scout"],
["Path of the Berserker","Path of the Wild Heart","Path of the Zealot"],["College of Lore","College of Valor","College of Swords"],["Life Domain","Light Domain","War Domain"],
["Circle of the Land","Circle of the Moon","Circle of Dreams"],["Warrior of the Open Hand","Warrior of Shadow","Warrior of Mercy"],
["Oath of Devotion","Oath of Vengeance","Oath of the Ancients"],["Draconic Sorcery","Wild Magic Sorcery","Clockwork Sorcery"],["Fiend Patron","Great Old One Patron","Celestial Patron"]]
const HELP={
"Swashbuckler":"Legacy Swashbuckler • Level 3: CHA to initiative, isolated duels qualify for Sneak Attack, and melee attacks prevent that foe’s opportunity attacks for the rest of your turn. Level 9: Panache (combat taunt).",
"Abjurer":"Arcane Ward • Your first leveled abjuration creates a ward equal to twice your Wizard level plus INT. Later casts restore twice the spell level.",
"Gloom Stalker":"Dread Ambusher • Add Wisdom to initiative, gain 10 ft on turn one and add 2d6 psychic on a weapon hit once per turn, Wisdom uses per long rest.",
"Assassin":"Assassinate • Advantage on initiative and first-round attacks against creatures yet to act. A first-round Sneak Attack adds your Rogue level.",
"Path of the Wild Heart":"Bear rage • Resist all damage except force, necrotic, psychic and radiant while raging.",
"College of Lore":"Cutting Words • Spend a reaction and Inspiration to reduce a nearby foe’s attack total.",
"College of Valor":"Combat Inspiration • Inspiring a teammate also grants a defensive bonus. Gain Extra Attack at level 6.",
"Light Domain":"Warding Flare • Use a reaction to impose disadvantage on a visible attacker within 30 ft. Wisdom uses per long rest.",
"Warrior of Shadow":"Shadow Arts • Cast Darkness for 1 Focus. At level 6 use Shadow Step as a bonus action to teleport between obscured squares and gain advantage.",
"Oath of Vengeance":"Vow of Enmity • As part of your attack, mark a visible foe within 30 ft to gain advantage against them for 10 rounds. Two uses per long rest.",
"Wild Magic Sorcery":"Roll for surges after slotted spells. Tides of Chaos grants advantage and guarantees a surge on your next slotted spell. Bend Luck at level 6.",
"Great Old One Patron":"Psychic Spells • Toggle psychic damage for damaging Warlock spells. Mind magic can get through elemental defenses."}
static func path(h):return h.get("subclass","")
static func notes(g,i):
	var out=[]
	for n in PAIRS[i]:out.append(n+" • "+New.HELP.get(n,HELP.get(n,g.Kit.NOTES[i])))
	return "\n".join(out)
static func reset(h):
	for f in ["breaths","tides_spent","tides","vows","ward","ambush","flare","surge_return"]:h.erase(f)
static func sync(h,u):
	New.sync(h,u)
	for f in ["breaths","tides_spent","vows","ward","ambush","flare","psychic","surge_return","feline_spent"]:
		if u.has(f):h[f]=u[f]
		else:h.erase(f)
static func ward(g,h,n,lv):
	New.spell_cast(g,h,n,lv)
	if path(h)!="Abjurer" or lv<=0 or g.Magic.ALL[n].school!="abjuration":return
	var cap=2*h.level+g.mod(h.stats[3])
	h.ward=mini(cap,h.ward+lv*2) if h.has("ward") else cap
	g.combat_note(h.name+" • Arcane Ward • "+str(h.ward)+" HP")
static func reasons(g,i,j,adv,dis):
	var h=g.units[i]
	var t=g.units[j]
	New.reasons(g,h,t,adv,dis)
	var taunter=g.BoyzTraits.panache_owner(g,i)
	if taunter>=0 and taunter!=j:dis.append("Panache • taunted by "+g.units[taunter].name)
	if path(h)=="Assassin" and g.round_no==1 and not t.get("has_acted",false):adv.append("Assassinate")
	if h.get("vow",-1)==j and h.get("vow_end",0)>g.round_no:adv.append("Vow of Enmity")
	if h.get("shadow_adv",false):adv.append("Shadow Step")
	if h.get("tides",false):adv.append("Tides of Chaos")
	if h.get("chaos_invisible",false) and not t.get("chaos_sight",false):adv.append("Invisible")
	if t.get("chaos_invisible",false) and not h.get("chaos_sight",false):dis.append("Invisible target")
	if h.get("chaos_blind",false):dis.append("Blinded")
	if t.get("chaos_blind",false):adv.append("Blinded target")
	if h.get("chaos_fear",false):dis.append("Frightened")
static func consume(g,h):
	h.erase("shadow_adv")
	h.erase("chaos_invisible")
	if h.get("tides",false):
		h.erase("tides")
		h.tides_spent=true
		g.combat_note(h.name+" • Tides of Chaos spent. Next slotted spell surges.")
static func button(g,h,b):
	if New.button(g,h,b):return
	b.visible=h.get("hero",false) and not h.has("guest_key") and not g.Wild.active(h)
	if not b.visible:return
	b.disabled=g.end_button.disabled
	b.tooltip_text=HELP.get(path(h),"")
	match path(h):
		"Swashbuckler":
			b.visible=h.level>=9
			b.text="Panache"
			b.disabled=b.disabled or g.Focus.normal(h)<=0
			b.tooltip_text="Action • Persuasion vs Insight within 60 ft. Taunt an intelligent hearing foe; attacks against others have disadvantage. Ends if allies attack it or deal damage. Combat adaptation assumes a shared language."
		"Wild Magic Sorcery":
			b.tooltip_text="Free toggle • Arm or cancel Tides of Chaos\nGain advantage on the next attack or saving throw, then your next slotted spell guarantees a Wild Magic Surge. No action or SP cost. After the surge Tides becomes available again; a long rest also resets it. Cannot arm while waiting for the guaranteed surge.\n"+("Waiting for a slotted spell to surge." if h.get("tides_spent",false) else "Currently armed." if h.get("tides",false) else "Ready to arm.")
			b.text="Surge ready" if h.get("tides_spent",false) else ("Tides armed • Cancel" if h.get("tides",false) else "Tides of Chaos")
			b.disabled=b.disabled or h.get("tides_spent",false)
		"Great Old One Patron":
			b.text="Psychic spells • "+("On" if h.get("psychic",false) else "Off")
			b.tooltip_text="Free toggle • No action or resource cost\nConvert damaging Warlock spells to psychic damage while enabled. Choose before casting; enemy psychic resistance or immunity still applies. Current setting: "+("On." if h.get("psychic",false) else "Off.")
		"Warrior of Shadow":
			b.text="Shadow Arts"
			b.tooltip_text="Open Shadow Arts • No cost to open\nDarkness: action and 1 Focus, concentration, within 60 ft. Shadow Step (level 6): bonus action, teleport up to 60 ft between obscured squares. Hover over an option for its requirements. Focus returns on a short or long rest."
			b.disabled=b.disabled or ((h.power<=0 or g.Focus.normal(h)<=0) and (h.level<6 or h.bonus_spent))
		"Oath of Devotion":
			b.text="Sacred Weapon"
			b.tooltip_text="Bonus action • Spend 1 point from your Lay on Hands pool • Self\nFor this encounter, weapon hits gain 1d8 radiant damage. Requires not already active. The pool returns on a long rest. This is Ironbound’s Sacred Weapon adaptation.\n%d points remaining."%h.get("power",0)
			b.disabled=b.disabled or h.bonus_spent or h.power<=0 or h.get("sacred",false)
		"Oath of Vengeance":
			b.tooltip_text="Free selection as part of attacking • Visible enemy within 30 ft\nGain advantage on attacks against the chosen enemy for 10 rounds. Requires a normal action remaining to select, but selection does not spend that action. Two uses return on a long rest. Choosing a new foe replaces the old vow.\n%d uses remaining."%(2-h.get("vows",0))
			b.text="Vow of Enmity   (%d)"%(2-h.get("vows",0))
			b.disabled=b.disabled or h.get("vows",0)>=2 or g.Focus.normal(h)<=0
		_:b.visible=false
static func select(g,h):
	if New.path(h) in New.NAMES:New.menu(g,h);return
	match path(h):
		"Oath of Devotion":
			if not g.busy and not g.modal_pending and not h.bonus_spent and h.power>0 and not h.get("sacred",false):
				h.sacred=true;h.power-=1;h.bonus_spent=true
		"Swashbuckler":aim(g,"Panache")
		"Wild Magic Sorcery":h.tides=not h.get("tides",false)
		"Great Old One Patron":h.psychic=not h.get("psychic",false)
		"Oath of Vengeance":aim(g,"Vow of Enmity")
		"Warrior of Shadow":
			var d=AcceptDialog.new()
			d.title="Shadow Arts"
			g.add_child(d)
			var page=VBoxContainer.new()
			d.add_child(page)
			if h.power>0 and g.Focus.normal(h)>0:
				var darkness=g.button(page,"Darkness  /  1 Focus • Action",func():
					d.hide()
					if h.has("focus"):g.confirm_combat("End concentration?",g.Focus.warning(g,g.order[g.turn],"Darkness"),aim.bind(g,"Shadow Darkness"))
					else:aim(g,"Shadow Darkness"))
				darkness.tooltip_text="Action • Spend 1 Focus • Point within 60 ft\nCreate a 15-ft-radius heavily obscured area. Starts concentration and replaces your previous concentration spell. Focus returns on a short or long rest. Choose the center on the map; cancel without spending."
			if h.level>=6 and not h.bonus_spent:
				var step_button=g.button(page,"Shadow Step  /  Bonus action",func():d.hide();aim(g,"Shadow Step"))
				step_button.tooltip_text="Bonus action • No Focus cost • Level 6\nTeleport to a clear visible square within 60 ft and gain advantage on your next attack. Both your current and destination squares must be in fog or beside a tree, wall, arcane barrier or boulder. Choose on the map; cancel without spending."
			g.label(page,"Step between squares in fog or beside high cover. Darkness replaces concentration.",15)
			d.visibility_changed.connect(func():
				if not d.visible:d.queue_free())
			g.popup_safe(d,Vector2i(460,255))
	g.refresh_combat()
static func aim(g,n):
	g.targeting=false
	g.spell_choice=n
	g.spell_payment="step"
	g.refresh_combat()
static func dark(g,p):
	if g.fog.has(p):return true
	for delta in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		if g.terrain.get(p+delta,"") in ["tree","wall","arcane","boulder"]:return true
	return false
static func valid_step(g,h,p):
	var distance=g.distance_ft(h.pos,p)
	var i=g.order[g.turn]
	if not g.visible_between(h.pos,p):return false
	match g.spell_choice:
		"War God’s Weapon":return distance<=60 and not h.bonus_spent and New.channels(h)>0 and g.Spirit.open_square(g,p)
		"Hidden Paths • Ally":
			var j=h.get("path_ally",-1)
			return j>=0 and g.units[j].hp>0 and g.distance_ft(h.pos,g.units[j].pos)<=5 and g.distance_ft(g.units[j].pos,p)<=30 and g.Focus.normal(h)>0 and New.state(h).get("paths",0)>0 and g.footprint_clear(j,p,false)
		"Hidden Paths":return distance<=60 and not h.bonus_spent and New.state(h).get("paths",0)>0 and g.footprint_clear(i,p,false)
		"Panache":
			var j=g.occupant(p)
			return h.level>=9 and g.Focus.normal(h)>0 and j>=0 and g.present(j) and not g.units[j].hero and distance<=60 and g.units[j].stats[3]>=6 and not g.units[j].get("deafened",false)
		"Vow of Enmity":
			var j=g.occupant(p)
			return distance<=30 and j>=0 and g.present(j) and not g.units[j].hero and not g.Stealth.unseen(g,j,i)
		"Shadow Darkness":return distance<=60 and h.power>0 and g.Focus.normal(h)>0
		"Shadow Step":
			if not dark(g,p) or not dark(g,h.pos):return false
		"Wild Leap":return distance<=20 and not h.bonus_spent and g.footprint_clear(i,p,false)
	return distance>0 and distance<=60 and g.footprint_clear(i,p,false)
static func step(g,h,p):
	var n=g.spell_choice
	if n=="Hidden Paths":New.state(h).paths-=1
	var i=g.order[g.turn]
	g.spell_choice=""
	match n:
		"War God’s Weapon":
			if h.bonus_spent or New.channels(h)<=0:return
			if g.Focus.name_of(g,i)=="Spiritual Weapon":g.Focus.end(g,i)
			h.bonus_spent=true;New.spend_channel(h);h.war_spirit_until=g.round_no+10
			g.Spirit.summon(g,i,p,2,"")
		"Hidden Paths • Ally":
			var j=h.get("path_ally",-1)
			if j<0 or New.state(h).get("paths",0)<=0 or not g.use_action():return
			New.state(h).paths-=1;var t=g.units[j];var previous=t.pos;t.pos=p
			var epoch=g.generation;g.busy=true;await g.Zones.moved(g,j,previous,epoch,false)
			if epoch!=g.generation:return
			g.busy=false;g.arena.focus_cell(p)
		"Panache":g.BoyzTraits.panache(g,i,g.occupant(p))
		"Vow of Enmity":
			h.vow=g.occupant(p)
			h.vow_end=g.round_no+10
			h.vows=h.get("vows",0)+1
			g.combat_note(h.name+" swears vengeance against "+g.units[h.vow].name+".")
		"Shadow Darkness":
			if not g.use_action():return
			h.power-=1
			g.Focus.begin(g,i,"Darkness")
			var cells=[]
			for x in range(g.map_size.x):
				for y in range(g.map_size.y):
					var q=Vector2i(x,y)
					if g.distance_ft(p,q)<=15:
						g.fog[q]=true
						cells.append(q)
			g.Focus.area(g,i,"fog",cells)
			g.combat_note(h.name+" draws a veil of darkness.")
			var epoch=g.generation
			g.busy=true
			await g.Aoe.show(g,"Darkness",cells,epoch)
			if epoch!=g.generation:return
			g.busy=false
		_:
			if n!="Wild Teleport":h.bonus_spent=true
			if n=="Shadow Step":h.shadow_adv=true
			var previous=h.pos
			var epoch=g.generation
			h.pos=p
			g.busy=true
			await g.Zones.moved(g,i,previous,epoch,false)
			if g.generation!=epoch:return
			g.busy=false
			g.arena.focus_cell(p)
			g.combat_note(h.name+" • "+n)
	g.refresh_combat()
static func flare(g,i,j,epoch):
	var a=g.units[i]
	if a.hero:return false
	for k in g.order:
		var h=g.units[k]
		if path(h)!="Light Domain" or not h.reaction or not g.Triggers.capable(h) or h.get("flare",0)>=maxi(1,g.mod(h.stats[4])):continue
		if g.distance_ft(h.pos,a.pos)>30 or not g.Reactions.sees(g,k,i):continue
		if await g.Triggers.take(g,h,"Warding Flare",a.name+" attacks "+g.units[j].name+". Give the attacker disadvantage?",epoch):
			h.reaction=false
			h.flare=h.get("flare",0)+1
			g.combat_note(h.name+" • Warding Flare • attack at disadvantage")
			return true
	return false
static func bend(g,i,j,total,ac,epoch):
	var result=await New.guided(g,i,j,total,ac,epoch)
	if result:return result
	for k in g.order:
		if epoch!=g.generation:break
		var h=g.units[k]
		if i==k or not h.reaction or not g.Triggers.capable(h) or not g.Reactions.sees(g,k,i):continue
		var side=1 if g.units[i].hero else -1
		var name="Bend Luck"
		var sides=4
		if path(h)=="College of Lore" and h.power>0 and side<0:
			name="Cutting Words"
			sides=10 if h.level>=10 else (8 if h.level>=5 else 6)
		elif path(h)!="Wild Magic Sorcery" or h.level<6 or h.get("sp",0)<=0:continue
		if side>0 and (total>=ac or total+sides<ac):continue
		if side<0 and (total<ac or total-sides>=ac):continue
		if not await g.Triggers.take(g,h,name,"%s • %d vs AC %d on %s. Spend %s to apply %+dd%d?"%[g.units[i].name,total,ac,g.units[j].name,"1 SP" if sides==4 else "1 Inspiration",side,sides],epoch):continue
		h.reaction=false
		if sides==4:h.sp-=1
		else:h.power-=1
		result=side*g.rng.randi_range(1,sides)
		g.combat_note("%s • %s • %d %+d = %d vs AC %d"%[h.name,name,total,result,total+result,ac],"roll")
		break
	return result

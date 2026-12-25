extends RefCounted
const ALL=preload("res://spell_index.gd").ALL
const Kit=preload("res://kit.gd")
const Cat=preload("res://catalogue.gd")
const W=preload("res://wild.gd")
const Origin=preload("res://origin_feats.gd")
const FIELD=["social","survival","skill","scout","supply"]
const FRIEND=["heal","ward","armor","bless","swift","cleanse","stabilize","revive","summon"]
const GIFTS={
"Fiend Patron":["Burning Hands","Command","Scorching Ray","Suggestion","Fireball","Stinking Cloud","Fire Shield","Wall of Fire","Geas","Insect Plague"],
"Light Domain":["Burning Hands","Faerie Fire","Scorching Ray","See Invisibility","Fireball"],
"Oath of Vengeance":["Bane","Hunter's Mark","Misty Step","Haste"],
"Gloom Stalker":["Fear","Greater Invisibility"],
"Great Old One Patron":["Detect Thoughts","Clairvoyance","Telekinesis"],
"Life Domain":["Aid","Bless","Cure Wounds","Lesser Restoration","Mass Healing Word","Revivify","Aura of Life","Death Ward","Greater Restoration","Mass Cure Wounds"],
"Draconic Sorcery":["Alter Self","Chromatic Orb","Command","Dragon's Breath","Fear","Fly","Arcane Eye","Charm Monster","Legend Lore","Summon Dragon"],
"Oath of Devotion":["Protection from Evil and Good","Shield of Faith","Aid","Zone of Truth","Beacon of Hope","Dispel Magic"],
"Circle of the Land":["Burning Hands","Fire Bolt","Blur","Fireball","Blight","Wall of Stone"]}
const HELP={"moonlight":"Radiant resistance, +2d6 radiant melee damage. Flash to blind a visible attacker as a reaction.","ward":"Temporary HP equal to five times the casting tier (minimum 5).","heal":"Restore HP, including unconscious allies.","stabilize":"Stabilize a downed ally.","revive":"Return a fallen ally to 1 HP.","armor":"+2 defense against attacks. Shield gives +5 until the next turn.","bless":"+2 to attacks and saves.","swift":"+10 feet of movement.","cleanse":"Remove restraints, weakness, slow and control.","blink":"Teleport to a visible empty tile.","summon":"Companion adds 1d6 + tier on weapon hits.","hex":"On a failed save, −2 to attacks and saves.","bind":"On a failed save, lose one turn.","mark":"Caster adds 1d6 to weapon hits against this target.","wall":"Block a strip of empty tiles.","fog":"Obscure the area.","snare":"Difficult ground. Failed saves restrain creatures.","light":"Disperse fog in the lit area. Use Search to find hidden creatures.","social":"+2 to social checks.","skill":"+2 to physical and manual skill checks.","supply":"+2 to Medicine and Survival.","scout":"+2 to Perception, Investigation and knowledge checks.","survival":"+2 to Stealth, Survival and Animal Handling."}
static var notes={}
const LANDS={"Arid":GIFTS["Circle of the Land"],"Polar":["Fog Cloud","Hold Person","Ray of Frost","Sleet Storm","Ice Storm","Cone of Cold"],"Temperate":["Misty Step","Shocking Grasp","Sleep","Lightning Bolt","Freedom of Movement","Tree Stride"],"Tropical":["Acid Splash","Ray of Sickness","Web","Stinking Cloud","Polymorph","Insect Plague"]}
static func gift(h):return grants(h).filter(func(n):return n in Cat.LIVE or n in Cat.SCENE)
static func grants(h):
	if W.moon(h):return ["Cure Wounds","Moonbeam","Starry Wisp","Conjure Animals","Fount of Moonlight","Mass Cure Wounds"]
	if h.get("subclass","")=="Circle of the Land":return LANDS.get(h.get("land","Arid"),LANDS.Arid)
	return preload("res://new_paths.gd").SPELLS.get(h.get("subclass",""),GIFTS.get(h.get("subclass",""),[]))
static func source_grants(h):return Origin.grants(h)
static func cast_level(h,n,token):return Origin.free_grant(h,token).get("tier",ALL[n].l) if token<=-100 else ALL[n].l if token<0 else token
static func caster(g,h):return Kit.caster(h) or not source_grants(h).is_empty()
static func always(h,n):
	if source_grants(h).any(func(x):return x.spell==n):return true
	return (W.druid(h) and n=="Speak with Animals") or (n=="Hunter's Mark" and Kit.index(h)==2) or (n=="Divine Smite" and Kit.index(h)==9 and h.level>=2) or n in gift(h)
static func max_tier(g,h,lv):
	var p=Kit.cap(g,h,lv)
	for j in range(5,-1,-1):
		if p[j]>0:return j+1
	return 0
# The class catalogue is only for learning. Rest, sheets and actual casts use
# the individual book. Fill missing pages once for pre-3.20 characters.
static func savant(h):
	if h.get("subclass","") not in ["Evoker","Abjurer","Diviner"] or h.level<3:return 0
	return 2 if h.level==3 else int(h.level%2==1)

static func ensure_book(g,h):
	if Kit.index(h)!=1:return
	var target=6+2*(int(h.level)-1)
	var extra=1+floori((h.level-1)/2.0) if h.get("subclass","") in ["Evoker","Abjurer","Diviner"] and h.level>=3 else 0
	var catalog=available(g,h,false,true).filter(func(n):return ALL[n].l>0)
	var pages=[]
	for n in h.get("wizard_book",[])+h.get("prepared",[]):
		if n in catalog and n not in pages:pages.append(n)
	var defaults=["Magic Missile","Mage Armor","Shield","Sleep","Detect Magic","Thunderwave","Feather Fall","Identify","Misty Step","Knock","Fireball","Counterspell","Dimension Door","Greater Invisibility","Cone of Cold","Wall of Force","Chain Lightning"]
	for n in defaults+catalog:
		if pages.size()>=target+extra:break
		if n not in catalog or n in pages:continue
		if pages.size()>=target and ALL[n].school!=("abjuration" if h.get("subclass","")=="Abjurer" else "divination" if h.get("subclass","")=="Diviner" else "evocation"):continue
		pages.append(n)
	h.wizard_book=pages

static func available(g,h,prepared=true,learning=false):
	var out=[]
	var cap=max_tier(g,h,h.level)
	var inherited=source_grants(h)
	if prepared and Kit.caster(h) and not h.get("spell_limits",false):init_list(g,h)
	var book_only=Kit.index(h)==1 and not learning
	if book_only and not h.has("wizard_book"):ensure_book(g,h)
	for n in ALL:
		if n not in Cat.LIVE and n not in Cat.SCENE:continue
		var x=ALL[n]
		if book_only and x.l>0 and n not in h.wizard_book:continue
		if x.l>cap or (h["class"] not in x.c and n not in gift(h)):continue
		if not prepared or always(h,n) or n in h.get("prepared",[]):out.append(n)
	if not learning:
		for grant in inherited:
			if grant.spell not in out and (grant.spell in Cat.LIVE or grant.spell in Cat.SCENE):out.append(grant.spell)
	return out
static func detail(n):
	if n in Cat.SCENE:return Cat.RULES.get(n,"Adventure only • Offered during relevant conversations, exploration or checks.")
	if n in preload("res://interrupts.gd").NOTES:return "Reaction • "+preload("res://interrupts.gd").NOTES[n]
	var x=ALL[n]
	var effect=HELP.get(x.k,"")
	if x.k=="damage":
		effect="%dd%d%s %s  •  "%[x.d[0],x.d[1]," + %d"%x.d[2] if x.d[2] else "",x.el]
		effect+=("Spell attack" if x.hit else (["STR","DEX","CON","INT","WIS","CHA"][x.save]+" save" if x.save>=0 else "Automatic"))
		if n in ["Magic Missile","Scorching Ray","Eldritch Blast"]:effect+=" per projectile, focused on one target"
		if x.up[0]>0 and x.l>0:effect+="  •  +%dd%d per higher slot"%x.up
	if n=="Flame Strike":effect="5d6 fire + 5d6 radiant • DEX save for half. Each type gains 1d6 per higher slot."
	if n=="Ice Storm":effect="2d10 bludgeoning + 4d6 cold • DEX save for half. +1d10 bludgeoning per higher slot."
	if n=="Ice Knife":effect="1d10 piercing on hit. Hit or miss, creatures within 5 ft of the target save against 2d6 cold. +1d6 cold per higher slot."
	if n=="Haste":effect="10 rounds • Double speed, +2 AC, advantage on DEX saves. One extra action for a strike, Dash, Disengage, Hide or Utilize. Lose movement and actions through your next turn when it ends."
	if n=="Spiritual Weapon":effect="10 rounds • Select an empty square, then strike within 5 ft. On later turns, click the weapon to move up to 20 ft and strike with one bonus action. 1d8 + spellcasting modifier force, +1d8 per higher slot."
	if n=="Mage Armor":effect="8 hours • Base AC 13 + Dexterity modifier. Ends if the target dons armor."
	if n=="Divine Favor":effect="1 minute • Weapon hits deal an extra 1d4 radiant damage. No concentration."
	if n=="Longstrider":effect="1 hour • +10 ft speed. Persists between battles."
	if n=="True Strike":return "Action   /   Equipped weapon range\n"+Cat.RULES[n]
	if n in ["Ensnaring Strike","Searing Smite"]:return "Bonus action   /   On hit"+("   /   Concentration" if x.con else "")+"\n"+Cat.RULES[n]
	if n=="Shield":return "Reaction • +5 AC through the triggering hit until your next turn. Blocks Magic Missile. Manage in Triggers."
	if n=="Divine Smite":return "On hit • Bonus action • 2d8 radiant, +1d8 per higher slot and +1d8 vs Fiends or Undead. Manage in Triggers."
	if n in Cat.RULES:effect=Cat.RULES[n]
	if x.k in FIELD:return "Field magic   /   "+effect+" Until long rest. Bonuses do not stack."
	return ("Bonus action" if x.b else "Action")+"   /   "+("%d ft"%x.r if x.r else "Self")+("   /   %s %d ft"%[x.s,x.z] if x.s!="" else "")+("   /   Concentration" if x.con else "")+"\n"+effect
const Table=preload("res://spell_table.gd")
static func list_spells(g,page,h):
	Table.table(g,page,h)
static func options(g,h,n,field):
	if n not in Cat.LIVE and (not field or n not in Cat.SCENE):return []
	var x=ALL[n]
	var result=[]
	if n not in available(g,h):return result
	if n in ["Shield","Divine Smite","Counterspell","Hellish Rebuke","Feather Fall"] or not W.allowed(h,n):return result
	if n in g.Craft.STRIKES or (n in g.Craft.LIST and ((field and n not in g.Craft.FIELD_BUFFS) or not g.Craft.allowed(g,h,n))):return result
	var free=W.land(h) and h.level>=6 and not h.get("free_land",false) and n in gift(h) and x.l>0 and x.l<=max_tier(g,h,h.level)
	var bonus_free=Origin.free_options(h,n).filter(func(token):return Origin.free_bonus(h,token))
	if not field:
		if h.get("rage",false) or h.get("lethargy",false):return result
		if h.bonus_spent:bonus_free=[]
		if h.bonus_spent if x.b or h.get("chaos_quick",false) else g.Focus.normal(h)<=0:return bonus_free
		if n=="Hex" and g.ControlMagic.transfer(g,h):result.append(-3)
		if n=="Hunter's Mark" and Kit.index(h)==2 and (h.get("mark_charges",0)>0 or transfer(g,h)):result.append(-1)
		if x.l>0 and g.slot_cast_this_turn:return result+Origin.free_options(h,n)+([-2] if free else [])
	result+=Origin.free_options(h,n).filter(func(token):return not Origin.free_bonus(h,token) or field or not h.bonus_spent)
	if free:result.append(-2)
	if x.l==0:return [0]+result
	for j in range(x.l,7):
		if Kit.index(h)==11 and j==6 and x.l!=6:continue
		if j<=h.get(Kit.pool(h),[]).size() and h[Kit.pool(h)][j-1]>0:result.append(j)
	return result
static func options_fall(g,h):
	if "Feather Fall" not in available(g,h) or not W.allowed(h,"Feather Fall") or h.hp<=0 or h.get("dead",false):return []
	var result=Origin.free_options(h,"Feather Fall")
	for j in h.get(Kit.pool(h),[]).size():
		if h[Kit.pool(h)][j]>0:result.append(j+1)
	return result
static func transfer(g,h):
	var target=h.get("focus",{}).get("mark",-1)
	return h.get("focus",{}).get("spell","")=="Hunter's Mark" and target>=0 and g.units[target].hp<=0
static func pay(h,n,l):
	if l<=-100:Origin.pay(h,n,l)
	elif l==-2:h.free_land=true
	elif l<0:
		if n=="Divine Smite":h.smite_used=true
		else:h.mark_charges-=1
	elif l>0:
		h[Kit.pool(h)][l-1]-=1
		h.slots=h[Kit.pool(h)][0]
static func book(g,h,field):
	if field:g.Field.spells(g,h)
	else:Table.book(g,h)
static func modifier(g,h,n=""):
	if n!="":
		var grant=Origin.source(h,n)
		if grant:return g.mod(h.stats[int(grant.ability)])
	return g.mod(h.stats[Kit.STAT[maxi(0,Kit.index(h))]])+int(h.get("innate",false))
static func skill(h,s):
	var types={"social":["Persuasion","Deception","Performance","Intimidation","Insight"],"skill":["Acrobatics","Athletics","Sleight of Hand"],"supply":["Medicine","Survival"],"scout":["Perception","Investigation","Arcana","History","Nature","Religion"],"survival":["Stealth","Survival","Animal Handling"]}
	for k in h.get("skill_magic",[]):
		if s in types.get(k,[]):return 2
	return 0
static func valid_friend(t,n):
	var k=ALL[n].k
	if k=="revive":return t.get("dead",false) and load("res://extended_species.gd").can_heal(t)
	if t.get("dead",false):return false
	if n=="Greater Restoration":return t.has("str_drain") or t.has("max_drain")
	if n=="Lesser Restoration":return preload("res://monster_rules.gd").poisoned(t) or t.has("claw_lock") or t.get("enchantments",[]).any(func(e):return e.spell in ["Hold Person","Hold Monster"]) or t.get("arc_states",[]).any(func(e):return e.spell=="Blindness/Deafness")
	if k=="stabilize":return t.hp==0 and not t.get("stable",false)
	if k=="heal":return t.hp<t.max_hp and not t.has("chill_until") and load("res://extended_species.gd").can_heal(t)
	if n=="Mage Armor":return t.equipment.Armor==""
	return t.hp>0
static func dice(g,count,sides,pool=null,maximum=false):
	var value=0
	for i in count:
		var die=sides if maximum else g.rng.randi_range(1,sides)
		if pool!=null:g.Damage.record(pool,sides,die)
		value+=die
	return value
static func amount(g,h,n,l,empower=false,dice_only=false,maximum=false,pool=null):
	var x=ALL[n]
	var scale=1+int(h.level>=5)+int(h.level>=11) if x.l==0 and n!="Eldritch Blast" else 1
	var extra_count=x.up[0]*maxi(0,l-x.l)
	var higher=dice(g,extra_count,x.up[1],pool,maximum)
	var total=higher if dice_only else x.d[2]+higher
	if higher and x.k=="damage" and x.l>0:g.combat_note("%s • level %d slot +%d damage"%[n,l,higher])
	var rerolls=maxi(1,g.mod(h.stats[5])) if empower else 0
	var eights=0
	for i in x.d[0]*scale:
		var die=x.d[1] if maximum else dice(g,1,x.d[1])
		if not maximum and rerolls>0 and die<=x.d[1]/2.0:
			die=g.adjust(h,"Empowered Spell",die,dice(g,1,x.d[1]))
			rerolls-=1
		if pool!=null:g.Damage.record(pool,x.d[1],die)
		total+=die
		if die==8 and n=="Sorcerous Burst":eights+=1
	if eights:
		var left=maxi(0,modifier(g,h,n)-int(h.get("burst_count",0)))
		while eights>0 and left>0:
			eights-=1
			left-=1
			var chain=dice(g,1,8,pool,maximum)
			h.burst_count=h.get("burst_count",0)+1
			total=g.adjust(h,"Sorcerous Burst • extra d8 rolled "+str(chain),total,total+chain)
			if chain==8:eights+=1
	if n=="False Life":return total+5*maxi(0,l-1)
	if n=="Heal":return 70+10*maxi(0,l-6)
	if n=="Goodberry":return 10
	if dice_only:return total
	if x.k=="heal":
		total+=modifier(g,h,n)
		if h.get("subclass","")=="Life Domain":
			if h.has("pos") and is_instance_valid(g.arena):total=g.adjust(h,"Disciple of Life",total,total+2+l)
			else:total+=2+l
	if n=="Eldritch Blast" and "Agonizing Blast" in h.get("invocations",[]):total=g.adjust(h,"Agonizing Blast",total,total+modifier(g,h,n))
	if n in ["True Strike","Spiritual Weapon"]:total=g.adjust(h,"Spellcasting modifier",total,total+modifier(g,h,n))
	return maxi(1,total)
static func field_cast(g,h,t,n,l,picks=[],mode=0):
	if n not in Cat.LIVE:return
	if not g.Field.can(g,h,n) or not g.Field.targets(g,h,n).has(t) or l not in options(g,h,n,true):return
	if n in g.Arcana.GIFTS:
		if not picks:picks=[t]
		if picks.size()>(3 if n=="Aid" else 1):return
		var choices=g.Field.targets(g,h,n)
		for target in picks:
			if target not in choices:return
			choices.erase(target)
		pay(h,n,l)
		g.Records.cast(h,l,true)
		var tier=cast_level(h,n,l)
		g.Paths.ward(g,h,n,tier)
		for target in picks:g.Durations.protect(g,target,n,tier)
		g.play_sound("heal")
		g.note("%s casts %s • %s • 8 hours"%[h.name,n,", ".join(picks.map(func(a):return a.name))])
		g.checkpoint()
		g.show_exploration()
		return
	g.Focus.field_replace(g,h,n)
	pay(h,n,l)
	g.Records.cast(h,l,true)
	g.Paths.ward(g,h,n,l)
	if l<=-100:l=Origin.free_grant(h,l).get("tier",ALL[n].l)
	elif l==-2:l=ALL[n].l
	var x=ALL[n]
	if x.con:h.field_focus_rank=l
	if n in g.Craft.FIELD_BUFFS:
		g.Charms.prepare_field(h,t,n,l,mode)
		g.note("%s casts %s on %s. %s remaining."%[h.name,n,t.name,"10 minutes" if n=="Fire Shield" else "1 minute"])
		g.play_sound("spell")
		g.checkpoint()
		g.show_exploration()
		return
	var message=h.name+" casts "+n+". "
	var count=0
	for a in g.travellers():
		if a.id!=t.id and not g.Field.group(n):continue
		if not valid_friend(a,n):continue
		if n=="Bless" and count>=2+l:break
		count+=1
		g.Focus.field_link(h,a,n)
		message+=a.name+" "
		match x.k:
			"heal":
				var hp=mini(a.max_hp-a.hp,amount(g,h,n,l))
				a.hp+=hp
				if hp>0:g.ExtendedSpecies.magically_healed(a)
				g.Records.heal(h,a,hp)
				message+="+%d HP. "%hp
				g.play_sound("heal")
			"revive":g.Bestiary.revive_drain(a);a.dead=false;a.hp=1;g.ExtendedSpecies.magically_healed(a);g.Records.heal(h,a,1)
			"stabilize":g.FirstAid.stabilize(a)
			"armor":
				if n=="Mage Armor":g.Durations.apply(g,a,n,-1,l)
				else:a.field_guard=maxi(a.get("field_guard",0),2)
			"swift":
				if n=="Haste":a.field_haste=true
				elif n=="Longstrider":g.Durations.apply(g,a,n,-1,l)
				else:a.field_speed=true
			"bless":
				if n=="Divine Favor":g.Durations.apply(g,a,n,-1,l)
				else:a.field_bless=1
			"ward":a.field_buffer=maxi(a.get("field_buffer",0),amount(g,h,n,l))
			"cleanse":message+=g.Bestiary.greater(a,mode)
			_:
				if not a.has("skill_magic"):a.skill_magic=[]
				var kind="scout" if x.k=="light" else x.k
				if kind not in a.skill_magic:a.skill_magic.append(kind)
				message+=HELP[kind]
	if x.k in ["ward","armor","swift","bless"]:message+="• "+g.Field.description(n)
	g.note(message)
	g.checkpoint()
	g.show_exploration()
static func valid(g,p):
	var n=g.spell_choice
	if n not in Cat.LIVE:return false
	if n in ["Shield","Divine Smite","Counterspell","Hellish Rebuke","Feather Fall"]:return false
	var x=ALL[n]
	var i=g.order[g.turn]
	var u=g.units[i]
	if p.x<0 or p.y<0 or p.x>=g.map_size.x or p.y>=g.map_size.y:return false
	if n=="Wall of Fire":return g.Craft.valid(g,i,n,p)
	if n=="True Strike" or (n=="Call Lightning" and g.slot_level==-4):return g.Craft.valid(g,i,n,p)
	if n=="Dispel Magic" and g.terrain.get(p,"")=="arcane":
		return g.distance_ft(u.pos,p)<=x.r and not g.Unravel.areas(g,p).is_empty() and [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN].any(func(d):return g.terrain.get(p+d,"")!="arcane" and g.visible_between(u.pos,p+d))
	if g.blocks_sight(p):return false
	if n=="Thunderwave":return g.distance_ft(u.pos,p)<=15 and u.pos!=p and g.visible_between(u.pos,p)
	if W.active(u) and u.get("footprint",1)>1:
		if not g.footprint_cells(i,u.pos).any(func(c):return g.distance_ft(c,p)<=x.r and g.visible_between(c,p)):return false
	elif g.distance_ft(u.pos,p)>x.r or not g.visible_between(u.pos,p):return false
	if n in g.Craft.LIST:return g.Craft.valid(g,i,n,p)
	if n in g.Arcana.LIST:return g.Arcana.valid(g,p,n,i)
	if n=="Fount of Moonlight":return p==u.pos
	if n=="Conjure Animals":return g.Feral.Zones.open_pack(g,p)
	if n=="Spiritual Weapon":return g.Spirit.open_square(g,p)
	if x.k=="blink":return p!=u.pos and g.footprint_clear(i,p,false) and (n!="Misty Step" or (not g.Charms.blind(u) and not g.fog_between(u.pos,p)))
	if x.k=="revive":return g.units.any(func(t):return t.hero and t.get("dead",false) and t.pos==p) and g.occupant(p)==-1
	if x.s in ["cone","line"]:return p!=u.pos
	if x.s=="barrier":return g.occupant(p)<0 and not g.terrain.has(p)
	if x.s!="" and x.s!="chain":return true
	var j=g.occupant(p)
	if j<0:return false
	var t=g.units[j]
	if n in ["Magic Missile","Haste","Healing Word","Hunter's Mark","Blight","Bane","Vicious Mockery"] and not g.Charms.visible(g,i,j):return false
	if n=="Haste" and (t.get("haste",false) or t.get("lethargy",false) or g.fog_between(u.pos,p)):return false
	if x.k in FRIEND:return t.hero and valid_friend(t,n)
	return not t.hero and not t.hidden and t.hp>0
static func preview(g,p)->Array[Vector2i]:
	var out:Array[Vector2i]=[]
	var x=ALL[g.spell_choice]
	if g.spell_choice=="Slow":return g.Zones.cells(g,p,4,true)
	if g.spell_choice=="Grease":return g.Zones.cells(g,p,1,true).filter(func(q):return g.Hazards.floor_cell(g,q))
	if g.spell_choice=="Wall of Fire":return g.Hazards.wall_cells(g,p,g.units[g.order[g.turn]].get("spell_mode",0))
	if g.spell_choice=="Globe of Invulnerability":return g.Zones.cells(g,p,2)
	if g.spell_choice=="Hypnotic Pattern":return g.Zones.cells(g,p,3,true)
	if g.spell_choice=="Spirit Guardians":return g.Zones.cells(g,p,3)
	if g.spell_choice=="Spike Growth":return g.Zones.cells(g,p,4)
	if g.spell_choice=="Ice Knife":return g.Impact.shard_cells(g,p)
	var start=g.units[g.order[g.turn]].pos
	var dir=Vector2(p-start).normalized()
	if g.spell_choice=="Thunderwave":
		var axis=Vector2i(signi(p.x-start.x),0) if absf(dir.x)>=absf(dir.y) else Vector2i(0,signi(p.y-start.y))
		for i in range(1,4):
			for j in range(-1,2):
				var q=start+axis*i+Vector2i(axis.y,-axis.x)*j
				if q.x>=0 and q.y>=0 and q.x<g.map_size.x and q.y<g.map_size.y and g.visible_between(start,q):out.append(q)
		return out
	if g.spell_choice in ["Moonbeam","Conjure Animals"]:return g.Feral.Zones.preview(g,p,g.spell_choice)
	if x.s=="":
		out.append(p)
		return out
	if x.s=="chain":
		if g.occupant(p)<0:return out
		out.append(p)
		for t in g.units:
			if not t.hero and g.present(g.units.find(t)) and t.hp>0 and not t.hidden and g.distance_ft(t.pos,p)<=30 and not g.footprint_cells(g.occupant(p),g.units[g.occupant(p)].pos).has(t.pos) and g.visible_between(p,t.pos):
				out.append(t.pos)
				if out.size()==4:break
		return out
	var center=start if x.s in ["line","cone","party"] else p
	var rad=x.z/5.0
	for y in range(maxi(0,center.y-ceili(rad)),mini(g.map_size.y,center.y+ceili(rad)+1)):
		for a in range(maxi(0,center.x-ceili(rad)),mini(g.map_size.x,center.x+ceili(rad)+1)):
			var q=Vector2i(a,y)
			var delta=Vector2(q-center)
			var along=delta.dot(dir)
			match x.s:
				"line","cone":
					if along<=0 or along>rad+0.01 or absf(delta.cross(dir))>(0.55 if x.s=="line" else along*0.5+0.01):continue
				"cube":
					if maxi(abs(q.x-center.x),abs(q.y-center.y))>floori(rad/2):continue
				"barrier":
					if absf(along)>.51 or delta.length()>2.5 or g.terrain.has(q) or g.occupant(q)>=0:continue
				_:
					if delta.length()>rad+0.01:continue
			if not g.blocks_sight(q) and g.visible_between(center,q):out.append(q)
	return out
static func safe_allies(h,n):
	return n in ["Spirit Guardians","Conjure Woodland Beings","Conjure Animals","Chain Lightning"] or (h.get("subclass","")=="Evoker" and h.level>=6 and ALL[n].school=="evocation")
static func cast(g,p,confirmed=false,plan={}):
	var layer=g.Aoe.scope(g)
	var h=g.units[g.order[g.turn]]
	var prior=h.get("casting_summary",{})
	h.casting_summary={"spell":g.spell_choice}
	await _cast(g,p,confirmed,plan)
	if prior:h.casting_summary=prior
	else:h.erase("casting_summary")
	g.Aoe.close(layer)

static func _cast(g,p,confirmed=false,plan={}):
	var idx=g.order[g.turn]
	var h=g.units[idx]
	var n=g.spell_choice
	var l=g.slot_level
	if g.busy or g.finished or g.modal_pending or not valid(g,p):return
	if l==-4:
		if n in ["Call Lightning","Heat Metal"] and g.Focus.name_of(g,idx)==n:await g.Craft.repeat_at(g,idx,p,confirmed)
		return
	if l not in options(g,h,n,false):return
	var x=ALL[n]
	if l<=-100:
		h.spell_source_choice[n]=Origin.key(Origin.free_grant(h,l))
		if Origin.free_bonus(h,l):x=x.duplicate();x.b=true
	if n=="Sorcerous Burst":
		x=x.duplicate()
		x.el=h.get("burst_element","fire")
		h.burst_count=0
	var moving_hex=n=="Hex" and l==-3 and g.ControlMagic.transfer(g,h)
	var moving_mark=moving_hex or l==-1 and n=="Hunter's Mark" and transfer(g,h)
	var caster=idx if x.con else -1
	var meta=h.get("cast_meta","")
	if n in g.Craft.LIST and not plan:
		plan=g.Craft.plan(g,idx,n,p,l,meta,confirmed)
		if not plan:return
	if n in g.Arcana.LIST and not plan:
		plan=g.Arcana.plan(g,idx,n,p,l,meta)
		if not plan:return
	if not confirmed and not moving_mark:
		var warnings=[]
		if x.con and h.has("focus"):warnings.append(g.Focus.warning(g,idx,"Casting "+n))
		var notice=g.Stealth.spell_warning(h,n,meta)
		if notice!="":warnings.append(notice)
		elif x.k=="blink" and g.Stealth.route_warning(g,idx,[p])!="":warnings.append(g.Stealth.route_warning(g,idx,[p]))
		if warnings:
			g.confirm_combat("Replace concentration?" if x.con and h.has("focus") else "Leave hiding?", "\n".join(warnings),func():
				if not g.finished and idx==g.order[g.turn] and g.spell_choice==n and l==g.slot_level:cast(g,p,true,plan))
			return
	var protected_count=maxi(1,g.mod(h.stats[5])) if meta=="Careful Spell" else 0
	if moving_hex:meta=""
	if meta!="":
		var cost=2 if meta=="Heightened Spell" else 1
		if h.sp<cost:return
		h.sp-=cost
		g.combat_note(meta+" • %d SP"%cost)
	h.erase("cast_meta")
	var cells=preview(g,p)
	var level=cast_level(h,n,l)
	if n!="Dispel Magic":cells=g.Hazards.filter_cells(g,h.pos,level,cells)
	if n=="Wall of Fire":
		cells=plan.cells
		p=plan.aim
		g.wall_points.clear()
	var epoch=g.generation
	if x.b or h.get("chaos_quick",false):h.bonus_spent=true
	else:g.use_action()
	g.spell_choice=""
	g.busy=true
	if not moving_mark:
		if l>0:g.slot_cast_this_turn=true
		if meta!="Subtle Spell" and await g.Reactions.counter(g,idx,n,epoch):
			if epoch!=g.generation:return
			if l>0:g.slot_cast_this_turn=false
			if l<0:pay(h,n,l)
			g.busy=false
			g.refresh_combat()
			return
		if epoch!=g.generation:return
		pay(h,n,l)
		g.Records.cast(h,l)
		g.Paths.ward(g,h,n,l)
		g.Stealth.cast(g,h,n,meta)
		g.ExtendedSpecies.spell_cast(g,idx,epoch)
	var slot_spent=l if not moving_mark else 0
	if l<=-100:
		var grant=Origin.free_grant(h,l)
		l=grant.get("tier",x.l)
		g.combat_note(grant.get("id","Source spell")+" • no slot spent")
	elif l==-2:
		l=x.l
		g.combat_note("Natural Recovery • no slot spent")
	if x.con and not moving_hex:
		var old_start=h.get("focus",{}).get("start",g.round_no)
		g.Focus.begin(g,idx,n)
		h.focus.level=maxi(x.l,l)
		h.focus.cast_origin=h.pos
		if moving_mark:
			h.focus.start=old_start
			g.Focus.mirror(g,idx)
	g.refresh_combat()
	g.combat_note("%s casts %s%s."%[h.name,n," at level %d"%l if l>0 else ""], "status")
	var per_ray=x.k=="damage" and n!="Spiritual Weapon" and (x.hit or n=="Magic Missile")
	if not per_ray and n!="Call Lightning":
		var options={"player":true,"safe":plan.get("careful",[]).duplicate(),"quota":2+l}
		if n in ["Sleep","Hypnotic Pattern","Fear","Slow"]:options.targets=plan.get("targets",[])
		if n=="Spirit Guardians":
			options.safe=plan.get("targets",[]).duplicate()
			options.safe.append(idx)
			options.element="necrotic" if "evil" in str(h.get("alignment","")).to_lower() or plan.get("mode",0)==2 else "radiant"
		elif n in g.Hazards.NAMES:
			cells=plan.cells
			if n=="Wall of Fire":options.sculpt=safe_allies(h,n)
		elif n not in g.Arcana.LIST and n not in g.Craft.LIST:
			options.protect=protected_count
			options.sculpt=safe_allies(h,n)
		await g.spell_effect(n,h.pos,p,cells,epoch,true,options)
	if epoch!=g.generation:return
	if n in g.Craft.LIST:
		await g.Craft.resolve(g,idx,p,n,l,meta,plan,epoch)
		if epoch!=g.generation:return
		await g.Surge.after(g,idx,slot_spent,epoch)
		if epoch!=g.generation:return
		g.arena.fx.clear()
		g.busy=false
		g.check_end()
		g.refresh_combat()
		return
	if n in g.Arcana.LIST:
		if per_ray:await g.spell_effect(n,h.pos,p,cells,epoch)
		if epoch!=g.generation:return
		await g.Arcana.resolve(g,idx,p,n,l,meta,plan,epoch)
		if epoch!=g.generation:return
		await g.Surge.after(g,idx,slot_spent,epoch)
		if epoch!=g.generation:return
		g.arena.fx.clear()
		g.busy=false
		g.check_end()
		g.refresh_combat()
		return
	if n in ["Fount of Moonlight","Moonbeam","Conjure Animals"]:
		if n!="Fount of Moonlight":await g.Feral.Zones.place(g,idx,p,l,epoch)
		if epoch!=g.generation:return
		await g.Surge.after(g,idx,slot_spent,epoch)
		if epoch!=g.generation:return
		g.busy=false
		g.arena.fx.clear()
		g.check_end()
		g.refresh_combat()
		return
	if n=="Spiritual Weapon":
		h.erase("war_spirit_until")
		g.Spirit.summon(g,idx,p,l,meta)
		await g.Surge.after(g,idx,slot_spent,epoch)
		if epoch!=g.generation:return
		g.busy=false
		g.check_end()
		g.refresh_combat()
		return
	if x.k=="blink":
		var old=h.pos
		h.pos=p
		g.arena.focus_cell(p)
		await g.Zones.moved(g,idx,old,epoch,false)
		if epoch!=g.generation:return
	if x.con and x.k in ["snare","wall","fog"]:g.Focus.area(g,idx,x.k,cells)
	if x.k in ["snare","wall","fog","light"]:
		for q in cells:
			match x.k:
				"snare":g.vines[q]=true
				"wall":g.terrain[q]="arcane"
				"fog":g.fog[q]=true
				"light":g.fog.erase(q)
	if h.get("innate",false):g.combat_note(h.name+" • Innate Sorcery +1 spell modifier")
	var attack=modifier(g,h,n)+g.Progress.pb(h.level)
	var dc=attack+8
	var multiple=1
	if n=="Magic Missile":multiple=l+2
	if n=="Scorching Ray":multiple=l+1
	if n=="Eldritch Blast":multiple=1+int(h.level>=5)+int(h.level>=11)
	var surge_saves=h.get("chaos_save",false) and (x.save>=0 or n=="Ice Knife")
	if surge_saves:h.erase("chaos_save")
	var surge_max=h.get("chaos_max",false) and x.k=="damage"
	if surge_max:h.erase("chaos_max")
	var base_faces=[]
	var base=amount(g,h,n,l,meta=="Empowered Spell",false,surge_max,base_faces)
	if surge_max:g.combat_note("Wild Magic • maximum damage dice for "+n+".")
	var mixed={"Flame Strike":["radiant",l],"Ice Storm":["cold",4]}.get(n,[])
	var secondary=0
	if mixed:
		secondary=dice(g,mixed[1],6,base_faces,surge_max)
		g.combat_note("%s • %dd6 %s = %d"%[n,mixed[1],mixed[0],secondary],"damage")
	if x.k=="damage" and x.l==0 and W.druid(h) and h.level>=7 and h.get("fury","")=="Potent Spellcasting":base=g.adjust(h,"Potent Spellcasting",base,base+g.mod(h.stats[4]))

	if h.get("subclass","")=="Evoker" and h.level>=10 and x.school=="evocation":base=g.adjust(h,"Empowered Evocation",base,base+g.mod(h.stats[3]))
	if h.get("subclass","")=="Draconic Sorcery" and h.level>=6 and x.el==h.get("affinity","fire"):base=g.adjust(h,"Elemental Affinity",base,base+g.mod(h.stats[5]))
	if x.k=="damage" and not per_ray:base=Origin.damage_penalty(g,h,base)
	# Save-based spells use one damage pool, even when several targets roll.
	if x.k=="damage" and not per_ray:
		await g.Damage.play(g,epoch,n,p,base_faces,base+secondary,false,{"shared":x.save>=0,"maxed":surge_max})
		if epoch!=g.generation:return
	var quota=2+l
	for j in g.units.size():
		var t=g.units[j]
		if t.get("banished",false) or t.get("astral",false) or t.has("swallowed_by") or t.get("pending_arrival",false) or not g.footprint_cells(j,t.pos).any(func(c):return cells.has(c)):continue
		if (n=="Bane" and not t.hero or n=="Bless" and t.hero) and t.hp>0:
			if quota<=0:continue
			quota-=1
		if x.k=="light":continue
		if n=="Ice Knife" and j!=g.occupant(p):continue
		if x.k in FRIEND:
			if not t.hero or not valid_friend(t,n):continue
			if x.k in ["armor","ward","bless","swift","summon"]:
				var info={"armor":("unarmored defense" if n=="Mage Armor" else "+2 AC"),"ward":"%d temporary HP"%base,"bless":"+1d4 radiant per weapon hit" if n=="Divine Favor" else "+1d4 attacks and saves","swift":"10 rounds • double speed, +2 AC, DEX save advantage, extra limited action" if n=="Haste" else "+10 ft","summon":"+1d6 + %d damage"%l}
				g.combat_note(t.name+" • "+n+" • "+info[x.k])
			match x.k:
				"heal","revive":
					if x.k=="revive":g.Bestiary.revive_drain(t)
					var add=1 if x.k=="revive" else mini(t.max_hp-t.hp,base)
					t.dead=false
					if t.hp==0:g.revive(j)
					t.hp+=add
					if add>0:g.ExtendedSpecies.magically_healed(t)
					g.Records.heal(h,t,add)
					g.play_sound("heal")
					g.combat_note("%s restores %d HP."%[t.name,add])
				"stabilize":g.FirstAid.stabilize(t)
				"armor":
					if n=="Mage Armor":g.Durations.apply(g,t,n,j,l)
					else:g.Focus.apply(t,"guard",2,caster)
				"cleanse":
					if n=="Lesser Restoration":g.Bestiary.lesser(g,j,h.get("spell_mode",0))
					else:g.combat_note(t.name+" • "+g.Bestiary.greater(t,h.get("spell_mode",0)),"restore")
				"swift":
					if n=="Haste":g.Focus.haste(g,idx,j)
					else:
						if not t.longstrider and j==idx and not t.get("restrained",false):
							var gain=20 if t.get("haste",false) else 10
							t.remaining+=gain
							t.turn_speed+=gain
						if n=="Longstrider":g.Durations.apply(g,t,n,j,l)
						else:g.Focus.apply(t,"longstrider",true,caster)
				"ward":g.Focus.apply(t,"buffer",maxi(t.get("buffer",0),base),caster)
				"bless":
					if n=="Divine Favor":g.Durations.apply(g,t,n,j,l)
					else:g.Focus.apply(t,"blessed",1,caster)
				"summon":g.Focus.apply(t,"companion",l,caster)
			continue
		if t.hp<=0 or x.k not in ["damage","snare","bind","mark","hex"]:continue
		if t.hero:
			if x.k!="damage" and n!="Faerie Fire":continue
			if safe_allies(h,n):
				g.combat_note(t.name+" • Protected from "+n)
				continue
			if protected_count>0:
				protected_count-=1
				g.combat_note(t.name+" • Careful Spell • no damage")
				continue
		var saved=false
		if x.save>=0:
			var save_mod=g.saving_bonus(j,x.save)+g.SiegeHeight.save_cover(g,h.pos if x.s in ["","line","cone","chain"] else p,j,x.save)
			var heightened=meta=="Heightened Spell" and not t.hero
			if heightened:meta=""
			var trace={"magical":true,"element":x.el,"condition":"restrained" if x.k=="snare" else ""}
			var die=g.Focus.save_die(g,j,x.save,surge_saves or heightened or (n=="Shatter" and g.ExtendedSpecies.target_type(t,"construct")),trace)
			die=g.NewPaths.fanatical(g,t,die,save_mod,dc)
			saved=die>0 and die+save_mod>=dc
			if x.k=="damage":
				var evade=x.save==1 and Kit.index(t) in [3,8] and t.level>=7
				var avoid=n=="Disintegrate" or (x.l==0 and not (h.get("subclass","")=="Evoker" and h.level>=3))
				trace.feedback={"tag":"NO DAMAGE","detail":"A successful save negates the damage."} if saved and avoid and not evade else g.Effects.damage_result(saved,evade)
			await g.Aoe.reveal(g,j,x.save,dc,n,epoch,trace,die,save_mod,saved)
			if epoch!=g.generation:return
		if n=="Ray of Enfeeblement":
			if saved:
				g.Effects.apply_penalty(t,"sap",n);t.ray_sap_by=idx
				g.Focus.end(g,idx)
			else:g.Charms.add(g,idx,j,n,l,dc)
			continue
		if x.k!="damage":
			if saved:continue
			match x.k:
				"snare":g.Focus.apply(t,"restrained",true,caster)
				"mark":g.Focus.mark(g,idx,j)
				"hex":
					if n=="Bane":g.Focus.apply(t,"bane",true,caster)
					elif n=="Faerie Fire":
						g.Focus.apply(t,"outlined",true,caster)
						g.Stealth.reveal(g,t,n)
					g.combat_note(t.name+" • "+n+" takes effect.")
				"bind":
					g.Focus.apply(t,"bound",true,caster)
					W.leave(g,j,"incapacitated")
			if not Cat.RULES.has(n):g.combat_note(t.name+" • "+HELP[x.k])
			continue
		if n=="Magic Missile":
			var blocked=await g.Triggers.missiles(g,idx,j,multiple,epoch)
			if g.generation!=epoch:return
			if blocked:continue
		for ray in multiple:
			if t.hp<=0 or h.hp<=0:break
			var crit=false
			var roll={}
			var faces=base_faces.duplicate() if ray==0 or surge_max else []
			var dmg=base if ray==0 or surge_max else amount(g,h,n,l,false,false,false,faces)
			var pre_save=dmg
			var extra=secondary
			if x.hit:
				var title=n+(" "+str(ray+1) if multiple>1 else "")
				roll=await g.visible_attack(idx,j,title,attack,x.r>5 and n!="Thorn Whip",x.r,epoch,meta=="Seeking Spell")
				if roll.is_empty():return
				await g.spell_effect(n,h.pos,t.pos,cells,epoch,roll.hit)
				if epoch!=g.generation:return
				if roll.rerolled:meta=""
				crit=roll.critical
				if not roll.hit:
					if x.l==0 and h.get("subclass","")=="Evoker" and h.level>=3:dmg=g.adjust(t,"Potent Cantrip",dmg,floori(dmg/2.0))
					else:continue
				if crit:dmg=g.adjust(t,"Critical damage",dmg,dmg+amount(g,h,n,l,false,true,surge_max,faces))
				if roll.hit:pre_save=dmg
			elif per_ray:
				await g.spell_effect(n,h.pos,t.pos,cells,epoch)
				if epoch!=g.generation:return
			if per_ray:
				dmg=Origin.damage_penalty(g,h,dmg)
				pre_save=dmg
			var hex_bonus=0
			var giant={}
			if x.hit and roll.get("hit",false):giant=g.SpeciesCore.extra_on_hit(g,h,t,crit)
			if per_ray:
				if x.hit and roll.get("hit",false):hex_bonus=g.ControlMagic.hex_damage(g,idx,j,crit,faces)
				var label=n+("  %d/%d"%[ray+1,multiple] if multiple>1 else "")
				await g.Damage.play(g,epoch,label,t.pos,faces,pre_save+extra+hex_bonus,crit,{"quick":multiple>1,"maxed":surge_max})
				if epoch!=g.generation:return
			if x.save==1 and Kit.index(t) in [3,8] and t.level>=7:
				dmg=g.adjust(t,"Evasion",dmg,0 if saved else floori(dmg/2.0))
				if extra:extra=g.adjust(t,"Evasion • "+mixed[0],extra,0 if saved else floori(extra/2.0))
			elif saved:
				var negate=n=="Disintegrate" or (x.l==0 and not (h.get("subclass","")=="Evoker" and h.level>=3))
				dmg=g.adjust(t,"Successful save",dmg,0 if negate else floori(dmg/2.0))
				if extra:extra=g.adjust(t,"Successful save • "+mixed[0],extra,floori(extra/2.0))
			if n=="Ray of Sickness" and not g.Bestiary.poison_immune(g,t):
				if not t.has("ray_sickness"):t.ray_sickness={}
				t.ray_sickness[idx]=g.round_no+1;t.spell_poison=true
				g.combat_note(t.name+" • Poisoned until the end of "+h.name+"'s next turn.")
			if n=="Chill Touch":
				t.chill_by=idx
				t.chill_until=g.round_no+1
				g.combat_note(t.name+" • Healing blocked through the caster’s next turn.")
			if n=="Thunderwave" and not saved:
				var delta=(t.pos-h.pos).sign()
				var moved=0
				for step in 2:
					if not g.footprint_clear(j,t.pos+delta,false):break
					var old=t.pos
					t.pos+=delta
					moved+=5
					await g.Zones.moved(g,j,old,epoch)
					if epoch!=g.generation:return
					if t.hp<=0:break
				g.combat_note("%s • Thunderwave pushes %d ft."%[t.name,moved])
			if t.hp<=0 and not t.hero:continue
			if not dmg and not extra and not hex_bonus:continue
			dmg=g.element_damage(t,"psychic" if h.get("psychic",false) else x.el,dmg)
			var radiant=x.el=="radiant" and dmg>0
			if extra:
				extra=g.element_damage(t,mixed[0],extra)
				radiant=radiant or (mixed[0]=="radiant" and extra>0)
				g.combat_note("%s • %d %s + %d %s"%[t.name,dmg,x.el,extra,mixed[0]],"damage")
				dmg+=extra
			if hex_bonus:dmg+=g.element_damage(t,"necrotic",hex_bonus)
			if giant.get("amount",0)>0:dmg+=g.element_damage(t,giant.element,giant.amount)
			if dmg<=0:continue
			if n=="Harm" and dmg>=t.hp:dmg=g.adjust(t,"Harm • minimum 1 HP",dmg,t.hp-1)
			if n=="Guiding Bolt":
				if not t.has("spell_ranks"):t.spell_ranks={}
				t.spell_ranks[n]=l
				t.guiding_until=g.round_no+1;t.guide=idx
			if n=="Starry Wisp":
				t.wisp_by=idx
				g.Stealth.reveal(g,t,"Starry Wisp")
				g.combat_note(t.name+" • Marked by starlight until "+h.name+"’s next turn.")
			if n=="Ray of Frost":g.Effects.apply_penalty(t,"slow",n);g.combat_note(t.name+" • Ray of Frost • slowed")
			if n=="Shocking Grasp":t.reaction=false;g.combat_note(t.name+" • Shocking Grasp • reaction lost")
			if n=="Vicious Mockery":g.Effects.apply_penalty(t,"sap",n);g.combat_note(t.name+" • Vicious Mockery • disadvantage")
			var prior=t.hp
			await g.wizard_damage(j,dmg,crit,epoch,true,n,idx,radiant)
			if epoch!=g.generation:return
			if t.hp<prior:
				await g.ExtendedSpecies.life_drain(g,idx,j,epoch)
				if epoch!=g.generation:return
			if n=="Thorn Whip" and t.hp>0 and int(h.get("spell_mode",0))==0 and t.get("footprint",1)<=2 and not str(t.get("race","")).begins_with("Huge") and not str(t.get("race","")).begins_with("Gargantuan"):
				for step in 2:
					var toward=(h.pos-t.pos).sign()
					if toward==Vector2i.ZERO or not g.footprint_clear(j,t.pos+toward,false):break
					var old=t.pos;t.pos+=toward
					await g.Zones.moved(g,j,old,epoch)
					if epoch!=g.generation:return
			if n=="Vampiric Touch" and g.ExtendedSpecies.can_heal(h) and not h.has("chill_until"):
				var before=h.hp
				h.hp=g.adjust(h,"Vampiric Touch • HP",h.hp,mini(h.max_hp,h.hp+floori((prior-t.hp)/2.0)))
				if h.hp>before:g.ExtendedSpecies.magically_healed(h)
				g.Records.heal(h,h,h.hp-before)
			Kit.kill(g,h,t)
	if n=="Ice Knife":
		await g.Impact.shatter(g,idx,p,l,dc,epoch,protected_count,surge_max,surge_saves)
		if epoch!=g.generation:return
	await g.Surge.after(g,idx,slot_spent,epoch)
	if epoch!=g.generation:return
	g.arena.fx.clear()
	g.busy=false
	g.check_end()
	g.refresh_combat()

# Cantrips, leveled spells and Mystic Arcanum have independent allowances.
static func limits(h):
	var j=Kit.index(h)
	var lv=int(h.level)
	var c={1:3,5:2,6:3,7:2,10:4,11:2}.get(j,0)
	if j==7 and h.get("primal","")=="Magician":c+=1
	if c:c+=int(lv>=4)+int(lv>=10)
	var p=[4,5,6,7,9,10,11,12,14,15,16,16][lv-1]
	if j==10 and lv<3:p=2*lv
	if j in [2,9]:p=[2,3,4,5,6,6,7,7,9,9,10,10][lv-1]
	if j==11:p=[2,3,4,5,6,7,8,9,10,10,11,11][lv-1]
	return [c,p,int(j==11 and lv>=11)]
static func category(h,n):
	return 0 if ALL[n].l==0 else (2 if Kit.index(h)==11 and ALL[n].l==6 else 1)
static func choices(g,h,learning=false):
	var pool=available(g,h,false,learning).filter(func(n):return not always(h,n))
	pool.sort_custom(func(a,b):return a<b if ALL[a].l==ALL[b].l else ALL[a].l<ALL[b].l)
	return pool
static func capped(g,h,source,fill=false):
	var left=limits(h)
	var out=[]
	var pool=choices(g,h)
	var picks=source.duplicate()
	if fill:
		picks+=["Fire Bolt","Ray of Frost","Shocking Grasp","Acid Splash","Eldritch Blast","Vicious Mockery","Sacred Flame","Guidance","Druidcraft","Thorn Whip","Magic Missile","Burning Hands","Cure Wounds","Healing Word","Bless","Entangle","Faerie Fire","Hex","Armor of Agathys","Shield","Mage Armor","Detect Magic","Knock","Fireball"]+pool
	for n in picks:
		if n in out or n not in pool:continue
		var k=category(h,n)
		if left[k]>0:
			left[k]-=1
			out.append(n)
	return out
static func init_list(g,h):
	if not Kit.caster(h):return
	ensure_book(g,h)
	h.prepared=capped(g,h,h.get("prepared",[]),true)
	h.spell_limits=true

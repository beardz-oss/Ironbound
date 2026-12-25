extends RefCounted
# Revised subclasses where published; legacy XGtE options enter at level 3.
const NAMES=["Samurai","Diviner","Fey Wanderer","Scout","Path of the Zealot","College of Swords","War Domain","Circle of Dreams","Warrior of Mercy","Oath of the Ancients","Clockwork Sorcery","Celestial Patron"]
const HELP={
"Samurai":"Legacy XGtE • Fighting Spirit: bonus action, advantage on weapon attacks this turn and 5 temporary HP (10 at level 10), three uses/long rest. Level 7: Wisdom save proficiency and Wisdom added to Persuasion. Level 10: regain one Spirit at initiative if empty.",
"Diviner":"2024 • Portent: roll two d20s after a long rest. Arm one for a visible creature’s next attack or save before it rolls; one replacement per turn. Level 6: divination spells refund a lower slot, at most level 5. Level 10: once per rest, bonus-action sight of invisible creatures. Darkvision and language reading are reference-only. Portent currently covers combat attacks and saves.",
"Fey Wanderer":"2024 • Dreadful Strikes: +1d4 psychic per creature per turn (1d6 at level 11). Wisdom improves Charisma checks. Extra fey spells. Level 7: advantage against charm and fear; Beguiling Twist is not yet supported. Level 11: a free Summon Fey each long rest, using Ironbound’s companion-bonus representation.",
"Scout":"Legacy XGtE • Expertise in Nature and Survival. Skirmisher: when an enemy ends within 5 feet, reaction to move up to half speed without opportunity attacks. Level 9: +10 feet speed.",
"Path of the Zealot":"2024 • First weapon hit on your turn while raging: +1d6 + half Barbarian level, radiant or necrotic. Four d12 healing dice/long rest, spend as bonus action. Level 6: Fanatical Focus save reroll once per Rage. Level 10: Zealous Presence gives nearby allies attack/save advantage until your next turn.",
"College of Swords":"Legacy XGtE • Dueling fighting style; +10 feet movement when taking Attack. Spend Inspiration on a hit for Defensive, Slashing or Mobile Flourish, once per turn. Extra Attack at level 6. Choose the flourish before attacking; it spends only on a hit.",
"War Domain":"2024 • War Priest: Wisdom uses per short/long rest, a bonus-action weapon attack. Guided Strike: Channel Divinity gives +10 to an attack after rolling. Level 6: Channel Divinity creates Shield of Faith or Spiritual Weapon without a slot or concentration for one minute. Domain spells remain prepared.",
"Circle of Dreams":"Legacy XGtE • Balm: Druid level d6 healing pool, bonus action within 120 feet, up to half level dice; also one temporary HP per die. Level 6: a warded camp reduces nighttime encounter risk (Ironbound adaptation). Level 10: five Hidden Paths teleports/long rest, self 60 feet as bonus action or touched ally 30 feet as action.",
"Warrior of Mercy":"2024 • Hand of Healing: Magic action, 1 Focus, Martial Arts die + Wisdom. Hand of Harm: 1 Focus after an unarmed hit, once per turn, same necrotic amount. Level 6: healing can remove blindness, deafness, paralysis, poison or stun; Harm poisons until your next turn. Flurry can replace strikes with healing. Level 11: enhanced Flurry uses Wisdom/long rest.",
"Oath of the Ancients":"2024 • Nature’s Wrath: Magic action, Channel Divinity; all qualifying enemies within 15 feet make STR saves or become Restrained, repeating at each turn’s end for one minute. Level 7: allies within 10 feet resist necrotic, psychic and radiant damage. Oath spells remain prepared.",
"Clockwork Sorcery":"2024 • Arm Restore Balance on a creature: reaction cancels its next advantage/disadvantage roll within 60 feet. Charisma uses/long rest. Level 6 Bastion of Law: action, 1–5 Sorcery Points, grant that many d8 damage-reduction dice within 30 feet. Wards persist until a long rest; only one ward per sorcerer.",
"Celestial Patron":"2024 • Healing Light: bonus action within 60 feet; level + 1 d6 pool, up to Charisma dice per use, recharges on long rest. Level 6: radiant resistance and Charisma to one fire/radiant spell damage roll against one target. Level 10: Celestial Resilience grants temporary HP after a rest."}
const SPELLS={
"Fey Wanderer":["Charm Person","Misty Step","Summon Fey","Dimension Door"],
"War Domain":["Guiding Bolt","Shield of Faith","Magic Weapon","Spiritual Weapon","Crusader's Mantle","Spirit Guardians","Fire Shield","Freedom of Movement","Hold Monster","Steel Wind Strike"],
"Oath of the Ancients":["Ensnaring Strike","Speak with Animals","Misty Step","Moonbeam","Plant Growth","Protection from Energy"],
"Clockwork Sorcery":["Aid","Alarm","Lesser Restoration","Protection from Evil and Good","Dispel Magic","Protection from Energy","Freedom of Movement","Summon Construct","Greater Restoration","Wall of Force"],
"Celestial Patron":["Light","Sacred Flame","Cure Wounds","Guiding Bolt","Aid","Lesser Restoration","Daylight","Revivify","Guardian of Faith","Wall of Fire","Greater Restoration","Summon Celestial"]}
static func path(h):return h.get("subclass","") if h.get("level",1)>=3 else ""
static func state(h):
	if not h.has("path_state"):h.path_state={}
	return h.path_state
static func rest(g,h,full):
	if full:
		h.erase("law_dice");h.erase("law_owner")
	if path(h) not in NAMES:return
	var s=state(h)
	if s.get("path","")!=path(h):full=true
	if full:
		h.path_state={"path":path(h)};s=h.path_state
		s.spirit=3;s.healing=h.level+(1 if path(h)=="Celestial Patron" else 0)
		if path(h)=="Path of the Zealot":s.healing=4
		s.paths=5;s.presence=1;s.balance=maxi(1,g.mod(h.stats[5]));s.portents=[g.rng.randi_range(1,20),g.rng.randi_range(1,20)] if path(h)=="Diviner" else []
		s.channel=2+int(h.level>=6);s.mercy=maxi(1,g.mod(h.stats[4]));s.free_fey=1
		h.erase("law_dice");h.erase("law_owner")
	if full or path(h)=="War Domain":s.priest=maxi(1,g.mod(h.stats[4]))
	if not full:s.channel=mini(2+int(h.level>=6),s.get("channel",0)+1)
	resilience(g,h)
	if path(h)=="Diviner":
		s.erase("eye_used");h.erase("third_eye");h.erase("chaos_sight")
static func resilience(g,h):
	if path(h)=="Celestial Patron" and h.level>=10:
		h.field_buffer=maxi(h.get("field_buffer",0),h.level+g.mod(h.stats[5]))
		if g.campaign:
			for t in g.adventure_members():
				if t.id!=h.id:t.field_buffer=maxi(t.get("field_buffer",0),int(h.level/2)+g.mod(h.stats[5]))
static func ensure(g,h):
	if not h.has("path_state") or state(h).get("path","")!=path(h):rest(g,h,true)
	if path(h)=="College of Swords" and h.get("style","") not in ["Dueling","Two-Weapon Fighting"]:h.style="Dueling"
	return state(h)
static func sync(h,u):
	if u.has("path_state"):h.path_state=u.path_state.duplicate(true)
	for k in ["law_dice","law_owner","third_eye","chaos_sight"]:
		if u.has(k):h[k]=u[k]
		else:h.erase(k)
static func skill(g,h,n,base):
	var p=path(h)
	if p=="Scout" and n in ["Nature","Survival"]:
		var trained=n in h.get("skills","");var expert=n+" (Expertise)" in h.get("skills","")
		return base+g.Progress.pb(h.level)*(0 if expert else 1 if trained else 2)
	if p=="Fey Wanderer" and n in ["Deception","Intimidation","Performance","Persuasion"]:return base+maxi(1,g.mod(h.stats[4]))
	if p=="Samurai" and h.level>=7 and n=="Persuasion":return base+g.mod(h.stats[4])
	return base
static func saving(g,h,stat):return g.Progress.pb(h.level) if path(h)=="Samurai" and h.level>=7 and stat==4 else 0
static func reasons(g,h,_t,adv,_dis):
	if h.get("fighting_spirit",-1)==g.turn_stamp:adv.append("Fighting Spirit")
	if h.has("zealous_by"):adv.append("Zealous Presence")
static func start(g,h):
	h.erase("flourish_ac");h.erase("mercy_flurry_left")
	if h.get("war_spirit_until",99999)<=g.round_no:h.erase("spirit");h.erase("war_spirit_until")
	if h.get("fey_until",99999)<=g.round_no:h.erase("companion");h.erase("fey_until")
	for t in g.units:
		if t.get("zealous_by",-1)==g.units.find(h):t.erase("zealous_by")
		if t.get("mercy_by",-1)==g.units.find(h):t.erase("mercy_by");t.erase("mercy_poison")
static func initiative(g,h):
	if path(h) not in NAMES:return
	var s=ensure(g,h)
	if path(h)=="Samurai" and h.level>=10 and s.get("spirit",0)==0:s.spirit=1
static func button(g,h,b):
	if path(h) not in NAMES:return false
	ensure(g,h);b.visible=h.hero and not h.has("guest_key")
	b.text=path(h)+" abilities";b.tooltip_text="Open ability choices • No action or resource cost\nHover over an ability for its effect, cost and requirements.\n\n"+HELP[path(h)]+"\n\n"+resource_text(h)
	b.disabled=g.end_button.disabled
	return true
# Button help describes the implemented effect and the current hero's resources.
static func zealot_tip(h,n):
	var s=state(h)
	match n:
		"Warrior of the Gods":
			return "Heal yourself • Bonus action\n\nChoose how many of your remaining d12 healing dice to roll. Each die restores 1–12 HP, up to your maximum HP. This heals only you, and you do not need to be raging.\n\n%d of 4 dice remaining. All four return after a long rest. Opening the dice chooser spends nothing; choosing a roll spends those dice and your bonus action."%s.get("healing",0)
		"Divine Fury • Radiant","Divine Fury • Necrotic":
			var element="radiant" if n.ends_with("Radiant") else "necrotic"
			return "Choose %s damage • No action or resource cost\n\nWhile Raging, your first weapon hit on your turn automatically adds 1d6 + %d %s damage (half your Barbarian level, rounded down). Misses do not trigger it.\n\nChoose before attacking. The two types do not stack. This choice does not start Rage or attack. %s\n\nCurrent choice: %s."%[element,int(h.level/2),element,"Radiant is holy/light energy. Enemy resistances and immunities apply." if element=="radiant" else "Necrotic is life-withering energy. Enemy resistances and immunities apply.",s.get("fury","radiant").capitalize()]
		"Zealous Presence":
			return "Rally nearby allies • Bonus action\n\nConscious allies within 60 feet gain Advantage on attack rolls and saving throws until the start of your next turn. Advantage means rolling two d20s and keeping the higher. This does not benefit your own rolls.\n\nOne free use per long rest; further uses spend one Rage use each. You do not need to be raging.\nAvailable now: %d free use • %d Rage uses."%[s.get("presence",0),h.get("power",0)]
		"Fanatical Focus":
			return "Automatic protection • No action\n\nWhile Raging, a failed saving throw is automatically rerolled once per Rage, adding your Rage damage bonus to the new roll. You must use the new result, even if it still fails. Starting another Rage refreshes this ability.\n\nCurrent Rage: "+("already used" if h.get("fanatical_used",false) else "ready" if h.get("rage",false) else "not raging")+"."
	return ""
static func explain_button(b,body):
	b.set_script(preload("res://trait_chip.gd"))
	b.set("explanation",body);b.tooltip_text=body

static func menu(g,h):
	var s=ensure(g,h);var d=AcceptDialog.new();d.title=h.name+" • "+path(h);g.add_child(d)
	var p=g.book_frame(d,Color("#20343b"))
	g.label(p,"Heal yourself or choose the extra damage for your Rage. Hover over a button for its effect and cost." if path(h)=="Path of the Zealot" else HELP[path(h)],16)
	var options=[]
	match path(h):
		"Samurai":options=["Fighting Spirit"]
		"Diviner":
			for n in s.get("portents",[]).size():
				var portent_button=g.button(p,"Portent %d • choose a creature"%s.portents[n],func():d.queue_free();portent_menu(g,h,n))
				portent_button.tooltip_text=preload("res://ability_help.gd").action(g,h,"Portent")+"\nStored result: %d."%s.portents[n]
			if h.level>=10:options=["Third Eye • See Invisibility"]
			g.label(p,"Darkvision and language reading are reference features; Ironbound does not model ordinary darkness or unknown writing.",14)
		"Fey Wanderer":
			if h.level>=11:options=["Fey Reinforcements"]
		"Scout":g.label(p,"Skirmisher is offered at the end of an adjacent enemy’s turn. Expertise and mobility apply automatically.",16)
		"Path of the Zealot":
			options=["Warrior of the Gods","Divine Fury • Radiant","Divine Fury • Necrotic"]
			if h.level>=10:options.append("Zealous Presence")
		"College of Swords":options=["Defensive Flourish","Slashing Flourish","Mobile Flourish","Cancel Flourish"]
		"War Domain":
			options=["War Priest"]
			if h.level>=6:options.append_array(["War God’s Blessing","War God’s Weapon"])
		"Circle of Dreams":
			options=["Balm of the Summer Court"]
			if h.level>=10:options.append_array(["Hidden Paths","Hidden Paths • Ally"])
		"Warrior of Mercy":
			options=["Hand of Healing","Hand of Harm • Toggle","Healing Flurry"]
			if h.get("mercy_flurry_left",0)>0:options.append("Continue Healing Flurry")
		"Oath of the Ancients":options=["Nature’s Wrath"]
		"Clockwork Sorcery":
			options=["Restore Balance"]
			if state(h).has("balance_target"):options.append("Cancel Restore Balance")
			if h.level>=6:options.append("Bastion of Law")
		"Celestial Patron":options=["Healing Light"]
	for n in options:
		var b=g.button(p,n,func():d.hide();d.queue_free();activate(g,h,n))
		b.tooltip_text=preload("res://ability_help.gd").action(g,h,n)
		if path(h)=="Path of the Zealot":
			explain_button(b,zealot_tip(h,n))
			if n.begins_with("Divine Fury") and n.ends_with(s.get("fury","radiant").capitalize()):b.text+=" • Selected"
	if path(h)=="Path of the Zealot" and h.level>=6:
		preload("res://trait_chip.gd").add(g,p,"Fanatical Focus • Automatic",zealot_tip(h,"Fanatical Focus"))
	g.label(p,"Resources: "+resource_text(h),14,Color("#b6d6cc"))
	d.confirmed.connect(d.queue_free);d.canceled.connect(d.queue_free);g.popup_safe(d,Vector2i(630,560))
static func resource_text(h):
	var s=state(h)
	match path(h):
		"Samurai":return "%d / 3 Fighting Spirit"%s.get("spirit",3)
		"Diviner":return "Portents: "+str(s.get("portents",[]))
		"Path of the Zealot":return "%d / 4 d12 healing dice • Divine Fury: %s"%[s.get("healing",0),s.get("fury","radiant").capitalize()]
		"Celestial Patron","Circle of Dreams":return "%d healing dice"%s.get("healing",0)
		"War Domain":return "%d War Priest • %d Channel Divinity"%[s.get("priest",0),channels(h)]
		"Clockwork Sorcery":return "%d Restore Balance • %d Sorcery Points"%[s.get("balance",0),h.get("sp",0)]
		"Oath of the Ancients":return "%d Channel Divinity"%s.get("channel",0)
		"Warrior of Mercy":return "%d Focus"%h.get("power",0)
		"College of Swords":return "%d Inspiration"%h.get("power",0)
	return "Passives active at their listed levels."
static func targets(g,h,title,range_,callback,enemies=false):
	var actor=g.units.find(h)
	g.MapTargets.single(g,title,func(j):
		var t=g.units[j]
		if t.get("dead",false) or t.hero==enemies or (enemies and t.hp<=0) or g.unit_distance(actor,j,h.pos,t.pos)>range_ or not g.visible_between(h.pos,t.pos):return false
		if title=="War Priest":return g.legal_attack(actor,j)
		if title in ["Healing Light","Balm of the Summer Court","Hand of Healing","Healing Flurry"] and t.has("chill_until"):return false
		return true,func(j):await callback.call(g.units[j]),range_)
static func activate(g,h,n):
	if g.busy or g.finished or g.units[g.order[g.turn]]!=h or not g.Triggers.capable(h):return
	var s=ensure(g,h)
	match n:
		"Fighting Spirit":
			if h.bonus_spent or s.get("spirit",0)<=0:return
			h.bonus_spent=true;s.spirit-=1;h.fighting_spirit=g.turn_stamp;h.buffer=maxi(h.get("buffer",0),10 if h.level>=10 else 5)
		"Divine Fury • Radiant":s.fury="radiant"
		"Divine Fury • Necrotic":s.fury="necrotic"
		"Defensive Flourish","Slashing Flourish","Mobile Flourish":h.flourish=n
		"Cancel Flourish":h.erase("flourish")
		"Hand of Harm • Toggle":s.harm=not s.get("harm",false)
		"Warrior of the Gods","Balm of the Summer Court","Healing Light","Hand of Healing","Healing Flurry":
			if n=="Warrior of the Gods":healing_dice(g,h,h,n)
			else:targets(g,h,n,120 if n=="Balm of the Summer Court" else 60 if n=="Healing Light" else 5,func(t):healing_dice(g,h,t,n))
		"Zealous Presence":
			if h.bonus_spent:return
			if s.get("presence",0)<=0:
				if h.power<=0:return
				h.power-=1
			else:s.presence-=1
			h.bonus_spent=true
			for t in g.units:
				if t.hero and t!=h and t.hp>0 and g.distance_ft(h.pos,t.pos)<=60:t.zealous_by=g.units.find(h)
		"War Priest":
			if h.bonus_spent or s.get("priest",0)<=0:return
			targets(g,h,n,240,func(t):
				var i=g.units.find(h);var j=g.units.find(t)
				if h.bonus_spent or s.get("priest",0)<=0 or not g.legal_attack(i,j):return
				h.bonus_spent=true;s.priest-=1;g.busy=true;await g.resolve_attack(i,j,true,g.generation);g.busy=false;g.refresh_combat(),true)
		"War God’s Blessing":
			if channels(h)<=0 or h.bonus_spent:return
			targets(g,h,n,60,func(t):
				if h.bonus_spent or channels(h)<=0:return
				h.bonus_spent=true;spend_channel(h);t.war_shield=g.round_no+10;g.refresh_combat())
		"Nature’s Wrath":
			if channels(h)<=0 or g.Focus.normal(h)<=0:return
			if not g.use_action():return
			spend_channel(h)
			var epoch=g.generation;g.busy=true
			for j in g.units.size():
				var t=g.units[j]
				if t.hero or t.hp<=0 or g.distance_ft(h.pos,t.pos)>15 or not g.visible_between(h.pos,t.pos):continue
				var dc=8+g.Progress.pb(h.level)+g.mod(h.stats[5]);var trace={};var die=g.Focus.save_die(g,j,0,false,trace);var b=g.saving_bonus(j,0)
				await g.check_animation(t.pos,die+b,dc,b,epoch,"Nature’s Wrath • STR save",{},trace)
				if epoch!=g.generation:return
				if die+b<dc and not "restrained" in g.ControlMagic.immunities(t):t.nature_wrath={"dc":dc,"until":g.round_no+10};t.restrained=true
			g.busy=false
		"Third Eye • Darkvision","Third Eye • See Invisibility":
			if h.bonus_spent or s.get("eye_used",false):return
			h.bonus_spent=true;s.eye_used=true;h.third_eye=n
			if n.ends_with("Invisibility"):h.chaos_sight=true
		"Hidden Paths • Ally":
			if g.Focus.normal(h)<=0 or s.get("paths",0)<=0:return
			targets(g,h,n,5,func(t):h.path_ally=g.units.find(t);g.Paths.aim(g,"Hidden Paths • Ally"))
		"War God’s Weapon":
			if h.bonus_spent or channels(h)<=0:return
			g.Paths.aim(g,"War God’s Weapon")
		"Continue Healing Flurry":
			if h.get("mercy_flurry_left",0)<=0:return
			targets(g,h,n,5,func(t):flurry_strike(g,h,t),true)
		"Hidden Paths":
			if h.bonus_spent or s.get("paths",0)<=0:return
			g.Paths.aim(g,"Hidden Paths")
		"Fey Reinforcements":
			if g.Focus.normal(h)<=0 or s.get("free_fey",0)<=0:return
			if not g.use_action():return
			s.free_fey-=1;h.companion=3;h.fey_until=g.round_no+10
		"Cancel Restore Balance":s.erase("balance_target")
		"Restore Balance":
			g.MapTargets.single(g,n,func(j):return g.units[j].hp>0 and g.unit_distance(g.units.find(h),j,h.pos,g.units[j].pos)<=60 and g.visible_between(h.pos,g.units[j].pos),func(j):s.balance_target=j,60)

		"Bastion of Law":
			if g.Focus.normal(h)<=0 or h.get("sp",0)<=0:return
			targets(g,h,n,30,func(t):ward_menu(g,h,t))
	g.combat_note(h.name+" • "+n,"status");g.refresh_combat()
static func healing_dice(g,h,t,n):
	var s=ensure(g,h);var maximum=1
	if n=="Warrior of the Gods":maximum=s.get("healing",0)
	if n=="Balm of the Summer Court":maximum=mini(s.get("healing",0),maxi(1,int(h.level/2)))
	if n=="Healing Light":maximum=mini(s.get("healing",0),maxi(1,g.mod(h.stats[5])))
	if n=="Healing Flurry":maximum=(3 if h.level>=10 else 2) if h.level>=11 and s.get("mercy",0)>0 else 1
	var d=AcceptDialog.new();d.title=n+" → "+t.name;g.add_child(d);var p=g.book_frame(d,Color("#20343b"))
	for count in range(1,maximum+1):
		var b=g.button(p,"Roll %dd12 • Heal yourself"%count if n=="Warrior of the Gods" else "Use %d %s"%[count,"healing strikes" if n=="Healing Flurry" else "dice"],func():d.queue_free();heal(g,h,t,count,n))
		if n!="Warrior of the Gods":b.tooltip_text=preload("res://ability_help.gd").action(g,h,n)+"\n\nThis choice spends %d %s on %s."%[count,"healing replacements" if n=="Healing Flurry" else "Focus" if n=="Hand of Healing" else "healing dice",t.name]
		if n=="Warrior of the Gods":explain_button(b,"Bonus action • Spend %d healing %s\n\nRoll %dd12 to restore %d–%d HP to yourself, capped at your maximum HP. You are missing %d HP.\n\n%d healing dice will remain. Spent dice return after a long rest."%[count,"die" if count==1 else "dice",count,count,count*12,maxi(0,h.max_hp-h.hp),maximum-count])
	d.confirmed.connect(d.queue_free);g.popup_safe(d,Vector2i(450,370))
static func heal(g,h,t,count,n):
	var s=ensure(g,h);var mercy=n in ["Hand of Healing","Healing Flurry"]
	var range_=120 if n=="Balm of the Summer Court" else 60 if n=="Healing Light" else 5
	if count<1 or t.get("dead",false) or t.has("chill_until") or not g.visible_between(h.pos,t.pos) or g.distance_ft(h.pos,t.pos)>range_:return false
	if n=="Hand of Healing":
		if h.power<1 or g.Focus.normal(h)<=0 or not g.use_action():return false
		h.power-=1;count=1
	else:
		if h.bonus_spent:return false
		if n=="Healing Flurry":
			if h.power<=0 or count>(3 if h.level>=10 else 2):return false
			if count>1 and (h.level<11 or s.get("mercy",0)<=0):return false
			h.power-=1;h.mercy_flurry_left=(3 if h.level>=10 else 2)-count
			if h.level>=11 and s.get("mercy",0)>0:s.mercy-=1;h.mercy_free_harm=g.turn_stamp
		elif count>s.get("healing",0) or (n=="Healing Light" and count>maxi(1,g.mod(h.stats[5]))) or (n=="Balm of the Summer Court" and count>int(h.level/2)):return false
		else:s.healing-=count
		h.bonus_spent=true
	var sides=(10 if h.level>=11 else 8 if h.level>=5 else 6) if mercy else 12 if n=="Warrior of the Gods" else 6
	var amount=g.Magic.dice(g,count,sides)+(count*g.mod(h.stats[4]) if mercy else 0)
	amount=clampi(amount,0,t.max_hp-t.hp)
	if t.hp==0:g.revive(g.units.find(t))
	t.hp+=amount;g.Records.heal(h,t,amount)
	if n=="Balm of the Summer Court":t.buffer=maxi(t.get("buffer",0),count)
	if mercy and h.level>=6:
		# One condition per healing touch, prioritizing incapacitating effects.
		if g.ControlMagic.state(t)=="Paralyzed":g.Bestiary.lesser(g,g.units.find(t),0)
		elif t.get("stunned",false):t.erase("stunned");g.combat_note(t.name+" • Stunned ends.","restore")
		elif g.Bestiary.poisoned(t):
			g.Bestiary.lesser(g,g.units.find(t),1);t.erase("mercy_poison");t.erase("mercy_by")
		elif t.get("blinded",false):g.Bestiary.lesser(g,g.units.find(t),2);t.erase("blinded")
		elif t.get("deafened",false):g.Bestiary.lesser(g,g.units.find(t),3);t.erase("deafened")
		g.ControlMagic.refresh(t)
	g.combat_note("%s • %s restores %d HP to %s."%[h.name,n,amount,t.name],"restore")
	g.refresh_combat();return true
static func ward_menu(g,h,t):
	var d=AcceptDialog.new();d.title="Bastion of Law → "+t.name;g.add_child(d);var p=g.book_frame(d,Color("#20343b"))
	for count in range(1,mini(5,h.sp)+1):
		var b=g.button(p,"%d SP → %d d8 ward dice"%[count,count],func():
			if h.sp<count or g.Focus.normal(h)<=0:return
			if not g.use_action():return
			h.sp-=count
			for u in g.units:
				if u.get("law_owner",-999)==h.id:u.erase("law_dice");u.erase("law_owner")
			t.law_dice=count;t.law_owner=h.id;d.queue_free();g.refresh_combat())
		b.tooltip_text=preload("res://ability_help.gd").action(g,h,"Bastion of Law")+"\n\nThis choice spends %d SP and grants %d ward dice to %s."%[count,count,t.name]
	d.confirmed.connect(d.queue_free);g.popup_safe(d,Vector2i(450,370))
static func absorb(g,t,d):
	while d>0 and t.get("law_dice",0)>0:
		t.law_dice-=1;var roll=g.rng.randi_range(1,8);d=g.adjust(t,"Bastion of Law • d8 "+str(roll),d,maxi(0,d-roll))
	return d
static func balance(g,i,adv,dis):
	if adv==dis:return [adv,dis]
	for h in g.units:
		if path(h)!="Clockwork Sorcery" or not h.reaction or not g.Triggers.capable(h):continue
		var s=ensure(g,h)
		if s.get("balance_target",-1)!=i or s.get("balance",0)<=0 or g.distance_ft(h.pos,g.units[i].pos)>60 or not g.visible_between(h.pos,g.units[i].pos):continue
		h.reaction=false;s.balance-=1;s.erase("balance_target")
		g.combat_note(h.name+" • Restore Balance • normal roll.","status");return [false,false]
	return [adv,dis]
static func portent_menu(g,h,n):
	g.MapTargets.single(g,"Portent • next attack or save",func(j):return g.units[j].hp>0 and g.visible_between(h.pos,g.units[j].pos),func(j):arm_portent(g,h,g.units[j],n))
static func arm_portent(g,h,t,n):
	var s=ensure(g,h)
	if path(h)!="Diviner" or n<0 or n>=s.get("portents",[]).size() or s.get("portent_turn",-1)==g.turn_stamp:return false
	for u in g.units:
		if u.get("portent_owner",-1)==g.units.find(h):u.erase("portent_owner");u.erase("portent_index")
	t.portent_owner=g.units.find(h);t.portent_index=n;return true
static func portent(g,i):
	var t=g.units[i];var owner=t.get("portent_owner",-1)
	if owner<0 or owner>=g.units.size():return -1
	var h=g.units[owner];var s=ensure(g,h);var n=t.get("portent_index",-1)
	if s.get("portent_turn",-1)==g.turn_stamp or n<0 or n>=s.get("portents",[]).size() or not g.Triggers.capable(h) or not g.visible_between(h.pos,t.pos):return -1
	var die=s.portents[n];s.portents.remove_at(n);s.portent_turn=g.turn_stamp;t.erase("portent_owner");t.erase("portent_index")
	g.combat_note("%s • Portent replaces %s’s d20 with %d before rolling."%[h.name,t.name,die],"roll");return die
static func guided(g,i,j,total,ac,epoch):
	for h in g.units:
		if path(h)!="War Domain" or not g.Triggers.capable(h):continue
		var s=ensure(g,h)
		if channels(h)<=0 or not g.units[i].hero or total>=ac or total+10<ac:continue
		if h!=g.units[i] and (not h.reaction or g.distance_ft(h.pos,g.units[i].pos)>30):continue
		if await g.Triggers.take(g,h,"Guided Strike","Add +10 to "+g.units[i].name+"’s attack?",epoch):
			if h!=g.units[i]:h.reaction=false
			spend_channel(h);g.combat_note(h.name+" • Guided Strike +10","status");return 10
	return 0
static func resists(g,t,element):
	if path(t)=="Celestial Patron" and t.level>=6 and element=="radiant":return true
	if not t.get("hero",false) or element not in ["necrotic","psychic","radiant"]:return false
	for h in g.units:
		if path(h)=="Oath of the Ancients" and h.level>=7 and g.Triggers.capable(h) and g.distance_ft(h.pos,t.pos)<=10:return true
	return false
static func weapon(g,h,t,parts,crit,pool):
	var p=path(h);var add=0
	if p=="Fey Wanderer":
		if h.get("dread_turn",-1)!=g.turn_stamp:h.dread_turn=g.turn_stamp;h.dread_targets=[]
		var id=g.units.find(t)
		if id not in h.dread_targets:
			h.dread_targets.append(id);var n=g.Magic.dice(g,2 if crit else 1,6 if h.level>=11 else 4,pool)
			add+=g.Impact.part(g,t,parts,"psychic",n);g.combat_note("Dreadful Strikes • +%d psychic"%n,"damage")
	if p=="Path of the Zealot" and h.get("rage",false) and h==g.units[g.order[g.turn]] and h.get("fury_turn",-1)!=g.turn_stamp:
		h.fury_turn=g.turn_stamp;var n=g.Magic.dice(g,2 if crit else 1,6,pool)+int(h.level/2);var el=state(h).get("fury","radiant")
		add+=g.Impact.part(g,t,parts,el,n);g.combat_note("Divine Fury • +%d %s"%[n,el],"damage")
	if p=="College of Swords" and h.has("flourish") and h.power>0 and h==g.units[g.order[g.turn]] and h.get("flourish_turn",-1)!=g.turn_stamp:
		h.flourish_turn=g.turn_stamp;h.power-=1;var n=g.Magic.dice(g,1,10 if h.level>=10 else 8 if h.level>=5 else 6,pool)
		var wi=g.units.find(h);var w=g.weapon_data(wi);var element=w.get("element",g.Inspect.base_type(g,w.name,h.ranged));add+=g.Impact.part(g,t,parts,element,n+(g.Magic.dice(g,1,10 if h.level>=10 else 8 if h.level>=5 else 6,pool) if crit else 0))
		if h.flourish=="Defensive Flourish":h.flourish_ac=n
		elif h.flourish=="Mobile Flourish":
			var dir=(t.pos-h.pos).sign()
			for step in int((n+5)/5):
				var q=t.pos+dir
				if not g.footprint_clear(g.units.find(t),q,false) or not g.SiegeHeight.step(g,g.units.find(t),t.pos,q):break
				t.pos=q
		else:
			for u in g.units:
				if u!=t and not u.hero and u.hp>0 and g.distance_ft(h.pos,u.pos)<=5:
					if not h.has("flourish_splash"):h.flourish_splash=[]
					h.flourish_splash.append([g.units.find(u),n,element])
		g.combat_note(h.flourish+" • +%d damage"%n,"damage")
	return add
static func mercy_hit(g,h,t,crit=false):
	if path(h)!="Warrior of Mercy" or not state(h).get("harm",false) or h.get("harm_turn",-1)==g.turn_stamp:return 0
	var free=h.get("mercy_free_harm",-1)==g.turn_stamp
	if not free and h.power<=0:return 0
	if not free:h.power-=1
	h.harm_turn=g.turn_stamp
	var n=g.Magic.dice(g,2 if crit else 1,10 if h.level>=11 else 8 if h.level>=5 else 6)+g.mod(h.stats[4])
	if h.level>=6 and not "poisoned" in g.ControlMagic.immunities(t):t.mercy_poison=true;t.mercy_by=g.units.find(h)
	g.combat_note("Hand of Harm • %d necrotic"%n,"damage");return g.element_damage(t,"necrotic",maxi(0,n))
static func end_turn(g,i,epoch):
	var t=g.units[i]
	if t.has("nature_wrath"):
		var dc=t.nature_wrath.dc;var b=g.saving_bonus(i,0);var die=g.Focus.save_die(g,i,0)
		if die+b>=dc or g.round_no>=t.nature_wrath.until:
			t.erase("nature_wrath");t.restrained=t.get("burning_web",false) or t.get("entangled_rope",false) or t.get("grip_restrains",false) or not t.get("focus_effects",{}).get("restrained",{}).get("sources",{}).is_empty() or g.Charms.has(t,"Ensnaring Strike")
		else:t.restrained=true
		g.combat_note("%s • Nature’s Wrath • STR %d %+d vs %d • %s"%[t.name,die,b,dc,"still restrained" if t.has("nature_wrath") else "free"],"roll")
	if t.hero or t.hp<=0:return
	for h in g.units:
		if path(h)!="Scout" or not h.reaction or not g.Triggers.capable(h) or g.distance_ft(h.pos,t.pos)>5:continue
		var j=g.units.find(h);var routes=g.paths(j,int(g.effective_speed(j)/2),true);var best=h.pos;var score=g.distance_ft(best,t.pos)
		for p in routes:
			if g.distance_ft(p,t.pos)>score:best=p;score=g.distance_ft(p,t.pos)
		if best==h.pos:continue
		if await g.Triggers.take(g,h,"Skirmisher","Move away without opportunity attacks?",epoch):
			h.reaction=false
			for cell in routes[best].path:
				if not g.Triggers.capable(h):break
				var prior=h.pos;h.pos=cell;await g.Zones.moved(g,j,prior,epoch)
				if epoch!=g.generation:return
			g.combat_note(h.name+" • Skirmisher • reaction movement","status")
static func spell_cast(g,h,n,lv):
	if path(h)!="Diviner" or h.level<6 or lv<2 or g.Magic.ALL[n].school!="divination":return
	var cap=g.Kit.cap(g,h,h.level)
	for i in range(mini(5,lv-1)-1,-1,-1):
		if h.wizard_slots[i]<cap[i]:h.wizard_slots[i]+=1;g.combat_note("Expert Divination • restored a level %d slot."%(i+1),"restore");break
static func spell_damage(g,owner,target,n):
	if owner<0 or owner>=g.units.size():return 0
	var h=g.units[owner]
	if path(h)!="Celestial Patron" or h.level<6 or g.Magic.ALL.get(n,{}).get("el","") not in ["fire","radiant"]:return 0
	var stamp=str(g.turn_stamp)+"/"+n
	if h.get("radiant_soul_stamp","")==stamp:return 0
	h.radiant_soul_stamp=stamp
	var extra=maxi(0,g.mod(h.stats[5]));g.combat_note("Radiant Soul • +%d damage to one target"%extra,"damage")
	return g.element_damage(g.units[target],g.Magic.ALL[n].el,extra)
static func fanatical(g,h,die,bonus,dc):
	if path(h)!="Path of the Zealot" or h.level<6 or not h.get("rage",false) or h.get("fanatical_used",false) or die+bonus>=dc:return die
	h.fanatical_used=true
	var replacement=g.rng.randi_range(1,20)+(3 if h.level>=9 else 2)
	g.combat_note("Fanatical Focus • failed save rerolled: %d %+d vs DC %d (Rage bonus included)."%[replacement,bonus,dc],"roll")
	return replacement
static func save_adv(h,n):
	return path(h)=="Fey Wanderer" and h.level>=7 and n in ["Fear","Charm Person","Charm Monster","Hypnotic Pattern","Irresistible Dance"]
static func channels(h):return h.get("power",0) if path(h)=="War Domain" else state(h).get("channel",0)
static func spend_channel(h):
	if path(h)=="War Domain":h.power-=1
	else:state(h).channel-=1

static func flurry_strike(g,h,t):
	if h.get("mercy_flurry_left",0)<=0 or g.busy or not g.Triggers.capable(h) or g.distance_ft(h.pos,t.pos)>5:return
	h.mercy_flurry_left-=1;var i=g.units.find(h);var j=g.units.find(t);var epoch=g.generation;g.busy=true
	var roll=await g.visible_attack(i,j,"Healing Flurry • Strike",g.mod(h.stats[1])+g.Progress.pb(h.level),false,5,epoch)
	if epoch!=g.generation:return
	if roll.hit:
		var amount=g.Magic.dice(g,2 if roll.critical else 1,10 if h.level>=11 else 8 if h.level>=5 else 6)+g.mod(h.stats[1])
		await g.wizard_damage(j,g.element_damage(t,"bludgeoning",amount)+mercy_hit(g,h,t,roll.critical),roll.critical,epoch,false,"Healing Flurry",i)
	if epoch!=g.generation:return
	g.busy=false;g.check_end();g.refresh_combat()
static func after_weapon(g,h,epoch):
	var hits=h.get("flourish_splash",[]);h.erase("flourish_splash")
	for hit in hits:
		await g.wizard_damage(hit[0],g.element_damage(g.units[hit[0]],hit[2],hit[1]),false,epoch,true,"Slashing Flourish",g.units.find(h))
		if epoch!=g.generation:return

static func shield_bonus(g,t):
	if t.get("war_shield",0)<=g.round_no:return 0
	for owner in t.get("focus_effects",{}).get("guard",{}).get("sources",{}):
		if int(owner)>=0 and int(owner)<g.units.size() and g.Focus.name_of(g,int(owner))=="Shield of Faith":return 0
	return 2

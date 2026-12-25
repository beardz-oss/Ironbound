extends RefCounted
# 2024 Basic Rules: https://www.dndbeyond.com/sources/dnd/br-2024/feats
# Source spells are independent of a class's book, preparation limits and slots.
const ALL=preload("res://spell_index.gd").ALL
const Cat=preload("res://catalogue.gd")
const FEATS=["Alert","Savage Attacker","Magic Initiate (Cleric)","Magic Initiate (Druid)","Magic Initiate (Wizard)"]
const ABILITIES=["Intelligence","Wisdom","Charisma"]
const SKILLS=["Acrobatics","Animal Handling","Arcana","Athletics","Deception","History","Insight","Intimidation","Investigation","Medicine","Nature","Perception","Performance","Persuasion","Religion","Sleight of Hand","Stealth","Survival"]
const HELP={
"Alert":"Ironbound house rule: Advantage on Initiative — roll two d20s and use the higher. Replaces the proficiency bonus and initiative-swap choice. Multiple sources of Advantage do not add more dice. No popup or decision is required.",
"Savage Attacker":"Once per turn, on a weapon hit, roll the weapon's damage dice twice and use the higher total. This also works on an opportunity attack during a different creature's turn. Includes critical weapon dice; excludes Sneak Attack, smites, maneuvers and other added damage.",
"Magic Initiate":"Choose two cantrips and one level 1 spell from one Cleric, Druid or Wizard list, and Intelligence, Wisdom or Charisma for those spells. The level 1 spell is always prepared and has one free cast per Long Rest; you can also spend spell slots. On gaining a level, you may replace one chosen spell with a spell of the same level from that list. Repeatable with a different list.",
"Skillful":"Human: gain proficiency in one skill of your choice.",
"Versatile":"Human: gain one additional Origin feat. Choose among the Origin feats implemented here. The same nonrepeatable feat cannot be selected twice; Magic Initiate must use a different list.",
"Skill Versatility":"Half-Elf (2014): gain proficiency in two skills of your choice."}

static func feats(h):
	var out=[]
	var feat=h.get("origin_feat","")
	if feat=="" and h.get("background","") in preload("res://backgrounds.gd").DATA:feat=preload("res://backgrounds.gd").DATA[h.background][2]
	if feat in FEATS:out.append(feat)
	if str(h.get("race",h.get("species","")))=="Human":
		var extra=h.get("human_origin_feat","Alert" if feat!="Alert" else "Savage Attacker")
		if extra in FEATS and extra not in out:out.append(extra)
	return out
static func has(h,feat):return feat in feats(h)
static func list_name(feat):return feat.trim_prefix("Magic Initiate (").trim_suffix(")")
static func spell_choices(list_,level):
	var out=[]
	for n in ALL:
		if ALL[n].l==level and list_ in ALL[n].c and (n in Cat.LIVE or n in Cat.SCENE):out.append(n)
	out.sort()
	return out
static func ensure(h):
	if not h.get("hero",true):return
	if not h.has("origin_feat") and h.get("background","") in preload("res://backgrounds.gd").DATA:h.origin_feat=preload("res://backgrounds.gd").DATA[h.background][2]
	if not h.has("origin_magic"):h.origin_magic={}
	for feat in feats(h):
		if not feat.begins_with("Magic Initiate"):continue
		if h.origin_magic.has(feat):continue
		var list_=list_name(feat)
		var defaults={"Cleric":["Sacred Flame","Guidance","Cure Wounds"],"Druid":["Thorn Whip","Druidcraft","Cure Wounds"],"Wizard":["Fire Bolt","Ray of Frost","Magic Missile"]}[list_]
		h.origin_magic[feat]={"ability":4 if list_!="Wizard" else 3,"spells":defaults.duplicate(),"configured":false,"replace_level":int(h.get("level",1)),"replaced_level":0}
	var race=str(h.get("race",h.get("species","")))
	if race=="Human" and not h.has("human_origin_feat"):h.human_origin_feat="Alert" if h.get("origin_feat","")!="Alert" else "Savage Attacker"
	var count=1 if race in ["Human","Elf"] else 2 if race=="Half-Elf" else 0
	if count and not h.has("species_skills"):
		h.species_skills=[]
		for sk in (["Perception","Insight","Survival"] if race=="Elf" else ["Perception","Insight"]+SKILLS):
			if h.species_skills.size()>=count:break
			if not str(h.get("skills","")).contains(sk) and sk not in h.species_skills:h.species_skills.append(sk)
	if not h.has("source_spell_uses"):h.source_spell_uses={}
	if not h.has("spell_source_choice"):h.spell_source_choice={}
static func skill(h,n):
	ensure(h)
	return n in h.get("species_skills",[])
static func initiative(_h):return 0 # House rule: Advantage replaces both published benefits.
static func initiative_advantage(h):return h.get("hero",true) and has(h,"Alert")
static func long_rest(h):
	ensure(h)
	h.source_spell_uses={}
	h.erase("high_elf_cantrip_changed")
static func level_up(h):
	ensure(h)
	pass # Replacement eligibility is derived from the acquired level, without consuming it.
static func configure(h,feat,ability,spells):
	ensure(h)
	if feat not in feats(h) or not feat.begins_with("Magic Initiate") or ability not in [3,4,5] or spells.size()!=3:return false
	if spells[0]==spells[1]:return false
	for i in 3:
		if spells[i] not in spell_choices(list_name(feat),int(i==2)):return false
	var config=h.origin_magic[feat]
	if config.get("configured",false):return false
	config.ability=ability;config.spells=spells.duplicate();config.configured=true
	return true
static func replace_spell(h,feat,index,n):
	ensure(h)
	if not h.origin_magic.has(feat) or feat not in feats(h) or index<0 or index>2:return false
	var config=h.origin_magic[feat]
	var lv=int(h.get("level",1))
	if lv<=int(config.get("replace_level",lv)) or int(config.get("replaced_level",0))==lv:return false
	if n==config.spells[index] or n in config.spells or n not in spell_choices(list_name(feat),int(index==2)):return false
	config.spells[index]=n;config.replaced_level=lv;config.replace_level=lv
	return true
static func _grant(out,id,n,ability,uses=0,tier=0):
	if not ALL.has(n):return
	out.append({"id":id,"spell":n,"ability":ability,"uses":uses,"tier":maxi(ALL[n].l,tier)})
static func grants(h):
	ensure(h)
	var out=[]
	for feat in feats(h):
		if not h.get("origin_magic",{}).has(feat):continue
		var cfg=h.origin_magic[feat]
		for n in cfg.spells:_grant(out,feat,n,int(cfg.ability),int(ALL[n].l>0))
	var race=str(h.get("race",h.get("species","")))
	var lv=int(h.get("level",1))
	var ability=int(h.get("species_ability",4))
	if ability not in [3,4,5]:ability=4
	var lineage=h.get("species_lineage","")
	if race=="Elf":
		if lineage=="":lineage="High Elf"
		var names={"High Elf":[h.get("high_elf_cantrip","Prestidigitation"),"Detect Magic","Misty Step"],"Drow":["Dancing Lights","Faerie Fire","Darkness"],"Wood Elf":["Druidcraft","Longstrider","Pass without Trace"]}.get(lineage,[])
		for i in names.size():
			if lv>=[1,3,5][i]:_grant(out,"Elven Lineage",names[i],ability,int(i>0))
	elif race in ["Elf • High Elf","High elf"]:_grant(out,"High Elf Cantrip",h.get("high_elf_cantrip","Fire Bolt"),3)
	elif race=="Gnome":
		if lineage=="Forest Gnome":
			_grant(out,"Gnomish Lineage","Minor Illusion",ability)
			_grant(out,"Gnomish Lineage","Speak with Animals",ability,2+floori((lv-1)/4.0))
		else:
			_grant(out,"Gnomish Lineage","Mending",ability)
			_grant(out,"Gnomish Lineage","Prestidigitation",ability)
	elif race=="Tiefling":
		var names={"Infernal":["Fire Bolt","Hellish Rebuke","Darkness"],"Abyssal":["Poison Spray","Ray of Sickness","Hold Person"],"Chthonic":["Chill Touch","False Life","Ray of Enfeeblement"]}.get(lineage,["Fire Bolt","Hellish Rebuke","Darkness"])
		_grant(out,"Otherworldly Presence","Thaumaturgy",ability)
		for i in 3:
			if lv>=[1,3,5][i]:_grant(out,"Fiendish Legacy",names[i],ability,int(i>0))
	elif race=="Tiefling (2014)":
		_grant(out,"Infernal Legacy","Thaumaturgy",5)
		if lv>=3:_grant(out,"Infernal Legacy","Hellish Rebuke",5,1,2)
		if lv>=5:_grant(out,"Infernal Legacy","Darkness",5,1)
	elif race=="Aasimar":_grant(out,"Light Bearer","Light",5)
	elif race=="Darakhul • Derro Heritage":
		_grant(out,"Calculating Insanity","True Strike",5)
		_grant(out,"Calculating Insanity (bonus action)","True Strike",5,maxi(1,floori((h.get("stats",[10,10,10,10,10,10])[5]-10)/2.0)))
		out.back().bonus=true
	elif race=="Derro • Far-Touched":
		_grant(out,"Psionic Power","Vicious Mockery",5)
		if lv>=3:_grant(out,"Psionic Power","Enthrall",5,1)
		if lv>=5:_grant(out,"Psionic Power","Fear",5,1)
	elif race=="Mushroomfolk • Favored":
		_grant(out,"Favored Magic","Spare the Dying",5)
		if lv>=3:_grant(out,"Favored Magic","Bless",5,1)
	elif race=="Drow • Purified":
		_grant(out,"Drow Magic","Poison Spray",3)
		if lv>=3:_grant(out,"Drow Magic","Suggestion",3,1)
		if lv>=5:_grant(out,"Drow Magic","Tongues",3,1)
	# Additional species or adventure grants use the same source-aware contract.
	for grant in h.get("source_spells",[]):
		if grant is Dictionary and grant.has_all(["id","spell","ability"]):_grant(out,grant.id,grant.spell,grant.ability,grant.get("uses",0),grant.get("tier",0))
	return out
static func key(grant):return str(grant.id)+"/"+str(grant.spell)
static func use_key(grant):return str(grant.id) if str(grant.id).begins_with("Magic Initiate") else key(grant)
static func remaining(h,grant):return maxi(0,int(grant.uses)-int(h.get("source_spell_uses",{}).get(use_key(grant),0)))
static func source(h,n):
	var options=grants(h).filter(func(x):return x.spell==n)
	var choice=h.get("spell_source_choice",{}).get(n,"")
	if choice=="class":return {}
	for grant in options:
		if key(grant)==choice:return grant
	return options[0] if options else {}
static func free_options(h,n):
	var out=[]
	var entries=grants(h)
	for i in entries.size():
		if entries[i].spell==n and remaining(h,entries[i])>0:out.append(-100-i)
	return out
static func free_grant(h,token):
	var entries=grants(h)
	var i=-100-int(token)
	return entries[i] if i>=0 and i<entries.size() else {}
static func pay(h,n,token):
	var grant=free_grant(h,token)
	if not grant or grant.spell!=n or remaining(h,grant)<=0:return false
	h.source_spell_uses[use_key(grant)]=int(h.source_spell_uses.get(use_key(grant),0))+1
	h.spell_source_choice[n]=key(grant)
	return true
static func free_bonus(h,token):return bool(free_grant(h,token).get("bonus",false))
static func free_label(h,token):
	var grant=free_grant(h,token)
	return "%s • free %d/%d"%[grant.get("id","Source"),remaining(h,grant),grant.get("uses",0)] if grant else "Unavailable"
static func spell_tip(h,n):
	var lines=[]
	for grant in grants(h):
		if grant.spell!=n:continue
		lines.append("%s • %s • always prepared%s"%[grant.id,ABILITIES[int(grant.ability)-3]," • %d/%d free casts per Long Rest"%[remaining(h,grant),grant.uses] if grant.uses else ""])
	return "\n".join(lines)
static func savage(g,h,weapon_faces,minimum=1):
	var first=0
	for face in weapon_faces:first+=int(face[1])
	if not has(h,"Savage Attacker") or not h.get("savage_enabled",true) or weapon_faces.is_empty() or h.get("savage_turn",-1)==g.turn_stamp:return first
	h.savage_turn=g.turn_stamp
	var second=0
	var alternate=[]
	for face in weapon_faces:
		var value=maxi(minimum,g.rng.randi_range(1,int(face[0])))
		alternate.append([int(face[0]),value]);second+=value
	g.combat_note("%s • Savage Attacker • weapon dice %s = %d; second pool %s = %d; keeps %d (once this turn)."%[h.name,str(weapon_faces),first,str(alternate),second,maxi(first,second)],"damage")
	if second>first:weapon_faces.assign(alternate)
	return maxi(first,second)
# Compatibility for old callers; Alert no longer interrupts combat or swaps totals.
static func can_swap(_g,_a,_b):return false
static func swap(_g,_a,_b):return false
static func alert_dialog(_g,done):done.call()

static func page(g,parent,h):
	ensure(h)
	var box=VBoxContainer.new();box.name="OriginFeatChoices";parent.add_child(box)
	_draw_page(g,box,h)
static func _draw_page(g,box,h):
	for child in box.get_children():box.remove_child(child);child.queue_free()
	g.label(box,"ORIGIN FEATS & INHERITED MAGIC",16,Color("#f5ce85"))
	var locked=h.get("origin_choices_locked",false)
	var race=str(h.get("race",h.get("species","")))
	if race=="Human":
		var feat=OptionButton.new();feat.name="HumanOriginFeat";box.add_child(feat)
		for n in FEATS:
			if n==h.get("origin_feat",""):continue
			feat.add_item(n)
			if n==h.human_origin_feat:feat.select(feat.item_count-1)
		feat.tooltip_text=HELP.Versatile;feat.disabled=locked
		feat.item_selected.connect(func(i):h.human_origin_feat=feat.get_item_text(i);ensure(h);_changed(g,box,h))
	if race in ["Human","Half-Elf","Elf"]:
		g.label(box,"Keen Senses • choose Insight, Perception or Survival" if race=="Elf" else "Skillful • choose one skill" if race=="Human" else "Skill Versatility • choose two skills",14).tooltip_text="2024 Elf: proficiency in Insight, Perception or Survival." if race=="Elf" else HELP.Skillful if race=="Human" else HELP["Skill Versatility"]
		for i in h.get("species_skills",[]).size():
			var pick=OptionButton.new();pick.name="SpeciesSkill"+str(i);box.add_child(pick)
			for sk in (["Insight","Perception","Survival"] if race=="Elf" else SKILLS):
				if str(h.get("skills","")).contains(sk) or (sk in h.species_skills and sk!=h.species_skills[i]):continue
				pick.add_item(sk)
				if sk==h.species_skills[i]:pick.select(pick.item_count-1)
			pick.disabled=locked
			pick.item_selected.connect(func(j):h.species_skills[i]=pick.get_item_text(j);_changed(g,box,h))
	for feat in feats(h):
		preload("res://trait_chip.gd").add(g,box,feat,HELP["Magic Initiate"] if feat.begins_with("Magic Initiate") else HELP.get(feat,""))
		if feat=="Savage Attacker":
			var auto=CheckBox.new();auto.text="Use Savage Attacker on the next eligible weapon hit each turn";auto.button_pressed=h.get("savage_enabled",true);box.add_child(auto)
			auto.toggled.connect(func(on):h.savage_enabled=on;persist(g,h))
		if not feat.begins_with("Magic Initiate"):continue
		var cfg=h.origin_magic[feat]
		if not cfg.get("configured",false):
			var row=HBoxContainer.new();box.add_child(row)
			var ability=OptionButton.new();ability.name="InitiateAbility";row.add_child(ability)
			for name_ in ABILITIES:ability.add_item(name_)
			ability.select(int(cfg.ability)-3)
			ability.tooltip_text="This ability determines spell attacks, save DCs and healing for this feat's spells, independently of your class."
			var picks=[]
			for i in 3:
				var pick=OptionButton.new();pick.name="InitiateSpell"+str(i);box.add_child(pick);picks.append(pick)
				for n in spell_choices(list_name(feat),int(i==2)):
					pick.add_item(n)
					if n==cfg.spells[i]:pick.select(pick.item_count-1)
				pick.tooltip_text="Choose a level 1 spell" if i==2 else "Choose cantrip %d (the two must differ)"%(i+1)
			var status=g.label(box,"Defaults are active until you confirm your choices.",12)
			g.button(box,"Confirm "+feat,func():
				var selected=picks.map(func(p):return p.get_item_text(p.selected))
				if configure(h,feat,ability.selected+3,selected):_changed(g,box,h)
				else:status.text="Choose two different cantrips and a level 1 spell from the selected list.")
		else:
			g.label(box,"%s • %s"%[ABILITIES[int(cfg.ability)-3],", ".join(cfg.spells)],13).tooltip_text=HELP["Magic Initiate"]
		if int(h.get("level",1))>int(cfg.get("replace_level",h.get("level",1))) and int(cfg.get("replaced_level",0))!=int(h.level):
			g.label(box,"New level: optionally replace one spell from this feat.",13)
			for i in 3:
				var row=HBoxContainer.new();box.add_child(row)
				g.label(row,"Replace "+cfg.spells[i],13)
				var pick=OptionButton.new();row.add_child(pick)
				for n in spell_choices(list_name(feat),int(i==2)):
					if n not in cfg.spells:pick.add_item(n)
				g.button(row,"Replace",func():
					if pick.item_count and replace_spell(h,feat,i,pick.get_item_text(pick.selected)):_changed(g,box,h))
	if race in ["Elf","Elf • High Elf","High elf"] and (race!="Elf" or h.get("species_lineage","High Elf")=="High Elf"):
		var pick=OptionButton.new();pick.name="HighElfCantrip";box.add_child(pick)
		var current=h.get("high_elf_cantrip","Prestidigitation" if race=="Elf" else "Fire Bolt")
		for n in spell_choices("Wizard",0):
			pick.add_item(n)
			if n==current:pick.select(pick.item_count-1)
		pick.disabled=h.get("high_elf_cantrip_changed",false) if race=="Elf" else locked
		pick.tooltip_text="High Elf: choose a Wizard cantrip. The 2024 lineage may change it after each Long Rest."
		g.button(box,"Set High Elf cantrip",func():
			if not pick.disabled:h.high_elf_cantrip=pick.get_item_text(pick.selected);h.high_elf_cantrip_changed=true;_changed(g,box,h))
	if not locked and race in ["Human","Half-Elf","Elf","Elf • High Elf","High elf"]:
		g.button(box,"Confirm inherited choices",func():h.origin_choices_locked=true;_changed(g,box,h))
	for grant in grants(h):
		var label=g.label(box,grant.spell,12)
		label.tooltip_text=spell_tip(h,grant.spell)+"\n"+load("res://grimoire.gd").detail(grant.spell)

static func copy_choices(from,to):
	for field in ["origin_magic","human_origin_feat","species_skills","origin_choices_locked","high_elf_cantrip","high_elf_cantrip_changed","spell_source_choice","savage_enabled"]:
		if from.has(field):to[field]=from[field].duplicate(true) if from[field] is Array or from[field] is Dictionary else from[field]

static func damage_penalty(g,h,amount):
	if not h.get("enfeebled",false) or amount<=0:return amount
	var die=g.rng.randi_range(1,8)
	return g.adjust(h,"Ray of Enfeeblement • subtract d8 %d"%die,amount,maxi(0,amount-die))
static func start_turn(g,i):
	for t in g.units:
		if t.get("ray_sap_by",-1)==i:
			if t.get("sap_source","")=="Ray of Enfeeblement":g.Effects.clear_penalty(t,"sap")
			t.erase("ray_sap_by")
static func end_turn(g,i):
	for t in g.units:
		if t.get("ray_sickness",{}).get(i,2147483647)<=g.round_no:t.ray_sickness.erase(i)
		if t.has("ray_sickness") and t.ray_sickness.is_empty():t.erase("ray_sickness");t.erase("spell_poison")

static func persist(g,h):
	if not h.has("id"):return
	var record=g.guild_find(h.id)
	if record.is_empty():return
	copy_choices(h,record)
	g.save_guild()
static func _changed(g,box,h):
	persist(g,h)
	_draw_page(g,box,h)

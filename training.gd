extends RefCounted
const GOLD=Color("#ebcf90")
const META={"Heightened Spell":"2 SP • First affected foe rolls its save with disadvantage.","Seeking Spell":"1 SP • Reroll the first missed spell attack.","Careful Spell":"1 SP • Protect up to your Charisma modifier in allies from an area spell.","Empowered Spell":"1 SP • Reroll low base damage dice up to your Charisma modifier."}
const INV={"Agonizing Blast":"Add Charisma to each Eldritch Blast hit.","Eldritch Mind":"Advantage on concentration saves.","Beguiling Influence":"Train in Deception and Persuasion.","Lessons of the First Ones":"Gain Tough for 2 more HP per character level."}
const MILESTONES=[
{2:"Action Surge • Take a second action once per rest.",5:"Extra Attack • Strike twice per Attack action.",11:"Two Extra Attacks • Strike three times."},
{2:"Scholar • Specialize in a trained academic skill.",3:"Potent Cantrip • Half damage on a miss.",6:"Sculpt Spells • Protect allies from evocations.",10:"Empowered Evocation • Add Intelligence to damage."},
{2:"Deft Explorer • Choose expertise and a fighting style.",3:"Colossus Slayer • Extra damage against injured enemies.",5:"Extra Attack",9:"Expertise • Choose two more skills."},
{2:"Cunning Action • Dash, disengage or hide as a bonus action.",5:"Uncanny Dodge • Reduce incoming damage.",6:"Expertise",7:"Evasion • Reduce damage on Dexterity saves."},
{2:"Reckless Attack",3:"Frenzy • Extra damage once per turn while raging.",5:"Extra Attack",9:"Rage damage increases to +3."},
{2:"Expertise and Jack of All Trades",3:"Inspiration now also grants defense.",5:"Inspiration d8 • Refresh on a short rest.",9:"Expertise",10:"Inspiration d10"},
{2:"Channel Divinity • Divine Spark heals a nearby ally.",3:"Disciple of Life • Healing spells restore extra HP."},
{2:"Wild Shape • Assume four known forms. Wild Companion • Call a Fey familiar.",3:"Choose your Druid Circle.",4:"Know six forms.",5:"Wild Resurgence • Trade spell slots for Wild Shape when empty or restore a first-level slot once per long rest.",6:"Three uses of Wild Shape.",7:"Elemental Fury",8:"Know eight forms. Flying forms unlock.",10:"Circle feature"},
{2:"Focus • Spend a point to use Flurry of Blows.",3:"Open Hand • Flurry can knock targets prone.",5:"Extra Attack • Martial Arts d8",7:"Evasion",10:"Flurry makes three strikes.",11:"Martial Arts d10"},
{2:"Fighting Style and Divine Smite",3:"Sacred Weapon • Enhance strikes.",5:"Extra Attack",6:"Aura of Protection",11:"Radiant Strikes • Extra 1d8 radiant on hits with melee weapons or unarmed strikes."},
{2:"Font of Magic • Spend Sorcery Points on slots or Metamagic.",3:"Draconic Resilience • More HP and unarmored defense.",5:"Sorcerous Restoration • Recover half your level in Sorcery Points on a short rest once per day.",6:"Elemental Affinity • Add Charisma to matching damage.",10:"Choose two additional Metamagic options."},
{2:"Magical Cunning and Eldritch Invocations",3:"Dark One’s Blessing • Gain temporary HP on a kill.",11:"Mystic Arcanum • One level 6 spell."}]
static func select_box(page,items):
	var option=OptionButton.new()
	page.add_child(option)
	for item in items:option.add_item(item)
	return option

static func group(g,page,title,items,need,selected,checks,tips={},spells=false,eligible=Callable()):
	var header=g.label(page,title,16,GOLD)
	var grid=GridContainer.new()
	grid.columns=2
	page.add_child(grid)
	for key in items:
		var b=CheckBox.new()
		grid.add_child(b)
		b.size_flags_horizontal=3
		b.text=("L%d   "%g.Magic.ALL[key].l if spells else "")+key
		b.tooltip_text=g.Magic.Table.tip(g,key) if spells else tips.get(key,key)
		b.button_pressed=key in selected
		b.toggled.connect(g.Camp.toggle.bind(selected,key))
	checks.append(func():
		for b in grid.get_children():
			var key=items[b.get_index()]
			if eligible.is_valid():
				b.visible=eligible.call(key)
				if not b.visible and b.button_pressed:
					selected.erase(key)
					b.set_pressed_no_signal(false)
			b.disabled=not b.button_pressed and selected.size()>=need
		header.text=title+"    •    %d / %d"%[selected.size(),need]
		header.add_theme_color_override("font_color",Color("#96e0ae") if selected.size()==need else GOLD)
		return "" if selected.size()==need else title+" • Select %d (%d chosen)"%[need,selected.size()])

static func stage(g,body,steps,title):
	var page=g.adventure_scroll(body)
	page.get_parent().visible=false
	steps.append({"title":title,"page":page,"tests":[]})
	return page

static func open(g,h,away):
	if h.is_empty() or not g.Progress.ready(g,h) or g.has_node("LevelReview"):return
	var old=h.level
	var lv=old+1
	var ci=g.Kit.index(h)
	var draft=h.duplicate(true)
	var d=ColorRect.new()
	d.name="LevelReview"
	d.color=Color("#f10e1922")
	g.add_child(d)
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.root.process_mode=Node.PROCESS_MODE_DISABLED
	var margin=MarginContainer.new()
	d.add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left","right"]:margin.add_theme_constant_override("margin_"+edge,clampi(int((g.get_viewport_rect().size.x-850)/2),14,440))
	for edge in ["top","bottom"]:margin.add_theme_constant_override("margin_"+edge,18)
	var body=g.book_frame(margin,Color("#243740"))
	body.get_parent().size_flags_vertical=3
	body.size_flags_vertical=3
	g.label(body,"%s   /   %s     •     Level %d → %d"%[h.name,h["class"],old,lv],22,GOLD)
	var heading=g.label(body,"",16,Color("#96e0ae"))
	body.add_child(HSeparator.new())
	var steps=[]
	var page=stage(g,body,steps,"New abilities & hit points")
	var checks=steps[-1].tests
	var stats=[]
	var summary=[]
	var sub
	var style
	var terrain
	var fury
	var forms=[]
	var affinity
	var expert=[]
	var meta=[]
	var inv=[]
	var hp
	var fixed=[6,4,6,5,7,5,5,5,5,6,4,5][ci]
	g.Progress.increase(g,draft,maxi(1,fixed+g.mod(h.stats[2])))
	g.label(page,"Level %d     /     %s     •     Proficiency +%d → +%d"%[lv,h["class"],g.Progress.pb(old),g.Progress.pb(lv)],20,GOLD)
	if MILESTONES[ci].has(lv) and lv!=3 and not (ci==1 and g.Paths.path(h)=="Abjurer") and not (ci==10 and g.Paths.path(h)=="Wild Magic Sorcery" and lv==6):summary.append(MILESTONES[ci][lv])
	if ci==3 and lv==9 and g.Paths.path(h)=="Swashbuckler":summary.append("Panache • Action to taunt an intelligent hearing enemy within 60 ft (combat adaptation).")
	if ci==3 and lv%2:summary.append("Sneak Attack %dd6"%ceili(lv/2.0))
	if ci==7 and lv==6:summary.append("Improved Circle Forms • Radiant strikes and Wisdom to Constitution saves." if g.Wild.moon(h) else "Natural Recovery • Recover slots at short rest and cast a Circle spell for free.")
	if ci==7 and lv==10:summary.append("Moonlight Step • Teleport and gain advantage." if g.Wild.moon(h) else "Nature’s Ward • Poison immunity and a land resistance. Land’s Aid grows to 3d6.")
	if ci==7 and lv==7:
		g.label(page,"Primal Strike adds 1d8 elemental damage to a weapon or Beast hit once on your turn. Potent Spellcasting adds Wisdom to Druid cantrip damage.",16)
		fury=select_box(page,["Primal Strike","Potent Spellcasting"])
	if lv==3:
		g.label(page,"Subclass",15,GOLD)
		sub=select_box(page,g.Paths.PAIRS[ci])
		if h.get("preferred_subclass","") in g.Paths.PAIRS[ci]:
			sub.select(g.Paths.PAIRS[ci].find(h.preferred_subclass))
			draft.subclass=h.preferred_subclass
		var original_hp=draft.max_hp
		sub.item_selected.connect(func(choice):
			draft.subclass=g.Paths.PAIRS[ci][choice]
			if ci==10:draft.max_hp=original_hp-(3 if choice==1 else 0)
			g.recalc_record_ac(draft))
		if ci==0:g.label(page,"Champion • Critical hits on 19–20. Battle Master • Superiority dice and maneuvers.",15)
		elif ci==7:
			g.label(page,"Land • Terrain spells and Land’s Aid, a burst of thorns and healing. Change terrain at camp.\nMoon • Stronger forms, triple temporary HP and Moon spells while transformed.",15)
			terrain=select_box(page,g.Magic.LANDS.keys())
			var circle_info=g.label(page,"",15,GOLD)
			var update_circle=func(_j):
				draft.subclass=sub.get_item_text(sub.selected)
				terrain.visible=g.Wild.land(draft)
				draft.land=terrain.get_item_text(terrain.selected)
				circle_info.text="Always ready   •   "+", ".join(g.Magic.gift(draft).slice(0,3))
			sub.item_selected.connect(update_circle)
			terrain.item_selected.connect(update_circle)
			update_circle.call(0)
		else:g.label(page,g.Paths.notes(g,ci),16)
	if ci==10 and lv==6 and g.Paths.path(h)=="Draconic Sorcery":affinity=select_box(page,["fire","cold","acid","lightning","poison"])
	if ci==10:summary.append("Sorcery Points • %d"%lv)
	if draft.power!=h.get("power",0):summary.append("%s • %d uses remaining"%[g.Kit.POWER[ci],draft.power])
	if g.Kit.caster(h):
		var slots=[]
		for i in 6:
			var delta=g.Kit.cap(g,h,lv)[i]-g.Kit.cap(g,h,old)[i]
			if delta:slots.append("L%d %+d"%[i+1,delta])
		if slots:summary.append("Spell slots • "+", ".join(slots))
	if summary:g.label(page,"\n".join(summary),16)
	hp=g.label(page,"",17,Color("#96e0ae"))
	if lv in [4,8,12] or (ci==0 and lv==6) or (ci==3 and lv==10):
		page=stage(g,body,steps,"Ability scores")
		checks=steps[-1].tests
		g.label(page,"Ability score improvement • Assign two points (maximum 20)",16,GOLD)
		var names=[]
		for i in 6:names.append("%s  %d   +1"%[g.ABILITY_NAMES[i],h.stats[i]])
		for j in 2:stats.append(select_box(page,["Choose an ability"]+names))
		checks.append(func():
			var scores=h.stats.duplicate()
			for o in stats:
				if o.selected==0:return "Assign both ability points."
				scores[o.selected-1]+=1
			if scores.max()>20:return "Ability scores cannot exceed 20."
			return "")
	if ci in [2,9] and lv==2:
		page=stage(g,body,steps,"Fighting style")
		g.label(page,"Fighting Style",16,GOLD)
		style=select_box(page,["Archery","Defense"] if ci==2 else ["Defense","Dueling"])
		g.label(page,"Defense • +1 AC in armor. "+("Archery • +2 ranged attacks." if ci==2 else "Dueling • +2 one-handed melee damage."),14)
	if (ci==1 and lv==2) or (ci==2 and lv in [2,9]) or (ci==5 and lv in [2,9]) or (ci==3 and lv==6):
		var skills=[]
		for sk in h.skills.split(", "):
			if not sk.contains(" (Expertise)") and (ci!=1 or sk in ["Arcana","History","Investigation","Medicine","Nature","Religion"]):skills.append(sk)
		if skills:
			page=stage(g,body,steps,"Expertise")
			checks=steps[-1].tests
			group(g,page,"Expertise",skills,mini(skills.size(),1 if ci==1 or (ci==2 and lv==2) else 2),expert,checks)
	if ci==10 and (lv in [2,10] or (lv>=2 and not h.has("metamagic"))):
		page=stage(g,body,steps,"Metamagic")
		checks=steps[-1].tests
		meta=h.get("metamagic",[]).duplicate()
		group(g,page,"Metamagic",META.keys(),4 if lv>=10 else 2,meta,checks,META)
	if ci==11 and lv>=2:
		var opts=INV.keys().filter(func(n):return n not in h.get("invocations",[]))
		if opts and lv!=3 and lv!=4:
			page=stage(g,body,steps,"Eldritch invocations")
			checks=steps[-1].tests
			group(g,page,"Invocations • Ironbound selection",opts,mini(opts.size(),3 if lv==2 else (1 if lv>=5 else 0)),inv,checks,INV)
	if ci==7:
		page=stage(g,body,steps,"Wild Shape   /   Known forms")
		forms=g.Grove.learn(g,page,steps,h,draft,sub)
	var picks=[]
	var learned=[]
	var savant=[]
	var old_book=h.get("wizard_book",[]).duplicate()
	if ci==1:
		var study=g.Magic.choices(g,draft,true).filter(func(n):return g.Magic.ALL[n].l>0 and n not in old_book)
		var discipline="Abjuration" if g.Paths.path(draft)=="Abjurer" else "Evocation"
		var school=study.filter(func(n):return g.Magic.ALL[n].school==discipline.to_lower())
		var bonus=mini(school.size(),g.Magic.savant(draft)) if lv!=3 else 0
		if bonus:
			page=stage(g,body,steps,discipline+" Savant")
			g.label(page,"These bonus spells go into your book for free.",16)
			group(g,page,discipline+" spells",school,bonus,savant,steps[-1].tests,{},true)
		page=stage(g,body,steps,"Add to your spellbook")
		g.label(page,"Learn two spells. Next, choose which pages to prepare.",16)
		group(g,page,"New pages",study,mini(2,study.size()-bonus),learned,steps[-1].tests,{},true,func(n):return n not in savant)
	if g.Kit.caster(h):
		var grants=g.Magic.available(g,draft,false).filter(func(n):return g.Magic.always(draft,n))
		if grants and lv!=3:g.label(page,"Always ready • "+", ".join(grants),15)
		var pool=g.Magic.choices(g,draft,true)
		if lv==3:
			var plain=draft.duplicate(true)
			plain.subclass=""
			pool=g.Magic.choices(g,plain,true)
		for k in 3:
			var need=g.Magic.limits(draft)[k]
			if not need:continue
			page=stage(g,body,steps,["Cantrips","Prepared spells","Mystic Arcanum"][k])
			checks=steps[-1].tests
			g.label(page,"Your current selections are checked. Uncheck a spell to replace it.",15)
			var choices=pool.filter(func(n):return g.Magic.category(draft,n)==k)
			var prior=h.get("prepared",[]).filter(func(n):return n in choices)
			var selection=prior.duplicate()
			picks.append(selection)
			group(g,page,["Cantrips","Prepared spells","Mystic Arcanum"][k],choices,mini(need,choices.size()),selection,checks,{},true,
				(func(n):return n in old_book or n in savant or n in learned) if ci==1 and k==1 else ((func(n):return not g.Magic.always(draft,n)) if ci==7 or lv==3 else Callable()))
			if ci in [5,10,11,2,9] or (ci in [1,7] and k==0):
				checks.append(func():
					return "You may replace one prior spell per category." if prior.filter(func(n):return n not in selection).size()>1 else "")
	var review=stage(g,body,steps,"Review & finish")
	var recap=g.label(review,"",17)
	body.add_child(HSeparator.new())
	var status=g.label(body,"",15,GOLD)
	var bar=HBoxContainer.new()
	body.add_child(bar)
	var state={"at":0}
	var later=g.button(bar,"Later",func():
		g.root.process_mode=Node.PROCESS_MODE_INHERIT
		g.remove_child(d)
		d.queue_free())
	later.tooltip_text="Close without spending your advancement."
	var spacer=Control.new()
	spacer.size_flags_horizontal=3
	bar.add_child(spacer)
	var back=Button.new()
	bar.add_child(back)
	back.text="‹  Back"
	var next=Button.new()
	bar.add_child(next)
	next.name="Advance"
	next.custom_minimum_size=Vector2(208,48)
	back.custom_minimum_size=Vector2(100,48)
	g.color_action(next,Color("#237047"))
	var refresh=func():
		var item=steps[state.at]
		for step in steps:step.page.get_parent().visible=step.page==item.page
		heading.text="STEP %d OF %d    /    %s"%[state.at+1,steps.size(),item.title]
		var msg=""
		for check in item.tests:
			var issue=check.call()
			if msg=="":msg=issue
		var con=h.stats[2]
		for o in stats:con+=int(o.selected==3)
		var extra=lv*(g.mod(con)-g.mod(h.stats[2]))+2*(lv if "Lessons of the First Ones" in inv else int(h.get("tough_inv",false)))
		hp.text="Max HP   %d → %d   •   +1 Hit Die (d%d)"%[h.max_hp,draft.max_hp+extra,g.Kit.DIE[ci]]
		var last=state.at==steps.size()-1
		if last:
			var lines=[hp.text,"Full recovery • HP, Hit Dice, spell slots and class resources","Proficiency   +%d → +%d"%[g.Progress.pb(old),g.Progress.pb(lv)]]+summary
			if forms:lines.append("Known forms • "+", ".join(forms))
			for o in [sub,style,terrain,affinity,fury]:
				if o and o.visible:lines.append(o.get_item_text(o.selected))
			for o in stats:lines.append(g.ABILITY_NAMES[o.selected-1]+" +1")
			if expert:lines.append("Expertise • "+", ".join(expert))
			if inv:lines.append("Invocations • "+", ".join(inv))
			if learned:lines.append("Spellbook • "+", ".join(savant+learned))
			if meta:lines.append("Metamagic • "+", ".join(meta))
			for pick in picks:
				var added=pick.filter(func(n):return n not in h.get("prepared",[]))
				if added:lines.append("New magic • "+", ".join(added))
			recap.text="\n\n".join(lines)
		status.text=msg if msg!="" else ("Finish to save this level and return to the party." if last else "Ready to continue.")
		back.disabled=state.at==0
		next.text="Finish Level Up  •  %d"%lv if last else "Next  ›"
		next.disabled=msg!=""
	for b in body.find_children("*","CheckBox",true,false):b.toggled.connect(func(_on):refresh.call())
	for b in body.find_children("*","CheckButton",true,false):b.toggled.connect(func(_on):refresh.call())
	for o in stats:o.item_selected.connect(func(_i):refresh.call())
	if sub:sub.item_selected.connect(func(_i):refresh.call())
	back.pressed.connect(func():
		state.at=maxi(0,state.at-1)
		refresh.call())
	refresh.call()
	next.pressed.connect(func():
		if h.level!=old or next.disabled:return
		if state.at<steps.size()-1:
			state.at+=1
			refresh.call()
			return
		for j in steps.size():
			for check in steps[j].tests:
				if check.call()!="":
					state.at=j
					refresh.call()
					return
		var log=[]
		if sub:
			draft.subclass=sub.get_item_text(sub.selected)
			if draft.subclass=="Battle Master":draft.superiority=4
			log.append(draft.subclass)
		for o in stats:
			draft.stats[o.selected-1]+=1
			log.append(g.ABILITY_NAMES[o.selected-1]+" +1")
		if style:
			draft.style=style.get_item_text(style.selected)
			log.append(draft.style)
		if forms:draft.forms=forms.duplicate()
		if fury:
			draft.fury=fury.get_item_text(fury.selected)
			log.append(draft.fury)
		if terrain and terrain.visible:draft.land=terrain.get_item_text(terrain.selected)
		if affinity:
			draft.affinity=affinity.get_item_text(affinity.selected)
			log.append(draft.affinity)
		for sk in expert:
			draft.skills=draft.skills.replace(sk,sk+" (Expertise)")
			log.append(sk+" expertise")
		if meta:
			draft.metamagic=meta
			log+=meta.filter(func(n):return n not in h.get("metamagic",[]))
		if inv:
			draft.invocations=h.get("invocations",[])+inv
			log+=inv
			if "Beguiling Influence" in inv:
				for sk in ["Deception","Persuasion"]:
					if not draft.skills.contains(sk):draft.skills+=", "+sk
			if "Lessons of the First Ones" in inv:draft.tough_inv=true
		var extra=lv*(g.mod(draft.stats[2])-g.mod(h.stats[2]))+2*(lv if "Lessons of the First Ones" in inv else int(h.get("tough_inv",false)))
		draft.max_hp+=extra
		g.recalc_record_ac(draft)
		draft.advancements=h.get("advancements",[])+["Level %d • "%lv+" • ".join(summary+log+["HP +%d"%(draft.max_hp-h.max_hp)])]
		if ci==1:
			draft.wizard_book=old_book+savant+learned
			if lv==3:
				var school="evocation" if draft.subclass=="Evoker" else "abjuration"
				var extra_pages=g.Magic.choices(g,draft,true).filter(func(n):return g.Magic.ALL[n].l>0 and g.Magic.ALL[n].school==school and n not in draft.wizard_book)
				draft.wizard_book.append_array(extra_pages.slice(0,2))
		if picks:
			draft.prepared=[]
			for pick in picks:draft.prepared+=pick
			draft.picked_spells=true
			g.Magic.init_list(g,draft)
		g.recalc_record_ac(draft)
		g.Camp.refresh_member(g,draft)
		var training=lv<int(draft.get("training_to",0))
		if not training:draft.erase("training_to")
		var original=h.duplicate(true)
		h.clear()
		h.merge(draft,true)
		if not g.save_guild():
			h.clear()
			h.merge(original,true)
			status.text="Could not save. Check available storage and try again."
			return
		g.sound.cue("level_up")
		g.root.process_mode=Node.PROCESS_MODE_INHERIT
		if away:
			g.note("%s reached level %d and fully recovered."%[h.name,lv])
			if training:g.exploration_message=""
			g.checkpoint()
			g.show_exploration()
			if training:open(g,h,true)
		else:
			g.guild_status="%s reached level %d and fully recovered."%[h.name,lv]
			g.show_party())

static func initial(g,i):
	return {"class":g.CLASSES[i],"level":1,"subclass":"","primal":g.draft.get("primal","Warden") if i==7 else ""}

static func valid_start(g,h):
	var lists=g.draft.get("initial_magic",[])
	var wizard=g.Kit.index(h)==1
	if lists.size()!=(3 if wizard else 2):return false
	var pool=g.Magic.choices(g,h,true)
	if wizard:
		if lists[2].size()!=2:return false
		for n in lists[2]:
			if n not in pool or g.Magic.ALL[n].l!=1 or n in lists[1] or lists[2].count(n)!=1:return false
	for k in 2:
		if lists[k].size()!=mini(g.Magic.limits(h)[k],pool.filter(func(n):return g.Magic.category(h,n)==k).size()):return false
		for n in lists[k]:
			if not n in pool or g.Magic.category(h,n)!=k or lists[k].count(n)!=1:return false
	return true

static func starting(g,page,h,finish):
	if not g.draft.has("initial_magic"):g.draft.initial_magic=[[],[]]
	var wizard=g.Kit.index(h)==1
	if wizard and g.draft.initial_magic.size()==2:g.draft.initial_magic.append([])
	var pool=g.Magic.choices(g,h,true)
	g.label(page,"Starting spells",21,GOLD)
	if wizard:g.label(page,"Pick 3 cantrips and 4 prepared spells. Add 2 more spells below to complete your six-page spellbook.",16)
	var granted=g.Magic.available(g,h,false,true).filter(func(n):return g.Magic.always(h,n))
	if granted:g.label(page,"Always prepared • "+", ".join(granted),15)
	var status=g.label(page,"",16)
	var checks=[]
	for k in 2:
		var need=g.Magic.limits(h)[k]
		if need:
			var choices=pool.filter(func(n):return g.Magic.category(h,n)==k)
			group(g,page,["Cantrips","Prepared level 1 spells"][k],choices,mini(choices.size(),need),g.draft.initial_magic[k],checks,{},true,
				(func(n):return n not in g.draft.initial_magic[2]) if wizard and k==1 else Callable())
	if wizard:
		var pages=pool.filter(func(n):return g.Magic.ALL[n].l==1)
		group(g,page,"Spellbook • two reserve spells",pages,2,g.draft.initial_magic[2],checks,{},true,func(n):return n not in g.draft.initial_magic[1])
	var refresh=func():
		var issues=[]
		for check in checks:
			var issue=check.call()
			if issue!="":issues.append(issue)
		finish.disabled=not issues.is_empty()
		status.text="   /   ".join(issues) if issues else "Ready to save. Uncheck a spell to change your selection."
	for b in page.find_children("*","CheckBox",true,false):b.toggled.connect(func(_on):refresh.call())
	refresh.call()

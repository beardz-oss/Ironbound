extends RefCounted
const W=preload("res://wild.gd")
const GOLD=Color("#eacf8f")
const GREEN=Color("#99dfbe")
const NOTES={
"Wolf":"Pack Tactics gives Advantage beside a conscious ally. Bite topples Medium or smaller targets.",
"Dire Wolf":"Pack Tactics. Bite knocks Large or smaller creatures prone.",
"Brown Bear":"Bite then Claw. Claw knocks Large or smaller targets prone.",
"Giant Spider":"Web restrains on a failed DC 13 Dexterity save. Recharge 5–6.",
"Giant Wolf Spider":"Climb rough surfaces and deliver a venomous bite.",
"Lion":"Replace one Rend with Roar to frighten a foe within 15 ft (Wisdom DC 11).",
"Giant Hyena":"Rampage after wounding an already bloodied enemy. One bonus move and Bite per rest.",
"Allosaurus":"Run straight at least 30 ft. Claws knock prone and unlock a Bite against Large or smaller foes.",
"Elephant":"Charge 20 ft to knock foes prone. Trample a prone enemy as a bonus action.",
"Ape":"Two Fists or throw a Rock up to 50 ft. Rock recharges on 6.",
"Badger":"Burrow through soft ground without slowing down.",
"Giant Badger":"Burrow through soft ground without slowing down.",
"Cat":"Leap using Dexterity. Run 10 ft to jump further.",
"Frog":"Leap over a gap up to 10 ft wide using movement.",
"Rat":"Slip through gaps and leave enemy reach safely.",
"Raven":"Mimic familiar noises to divert attention.",
"Spider":"Slip through cracks, climb walls and ignore webs.",
"Riding Horse":"Carry a pack across rough country. Fast on open ground.",
"Giant Frog":"Bite to grapple. Swallow a Small or smaller victim for one round.",
"Giant Toad":"Bite to grapple. Swallow a Medium or smaller victim for ongoing acid damage."}

static func movement(b):
	var modes=["Walk %d"%b.speed]
	for key in ["fly","climb","swim","burrow"]:
		if b[key]:modes.append(key.capitalize()+" %d"%b[key])
	return "   ·   ".join(modes)+" ft"
static func dice(w):
	return ("%dd%d"%[w.dice,w.sides]+("%+d"%w.damage if w.damage else "") if w.dice else str(w.damage))+" "+w.element+(" + %dd%d poison"%w.venom if w.venom else "")
static func info(g,h,n):
	var b=W.FORMS[n]
	var lines=["%s    •    CR %s    •    AC %d    •    %s"%[b.size,W.cr(b.cr),W.ac(g,h,n),movement(b)]]
	var facts=["STR %d    DEX %d    CON %d"%b.stats]
	if b.size=="Tiny" or "Compression" in b.traits:facts.append("Fits through gaps")
	if b.dark:facts.append("Darkvision %d ft"%b.dark)
	if b.blind:facts.append("Blindsight %d ft"%b.blind)
	for s in b.skills:facts.append("%s %+d"%[s,b.skills[s]])
	if b.resist:facts.append("Resists "+", ".join(b.resist))
	lines.append("   ·   ".join(facts))
	for w in b.attacks.values():lines.append("%s    %+d to hit    /    %d ft    /    %s"%[w.name,w.bonus,w.long,dice(w)])
	if b.multi:lines.append("Multiattack   •   "+" + ".join(b.multi))
	if b.traits or b.special:lines.append("   ·   ".join(b.traits+b.special))
	if NOTES.has(n):lines.append(NOTES[n])
	elif n in ["Boar","Giant Boar","Warhorse","Giant Goat","Goat","Elk","Rhinoceros","Giant Seahorse"]:lines.append("Charge straight toward a foe for 20 ft before striking for extra damage.")
	elif n in ["Giant Crab","Giant Scorpion","Crocodile","Giant Octopus","Constrictor Snake","Giant Constrictor Snake"]:lines.append("Can grapple foes. A held enemy must escape to move.")
	return "\n".join(lines)
static func brief(g,h):
	var s=h.get("primal","Warden")+"    •    Druidic    •    Speak with Animals"
	if h.level<2:return s
	s+="\nWild Shape   %d / %d    •    %d forms    •    CR ≤ %s    •    %d temporary HP"%[h.get("power",0),g.Kit.charges(g,h,h.level),W.limit(h.level),W.cr(W.max_cr(h)),W.thp(h)]
	if W.active(h):s+="\n"+h.wild_form+"    •    "+W.clock(h)+" left    •    %d temp HP    •    gear merged"%h.get("buffer",h.get("field_buffer",0))
	if h.has("familiar"):s+="\nFey companion   •   "+h.familiar
	if h.level>=3:s+="\n"+h.subclass+("   •   "+h.get("land","Arid") if W.land(h) else "")
	if h.level>=5:s+="    /    Wild Resurgence"
	if h.level>=7:s+="    /    "+h.get("fury","Primal Strike")
	if W.moon(h) and h.level>=6:s+="\nLunar Radiance   •   Wisdom bonus to Constitution saves in Beast form"
	if W.moon(h) and h.level>=10:s+="\nMoonlight Step   •   %d left"%W.steps(g,h)
	if W.land(h) and h.level>=6:s+="\nNatural Recovery   •   free Circle cast "+("spent" if h.get("free_land",false) else "ready")
	if W.ward(h)!="":s+="\nNature’s Ward   •   immune to Poisoned   •   resists "+W.ward(h)
	return s
static func card(g,page,h,n):
	var box=g.book_frame(page,Color("#203539"))
	var head=g.tokens.header(box,g.tokens.foe(n,"srd-2024"),58)
	g.label(head,n+("    /    Current form" if h.get("wild_form","")==n else ""),18,GOLD)
	g.label(head,info(g,h,n),14)
static func sheet(g,tabs,h):
	if not W.druid(h):return
	var page=g.sheet_page(tabs,"Druid")
	g.label(page,brief(g,h),17,GREEN)
	g.label(page,"Magician adds a cantrip and your Wisdom bonus to Arcana and Nature." if h.get("primal","Warden")=="Magician" else "Warden grants martial weapons and medium armor.",15)
	if h.level<2:
		g.label(page,"At level 2 you learn four Beast forms and can call a Fey companion.",15)
		return
	g.label(page,"Transform or revert with a bonus action. You keep your HP, mind, voice and concentration. Equipment merges. Change one form at a long rest.",15)
	for n in W.known(h):card(g,page,h,n)

# A level-up grants new slots at 2, 4 and 8. One additional swap is
# available because Ironbound level-ups also complete a long rest.
static func learn(g,page,steps,h,draft,sub):
	var previous=W.known(h)
	var chosen=W.known(draft)
	var need=W.limit(draft.level)
	var hint=g.label(page,"",15,GREEN)
	var status=g.label(page,"",16,GOLD)
	var grid=GridContainer.new()
	grid.columns=2
	grid.size_flags_horizontal=3
	page.add_child(grid)
	var buttons={}
	for n in W.FORMS:
		var b=W.FORMS[n]
		if b.fly and draft.level<8:continue
		if b.cr>maxf(W.max_cr(draft),1.0 if sub else 0.0):continue
		var pick=CheckButton.new()
		grid.add_child(pick)
		pick.size_flags_horizontal=3
		pick.icon=g.tokens.foe(n,"srd-2024")
		pick.add_theme_constant_override("icon_max_width",32)
		pick.add_theme_font_size_override("font_size",14)
		pick.text=n+"   ·   "+W.cr(b.cr)
		pick.button_pressed=n in chosen
		pick.toggled.connect(g.Camp.toggle.bind(chosen,n))
		buttons[n]=pick
	var update=func():
		if sub:draft.subclass=sub.get_item_text(sub.selected)
		var lost=previous.filter(func(n):return n not in chosen).size()
		for n in buttons:
			var pick=buttons[n]
			pick.visible=W.eligible(draft,n)
			if not pick.visible and n in chosen:
				chosen.erase(n)
				pick.set_pressed_no_signal(false)
			pick.tooltip_text=info(g,draft,n)
			pick.disabled=chosen.size()>=need if not pick.button_pressed else n in previous and lost>=1
		hint.text="CR ≤ %s   /   %s   /   Hover over a form for attacks and movement.\n%s"%[W.cr(W.max_cr(draft)),"Flight unlocked" if draft.level>=8 else "Flight at level 8","Recommended forms are checked. Uncheck any to customize." if not previous else "Keep your forms or replace one. Uncheck a form first to make room."]
		status.text="%d / %d     •     "%[chosen.size(),need]+", ".join(chosen)
		return "" if chosen.size()==need and lost<=1 else "Choose %d eligible forms."%need
	steps[-1].tests.append(update)
	return chosen

static func camp(g,box,h,draft,saved):
	if not W.druid(h) or h.level<2:return
	var old=W.known(h)
	var pool=W.FORMS.keys().filter(func(n):return W.eligible(h,n) and n not in old)
	g.label(box,"Wild Shape   /   "+", ".join(old),16,GOLD)
	g.label(box,"Swap one form at dawn, or leave both menus unchanged.",14)
	var row=HBoxContainer.new()
	box.add_child(row)
	for mode in ["Forget","Learn"]:
		var key=mode+str(h.id)
		var names=[""]+(old if mode=="Forget" else pool)
		var opt=OptionButton.new()
		row.add_child(opt)
		opt.size_flags_horizontal=3
		for n in names:
			opt.add_item((mode+" a form…") if n=="" else n+"  •  CR "+W.cr(W.FORMS[n].cr))
			if n!="":opt.get_popup().set_item_tooltip(opt.item_count-1,info(g,h,n))
		opt.select(maxi(0,names.find(saved.get(key,""))))
		draft[key]=names[opt.selected]
		opt.item_selected.connect(func(j):draft[key]=names[j])
static func swap_ok(h,draft,apply=false):
	var a=draft.get("Forget"+str(h.id),"")
	var b=draft.get("Learn"+str(h.id),"")
	if a=="" and b=="":return true
	var forms=W.known(h)
	if a not in forms or b in forms or not W.eligible(h,b):return false
	if apply:
		forms[forms.find(a)]=b
		h.forms=forms
	return true

static func window(g,title):
	var d=AcceptDialog.new()
	g.add_child(d)
	d.title=title
	d.ok_button_text="Back"
	d.visibility_changed.connect(func():
		if not d.visible:d.queue_free())
	return d
static func option(g,d,page,text,tip,callback,enabled=true):
	var b=g.button(page,text,func():
		d.hide()
		callback.call())
	b.disabled=not enabled
	b.tooltip_text=tip
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.size_flags_horizontal=3
	b.custom_minimum_size.y=38
	b.add_theme_font_size_override("font_size",15)
	return b
static func finish(g,h,i,message):
	if i>=0:
		g.targeting=false
		g.spell_choice=""
		if message!="":g.combat_note(h.name+" • "+message,"status")
		g.refresh_combat()
	else:
		g.exploration_message=h.name+" • "+message
		g.note(g.exploration_message)
		g.checkpoint()
		g.show_exploration()
static func shift(g,h,i,n):
	if W.change(g,h,n,i):
		finish(g,h,i,"" if i>=0 else ("Returned to natural form." if n=="" else "Wild Shape • "+n+" • "+W.clock(h)+" remaining."))
static func field(g):
	var party=g.adventure_members().filter(func(h):return W.druid(h) and h.hp>0 and not h.get("dead",false))
	if party.size()==1:menu(g,party[0]);return
	var d=window(g,"Druids of the party")
	var page=g.book_frame(d,Color("#20383b"))
	for h in party:option(g,d,page,h.name+"    •    "+h.get("wild_form","Natural form"),brief(g,h),menu.bind(g,h))
	g.popup_safe(d)
static func menu(g,h,i=-1):
	var combat=i>=0
	if h.hp<=0 or not W.druid(h):return
	if combat and (g.busy or g.finished or i!=g.order[g.turn] or g.auto_combat or g.modal_pending):return
	if not combat and g.DM.locked(g):return
	var d=window(g,h.name+"    /    Druid")
	var page=g.book_frame(d,Color("#213c39"))
	g.label(page,brief(g,h),17,GREEN)
	var action=not combat or g.Focus.normal(h)>0
	var bonus=not combat or not h.bonus_spent
	if W.active(h):
		var safe=not combat or W.anchor(g,i,"")!=null
		option(g,d,page,"Return to natural form    /    Bonus action" if safe else "Move to clear ground to revert","Bonus action • No Wild Shape use required\nReturn to your natural form and equipment. Requires clear ground that fits your natural body. Your remaining HP and concentration are retained.",shift.bind(g,h,i,""),bonus and safe)
		if combat:g.Feral.controls(g,h,i,d,page)
	if h.level>=2:
		g.label(page,"Wild Shape    /    Bonus action    •    Hover for details",16,GOLD)
		if not bonus:g.label(page,"Bonus action spent. You can still use available Beast actions.",14)
		elif h.power==0:g.label(page,"No uses left. Rest or use Wild Resurgence at level 5.",14)
		if h.has("moon_lock"):g.label(page,"Leave the Moonbeam before transforming again.",15)
		var grid=GridContainer.new()
		grid.columns=2
		page.add_child(grid)
		for n in W.known(h):
			var open=not combat or W.anchor(g,i,n)!=null
			var form=W.FORMS[n]
			var rate=maxi(form.speed,maxi(form.swim,form.fly))
			var motion="Fly " if form.fly and rate==form.fly else ("Swim " if form.swim and rate==form.swim else "")
			var text=n+"   ·   "+("AC %d   /   %s%d ft"%[W.ac(g,h,n),motion,rate] if open else "No space")
			var b=option(g,d,grid,text,"Bonus action • Spend 1 Wild Shape use\nAssume this known Beast form, gain temporary HP, and merge your gear. Retain your own HP, mind, voice and concentration. Requires room for the form, an unspent bonus action and no Moonbeam transformation lock. Recover one use on a short rest, all on a long rest.\n\n"+info(g,h,n),shift.bind(g,h,i,n),open and bonus and h.power>0 and not h.has("moon_lock"))
			b.icon=g.tokens.foe(n,"srd-2024")
			b.add_theme_constant_override("icon_max_width",39)
	if not combat:g.Trail.controls(g,h,d,page)
	if combat:g.Feral.circle_controls(g,h,i,d,page)
	if h.level>=2:
		g.label(page,"Nature magic",16,GOLD)
		if not W.active(h):
			option(g,d,page,"Wild Companion    /    Call a Fey familiar","Magic action. Spend a Wild Shape use or a spell slot. Helps in combat and scouts until a long rest.",familiar.bind(g,h,i),action and (h.power>0 or h.wizard_slots.any(func(v):return v>0)))
		if h.level>=5:
			if h.power==0 and (not combat or not h.get("renewed",false)):slots(g,h,i,d,page,"Wild Resurgence",1)
			option(g,d,page,"Wild Resurgence    /    Trade 1 use for a level 1 slot","No action. Once per long rest.",exchange.bind(g,h,i,"Slot",0),not h.get("resurgence_slot",false) and h.power>0 and h.wizard_slots[0]<g.Kit.cap(g,h,h.level)[0])
		if W.moon(h) and h.level>=10 and W.steps(g,h)<maxi(1,g.mod(h.stats[4])):slots(g,h,i,d,page,"Recover Moonlight Step",2)
	g.popup_safe(d,Vector2i(785,675))
static func slots(g,h,i,d,page,key,minimum):
	for lv in range(minimum,7):
		if h.wizard_slots[lv-1]>0:option(g,d,page,"%s    /    Spend a level %d slot (%d left)"%[key,lv,h.wizard_slots[lv-1]],("Free • Spend this slot to recover 1 Wild Shape use. Requires zero uses remaining; once per turn in combat." if key=="Wild Resurgence" else "Free • Spend this level 2+ slot to recover 1 Moonlight Step use, up to your Wisdom modifier maximum. Requires Circle of the Moon level 10.")+" Spent slots return on a long rest.",exchange.bind(g,h,i,key,lv))
static func exchange(g,h,i,key,lv):
	if i>=0 and (g.busy or g.finished or i!=g.order[g.turn]):return
	if lv and h.wizard_slots[lv-1]<=0:return
	match key:
		"Slot":
			if h.level<5 or h.power<1 or h.get("resurgence_slot",false) or h.wizard_slots[0]>=g.Kit.cap(g,h,h.level)[0]:return
			h.power-=1
			h.wizard_slots[0]+=1
			h.resurgence_slot=true
			key="Wild Resurgence • restored a level 1 slot"
		"Wild Resurgence":
			if h.level<5 or lv<1 or h.power!=0 or (i>=0 and h.get("renewed",false)):return
			h.power=1
			if i>=0:h.renewed=true
		"Recover Moonlight Step":
			if not W.moon(h) or h.level<10 or lv<2 or W.steps(g,h)>=maxi(1,g.mod(h.stats[4])):return
			h.steps_left=W.steps(g,h)+1
		_:return
	if lv:h.wizard_slots[lv-1]-=1
	h.slots=h.wizard_slots[0]
	finish(g,h,i,key+("    •    spent level %d slot"%lv if lv else ""))
static func familiar(g,h,i):
	var d=window(g,"Wild Companion    /    Choose a spirit")
	var page=g.book_frame(d,Color("#223b3b"))
	g.label(page,"A Fey scout accompanies you until dawn. It can Help once per round or investigate a scene. It never attacks.",16,GREEN)
	var shape=g.Training.select_box(page,W.FORMS.keys().filter(func(n):return W.FORMS[n].cr==0))
	shape.select(maxi(0,shape.get_item_count()-1))
	for lv in 7:
		if lv==0 and h.power<1 or lv and (h.wizard_slots[lv-1]<1 or (i>=0 and g.slot_cast_this_turn)):continue
		option(g,d,page,"Spend a Wild Shape use" if not lv else "Spend a level %d slot"%lv,"Magic action • Spend the resource shown\nCall the selected Fey familiar until the next long rest, replacing any current familiar. It cannot attack. It can scout and use Help once per turn in combat. Requires natural form. Wild Shape recovers one use on a short rest and all on a long rest; slots recover on a long rest.",func():summon(g,h,i,shape.get_item_text(shape.selected),lv))
	g.popup_safe(d)
static func summon(g,h,i,n,lv):
	if W.active(h) or h.level<2 or n not in W.FORMS or W.FORMS[n].cr!=0:return
	if (lv==0 and h.power<1) or (lv>0 and h.wizard_slots[lv-1]<=0):return
	if i>=0:
		if g.order[g.turn]!=i or (lv and g.slot_cast_this_turn) or not g.use_action():return
		if lv:g.slot_cast_this_turn=true
		g.Stealth.reveal(g,h,"calling a familiar")
	if lv:
		h.wizard_slots[lv-1]-=1
		h.slots=h.wizard_slots[0]
	else:h.power-=1
	h.familiar=n
	finish(g,h,i,"A Fey "+n+" answers your call.")

# Enumerate affordable collections of missing slots in descending order.
static func recovery_sets(missing,budget,highest=5):
	var plans=[]
	for level in range(mini(budget,highest),0,-1):
		if missing[level-1]<=0:continue
		var rest=missing.duplicate()
		rest[level-1]-=1
		plans.append([level])
		for tail in recovery_sets(rest,budget-level,level):plans.append([level]+tail)
	return plans
static func recovery(g,page,h):
	if not W.land(h) or h.level<6 or h.get("dead",false) or h.get("recovered_today",false):return []
	var missing=g.Progress.slots(h.level)
	for i in 5:missing[i]-=h.wizard_slots[i]
	var plans=recovery_sets(missing,ceili(h.level/2.0))
	if not plans:return []
	var labels=["Save Natural Recovery for later"]
	for plan in plans:
		labels.append("Restore   "+ " + ".join(plan.map(func(l):return "L%d"%l)))
	var row=HBoxContainer.new()
	page.add_child(row)
	g.label(row,"Natural Recovery   /   "+h.name,15,GREEN)
	var select=g.Training.select_box(row,labels)
	select.tooltip_text="Once each long rest. Recover up to half your Druid level rounded up in spell levels, through level 5."
	return [select,plans]
static func recover(h,setting):
	if not setting or setting[0].selected<1 or h.get("recovered_today",false):return ""
	var plan=setting[1][setting[0].selected-1]
	for level in plan:h.wizard_slots[level-1]+=1
	h.slots=h.wizard_slots[0]
	h.recovered_today=true
	return h.name+" • Natural Recovery • "+setting[0].get_item_text(setting[0].selected)

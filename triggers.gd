extends RefCounted

# A decision suspends the exact attack that caused it. Values are costs,
# not button positions. Zero always means "leave resources untouched".
const DEFAULTS={"Wild Magic":"Auto","Divine Smite":"Ask","Shield":"Ask","Opportunity attack":"Auto","Uncanny Dodge":"Ask","Sneak Attack":"Auto","Fount of Moonlight":"Auto"}
const MODES=["Ask","Auto","Never"]
const GOLD=Color("#f2ce89")
const MINT=Color("#97dacf")

static func player(h):
	return h.get("hero",true) and not h.has("guest_key")

static func mode(h,key):
	return h.get("decisions",{}).get(key,DEFAULTS.get(key,"Ask"))

static func set_choice(g,h,key,value):
	if not player(h):return
	if not h.has("decisions"):h.decisions={}
	h.decisions[key]=value
	if h.has("id"):
		var record=g.guild_find(h.id)
		if not record.is_empty():
			record.decisions=h.decisions.duplicate(true)
			g.save_guild()

static func row(g,page,h,key,hint):
	var box=g.panel(page)
	var line=HBoxContainer.new()
	box.add_child(line)
	var title=g.label(line,key,18,GOLD)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var selector=g.Training.select_box(line,MODES)
	selector.custom_minimum_size.x=155
	selector.name=key.replace(" ","")+"Mode"
	selector.select(MODES.find(mode(h,key)))
	selector.tooltip_text=hint
	selector.item_selected.connect(func(index):set_choice(g,h,key,MODES[index]))
	g.label(box,hint,15)
	return box

static func sheet(g,tabs,h):
	if not player(h):return
	var page=g.sheet_page(tabs,"Triggers")
	g.label(page,h.name+"   /   Combat decisions",21,GOLD)
	g.label(page,"Ask pauses play. Auto takes the first available option. Never skips it. Auto-Combat saves spell slots and limited powers even on Auto. Free reactions and Sneak Attack still respect Never.",15,MINT)
	if h.has("reaction"):g.label(page,"Reaction "+("ready" if h.reaction else "spent")+"   •   Bonus action "+("spent" if h.bonus_spent else "ready"),15)
	var timer=g.Durations.describe(h)
	if timer!="":g.label(page,timer,16,MINT)
	if g.NewPaths.path(h)=="War Domain":row(g,page,h,"Guided Strike","Spend Channel Divinity for +10 when it can turn a miss into a hit.")
	if g.NewPaths.path(h)=="Scout":row(g,page,h,"Skirmisher","Reaction: retreat along a legal route when an enemy ends its turn beside you. No opportunity attacks.")
	var cls=g.Kit.index(h)
	if cls==2:row(g,page,h,"Ensnaring Strike","After a weapon hit on your turn. Uses a bonus action and concentration.")
	if cls==9:
		row(g,page,h,"Searing Smite","On a melee weapon or unarmed hit, choose one smite. When both are available, Ask opens a single picker. If both are Auto, Divine goes first.")
		var info="After a hit with a melee weapon or unarmed strike on your turn. Uses a bonus action. Auto spends the free use first, then the lowest available slot."
		if h.level>=2:info+="  Free use "+("spent until long rest." if h.get("smite_used",false) else "ready.")
		else:info+="  Prepare the spell first. At level 2 it is always prepared."
		var box=row(g,page,h,"Divine Smite",info)
		var crit=CheckBox.new()
		box.add_child(crit)
		crit.text="Only offer Divine Smite on critical hits"
		crit.button_pressed=h.get("decisions",{}).get("crit_only",false)
		crit.toggled.connect(func(on):set_choice(g,h,"crit_only",on))
		if h.level>=11:g.label(box,"Radiant Strikes   /   +1d8 radiant on every qualifying hit, even if you pass on Smite.",15,MINT)
	if "Shield" in g.Magic.available(g,h):
		row(g,page,h,"Shield","Reaction when +5 AC would turn a hit into a miss or Magic Missile targets you. Prepare Shield and keep a slot available. Auto uses the lowest slot.")
	for spell in ["Counterspell","Hellish Rebuke","Feather Fall"]:
		if spell in g.Magic.available(g,h):row(g,page,h,spell,g.Reactions.NOTES[spell])
	if g.Paths.path(h)=="College of Lore":row(g,page,h,"Cutting Words","Try to foil a hit using Inspiration.")
	if g.Paths.path(h)=="Light Domain":row(g,page,h,"Warding Flare","Impose disadvantage before an attack.")
	if g.Paths.path(h)=="Wild Magic Sorcery":
		row(g,page,h,"Wild Magic","After a combat spell uses a slot, roll once per turn. A 20 triggers the d100 table. Spent Tides of Chaos guarantees the surge and recharges, even on Never.")
		if h.level>=6:row(g,page,h,"Bend Luck","Alter a nearby attack by 1d4 for 1 Sorcery Point.")
		g.Surge.show_chart(g,page)
	if cls==7 and h.level>=7:
		row(g,page,h,"Fount of Moonlight","While concentrating on Fount of Moonlight, spend your reaction to try to blind a visible attacker.")
	if cls==3:
		row(g,page,h,"Sneak Attack","Once per turn, add damage to a qualifying hit. Costs no action.")
		if h.level>=5:row(g,page,h,"Uncanny Dodge","Spend your reaction to halve damage from an attacker you can see.")
	row(g,page,h,"Opportunity attack","Spend your reaction when a foe leaves your reach. While hidden, Auto still asks before revealing you in manual play.")

static func choose(g,h,key,info,choices,epoch,force_ask=false):
	if choices.is_empty() or g.generation!=epoch or g.finished:return 0
	if not player(h):return choices[0][0]
	var pref=mode(h,key)
	if pref=="Never":return 0
	if g.conserving():
		# Only allow free or turn-refreshing effects. A trigger set to Auto
		# in manual play must not burn a slot, rest charge or class point.
		if key not in ["Opportunity attack","Sneak Attack","Uncanny Dodge","Fount of Moonlight","Wild Magic"]:return 0
		return choices[0][0]
	if pref=="Auto" and not force_ask:return choices[0][0]
	if g.modal_pending:return 0
	var stamp=g.turn_stamp
	var was_active=g.arena.active
	var result={"value":0}
	var d=AcceptDialog.new()
	d.name="CombatDecision"
	d.title=h.name+"   /   "+key
	d.exclusive=true
	d.ok_button_text="Pass"
	g.add_child(d)
	var frame=PanelContainer.new()
	frame.add_theme_stylebox_override("panel",g.Folio.frame(Color("#152831"),16,14))
	var viewport=g.get_viewport_rect().size
	var height=430 if key=="Smite" else mini(556,264+choices.size()*46)
	if key=="Smite":frame.custom_minimum_size.x=minf(735,viewport.x*.84)
	frame.custom_minimum_size=Vector2(minf(550,viewport.x*.84),minf(height-55,viewport.y*.88-64))
	d.add_child(frame)
	var scroll=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	frame.add_child(scroll)
	var box=VBoxContainer.new()
	box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation",8)
	scroll.add_child(box)
	g.label(box,key,21,GOLD)
	g.label(box,info,17)
	var rows={}
	if key=="Smite":
		var gems=preload("res://slot_gems.gd").new()
		box.add_child(gems)
		gems.set_hero(g,h)
	for opt in choices:
		var host=box
		if key=="Smite":
			var n=opt[2]
			if not rows.has(n):
				var bar=HBoxContainer.new()
				bar.add_theme_constant_override("separation",6)
				box.add_child(bar)
				var tile=VBoxContainer.new()
				tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				tile.custom_minimum_size.x=150
				bar.add_child(tile)
				g.label(tile,n,18,GOLD if n=="Divine Smite" else Color("#ffab83"))
				g.label(tile,"Radiant on impact" if n=="Divine Smite" else "Fire now and each turn until CON save",14,MINT)
				rows[n]=bar
			host=rows[n]
		var btn=g.button(host,opt[1],func():
			if not d.visible:return
			result.value=opt[0]
			d.hide())
		btn.name="Cost"+str(opt[0])
		btn.tooltip_text=opt[1]
		btn.custom_minimum_size.y=36
		if key=="Smite":
			btn.tooltip_text=opt[3]
			btn.add_theme_font_size_override("font_size",14)
			btn.custom_minimum_size=Vector2(85,62)
			btn.size_flags_horizontal=Control.SIZE_FILL
			btn.add_theme_color_override("font_color",MINT if opt[0]<0 else GOLD)
	g.arena.active=false
	g.modal_pending=true
	g.popup_safe(d,Vector2i(780 if key=="Smite" else 580,height))
	d.get_ok_button().grab_focus()
	await d.visibility_changed
	d.queue_free()
	await d.tree_exited
	if g.generation!=epoch:return 0
	g.modal_pending=false
	if is_instance_valid(g.arena):g.arena.active=was_active
	if g.turn_stamp!=stamp or g.finished or h.hp<=0:return 0
	if result.value==0:g.write_log(h.name+" passes on "+key+".")
	return result.value

static func take(g,h,key,info,epoch,force_ask=false):
	return (await choose(g,h,key,info,[[1,"Use "+key]],epoch,force_ask))==1

static func capable(h):
	return h.hp>0 and not h.get("banished",false) and not h.get("astral",false) and not h.get("chaos_plant",false) and not h.get("chaos_goat",false) and not h.get("dead",false) and not h.get("incapacitated",false) and not h.get("bound",false) and not h.get("lethargy",false)

static func ready(g,h,spell):
	return player(h) and capable(h) and not h.get("rage",false) and not h.get("silenced",false) and g.Wild.allowed(h,spell) and g.Magic.caster(g,h) and spell in g.Magic.available(g,h)

static func slots(g,i):
	var h=g.units[i]
	if h.get("trigger_slot_turn",-1)==g.turn_stamp or (i==g.order[g.turn] and g.slot_cast_this_turn):return []
	var found=[]
	var pool=h.get(g.Kit.pool(h),[])
	for j in pool.size():
		if pool[j]>0 and not (j==5 and g.Kit.index(h)==11):found.append(j+1)
	return found

static func spend(g,i,n,cost):
	var h=g.units[i]
	g.Magic.pay(h,n,cost)
	if cost>0:
		h.trigger_slot_turn=g.turn_stamp
		if i==g.order[g.turn]:g.slot_cast_this_turn=true
	g.Records.cast(h,cost)
	g.Paths.ward(g,h,n,cost)
	g.Stealth.cast(g,h,n)
	return "free use" if cost<0 else "level %d slot"%cost

static func shield(g,actor,i,title,total,ac,epoch,darts=0):
	var h=g.units[i]
	if h.get("shielded",false):return darts>0
	if not darts and (total<ac or total>=ac+5):return false
	if g.Reactions.costs(g,i,"Shield").is_empty():return false
	var info="%s • %s\n"%[g.units[actor].name,title]
	if darts:info+="Block all %d darts and gain +5 AC."%darts
	else:info+="Attack %d hits AC %d. Raise AC to %d and it misses."%[total,ac,ac+5]
	info+="\nUses your reaction. Lasts until your next turn."
	if h.get("hidden",false):info+=" Casting ends Hidden."
	var cost=await g.Reactions.request(g,i,"Shield",info,epoch)
	if not cost or epoch!=g.generation:return false
	h.shielded=true
	if not h.has("spell_ranks"):h.spell_ranks={}
	h.spell_ranks.Shield=maxi(cost,1)
	var payment=h.get("reaction_payment","level %d slot"%cost) if player(h) else "monster spell use"
	g.combat_note("%s casts Shield • reaction • %s • %s • +5 AC until next turn."%[h.name,payment,("Magic Missile blocked" if darts else "AC %d → %d against %d"%[ac,ac+5,total])],"status")
	g.play_sound("mage_armor")
	g.arena.trigger_pulse(i,false)
	await g.flash(h.pos,"ability","SHIELD  +5 AC",epoch,.58)
	return true

static func missiles(g,actor,i,count,epoch):
	var h=g.units[i]
	if h.get("chaos_shield",false):
		g.combat_note(h.name+" • Spectral shield deflects every dart.")
		return true
	var blocked=await shield(g,actor,i,"Magic Missile",0,0,epoch,count)
	if epoch!=g.generation:return true
	if blocked:g.combat_note("%s • Shield negates all %d Magic Missile darts • 0 damage."%[h.name,count],"damage")
	return blocked

static func qualifies(h,weapon):
	return not h.get("ranged",false) or weapon in ["Javelin","Handaxe","Dagger"]

static func target_type(t):
	var kind=preload("res://creature_cards.gd").creature_type(t,t.get("kind",""))
	if load("res://extended_species.gd").target_type(t,"undead"):kind+=" (also treated as Undead)"
	elif load("res://extended_species.gd").target_type(t,"construct"):kind+=" (also treated as Construct)"
	return kind

static func outsider(t):
	var kind=target_type(t).to_lower().replace("("," ").replace(")"," ").split(" ")
	return "undead" in kind or "fiend" in kind or load("res://extended_species.gd").target_type(t,"undead")

# Unique button codes keep the chosen spell and payment together through
# a suspended hit. Negative = free Divine, 1..6 = Divine, 11..16 = Searing.
static func smites(g,i,j,weapon,critical):
	var h=g.units[i]
	if i!=g.order[g.turn] or h.bonus_spent or g.Kit.index(h)!=9 or not qualifies(h,weapon) or g.conserving():return []
	var extra=int(outsider(g.units[j]))
	var mult=2 if critical else 1
	var options=[]
	for n in ["Divine Smite","Searing Smite"]:
		if mode(h,n)=="Never" or not ready(g,h,n):continue
		var divine=n=="Divine Smite"
		if divine and not critical and h.get("decisions",{}).get("crit_only",false):continue
		var levels=slots(g,i)
		if divine and h.level>=2 and not h.get("smite_used",false):levels.push_front(-1)
		for cost in levels:
			var lv=maxi(1,cost)
			var title="Free" if cost<0 else "L%d  ×%d"%[lv,h[g.Kit.pool(h)][lv-1]]
			var dice="%dd8"%[(1+lv+extra)*mult] if divine else "%dd6"%[lv*mult]
			var detail=dice+" radiant" if divine else dice+" fire on impact and %dd6 at the start of each target turn until a successful CON save."%lv
			options.append([cost if divine else 10+cost,title+"\n"+dice,n,n+"   /   "+("Once per long rest" if cost<0 else "Level "+str(lv))+"\n"+detail])
	return options

static func smite(g,i,j,weapon,critical,epoch,parts,pool):
	var options=smites(g,i,j,weapon,critical)
	if options.is_empty() or epoch!=g.generation or g.finished:return 0
	var h=g.units[i]
	var t=g.units[j]
	var msg="%s hits %s. Choose one bonus action or pass."%[weapon,t.name]
	if outsider(t) and options[0][2]=="Divine Smite":msg+="\n%s • extra radiant die included."%target_type(t)
	if critical:msg+="  Critical hit • impact dice doubled."
	var code=options[0][0]
	if options.any(func(opt):return mode(h,opt[2])=="Ask"):
		code=await choose(g,h,"Smite",msg,options,epoch,true)
	if not code or epoch!=g.generation or g.finished:return 0
	if not smites(g,i,j,weapon,critical).any(func(opt):return opt[0]==code):return 0
	var searing=code>10
	var n="Searing Smite" if searing else "Divine Smite"
	var cost=code-10 if searing else code
	h.bonus_spent=true
	if cost>0:g.slot_cast_this_turn=true
	if await g.Reactions.counter(g,i,n,epoch) or epoch!=g.generation:
		if cost>0:g.slot_cast_this_turn=false
		else:h.smite_used=true
		return 0
	var payment=spend(g,i,n,cost)
	var extra=int(outsider(t)) if not searing else 0
	g.combat_note("%s • %s • bonus action • %s%s."%[h.name,n,payment," • +1d8 against "+target_type(t) if extra else ""])
	if g.Hazards.blocked(g,h.pos,maxi(1,cost),t.pos,true):return 0
	var mult=2 if critical else 1
	if searing:
		var fire=g.Magic.dice(g,cost*mult,6,pool)
		g.Impact.part(g,t,parts,"fire",fire)
		g.combat_note(n+" • +%d fire"%fire,"damage")
		g.Charms.add(g,i,j,n,cost,8+g.Progress.pb(h.level)+g.Magic.modifier(g,h,n))
	g.arena.trigger_pulse(j,true)
	g.play_sound("critical")
	await g.flash(t.pos,"ability",n.to_upper(),epoch,.65)
	return 0 if searing else (1+maxi(1,cost)+extra)*mult

static func radiant(g,h,t,weapon,critical,smite_dice,parts=null,pool=null):
	var total=0
	if h.get("divine_favor",false) and weapon.to_lower()!="unarmed strike":
		total=g.Magic.dice(g,2 if critical else 1,4,pool)
		g.combat_note("Divine Favor • %dd4 = +%d radiant"%[2 if critical else 1,total],"damage")
	if g.Kit.index(h)!=9 or not qualifies(h,weapon):return g.Impact.part(g,t,parts,"radiant",total)
	for part in [["Divine Smite",smite_dice],["Radiant Strikes",(2 if critical else 1) if h.level>=11 else 0]]:
		if not part[1]:continue
		var rolls=[]
		var points=0
		for k in part[1]:
			var die=g.rng.randi_range(1,8)
			g.Damage.record(pool,8,die)
			rolls.append(str(die))
			points+=die
		g.combat_note("%s%s • %dd8 [%s] = %d radiant"%[part[0]," • critical" if critical else "",part[1],", ".join(rolls),points],"damage")
		total+=points
	return g.Impact.part(g,t,parts,"radiant",total)

static func dodge(g,i,title,can_see,epoch):
	var t=g.units[i]
	if not can_see or g.Kit.index(t)!=3 or t.level<5 or not t.reaction or not capable(t):return false
	if not await take(g,t,"Uncanny Dodge",title+" hits. Spend your reaction to halve the damage?",epoch):return false
	t.reaction=false
	g.combat_note(t.name+" • Uncanny Dodge • reaction spent.")
	return true

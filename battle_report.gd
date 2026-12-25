extends RefCounted
# Kept on battle copies, never on the permanent character. This also keeps
# partial counts on a suspended turn and discards them on a rewind.
const GOLD=Color("#f0ce89")
const MINT=Color("#90e0cc")
const COSTS={"second_wind":"Second Wind","action_surge":"Action Surge","superiority":"superiority dice","sp":"Sorcery Points","mark_charges":"free marks","power":"class uses"}
const USED={"breaths":"breaths","ambush":"Dread Ambusher","flare":"Warding Flare","smite_used":"free Smite","free_land":"Natural Recovery","tides_spent":"Tides of Chaos","cunning_used":"Magical Cunning"}
static func start(g):
	for i in g.units.size():
		var h=g.units[i]
		h.battle_id=i
		if not h.hero:continue
		var data={"best":0,"area":0,"name":"","level_slots":{},"resources":{},"gold":g.party_gold,"xp_before":h.get("xp",0),"round":g.round_no}
		for k in COSTS.keys()+USED.keys():data.resources[k]=int(h.get(k,0))
		h.tally=data

static func hit(h,target,amount):
	if not h.has("tally") or amount<=0 or target.hero:return
	var r=h.tally
	r.best=maxi(r.best,amount)

static func target(h,t,source):
	if not h.has("tally") or t.hero or not t.has("battle_id"):return
	var f=h.get("casting_summary",{})
	if source==h.get("focus",{}).get("spell","") and source!="":f=h.focus
	if not f or f.get("spell","")!=source:return
	if not f.has("struck"):f.struck=[]
	if t.battle_id not in f.struck:f.struck.append(t.battle_id)
	if f.struck.size()>h.tally.area:
		h.tally.area=f.struck.size()
		h.tally.name=source

static func costs(g,h,data):
	var out=[]
	for level in data.get("level_slots",{}):
		out.append("L%s ×%d"%[level,data.level_slots[level]])
	for k in data.get("resources",{}):
		var n=(data.resources[k]-int(h.get(k,0)))*(1 if k in COSTS else -1)
		if n<=0:continue
		var label=COSTS.get(k,USED.get(k,""))
		if k=="power" and g.Kit.index(h)>=0:
			label=g.Kit.POWER[g.Kit.index(h)]
			if g.Kit.index(h)==8:label="Focus"
			if not label:label="class points"
		out.append("%s ×%d"%[label,n])
	if data.get("potions",0)>0:out.append("potions ×%d"%data.potions)
	return ", ".join(out)

static func build(g,title,items=[],receipt="",special=false):
	var report={"title":title,"rounds":g.round_no,"xp":0,"rows":[],"uses":[],"wounds":[],"treasure":[],"unique":items.filter(func(n):return preload("res://overworld/relics.gd").unique(n)),"save":special or g.round_no>=3,"partial":false}
	var gold=0.0
	for h in g.units:
		if not h.hero or h.get("carried",false):continue
		var data=h.get("tally",{})
		if not data:report.partial=true
		var row={"hero":h.name,"spell":data.get("name","")}
		for k in ["damage","kills","healing","taken","best","area","rescues"]:row[k]=int(data.get(k,0))
		report.rows.append(row)
		if row.rescues or row.area>=3 or data.get("down",0):report.save=true
		var names=costs(g,h,data)
		if names:report.uses.append(h.name+"   /   "+names)
		for condition in g.watch.injuries(h):
			report.wounds.append(h.name+"   /   "+condition[1]+"   •   "+condition[2])
			report.save=true
		if g.adventure_battle and not h.has("guest_key"):
			var rec=g.guild_find(h.id)
			report.xp+=maxi(int(data.get("xp",0)),int(rec.get("xp",0))-int(data.get("xp_before",rec.get("xp",0))))
			gold=g.party_gold-float(data.get("gold",g.party_gold))
	if gold>0:report.treasure.append(("%d GP"%roundi(gold)) if is_equal_approx(gold,float(roundi(gold))) else "%.2f GP"%gold)
	if items:report.treasure.append(g.Carry.list_items(items))
	if report.unique:report.save=true
	if receipt:report.receipt=receipt
	return report

static func remember(g,r):
	if not g.campaign.has("battle_reports"):g.campaign.battle_reports=[]
	g.campaign.battle_reports.push_front(r.duplicate(true))

static func best(r,k):
	var score=0
	var names=[]
	for row in r.rows:
		if row[k]<=0 or row[k]<score:continue
		if row[k]>score:names.clear()
		names.append(row.hero+(" · "+row.spell if k=="area" else ""))
		score=row[k]
	return (", ".join(names)+"   ·   "+str(score)) if score else "—"

static func show(g,page,r):
	preload("res://overworld/relics.gd").celebrate(g,page,r.get("unique",[]))
	var box=g.book_frame(page,Color("#182930"))
	box.name="BattleReport"
	var top=HBoxContainer.new()
	box.add_child(top)
	g.label(top,r.title,21,GOLD).size_flags_stretch_ratio=2.0
	var stats=g.label(top,"%d round%s   •   %d XP"%[r.rounds,"s" if r.rounds!=1 else "",r.xp],17,MINT)
	stats.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	var grid=GridContainer.new()
	grid.columns=5
	grid.add_theme_constant_override("h_separation",12)
	box.add_child(grid)
	for col in ["HERO","DAMAGE","KILLS","HEALING","TAKEN"]:cell(g,grid,col,GOLD,col=="HERO",14)
	for row in r.rows:
		cell(g,grid,row.hero,Color("#eee6cc"),true,16)
		for k in ["damage","kills","healing","taken"]:
			cell(g,grid,str(row[k]),MINT if k=="healing" else Color("#f4b4a0") if k=="taken" else Color("#eee6cc"),false,16)
	box.add_child(HSeparator.new())
	for pair in [["Most damage","damage"],["Largest single hit","best"],["Most foes damaged by one spell","area"],["Lives saved","rescues"]]:
		var line=HBoxContainer.new()
		box.add_child(line)
		g.label(line,pair[0],15,GOLD)
		g.label(line,best(r,pair[1]),15,MINT).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	g.label(box,"RESOURCES SPENT",13,GOLD)
	g.label(box,"\n".join(r.uses) if r.uses else "No limited resources used.",15)
	g.label(box,"TREASURE   /   "+("   •   ".join(r.treasure) if r.treasure else "None"),15,GOLD)
	if r.get("receipt",""):g.label(box,r.receipt,14)
	g.label(box,"LINGERING INJURIES   /   "+("\n".join(r.wounds) if r.wounds else "None"),15,Color("#ffb392") if r.wounds else MINT)
	if r.get("partial",false):g.label(box,"This fight started in an older build. Some figures are unavailable.",14)
	box.tooltip_text="Damage counts actual HP lost. A life saved means bringing an ally up from 0 HP during the fight. Spell targets count once per cast."
	return box

static func cell(g,grid,title,tint,first,pt):
	var l=g.label(grid,title,pt,tint)
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	l.size_flags_stretch_ratio=2.3 if first else 1.0
	l.custom_minimum_size.x=116 if first else 66
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT if first else HORIZONTAL_ALIGNMENT_RIGHT

static func journal(g,tabs):
	var panel=VBoxContainer.new()
	panel.name="Battles"
	tabs.add_child(panel)
	var page=g.adventure_scroll(panel)
	var reports=g.campaign.get("battle_reports",[])
	if not reports:g.label(page,"Memorable victories appear here. You can also save any victory from its results screen.",16)
	for r in reports:
		var b=g.button(page,"%s     /     %d rounds     •     %d XP"%[r.title,r.rounds,r.xp],func():pass)
		var detail=VBoxContainer.new()
		detail.hide()
		page.add_child(detail)
		b.pressed.connect(func():
			if not detail.get_child_count():show(g,detail,r)
			detail.visible=not detail.visible)


static func pending_story_items(g):
	var e=g.encounter_rules().get("effect",{})
	if e.get("reward","")!="" and g.flag("reward/"+e.reward):return []
	return e.get("items",[]).duplicate()

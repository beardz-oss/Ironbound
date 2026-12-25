extends RefCounted
# Derived from actual quest conditions. This layer never awards XP, items or flags.
static func snapshot(g):
	var xp={};var names={};var items={}
	for h in g.guild:
		var id=str(int(h.get("id",-1)));xp[id]=int(h.get("xp",0));names[id]=h.get("name","Hero")
		for item in h.get("pack",[])+h.get("equipment",{}).values():
			if item!="":items[item]=items.get(item,0)+1
	for item in g.shared_storage:items[item]=items.get(item,0)+1
	for pile in g.campaign.get("dropped",{}).values():
		for item in pile:items[item]=items.get(item,0)+1
	return {"xp":xp,"names":names,"gold":g.party_gold,"items":items}
static func rewards(before,after):
	var lines=[]
	for id in after.xp:
		var gain=int(after.xp[id])-int(before.get("xp",{}).get(id,after.xp[id]))
		if gain>0:lines.append("%s  +%d XP"%[after.names[id],gain])
	var gold=after.gold-before.get("gold",after.gold)
	if gold>.001:lines.append("+%s GP"%str(snappedf(gold,.01)))
	for item in after.items:
		var count=int(after.items[item])-int(before.get("items",{}).get(item,0))
		if count>0:lines.append(item+(" ×%d"%count if count>1 else ""))
	return lines
static func raw(g):return g.Ledger.tasks(g)
static func sync(g):
	if g.campaign.is_empty() or not g.campaign.has("module"):return
	var rows=raw(g);var now=snapshot(g)
	if not g.campaign.has("quest_log"):
		var seen={}
		for q in rows:seen[q.id]=bool(q.done)
		g.campaign.quest_log={"seen":seen,"completed":{},"pending":[],"snapshot":now}
		return
	var log=g.campaign.quest_log;var newly=[]
	for q in rows:
		if q.done and not log.seen.get(q.id,false) and not log.completed.has(q.id):newly.append(q.duplicate(true))
		log.seen[q.id]=bool(q.done)
	if not newly.is_empty():
		var earned=rewards(log.snapshot,now)
		var batch={"quests":newly,"rewards":earned,"announced":false}
		log.pending.append(batch)
		for q in newly:
			q.rewards=earned.duplicate();q.shared_rewards=newly.size()>1
			log.completed[q.id]=q
			g.campaign.journal.append(("Objective resolved: " if q.get("outcome","")=="resolved" else "Quest complete: ")+q.title+". "+q.detail+("\n"+" • ".join(earned) if earned else ""))
	log.snapshot=now
static func rows(g):
	var result=raw(g)
	for q in g.campaign.get("quest_log",{}).get("completed",{}).values():
		var i=result.find_custom(func(row):return row.id==q.id)
		if i<0:result.append(q.duplicate(true))
		else:
			result[i].rewards=q.get("rewards",[])
			result[i].shared_rewards=q.get("shared_rewards",false)
	return result
static func chain(g,q):
	var spec=g.active_module().get("quests",{}).get(q.id,{})
	if spec.has("chain"):return spec.chain
	if g.Delve.active(g):return "The Endless Delve"
	if g.campaign.module=="stormking":return "Nightstone" if q.id.begins_with("nightstone") else (q.title if q.id.begins_with("north_") else "The broken ordning")
	if g.campaign.module=="strahd":
		if q.id in ["house","remains"]:return "Death House"
		if q.id in ["ireena","pallbearer","burial","sanctuary","offer_ismark"]:return "Ireena's journey"
		if q.id in ["find_gertruda","mary_news"]:return "Mary and Gertruda"
	return g.module_title() if g.campaign.module in ["brew","welton"] else q.title
static func location(g,q):
	var place=q.place;var m=g.active_module()
	var root=m.get("parent",{}).get(place,place)
	return g.Ledger.location_name(g,root)
static func mount(g):
	if not g.in_exploration or g.adventure_battle:return
	var active=rows(g).filter(func(q):return not q.done)
	var section=VBoxContainer.new();section.name="QuestTracker";g.root.add_child(section)
	var collapsed=g.campaign.get("quest_ui_collapsed",false)
	var toggle=g.button(section,("▸" if collapsed else "▾")+" Objectives  •  %d"%active.size(),func():pass)
	toggle.name="ToggleObjectives";toggle.alignment=HORIZONTAL_ALIGNMENT_LEFT;toggle.add_theme_font_size_override("font_size",15)
	var scroll=ScrollContainer.new();scroll.name="ObjectiveList";scroll.custom_minimum_size.y=mini(100,maxi(32,active.size()*31));scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;scroll.visible=not collapsed;section.add_child(scroll)
	var box=VBoxContainer.new();box.size_flags_horizontal=Control.SIZE_EXPAND_FILL;scroll.add_child(box)
	if active.is_empty():g.label(box,"No active objectives. Your journal keeps the stories you have resolved.",14)
	var pinned=g.campaign.get("quest_pinned","")
	active.sort_custom(func(a,b):return a.id==pinned if a.id==pinned or b.id==pinned else a.title.naturalnocasecmp_to(b.title)<0)
	for q in active:
		var row=g.button(box,("◆ " if q.id==pinned else "• ")+q.title+"  —  "+location(g,q),g.Ledger.open.bind(g,q.id))
		row.alignment=HORIZONTAL_ALIGNMENT_LEFT;row.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;row.add_theme_font_size_override("font_size",14);row.tooltip_text=q.detail
	toggle.pressed.connect(func():
		scroll.visible=not scroll.visible;g.campaign.quest_ui_collapsed=not scroll.visible
		toggle.text=("▾" if scroll.visible else "▸")+" Objectives  •  %d"%active.size();g.save_guild())
	present.call_deferred(g)
static func present(g):
	if not is_instance_valid(g) or not g.in_exploration or g.adventure_battle or g.campaign.is_empty():return
	if g.get_node_or_null("QuestAchievement") or g.get_node_or_null("AdventureJournal") or g.DM.locked(g):return
	for key in ["north_cinema","north_roll","north_entry","room_arrival"]:
		if g.campaign.has(key):return
	var pending=g.campaign.get("quest_log",{}).get("pending",[])
	if pending.is_empty():return
	g.Shelter.Refuges.stop_map(g)
	var batch=pending[0];var d=AcceptDialog.new();d.name="QuestAchievement";d.title="Objective resolved" if batch.quests.all(func(q):return q.get("outcome","")=="resolved") else "QUEST COMPLETE";d.ok_button_text="Continue the adventure";d.exclusive=true;g.add_child(d)
	var page=g.adventure_scroll(d);page.custom_minimum_size=Vector2(530,250)
	g.label(page,d.title,27,Color("f0cc87"))
	for q in batch.quests:
		g.label(page,q.title,21);g.label(page,q.detail,17)
	if batch.rewards:
		page.add_child(HSeparator.new());g.label(page,"REWARDS RECEIVED",16,Color("a8dabc"))
		for reward in batch.rewards:g.label(page,reward,17)
	var dismiss=func():
		pending.pop_front();d.queue_free();g.save_guild();present.call_deferred(g)
	d.confirmed.connect(dismiss);d.canceled.connect(dismiss)
	if not batch.announced:
		batch.announced=true
		if d.title=="QUEST COMPLETE":g.sound.cue("quest_complete")
		g.save_guild()
	g.popup_safe(d,Vector2i(620,460))

static func refresh(g):
	if not g.in_exploration or g.adventure_battle:return
	var old=g.root.get_node_or_null("QuestTracker")
	if not old:return
	var index=old.get_index();g.root.remove_child(old);old.queue_free()
	mount(g);g.root.move_child(g.root.get_node("QuestTracker"),index)

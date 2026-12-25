extends RefCounted
const Tracker=preload("res://quest_tracker.gd")
static func selected_rows(g,all,prefs):
	var list=all.filter(func(q):
		var status=int(prefs.get("status",0))
		if status==0 and q.done:return false
		if status==1 and (not q.done or q.get("outcome","")=="resolved"):return false
		if status==3 and q.get("outcome","")!="resolved":return false
		if prefs.get("place","All locations")!="All locations" and Tracker.location(g,q)!=prefs.place:return false
		if prefs.get("chain","All quest chains")!="All quest chains" and Tracker.chain(g,q)!=prefs.chain:return false
		var hay=(q.title+" "+q.detail+" "+Tracker.location(g,q)+" "+Tracker.chain(g,q)).to_lower()
		var query=str(prefs.get("search","")).strip_edges().to_lower()
		return query.is_empty() or query in hay)
	var mode=int(prefs.get("sort",1))
	list.sort_custom(func(a,b):
		var ka=Tracker.location(g,a) if mode==0 else (Tracker.chain(g,a) if mode==1 else (str(int(a.done)) if mode==3 else ""))
		var kb=Tracker.location(g,b) if mode==0 else (Tracker.chain(g,b) if mode==1 else (str(int(b.done)) if mode==3 else ""))
		return a.title.naturalnocasecmp_to(b.title)<0 if ka==kb else ka.naturalnocasecmp_to(kb)<0)
	return list
static func open(g,focus=""):
	var old=g.get_node_or_null("AdventureJournal")
	if old:old.queue_free();g.remove_child(old)
	var all=Tracker.rows(g)
	var prefs=g.campaign.get("journal_preferences",{"status":0,"sort":1,"place":"All locations","chain":"All quest chains","search":""}).duplicate()
	if focus!="":prefs.merge({"status":2,"place":"All locations","chain":"All quest chains","search":""},true)
	g.campaign.journal_preferences=prefs
	var d=AcceptDialog.new();d.name="AdventureJournal";d.title="Adventure journal";d.ok_button_text="Close journal";d.exclusive=true;g.add_child(d)
	var tabs=TabContainer.new();tabs.custom_minimum_size=Vector2(660,430);d.add_child(tabs)
	var panel=VBoxContainer.new();panel.name="Quests";tabs.add_child(panel)
	var filters=HBoxContainer.new();panel.add_child(filters)
	var status=OptionButton.new();status.name="QuestStatus";filters.add_child(status)
	for value in ["Active","Completed","All objectives","Resolved"]:status.add_item(value)
	status.select(int(prefs.status))
	var order=OptionButton.new();order.name="QuestSort";filters.add_child(order)
	for value in ["Sort: location","Sort: quest chain","Sort: title","Sort: status"]:order.add_item(value)
	order.select(int(prefs.sort))
	var search=LineEdit.new();search.name="QuestSearch";search.placeholder_text="Search quests, people, places…";search.text=prefs.search;search.size_flags_horizontal=Control.SIZE_EXPAND_FILL;filters.add_child(search)
	var facets=HBoxContainer.new();panel.add_child(facets)
	var places=["All locations"];var chains=["All quest chains"]
	for q in all:
		var place=Tracker.location(g,q);var chain=Tracker.chain(g,q)
		if place not in places:places.append(place)
		if chain not in chains:chains.append(chain)
	var sorted_places=places.slice(1);sorted_places.sort();places=[places[0]]+sorted_places
	var sorted_chains=chains.slice(1);sorted_chains.sort();chains=[chains[0]]+sorted_chains
	var place_choice=OptionButton.new();place_choice.name="QuestLocation";place_choice.fit_to_longest_item=false;place_choice.custom_minimum_size.x=180;place_choice.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;place_choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL;facets.add_child(place_choice)
	for place in places:place_choice.add_item(place)
	place_choice.select(maxi(0,places.find(prefs.place)))
	var chain_choice=OptionButton.new();chain_choice.name="QuestChain";chain_choice.fit_to_longest_item=false;chain_choice.custom_minimum_size.x=180;chain_choice.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;chain_choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL;facets.add_child(chain_choice)
	for chain in chains:chain_choice.add_item(chain)
	chain_choice.select(maxi(0,chains.find(prefs.chain)))
	var page=g.adventure_scroll(panel)
	var render=func():
		for child in page.get_children():page.remove_child(child);child.queue_free()
		var filtered=selected_rows(g,all,prefs);var last_group=""
		if filtered.is_empty():g.label(page,"No objectives match these filters.",17)
		for q in filtered:
			var group=Tracker.location(g,q) if int(prefs.sort)==0 else (Tracker.chain(g,q) if int(prefs.sort)==1 else "")
			if group!="" and group!=last_group:g.Ledger.heading(g,page,group);last_group=group
			var card=g.book_frame(page,Color("213337"));var line=HBoxContainer.new();card.add_child(line)
			var resolved=q.get("outcome","")=="resolved"
			var title=g.button(line,("— " if resolved else ("✓ " if q.done else "○ "))+q.title,func():pass)
			title.size_flags_horizontal=Control.SIZE_EXPAND_FILL;title.alignment=HORIZONTAL_ALIGNMENT_LEFT;title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			if not q.done:
				var pin=g.button(line,"Tracked" if g.campaign.get("quest_pinned","")==q.id else "Track",func():pass)
				pin.add_to_group("journal_pin_buttons")
				pin.pressed.connect(func():
					g.campaign.quest_pinned=q.id
					for b in g.get_tree().get_nodes_in_group("journal_pin_buttons"):b.text="Track"
					pin.text="Tracked";g.save_guild();Tracker.refresh(g))
			var detail=VBoxContainer.new();card.add_child(detail);detail.visible=q.id==focus or prefs.search!=""
			g.label(detail,Tracker.location(g,q)+"  •  "+Tracker.chain(g,q),14,Color("a5d5c0"))
			g.label(detail,q.detail,17)
			if q.get("rewards",[]):
				g.label(detail,"Shared rewards from this resolution" if q.get("shared_rewards",false) else "Rewards received",15,Color("ebca87"))
				for reward in q.rewards:g.label(detail,reward,15)
			title.pressed.connect(func():detail.visible=not detail.visible)
			if q.id==focus:page.get_parent().ensure_control_visible.call_deferred(title)
	render.call()
	status.item_selected.connect(func(i):prefs.status=i;render.call())
	order.item_selected.connect(func(i):prefs.sort=i;render.call())
	place_choice.item_selected.connect(func(i):prefs.place=places[i];render.call())
	chain_choice.item_selected.connect(func(i):prefs.chain=chains[i];render.call())
	search.text_changed.connect(func(value):prefs.search=value;render.call())
	var locations=VBoxContainer.new();locations.name="Places & discoveries";tabs.add_child(locations)
	var visited=g.campaign.get("visited",[]).duplicate();visited.sort_custom(func(a,b):return g.Ledger.location_name(g,a).naturalnocasecmp_to(g.Ledger.location_name(g,b))<0)
	var picker=OptionButton.new();picker.name="JournalPlaces";locations.add_child(picker)
	for key in visited:picker.add_item(g.Ledger.location_name(g,key))
	var notes=g.adventure_scroll(locations)
	var show_place=func(i):
		for child in notes.get_children():notes.remove_child(child);child.queue_free()
		if i>=0 and i<visited.size():g.Ledger.show_place(g,notes,visited[i])
	picker.item_selected.connect(show_place)
	if not visited.is_empty():picker.select(maxi(0,visited.find(g.campaign.location)));show_place.call(picker.selected)
	else:g.label(notes,"Your discoveries will be recorded here.",17)
	g.Reports.journal(g,tabs)
	var close=func():g.save_guild();d.queue_free();Tracker.present.call_deferred(g)
	d.confirmed.connect(close);d.canceled.connect(close)
	g.popup_safe(d,Vector2i(940,650))
	g.Magic.Table.fit.call_deferred(d,Vector2i(940,650).min(Vector2i(g.get_viewport_rect().size*.9)))

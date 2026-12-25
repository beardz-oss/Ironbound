extends RefCounted

static func objective(g) -> String:
	if g.campaign.module == "brew":
		if g.campaign.location=="report": return "Choose what goes on the record"
		if g.campaign.location in ["ledge","chute","shaft"]: return "Bring Nell back alive"
		for pair in [["accepted","Meet Glowkindle at the brewery"],["cellar_clear","Secure the cellar"],["mosaic_safe","Find a crossing through the mosaic"],["lab_clear","Trace the infestation into the laboratory"],["store_clear","Clear the storeroom"],["well_resolved","Deal with the well beyond the mosaic"]]:
			if not g.flag(pair[0]): return pair[1]
		return "Return to Glowkindle for payment"
	match g.campaign.location:
		"bell","ford","lamb","flood": return "Follow the missing lamb"
		"circle": return "Set the terms of the truce"
		"bluff","exposed": return "Settle the account"
		"west_road": return "Decide whether to intervene"
		"den","approach","backdoor","alarm","parley": return "Make contact or challenge the pack"
		"betrayal": return "Survive Flame’s challenge"
		"settlement","vote": return "Secure council support"
		"ending_force","ending_relocation","ending_treaty","relocated": return "Report the outcome"
	if g.flag("flame_clear") or g.flag("pack_clear"): return "Resolve the fate of the pack"
	if g.campaign.location in ["woods","clue","owlbear_fight","owlbear_after"]: return "Follow the trail to the den"
	return "Investigate the attacks and visit the farm"


# Module files group choices by label, icon and image position.
const Story=preload("res://storyteller.gd")
static func render(g):
	g.adventure_battle=false
	g.in_exploration=true
	g.reset_ui()
	var key:String=g.campaign.location
	var place:String=g.active_module().parent.get(key,key if g.active_module().points.has(key) else "council")
	var maps=g.active_module().map
	var asset:String=maps.backdrops.get(place,maps.fallback)
	var node:Dictionary=g.current_node()
	var top:=HBoxContainer.new()
	g.root.add_child(top)
	g.label(top,node.name,23,Color("#ffdf9a"))
	g.label(top,objective(g),16)
	if g.Records.town(g):g.button(top,"Party Management",g.Records.manage.bind(g))
	if not preload("res://crawler.gd").active(g):g.button(top,"Scene notes",interact.bind(g,["Field notes","info",0,0,[]]))
	g.Catalogue.menu(g,top)
	var points:Array=g.active_module().points.get(key,[[node.name,"npc",50,48,range(node.choices.size())]])
	var atlas
	var side
	if preload("res://crawler.gd").active(g):
		preload("res://crawler.gd").mount(g)
		g.expedition_footer()
		if not g.show_data_exploration_map_only and key=="mosaic" and g.campaign.get("mosaic_step",0)>0 and not g.flag("mosaic_safe"):interact(g,points[0])
		return
	if key in maps.interiors:
		atlas=preload("res://town_map.gd").mount(g,load("res://art/"+asset))
		g.Shelter.pin(g,atlas)
	else:
		g.campaign.last_interior=""
		atlas=preload("res://atlas.gd").new()
		atlas.setup(asset,place,g.campaign.visited)
		g.root.add_child(atlas)
		g.Shelter.pin(g,atlas)
	for p in points:
		if available(g,p).size() or g.SpellsInScene.has_route(g,p[0]) or (Story.TALKS.has(key) and p[0]=="Glowkindle"):
			if side:g.adventure_choice(side,p[0],interact.bind(g,p))
			else:atlas.pin(p,interact.bind(g,p))
	if g.active_module().sites.has(key):
		var xy:Array=g.active_module().finds[key]
		var p:Array=[g.active_module().sites[key][0],"item",xy[0],xy[1],[]]
		if g.campaign.get("surveys",{}).get(key,{}).get("done",false):p[1]="done"
		if side:g.adventure_choice(side,p[0]+(" ✓" if p[1]=="done" else ""),inspect.bind(g,key))
		else:atlas.pin(p,inspect.bind(g,key))
	g.expedition_footer()
	if g.show_data_exploration_map_only:return
	if not g.active_module().points.has(key): interact(g,points[0])
	elif key=="brewery" and g.exploration_message.begins_with("Glowkindle •"): interact(g,points[0])
	elif key=="mosaic" and g.campaign.get("mosaic_step",0)>0 and not g.flag("mosaic_safe"): interact(g,points[0])
	elif g.exploration_message!="":
		var msg:String=g.exploration_message
		g.exploration_message=""
		g.label(sheet(g,"Field report"),msg,19)

static func available(g,p:Array)->Array:
	var out:=[]
	for i in p[4]:
		var c:Dictionary=g.current_node().choices[i]
		if g.choice_available(c):out.append(c)
	return out

static func inspect(g,key:String):
	var s:Array=g.active_module().sites[key]
	if not g.campaign.has("surveys"):g.campaign.surveys={}
	if not g.campaign.surveys.get(key,{}).get("done",false) and g.party_conscious():
		g.campaign.surveys[key]={"done":true}
		if s.size()>2:g.set_flag(s[2])
		g.note(s[0]+" • "+s[1])
		g.exploration_message=""
		g.sound.cue("discover")
		g.checkpoint()
	var p=sheet(g,s[0])
	g.SceneScroll.mount(g,p,g.current_node().name,s[1])
	g.DM.clue(g,p,key)

static func sheet(g,title:String,closable:=true):
	g.resume_view={}
	g.sound.scene(g.campaign,title)
	var old=g.get_node_or_null("Interaction")
	if old:
		g.remove_child(old)
		old.queue_free()
	g.root.process_mode=Node.PROCESS_MODE_DISABLED
	var dim:=ColorRect.new()
	dim.name="Interaction"
	dim.color=Color("#bb080f17")
	g.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame:=PanelContainer.new()
	frame.add_theme_stylebox_override("panel",g.Folio.frame(Color("#18292c"),16,14))
	dim.add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	var half=g.get_viewport_rect().size*.5-Vector2(16,16)
	frame.offset_left=-minf(380,half.x)
	frame.offset_right=-frame.offset_left
	frame.offset_top=-minf(307,half.y)
	frame.offset_bottom=-frame.offset_top
	var stack:=VBoxContainer.new()
	frame.add_child(stack)
	var line:=HBoxContainer.new()
	stack.add_child(line)
	g.label(line,title,25,Color("#ebcb8e"))
	if closable:g.button(line,"Back to map",close.bind(g))
	stack.add_child(HSeparator.new())
	return g.adventure_scroll(stack)

# The room disappears when the conversation mounts. Record only the place,
# never a control or a callback, so a saved conversation can return there too.
static func person(g,parent,speaker,action,caption=""):
	var b=g.adventure_choice(parent,caption if caption!="" else "Speak with "+speaker,action)
	b.set_meta("conversation_speaker",speaker)
	return b

static func conversation_place(g):
	var view=g.resume_view
	if view.get("location")!=g.campaign.location or view.get("type","") not in ["room","star","town_room","people"]:return {}
	var panel=g.get_node_or_null("Interaction")
	if not panel:return {}
	# Two topics for one speaker still count as a single person.
	var people={}
	for b in panel.find_children("*","Button",true,false):
		if b.has_meta("conversation_speaker") and not b.disabled and b.is_visible_in_tree():
			people[b.get_meta("conversation_speaker")]=true
			if people.size()>=2:return view.duplicate(true)
	return {}

static func reopen_place(g,view):
	if g.DM.locked(g) or not g.in_exploration or view.get("location")!=g.campaign.get("location"):return
	var key=view.get("key","")
	match view.get("type",""):
		"room":
			if g.Routes.active(g) or key=="E1":return
			for room in g.current_node().get("rooms",[]):
				if room[0]==key:
					g.Raven.room(g,room)
					return
		"town_room":
			if g.campaign.location=="krezk" and g.Routes.active(g) and g.Routes.current(g)==key:
				preload("res://town_map.gd").inspect_krezk(g)
		"people":
			if g.campaign.module=="strahd" and not g.Routes.active(g):g.Raven.events(g)
		"star":
			var board=g.root.find_child("Crawler",true,false)
			if board and board.here==key:board.interact()

static func close(g):
	if g.DM.locked(g):return
	g.root.process_mode=Node.PROCESS_MODE_INHERIT
	var dialog=g.get_node_or_null("Interaction")
	if dialog:
		g.remove_child(dialog)
		dialog.queue_free()
	g.exploration_message=""
	g.show_data_exploration_map_only=true
	g.show_data_exploration()
	g.show_data_exploration_map_only=false

static func interact(g,p:Array,continuing=false):
	if preload("res://dialogue_catalog.gd").point_is_npc(g,p):
		preload("res://conversation.gd").start(g,{"kind":"point","key":p[0] if g.active_module().points.has(g.campaign.location) else g.campaign.location,"point":p})
		return
	var key:String=g.campaign.location
	var card=sheet(g,p[0])
	g.remember_view("point",p[0])
	if not continuing and (key in ["parley","betrayal","circle"] or (key=="west_road" and p[0]=="Shepherds")):
		var banner:=TextureRect.new()
		var cut:=AtlasTexture.new()
		cut.atlas=load("res://art/a147.jpeg")
		cut.region=Rect2(0,250,2480,1080)
		banner.texture=cut
		banner.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		banner.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		banner.custom_minimum_size.y=135
		card.add_child(banner)
	if key=="woods" and g.flag("tracked"):
		g.label(card,"You know the trail. Stealth +3" if g.flag("trail") else "You lost the trail. Stealth −2",16)
	if key=="cellar" and p[0]=="Barrel stacks":
		g.label(card,"The little eyes are easy to follow now. You can see where the next movement will come from." if g.flag("rats_spotted") else "From here you cannot tell how many shapes are moving. If you press on, they may hear you first.",16)
	if key=="brewery" and p[0]=="Glowkindle" and g.flag("accepted"):
		g.label(card,"25 GP per survivor   •   Return after securing the cellar, well, laboratory and store.",16)
	if g.exploration_message!="":
		g.label(card,g.exploration_message,16,Color("#aadfc2"))
		g.exploration_message=""
	if continuing:
		g.label(card,{"brewery":"Glowkindle looks toward the cellar hatch. “So, do we have a deal?”" if not g.flag("accepted") else "“Well? What else do you need?”","corel":"Corel rolls up the map. “Where do you want me?”","featherock":"Willen looks up. “You do believe me, don’t you?”","parley":"Bolt waits, one paw on the boundary. “What shall I tell my pack?”"}.get(key,""),18)
	elif p[1]!="info":g.DM.local(g,card,p)
	if p[1]=="info" or (not g.active_module().points.has(key) and not g.DM.V.LOCAL.has(key)):
		g.SceneScroll.mount(g,card,g.current_node().name,g.current_node().description)
	if p[1]=="info":
		g.label(card,preload("res://standing.gd").describe(g),16)
		if Story.LINES.has(key):g.label(card,Story.LINES[key],18)
		return
	if key=="mosaic" and p[0]=="Four panels" and not g.flag("mosaic_safe"):
		var step:=int(g.campaign.get("mosaic_step",0))
		g.label(card,["I carry wings, yet leave no print.","Roots hold me fast beneath your feet.","I cut a path through stone and run.","I feed on wood and fear the rain."][mini(step,3)],17,Color("#ffe4aa"))
		var art:=TextureRect.new()
		art.texture=load("res://art/a359.jpeg")
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.custom_minimum_size.y=190
		card.add_child(art)
		g.label(card,"Panel %d of 4   •   Read from left to right"%(step+1),16)
	if (p[0]=="Glowkindle" or not g.active_module().points.has(key)) and Story.render(g,card,p):return
	var choices=card
	if key=="mosaic" and p[0]=="Four panels":
		choices=GridContainer.new()
		choices.columns=2
		card.add_child(choices)
	if not g.party_conscious():
		g.label(card,"The party is incapacitated.",18)
		return
	if p[0]=="Cellar hatch" and not g.flag("cellar_clear"):
		g.SpellsInScene.offer(g,card,"Barrel stacks",interact.bind(g,p))
	if p[0]=="Laboratory" and not g.flag("lab_clear"):
		if not g.flag("valve") and not g.flag("drained"):
			g.adventure_choice(card,"Reach through the door and close the copper valve",inspect.bind(g,"lab"))
		g.SpellsInScene.offer(g,card,"Blue pipe",interact.bind(g,p))
		if g.flag("rescued") or g.flag("pipe_seen"):
			var valve=g.active_module().locations.lab.choices[0]
			if g.choice_available(valve):g.adventure_choice(card,"Follow the pipe before entering the lab",g.go_room.bind("drain"))
	g.SpellsInScene.offer(g,card,g.SpellsInScene.key_for(g,p),interact.bind(g,p))
	var crawler=g.root.find_child("Crawler",true,false)
	for c in available(g,p):
		if crawler and crawler.plain(c):continue
		var txt:=str(c.text).replace(" (adaptation)","").split(" • ")[0]
		if key=="settlement":txt="Make the opening case"
		if c.get("action")=="meet":txt="“We’ll take the job. Show us the hatch.”"
		if c.get("to")=="chute" and g.flag("chute_open"):txt="Climb through the unlocked chute"
		if c.get("to")=="drain" and g.flag("pipe_seen"):txt="Follow the glow to the shutoff wheel"
		if c.has("check"):txt+="   •   %s DC %d"%[c.check.skill,c.check.dc]

		var b=g.adventure_choice(choices,txt,choose.bind(g,c))
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL


static func choose(g,c):
	if g.DM.Talk.departure(g,c):return
	if c.get("action")=="brew_check":
		var list=sheet(g,c.skill+"   •   DC "+str(c.dc))
		g.SpellsInScene.aid(g,list,c.skill,choose.bind(g,c))
		for h in g.adventure_members():
			var b=g.button(list,"%s   %+d"%[h.name,g.skill_modifier(h,c.skill)],g.perform_module_check.bind(null,int(h.id),c.key,c.skill,int(c.dc)))
			b.disabled=h.hp<=0 or h.get("dead",false)
		return
	if c.has("encounter") and g.campaign.module=="brew":
		g.checkpoint()
		g.DM.erupt(g,c.encounter)
		return
	g.data_choice(c)

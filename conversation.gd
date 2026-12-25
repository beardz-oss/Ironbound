extends Control
const Catalog=preload("res://dialogue_catalog.gd")
const Board=preload("res://dialogue_blackboard.gd")
var g
var resource
var session={}
var history
var replies
var title
var portrait
var scenery
var buttons=[]
var page=0
var changing=false
const Story=preload("res://story_threads.gd")
var remembering=false
var memories_button

static func start(game,source,active_speaker={}):
	if not Story.source_open(game,source):return
	if game.DM.locked(game) or not game.party_conscious():return
	var res=Catalog.build(game,source)
	if res==null or not res.validate().is_empty():return
	Board.get_board(game)
	var n=Board.npc(game,res.npc_id)
	if n.state=="HOSTILE" and res.combat_encounter!="":
		game.campaign.erase("dialogue_session")
		if not game.flag(res.combat_encounter+"_clear"):
			game.DM.erupt(game,res.combat_encounter,res.display_name+" refuses all words and attacks.")
		else:
			var p=game.Scenes.sheet(game,res.display_name)
			game.label(p,"There is no answer. That confrontation is over.",18)
		return
	var data={"source":source,"location":game.campaign.location,"speaker":-1,"state":"","counted":false,"history":[]}
	var place=game.Scenes.conversation_place(game)
	if place:data.return_view=place
	game.campaign.dialogue_session=data
	var ui=mount(game,res,data)
	ui.start_party(active_speaker)


static func resume(game):
	if not game.campaign.has("dialogue_session"):return false
	var s=game.campaign.dialogue_session
	if not Story.source_open(game,s.source):
		game.campaign.erase("dialogue_session")
		return false
	if s.location!=game.campaign.location:
		game.campaign.erase("dialogue_session")
		return false
	var res=Catalog.build(game,s.source)
	if res==null:
		game.campaign.erase("dialogue_session")
		return false
	if s.state.begins_with("choice_result_") and s.has("pending_choice"):
		s.state="choice_result_"+str(int(s.pending_choice))
	if res.state(s.state).is_empty() and s.speaker!=-1:s.state="hub"
	if res.npc_id=="strahd:festival" and s.get("speaker",-1)!=-1 and not s.get("festival_scene",false):
		# Old saves have only a line of dialogue with no stage directions.
		if res.state(s.state).is_empty():s.state="completed" if game.flag("festival") else "opening"
		s.history=[]
		var path=["opening"]
		if s.state in ["completed","shield","shelter","kitchen"]:path=[s.state]
		elif s.state=="witness":path.append("witness")
		elif s.state!="opening":
			path.append("guard")
			if s.state in ["wachter","children","look"]:path.append("look")
			if s.state in ["wachter","children","confront"]:path.append(s.state)
		for key in path:
			var line=res.state(key)
			s.history.append({"speaker":line.speaker,"text":line.npc_text})
		s.festival_scene=true
	var ui=mount(game,res,s)
	if s.get("speaker",-1)==-1 or s.state=="":
		ui.start_party()
	else:
		if ui.speaker().is_empty():
			ui.leave()
			return true
		ui.render()
	return true

static func mount(game,res,s):
	var old=game.get_node_or_null("Interaction")
	if old:
		game.remove_child(old)
		old.queue_free()
	game.root.process_mode=Node.PROCESS_MODE_DISABLED
	var ui=load("res://conversation.gd").new()
	ui.name="Interaction"
	ui.g=game
	ui.resource=res
	game.sound.scene(game.campaign,res.display_name,res.npc_id)
	ui.session=s
	game.add_child(ui)
	ui.layout()
	return ui

func layout():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	var shade=ColorRect.new()
	shade.color=Color("#6604080c")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var frame=PanelContainer.new()
	add_child(frame)
	frame.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	frame.offset_top=-minf(655,g.get_viewport_rect().size.y*.87)
	frame.offset_left=12
	frame.offset_right=-12
	frame.offset_bottom=-12
	frame.add_theme_stylebox_override("panel",g.Folio.frame(Color("#18272c"),14,14))
	var body=VBoxContainer.new()
	frame.add_child(body)
	var top=HBoxContainer.new()
	body.add_child(top)
	title=g.label(top,resource.display_name,23,Color("#f4d296"))
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	memories_button=g.button(top,"Memories",memory)
	memories_button.tooltip_text="Read previous conversations with this person. This never repeats a choice."
	g.button(top,"Journal",g.show_journal)
	g.button(top,"Save & Menu",save_menu)
	g.button(top,"End conversation",leave)
	var row=HBoxContainer.new()
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation",14)
	body.add_child(row)
	scenery=g.SceneScroll.mount(g,row,"","",true)
	if g.DM.FACES.has(resource.portrait) or session.source.kind!="world" and session.source.key=="eva":
		portrait=TextureRect.new()
		if g.DM.FACES.has(resource.portrait):
			var f=g.DM.FACES[resource.portrait]
			portrait.texture=preload("res://vignette.gd").crop(g.Raven.page(f[0]),f.slice(1))
		portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		portrait.custom_minimum_size=Vector2(110,135)
		portrait.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		row.add_child(portrait)
	history=RichTextLabel.new()
	history.add_theme_stylebox_override("normal",g.Folio.leaf(17,14))
	history.add_theme_color_override("default_color",g.Folio.INK)
	history.add_theme_color_override("selection_color",Color("#b79056"))
	history.bbcode_enabled=false
	history.scroll_following=true
	history.size_flags_vertical=Control.SIZE_EXPAND_FILL
	history.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	history.add_theme_font_size_override("normal_font_size",17)
	row.add_child(history)
	body.add_child(HSeparator.new())
	var scroll=ScrollContainer.new()
	scroll.custom_minimum_size.y=minf(205,g.get_viewport_rect().size.y*.28)
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	replies=VBoxContainer.new()
	replies.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(replies)

func clear_replies():
	replies.get_parent().scroll_vertical=0
	buttons.clear()
	for child in replies.get_children():
		replies.remove_child(child)
		child.queue_free()

# PCs contribute together. Neutral lines appear once. A paid action keeps
# separate choices for each eligible caster so their slots stay under player control.
func members():
	return g.adventure_members().filter(func(h):return h.hp>0 and not h.get("dead",false))

func strongest(pool,stat=5,skill=""):
	var best={}
	var high=-1000
	for h in pool:
		var score=g.skill_modifier(h,skill) if skill!="" else int(g.Wild.stat(h,stat))
		if score>high:
			best=h
			high=score
	return best

func start_party(preferred={}):
	var group=members()
	if group.is_empty():
		handoff()
		g.show_exploration()
		return
	var first=preferred if preferred in group else strongest(group)
	begin(first.id)

func speaker():
	var group=members()
	for h in group:
		if int(h.id)==int(session.speaker):return h
	var h=strongest(group)
	if not h.is_empty():session.speaker=h.id
	return h

func opening():
	for state in resource.states:
		if not state.entry_conditions.is_empty() and Board.passes(g,resource,speaker(),state.entry_conditions):
			return state.state_id
	return "hub"

func begin(id):
	var h=g.guild_find(int(id))
	if h.is_empty() or h.hp<=0 or h.get("dead",false):return
	session.speaker=id
	if resource.npc_id=="strahd:festival":session.festival_scene=true
	if session.source.kind!="world" and session.source.key=="E4":g.campaign.flags.met_ireena=true
	var n=Board.npc(g,resource.npc_id)
	resource.times_talked_to=int(n.times_talked_to)
	if not session.counted:
		n.cast_this_visit=false
		session.state=opening()
		n.times_talked_to+=1
		session.counted=true
	else:session.state=opening()
	append_line(resource.state(session.state).get("speaker",resource.display_name),resource.state(session.state).npc_text)
	play_bark(resource.state(session.state),true)
	render()
	g.checkpoint()

func append_line(who,words):
	if words=="":return
	var line={"speaker":who,"text":words}
	session.history.append(line)
	var h=Board.npc(g,resource.npc_id).history
	h.append(line.duplicate())
	if h.size()>200:h.pop_front()
	if session.history.size()>100:session.history.pop_front()

func memory():
	if changing:return
	remembering=not remembering
	memories_button.text="Resume" if remembering else "Memories"
	history.scroll_following=not remembering
	if not remembering:
		title.text=resource.display_name
		render()
		return
	clear_replies()
	title.text=resource.display_name+"   /   Memories"
	var lines=[]
	for h in Board.npc(g,resource.npc_id).history:
		var line=h.speaker+"\n"+h.text
		if line not in lines:lines.append(line)
	history.text="\n\n".join(lines) if lines else "You have not spoken yet."
	history.scroll_to_line(0)
	buttons.append(g.button(replies,"1.  Back to conversation",memory))

func requirements(conditions,out):
	for c in conditions:
		var args=c.get("args",[])
		match c.op:
			"any","all":requirements(args,out)
			"speaker_stat_gte":
				out.stat=Board.STATS.get(str(args[0]).to_upper(),5)
				out.tag=["Strength","Dexterity","Constitution","Intelligence","Wisdom","Charisma"][out.stat]
			"speaker_class","speaker_race","speaker_alignment":out.tag=args[0]
			"nature":out.tag="Druid";out.stat=4;out.nature=args[0]
			"reaction_tier","social_check":
				if out.tag=="":out.tag="Charisma"
			"charm_spell":out.spell=args[0]
			"scene_spell":out.spell=args[1]
			"choice":
				var cdata=args[0]
				if cdata.has("check"):
					var skill=cdata.check.skill
					out.tag=skill
					if skill not in ["Persuasion","Intimidation","Deception"]:out.skill=skill
				elif cdata.get("action")=="vote":out.tag="Charisma"

func visible_responses():
	var choices=[]
	if remembering:return choices
	var s=session.source
	var n=Board.npc(g,resource.npc_id)
	var group=members()
	if group.is_empty() or not Story.source_open(g,s):return choices
	# History stores the original line so a different hero cannot repeat a question.
	for r in resource.state("hub").get("responses",[]):
		if s.kind!="world" and Story.persistent(r.response_id) and not g.flag(Story.token(s,r.response_id)) and n.history.any(func(line):return line.text==r.text):
			Story.heard_line(g,s,r.response_id)
	for r in resource.state(session.state).get("responses",[]):
		var id=r.response_id
		if not Story.allowed(g,s,id):continue
		if resource.npc_id!="strahd:festival" and Story.persistent(id) and g.flag(Story.token(s,id)):continue
		# Evaluate the entire condition tree against each PC individually.
		var candidates=group.filter(func(h):return Board.passes(g,resource,h,r.conditions))
		if candidates.is_empty():continue
		var req={"stat":5,"tag":"","skill":"","spell":""}
		requirements(r.conditions,req)
		var spell=req.spell
		var named=spell!="" or req.tag!=""
		if not named:
			candidates=[speaker()]
		elif spell=="":
			candidates=[strongest(candidates,req.stat,req.skill)]
		for h in candidates:
			var entry=r.duplicate()
			entry.actor_id=int(h.id)
			entry.named=named
			entry.original=r.text
			entry.tip=""
			if id.begins_with("choice_") and n.history.any(func(line):return line.text==r.text):
				entry.original="Proceed  •  "+r.text
			if id in ["back","continue"] and r.next_state=="hub":
				entry.original="Other questions" if id=="back" else "Continue"
			entry.text=entry.original
			if named:
				var tag=g.Trail.reason(h,req.nature) if req.has("nature") else req.tag
				if spell!="":
					var lv=g.Magic.options(g,h,spell,true)[0]
					tag="Cantrip" if lv==0 else ("Natural Recovery" if lv==-2 else "L%d slot"%lv)
					entry.tip=h.name+"   •   "+tag+"\n"+g.Magic.Table.tip(g,spell)
				elif req.skill!="":tag+=" %+d"%g.skill_modifier(h,req.skill)
				entry.text=h.name+"   ["+tag+"]   "+entry.original.trim_prefix("["+req.tag+"] ")
			choices.append(entry)
	return choices

func render():
	if session.source.kind!="world" and session.source.key=="eva" and portrait:
		var n=g.Raven.Cards.count(g)
		portrait.visible=n>0
		if n>0:portrait.texture=g.Raven.Cards.face(g,n-1)
	if session.speaker==-1:start_party();return
	clear_replies()
	scenery.update_scene(g.SceneScroll.context(g,session.source,session.state))
	history.text="\n\n".join(session.history.map(func(h):return h.speaker+"\n"+h.text))
	title.text=resource.state(session.state).get("speaker",resource.display_name)+"    •    Party"
	var rows=visible_responses()
	page=clampi(page,0,maxi(0,ceili(rows.size()/9.0)-1))
	for i in range(page*9,mini(rows.size(),(page+1)*9)):
		var r=rows[i]
		var b=g.button(replies,"%d.  %s"%[buttons.size()+1,r.text],respond.bind(r.response_id,session.state,r.actor_id))
		if r.named:b.add_theme_color_override("font_color",Color("#a5e2d3"))
		if r.tip!="":b.tooltip_text=r.tip
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		b.add_theme_font_size_override("font_size",16)
		buttons.append(b)
	if rows.size()>9:
		var nav=HBoxContainer.new()
		replies.add_child(nav)
		g.button(nav,"Previous replies",paginate.bind(-1)).disabled=page==0
		g.label(nav,"%d / %d"%[page+1,ceili(rows.size()/9.0)],14)
		g.button(nav,"More replies",paginate.bind(1)).disabled=(page+1)*9>=rows.size()
	if rows.is_empty():buttons.append(g.button(replies,"1.  Farewell.",leave))
	if session.source.kind!="world" and session.source.key=="eva" and g.flag("reading"):
		g.button(replies,"Open Prophecy   /   Review the five cards",show_spread)
	if g.campaign.module=="strahd" and not session.has("pending_choice"):
		var key=session.source.key
		var guest_key={"E4":"ireena","burial":"ireena","N2":"ismark"}.get(key,key)
		var room={"E4":"E4","burial":"E6","ismark":"E2","N2":"N2","ez":"V7","rictavio":"N2","wine":"W2","mage":"M","doru":"E5"}.get(key,"")
		if room!="" and g.Friends.active(g)!=guest_key and g.Friends.eligible(g,guest_key) and g.Friends.present(g,guest_key,room):
			var text="Discuss plans with "+g.active_module().allies[guest_key][0]
			g.button(replies,text,discuss.bind(guest_key,room))

func show_spread():
	if changing or remembering or not is_inside_tree():return
	handoff()
	g.show_exploration()
	g.Raven.reading(g)

func discuss(k,room):
	if changing or remembering or not is_inside_tree() or not g.Friends.eligible(g,k):return
	handoff()
	g.Friends.offer(g,k,room)

func paginate(delta):
	page+=delta
	render()

func respond(id,expected_state,actor=-1):
	if remembering or changing or not is_inside_tree() or session.state!=expected_state or g.campaign.get("dialogue_session",{})!=session:return
	var matches=visible_responses().filter(func(r):return r.response_id==id and (actor==-1 or r.actor_id==actor))
	if matches.is_empty():return
	var response=matches[0]
	g.Journeys.mark(g,true)
	for a in response.actions:
		if a.op=="take_item" and not Board.has_item(g,a.args[0],int(a.args[1]) if a.args.size()>1 else 1):return
	changing=true
	if response.named:session.speaker=response.actor_id
	var previous=g.Ledger.tasks(g) if id not in ["leave","continue","back"] else []
	if resource.npc_id!="strahd:festival" and Story.persistent(id):Story.heard_line(g,session.source,id)
	if id not in ["back","continue","leave","goods","beds","promise"] and not response.original.begins_with("Proceed  •  "):
		append_line(speaker().name if response.named else "Party",response.original)
	var next=response.next_state
	for a in response.actions:
		if await execute(a):
			return
		if a.op=="charm" and Board.charmed(g,resource.npc_id):next="confidant"
	if next=="EXIT":
		changing=false
		leave()
		return
	session.state=next
	page=0
	append_line(resource.state(next).get("speaker",resource.display_name),resource.state(next).npc_text)
	if session.source.kind!="world" and session.source.key=="eva" and id.begins_with("card_"):
		append_line("Journal","Card %d of 5 recorded."%g.Raven.Cards.count(g))
	elif session.source.kind!="world" and session.source.key=="eva" and id=="record":
		g.campaign.tarokka_reader="Madam Eva"
		append_line("Journal","All five leads are now in your journal and on the travel map.")
	elif id not in ["leave","continue","back"]:
		var tasks=g.Ledger.tasks(g)
		for q in tasks:
			if not q.done and q not in previous:append_line("Journal updated",q.title+"  •  "+q.detail)
	play_bark(resource.state(next),false)
	changing=false
	render()
	g.checkpoint()

func execute(a):
	var args=a.get("args",[])
	match a.op:
		"campaign_effect":
			var msg=g.Modules.apply(g,args[0])
			if msg!="":append_line("Reward",msg.strip_edges())
		"recruit":
			var msg=g.Friends.recruit(g,args[0])
			if msg!="":append_line("Company",msg)
		"set_flag":
			g.campaign.flags[args[0]]=args[1]
			if args[0]=="arabelle_home" and args[1] and not g.flag("milestone_arabelle_home"):
				g.note("Arabelle is home."+g.Progress.milestone(g,"arabelle_home"))
			g.Friends.sync(g)
		"increment_talk_count":
			if not session.counted:
				Board.npc(g,resource.npc_id).times_talked_to+=1
				session.counted=true
		"adjust_reputation":Board.data(g).reputation=clampi(Board.data(g).reputation+int(args[0]),1,20)
		"give_item":
			var items=[]
			for i in (int(args[1]) if args.size()>1 else 1):items.append(args[0])
			append_line("Reward",g.Carry.award(g,items,speaker()))
		"take_item":
			var left=int(args[1]) if args.size()>1 else 1
			for h in g.adventure_members():
				while left>0 and args[0] in h.pack:
					h.pack.erase(args[0])
					left-=1
		"charm":append_line("Spell",await Board.charm(g,resource,speaker(),args[0]))
		"event":
			var e=Catalog.event_record(g,args[0])
			if e.is_empty() or g.flag(e.key):return false
			var i=int(args[1])
			if e.key=="doru" and i==1 and session.source.key!="son":
				handoff()
				g.DM.hatch(g,e)
				return true
			if e.acts[i][2]!="":
				var encounter=e.acts[i][2]
				if g.flag(encounter+"_clear"):return false
				if session.source.key=="son" or (resource.combat_encounter!="" and resource.combat_encounter==encounter):
					Board.npc(g,resource.npc_id).state="HOSTILE"
				handoff()
				g.Raven.battle(g,encounter)
				return true
			g.Raven.commit(g,e,i)
			if e.key=="mary" and i==0:append_line("Reward",g.Carry.award(g,["Gertruda's doll"],speaker()))
			if e.key in ["ismark","burial","mary","children","gertruda","prisoners"]:
				Board.data(g).reputation=mini(20,Board.data(g).reputation+1)
			append_line("Outcome",g.campaign.deeds.get(e.key,""))
			g.exploration_message=""
			if g.campaign.location!=session.location:
				handoff()
				g.show_exploration()
				return true
		"queue_choice":
			session.pre_choice=Marshalls.raw_to_base64(g.decision_snapshot)
			session.pending_choice=int(args[0])
			session.pending_actor=int(session.speaker)
		"scene_spell":
			var row=args[0]
			var spell=args[1]
			var h=speaker()
			if not Board.condition(g,resource,h,{"op":"scene_spell","args":[row,spell]}):return false
			var level=g.Magic.options(g,h,spell,true)[0]
			var saved_game=g
			handoff(true)
			g.SpellsInScene.resolve(g,row,spell,h,level,func():resume(saved_game),args[2],g.campaign.location)
			return true
		"choice":
			g.Journeys.mark(g)
			session.erase("pre_choice")
			session.erase("pending_choice")
			session.speaker=int(session.get("pending_actor",session.speaker))
			session.erase("pending_actor")
			var c=g.current_node().choices[int(args[0])]
			if not g.choice_available(c):return false
			# Dialogue checks use this speaker's ability score, without a persuasion die.
			if c.has("check") and c.check.skill in ["Persuasion","Deception","Intimidation"]:
				var check=c.check
				var score=int(speaker().stats[5])+clampi(Board.reaction(g,resource.npc_id,speaker())-10,-4,4)
				var passed=score>=int(check.dc)
				if passed and g.campaign.location=="settlement":g.set_flag("speech")
				var destination=check.success if passed else check.failure
				handoff()
				g.go_room(destination)
				return true
			if c.get("action","")=="vote":
				var who=int(session.speaker)
				handoff()
				g.Standing.vote(g,who)
				return true
			if c.has("check"):
				var who=int(speaker().id)
				if c.has("set"):g.set_flag(str(c.set))
				handoff()
				g.resolve_data_check(who,c.check)
				return true
			handoff()
			g.data_choice(c)
			return true
		"start_combat":
			var encounter=args[0] if args.size() else resource.combat_encounter
			if encounter=="" or not g.active_module().encounters.has(encounter):return false
			Board.npc(g,resource.npc_id).state="HOSTILE"
			handoff()
			g.DM.erupt(g,encounter,resource.display_name+" attacks.")
			return true
		"open_merchant":
			handoff()
			g.home_shop=false
			g.show_shop()
			return true
		"lodging":
			handoff()
			g.DM.lodging(g)
			return true
		"hatch":
			handoff()
			g.DM.hatch(g,Catalog.event_record(g,"doru"))
			return true
	return false

func handoff(preserve=false):
	if not preserve:g.campaign.erase("dialogue_session")
	g.root.process_mode=Control.PROCESS_MODE_INHERIT
	g.exploration_message=""
	g.checkpoint()
	if is_inside_tree():
		g.remove_child(self)
		queue_free()

func leave():
	if changing:return
	if session.has("pending_choice"):
		var pending=session.pending_choice
		if await execute({"op":"choice","args":[pending]}):return
	var place=session.get("return_view",{})
	handoff()
	g.show_exploration()
	# Rebuild the actions with current quest flags and available speakers.
	if place and not g.has_node("Interaction"):g.Scenes.reopen_place(g,place)

func save_menu():
	g.checkpoint()
	g.show_start()

func play_bark(state,opening_state):
	var path=state.get("voice_bark_audio","")
	if path=="" or not (opening_state or state.get("emotional_beat",false)):return
	if not ResourceLoader.exists(path):return
	var audio=load(path)
	if not audio is AudioStream:return
	var player=AudioStreamPlayer.new()
	add_child(player)
	player.stream=audio
	player.volume_db=-8
	player.finished.connect(player.queue_free)
	if g.sound.effects:player.play()
	else:player.queue_free()

func _input(event):
	if not event is InputEventKey or not event.pressed or event.echo or g.has_node("AdventureJournal"):return
	var number=event.keycode-KEY_1
	if number>=0 and number<buttons.size():
		get_viewport().set_input_as_handled()
		buttons[number].pressed.emit()
	elif event.keycode==KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if remembering:memory()
		else:leave()

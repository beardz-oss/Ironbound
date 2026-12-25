extends RefCounted
# A journey owns the entire guild, world, dialogue blackboard and suspended turn.
# Switching files never merges a party or rewrites the previous save.
const DIR="user://journeys/"
const LAST="user://journeys/current"
const GOLD=Color("#efd294")
const MINT=Color("#95d9c5")

static func path(id):
	return DIR+id+".json"

static func valid(id):
	return id.length()>=8 and id.length()<=48 and id.is_valid_identifier() and id.begins_with("run_")

static func ids():
	var result=[]
	if DirAccess.dir_exists_absolute(DIR):
		for f in DirAccess.get_files_at(DIR):
			if f.ends_with(".json") and valid(f.get_basename()):result.append(f.get_basename())
	result.sort()
	result.reverse()
	return result

static func allocate():
	DirAccess.make_dir_recursive_absolute(DIR)
	return "run_%d_%s"%[int(Time.get_unix_time_from_system()*1000),Crypto.new().generate_random_bytes(4).hex_encode()]

static func write(dest,contents):
	var tmp=dest+".new"
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if not f:return false
	f.store_string(contents)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	return ok and DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp),ProjectSettings.globalize_path(dest))==OK

static func read_slot(id):
	if not valid(id) or not FileAccess.file_exists(path(id)):return {}
	var parser=JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path(id)))!=OK:return {}
	var obj=parser.data
	if not obj is Dictionary or obj.get("format")!=40 or obj.get("slot")!=id:return {}
	if not obj.has_all(["next_id","label","time"]):return {}
	if not (obj.get("heroes") is Array and obj.get("party") is Array and obj.get("campaign") is Dictionary):return {}
	for h in obj.heroes:
		if not h is Dictionary or not h.has_all(["name","id","level","class","stats","equipment","pack","hp","max_hp","race","xp","speed","ac"]):return {}
		if not h.stats is Array or h.stats.size()!=6:return {}
	var c=obj.campaign
	if c and not (c.get("party") is Array and c.get("flags") is Dictionary):return {}
	if c and not c.has_all(["module","location","flags","party","visited","journal"]):return {}
	for i in obj.party+c.get("party",[]):
		if not obj.heroes.any(func(h):return h.id==i):return {}
	return obj

static func available(g,raw):
	if raw.is_empty():return false
	var c=raw.campaign
	if c.is_empty():return true
	if not g.Delve.restore(g,c):return false
	var m=g.modules.get(c.module,{})
	if not m.get("locations",{}).has(c.location):return false
	if c.has("battle"):
		if not c.battle is String:return false
		var state=bytes_to_var(Marshalls.base64_to_raw(c.battle))
		if not state is Dictionary or not state.has_all(g.BATTLE_FIELDS):return false
		if not c.has("camp_watch") and not m.encounters.has(state.module_encounter):return false
	for field in ["pending_scene","engaged"]:
		if c.has(field) and not c.has("camp_watch") and not m.encounters.has(c[field][0]):return false
	return true

# Freeze the last player decision in memory, before its side effects. Only
# copy it to the save slot if the action actually starts an encounter.
static func forget(g):
	g.decision_snapshot=PackedByteArray()
	g.decision_frame=-1

static func freeze(g,world):
	return var_to_bytes({"world":world,"guild":g.guild,"party":g.party_ids,"next":g.next_id,
		"gold":g.party_gold,"storage":g.shared_storage,"history":g.adventure_history,"slot":g.journey_id})

static func mark(g,replace=false):
	if not g.in_exploration or g.adventure_battle or not g.campaign or g.DM.locked(g):return
	ensure_recovery(g)
	var frame=Engine.get_process_frames()
	if not replace and g.decision_frame==frame:return
	g.decision_frame=frame
	var pre=g.campaign.get("dialogue_session",{}).get("pre_choice","")
	if pre!="":
		g.decision_snapshot=Marshalls.base64_to_raw(pre)
		return
	var world=g.campaign.duplicate()
	for key in ["battle","battle_origin","engaged","pending_scene","withdraw_available","view"]:world.erase(key)
	if g.resume_view.get("location","")==world.location:world.view=g.resume_view
	world.message=g.exploration_message
	g.decision_snapshot=freeze(g,world)

static func capture_before_combat(g,key):
	if g.campaign.has("battle_origin"):return
	if not g.decision_snapshot.is_empty() and not g.campaign.has("battle"):
		var state=bytes_to_var(g.decision_snapshot)
		forget(g)
		if state is Dictionary and state.get("slot")==g.journey_id and state.get("world",{}).get("module")==g.campaign.module:
			state.trigger=key
			g.campaign.battle_origin=Marshalls.raw_to_base64(var_to_bytes(state))
			return
	var world=pending_world(g,key)
	world.message=g.exploration_message
	g.campaign.battle_origin=Marshalls.raw_to_base64(freeze(g,world))

static func pending_world(g,key):
	var world=g.campaign.duplicate()
	var scene=world.get("pending_scene",world.get("engaged",[]))
	if scene.size()!=2 or scene[0]!=key:scene=[key,g.encounter_name(key)]
	world.pending_scene=scene
	for field in ["battle","battle_origin","engaged","view","last_exchange","dialogue_session"]:
		world.erase(field)
	return world

# Old slots have no history before the initiative prompt. Preserve their
# exact retry, with a way back to a known room and no victory or loot.
static func withdraw(g,key):
	if not g.campaign.get("withdraw_available",false) or g.campaign.get("pending_scene",[""])[0]!=key:return
	var c=g.campaign
	for name in ["pending_scene","battle_origin","withdraw_available","engaged","lead","view","camp_watch"]:c.erase(name)
	var m=g.active_module()
	if g.Routes.active(g) and c.get("inside",{}).get("previous","")!="":
		c.inside={"area":c.location,"room":c.inside.previous}
		c.erase("crawl")
	elif key!=g.Camp.Night.ENCOUNTER and (g.Routes.active(g) or m.get("forced",{}).has(c.location) or g.current_node().get("ambush","")==key):
		var dest=m.start
		var visited=c.visited.duplicate()
		visited.reverse()
		for loc in visited:
			if loc==c.location or not m.locations.has(loc) or loc in m.get("dungeon_data",{}):continue
			if m.get("forced",{}).has(loc) or m.locations[loc].get("ambush","")!="":continue
			dest=loc
			break
		c.location=dest
		c.erase("crawl")
		c.erase("inside")
	forget(g)
	g.resume_view={}
	g.exploration_message="You withdraw. The encounter remains unresolved."
	g.checkpoint()
	g.show_exploration()

# The checkpoint belongs to this campaign save. It contains the whole party
# and world, excluding itself and transient combat/dialogue snapshots.
static func rest_checkpoint(g,kind="rest"):
	if not g.campaign or g.Delve.active(g) or not g.party_conscious():return false
	var world=g.campaign.duplicate(true)
	for field in ["rest_checkpoint","battle","battle_origin","engaged","pending_scene","withdraw_available","view","dialogue_session","last_exchange","camp_watch"]:world.erase(field)
	world.message=g.exploration_message
	var record={"kind":kind,"place":g.current_node().get("name",world.location),"snapshot":Marshalls.raw_to_base64(freeze(g,world))}
	g.campaign.rest_checkpoint=record
	forget(g)
	return true

static func ensure_recovery(g):
	if not g.campaign or g.campaign.has("rest_checkpoint") or g.Delve.active(g):return
	for field in ["battle","engaged","pending_scene","camp_watch","dialogue_session"]:
		if g.campaign.has(field):return
	rest_checkpoint(g,"migration")

static func restore_rest(g):
	var record=g.campaign.get("rest_checkpoint",{})
	if not record is Dictionary or not record.get("snapshot","") is String or record.get("snapshot","")=="":return false
	var state=bytes_to_var(Marshalls.base64_to_raw(record.snapshot))
	if not state is Dictionary or not state.has_all(["world","guild","party","next","gold","storage","history"]):return false
	if not state.world is Dictionary or state.world.get("module")!=g.campaign.module or not state.guild is Array or not state.party is Array:return false
	g.campaign=state.world
	g.campaign.rest_checkpoint=record
	g.guild=state.guild
	g.party_ids=state.party
	g.next_id=state.next
	g.party_gold=state.gold
	g.shared_storage=state.storage
	g.adventure_history=state.history
	g.resume_view={}
	g.exploration_message=g.campaign.get("message","")
	g.auto_combat=false;g.adventure_battle=false;g.in_exploration=false
	forget(g)
	return true

static func recovery_message(g):
	var record=g.campaign.get("rest_checkpoint",{})
	var kind=record.get("kind","")
	var destination={"rest":"your last completed long rest","start":"the start of this adventure (no long rest completed yet)","migration":"the recovery point created when this older save was upgraded"}.get(kind,"the available older save's last choice")
	return "Journey Onward returns you to "+destination+(" at "+record.place if record.has("place") else "")+". Party, XP, loot and world progress return to that point, so you can choose a different path."

static func rewind(g,key):
	if g.Delve.active(g):return false
	if restore_rest(g):return g.save_guild()
	return rewind_choice(g,key)

# Explicit encounter restart and pre-checkpoint legacy-save fallback.
static func rewind_choice(g,key):
	if g.Delve.active(g):return false
	var saved=g.campaign.get("battle_origin","")
	var state=bytes_to_var(Marshalls.base64_to_raw(saved)) if saved is String and saved!="" else null
	if (state is Dictionary and state.has_all(["world","guild","party","next","gold","storage","history"])
			and state.world is Dictionary and state.world.get("module")==g.campaign.module
			and state.get("slot",g.journey_id)==g.journey_id
			and state.get("trigger",state.world.get("pending_scene",[""])[0])==key):
		g.campaign=state.world
		g.guild=state.guild
		g.party_ids=state.party
		g.next_id=state.next
		g.party_gold=state.gold
		g.shared_storage=state.storage
		g.adventure_history=state.history
	else:g.campaign=pending_world(g,key)
	for h in g.guild:g.Carry.fit_record(g,h)
	if g.campaign.has("pending_scene"):g.campaign.withdraw_available=true
	# A patrol clock at one would force the next step in every direction.
	if key.begins_with("roam_north_") and g.campaign.has("north"):
		g.campaign.north.cooldown=maxi(4,int(g.campaign.north.get("cooldown",0)))
		g.campaign.north.pending={}
	if key.begins_with("roam_hex_") and g.campaign.has("overworld"):
		g.campaign.overworld.cooldown=maxi(4,int(g.campaign.overworld.get("cooldown",0)))
	if key.begins_with("roam_step_"):
		var zone=g.campaign.get("crawl",{}).get("zone","")
		var patrol=g.campaign.get("patrols",{}).get(zone,{})
		if patrol:patrol.left=maxi(6,int(patrol.left))
	forget(g)
	g.resume_view=g.campaign.get("view",{}).duplicate(true)
	g.exploration_message=g.campaign.get("message","")
	g.auto_combat=false
	g.adventure_battle=false
	g.in_exploration=false
	return g.save_guild()

static func put(g):
	if g.journey_id=="":g.journey_id=allocate()
	var data={"format":40,"slot":g.journey_id,"label":g.journey_label,"time":Time.get_datetime_string_from_system(false,true),
		"music":g.sound.music,"effects":g.sound.effects,"heroes":g.guild,"party":g.party_ids,
		"next_id":g.next_id,"party_gold":g.party_gold,"campaign":g.campaign,"delve_setup":g.delve_setup,
		"history":g.adventure_history,"storage":g.shared_storage}
	if not write(path(g.journey_id),JSON.stringify(data)) or not write(LAST,g.journey_id):
		g.guild_status="Unable to save this journey. Check disk space and permissions."
		push_error(g.guild_status)
		return false
	g.has_journey=true
	return true

static func load_current(g):
	if g.templates.is_empty():g.templates=g.heroes.duplicate(true)
	var id=g.journey_id
	if id=="" and FileAccess.file_exists(LAST):id=FileAccess.get_file_as_string(LAST).strip_edges()
	if not valid(id):return false
	return activate(g,id)

static func activate(g,id):
	var raw=read_slot(id)
	if not available(g,raw):return false
	g.skirmish.restore(g)
	g.reset_play_state()
	g.journey_id=id
	g.journey_label=raw.get("label","Expedition")
	g.delve_setup=raw.get("delve_setup",false)
	g.guild=raw.heroes
	g.party_gold=float(raw.get("party_gold",0))
	g.campaign=raw.campaign
	g.adventure_history=raw.get("history",[])
	g.sound.music=raw.get("music",true)
	g.sound.effects=raw.get("effects",true)
	g.shared_storage=raw.get("storage",[])
	if g.campaign:
		for i in g.campaign.party.size():g.campaign.party[i]=int(g.campaign.party[i])
	g.party_ids=[]
	for member in raw.party:g.party_ids.append(int(member))
	g.next_id=int(raw.next_id)
	for h in g.guild:
		g.Progress.normalize(h)
		for key in ["id","level","xp","hp","max_hp","ac","speed"]:h[key]=int(h[key])
		for i in 6:h.stats[i]=int(h.stats[i])
		if g.Kit.caster(h):g.Magic.init_list(g,h)
		if not g.campaign.has("battle"):g.Carry.fit_record(g,h)
	if g.campaign.has("guests"):g.skirmish.numbers(g.campaign.guests)
	g.has_journey=true
	ensure_recovery(g)
	write(LAST,id)
	return true

static func launch(g,id):
	if activate(g,id):g.continue_adventure()
	else:library(g,"This journey is unavailable. Check its campaign files.")

static func library(g,msg=""):
	g.reset_ui()
	g.adventure_header("Saved journeys","Each journey keeps its own guild, gold, party and world.")
	var nav=HBoxContainer.new()
	g.root.add_child(nav)
	g.button(nav,"Main Menu",g.show_start)
	g.button(nav,"New Journey",g.request_new)
	if msg:g.label(nav,msg,15,GOLD)
	var page=g.adventure_scroll(g.root)
	var runs=ids()
	if not runs:g.label(page,"No journeys yet. Create a new guild to begin.",18)
	for id in runs:
		var raw=read_slot(id)
		var card=g.book_frame(page,Color("#223b3a") if id==g.journey_id else Color("#223039"))
		var row=HBoxContainer.new()
		card.add_child(row)
		var c=raw.get("campaign",{})
		var m=g.modules.get(c.get("module",""),{})
		var title="Adventurers’ Guild" if not c else m.get("title","Missing campaign • "+str(c.module))
		var heading=g.label(row,raw.get("label","Unreadable journey")+"    /    "+title,20,GOLD)
		heading.size_flags_horizontal=3
		heading.autowrap_mode=TextServer.AUTOWRAP_OFF
		heading.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		heading.tooltip_text=heading.text
		var stamp=g.label(row,raw.get("time",""),14,MINT)
		stamp.autowrap_mode=TextServer.AUTOWRAP_OFF
		stamp.size_flags_horizontal=Control.SIZE_FILL
		var open=g.button(row,"Resume",launch.bind(g,id))
		open.disabled=not available(g,raw)
		if raw:g.button(row,"Rename",rename_slot.bind(g,id,raw.label))
		g.button(row,"Delete",request_delete.bind(g,id))
		if not open.disabled and c.get("mode","")!="delve":
			var fork=g.button(row,"Copy",copy_slot.bind(g,id))
			fork.tooltip_text="Keep this checkpoint and make a second independent journey."
		if open.disabled:
			g.label(card,"Unable to resume. Check the save and installed adventure.",15)
			continue
		var spot=m.get("locations",{}).get(c.get("location",""),{}).get("name","Choose an adventure")
		if c.has("battle"):spot+="  /  In combat"
		elif c.has("dialogue_session"):spot+="  /  In conversation"
		var team=[]
		for h in raw.heroes:
			if h.id in raw.party:team.append(h.name+" Lv "+str(int(h.level)))
		g.label(card,spot+"   •   "+("  /  ".join(team) if team else "Form your party"),16,MINT)

static func copy_slot(g,id):
	var raw=read_slot(id)
	if raw.get("campaign",{}).get("mode","")=="delve":
		library(g,"Delve runs cannot be copied. Resume the original expedition.")
		return
	if not available(g,raw):return
	raw.slot=allocate()
	raw.label=raw.label.left(25)+" • Copy"
	raw.time=Time.get_datetime_string_from_system(false,true)
	if write(path(raw.slot),JSON.stringify(raw)):
		library(g,"Copied. Resume either journey to play.")
	else:library(g,"Could not copy this journey.")

static func rename_slot(g,id,previous):
	var d=ConfirmationDialog.new()
	d.title="Name this journey"
	d.ok_button_text="Save name"
	var field=LineEdit.new()
	field.text=previous
	field.max_length=32
	d.add_child(field)
	g.add_child(d)
	d.canceled.connect(d.queue_free)
	d.confirmed.connect(func():
		var raw=read_slot(id)
		var title=field.text.strip_edges()
		d.queue_free()
		if raw and title!="":
			raw.label=title
			if write(path(id),JSON.stringify(raw)):
				if id==g.journey_id:g.journey_label=title
				library(g)
			else:library(g,"Could not save name."))
	d.popup_centered(Vector2i(410,115))
	field.grab_focus()
	field.select_all()

static func request_delete(g,id,back:Callable=Callable()):
	if not valid(id) or not FileAccess.file_exists(path(id)):return
	var raw=read_slot(id)
	var title=raw.get("label","Unreadable journey")
	var team=[]
	for h in raw.get("heroes",[]):
		if h.id in raw.get("party",[]):team.append(h.name)
	var d=ConfirmationDialog.new();d.name="DeleteJourneyConfirmation"
	d.title="Delete saved adventure?";d.ok_button_text="Delete adventure";d.dialog_autowrap=true
	d.dialog_text="Delete ‘%s’?\n%s\n\nThis permanently removes this saved party and its adventure progress. Other journeys are kept. Recorded Delve Hall of Fame entries are kept."%[title,", ".join(team)]
	g.add_child(d)
	d.canceled.connect(d.queue_free)
	d.confirmed.connect(func():
		d.queue_free()
		var removed=delete_slot(g,id)
		if removed and back.is_valid():back.call()
		else:library(g,"Deleted ‘%s’."%title if removed else "Could not delete this journey. Check disk permissions."))
	d.popup_centered(Vector2i(560,250))
	d.get_cancel_button().grab_focus()

static func delete_slot(g,id):
	if not valid(id) or not FileAccess.file_exists(path(id)):return false
	if DirAccess.remove_absolute(ProjectSettings.globalize_path(path(id)))!=OK:return false
	if FileAccess.file_exists(LAST) and FileAccess.get_file_as_string(LAST).strip_edges()==id:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LAST))
	if g.journey_id==id:
		g.skirmish.restore(g);g.reset_play_state()
		g.journey_id="";g.journey_label="";g.has_journey=false
	return true

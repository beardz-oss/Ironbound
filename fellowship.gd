extends RefCounted
# The party and guild always contain PCs only. Guests have stable negative IDs
# and a separate, campaign-local record, shared by the road and battle rosters.
const Story=preload("res://story_threads.gd")
# name, rendezvous, room, maximum HP, AC, stats, attack profile, attacks, agreement
const SUPPORT=["ismark","ez","rictavio","mage","knights","wine","doru"]
static func active(g):
	return g.campaign.get("travelling","")
static func guest(g):
	return g.campaign.get("guests",{}).get(active(g),{})
static func find(g,id):
	for h in g.campaign.get("guests",{}).values():
		if int(h.id)==id:return h
	return {}
static func fated(g,k):
	return g.flag("reading") and g.campaign.fate[3]==k
static func alive(g,k):
	return not g.campaign.get("guests",{}).get(k,{}).get("dead",false)

# Both scripted characters and module-defined helpers use the same persistent
# guest record, independent turns, healing targets and read-only sheet.
static func profile(g,k):
	var data=g.active_module().companions
	if k not in data:return g.active_module().allies[k]
	var a=data[k]
	return [a.name,g.active_module().locations[a.home].name,a.home,a.hp,a.ac,a.stats,a.attack,a.attacks,a.agreement]

static func recruit(g,k):
	if not eligible(g,k) or g.DM.locked(g):return ""
	var h=ensure(g,k)
	g.campaign.travelling=k
	g.set_flag("recruited_"+k)
	g.campaign.erase("released_"+k)
	return h.name+" joins the party."

static func ensure(g,k):
	if not g.campaign.has("guests"):g.campaign.guests={}
	if not g.campaign.guests.has(k):
		var p=profile(g,k)
		var serial=g.next_id
		var h=g.make_record(0,p[0],"Human",p[5])
		g.next_id=serial
		h.id=-100-g.active_module().allies.keys().find(k)
		if k in g.active_module().companions:
			h.id=-1000-g.active_module().companions.keys().find(k)
		h.guest_key=k
		h.role="Veteran" if k=="ismark" else ("Escort" if k in ["ireena","arabelle"] else "Ally")
		h.hp=p[3]
		h.max_hp=p[3]
		h.ac=p[4]
		h.natural_ac=p[4]
		h.level=clampi(ceili(p[3]/7.0),1,12)
		h.hit_dice=h.level
		h.dead=false
		h.pack=[]
		h.equipment.Armor=""
		h.equipment["Off hand"]=""
		h.melee=p[6].duplicate()
		h.ranged_attack=p[6].duplicate() if p[6].size()>5 else []
		h.equipment["Main hand"]=p[6][0] if p[6] else ""
		h.guest_attacks=p[7]
		h.skills="Athletics, Perception" if k=="ismark" else ""
		h.race={"pidlwick":"Construct","knights":"Revenant","wine":"Wereraven","zuleika":"Werewolf"}.get(k,"Human")
		if k in g.active_module().companions:
			var def=g.active_module().companions[k]
			h.race=def.get("race","Human")
			h.role=def.get("role","Ally")
			h.skills=def.get("skills","")
			h.speed=def.get("speed",h.speed)
			h.level=def.get("battle_level",h.level)
			if def.has("ranged_attack"):h.ranged_attack=def.ranged_attack.duplicate()
			if def.has("battle_level"):
				h.origin_feat="";h.human_origin_feat="";h.background="";h.style=""
				if h.ranged_attack and h.ranged_attack[0]!=h.equipment["Main hand"]:h.pack.append(h.ranged_attack[0])
			h.guest_ranged_attacks=def.get("ranged_attacks",h.guest_attacks)
			if def.has("defenses"):h.defenses=def.defenses.duplicate(true)
			if def.has("ranged_element"):h.ranged_element=def.ranged_element
		g.restore_resources(h,true)
		# Every named NPC/guest gets a unique builder portrait (deterministic
		# per guest key), except non-humanoid/monster guests who keep their
		# species token (Harshnag/Hekaton atlas tiles, Lifferlas tree).
		if k not in ["lifferlas","harshnag","hekaton","pidlwick","knights","wine","zuleika"] and not str(h.get("token","")).begins_with("Doll|"):
			var Doll=preload("res://token_doll.gd")
			var rng=RandomNumberGenerator.new();rng.seed=abs(hash(k))*7919+13
			var look=Doll.randomize_look(str(h.get("race","Human")),str(h.get("class","Fighter")),rng)
			look.skin=Doll.SKINS[abs(hash(k))%Doll.SKINS.size()]
			h.token=Doll.encode(look)
		g.campaign.guests[k]=h
	return g.campaign.guests[k]

static func eligible(g,k):
	if k in g.active_module().companions:
		var who=g.active_module().companions[k]
		return active(g)=="" and alive(g,k) and not g.flag("paid") and g.campaign.location==who.home and g.Modules.allowed(g,who.get("available",{})) and not g.flag(who.get("until",""))
	if g.campaign.get("module","")!="strahd" or not alive(g,k) or g.flag("paid"):return false
	match k:
		"ismark":return g.flag("ismark") and Story.safe(g)
		"ireena":return g.flag("burial") and not Story.safe(g)
		"ez":return g.flag("ez") and (g.flag("hunter_trail_clear") or g.flag("recruited_ez") or (fated(g,"ez") and g.flag("relic3")))
		"rictavio":return fated(g,k) and g.flag(k) and (g.flag("bones") or g.flag("recruited_rictavio") or g.flag("relic3")) and (g.flag("rictavio_0") or g.flag("told_cards"))
		"arabelle":return fated(g,k) and g.flag(k) and not g.flag("arabelle_home")
		"pidlwick":return g.flag("met_pidlwick")
		"mage":return fated(g,k) and g.flag("mage") and g.flag("mind_restored")
		"knights":return fated(g,k) and g.flag("beacon") and g.flag("knights")
		"doru":return fated(g,k) and (g.flag("doru_buried") or g.flag("chain_fixed"))
		"wine":return fated(g,k) and g.flag("reconciled") and g.flag("wine")
	return false

static func present(g,k,room):
	if g.campaign.get("released_"+k,false):return room==g.active_module().allies[k][2]
	return room==g.active_module().allies[k][2] or (k=="ismark" and room=="N2") or (k=="ireena" and room=="E6") or (k=="ez" and room=="S19") or (k=="wine" and room=="N2")

static func offers(g,p,room):
	if g.campaign.get("module")!="strahd":return
	if room=="E2" and g.flag("ismark") and not Story.safe(g) and not g.flag("burial") and g.flag("offered_help") and not g.flag("pallbearer"):
		g.label(p,"Ismark stands up as soon as he sees you. He is waiting for word from his sister.",16)
	if room=="S21" and fated(g,"doru") and g.flag("doru_0") and not g.flag("chain_found"):
		g.adventure_choice(p,"Take the consecrated chain from the hospital altar",story.bind(g,"chain_found","The silver links are warm against your palm. Take the chain to Father Donavich."))
	if room=="E5" and fated(g,"doru") and g.flag("chain_found") and not g.flag("chain_fixed"):
		g.adventure_choice(p,"Help Donavich fit the new chain",story.bind(g,"chain_fixed","Donavich tests the chain. “It will hold while I’m gone. I can stand with you now.”"))
	if room=="N9" and active(g)=="arabelle" and alive(g,"arabelle"):
		g.set_flag("arabelle_home")
		g.note("Arabelle is home."+g.Progress.milestone(g,"arabelle_home"))
		sync(g)
		g.label(p,"Luvash catches Arabelle in his arms. “That’s enough wandering for one lifetime.” She waves goodbye from the wagon.",17)
		g.checkpoint()
	if room=="N9" and fated(g,"arabelle") and g.flag("arabelle_home") and not g.flag("family_watch") and alive(g,"arabelle"):
		g.adventure_choice(p,"Ask Arabelle and Luvash about a path into the castle",watch.bind(g))
	if room=="K59" and not g.campaign.has("clockwork_hide"):
		g.campaign.clockwork_hide=g.rng.randi_range(1,20)+4
	if room=="K59" and not g.flag("met_pidlwick") and g.adventure_members().any(func(h):return h.hp>0 and 10+g.skill_modifier(h,"Perception")>=g.campaign.clockwork_hide):
		g.label(p,"A little painted face peeps down from the rafters. The wooden figure retreats when anyone stands.",17)
		g.adventure_choice(p,"Sit down and offer a hand",story.bind(g,"met_pidlwick","It clambers onto your knee and bows. It seems to want to come along."))
	if room=="N2" and g.flag("rictavio_1") and fated(g,"rictavio") and not g.flag("told_cards"):
		g.adventure_choice(p,"Tell Rictavio about the card reading",story.bind(g,"told_cards","He peels away the disguise. “Dr. Rudolph van Richten. Now tell me everything.”"))
	if room=="N2" and fated(g,"wine") and g.flag("wine") and not g.flag("reconciled"):
		g.adventure_choice(p,"Ask Urwin to hear his father out",story.bind(g,"reconciled","Father and son sit over an empty bottle until the candles gutter. When Davian stands, Urwin clasps his arm."))
	if room=="M" and fated(g,"mage") and g.flag("mage") and not g.flag("mind_restored"):
		g.label(p,"His gaze clouds again. He needs Greater Restoration before he can help.",16)
		for h in g.adventure_members():
			if g.Field.can(g,h,"Greater Restoration"):g.adventure_choice(p,h.name+"  •  Greater Restoration",restore.bind(g,h))
	if room=="N9" and g.flag("arabelle") and not g.flag("arabelle_home") and alive(g,"arabelle"):
		g.adventure_choice(p,"Reunite Arabelle with Luvash",story.bind(g,"arabelle_home","Her father catches her up in his arms. “No more adventures for you, little one.”"))
	for k in g.active_module().allies:
		if k==active(g) or not eligible(g,k) or not present(g,k,room):continue
		var name_=g.active_module().allies[k][0]
		g.adventure_choice(p,"Speak with "+name_+"   •   "+("Battle plans" if k=="mage" else "Travel together"),offer.bind(g,k,room))

static func watch(g):
	if not fated(g,"arabelle") or not g.flag("arabelle_home") or g.campaign.location!="vallaki" or g.flag("family_watch") or not alive(g,"arabelle"):return
	g.set_flag("family_watch")
	g.set_flag("relic3")
	report(g,"Arabelle draws the castle from a dream. Luvash lays a hand on her shoulder. “She stays here. But we’ll set lanterns on the heights. Watch for our signals.” Your party gains +1 on weapon attacks in the final battle.")

static func restore(g,h):
	if not g.Field.can(g,h,"Greater Restoration") or g.flag("mind_restored"):return
	var lv=g.Magic.options(g,h,"Greater Restoration",true)[0]
	g.Magic.pay(h,"Greater Restoration",lv)
	g.Records.cast(h,lv,true)
	story(g,"mind_restored","His hand stops shaking. “I remember my name. Now show me your cards.”")

static func story(g,key,message):
	g.set_flag(key)
	if key=="arabelle_home":message+=g.Progress.milestone(g,key)
	sync(g)
	report(g,message)

static func report(g,message):
	g.note(message)
	g.checkpoint()
	g.show_exploration()
	if not g.has_node("Interaction"):
		g.SceneScroll.mount(g,g.Scenes.sheet(g,"On the road"),g.current_node().name,message)

static func offer(g,k,room):
	if not eligible(g,k) or not present(g,k,room):return
	var p=g.Scenes.sheet(g,g.active_module().allies[k][0])
	var intro=g.SceneScroll.A.COMPANIONS.get(k,"")
	if k=="wine" and room=="N2":intro="Davian sits with an empty cup between his hands. Every time someone calls for more wine he glances up to see who is pouring."
	if k=="ez" and room=="S19":intro="Ezmerelda has picked a spot with a clear view down the passage. She turns her pack on its side so that you can sit beside her."
	if intro!="":g.SceneScroll.mount(g,p,g.SceneScroll.place(g,room),intro)
	if k=="ez" and g.flag("hunter_trail_clear") and not g.flag("recruited_ez"):
		g.label(p,"She fits the torn corner to the map and touches a mark beside the lake. “My friend lives here. His little boy thinks I’m a magician.” She feeds the map to the fire. “You kept my word for me. Now you have it.”",18)
	g.label(p,g.active_module().allies[k][8],18)
	if active(g)=="" and k!="mage":
		g.adventure_choice(p,"Join us on the road",agree.bind(g,k,room,false))
	elif k!="mage":g.label(p,guest(g).name+" is travelling with you. Part ways first to invite another companion.",16)
	if k in SUPPORT and not g.flag("final") and not g.flag("pledge_"+k):
		g.adventure_choice(p,"Meet us for the fight against the count only",agree.bind(g,k,room,true))
	elif g.flag("pledge_"+k):g.label(p,"This ally has agreed to meet you for the final battle.",16)
	g.label(p,"You can find me at "+g.active_module().allies[k][1]+".",16,Color("#9edaca"))

static func agree(g,k,room,battle):
	if not eligible(g,k) or not present(g,k,room) or g.DM.locked(g):return false
	if battle and (k not in SUPPORT or active(g)==k or g.flag("pledge_"+k) or g.flag("final")):return false
	if not battle and (active(g)!="" or k=="mage"):return false
	ensure(g,k)
	g.set_flag("recruited_"+k)
	if battle:g.set_flag("pledge_"+k)
	else:
		g.campaign.travelling=k
		g.campaign.flags.erase("pledge_"+k)
		g.campaign.erase("released_"+k)
	var msg=g.active_module().allies[k][0]+(" will meet you at the final battle." if battle else " joins you on the road.")
	var alias={"ireena":"burial"}.get(k,k)
	var n=preload("res://dialogue_blackboard.gd").npc(g,g.campaign.module+":"+(k if g.world_mode() else alias))
	n.history.append({"speaker":g.active_module().allies[k][0],"text":g.active_module().allies[k][8]})
	n.history.append({"speaker":"Agreement","text":msg})
	if k!="arabelle" and fated(g,k) and not g.flag("relic3"):
		g.set_flag("relic3")
		if k=="ez":msg+=g.Progress.milestone(g,"relic3")
	report(g,msg)
	return true

static func card(g):
	var k=g.campaign.fate[3]
	var p=g.Scenes.sheet(g,"The ally’s card")
	g.label(p,g.Raven.ALLIES[k],22)
	var notes={"ismark":"His first concern is Ireena’s safety.","doru":"His son’s fate weighs on him.","mage":"The mage needs his mind restored. He can help in the final battle only.","knights":"Restore the beacon of the order.","wine":"Help father and son make peace at the Blue Water Inn.","arabelle":"Her father won't let her leave once she's home.","rictavio":"Tell him about the reading at the Blue Water Inn.","ez":"Speak with the hunter at the tower."}
	g.label(p,notes.get(k,""),18)
	if eligible(g,k):g.label(p,"Look for this ally at "+g.active_module().allies[k][1]+".",16)
	g.label(p,g.Raven.Cards.next_step(g,3),16,Color("#a8ded1"))
	g.label(p,"The card is fulfilled when your ally agrees to help.",15)

static func part(g,k):
	if active(g)!=k or g.DM.locked(g) or not g.in_exploration:return
	var name_=profile(g,k)[0]
	g.campaign.erase("travelling")
	g.campaign["released_"+k]=true
	var words="“I’ll head back to "+profile(g,k)[1]+". Come find me there when you need me.”"
	if k=="pidlwick":words="The figure points to the high tower peak of Castle Ravenloft, then waves goodbye."
	if not alive(g,k):words="You lay your fallen companion to rest."
	var alias={"ireena":"burial"}.get(k,k)
	var n=preload("res://dialogue_blackboard.gd").npc(g,g.campaign.module+":"+(k if g.world_mode() else alias))
	n.history.append({"speaker":name_,"text":words})
	if not g.campaign.has("farewells"):g.campaign.farewells={}
	g.campaign.farewells[k]=words
	report(g,name_+"   •   "+words)

static func sync(g):
	# A companion can have made a real commitment before a late reading.
	if g.campaign.get("module")=="strahd" and g.flag("reading") and not g.flag("relic3"):
		var chosen=g.campaign.fate[3]
		if chosen!="arabelle" and alive(g,chosen) and g.flag("recruited_"+chosen) and (active(g)==chosen or g.flag("pledge_"+chosen)):
			g.set_flag("relic3")
			if chosen=="ez":g.Progress.milestone(g,"relic3")
	var k=active(g)
	if k=="":return
	if k in g.active_module().companions:
		var spec=g.active_module().companions[k]
		if g.flag("paid") or g.flag(spec.get("until","")):
			g.campaign.erase("travelling")
			g.campaign.journal.append(spec.name+" has returned to "+profile(g,k)[1]+".")
		return
	if (k=="ireena" and Story.safe(g)) or (k=="arabelle" and g.flag("arabelle_home")) or g.flag("paid"):
		g.campaign.erase("travelling")

static func record(g,h,combat=false):
	var k=h.guest_key
	var d=AcceptDialog.new()
	d.name="CompanionRecord"
	d.title=h.name+"   /   "+("Battle ally" if combat and active(g)!=k else "Travelling companion")
	d.ok_button_text="Close"
	d.exclusive=true
	g.add_child(d)
	var box=VBoxContainer.new()
	d.add_child(box)
	box.custom_minimum_size=Vector2(460,310)
	var identity=g.tokens.header(box,g.tokens.portrait(h),72)
	g.label(identity,h.name,24,Color("#f4d196"))
	g.label(identity,"%s   •   %s   •   %s"%[h.race,h.role,"Acts independently" if h.guest_attacks else "Stays out of combat"],16,Color("#9edaca"))
	g.label(box,"HP %d / %d   •   AC %d   •   Speed %d ft   •   %d Hit Dice"%[h.hp,h.max_hp,h.ac,h.speed,h.hit_dice],17)
	g.label(box,"    ".join(g.ability_text(h).split("\n")),15)
	if h.melee:g.label(box,"%s   •   %d × %+d to hit   •   %dd%d%+d"%[h.melee[0],h.guest_attacks,h.melee[3],h.melee[1],h.melee[2],h.melee[4]],16)
	if h.skills!="":g.label(box,h.skills,15)
	if combat:
		var effects=g.Effects.list(g,g.units.find(h))
		if effects:g.label(box,g.Effects.text(effects),15)
	else:
		g.label(box,profile(g,k)[8],15)
		g.label(box,"After parting ways, look for me at "+profile(g,k)[1]+".",15,Color("#f4d196"))
		g.button(box,"Part ways with "+h.name,func():
			d.hide()
			d.queue_free()
			part(g,k))
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
	g.popup_safe(d,Vector2i(590,425))

static func inspires(g,room):
	if g.campaign.get("module")!="strahd":return false
	var k=g.campaign.fate[3]
	if k=="arabelle" and active(g)==k and fated(g,k) and alive(g,k):return true
	if not g.flag("relic3"):return false
	if k=="arabelle" and g.flag("family_watch"):return room=="final0" and alive(g,k)
	if not alive(g,k) or not g.flag("recruited_"+k):return false
	if active(g)==k:return true
	if room!="final0" or not g.flag("pledge_"+k):return false
	return k!="mage" or (g.flag("relic0") and g.flag("relic1") and g.flag("relic2") and g.flag("relic4"))

static func battle_members(g,room):
	var out=g.driver().companions(g,room)
	var join=g.encounter_rules().get("allies",[]).duplicate()
	if active(g)!="" and active(g) not in join:join.append(active(g))
	for k in join:
		if k not in g.active_module().companions or not alive(g,k):continue
		var who=ensure(g,k)
		if who.guest_attacks>0:out.append(who)
	return out

static func valley_members(g,room):
	var out=[]
	if g.campaign.get("module")!="strahd":return out
	var joined=[]
	if active(g)!="":joined.append(active(g))
	if room=="prisoners0":joined.append("zuleika")
	if room=="final0":
		for k in SUPPORT:
			if g.flag("pledge_"+k) and k not in joined:joined.append(k)
	for k in joined:
		if not alive(g,k) or not g.active_module().allies[k][7]:continue
		if k=="mage" and not (g.flag("relic0") and g.flag("relic1") and g.flag("relic2") and g.flag("relic4")):continue
		out.append(ensure(g,k))
	return out

# Fixed encounter maps have only four printed start squares. Place additional
# allies in an open neighbour of the existing line, keeping all enemy footprints.
static func deploy(g):
	var used={};var starts=[];var extra=[]
	for i in g.units.size():
		var u=g.units[i]
		if u.has("guest_key"):extra.append(i)
		else:
			for cell in g.footprint_cells(i,u.pos):used[cell]=true
			if u.hero:starts.append(u.pos)
	for i in extra:
		var choices=[]
		for y in range(1,g.map_size.y-1):
			for x in range(1,g.map_size.x-1):
				var q=Vector2i(x,y);var cells=g.footprint_cells(i,q)
				if cells.any(func(c):return c.x>=g.map_size.x-1 or c.y>=g.map_size.y-1 or used.has(c) or (g.terrain.has(c) and g.terrain[c]!="rubble")):continue
				var distance=99999
				for start in starts:distance=mini(distance,g.distance_ft(start,q))
				choices.append([q,distance])
		choices.sort_custom(func(a,b):return a[1]<b[1])
		if choices:
			g.units[i].pos=choices[0][0]
			for cell in g.footprint_cells(i,g.units[i].pos):used[cell]=true
			starts.append(g.units[i].pos)
		else:
			# A giant cannot fit inside an occupied or solid room. Keep it off-board.
			g.units[i].pending_arrival=true;g.units[i].waiting_outside=true
			g.combat_note(g.units[i].name+" cannot fit on this battlefield and waits outside.","status")

	preload("res://siege_height.gd").station(g)

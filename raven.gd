extends RefCounted
const Cards=preload("res://tarokka.gd")
const Story=preload("res://story_threads.gd")
const ART={35:[0,61,100,38],36:[4,3,91,44],37:[4,53,92,44],43:[5,4,90,92],54:[6,8,88,85],56:[3,48,94,46],98:[5,2,90,40],128:[4,3,92,44],165:[48,3,48,63],171:[47,4,47,92]}
const MAPS={"village":[43,47],"house":[217],"castle":[54,56,63,66,72,74,76,77,81],"vallaki":[98,100,105,112,117,121],"manor":[132,138],"krezk":[145,150,154],"temple":[183,191],"tower":[169,170,171]}
const RELICS=["Tome of Strahd","Holy Symbol of Ravenkind","Sunsword","Destined ally","Strahd’s lair"]
const CARDS={"wines":"Merchant","temple":"Wizard","manor":"Avenger","hill":"Druid","krezk":"Healer","tower":"Transmuter","mill":"Miser","berez":"Mists","den":"Beast","vallaki":"Guild Member"}
const ALLIES={"rictavio":"Rudolph van Richten","ez":"Ezmerelda","arabelle":"Arabelle","mage":"The Mad Mage","ismark":"Ismark","knights":"Sir Godfrey","wine":"Davian Martikov","doru":"Father Donavich"}
const PROMPTS={"towerdoor":["What name is carved above the dance?","khazan",170],"brazier":["Which stone takes you to the master’s tomb?","yellow",83]}
static func page(n:int)->Texture2D:
	var image:=Image.load_from_file("res://barovia/p%03d.jpg"%n)
	return ImageTexture.create_from_image(image)
static func art(n:int)->AtlasTexture:
	var cut:=AtlasTexture.new()
	cut.atlas=page(n)
	var r:Array=ART.get(n,[4,4,92,92])
	var s:=cut.atlas.get_size()*.01
	cut.region=Rect2(Vector2(r[0],r[1])*s,Vector2(r[2],r[3])*s)
	return cut
static func start(g):
	Cards.deal(g)
	g.campaign.deeds={}
	g.campaign.days=1
	g.campaign.scouted={}
	g.campaign.house_intro=g.adventure_members().any(func(h):return h.level<3)
	g.note("Follow the road to Barovia. A child is crying somewhere in the fog." if intro(g) else "Follow the road to Barovia, then seek Madam Eva at Tser Pool.")
	g.exploration_message=""
static func render(g):
	if g.campaign.location=="wilds":
		preload("res://overworld/view.gd").mount(g)
		return
	if g.flag("coffin"):
		preload("res://epilogue.gd").show(g)
		return
	g.in_exploration=true
	g.adventure_battle=false
	g.reset_ui()
	var here:String=g.campaign.location
	var loc:Dictionary=g.current_node()
	var bar:=HBoxContainer.new()
	g.root.add_child(bar)
	var place=g.label(bar,loc.name,22,Color("#f6d297"))
	place.clip_text=true
	place.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	place.tooltip_text=loc.name
	g.label(bar,"Day %d   /   %d deeds   /   %d GP"%[g.campaign.days,g.campaign.deeds.size(),g.party_gold],15)
	if g.Records.town(g):g.button(bar,"Party Management",g.Records.manage.bind(g))
	if here in ["village","vallaki","krezk"]:g.button(bar,"Traveling company",preload("res://overworld/recruits.gd").show.bind(g,""))
	var prophecy=g.button(bar,"Prophecy" if g.flag("reading") else "Prophecy  %d/5"%Cards.count(g),reading.bind(g))
	prophecy.tooltip_text="Tarokka cards revealed. Follow the clues to three treasures, an ally and the place to face Strahd."
	if g.flag("reading"):prophecy.add_theme_color_override("font_color",Cards.GOLD)
	if here not in g.Routes.Depths.SITES:g.button(bar,"GM guide • playtest",book.bind(g,int(loc.page)))
	g.button(bar,"GM atlas",contents.bind(g))
	g.Catalogue.menu(g,bar)
	if g.Routes.active(g):
		g.Routes.render(g)
	elif here in ["village","vallaki"]:
		preload("res://town_map.gd").strahd(g)
	else:
		preload("res://overworld/view.gd").mount(g)
		return
	var pursuit=preload("res://ravenloft_finale.gd").status(g)
	if pursuit!="":g.label(g.root,pursuit,16,Color("#ffcc88")).name="CoffinClock"
	g.expedition_footer()
	if not g.Routes.active(g) and g.exploration_message!="" and not g.show_data_exploration_map_only:
		var panel=g.Scenes.sheet(g,loc.name)
		g.label(panel,g.exploration_message,18)
		g.exploration_message=""
static func shop(g):
	g.home_shop=false
	g.show_shop()
static func contents(g):
	var p=g.Scenes.sheet(g,"Barovia   /   Maps and source folios")
	g.label(p,"GM pages can reveal secrets. Numbers follow the supplied scan.",15)
	for n in MAPS.get(g.campaign.location,[g.current_node().art]):
		g.button(p,"Local map   /   "+str(int(n)),book.bind(g,int(n)))
	for n in [252,253,254,255,256,257]:g.button(p,"Handout   /   "+str(n),book.bind(g,n))
	for entry in g.active_module().contents:g.button(p,entry[0],book.bind(g,int(entry[1])))
static func book(g,n:int,zoom:=1.0):
	var p=g.Scenes.sheet(g,"Source folio   /   %d of 258"%n)
	var nav:=HBoxContainer.new()
	p.add_child(nav)
	g.button(nav,"Previous",book.bind(g,maxi(n-1,1),zoom))
	g.button(nav,"Next",book.bind(g,mini(n+1,258),zoom))
	g.button(nav,"Zoom" if zoom==1 else "Fit width",book.bind(g,n,1.7 if zoom==1 else 1.0))
	var num:=SpinBox.new()
	num.max_value=258
	num.min_value=1
	num.value=n
	nav.add_child(num)
	g.button(nav,"Go",func():book(g,int(num.value),zoom))
	var sc:=ScrollContainer.new()
	sc.custom_minimum_size=Vector2(680,475)
	p.add_child(sc)
	var pic:=TextureRect.new()
	pic.texture=page(n)
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.custom_minimum_size=Vector2(680,880)*zoom
	sc.add_child(pic)
static func travel(g):
	if not g.Routes.can_leave(g):rooms(g);return
	preload("res://overworld/world.gd").leave(g)
static func battle(g,key:String):
	if key=="prisoners1" and g.flag("cage_open"):
		for h in g.adventure_members():h.field_guard=maxi(2,h.get("field_guard",0))
	if g.flag(key+"_clear") or not g.party_conscious():return
	var who:String=g.active_module().encounters[key].monsters[0]
	var text:String=g.DM.watch_words(g,who)
	if key.begins_with("room_"):text=g.DM.sign_at(key.trim_prefix("room_"))[1]
	for e in g.current_node().events:
		for i in e.acts.size():
			if e.acts[i][2]==key:text=g.DM.V.SCENES[e.key][3+i]
	if key=="final0":text=g.active_module().encounters[key].intro
	g.DM.erupt(g,key,text)
static func reading(g):
	Cards.open(g)
static func rooms(g):
	if g.Routes.active(g):
		g.Scenes.close(g)
		return
	var p=g.Scenes.sheet(g,"Explore   /   "+g.current_node().name)
	g.label(p,"Where do you go next? A check marks a place you’ve already searched.",15)
	for r in g.current_node().rooms:
		var title:String=g.DM.name_for(r)
		if Cards.in_room(g,r[0])!="":title="★  "+title
		if g.campaign.scouted.has(r[0]):title+="    ✓"
		g.adventure_choice(p,title,room.bind(g,r))
static func room(g,r:Array):
	if g.DM.locked(g):return
	if g.Routes.active(g):
		if g.Routes.current(g)==r[0]:g.show_exploration()
		return
	var why=Story.refused(g,r[0])
	if why!="":
		g.SceneScroll.mount(g,g.Scenes.sheet(g,g.DM.name_for(r)),g.current_node().name,why)
		return
	if g.DM.ambush(g,r[0]):return
	if r[0]=="E1":g.DM.bildrath(g);return
	var p=g.Scenes.sheet(g,g.DM.name_for(r))
	var nav=p.get_parent().get_parent().get_child(0)
	g.button(nav,"GM guide",book.bind(g,int(r[2])))
	g.remember_view("room",r[0])
	describe(g,p,r)
	rewards(g,p,r[0])

static func describe(g,p,r):
	var key:String=r[0]
	g.DM.room_extra(g,p,r)
	g.Bag.offer(g,p,key)
	if g.campaign.location in g.Routes.Depths.SITES:
		g.Routes.Depths.controls(g,p,key)
		return
	g.Friends.offers(g,p,key)
	var report=search(g,r)
	if report!="":g.label(p,report,16,Color("#a5dcc5"))
	if g.campaign.location=="house":
		g.Ledger.house_actions(g,p,key)
		g.DM.Observations.action(g,p,key)
	if g.campaign.location=="house" and key=="8" and not g.flag("bookcase"):
		g.adventure_choice(p,"Pull the red volume with the blank spine",bookcase.bind(g))
	if g.campaign.location=="house":
		if key=="9" and not g.flag("house_letter"):g.adventure_choice(p,"Unfold the letter under the skeleton’s hand",clue_found.bind(g,"9"))
		if key=="20" and not g.flag("doll_door"):g.adventure_choice(p,"Lift the dollhouse roof and check the attic walls",clue_found.bind(g,"20"))
		if key=="16" and g.flag("stairs_open"):g.label(p,"The opening leads to a narrow spiral stair. Cold air rises out of the dark.",17)
	g.SpellsInScene.offer(g,p,key,room.bind(g,r))
	g.DM.neighbours(g,p,key)

	for e in g.current_node().events:
		if e.key!="final" and e.room==key and (e.key!="escape" or g.flag("cult")) and not (g.Routes.active(g) and g.flag(e.key) and not g.DM.Talk.PEOPLE.has(e.key)):option(g,p,e)
	if key==g.campaign.fate[4] and g.flag("reading") and not g.flag("final"):
		if not g.flag("relic4"):
			g.set_flag("relic4")
			g.checkpoint()
		g.label(p,"The room from the cards. A little circle of wax marks the place where a candle has just been lifted.",18)
		g.label(p,Cards.EFFECTS[4],16,Cards.GOLD)
		for e in g.current_node().events:
			if e.key=="final":option(g,p,e)

static func bookcase(g):
	if g.campaign.location!="house" or g.Routes.current(g)!="8":return
	g.set_flag("bookcase")
	g.note("The red book stops halfway out. CLICK. A weight drops inside the wall. Books tumble at your feet as the entire case grinds inward. A breath of cold, sour air stirs the loose pages. A secret passage now stands open behind the shelves.")
	g.checkpoint()
	g.show_exploration()

# A natural 20 qualifies a room for a 1-in-5 potion roll. That is one
# potion per 100 first searches, independent of skills, light and party size.
static func room_find(die,bonus,rare,light=0):
	if die==20 and rare==1:return "potion"
	if die>=19 or (die+light>=15 and die+light+bonus>=18):return "gold"
	return ""

# Search has two thresholds plus natural-die overrides. Keep those distinct in
# the visible receipt; a successful skill total alone does not guarantee loot.
static func search_roll(hero,die,bonus,pack,result,message):
	var detail=[]
	if die>=19:
		detail=["Natural %d • %s"%[die,"potion chance succeeded" if result=="potion" else "automatic coin find"],"Natural 19+ overrides both search thresholds"]
	else:
		detail=["Loot die + pack: %d + %d = %d / 15 • %s"%[die,pack,die+pack,"MET" if die+pack>=15 else "NOT MET"],"Investigation total: %d / 18 • %s"%[die+bonus+pack,"MET" if die+bonus+pack>=18 else "NOT MET"]]
	return {"hero":hero,"skill":"Search","die":die,"bonus":bonus+pack,"dc":18,"passed":result!="","verdict":{"gold":"COINS FOUND","potion":"POTION FOUND"}.get(result,"NO FIND"),"detail":detail,"message":message+" "+". ".join(detail)+"."}

static func search(g,r):
	var key=r[0]
	var found=g.campaign.scouted
	if found.has(key):return ""
	var party=g.adventure_members().filter(func(h):return h.hp>0 and not h.get("dead",false))
	if party.is_empty():return ""
	var best=party[0]
	for h in party:
		if g.skill_modifier(h,"Investigation")>g.skill_modifier(best,"Investigation"):best=h
	var die=g.ExtendedSpecies.check_roll(g,best,"Investigation").die
	var rare=g.rng.randi_range(1,5) if die==20 else 0
	var bonus=g.skill_modifier(best,"Investigation")+g.SpellsInScene.consume(g,"Investigation")+3*int(g.flag("insight_"+key))
	var pack=g.Carry.outfitter(g)
	var result=room_find(die,bonus,rare,g.Carry.SEARCH_BONUS if pack else 0)
	var msg="Nothing else turns up in the search."
	if result=="potion":
		var item="Potion of Healing"
		var owner=g.Carry.assign_item(g,item,best)
		msg=best.name+" finds a Potion of Healing."
		if not owner:
			g.Carry.set_down(g,[item])
			msg+=" Packs full. Use Recover items here."
		elif owner!=best:msg+=" "+owner.name+" carries it."
	elif result=="gold":
		var coins=g.rng.randi_range(1,3)
		g.party_gold=snappedf(g.party_gold+coins,0.01)
		msg="%s finds %d gold."%[best.name,coins]
	if not result:msg=""
	preload("res://adventure_roll.gd").notify_roll(g,search_roll(best.name,die,bonus,g.Carry.SEARCH_BONUS if pack else 0,result,msg))
	if result:g.campaign.journal.append(g.DM.name_for(r)+" • "+msg)
	g.Records.add(best,"searches")
	found[key]=msg
	g.checkpoint()
	return msg

static func events(g):
	if g.Routes.active(g):g.show_exploration();return
	var p=g.Scenes.sheet(g,g.current_node().name)
	g.remember_view("people","")
	var lines:Array=g.DM.V.PLACES[g.campaign.location]
	var first=lines[0] if g.campaign.location!="village" or g.flag("ismark") else "The Blood of the Vine is the only building on the square with light in the windows."
	g.SceneScroll.mount(g,p,g.current_node().name,g.SceneScroll.paragraph(first,g.SceneScroll.A.LAND.get(g.campaign.location,"")))
	if g.campaign.location in ["mountain","lake"]:g.Friends.offers(g,p,"M" if g.campaign.location=="mountain" else "L")
	if g.campaign.location!="village" or g.flag("ismark"):g.DM.topic(g,p,lines)
	if g.campaign.location=="village":
		g.adventure_choice(p,"Step inside Bildrath’s Mercantile",g.DM.bildrath.bind(g))
		g.DM.room_link(g,p,"E4")
	if g.campaign.location=="vallaki":
		for k in ["N1","N2","N7"]:g.DM.room_link(g,p,k)
	var here:String=g.campaign.location
	if here=="pool":g.button(p,"Sit with Madam Eva" if not g.flag("reading") else "Review the reading",g.DM.Talk.eva.bind(g))
	if here=="berez":g.adventure_choice(p,"Explore areas",rooms.bind(g))
	if intro(g) and here in ["road","gates","forest","river"]:
		var dest={"road":"gates","gates":"forest","forest":"river","river":"village"}[here]
		g.adventure_choice(p,"Follow the cries   /   "+g.active_module().locations[dest].name,g.go_room.bind(dest))
	elif g.current_node().events.is_empty() and not g.Routes.active(g):g.adventure_choice(p,"Look for the way onward",travel.bind(g))
	
	for e in g.current_node().events:
		if local_event(g,e):option(g,p,e)
	rewards(g,p)
static func rewards(g,p,room=""):
	if g.Routes.active(g):room=g.Routes.current(g)
	Cards.offer(g,p,room)
	if g.campaign.location=="castle" and g.flag("brazier") and room=="K78":
		g.button(p,"Step through the yellow flame",g.Routes.step.bind(g,"K86"))
static func local_event(g,e):
	return not g.Routes.active(g) or (g.campaign.fate[4] if e.key=="final" else e.room)==g.Routes.current(g)
static func option(g,p,e):
	if not local_event(g,e) or not Story.event_open(g,e.key):return
	if g.flag(e.key):
		if g.DM.Talk.PEOPLE.has(e.key) or e.key=="festival":
			g.Scenes.person(g,p,g.DM.Talk.PEOPLE.get(e.key,"the people in the square"),g.DM.event.bind(g,e))
			return
		if e.key=="doru":
			g.DM.aftermath(g,p)
			g.adventure_choice(p,"Remember the conversation with Donavich",memory.bind(g,e))
		else:g.adventure_choice(p,"Remember   •   "+e.title,memory.bind(g,e))
		return
	var locked:bool=e.req!="" and not g.flag(e.req)
	if e.key=="cult" and g.flag("stairs_open"):locked=false
	if e.key=="final":locked=not g.flag("reading") or not g.flag("relic4")
	var caption:String=g.DM.Observations.title(g,e)
	for r in g.current_node().rooms:
		if r[0]==(g.campaign.fate[4] if e.key=="final" else e.room):caption=g.DM.name_for(r)+"   /   "+g.DM.Observations.title(g,e)
	if e.key=="escape" and not locked:caption="Escape through the front entrance"
	if e.key=="cult" and not locked:caption="Approach the altar and answer the chanting"
	if e.key=="final" and not locked:caption="DANGER • Level 10–12 recommended • "+caption.replace("The lord of Ravenloft","Enter the room from the cards")
	if locked:caption+="   •   "+("Read your prophecy" if e.key=="final" else g.DM.HINTS.get(e.req,"Return later"))
	var action=scene.bind(g,e)
	var speaker=g.DM.Talk.PEOPLE.get(e.key,"the people in the square" if e.key=="festival" else "")
	var b=g.Scenes.person(g,p,speaker,action,caption) if speaker!="" else g.adventure_choice(p,caption,action)
	b.disabled=locked
static func memory(g,e):
	var p=g.Scenes.sheet(g,e.title)
	for i in e.acts.size():
		if g.flag(e.key+"_"+str(i)):g.label(p,"You   •   "+e.acts[i][0],17,g.DM.GOLD)
	g.label(p,g.campaign.deeds.get(e.key,""),18)
	g.adventure_choice(p,"Return",events.bind(g))
static func scene(g,e):
	if not local_event(g,e) or not Story.event_open(g,e.key):return
	if e.key=="coffin" and not preload("res://ravenloft_finale.gd").gate(g):return
	if e.key=="final" and (not g.flag("reading") or not g.flag("relic4")):return
	g.DM.event(g,e)
static func resolve(g,e,i:int):
	if not local_event(g,e) or not Story.event_open(g,e.key):return
	if g.flag(e.key) or g.campaign.has("pending_scene") or g.campaign.has("last_exchange"):return
	if e.key=="coffin" and not preload("res://ravenloft_finale.gd").gate(g):return
	var action:Array=e.acts[i]
	if action[2]!="":
		battle(g,action[2])
		return
	var active=g.has_node("Interaction")
	commit(g,e,i)
	if active and e.key!="coffin":
		var response=g.DM.Talk.REPLIES.get(e.key,[])
		var text=g.exploration_message.trim_prefix(e.title+"   •   ")
		g.campaign.last_exchange={"title":e.title,"key":e.key,"choice":action[0],"result":text,"speaker":g.DM.Talk.PEOPLE.get(e.key,"Town Square"),"reply":response[i] if i<response.size() else ""}
		g.exploration_message=""
	g.checkpoint()
	if e.key=="coffin":ending(g)
	elif active:g.DM.Talk.outcome(g)
	else:g.show_exploration()
static func commit(g,e,i:int):
	if g.flag(e.key):return
	g.set_flag(e.key)
	g.set_flag(e.key+"_"+str(i))
	g.Friends.sync(g)
	var result:String=g.DM.V.SCENES[e.key][3+i] if e.acts[i][2]=="" else e.acts[i][1]
	if e.acts[i][2]!="":result=g.DM.V.AFTER.get(e.acts[i][2],result)
	if e.key=="doru" and i==0:g.campaign.flags.erase("door_lifted")
	g.campaign.deeds[e.key]=result
	var reward=g.Progress.deed(g,e)
	if e.key=="children" and i==1:reward+="\nCarry Rose and Thorn to their family crypts beneath the house."
	if e.key=="children":reward+="\nThe dollhouse shows a door in the attic landing. Search the wall there."
	if e.key=="cult":reward+="\nGet back to the entrance hall and find a way through the front door."
	if e.key=="escape":
		g.campaign.erase("inside")
		reward+="\nThe fog breaks. Beyond the crossroads, Madam Eva waits at Tser Pool."
	g.note(e.title+"   •   "+result+reward)
	if e.key=="escape":g.campaign.location="village"
static func victory(g,key:String):
	for e in g.current_node().events:
		for i in e.acts.size():
			if e.acts[i][2]==key:commit(g,e,i)
static func claim(g,i:int):
	if not Cards.Trials.may_take(g,i):return
	g.set_flag("relic"+str(i))
	var bonus=g.Progress.milestone(g,"relic"+str(i))
	g.note(RELICS[i]+" recovered. "+Cards.EFFECTS[i]+bonus)
	g.checkpoint()
	g.show_exploration()
static func ending(g):
	var out:String="The mists part" if g.flag("coffin_0") else "A new darklord"
	if g.flag("gift_0"):out+="   •   Bound to amber"
	if g.flag("sergei_0"):out+="   •   Ireena reunited with Sergei"
	if g.flag("beacon"):out+="   •   The Silver Dragon rests"
	if g.Friends.alive(g,"ismark") and g.flag("ismark") and g.flag("coffin_0"):out+="   •   Ismark returns as burgomaster"
	g.campaign.outcome=out
	g.set_flag("paid")
	g.Friends.sync(g)
	g.note(out)
	g.checkpoint()
	preload("res://epilogue.gd").show(g,0)

static func intro(g):
	return g.campaign.get("house_intro",false) and not g.flag("escape")
static func skip_intro(g):
	g.campaign.house_intro=false
	g.note("The road opens. Death House remains available in the village.")
	g.checkpoint()
	g.show_exploration()
static func clue_found(g,id):
	if g.campaign.location!="house" or g.Routes.current(g)!=id:return
	g.set_flag("house_letter" if id=="9" else "doll_door")
	var msg="The fingers come away with the paper. Beneath the smell of old leather you catch a whiff of sealing wax. Strahd’s reply is cruelly brief. The cult offered him everything, and he laughed at them. Then, high overhead, an iron catch snaps back. Dust sifts from the ceiling. You can now trace the hidden stair from the attic." if id=="9" else "A fingernail lifts a sliver of painted wood. Behind it, tiny steps wind down through every floor. A latch clicks out on the attic landing."
	g.note(msg+" Search the wall on the attic landing.")
	g.checkpoint()
	g.show_exploration()
static func stairs(g):
	if g.campaign.location!="house" or g.Routes.current(g)!="16" or not clue(g) or g.flag("stairs_open"):return
	g.set_flag("stairs_open")
	g.note("Your palm finds a seam in the plaster. The wall swings inward. A narrow stair winds down into the dark."+g.Progress.milestone(g,"stairs",2))
	g.checkpoint()
	g.show_exploration()
static func clue(g):
	return g.flag("children") or g.flag("house_letter") or g.flag("doll_door")

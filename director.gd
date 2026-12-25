extends RefCounted
const Observations=preload("res://room_scenes.gd")
const V=preload("res://voices.gd")
const GOLD=Color("#f2ce8f")
const FACES={"ismark":[44,48,1,41,41],"mary":[45,1,49,47,41],"burial":[46,1,55,45,42],"doru":[48,5,1,40,40],"son":[48,46,6,40,38],"children":[213,5,14,40,44],"huts":[229,7,1,36,35],"ez":[231,49,0,43,41],"rahadin":[238,56,4,34,33],"final":[225,11,5,69,59],"rictavio":[239,39,2,25,48],"prisoners":[205,52,2,35,32],"N7":[119,51,1,40,33],"N1":[99,4,0,37,37]}
const HINTS={"ismark":"Find Ismark at the tavern","children":"Listen to the children upstairs","cult":"Find the source of the chanting","mary":"Speak with Mary in the village","final":"Find the count first","skull":"Find what was taken to the hall of bones","burial":"Help Ireena bury her father","flame":"Cross the green fire","towerdoor":"Open the iron door","vats":"Secure the wine vats","lich":"Meet the librarian","ritual":"Visit the circle first"}

static func speak(g,p,key:String,words:String):
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",16)
	p.add_child(row)
	if FACES.has(key):
		var f:Array=FACES[key]
		var crop:=AtlasTexture.new()
		crop.atlas=g.Raven.page(f[0])
		var scale2:=crop.atlas.get_size()*0.01
		crop.region=Rect2(Vector2(f[1],f[2])*scale2,Vector2(f[3],f[4])*scale2)
		var face:=TextureRect.new()
		face.texture=crop
		face.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		face.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		face.custom_minimum_size=Vector2(132,148)
		face.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
		row.add_child(face)
	g.label(row,words,18)

const Talk=preload("res://dialogue.gd")
static func topic(g,p,lines:Array):
	Talk.ask(g,p,lines)

static func locked(g):
	return g.campaign.has("pending_scene") or g.campaign.has("engaged") or g.campaign.has("camp_watch")

static func arrival(g):
	if g.campaign.has("room_arrival") and not locked(g):
		if preload("res://room_arrival.gd").resume(g):return true
	if g.campaign.has("last_exchange"):return false
	if g.campaign.has("camp_watch"):
		g.Camp.Night.install(g)
		if not g.campaign.has("pending_scene") and not g.campaign.has("engaged"):
			g.Camp.Night.show(g)
			return true
	if locked(g):
		var pending=g.campaign.get("pending_scene",g.campaign.get("engaged",[]))
		g.reset_ui()
		intro(g,pending[0],pending[1])
		return true
	return g.driver().arrival(g)

static func expedition_arrival(g):
	var loc=g.campaign.location
	if loc=="betrayal" and g.flag("flame_clear"):
		g.go_room("after_flame")
		return true
	var key=g.active_module().get("forced",{}).get(loc,"")
	if key=="" or g.flag(key+"_clear"):return false
	var text=OUTBREAK[key]
	if key=="cellar":
		var checks=[]
		if not g.flag("rat_check") and not g.flag("rats_spotted"):
			g.set_flag("rat_check")
			for h in g.adventure_members():
				if h.hp<=0 or h.get("dead",false):continue
				var roll=g.rng.randi_range(1,20)
				var mod=g.skill_modifier(h,"Perception")
				checks.append("%s [%d] %+d = %d"%[h.name,roll,mod,roll+mod])
				preload("res://adventure_roll.gd").notify_roll(g,{"hero":h.name,"skill":"Perception","die":roll,"bonus":mod,"dc":10,"passed":roll+mod>=10,"message":"You spot the approaching rats." if roll+mod>=10 else "This hero does not spot the rats; another companion may warn the company."})
				if roll+mod>=10:g.set_flag("rats_spotted")
		text="As the third pair of boots touches the cellar floor, a barrel rolls across the aisle. "+text
		text+="\n\n"+("You see them coming. Roll normally." if g.flag("rats_spotted") else "Caught off guard. The rats have Advantage on initiative.")
		if checks:text+="\nPerception DC 10   •   "+", ".join(checks)
	if key=="lab":text="A charred rat crunches underfoot. A thread of burning silk settles on your shoulder. "+text
	g.reset_ui()
	erupt(g,key,text)
	return true

static func ambush(g,id):
	if id in ["Q25","Crypt 31"]:return false
	if g.campaign.location in g.Routes.Depths.SITES:return g.Routes.Depths.ambush(g,id)
	if g.campaign.location=="house" and (id=="3" or id in Observations.CONDITIONAL):return false
	var key="room_"+id
	if g.flag("arrival/bypassed/"+key):return false
	if not g.active_module().encounters.has(key) or g.flag(key+"_clear"):return false
	g.reset_ui()
	var sign=sign_at(id)
	erupt(g,key,sign[0]+"\n\n"+sign[1])
	return true

static func intro(g,key:String,text:String):
	var title=g.current_node().name
	if key==g.Camp.Night.ENCOUNTER:title="Night watch   /   "+title
	if not g.world_mode() and key.begins_with("room_") and g.current_node().has("rooms"):
		for r in g.current_node().rooms:
			if r[0]==key.trim_prefix("room_"):title=name_for(r)
	if g.world_mode() or key.begins_with("ward_") or key=="hunter_trail":title=g.active_module().encounters[key].name
	var p=g.Scenes.sheet(g,title,false)
	if g.active_module().encounters.get(key,{}).has("intro_music"):g.sound.change(g.active_module().encounters[key].intro_music)
	var box=g.book_frame(p,Color("#67262a"))
	g.label(box,text,18,Color("#ffe4ce"))
	var fresh=not g.campaign.has("pending_scene") and not g.campaign.has("engaged")
	g.campaign.pending_scene=[key,text]
	if fresh:g.Journeys.capture_before_combat(g,key)
	g.checkpoint()
	var button=g.button(p.get_parent().get_parent(),"COMBAT - ROLL INITIATIVE",enter.bind(g,key))
	button.custom_minimum_size.y=56
	button.add_theme_font_size_override("font_size",21)
	button.add_theme_color_override("font_color",Color.WHITE)
	g.color_action(button,Color("#a32632"))
	button.grab_focus()
	if g.campaign.get("withdraw_available",false):
		g.button(p.get_parent().get_parent(),"Back away from the encounter",g.Journeys.withdraw.bind(g,key))

static func enter(g,key:String):
	if g.campaign.get("pending_scene",[""])[0]!=key:return
	g.Journeys.capture_before_combat(g,key)
	g.campaign.engaged=g.campaign.pending_scene
	g.campaign.erase("pending_scene")
	var msg=g.current_node().name+"  •  "+g.campaign.engaged[1]
	if msg not in g.campaign.journal:g.campaign.journal.append(msg)
	g.campaign.erase("lead")
	g.checkpoint()
	g.launch_module_encounter(key)

const OUTBREAK={
"cellar":"The rack tips toward you. A rat as long as your arm rolls clear of the falling casks. A second leaps onto the first barrel, then six more pour between the staves.",
"well":"The chain jerks. A jointed body coils over the lip of the well, then another. A third drops from the bucket, legs scrabbling at your boots.",
"lab":"A thread catches your sleeve. The ceiling folds down on eight black legs and a gout of flame curls across the flagstones. The ward circles flare underfoot.",
"store":"The rat arches its back. Bottles fall as its shoulders push the shelves apart. It turns on you with blue foam running from its jaws.",
"ambush":"You vault the hurdle. The fallen shepherd rolls beneath it as a sharp bark splits the flock. Wolves turn from the sheep and close around you. Get the shepherds out.",
"bait":"The sheep press against your legs. One grey head rises above the corn, then another by the barn. A whistle from behind the fence sets them running.",
"owlbear":"A talon rakes a white scar into the tree beside your head. The owlbear wheels on its good leg and charges down the slope.",
"pack":"A sentry strikes the alarm cord. The hollow fills with snarls as the guardians pour out between you and the pups.",
"flame":"Bolt calls for the young to run. Flame turns toward him, jaws glowing like the heart of a forge. Armoured wolves rush between you and the exit."}

static func erupt(g,key:String,text:=""):
	if text=="":text=OUTBREAK.get(key,"A shape breaks from cover and lunges at you.")
	g.campaign.lead=text
	intro(g,key,text)

static func local(g,p,point:Array):
	var key:String=point[0] if g.active_module().points.has(g.campaign.location) else g.campaign.location
	var lines:Array=V.LOCAL.get(key,[])
	if lines.is_empty():return
	var context=g.SceneScroll.local(g,key,lines[0])
	g.SceneScroll.mount(g,p,g.current_node().name,context)
	if (key=="Four panels" and g.flag("mosaic_safe")) or (key=="Barrel stacks" and g.flag("cellar_clear")):return
	topic(g,p,lines)
	if key=="Glowkindle" and not g.flag("accepted"):g.label(p,"He nods at the hatch. “Twenty-five gold apiece if you find out what got in and make it safe for the crew to work again.”",17,GOLD)
	if key=="Innkeeper":g.adventure_choice(p,"Ask for beds for the night",lodging.bind(g))
	if key=="parley" and g.flag("bell"):g.label(p,"Bolt sniffs the bell. “That sound carried all the way to the water.”",17,GOLD)

static func event(g,e):
	if not preload("res://story_threads.gd").event_open(g,e.key):return
	if Talk.PEOPLE.has(e.key) or e.key=="festival":
		preload("res://conversation.gd").start(g,{"kind":"event","key":e.key})
		return
	if g.flag(e.key):return
	var p=g.Scenes.sheet(g,Observations.title(g,e))
	g.remember_view("event",e.key)
	var lines:Array=V.SCENES[e.key]
	var place:String=g.current_node().name
	for r in g.current_node().rooms:
		if r[0]==(g.campaign.fate[4] if e.key=="final" else e.room):place+="   /   "+name_for(r)
	var detail=g.SceneScroll.paragraph(lines[0],g.SceneScroll.A.ACTIONS.get(e.key,""))
	g.SceneScroll.mount(g,p,place,detail,false,e.key)
	if e.key=="doru":g.label(p,"The priest notices you listening. “Donavich. I’m the priest here. That voice you hear is my son’s.”",17,GOLD)
	if e.key=="ismark":g.label(p,"“It’s Ireena, my sister. The count has marked her. I need someone I can trust to get her out of this village.”",17,GOLD)
	if e.key=="burial" and g.flag("offered_help"):g.label(p,"Ireena recognises you from the house. “You came back. Thank you.”",17,GOLD)
	topic(g,p,lines)
	g.SpellsInScene.offer(g,p,"event:"+e.key,event.bind(g,e),e)
	if e.key=="doru":
		topic(g,p,["","“How long have you known Ireena?”","“Since Kolyan brought her home from the woods. She was a little thing. No name, no memory of where she came from. He loved her just the same as Ismark.”"])
		topic(g,p,["","“What do the villagers fear at midnight?”","“Watch the graves. Every night the ones who tried to free this place walk the castle road again. I used to watch for my boy.”"])
		topic(g,p,["","“Is there somewhere safer for Ireena?”","“Try the abbey above Krezk. Vallaki is nearer. Before you go, bring her father here at dawn. I can still do that much.”"])
		g.adventure_choice(p,"Follow the cries to the chained trapdoor",hatch.bind(g,e))
		g.adventure_choice(p,"Leave the door barred and promise to seek a cure",g.Raven.resolve.bind(g,e,0))
	elif g.Raven.PROMPTS.has(e.key):
		var q:Array=g.Raven.PROMPTS[e.key]
		g.label(p,q[0],17)
		var answer:=LineEdit.new()
		answer.placeholder_text="Speak your answer"
		p.add_child(answer)
		var hint=g.label(p,"",16)
		g.adventure_choice(p,"Try it",func():
			if answer.text.strip_edges().to_lower()==q[1]:g.Raven.resolve(g,e,0)
			else:hint.text="A catch rattles, then slips back. Look more closely at the inscription.")
	else:
		if e.acts.size()>1:g.label(p,"Choose your response  •  This decision stands",14,GOLD)
		for i in e.acts.size():g.adventure_choice(p,e.acts[i][0],g.Raven.resolve.bind(g,e,i))
	g.adventure_choice(p,"Return to the area",g.Raven.events.bind(g))

static func hatch(g,e):
	var p=g.Scenes.sheet(g,"Church   /   The trapdoor")
	g.remember_view("hatch","")
	g.label(p,"A chain runs through an iron ring in the swollen door. Donavich catches your wrist. “I lost the key. I’ve thanked the Morninglord for that every day since.” Below you a young man whispers, “Is someone there?”",18)
	topic(g,p,["","“Doru, can you hear us?”","“All four of you. I can hear it going round and round under your skin.” He scrapes a nail against the boards. “Please, tell Father I’m sorry.”"])
	g.SpellsInScene.offer(g,p,"hatch",hatch.bind(g,e),e)
	if g.flag("door_lifted"):g.adventure_choice(p,"Go down together",below.bind(g,e))
	else:
		g.label(p,"The staple is loose enough to pry free. Who will lift the waterlogged door?",16,GOLD)
		for h in g.adventure_members():
			g.adventure_choice(p,"%s   •   Strength  %+d"%[h.name,g.mod(h.stats[0])],lift.bind(g,e,h)).disabled=h.hp<=0
	g.adventure_choice(p,"Step away and speak to Donavich",event.bind(g,e))

static func lift(g,e,h):
	var d:int=g.rng.randi_range(1,20)
	var b:int=g.mod(h.stats[0])
	await preload("res://adventure_roll.gd").wait_result(g,{"hero":h.name,"skill":"Strength","die":d,"bonus":b,"dc":12,"passed":d+b>=12,"message":"The swollen door will open." if d+b>=12 else "The door drops back. A second pair of hands and a lever can open it; you can also step away."})
	if d+b<12:
		var p=g.Scenes.sheet(g,"The chain falls away")
		g.label(p,"%s   •   Strength   %d %+d   /   DC 12"%[h.name,d,b],16,GOLD)
		g.label(p,"The door lifts a finger’s width and drops. Inside the gap you see a flight of steps. A second pair of hands and a lever should do it.",18)
		g.adventure_choice(p,"Work together with a broken pew as a lever",opened.bind(g,e))
		g.adventure_choice(p,"Let the priest replace the chain",event.bind(g,e))
	else:opened(g,e,h.name+" heaves the swollen door open.   (Strength %d)"%(d+b))

static func opened(g,e,message:="The pew bends, then the frame gives."):
	g.set_flag("door_lifted")
	g.checkpoint()
	var p=g.Scenes.sheet(g,"Beneath the church")
	g.label(p,message+" The crying stops at once. Fifteen feet of wooden stairs descend into a room of damp earth. Donavich presses himself against the wall to let you pass.",18)
	g.adventure_choice(p,"Take a light and descend together",below.bind(g,e))
	g.adventure_choice(p,"Shut it again and help Donavich secure the chain",g.Raven.resolve.bind(g,e,0))

static func below(g,e):
	preload("res://conversation.gd").start(g,{"kind":"special","key":"son"})

static func legacy_below(g,e):
	var p=g.Scenes.sheet(g,"The undercroft   /   Doru")
	g.remember_view("below","")
	speak(g,p,"son","Cold clay sticks to your boots. Candlelight slips between the floorboards above. A young man in a ruined shirt edges behind a rotten post. His gums have drawn back from very long teeth. When you step forward together he retreats. “Leave me a way out. Please.”")
	topic(g,p,["","“What happened at the castle?”","“A wizard said we could take it. The others fell. I came home.” He hides his mouth in his sleeve. “Every night I hear my father asking for me back. I’m right here.”"])
	g.adventure_choice(p,"Stay together and retreat, then lower the door",g.Raven.resolve.bind(g,e,0))
	g.adventure_choice(p,"Spread out and cut off his path to the stairs",g.Raven.resolve.bind(g,e,1))
	g.adventure_choice(p,"Climb back up to speak with his father",event.bind(g,e))

static func bildrath(g):
	preload("res://conversation.gd").start(g,{"kind":"special","key":"bildrath"})

static func legacy_bildrath(g):
	var p=g.Scenes.sheet(g,"Bildrath’s Mercantile")
	g.remember_view("merchant","")
	g.button(p.get_parent().get_parent().get_child(0),"GM guide",g.Raven.book.bind(g,44))
	g.label(p,"A bell rings behind the curtain. Bildrath puts a thumb on the page of his account book. Bundles of rope and waxed goods fill the shop, each tied with the same red string. “Shut the door before you let all the heat into the square.”",18)
	topic(g,p,["","“Ten times the usual price?”","“My stock comes on Vistani wagons. Some months I see two. Some months I see none. You’re welcome to try my competitor.” He points at a row of boarded windows."])
	topic(g,p,["","“Could we sleep in the storeroom?”","“No beds. No guests. Try the big house at the south end. They’re always short of hands there.”"])
	if not g.flag("shop_talk"):
		g.adventure_choice(p,"“We’re helping the village. Tell us who else comes through.”   •   Persuasion",speaker.bind(g,"Persuasion"))
		g.adventure_choice(p,"Lean across the counter and demand a fair price   •   Intimidation",speaker.bind(g,"Intimidation"))
	else:
		g.label(p,g.campaign.get("shop_reply",""),17,GOLD)
		if g.flag("nephew"):
			topic(g,p,["","“What do they call you?”","“Parpol. Everybody calls me Parriwimple. Uncle says I can’t go adventuring. Would you mind taking a step back? I don’t want anyone to get hurt.”"])
	g.adventure_choice(p,"Show us the goods",g.Raven.shop.bind(g))

static func speaker(g,skill:String):
	var p=g.Scenes.sheet(g,"Who speaks for the party?")
	g.SpellsInScene.aid(g,p,skill,speaker.bind(g,skill))
	for h in g.adventure_members():
		g.adventure_choice(p,"%s   •   %s %+d"%[h.name,skill,g.skill_modifier(h,skill)],speak_for.bind(g,h,skill)).disabled=h.hp<=0
	g.adventure_choice(p,"Let it go",bildrath.bind(g))

static func speak_for(g,h,skill:String):
	if g.flag("shop_talk"):return
	var die:int=g.ExtendedSpecies.check_roll(g,h,skill).die
	var bonus:int=g.skill_modifier(h,skill)+g.SpellsInScene.consume(g,skill)
	var ok:bool=die+bonus>=13
	var reply:String
	if skill=="Persuasion":
		reply="He turns the book around. “The folk at Tser Pool know the roads. Ask for Madam Eva. Here, copy the turn before the falls.” He lets you sketch a shortcut." if ok else "“I keep accounts, not names.” He pulls the ledger back behind the counter."
	else:
		reply="“Parriwimple!” A stockboy built like an ox steps from behind a curtain. "
		reply+=("Bildrath swallows. “All right. The last wagon brought a letter for the burgomaster. The seal was the count’s.”" if ok else "The young man quietly lifts the counter back into place. “Uncle said those are the prices.”")
	await preload("res://adventure_roll.gd").wait_result(g,{"hero":h.name,"skill":skill,"die":die,"bonus":bonus,"dc":13,"passed":ok,"message":reply})
	if skill=="Persuasion" and ok:g.set_flag("pool_route")
	elif skill!="Persuasion":g.set_flag("nephew")
	g.set_flag("shop_talk")
	g.campaign.shop_reply="%s   •   %d %+d vs 13\n%s"%[h.name,die,bonus,reply]
	g.note("Bildrath   •   "+reply)
	g.exploration_message=""
	g.checkpoint()
	var p=g.Scenes.sheet(g,"Bildrath’s Mercantile")
	Talk.exchange(g,p,"Bildrath",g.campaign.shop_reply)
	g.adventure_choice(p,"Continue",bildrath.bind(g))

static func stock(g)->Dictionary:
	if not g.home_shop and g.campaign.get("module")=="strahd" and g.campaign.location=="village":
		return g.Trade.stock(g,{"Torch":0.1,"Ration":5,"Rope":10,"Crowbar":20,"Lantern":50,"Oil":1,"Healer’s kit":50,"Chalk":0.1,"Tinderbox":5})
	return g.Trade.stock(g,g.SHOP_STOCK)

const ROOMS={
"E2":["Arik sets four glasses on the counter, then looks at you expectantly. Three women by the door have stopped talking. Behind them a young man has kept a table free.","“What’s good here?”","“Wine. A copper the glass.” He goes back to polishing. One of the women gives you a look of dry amusement. “That’s the longest speech he’s made all week.”"],
"E4":["A voice behind the barricade asks what you want. When you mention Ismark, a young woman opens the door the width of a chain. Beyond her a coffin rests on two chairs.","“Ireena, what happened here?”","“Wolves. Every night for weeks. Father’s heart gave out three days ago. They haven’t been back once.” She unhooks the chain. “Will you help us carry him to Father Donavich at the church? He needs a proper burial in the cemetery. Nobody else will come.”"],
"E5":["Rain patters on the broken pews. Somebody has arranged little cups under the leaks. In the chancel a priest is praying so hard he hasn’t heard you come in."],
"E6":["Fresh earth spills from a grave dug beside the church. A second shovel lies across the opening. The wooden handle is still wet from somebody’s hands."],
"E7":["Two small faces stare out of an attic window. At street level the same two faces look up at you. The boy is holding a stuffed doll by one button eye."],
"N1":["Father Lucian is stacking blankets for tonight’s congregation. A young man with a shovel watches him from the vestry.","“Why do they sleep in the church?”","“The people trust the bones of Saint Andral more than the baron’s gates.” He lowers his voice. “Somebody took them. Ask the coffin maker what he paid Milivoj for.”"],
"N2":["A wave of warm air, beet soup and damp wool meets you at the door. Urwin sets four spoons down without asking. “Bread comes with it. Will you be staying?”","“Where does the wine come from?”","“My father’s place. We don’t talk much, but he’s never missed a delivery before. If you can get that wagon here I’ll always have room for you.”"],
"N3":["A servant with an armful of half-painted signs leans out. “Here to volunteer? His lordship likes the letters large enough to be read from the stocks.”","“What happens if we decline?”","“Then it’s best to be seen enjoying the festival. At least until the guard changes.”"],
"N4":["A servant holds the door while a woman in mourning tastes her tea. “Before you ask, yes, I know what the baron says about me.”","“What would you do in his place?”","“Leave the people free to be miserable.” Lady Wachter smiles into her cup. “I find they are quite grateful for that.”"],
"N5":["The stockyard smells of oats and lamp oil. A pair of merchants are trying to unload a cart without going near the painted wagon in the corner.","“What’s in the wagon?”","“Ask the man with the big hat. And if he says it’s empty, ask him who ate that haunch of venison.”"],
"N7":["A little bell jingles on a monkey’s collar. A bearded man raises a wooden puppet in greeting. “Welcome, friends, to the workshop of Gadof Blinsky!”","“Who orders these dolls?”","“The big man with the terrible arm. He asks for the same red-haired girl every time. I’ve never seen her in my life.”"],
"N9":["A man has been riding his horse in circles through the mud. When he sees you he holds out a little red scarf. “Have you passed a girl on the lake road?”","“What’s her name?”","“Arabelle. If you find her, tell her her father isn’t angry anymore. Tell her anything that brings her home.”"],
"S3":["A farmer looks up from splitting wood. Behind him a child drags the smallest pieces into a cottage.","“Who feeds all these people?”","“We do. Every household plants its own plot. I’ve got room by the stove if you can split the rest of that pile.”"],
"W2":["The loading ramp has been scored by an iron wheel. A man is holding the horses still with a low, steady tune.","“Can we take a wagon?”","“When the vats are safe, ask Davian. Until then there’s nobody to drive one.”"],
"V1":["A painted wagon stands alone in the mud. The steps have been folded up. A fine wire runs beneath the latch and disappears inside.","Trace the wire without pulling it","It trembles at the lightest brush. There is a sharp mineral smell in the crack of the door. You ease your hands away."]
}
const CRYPTS=["A passage bends behind the slab. Cold wind flows out at ankle height.","Painted imps offer bouquets above the court painter. A little box lies beneath his hand.","Lady Isolde’s imports have outlasted every country named on the labels.","Prince Ariel’s epitaph gives his weight more prominence than his title.","Crockery crunches under your boot around the resting place of Artank Swilovich.","Someone has underlined the promise that Saint Markovia will stay dead.","The door lies face down. A sour smell rises from the dust around Endorovich.","A feast in bright thread covers the back wall of the duchess’s tomb.","Tiny bells hang from the motley of Pidlwick, the duchess’s fool.","The jeweller has had to carve Sir Lee’s rings into the lid itself.","Tasha Petrovna’s name is picked out in little rays of sunlight.","Three stone faces look down on King Troisky’s bier.","Katsky’s dates have been chiseled out and written again in the wrong order.","A whole family is named here. Something scrapes beneath the stone.","One word above the latch bears the same angular letters as the name Khazan.","Little offerings crowd the threshold of an actor’s tomb.","An admiral’s pride and joy fills the chamber. You wonder how it was ever brought inside.","The door has been set carefully aside. The fresh inscription reads Ireena Kolyana, Wife.","Artimus built this keep. His epitaph invites you to look around at his monument.","A single word follows Sasha Ivliskova’s name. Wife.","Patrina’s name is barely visible beneath a veil of dust. A sigh seeps through the join.","A gilt border winds twice around Sir Erik’s monument.","The chamber stands empty. The floor dust ends in a perfectly straight line.","Stone hounds strain against their leashes beside the winter racing champion.","A stone scroll names the first counsellor of King Barov.","Shelves of crumbling knowledge surround a man who refused to be buried with gold.","The door has gone. Fine white threads cross the opening.","A cook’s cap crowns the stone likeness of Bascal.","Baron Eisglaze’s seal has split down the middle. The stone around it feels unusually cold.","You hear a flutter of wings somewhere above the high priest’s inscription.","Someone has counted the coins on this stone with a sharp point.","A slab without a name fits the wall so tightly you cannot find the join.","A sword and a pair of tangled feet illustrate the end of Sir Klutz.","King Dostron’s carved crown casts two horns of shadow.","Someone has added a final joke beneath the trickster’s epitaph. The punchline has worn away.","Deep claw marks have erased the occupant’s name.","An ordinary wizard, according to the inscription. The letters move a little when you blink.","A hunting horn curls around the general’s name. Far off you hear dogs.","Heat leaks around the huge slab that bears the name of the count’s horse.","The words Last of the Line leave a great deal of empty stone beneath them."]
const DETAILS=[
["stair|shaft|landing|tower","Cold air rises in short breaths. You listen to your own footfalls climbing away long after you have stopped."],
["chapel|shrine|altar|church|tomb|crypt|grave","Old wax has run into the cracks. Somebody has carefully relit one wick among dozens of cold stubs."],
["kitchen|dining|pantry|feast","Something has been taking crumbs from the corners. A tiny trail cuts across the old grease."],
["bed|quarters|guest|chamber|nursery","A little hollow in the dust marks the spot where someone has put down a lamp night after night."],
["library|study|office|scroll|book","The air smells of paste and dry leather. A page shifts in a draft too faint to feel on your face."],
["hall|corridor|entry|entrance|passage|door|gate","Sound travels oddly here. A quiet word at one end comes back as a whisper beside the last person in line."],
["garden|yard|roof|bridge|trail|overlook|balcony","The wind shifts. For an instant the mist opens like a curtain, then folds over the view again."],
["cellar|cave|prison|dungeon|tunnel","Water ticks into a shallow pool. There is a second rhythm beneath it, too irregular to be another drip."]]
static func room_text(g,r:Array)->String:
	if g.campaign.location in g.Routes.Depths.SITES:return r[3]
	var k:String=r[0]
	var changed=preload("res://npc_consequences.gd").scene(g,k)
	if changed!="":return changed
	var observed=Observations.describe(g,k)
	if observed!="":return observed
	if V.ROOMS.has(k):return V.ROOMS[k]
	if ROOMS.has(k):return ROOMS[k][0]
	if k.begins_with("Crypt "):return CRYPTS[int(k.trim_prefix("Crypt "))-1]
	for group in DETAILS:
		for term in group[0].split("|"):
			if term in r[1].to_lower():return group[1]
	return "The light travels over the floor and up the walls. For a moment your companions fall quiet to listen."

static func room_extra(g,p,r):
	var k:String=r[0]
	if k=="E1":return
	g.SceneScroll.mount(g,p,g.current_node().name,g.SceneScroll.room(g,r),false,{"E2":"ismark","E3":"mary","E4":"burial","E5":"doru"}.get(k,k))
	if preload("res://dialogue_catalog.gd").ROOM_NAMES.has(k):
		g.Scenes.person(g,p,preload("res://dialogue_catalog.gd").ROOM_NAMES[k],preload("res://conversation.gd").start.bind(g,{"kind":"room","key":k}))
	elif ROOMS.has(k):topic(g,p,ROOMS[k])
	if k=="E7":g.adventure_choice(p,"Walk up to the children",g.go_room.bind("house"))
	if k in ["E2","N2","S3"]:g.adventure_choice(p,"Listen for rumors beyond the roads",preload("res://overworld/landmarks.gd").rumor.bind(g))
	if k in ["N2","S3"]:g.adventure_choice(p,"Ask about a place to sleep",lodging.bind(g))
	
	if k=="E6":g.label(p,"The graves lie quiet. If you stay overnight in the village, keep an eye on the churchyard.",16,GOLD)
	if k=="E2" and not g.flag("glass"):
		g.adventure_choice(p,"Buy a glass of wine   •   1 cp",drink.bind(g,r)).disabled=g.party_gold<0.01
	if k=="E2" and g.flag("glass"):g.label(p,"Arik puts down a glass of thin red wine. One of the owners leans over. “For questions, try the man at the back.”",16,GOLD)

static func drink(g,r):
	if g.flag("glass"):return
	g.party_gold=snappedf(g.party_gold-0.01,0.01)
	g.set_flag("glass")
	g.checkpoint()
	g.Raven.room(g,r)

static func coffin(g):
	g.set_flag("offered_help")
	g.checkpoint()
	var p=g.Scenes.sheet(g,"Ireena Kolyana")
	speak(g,p,"burial","“Thank you. I couldn’t leave him here alone. Ismark is at the Blood of the Vine. We’ll need him to carry the other end.”")
	for e in g.current_node().events:
		if e.key==("burial" if g.flag("ismark") else "ismark"):g.Raven.option(g,p,e)

static func aftermath(g,p):
	g.label(p,"Donavich is on his knees beside the open trapdoor. He has put his coat around his son. For the first time in a year the church is silent." if g.flag("doru_1") else "The chain is back in place. Donavich sits on the steps, murmuring a prayer. From below, Doru finishes the last line with him.",17,GOLD)

static func cost(g)->float:
	if g.campaign.module=="strahd" and g.campaign.location=="vallaki" and not g.flag("wine_1"):return 0.5*g.adventure_members().size()
	return 0.0

static func lodging(g):
	if locked(g) or not g.overnight_safe():return
	if g.world_mode() or g.Camp.Night.exposed(g) or not g.Shelter.Refuges.row(g).is_empty() or g.campaign.location in ["tower","mountain","manor"]:
		g.Camp.show(g)
		return
	var loc:String=g.campaign.location
	var rooms:Dictionary={
	"village":["The burgomaster’s house","Ismark draws the shutters and pushes the dining table against the door. “There are blankets in the press. If you hear a voice outside, wake me before you answer.”"],
	"vallaki":["Blue Water Inn","Urwin sets out bread and beet soup. “Two rooms under the eaves. We bar the shutters at dusk.”"],
	"krezk":["A cottage by the gate","You split a stack of firewood in exchange for a dry corner. The farmer hangs your cloaks by the stove and draws a heavy bolt."],
	"pool":["The wagons at Tser Pool","A woman shifts a kettle aside to make room for your bedrolls. “First watch is ours. If the music stops, listen.”"],
	"wines":["The loft","The Martikovs spread old sacks across the hay. Below you, the horses settle at last."]}
	if g.campaign.module=="strahd" and loc=="village" and not g.flag("ismark"):
		rooms[loc]=["A room above the tavern","The barkeep lights a stub of candle and shows you to a room with a view of the churchyard."]
	if g.campaign.module=="welton" and loc=="farm":rooms[loc]=["Westly’s barn","The farmer clears a space in the hayloft. Below you, a sheepdog makes a slow circuit of the pens before curling up under the ladder."]
	elif g.campaign.module=="welton":rooms[loc]=["The Shepherd’s Crook","The innkeeper turns down four beds beneath the eaves. “Council’s paying. If you hear bells in the night, give us a shout.”"]
	if g.campaign.module=="brew":rooms[loc]=["The loft by the kiln","The crew make room on the clean straw. “We’ll mind the hatch. Wake us if you hear that knocking again.”"]
	var pair:Array=rooms.get(loc,["Shelter off the road","You choose a patch of dry earth out of sight of the road. One of you keeps watch while the others unroll their blankets."])
	var p=g.Scenes.sheet(g,pair[0])
	g.label(p,pair[1],18)
	var price=cost(g)
	if price>0:g.label(p,"Four beds   •   1 ep each   •   %.2f GP in all"%price,16,GOLD)
	elif loc=="vallaki":g.label(p,"“After the wine you brought us? Put that purse away.”",16,GOLD)
	g.adventure_choice(p,"Settle in and prepare for tomorrow",g.Camp.show.bind(g)).disabled=g.party_gold<price
	if price>0:g.adventure_choice(p,"Take a free pallet at St. Andral’s with the congregation",pallet.bind(g))
	if g.campaign.module=="strahd" and loc in ["village","vallaki","krezk","pool"]:g.label(p,"You have shelter tonight. The party can sleep in shifts.",15)

static func pallet(g):
	g.campaign.free_bed=true
	g.Camp.show(g)

static func clue(g,p,key):
	var lines={"road":"The driver’s story makes a little more sense now.","brewery":"Nell’s name has been scraped off with a knife. The foreman keeps looking over at you.","cellar":"With the racks secure you can hear each animal moving.","mosaic":"Try the pictures in the order of the rhyme.","well":"You can keep the chain well away from the lining now.","lab":"The next knock comes from the rafters, not the pipe.","store":"Fold the receipt inside your report. Someone at the guild will want to see this.","west_road":"The tracks sink deep where the shepherds turned to help one another.","village":"A farmer quietly moves closer to read the figures.","inn":"The paper has been folded three times to fit a very small pocket.","farm":"The shepherd offers a grateful nod. The ewes begin to settle.","woods":"For a moment you have the strange feeling that someone has just made up their mind about you.","den":"The nearest sentry keeps its back to you. The cord no longer rattles.","caverns":"You could draw this line again in the council chamber."}
	g.label(p,lines.get(key,""),16,GOLD)

static func after(g,key:String,result:String)->String:
	var scenes={"cellar":"The last barrel rocks to a stop. In the unexpected quiet, a draught through the broken wall brings a smell of hot metal. You can reach the opening now.","well":"A last ripple spreads across the water. The rope hangs still. The table and the gap in the shaft are within reach.","lab":"Blue fire gutters along the copper pipes. Where the web has burned through, a door to the storeroom hangs crookedly on one hinge.","store":"Glass crunches underfoot. Several bottles have survived on the high shelf. The workers upstairs will want to know what made the rats grow.","ambush":"The surviving sheep crowd the roadside. A shepherd offers you his shaking hand and points down the road to Welton.","bait":"The flock slowly settles. Among the churned tracks a single trail leads toward the trees.","owlbear":"Birds begin calling again. The old wounds in the creature’s hide are easier to see now.","flame":"The fire burns low. Bolt is still breathing. The wolves look from him to you, waiting for someone to speak.","pack":"The howling fades. In a side passage a guardian draws the pups behind her. What happens to them is now up to you."}
	if result!="":return result
	if g.world_mode():return "The route is quiet again. You recover your gear."
	if scenes.has(key):return scenes[key]
	if g.campaign.location=="house" and key in Observations.AFTER:return Observations.AFTER[key]
	if key.begins_with("hunt_"):return "The trail falls silent again. You clean the mud from your boots before returning to the rest of the company."
	if not g.rest_safe():return "The echoes fade, but this is no place to stop. Find shelter before you rest."
	return "You wait for the echo to die away. Nobody comes through the door. You have time to tend to the injured and look around "+g.current_node().name+"."

const NAMES={"E7":"House by the gate","K20":"High tower","K32":"Map chamber","K54":"Low attic","K87":"Stone sentinels","V1":"Painted wagon","X27":"Scholar’s room","X35":"Stone chamber","X38":"Marble bedchamber","X39":"Broken doors","Y2":"Burial cairns","O2":"Millstones","31":"Wooden statue","9":"Beyond the bookcase","21":"Narrow stair","26":"Earthen passage","29":"Four-way passage","32":"Low landing","K31":"Gear room","K33":"Dark hall","K35":"High ceiling","K38":"Glittering chamber","K61":"Stone platform","Q4":"Ballroom","Q25":"Long hall","S21":"Old hospital","W15":"Cold passage","X7":"Scroll room","X26":"Narrow recess","X28":"Inner chamber","X29":"Side room"}
static func name_for(r:Array)->String:
	return NAMES.get(r[0],r[1])

# Each pair is a perceptible clue followed by the consequence of investigating it.
const THRESHOLD={
"3":["One of the mounted wolves seems to be watching the suit of armour.","An empty gauntlet closes on your wrist. The armour steps down with the slow care of a man crossing ice."],
"15":["You hear someone humming to the cradle.","A woman rises through the nursery floor. Her lullaby turns to a shriek when your shadow touches the cradle."],
"29":["Four thin trails of disturbed dirt meet under your feet.","Hands break through the earth, dragging gaunt figures up from beneath the floor."],
"31":["One of the shadows seems to be straining against its shackles.","Your light falls full on the chain. The shadow tears free and slides up your arm."],
"34":["The curtains move although the air is quite still.","A rancid breath extinguishes your light. Behind the curtains a grey face splits into a hungry smile."],
"K7":["A fragment of stone clicks against the marble.","The stone shape over the arch unfolds. Its wings fill the doorway as it drops."],
"K15":["The candles cast one more shadow than there are people here.","The extra shadow reaches across the chapel floor and closes its fingers around your ankle."],
"K27":["A visor has turned toward the dais.","Metal feet stamp in salute. The armour advances, the empty visor level with your eyes."],
"K35":["Something silver stretches from the ceiling to your sleeve.","A great spider reels in the line. Your feet slip as the thing comes down to meet you."],
"K47":["In the painting, the count’s eyes have moved toward the armour.","The count’s painted hand rises. Armour crashes down from its stand and marches at his command."],
"K56":["A spoon scrapes against the bottom of the pot.","A woman behind the steam snaps her fingers and the boiling liquid leaps toward your eyes."],
"K65":["Someone is knocking from inside a cupboard.","The latch gives. A corpse in a stained apron spills onto the tiles and catches your leg."],
"K76":["Bubbles rise from the water beneath the iron rings.","A dead hand breaks the surface and grips your belt. A waterlogged face follows it."],
"K84":["The fog parts in a line across the floor.","A dead soldier walks through the mist, blade held low. It knows precisely where you stand."],
"K87":["Rust showers down from one of the sentries.","The guardian turns with a sound like a millstone. Its grip tightens as it bars your path."],
"Q4":["The chandelier dips and swings back into place.","A spider wider than the chandelier descends with it, trailing great ropes of silk."],
"Q13":["The kneeling knight has stopped his prayer.","“No living soul may break our vigil.” The dead knight rises, trailing grave soil across the tiles."],
"Q25":["The footfalls ahead stop when you stop.","A translucent warrior steps through the wall, already halfway through a sweeping cut."],
"X5":["Two sparks glint under the hood of the statue.","A jackal’s face appears above you. A brief, contemptuous word sends a streak of fire down the hall."],
"X9":["A green glow pauses over the lectern.","The lecturer’s skull floats up, wreathed in flames. Its jaws begin the first syllables of a spell."],
"X33":["A handprint appears inside the amber.","The block splits along a human outline. An amber fist shatters the floor beneath your feet."],
"X40":["The coins nearest the door begin to tremble.","A guardian of carved amber steps through the treasure, scattering gold in every direction."],
"W14":["A voice whispers between the casks.","A figure in leaves slams a staff against the floor. The vines around the barrels tighten and lash out."],
"Z3":["A pair of eyes rises slowly to the height of your own.","The watcher stands upright. Human fingers stretch into claws as it leaps off the ledge."],
"S15":["Someone is testing a door latch from the other side.","The catch springs loose. A terrified creature bolts into the passage, striking wildly at anyone in its way."],
"O2":["A woman behind the millstone is singing to herself.","The grinding stops. A clawed hand reaches over the stone, and the woman’s friendly face slips out of shape."],
"N4":["A chant comes up through the floor.","A robed fanatic throws open the cellar door. A circle of candles flares behind the figure as it rushes you."]}
static func sign_at(key:String)->Array:
	if THRESHOLD.has(key):return THRESHOLD[key]
	return [
	["The slab moves a finger’s width while you watch.","A figure in burial linen heaves the stone aside. Dust billows out as it throws itself at you."],
	["Your breath steams in front of the inscription.","The cold takes a human shape. A face comes through the stone and screams inches from yours."],
	["Something claws at the back of the inscription.","A grey hand claws its way through the broken seal. The stench is almost enough to knock you down."],
	["A line of darkness is creeping uphill toward your lantern.","A piece of the dark comes loose from the crypt and wraps itself around the nearest living shadow."]][absi(key.hash())%4]

static func watch_words(g,who:String)->String:
	var spot:String={"village":"the last shuttered house","vallaki":"a gap between two carts","krezk":"the orchard wall","river":"a stand of willows","pass":"the snow blowing across the road","lake":"the mist at the water’s edge","wines":"the last row of vines","berez":"the reeds beside you","hill":"a heap of stones"}.get(g.campaign.location,"the bend beyond your lantern’s reach")
	return "At "+spot+" you see movement. "+who+"! The warning is barely out of your mouth before the distance between you vanishes."

static func room_link(g,p,k:String):
	for r in g.current_node().rooms:
		if r[0]==k and preload("res://story_threads.gd").refused(g,k)=="":g.adventure_choice(p,"Visit "+name_for(r),g.Raven.room.bind(g,r))

static func award(g,i:int):
	if not g.Raven.Cards.Trials.may_take(g,i):return
	var p=g.Scenes.sheet(g,g.Raven.RELICS[i])
	if not g.Routes.active(g):g.remember_view("room",g.Raven.Cards.Trials.home(g,i))
	var words:Array=["The cover resists your fingers. In a close, careful hand the count has recorded what he could never tell a living soul. The last pages crackle as if held near a fire.","A silver sun on a chain spills through your fingers. Where its shadow crosses the ground the mist draws back.","There is only a hilt in the wrappings. You close your hand around it. A blade of sunlight fills the room, and for a moment you feel someone else’s relief.","You describe the cards. There is a long silence. Then your companion reaches across the table and folds the map. “If I’m to go to that castle, I’d rather go with you.”"]
	g.label(p,words[i],18)
	g.label(p,"In Ironbound   •   "+g.Raven.Cards.benefit(g,i),16,GOLD)
	g.adventure_choice(p,"Take it with you",g.Raven.claim.bind(g,i))

const FOLK={
"E2":["Alenka","One of the women by the tavern door shifts her shawl so you can sit beside her. “You’ve had a long road. How much of it do you remember?”","“We followed a letter.”","“A letter can be made to say anything. A card in the right hands is harder to fool. At the crossroads take the lower path. Ask for Madam Eva.”","“How do we get back through the fog?”","She stops smiling. “I could give you directions. I could even give you a horse. The horse would know better.”"],
"N1":["Milivoj","The young gravedigger sets his shovel against the wall. “I have brothers and sisters who need feeding. You got a better offer than digging graves?”","“Who paid for the bones?”","He looks over at the priest. “Henrik. The coffin maker. I never thought somebody would come looking for bones.”","“Have you told Father Lucian?”","“You tell him.” He tries to pick up the shovel without looking at you. “No. Let me. I owe him that.”"],
"N2":["Urwin Martikov","Urwin leans across the bar to hear you above the storyteller. “Ask quickly. He’s coming to the part with the tiger.”","“Who’s the man in the hat?”","“Rictavio. I’ve heard a dozen stories about where he’s been and never one about where he’s from.”","“What can you tell us about the ravens?”","“They pay attention. More than some men I could name.” His eyes dart toward a bird outside the window. “Don’t hurt one. Bad luck.”"],
"N7":["Blinsky","He presents a little wooden man in a cape. “Pull the string. Gently, my friend. He is very sensitive.”","Pull the string","The puppet bares two delicate teeth. The monkey covers its eyes. Blinsky laughs until he sees your faces. “Ah. Perhaps too soon.”","“Where did you get the monkey?”","“A carnival man gave me Piccolo. You will find him at the Blue Water Inn. The man, I mean. The monkey is here.”"],
"N9":["Arrigal","A man turns a signet ring around his finger. “Some people can follow a road right out of here. Most people just follow it around.”","“Have you seen the missing girl?”","“If I had, I wouldn’t be saddling this horse.” He hesitates. “Look along the southern bank. She likes watching the fishing boats.”","“Where do the wagons go?”","“Where the master permits. You can ask him for a pass. I would think carefully before you ask him for a favour.”"],
"S2":["The gatekeeper","A face fills the slot in the gate. “You can see how many roofs we have. Tell me why we should share them.”","“We’ve come for the abbey.”","“The road winds up behind the pool. If you hear anyone begging at the gate, make sure you know which side they’re on.”","“What do you need?”","“Wine. There should have been a delivery from the Wizard of Wines. Bring a wagon and you’ll have a welcome here.”"],
"U6":["Muriel","The woman with the lantern motions you down behind a standing stone. “Stay low. There are eyes in the fields.”","“Whose eyes?”","“The scarecrows belong to the old woman. She hates ravens. Anything that can keep watch over her, really.”","“What is she protecting?”","“A green stone taken from the winery. I saw light coming up between her floorboards. Find out what it feeds before you go knocking.”"],
"X15":["The expedition leader","The woman nearest the fire shifts her pack to make a seat. “Two questions. Then you leave us enough peace to eat.”","“What’s in the great hall?”","“A voice in a statue. We lost a good man trying to see into that hood. Don’t stand in the middle of the floor.”","“Why are you still here?”","“Because someone counted the missing twice. We’re one short. I don’t go home until I know why.”"],
"Z2":["The sentries","“Lower your voices. The little ones are asleep.” One of the women glances toward the passage on your right.","“We came for the children.”","“Then find Zuleika at the shrine. If you meet Kiril first, don’t mention her name.”","“Why guard a place you want us to enter?”","“Because what I want and what I have to do when he comes back are different things.”"]}
static func neighbours(g,p,key:String):
	if FOLK.has(key):g.Scenes.person(g,p,FOLK[key][0],visit.bind(g,key))
	if key=="E5" and g.flag("doru_1"):g.label(p,"A candle burns by the broken chain.",16,GOLD)

static func visit(g,key:String):
	preload("res://conversation.gd").start(g,{"kind":"folk","key":key})

static func legacy_visit(g,key:String):
	var f:Array=FOLK[key]
	var p=g.Scenes.sheet(g,f[0])
	g.remember_view("visit",key)
	Talk.exchange(g,p,f[0],f[1],key)
	for i in [2,4]:
		var b=g.adventure_choice(p,f[i],reply.bind(g,key,i))
		if g.flag("asked_"+key+str(i)):b.text="✓   "+b.text
	for r in g.current_node().rooms:
		if key==r[0]:g.adventure_choice(p,"Say goodbye",g.Raven.room.bind(g,r))

static func reply(g,key:String,i:int):
	var f:Array=FOLK[key]
	var flag_name:="asked_"+key+str(i)
	if not g.flag(flag_name):
		g.set_flag(flag_name)
		g.campaign.journal.append(f[0]+"   •   "+f[i]+"  "+f[i+1])
		g.checkpoint()
	var p=g.Scenes.sheet(g,f[0])
	g.remember_view("reply",key+"|"+str(i))
	g.label(p,f[i],16,GOLD)
	Talk.exchange(g,p,f[0],f[i+1],key)
	var other:=6-i
	g.adventure_choice(p,f[other],reply.bind(g,key,other))
	g.adventure_choice(p,"Ask about something else",visit.bind(g,key))
	for r in g.current_node().rooms:
		if r[0]==key:g.adventure_choice(p,"Say goodbye",g.Raven.room.bind(g,r))

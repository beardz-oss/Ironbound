extends RefCounted
# Original valley side trips. All progress, including the rolled plan, belongs
# to this expedition. Graph IDs stay stable across layout variants and saves.
const SITES={
"sluice":{
	"title":"The Widow’s Sluice","level":1,"prefix":"SL","road":"river","mat":"damp","biome":"river","npc":"Mara, the ferrywoman","quest":"A light below the river","gold":24,
	"sign":"Wet boot prints climb out of the water and end at a drain.",
	"ask":"“Three nights I’ve rowed out to that lantern. Each time it sinks before I get there. My husband went under last winter. He was the only man who knew our signal.”",
	"why":"“Two short flashes, then one long. He used it to call me home for supper. Last night something flashed it from inside my kitchen.”",
	"job":"Release the two sluice catches and put out the drowned keeper’s light.",
	"home":"“No lamp last night. Just the stars on the river.” Mara lets a second oar slide into the current. “He can take the boat from here.”",
	"boss":"The drowned keeper","foes":["Zombie","Skeleton","Giant Rat"],
	"attack":"The lamp rises on a length of black chain. An iron hook swings past your ear. The keeper is hauling you in.",
	"end":"The last light gutters. Out in the current a little boat turns for the far shore, empty except for a pair of dry boots.",
	"rooms":[["Flood stair","Water ticks down a stair cut into the bank. Two notches in the stone mark a flood taller than a man."],["Chain well","Two taut chains vanish into separate tunnels. A barred spillway rattles between them."],["Silt trap","A brass catch sticks out of a bank of black silt.","Pry the catch free","A small whirlpool swallows the silt. One chain slips into the well."],["Intake wheel","Reeds have wound around the pawl. Something on the far side is turning the wheel.","Pull the reeds from the pawl","The wheel spins hard enough to strike sparks. The second ratchet jumps."],["Dry channel","A line of lantern hooks leads to an iron door. Cold light winks through the keyhole."],["Keeper’s lock","The water has sunk below the sill. Little silver fish dart through gaps in the stone."]]},
"bells":{
	"title":"Chapel of the Fifth Bell","level":3,"prefix":"BL","road":"falls","mat":"crypt","biome":"chapel","npc":"Olek, the deaf bellfounder","quest":"The missing note","gold":70,
	"sign":"Four bronze chimes. A fifth tremor lifts dust from a sunken path.",
	"ask":"Olek sets your fingers on a bronze bowl. “Feel the fifth stroke? I buried that bell with my son. They’re ringing it to call the village dead.”",
	"why":"“The bells took my hearing. I still know who rings by the weight of a hand on the rope. What’s down there has too many hands.”",
	"job":"Silence the choir and the sacristy, then break the dead ringer’s hold.",
	"home":"Olek puts his palm against the bowl. He waits a long time, then takes your hand and sets it against his heart. “Just that one, now.”",
	"boss":"The pallbearers","foes":["Wight","Ghoul","Skeleton","Skeleton"],
	"attack":"A rope drops around a coffin. The pallbearers lift it, open the lid, and turn its empty lining toward you.",
	"end":"Bronze splits from lip to crown. A single clear note carries all the way to the falls. Nothing answers it.",
	"rooms":[["Lych gate","Someone has polished the gate latch to a mirror finish from the inside."],["Nave","Two ropes hold up the iron screen across the chancel. Each thrums with a different note."],["Choir stalls","An open hymnal shivers. A taut wire runs through the spine.","Cut the wire under the music","The singers finish a verse in one long, exhausted breath."],["Sacristy","A little bell rings beneath a black cloth. The clapper is a finger bone.","Wrap the clapper in cloth","The sound dies. A knot slides loose above the nave."],["Chancel","Small muddy shoes stand in pairs before a curtain of old velvet."],["Burial belfry","Through a rent in the great bell you can see the first pale glimmer of morning."]]},
"kilns":{
	"title":"The Cinder Hollows","level":5,"prefix":"CH","road":"raven","mat":"cave","biome":"cave","npc":"Vesa, a charcoal burner","quest":"A debt in ashes","gold":150,
	"sign":"Warm ash sifts from a cart rut beneath the wet pines.",
	"ask":"“Every dawn I count twelve black sacks at the crossroads. We lost the whole shift six years ago. Yesterday one of the sacks had my name sewn into it.”",
	"why":"“The foreman took a copper from every wage for the burial fund. Tell me where he buried them. I can’t find a single grave.”",
	"job":"Open the two flues and end the foreman’s endless shift.",
	"home":"“I found their names in the ash.” Vesa opens a ledger. “I’ve work enough for the winter now. Twelve stones, cut by hand.”",
	"boss":"The foreman’s tally","foes":["Revenant","Wight","Ghast"],
	"attack":"The foreman weighs a copper on his thumb. “Dock them a day for lateness.” His men step out of the hot coals with hooks in their fists.",
	"end":"Cold air rushes through the furnace. The ash settles into twelve names on the floor. You copy them for Vesa.",
	"rooms":[["Cart ramp","Charcoal pops underfoot. Far underground a whistle calls a shift to work."],["Weigh station","A curtain of furnace heat bars the low arch. Two brass pipes run off toward the flues."],["Tar sump","A smoke valve is sealed shut by layers of pitch.","Crack the pitch with the iron bar","A plug of black tar slides away. The pipe draws a breath."],["Coal gallery","The second flue is pinned by a pick driven through the lever.","Wrench the pick free","A tongue of flame leaps up the chimney. Somewhere a man swears."],["Cooling trench","Boot nails glitter among the embers. A copper coin rolls uphill toward the furnace."],["Master kiln","A heap of twelve empty coats lies at the foot of the cold kiln."]]},
"glass":{
	"title":"The Rime Observatory","level":8,"prefix":"RI","road":"luna","mat":"ice","biome":"pass","npc":"Ina, a surveyor","quest":"The stolen north","gold":320,
	"sign":"Frost traces the outline of a stair up the cliff, even at noon.",
	"ask":"“My compass points at my own eye. Every road I survey brings me back to the same ridge. Last night I watched a second moon rise out of the ice.”",
	"why":"“They built the mirrors to find a way through the mist. Then something on the other side learned to follow the light home.”",
	"job":"Turn both mirror arrays away from the valley and destroy the thing in the lens.",
	"home":"Ina lays her compass flat on the rock. “North.” She laughs, then says it again, almost reverently. “North.”",
	"boss":"The other sky","foes":["Amber Golem","Flameskull","Flameskull","Gargoyle"],
	"attack":"Something presses a huge hand against the other side of the lens. The glass comes apart in perfect circles and a golden giant steps through.",
	"end":"Six false stars wink out. Your shadows swing around to the proper side of the lantern.",
	"rooms":[["Snow stair","The wind is blowing uphill. A trail of ice crystals hangs motionless over the stairs."],["Meridian","Twin beams of moonlight cross the door and cut deep smoking grooves into the rock."],["Sun mirror","A bright disc catches the light of a sun you cannot see.","Turn the disc toward the cliff","A line of fire crawls up the rock. The first beam goes out."],["Moon mirror","Your reflection is pounding soundlessly on the glass.","Swing the mirror toward the sky","The reflection falls into the stars. The silver beam dwindles."],["Transit hall","An enormous pendulum has stopped in midair. Your reflection walks on ahead of you."],["Great lens","Fine snow falls through the broken dome. All the stars are where they should be."]]}
}
const GOLD=Color("#f2cf8d")
const MINT=Color("#8fdbbd")
static func install(g):
	var m=g.modules.strahd
	for key in SITES:
		var s=SITES[key]
		var rooms=[]
		for i in 6:rooms.append([s.prefix+str(i+1),s.rooms[i][0],36,s.rooms[i][1]])
		m.locations[key]={"name":s.title,"level":s.level,"rooms":rooms,"page":36,"art":35,"choices":[],"description":s.sign,"safe":false,"roads":[s.road],"events":[]}
		if key not in m.locations[s.road].roads:m.locations[s.road].roads.append(key)
		m.encounters["boss_"+key]={"name":s.boss,"monsters":s.foes.duplicate(),"size":[20,16],"goal":"Defeat the guardian.","return":key,"biome":s.biome}

static func plan(g,key):
	var s=SITES[key]
	if not g.campaign.has("side_seeds"):g.campaign.side_seeds={}
	var seeds=g.campaign.side_seeds
	if not seeds.has(key):seeds[key]=g.rng.randi_range(1,2000000000)
	var rng=RandomNumberGenerator.new()
	rng.seed=int(seeds[key])
	var swap=rng.randi_range(0,1)==1
	var flip=1 if rng.randi_range(0,1) else -1
	var centers=[Vector2i(0,10),Vector2i.ZERO,Vector2i(-10*flip,0),Vector2i(10*flip,0),Vector2i(0,-10),Vector2i(0,-20)]
	if rng.randi_range(0,1):
		centers[5]=Vector2i(10*flip,-10)
	if swap:
		for i in 6:centers[i]=Vector2i(centers[i].y,centers[i].x)
	var rooms={}
	for i in 6:
		var w=rng.randi_range(3,4)
		var h=rng.randi_range(2,4)
		var rows=[]
		var organic=key in ["glass","kilns"]
		for y in range(-h,h+1):
			var line=""
			for x in range(-w,w+1):
				var a=absi(x)
				var b=absi(y)
				var ch="."
				if a>1 and b>0 and a+b>=w+h-(rng.randi_range(0,1) if organic else 0):ch=" "
				elif a==2 and b==1 and (i%2==0 or organic):ch={"glass":"r","kilns":"^","bells":"o","sluice":"~"}[key]
				line+=ch
			rows.append(line)
		var p=centers[i]
		rooms[s.prefix+str(i+1)]=[p.x,p.y,w,h,s.mat,"hollow",s.title,rows]
	var edges=[]
	for pair in [[1,2],[2,3],[2,4],[2,5],[5,6]]:
		var a=s.prefix+str(pair[0])
		var b=s.prefix+str(pair[1])
		var step=(centers[pair[1]-1]-centers[pair[0]-1]).sign()
		var axis=2 if step.x!=0 else 3
		var pt=centers[pair[0]-1]+step*rooms[a][axis]
		var end=centers[pair[1]-1]-step*rooms[b][axis]
		var path=[[pt.x,pt.y]]
		while pt!=end:
			pt+=step
			path.append([pt.x,pt.y])
		edges.append([a,b,path])
	return [rooms,edges,[]]

static func open_gate(g,key):
	return g.flag(key+"_3") and g.flag(key+"_4")

static func approach(g,side):
	for key in SITES:
		var s=SITES[key]
		if g.campaign.location!=s.road:continue
		side.add_child(HSeparator.new())
		if not g.flag("found_"+key):
			g.label(side,s.sign,15,GOLD)
			g.adventure_choice(side,"Follow the trail",discover.bind(g,key,false))
		else:g.label(side,s.title+"  •  Lv "+str(s.level)+"  /  "+("Quiet" if g.flag("boss_"+key+"_clear") else "Road open"),15,MINT)
		g.adventure_choice(side,"Talk to "+s.npc,talk.bind(g,key,false))

static func talk(g,key,more):
	var s=SITES[key]
	if g.campaign.location!=s.road or g.DM.locked(g):return
	var p=g.Scenes.sheet(g,s.npc)
	g.label(p,s.title+"   /   Recommended level "+str(s.level),16,GOLD)
	var arrived=g.flag("boss_"+key+"_clear") or g.flag("paid_"+key)
	g.SceneScroll.mount(g,p,g.current_node().name,g.SceneScroll.A.LAND[s.road if arrived else key])
	if g.flag("paid_"+key):
		g.label(p,s.home,18)
	elif g.flag("boss_"+key+"_clear"):
		g.label(p,"“You’ve come back. Did you manage it?”",18)
		g.adventure_choice(p,"It’s over. You can go back safely.",pay.bind(g,key))
	elif g.flag("job_"+key):
		g.label(p,"“Still out there? Take care. I’ll wait here.”",18)
		g.label(p,s.job,16,MINT)
	else:
		g.label(p,s.why if more else s.ask,18)
		if not more:g.adventure_choice(p,"What makes you think something’s wrong?",talk.bind(g,key,true))
		g.label(p,s.job+"   •   "+str(s.gold)+" GP",16,MINT)
		g.adventure_choice(p,"We’ll see to it. Mark the way for us.",discover.bind(g,key,true))
	g.adventure_choice(p,"Farewell.",g.Scenes.close.bind(g))

static func discover(g,key,accept):
	var s=SITES[key]
	if g.campaign.location!=s.road or g.DM.locked(g):return
	g.set_flag("found_"+key)
	if accept:g.set_flag("job_"+key)
	g.note(s.title+" marked on the map. "+(s.job if accept else s.sign))
	g.checkpoint()
	var p=g.Scenes.sheet(g,s.title)
	g.SceneScroll.mount(g,p,g.current_node().name,("“Take the path just beyond the bend. I’ll be here when you get back.”" if accept else s.sign+" Beyond the bend you find the way in."))
	g.label(p,"New road   •   "+s.title,17,MINT)
	g.adventure_choice(p,"Open travel map",g.Raven.travel.bind(g))
	g.adventure_choice(p,"Stay here",g.Scenes.close.bind(g))

static func pay(g,key):
	var s=SITES[key]
	if g.campaign.location!=s.road or not g.flag("boss_"+key+"_clear") or g.flag("paid_"+key) or g.DM.locked(g):return
	g.set_flag("paid_"+key)
	g.party_gold+=s.gold
	var line=str(s.gold)+" GP received."+g.Progress.milestone(g,"side_"+key)
	g.campaign.deeds["side_"+key]=s.quest+"   •   "+s.home
	g.note(s.quest+"   •   "+line)
	g.checkpoint()
	g.show_exploration()
	var p=g.Scenes.sheet(g,s.npc)
	g.label(p,s.home,18)
	g.label(p,line,17,MINT)

static func tasks(g,out):
	for key in SITES:
		if not g.flag("found_"+key):continue
		var s=SITES[key]
		var done=g.flag("paid_"+key)
		var cleared=g.flag("boss_"+key+"_clear")
		var progress=int(g.flag(key+"_3"))+int(g.flag(key+"_4"))
		var where=g.active_module().locations[s.road].name
		var detail=s.job+"   •   "+str(progress)+"/2   •   Road from "+where+"."
		if not g.flag("job_"+key) and progress==0:detail="Follow the trail from "+where+" or ask "+s.npc+" about it."
		if cleared:detail="Report to "+s.npc+" at "+where+"."
		if done:detail=s.home
		g.Ledger.add_task(out,"side_"+key,s.quest,detail,done,s.road if cleared else key)

static func controls(g,p,id):
	var key=g.campaign.location
	var s=SITES[key]
	var n=int(id.trim_prefix(s.prefix))
	if n in [3,4] and not g.flag(key+"_"+str(n)):
		g.adventure_choice(p,s.rooms[n-1][2],release.bind(g,key,n))
	if n==2 and not open_gate(g,key):g.label(p,s.job,16,MINT)

static func release(g,key,n):
	if key!=g.campaign.location or g.DM.locked(g) or n not in [3,4]:return
	var s=SITES[key]
	var flag=key+"_"+str(n)
	if g.Routes.current(g)!=s.prefix+str(n) or g.flag(flag):return
	g.set_flag(flag)
	var msg=s.rooms[n-1][3]
	if open_gate(g,key):msg+=" The way beyond the "+s.rooms[1][0]+" is open."
	else:msg+=" One more remains."
	g.note(msg)
	g.checkpoint()
	g.show_exploration()

static func ambush(g,id):
	var key=g.campaign.location
	var s=SITES[key]
	if id!=s.prefix+"6" or g.flag("boss_"+key+"_clear"):return false
	g.reset_ui()
	g.DM.erupt(g,"boss_"+key,s.attack)
	return true

static func finish(g,room):
	if not room.begins_with("boss_"):return
	var s=SITES[room.trim_prefix("boss_")]
	g.note(s.end+" The patrols have stopped. Return to "+s.npc+" at "+g.active_module().locations[s.road].name+".")

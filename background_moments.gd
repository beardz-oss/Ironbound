extends RefCounted
# New optional scenes are introduced explicitly; no hidden facts are assumed.
const SCENES={
"brew/cellar":["The brewer's lost measure","A chalk recipe on an abandoned keg gives two contradictory measures. A sealed sample case beside it bears a note offering its contents to anyone who can correct the mixture.",["Cook","Apothecary","Artisan","Scholar"],"Investigation",12,"You reconcile the measures and claim the sample case.","Potion of Healing"],
"brew/mosaic":["The mosaic maker's mark","A tiny maker's mark lies between two tiles. It records where the builders stored a payment for the last repair.",["Mason","Archaeologist","Surveyor"],"History",12,"You follow the mason's notation and recover the old payment.","gold"],
"brew/store":["A tangled delivery","A collapsed shelf has tangled several labels and freight cords. A note promises a reward for identifying the consignee of the unclaimed parcel.",["Merchant","Courier","Scribe","Smuggler"],"Investigation",12,"You identify the consignee's abandoned parcel and collect its posted salvage fee.","gold"],
"welton/farm":["The injured sheepdog","A farmhand struggles to bandage a sheepdog's paw. The animal recoils from the cloth, but the wound is visible and can be treated.",["Farmer","Stablehand","Naturalist","Healer"],"Animal Handling",12,"The dog relaxes and accepts treatment. The grateful farmhand pays for your help.","gold"],
"welton/woods":["A forgotten trail cache","A weathered trail marker bears small cuts used by local guides. Beside it, disturbed leaves cover what may be an abandoned supply niche.",["Guide","Scout","Forager","Surveyor"],"Survival",13,"You read the trail signs and recover the old supply cache.","Rope"],
"welton/inn":["A tune from home","A patron struggles to remember the last verse of an old traveling song. A small purse sits on the table as a prize for a satisfying ending.",["Entertainer","Musician","Sailor","Gambler"],"Performance",12,"The room joins your last chorus and the patron hands over the prize.","gold"],
"welton/council":["A fair accounting","A clerk has added the same repair bill twice while preparing the council's accounts. He welcomes an experienced reader before the ledger is submitted.",["Diplomat","Noble","Merchant","Scribe"],"Investigation",12,"You correct the duplicate charge. The clerk pays a modest consulting fee.","gold"],
"strahd/village":["A storm-loosened shutter","A shopkeeper tries to brace a shutter before the evening rain. The upper hinge has pulled loose from rotted wood.",["Artisan","Smith","Laborer","Mason"],"Athletics",12,"The shutter holds. The shopkeeper shares a sealed restorative in thanks.","Potion of Healing"],
"strahd/vallaki":["A disputed delivery","A courier and a stallholder argue over a delivery seal. The receipt bears a clear impression, but the parcel's wax has been cracked.",["Courier","Investigator","Merchant","Diplomat"],"Insight",13,"You settle the misunderstanding. Both parties contribute to a small payment.","gold"],
"strahd/pool":["The camp's old melody","A musician leaves a phrase unfinished, inviting an answer from the travelers around the fire. A bowl for the evening's performers rests by her feet.",["Musician","Entertainer","Hermit"],"Performance",13,"Your answer earns approving laughter and a share of the evening's tips.","gold"],
"strahd/lake":["A tangled mooring","An abandoned fishing skiff strains against a tangled mooring. A small waterproof supply box knocks beneath its thwart.",["Sailor","Fisher","Smuggler"],"Sleight of Hand",13,"You secure the skiff and retrieve its forgotten supplies.","Rope"],
"strahd/wines":["The cooper's emergency","A worker points to a leaking cask on a loading platform. The split stave can be braced, but the pressure makes the work delicate.",["Smith","Artisan","Laborer","Farmer"],"Sleight of Hand",14,"The repair holds. The workers repay your effort with a bottled restorative.","Potion of Healing"],
"strahd/krezk":["The faded memorial","A local caretaker struggles to read names on a weathered memorial. Loose stone fragments beside it still preserve parts of the missing letters.",["Acolyte","Scholar","Scribe","Archaeologist"],"Religion",14,"You restore the names to the caretaker's record. She offers a small donation for your travels.","gold"],
"strahd/pass":["The cairn above the road","A wind-battered cairn leans over a dangerous bend. A guide's old mark identifies a supplies niche behind its lowest stones.",["Guide","Scout","Surveyor","Miner"],"Survival",14,"You find the niche without disturbing the cairn and retrieve a coil of rope.","Rope"],
"strahd/tower":["The rusted fastening","A discarded iron case lies near the tower. Its corroded clasp is held by a simple spring, and a maker's stamp identifies the release direction.",["Smith","Sapper","Artisan","Criminal"],"Sleight of Hand",14,"The spring releases safely. A few old coins remain inside.","gold"],
"beacon/quay":["A harbor knot","A dockworker asks for help recovering a dropped buoy line. Its loop catches beneath a cleat each time the tide shifts.",["Sailor","Fisher","Laborer"],"Athletics",12,"You recover the line. The dockworker offers payment for the saved equipment.","gold"],
"beacon/watch":["A watchman's map","A watchman has copied two landmarks in the wrong order. He asks passing travelers for a second opinion before the next patrol.",["Guard","Soldier","Scout","Surveyor"],"Investigation",12,"The corrected map prevents a wasted patrol. The watchman pays for your assistance.","gold"],
"beacon/store4":["The oil keeper's warning","An oil keeper's note describes a leaking flask among the abandoned supplies. The intact flask is marked with a maker's sign rather than words.",["Apothecary","Sapper","Artisan","Scholar"],"Nature",13,"You distinguish the intact supplies and recover a usable flask.","Oil"],
"beacon/tavern":["An honest throw","A gambler offers a small prize for spotting the weighted die in a tray. The challenge is openly declared, and the barkeeper witnesses it.",["Gambler","Criminal","Entertainer","Investigator"],"Perception",13,"You identify the weighted die and collect the agreed prize.","gold"]}
static func key(g):return str(g.campaign.get("module",""))+"/"+str(g.campaign.get("location",""))
static func eligible(g):
	var id=key(g)
	if not SCENES.has(id) or g.flag("background/"+id) or g.DM.locked(g):return false
	return g.adventure_members().any(func(h):return h.hp>0 and not h.get("dead",false) and h.get("background","") in SCENES[id][2])
static func offer(g,p):
	if eligible(g):g.adventure_choice(p,"Background opportunity — "+SCENES[key(g)][0],open.bind(g))
static func open(g):
	if not eligible(g):return
	var row=SCENES[key(g)]
	var p=g.Scenes.sheet(g,row[0])
	g.SceneScroll.mount(g,p,row[0],row[1])
	g.label(p,"Your experience opens this opportunity. One party attempt • %s DC %d. Failure loses the opportunity without starting a fight."%[row[3],row[4]],16)
	for h in g.adventure_members():
		if h.hp>0 and not h.get("dead",false) and h.get("background","") in row[2]:g.button(p,h.name+" • "+h.background+" • "+row[3],resolve.bind(g,h.id,key(g)))
static func resolve(g,hero_id,id):
	if id!=key(g) or not eligible(g):return
	var h=g.guild_find(hero_id)
	var row=SCENES[id]
	if h.get("background","") not in row[2] or h.hp<=0 or h.get("dead",false):return
	g.set_flag("background/"+id)
	var die=g.ExtendedSpecies.check_roll(g,h,row[3]).die
	var bonus=g.skill_modifier(h,row[3])+2
	var success=die+bonus>=row[4]
	await preload("res://adventure_roll.gd").wait_result(g,{"hero":h.name,"skill":row[3],"die":die,"bonus":bonus,"dc":row[4],"passed":success,"message":row[5] if success else "You cannot complete the task with the resources at hand. This opportunity is now closed."})
	var text="%s • %s: d20 %d %+d (includes +2 background familiarity) = %d vs DC %d.\n"%[h.name,row[3],die,bonus,die+bonus,row[4]]
	if success:
		text+=row[5]
		if row[6]=="gold":g.party_gold+=8;text+=" +8 GP."
		else:text+=" "+g.Carry.award(g,[row[6]])
	else:text+="You cannot complete the task with the resources at hand. This opportunity is now closed."
	g.note(text);g.campaign.journal.append(text);g.checkpoint();g.show_exploration()

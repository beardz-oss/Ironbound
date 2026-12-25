extends RefCounted

# Original Ironbound challenges. The drawn location remains the hiding place.
# A ward points to a second, physical room. No journal action grants a victory.
const GOLD = Color("#f2ce87")
const TEAL = Color("#93d8c6")
const LEGACY = {"tower":"V7","krezk":"S4","wines":"W10","temple":"X20","manor":"Q36","hill":"Y4","mill":"O4","berez":"U5","den":"Z7","vallaki":"N2"}
const LOCKS = [
	"A page has been sewn into the lining. The ink flows backwards, pulling the names of the dead off the paper. One more name appears. It is yours.",
	"The clasp of the reliquary bears a raven with a broken wing. As you touch it, a bell tolls once, somewhere too far away to hear.",
	"The stone is warm. A line of sunlight leaks around the lid until a black iron nail draws it all back in. The nail throws a shadow that points away from the sun."
]
const WARDS = [
	["Recover the stolen names","The names have been carved into slivers of bone. Each one you touch whispers a different last request.","The whispers die down. You wrap the names in a strip of linen. The page can finally be made whole."],
	["Free the bell’s voice","A little silver bell hangs upside down by a cord of human hair. Under it, dozens of tiny black feathers stand on their tips.","You sever the cord. The note that rings out is clear as winter air. A silver feather settles into your hand."],
	["Break the shadow nail","An iron spike pins a patch of absolute darkness to the floor. The blade of your knife shines red as you pry it loose.","The spike cracks with the report of a cannon. A thin thread of light curls around your wrist, pulling you back toward the hidden hilt."]
]
const RELEASE = ["Lay the names back on the page","Mend the raven’s wing with the silver feather","Touch the broken nail to the lid"]
# Region, actual room ID, clue, title, outbreak, opposition. A clue in a
# settlement can send a party underground without attacking friendly bystanders.
const SITES = {
	"rigging":["tower","V3","Wet hemp and a strand of brass are caught in the seal. Look outside, under the tower scaffolding.","The drowned watch","Something below tugs the rope three times. Water runs uphill along the planks. Empty suits of armor haul themselves out of the lake, a pale figure walking on the water behind them.",["Phantom Warrior","Animated Armor","Animated Armor","Specter"]],
	"kennel":["den","Z6","A silver chain bears a wolf’s tooth. Follow it into Kiril’s cave in the werewolf den.","The silver chain","The chain pulls taut. A hand closes around it in the dark and the fingers lengthen into claws. Snarling answers from both tunnels.",["Werewolf","Dire Wolf","Wolf","Werewolf"]],
	"arena":["den","Z8","A ring of stones appears in the floor. Find its twin beyond the shrine in the werewolf den.","The last bout","Two enormous shapes circle the stones. Farther back a third is shedding its human skin. The only way out is through the pack.",["Werewolf","Werewolf","Dire Wolf","Dire Wolf"]],
	"cairns":["hill","Y2","The air smells of freshly dug earth. In the distance you see the burial cairns on Yester Hill.","The oath under the stones","The stones roll apart. A warrior rises, sword still in his hands. The roots around his feet rip through the soil toward you.",["Berserker","Vine Blight","Needle Blight","Druid"]],
	"cellar":["wines","W14","Red wine wells up through the seal. Look among the deepest casks in the winery cellar.","The black vintage","An oak cask bursts inward. Roots spill out across the wet stone. Behind them a figure in antlers lowers a crooked staff and speaks a word of command.",["Druid","Vine Blight","Needle Blight","Needle Blight"]],
	"press":["wines","W20","On the back is the reversed impression of a wine label. Find the winery’s printing press.","The last impression","The great press comes down by itself. The floor heaves. Thorny limbs spear through the boards as a druid steps out from behind the press.",["Vine Blight","Druid","Needle Blight","Vine Blight"]],
	"marsh":["berez","U6","Six wet stones leave a ring on the wrapping. Search the standing stones in Berez.","The circle in the reeds","The frogs stop singing. From a dry patch of reeds a woman raises a candle. Its light falls on a line of straw faces, all turning toward you.",["Barovian Witch","Scarecrow","Scarecrow","Dretch"]],
	"nursery":["krezk","S23","You hear a lullaby and the uneven knock of a rocking chair. Seek the abandoned nursery above Krezk.","The cradle song","A shadow rocks the empty cradle. When the song ends, the walls fill with grasping hands. They reach past the furniture for your throats.",["Phantom Warrior","Specter","Shadow","Specter"]],
	"ward":["krezk","S21","A linen bandage is wound around the lock. Follow the sound of coughing into the old hospital in the abbey.","The empty beds","The sheets rise in a row. A gaunt thing crawls out from under the last bed, and the patients stagger after it.",["Ghast","Strahd Zombie","Strahd Zombie","Ghast"]],
	"bridge":["pass","T8","The metal is rimed with snow. You see the stone bridge beyond the green fire at Tsolenka Pass.","Above the chasm","A crack runs across the parapet. Stone wings open in the gale and a knight made of frost charges across the bridge.",["Phantom Warrior","Gargoyle","Gargoyle","Specter"]],
	"study":["manor","Q40","Silver scales cling to the wax. Look in Argynvost’s study, above the halls of Argynvostholt.","The knight’s last order","A voice calls for the guard. Swords slide out of their scabbards before you see the dead hands that hold them.",["Revenant","Phantom Warrior","Animated Armor","Phantom Warrior"]],
	"beacon":["manor","Q52","A turret throws a long shadow over a silver dragon. Climb to the beacon turrets of Argynvostholt.","The broken standard","The wind unfurls a rotten banner. A company of dead knights stands at attention. Their captain lowers his sword at you.",["Revenant","Phantom Warrior","Specter","Revenant"]],
	"vault":["temple","X33","A wasp is trapped in a drop of amber. Follow the gold veins down to the amber vaults.","The amber sentry","An immense amber hand closes over the doorway. Faces burn like coals inside the stone and a volley of sparks crosses the chamber.",["Amber Golem","Flameskull","Specter","Shadow"]],
	"model":["temple","X20","A tiny roof tile sits inside the wax. Find the architect’s model in the Amber Temple.","The miniature siege","A light comes on in every window at once. Flaming skulls rise behind the model and a great weight drops from the ceiling.",["Gargoyle","Flameskull","Flameskull","Gargoyle"]],
	"cells":["castle","K75","Three bars cast a shadow over a pool of water. Descend to the south dungeon of Castle Ravenloft.","The drowned jailer","A ring of keys rattles in the dark. A pale jailer steps out of the floodwater and the prisoners surge forward in their chains.",["Vampire Spawn","Ghast","Strahd Zombie","Vampire Spawn"]],
	"chapel":["castle","K15","A splinter of stained glass cuts your thumb. Find the broken windows in the chapel of Ravenloft.","The last service","The organ sounds a single note. White hands close on the backs of the pews. The congregation rises and turns to feed.",["Vampire Spawn","Wight","Specter","Vampire Spawn"]],
	"tombs":["castle","K84","Dust falls from the seal in the shape of a skull. Seek the vaults in the catacombs of Castle Ravenloft.","A debt to the dead","A coffin lid hits the floor. The pallbearers drop their load and draw swords. Behind them something unfolds itself from the coffin.",["Wight","Phantom Warrior","Vampire Spawn","Specter"]]
}
# Look up the trial by the original card. Earlier regional saves have no card ID.
const LINKS = {
	"tower":["rigging"],"pool":["cellar","study","kennel"],"crossroads":["cairns","cellar","beacon"],
	"mill":["marsh","cairns","kennel"],"pass":["bridge"],"hill":["cairns"],"den":["arena"],
	"wines":["cellar","press","cellar"],"krezk":["ward","nursery","ward"],
	"manor":["study","beacon","beacon"],"temple":["vault","model","vault"],
	"castle":["cells","chapel","tombs"],"vallaki":["cellar","ward","study"],"berez":["marsh"]
}
const HUNT = "hunter_trail"
const HUNT_TEXT = "The torn map is wedged under a stone in Kiril’s cave. A drop of saliva lands beside your hand. The hunter above you has been waiting for someone to take the bait. A howl brings the rest of the pack running."

static func site(g,i):
	var area=g.campaign.fate[i]
	var places=LINKS[area]
	var key=places[i%places.size()]
	var room=home(g,i)
	if room==SITES[key][1]:
		key={"chapel":"cells","ward":"nursery","nursery":"ward","model":"vault","vault":"model","beacon":"study","study":"beacon","cellar":"press","press":"cellar"}.get(key,"cells")
	# Keep crypt journeys on the lower level. Several cards can share an area in old saves.
	if room.begins_with("Crypt "):key="cells"
	return key

static func home(g,i):
	var c=g.campaign
	if c.has("tarokka"):return g.Raven.Cards.COMMON[c.tarokka[i]][1]
	return LEGACY.get(c.fate[i],"")

static func encounter(i,key):
	return "ward_"+str(i)+"_"+key

static func install(g):
	if not g.modules.has("strahd"):return
	var battles=g.modules.strahd.encounters
	for key in SITES:
		var d=SITES[key]
		for i in 3:
			var group=d[5].duplicate()
			if i==2:group.append("Vampire Spawn")
			battles[encounter(i,key)]={"name":d[3],"monsters":group,"size":[18+2*i,14+i],"return":d[0],
				"goal":"Break the nail. The Dusk Warden arrives in round 2." if i==2 else "Defeat the guardians. A second wave arrives in round 2.","reinforce_round":2,"reinforce_from":3}
	battles[HUNT]={"name":"The hunter’s stolen map","monsters":["Werewolf","Dire Wolf","Wolf","Werewolf","Dire Wolf"],
		"size":[20,15],"return":"den","goal":"Defend the trail map. More wolves arrive in round 2.","reinforce_round":2,"reinforce_from":3}

static func location_name(g,area,room):
	var loc=g.active_module().locations[area]
	if room=="":return loc.name+" • People & events"
	for r in loc.rooms:
		if r[0]==room:return loc.name+" / "+g.DM.name_for(r)
	return loc.name+" / "+room

static func started(g,i):
	return g.flag("traced_"+str(i))

static func won(g,i):
	return g.flag(encounter(i,site(g,i))+"_clear")

static func outstanding(g,i):
	return g.flag("reading") and not g.flag("relic"+str(i)) and started(g,i) and not won(g,i)

static func needs_map(g):
	return g.flag("ez") and g.Friends.alive(g,"ez") and not g.Friends.eligible(g,"ez") and not g.flag("recruited_ez") and not g.flag("paid")

static func hunt_open(g):
	return g.flag("hunter_job") and not g.flag(HUNT+"_clear") and g.Friends.alive(g,"ez")

static func destination(g,i):
	if i<3 and outstanding(g,i):return SITES[site(g,i)][0]
	if i==3 and g.campaign.fate[3]=="ez" and hunt_open(g):return "den"
	if i==3 and not g.flag("relic3"):
		match g.campaign.fate[3]:
			"arabelle":
				if g.flag("arabelle"):return "vallaki"
			"doru":
				if g.flag("doru_0") and not g.flag("chain_found"):return "krezk"
	return g.Raven.Cards.area(g,i)

static func hint(g,i):
	if not started(g,i):return ""
	var d=SITES[site(g,i)]
	if not won(g,i):return WARDS[i][0]+". "+d[2]+"   •   "+location_name(g,d[0],d[1])+"."
	var area=g.campaign.fate[i]
	var room=home(g,i)
	return "The ward is broken. Return to "+location_name(g,area,room)+". "+RELEASE[i]+"."

static func at(g,area,room):
	if g.campaign.location!=area or g.DM.locked(g) or not g.party_conscious():return false
	if g.Routes.active(g):return g.Routes.current(g)==room
	if room=="":return true
	return g.resume_view.get("key","")==room and g.resume_view.get("location","")==area

static func may_take(g,i):
	if i<0 or i>2 or g.campaign.get("module")!="strahd" or not g.flag("reading") or g.flag("relic"+str(i)):return false
	return started(g,i) and won(g,i) and at(g,g.campaign.fate[i],home(g,i))

static func investigate(g,i,room):
	if not at(g,g.campaign.fate[i],home(g,i)) or room!=home(g,i):return
	if may_take(g,i):
		g.DM.award(g,i)
		return
	if not started(g,i):
		g.set_flag("traced_"+str(i))
		g.note(LOCKS[i]+"\n"+hint(g,i))
		g.checkpoint()
	var p=g.Scenes.sheet(g,g.Raven.RELICS[i]+"   •   The ward")
	g.label(p,LOCKS[i],18)
	g.label(p,hint(g,i),17,GOLD)
	g.label(p,"The hiding place is marked in your journal. Return here when the ward breaks.",16,TEAL)

static func here(g,i,room):
	if not outstanding(g,i):return false
	var d=SITES[site(g,i)]
	return g.campaign.location==d[0] and room==d[1]

static func marker(g,room):
	var words=[]
	for i in 3:
		if here(g,i,room):words.append(g.Raven.RELICS[i]+"   •   "+WARDS[i][0])
	if room=="Z6" and hunt_open(g):words.append("Ezmerelda   •   A strip of oilskin lies under a stone.")
	if room=="V7" and g.flag("hunter_trail_clear") and not g.flag("recruited_ez"):words.append("The torn map fits. Return it to Ezmerelda and discuss your plans.")
	if room=="V7" and needs_map(g) and not g.flag("hunter_job"):words.append("Ezmerelda has a trail for you to follow.")
	return "\n".join(words)

static func offer(g,p,room):
	for i in 3:
		if not here(g,i,room):continue
		g.label(p,g.Raven.RELICS[i]+"   •   "+WARDS[i][1],17,GOLD)
		g.adventure_choice(p,WARDS[i][0],challenge.bind(g,i))
	if room=="V7" and needs_map(g):
		if not g.flag("hunter_job"):
			g.adventure_choice(p,"Ask Ezmerelda what happened to the map",contract.bind(g))
		elif hunt_open(g):g.label(p,"Ezmerelda   •   “Get that map out of Kiril’s cave before they reach the families on it.”",17,TEAL)
	elif room=="Z6" and hunt_open(g):
		g.adventure_choice(p,"Ease the oilskin map from under the stone",hunt.bind(g))

static func challenge(g,i):
	if not outstanding(g,i):return
	var key=site(g,i)
	var d=SITES[key]
	if not at(g,d[0],d[1]):return
	if key=="rigging":
		var p=g.Scenes.sheet(g,"The counterweight")
		g.label(p,"The boards sag over black water. A brass chain runs through three wheels. Someone has scratched a rhyme beneath them.",18)
		g.label(p,"“I start beneath the rain, I turn where men may stand, I end beneath the fish.”",18,TEAL)
		g.label(p,"One wheel rests by the roof, one beside the walkway, one below the water. In what order do you pull?",17)
		for order in ["Water, walkway, roof","Walkway, water, roof","Roof, walkway, water"]:
			g.adventure_choice(p,order,rig.bind(g,i,order))
		return
	outbreak(g,i,key,d[4])

static func outbreak(g,i,key,words):
	if i==2:words+="\n\nA second voice comes from the patch of darkness pinned under the nail. “I was buried with that blade. I will not suffer it to see another dawn.”"
	g.DM.erupt(g,encounter(i,key),words)

static func rig(g,i,order):
	if not outstanding(g,i) or site(g,i)!="rigging" or not at(g,"tower","V3"):return
	if order!="Roof, walkway, water":
		var p=g.Scenes.sheet(g,"A jammed wheel")
		g.label(p,"The chain drops back into place. A shower of rust falls from the highest wheel. It must turn before the others.",18)
		g.adventure_choice(p,"Reset the chain",challenge.bind(g,i))
		return
	outbreak(g,i,"rigging","The last wheel turns. The chain goes slack.\n\n"+SITES.rigging[4])

static func contract(g):
	if not at(g,"tower","V7") or not needs_map(g) or g.flag("hunter_job"):return
	var p=g.Scenes.sheet(g,"Ezmerelda   •   The missing map")
	g.label(p,"She holds a singed corner of oilskin against the light. “I marked every house that would shelter a hunter. The pack took the rest. I can leave this tower, or I can keep those people alive. Right now I can’t do both.”",18)
	g.label(p,"“I followed their tracks into the werewolf den as far as Kiril’s cave. Bring me the map. Then ask me about the castle.”",17,TEAL)
	g.adventure_choice(p,"We’ll get the map back. Keep watch for their scouts.",accept.bind(g))

static func accept(g):
	if not at(g,"tower","V7") or not needs_map(g) or g.flag("hunter_job"):return
	g.set_flag("hunter_job")
	g.Friends.report(g,"Ezmerelda hands you the torn corner. Find the rest of the map in Kiril’s cave in the werewolf den, then meet her back at the top of the tower.")

static func hunt(g):
	if hunt_open(g) and at(g,"den","Z6"):g.DM.erupt(g,HUNT,HUNT_TEXT)

static func aftermath(g,key):
	if key==HUNT:return "You find a map sewn inside the oilskin. Tiny marks beside each door show how many children live there. Take it back to Ezmerelda on the fourth floor of the tower."
	if not key.begins_with("ward_"):return ""
	var i=int(key.get_slice("_",1))
	return WARDS[i][2]+"\n"+hint(g,i)

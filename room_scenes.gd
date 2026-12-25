extends RefCounted
# Authored observations only. GM excerpts must never be used as a fallback.
const OBSERVED={
	"E1":"Lamplight leaks between heavy shutters. Behind the counter a broad man is measuring lamp oil a spoonful at a time.",
	"E3":"A sob carries along the empty street. It stops for one long breath, then rises again from an upstairs room.",
	"N6":"A coffin swings from an iron signpost. The shutters are bolted and fine curls of pine have blown through the crack under the door.",
	"N8":"Faded bunting droops above the fountain. At the edge of the square a sentry watches two children paste a fresh notice over an old one.",
	"3":"The smoky smell of a hunting lodge clings to the oak panels. Three stuffed wolves face the hearth, their glass eyes catching the light. Above them a stag’s antlers cast long shadows across the ceiling.",
	"6":"Two suits of armor stand on either side of the doors. Unlit lamps line the walls. The red marble stairs curve away above a portrait of the family.",
	"8":"A lamp, a quill and a dry inkwell sit on the writing desk. Books cover the walls from floor to ceiling. A red volume with a blank spine sits a finger’s width out of line.",
	"11":"A black suit of plate stands against the wall. Thick webs stretch from its visor to the banister. Far below, the red marble staircase disappears into the dark.",
	"12":"In the stained glass of the double doors, windmills turn against a yellow sky. Dust hangs in the air between a curtained bed and a long dressing mirror.",
	"14":"Folded blankets, coarse towels and bars of yellow soap fill the shelves. A broom leans in the far corner, its bristles grey with dust.",
	"15":"The bedclothes have been pulled tight as a drum. A lace curtain stirs at the balcony doors. Beside the bed a little painted door stands shut.",
	"16":"Cobwebs droop across the rafters. The floorboards make a dry ticking sound under your boots, one after another.",
	"18":"Sheets cover old chairs and a tall mirror. Behind the furniture, the corner of a white bundle protrudes from a wooden trunk.",
	"19":"A threadbare rug curls up beside a narrow bed. The nightstand holds a washbasin full of dust and a pitcher with a broken lip.",
	"21":"The wooden stair winds so tightly that you have to turn sideways to carry a pack. Every step sends a creak running down the shaft.",
	"22":"The last wooden step gives way to packed earth. Somewhere through the low tunnels a chorus of voices holds a single note.",
	"26":"The passage narrows. The ceiling is close enough to brush your hair and the chanting grows louder toward the west.",
	"27":"Two long benches flank a plain table. Bones lie scattered across the floor. The last scrap of meat on one has dried to the color of old leather.",
	"28":"The air turns sour in this shallow recess. Water beads on the low stone roof and drops into the dirt at your feet.",
	"29":"Four low passages meet here. Your lantern throws a separate shadow down each one. The chant is loudest to the north.",
	"31":"Moldy skeletons hang in chains around a wooden statue of a gaunt man in a cloak. One hand rests on a wolf’s head. The other holds a smoky crystal sphere.",
	"33":"An iron chandelier hangs low over a table set for two. Two high-backed chairs face each other across an empty clay jug and a pair of flagons. Blackened candlesticks stand in the corners, their wax long gone. A wooden door stands in the southwest corner.",
	"34":"A feather mattress has collapsed into its wooden frame. Old robes hang inside a wardrobe. An open crate holds a bundle of torches, and a wooden footlocker sits at the foot of the bed.",
	"36":"Rusted shackles hang from the walls of narrow cells. A faint rattle passes from one length of chain to the next as you walk by.",
	"K2":"A pair of iron gates divides the outer court from the keep. Rainwater runs down the spikes in silver threads.",
	"K3":"High walls shelter this little yard from the wind. Cart tracks end at a pair of broad doors.",
	"K5":"Beyond the buttresses, a garden path vanishes into a tangle of wet weeds. The air smells of crushed leaves.",
	"K8":"Webs span the vaulted hall between immense columns. Light from the torches climbs only halfway up the stone.",
	"K11":"A thin slice of courtyard is visible through the slit. Rainwater pools in the deep groove below it.",
	"K13":"The passage runs straight between close walls. Webs catch on the buckles of your packs.",
	"K14":"A long carpet of dust softens your footsteps. At the far end of the hall a trace of colored light spills across the floor.",
	"K15":"Daylight comes through broken panes of colored glass. Splinters of wood and overturned pews crowd the aisle to the altar.",
	"K16":"Beneath the northern arch, each footstep comes back twice from the chamber beyond.",
	"K17":"Cold air drifts across the southern arch. A ridge of dust has gathered along the curve of the wall.",
	"K18":"Giant flagstones curl around an open shaft. Your light picks out the worn edge of each step before the stair turns.",
	"K19":"The staircase divides at a broad landing. The figures on the wall stare down over the banister.",
	"K20":"The mosaic at your feet glints with bits of colored stone. A slow, deep beat travels through the tower.",
	"K21":"Torchlight ripples along the spiral. The iron brackets have stained the stone with rust.",
	"K22":"Narrow slits frame strips of rain and courtyard. The wind whistles at a different pitch through each one.",
	"K23":"A grey window gives just enough light to see the marks of muddy shoes crossing the floor.",
	"K24":"A strip of torn cloth flaps from a broken bedstead. Fragments of furniture cover the boards.",
	"K27":"The high vault swallows the light. The sound of your boots travels a long way down the hall.",
	"K28":"A carved balustrade runs the length of the balcony. Through it the room below looks strangely small.",
	"K30":"Columns of figures fill a ledger beneath a pool of candlelight. Scrolls and thick account books crowd the shelves.",
	"K31":"The smell of grease is strong enough to taste. Thick wooden wheels mesh overhead, their teeth shining with oil.",
	"K32":"Oil lamps burn along the walls of a long room. Roads and rivers cross a vast painted map.",
	"K35":"Delicate lines curl across a door of polished steel. The ceiling is lost in the gloom overhead.",
	"K38":"Smoke curls around a closed chest. Each time the air clears, a glint of metal catches your eye.",
	"K39":"Layers of old webbing hang in great white folds. A few torn strands trail along the floor.",
	"K40":"Rain drums against the tower. The end of a long rope sways slowly beneath an enormous bell.",
	"K41":"Eight clean walls meet under a high ceiling. Even the corners are free of dust.",
	"K42":"Sweet perfume hangs in the soft light. The fabric of a great bed canopy falls all the way to the floor.",
	"K43":"Red curtains frame a deep bath. The satin is damp to the touch.",
	"K44":"Heavy clothes hang from iron hooks. Damp wool and old leather scent the air.",
	"K45":"Figures of stone stand in the dark recesses of this hall. Each face is turned toward the center aisle.",
	"K46":"The walkway follows the outer wall in a long curve. A gust scatters raindrops over the battlements.",
	"K48":"A narrow stair twists out of sight. Undisturbed dust softens the edges of the steps.",
	"K50":"A great bed fills the middle of the room. The curtains hang perfectly still despite the wind at the windows.",
	"K51":"A smell of mildew comes from the dark paneling. The floor creaks under the weight of a single boot.",
	"K53":"Rain spatters off the sagging roof. The tiles gleam like sheets of black ice.",
	"K54":"The ceiling hangs so low that even the shortest of you instinctively ducks. Small shapes shift in the gloom.",
	"K55":"Heavy beams cross above a wide floor. There is a sharp, bitter scent to the air.",
	"K57":"A circular parapet rims the broad roof. Water pours through breaks in the battlements.",
	"K58":"A narrow strip of stone spans the gap between towers. The crosswind tugs hard at your clothes.",
	"K62":"Heavy beams stretch across a hall so quiet you can hear the leather of your packs rubbing together.",
	"K63":"Moisture glistens on low stone arches. In the gloom beyond them lie the curved ribs of old wine barrels.",
	"K64":"A long sigh of wind winds up the stair. Grit rolls down a few steps and stops.",
	"K66":"The room is packed from wall to wall. Only a narrow path between the piles leaves room for your feet.",
	"K68":"Water seeps through the arch in a steady trickle. The air is cold against your teeth.",
	"K69":"Yellow lichen hangs from the ceiling. Its reflection floats in the puddles between rows of bunks.",
	"K70":"Broken fittings and splintered wood are strewn across the room. A door hangs askew on its hinges.",
	"K71":"A short, dark passage joins two pools of shadow. A draft brushes past your knees.",
	"K72":"Everything here sits square to the walls. The great table has been wiped clean, right down to the corners.",
	"K76":"Dark shapes jut above still, foul water. Your first step sets them rocking in the reflection of your light.",
	"K77":"A pair of wooden thrones overlooks the flooded chamber. Damp has split the wood of one armrest.",
	"K78":"A brazier burns in the center of the high chamber. A row of colored stones gleams in the firelight.",
	"K79":"The stone steps have worn smooth in the middle. A fringe of thick webbing clings to both walls.",
	"K81":"Raw rock closes in overhead. Deep tool marks run in parallel lines down the length of the tunnel.",
	"K83":"A dark spiral twists beyond the doorway. The first few steps are slippery with condensation.",
	"K84":"Stone pillars divide endless rows of sealed vaults. Something rustles high above the inscriptions as your voices echo away.",
	"O4":"The roof curves to a peak above your heads. The mill timbers shudder with each turn of the sails.",
	"Q1":"A stone dragon perches on a massive granite base. Its open mouth faces the steps.",
	"Q2":"Broad flagstones rise between two stone railings. The doors at the top dwarf the tallest member of the company.",
	"Q7":"Thin daylight slips between strips of velvet. Each gust lifts a little dust from the chairs.",
	"Q9":"Torn brown curtains hang at the windows of a round room. The thin mattresses smell of damp straw.",
	"Q10":"Overturned tables lie among broken dishes. A bent pot swings gently from a hook.",
	"Q11":"Five casks lie on wooden supports. The floor beneath them is stained a deep purple.",
	"Q17":"Narrow windows cut slashes of light across a dusty stair.",
	"Q20":"A red velvet curtain covers the south recess. The bottom edge is dark with dirt.",
	"Q21":"North of the hall a heavy curtain stirs against the stonework.",
	"Q22":"A tub stands against the wall. Pale streaks run down its sides from the rim.",
	"Q23":"Fragments of packing straw crunch underfoot. Cracked boxes lean against each other.",
	"Q24":"Beyond the rail the chapel opens below you. Your shadow falls across the floor far beneath.",
	"Q25":"A straight hall stretches ahead. The stonework is close set, the air still and cold.",
	"Q27":"A row of bed frames stands against the east wall. Old leather straps hang from their posts.",
	"Q28":"The bunks are empty. A little tuft of stuffing clings to a nail in the floor.",
	"Q32":"The outer wall has fallen in across the beds. Cold daylight lies on a field of broken stone.",
	"Q33":"A slanting mound of rubble fills the room. The sky shows through a jagged gap overhead.",
	"Q34":"A broken basin lies in pieces around the base of a tub. Rain has washed the porcelain clean.",
	"Q36":"The hall opens wide around a raised seat. A frayed banner hangs motionless above it.",
	"Q37":"Chairs stand at intervals down a long table. Tarnished fittings glimmer in the dark.",
	"Q38":"A narrow cupboard smells of old cloth. Dust lies thick on the shelves.",
	"Q39":"A massive bed stands in the dim light. Faded cloth trails from one post to the floor.",
	"Q40":"A writing desk stands among tall shelves. A loose page lifts, settles, then lifts again.",
	"Q41":"A heavy door opens on dressed stone. Your footsteps ring sharply in the little vault.",
	"Q42":"The frame of a vast bed lies in pieces. A strip of rich cloth is caught beneath a timber.",
	"Q46":"The remains of a great wooden frame sprawl across the roof. Its iron fittings are orange with rust.",
	"Q48":"The roof drops away at your feet. Loose chips of stone skitter out over the edge.",
	"Q49":"A tall door stands at the foot of the beacon tower. The air smells of rain.",
	"Q50":"The remains of a wooden stair cling to the tower wall. Open air yawns between the steps.",
	"Q51":"The wind blows over scattered debris. A sweep of grey rooftops lies below the landing.",
	"Q52":"Cold rain runs in little streams between the stones of the turret battlements.",
	"Q53":"The stairs end beneath the tower roof. Through the openings the valley stretches away into mist.",
	"S4":"The pool catches a clear blue light, though the sky is grey. An old shrine stands beside it.",
	"S5":"Each bend in the road takes you higher along the cliff. The village roofs fade below.",
	"S6":"The road climbs above the mist. A gate waits at the end of the last steep stretch.",
	"S8":"A path leads through a low gatehouse. On the other side is the smell of turned soil.",
	"S10":"Two wings of stone rise on either side of a high wall. The sound of the bell lingers here.",
	"S14":"The remains of an office lie in disorder. Scraps of paper curl up against the walls.",
	"S15":"Doors line both sides of the dark corridor. A voice behind one of them begins to sing.",
	"S16":"The stone steps end in the cool dark of a cellar. A trace of sour wine hangs in the air.",
	"S19":"The bunks have fallen into heaps of timber. Wisps of straw poke through the splinters.",
	"S20":"A counter turns a right angle across the office. The edge is worn smooth at elbow height.",
	"T5":"Ice rims the inside of the windows. Your breath drifts across the room in a white cloud.",
	"T6":"Tall gilded figures stand along the battlements. Frost has gathered on their shoulders.",
	"T8":"The low walls of the bridge have crumbled away in places. Snow blows sideways across the gap.",
	"T9":"One stone figure has fallen from the arch. Fragments of a face stare up from the snow.",
	"U1":"Black water laps at the foundations of the cottages. Reeds grow through the floors.",
	"U2":"Two ends of a great house stand above the marsh. In between there is only a tangle of wet timber.",
	"U3":"A crooked hut perches on the stump of a gigantic tree. Water drips from the ends of its roof.",
	"U5":"An upright stone looms in the fog. A woman’s face emerges as the mist shifts.",
	"U6":"A dozen mossy stones stand in a ring. The grass inside it bends in the breeze.",
	"V1":"A bright wagon rests on the shore. The wheels have sunk into the soft earth beside the lake.",
	"V3":"The scaffolding creaks against the tower. Damp has softened the ends of the beams.",
	"V4":"Rubble covers the flagstones. Four great chains hang down through the open shaft.",
	"V5":"Thick webs crisscross a dusty floor. Lake water glints through a gap in the stones.",
	"V6":"Wind comes straight through the broken walls. Only a few boards remain beneath your feet.",
	"W1":"Two broad stalls smell of hay and warm leather. A harness hangs ready on a peg.",
	"W2":"A wagon stands beneath the loading beam. Three barrels ride side by side in the bed.",
	"W3":"Iron hoops and strips of oak lie sorted by size. Fresh shavings curl around a workbench.",
	"W4":"Rows of clean barrels flank a narrow stair. The air smells of newly cut wood.",
	"W5":"Broad tubs stand on the flagstones. A breeze brings the smell of grapes in from the vineyard.",
	"W6":"Moss fills the seams in a round stone well. The rope is dark with water.",
	"W8":"Empty hooks cast long shadows across the shelves. A layer of dust has settled between them.",
	"W10":"Light through a dirty window catches the gleam of glass. A cold furnace dominates the workshop.",
	"W11":"Windows in the turret give you a turning view of the vineyard as you climb.",
	"W12":"The wooden floor coils around the turret. Scuffed tracks follow its slope.",
	"W13":"A thick layer of moss covers the walls of the cellar stairs. The stones are slick underfoot.",
	"W14":"Arched bays stretch into the cellar. Dusty circles mark the places where barrels once stood.",
	"W17":"A broad bed stands by the window. A rumpled blanket hangs almost to the floor.",
	"W18":"Chairs crowd a long kitchen table. An iron pot hangs above the hearth.",
	"W19":"Two pairs of bunks fill the sleeping quarters. A small chest sits against the wall.",
	"X3":"Splintered boards cover the floor of the barracks. Frost glitters along their broken edges.",
	"X6":"A rough opening gapes in the wall of the bare chamber. A fine drift of grit has gathered below it.",
	"X7":"Round niches pierce the south wall in neat rows. Dust lies deep inside them.",
	"X8":"Light slips across glazed amber walls. Every moving hand leaves a second, duller reflection.",
	"X11":"A black marble balcony overlooks the temple. The cold railing stings your fingers.",
	"X12":"The entrance widens into a plain stone chamber. A thin line of ice runs along the floor.",
	"X13":"A single slit admits a blade of light. There is room for the company to stand only in file.",
	"X17":"The hall stretches into the distance. Small flaws in the amber catch the light like embers.",
	"X18":"A short passage of bare stone breaks the long sweep of amber. Footsteps sound different here.",
	"X19":"Stone blocks rise like tables from the floor. Little glass fragments sparkle at their feet.",
	"X20":"A castle in miniature towers over your heads. Even its smallest windows have been cut into the stone.",
	"X21":"Three runs of stairs turn at square landings. The last few steps vanish into shadow.",
	"X23":"Polished black stone hangs over the northwest corner of the temple. Sound travels up clearly from below.",
	"X24":"An eastern vestibule opens into a bare stone chamber. A low ridge of frost marks the threshold.",
	"X29":"Dust and strands of web fill a small empty room. The air is quite still.",
	"X32":"A skin of amber covers the ceiling and walls. In its depths dark streaks twist like roots.",
	"X35":"The remains of old furniture lie in a drift of grey fragments. A still figure stands among them.",
	"X36":"The ceiling glitters with amber. Each pool of lamplight melts into the next along the western wall.",
	"X37":"A bed and chairs of pale wood have collapsed into a single tangled heap.",
	"X38":"A bed carved from white marble stands alone. The pillow has been chiseled from the same cold stone.",
	"X39":"Broken amber doors lie scattered across a wide chamber. The pieces ring like glass underfoot.",
	"X41":"The floor splits apart along a deep seam. A current of bitterly cold air rises through it.",
	"X42":"Gold marble steps descend beside a polished black railing. Amber glows faintly at the bottom.",
	"Y1":"The trail climbs out of thick woods. Above you the exposed slope runs to a line of grey stones.",
	"Y2":"Two circles of burial mounds follow the curve of the hill. Muddy tracks weave between them.",
	"Y3":"Black boulders ring the summit. The wind carries the smell of wet earth and woodsmoke.",
	"Y4":"Bare branches twist together above the southern slope. One tree rises far above the rest.",
	"Z1":"A stone wolf’s open jaws frame the cavern. The wind makes a low whistle between its teeth.",
	"Z4":"Grey daylight comes through a crack overhead. Clear water wells up between the rocks.",
	"Z5":"Torchlight flickers down a maze of passages. A distant echo makes it hard to tell how far they run.",
	"Z7":"Rough steps descend to a cave lit with torches. A dark shape towers over the stone shrine.",
	"Z8":"Stones form a broad circle on the rocky shelf. The ground inside has been trampled flat."
}

const CONDITIONAL=["11","14","15","18","26","28","29","31","33","34"]
const AFTER={
	"room_11":"The last gauntlet rolls to the banister. There is nothing inside the armor.",
	"room_14":"Broken bristles settle over the folded linen.",
	"room_15":"The air warms. Somewhere in the house a cradle gives one last creak.",
	"room_28":"The scraping in the larder has stopped. Only the slow drip of water remains.",
	"room_29":"Clods of wet earth litter the crossing. The chant continues without missing a beat.",
	"room_31":"As the last shadow thins, the crystal rolls free of the carved fingers.",
	"room_33":"The jaws go slack. Your companion pulls free. Behind the crumpled hide, the southwest passage lies open.",
	"room_34":"Two torn robes lie in the dirt below the broken wall. The footlocker is yours to search."
}
const BEATS={
	"11":"Iron grinds on iron. An empty visor swings toward you. The suit of armor steps off its stand and lunges!",
	"14":"The broom snaps upright. Its handle cracks against the shelf beside your head. Soap and splinters shower the floor as it swings again!",
	"15":"You ease the little door open. A woman bends over the cradle. She turns, and you can see the bars of the crib through her face. She flies at you, screaming!",
	"18":"The sheet falls away from a woman’s bones. A cold hand closes over yours. A pale face rises through the lid of the trunk, screaming!",
	"28":"The stone above you ripples. Four tentacles peel away from the rock and a hooked beak snaps shut inches from your face!",
	"29":"The dirt heaves under your feet. A hand breaks through, then another. Four bodies drag themselves out of the crossing, snapping at your legs!",
	"31":"As your fingers close on the crystal, the lantern dims. Five long shadows slip free of the statue and spread around you.",
	"34":"You lift the cloak. A fist punches through the packed earth beside the bed. Two figures in rotting robes claw their way into the room, teeth bared!"
}
const CHOICES={"15":"Open the little painted door","18":"Unwrap the bundle in the trunk","31":"Lift the crystal from the statue’s hand","34":"Take the folded cloak from the footlocker"}
const EVENTS={"11":"room_11","14":"room_14","15":"room_15","18":"room_15","28":"room_28","29":"room_29","31":"room_31","33":"room_33","34":"room_34"}
const SOUTHWEST=Vector2i(-2,2)
static func describe(g,k):
	if g.campaign.location=="house":
		if k=="33" and g.flag("room_33_clear"):return OBSERVED[k].get_slice(" A wooden door",0)+" The southwest opening is bare. A strip of hide still clings to the jamb."
		if k=="11" and g.flag("room_11_clear"):return "An empty breastplate lies among the torn webs. The curved banister looks down on the red stairs."
		if k=="14" and g.flag("room_14_clear"):return "Broken wood and yellow soap litter the floor under the shelves."
		if k=="26" and g.flag("pit_known"):return "The old planks lie broken over a deep pit. Your crossing is marked and secure."
		if k=="29" and g.flag("room_29_clear"):return "Four ragged holes gape in the earth at the crossing. Chanting drifts in from the north."
		if k=="31" and g.flag("room_31_clear"):return OBSERVED[k].get_slice(" The other",0)+" Its other hand is empty."
		if k=="15" and g.flag("room_15_clear"):return "Through the open nursery door you see a cradle draped with webs. A bundle of blankets lies in it."
		if k=="18" and g.flag("room_15_clear"):return "A trunk stands behind sheeted furniture. The room is silent."
		if k=="34" and g.flag("room_34_clear"):return "Two holes gape in the earthen wall. Between the fallen clods the open footlocker rests at the foot of the bed."
	if k=="Crypt 31":return "Mountains of painted coins gleam along the walls. No coffin stands in the pale wash of reflected gold."
	if k=="K61":return "An iron chain slips into the ceiling. The sound of a gear turning somewhere far overhead echoes against the walls."
	if k=="Crypt 1":return "Cold air curls around your ankles at the foot of an old stone slab. Its lettering has worn almost smooth."
	return OBSERVED.get(k,"")

static func install(g):
	if not g.modules.has("strahd"):return
	var m=g.modules.strahd
	# Keep the old key readable by suspended 3.18 battles.
	m.encounters.room_11=m.encounters.room_3.duplicate(true)
	m.encounters.room_11.name="The balcony"
	m.encounters.room_29.monsters=["Ghoul","Ghoul","Ghoul","Ghoul"]
	m.encounters.room_31.monsters=["Shadow","Shadow","Shadow","Shadow","Shadow"]
	for a in [["14","Flying Broom",17,15,["Slam",1,4,5,3],"1/4",[10,17,10,1,5,1],"Small Construct",0],
			["28","Grick",27,14,["Tentacles",2,6,4,2],"2",[14,14,11,3,14,5],"Medium Monstrosity",30],
			["33","Mimic",58,12,["Bite",1,8,5,3],"2",[17,12,15,5,13,8],"Medium Monstrosity",15]]:
		var f={"kind":a[1],"max_hp":a[2],"hp":a[2],"ac":a[3],"natural_ac":a[3],"melee":a[4],"cr":a[5],"stats":a[6],"race":a[7],"speed":a[8],"ranged_attack":[],"traits_list":[]}
		if a[0]=="33":f.defenses=[["acid"],[],[]]
		if a[0]=="14":
			f.fly_speed=50
			f.traits_list=["multi"]
		m.foes[a[1]]=f
		m.encounters["room_"+a[0]]={"name":{"14":"The linen shelves","28":"The larder","33":"The hungry door"}[a[0]],"monsters":[a[1]],"size":[12,10],"goal":"Survive the encounter.","return":"house"}
	var den=m.encounters.room_33
	den.tiles=[[5,4,"table"],[6,4,"table"],[4,4,"table"],[7,4,"table"],[1,1,"barrel"],[10,8,"barrel"]]
	den.hero_spawns=[[2,8],[3,7],[3,8],[4,7]]
	den.enemy_spawns=[[1,8]]

static func action(g,page,id):
	if id in CHOICES and not g.flag(EVENTS[id]+"_clear"):
		if id=="34":g.label(page,"Inside the lid lies a neatly folded cloak. Glass bottles knock together underneath it.",16)
		g.adventure_choice(page,CHOICES[id],trigger.bind(g,id))
	if id=="34" and g.flag("room_34_clear") and not g.flag("locker_taken"):
		g.adventure_choice(page,"Collect the contents of the footlocker",locker.bind(g))

static func locker(g):
	if g.DM.locked(g) or g.campaign.location!="house" or g.Routes.current(g)!="34" or g.flag("locker_taken") or not g.flag("room_34_clear"):return
	for h in g.adventure_members():
		if h.hp<=0 or h.get("dead",false):continue
		var items=["Cloak of Protection","Potion of Healing","Potion of Healing","Potion of Healing","Potion of Healing","Chain Shirt","Mess kit","Alchemist’s fire","Bullseye lantern","Thieves’ tools","Yellow spellbook"]
		g.set_flag("locker_taken")
		g.note("Footlocker   •   "+g.Carry.award(g,items,h))
		g.checkpoint()
		g.show_exploration()
		return

static func lead(g):
	for h in g.adventure_members():
		if h.hp>0 and not h.get("dead",false):return h
	return {}

static func trigger(g,id):
	if g.DM.locked(g) or g.campaign.location!="house" or not g.party_conscious() or g.flag(EVENTS[id]+"_clear"):return
	var here=g.Routes.current(g)
	if here!=id and not (here=="31" and id=="33"):return
	var text=BEATS.get(id,"")
	if id=="33":
		var h=lead(g)
		g.campaign.door_hand=h.id
		text="%s reaches for the latch. The wood gives like warm wax and grips tight around their fingers. The grain splits into two rows of teeth and the whole door folds forward!\n\nTHE DOOR IS A MIMIC!\n\n%s is stuck to its hide. The company is caught by surprise."%[h.name,h.name]
	g.DM.erupt(g,EVENTS[id],text)

static func contact(map):
	var g=map.g
	var k=map.here
	if map.zone!="house" or map.cells.get(map.at,"")!=k:return
	var d=map.at-map.center(k)
	if k not in ["11","14","28","29"] or g.flag(EVENTS[k]+"_clear"):return
	var prop={"11":Vector2i(-2,-1),"14":Vector2i(2,0),"28":Vector2i(0,-2),"29":Vector2i.ZERO}[k]
	if maxi(absi(d.x-prop.x),absi(d.y-prop.y))<=(0 if k=="29" else 1):trigger(g,k)

static func investigate(g,id):
	if id!="31" or g.campaign.location!="house" or g.flag("survey_"+id):return ""
	g.set_flag("survey_"+id)
	for h in g.adventure_members():
		if h.hp<=0 or h.get("dead",false):continue
		var die=g.ExtendedSpecies.check_roll(g,h,"Perception").die
		var bonus=g.skill_modifier(h,"Perception")
		var roll=die+bonus
		preload("res://adventure_roll.gd").notify_roll(g,{"hero":h.name,"skill":"Perception","die":die,"bonus":bonus,"dc":10,"passed":roll>=10,"message":"A concealed door opens onto a narrow stair." if roll>=10 else "You do not spot a hidden opening."})
		if id=="31" and roll>=10 and not g.flag("shrine_door"):
			g.set_flag("shrine_door")
			return h.name+" brushes clay from a line in the wall. A wooden door creaks open onto a narrow stair."
	return ""

static func break_free(g,i):
	var u=g.units[i]
	var bonus=maxi(g.skill_modifier(u,"Athletics"),g.skill_modifier(u,"Acrobatics"))
	var rolled=g.ExtendedSpecies.check_roll(g,u,"Athletics" if g.skill_modifier(u,"Athletics")>=g.skill_modifier(u,"Acrobatics") else "Acrobatics",{"escape":true},false,true)
	var a=rolled.first;var b=rolled.second
	var total=rolled.die+bonus
	if total>=13:
		u.adhered=false
		u.remaining=g.effective_speed(i)
	var trace={"who":i,"first":a,"second":b,"mode":rolled.mode}
	await g.check_animation(u.pos,total,13,bonus,g.generation,"BREAK FREE",{},trace)

# Mark an objective by the visible object until the conversation resolves it.
const PENDING={
	"cult":"The flooded altar","escape":"The front door","heart":"A pulse in the tower",
	"gertruda":"The bedchamber","rictavio":"A traveler at the inn","abbot":"The abbey hall",
	"vats":"Examine the wine","ritual":"The circle on the hill","lich":"Speak with the scholar",
	"ez":"A visitor upstairs","gift":"The amber blocks","coffin":"The stone coffin",
	"roc":"Cross the bridge","huts":"The hut in the marsh","final":"The room in the cards"
}
static func title(g,e):
	return e.title if g.flag(e.key) else PENDING.get(e.key,e.title)

extends RefCounted

# Display only. Unit names, combat IDs, sizes and save data stay untouched.
# Some source books give only a military rank or occupation in the name field.
# Look up these titles by book so unrelated records never inherit the ancestry.
const ROLES={
	"ccdx":{
		"Light Cavalry":["Dragonborn Light Cavalry","Dragonborn","A red-scaled dragonborn wears the light armor of a mounted scout. As the rider lowers a curved saber, sparks flicker between sharp teeth."],
		"Heavy Cavalry":["Dragonborn Heavy Cavalry","Dragonborn","Overlapping splints cover a dragonborn lancer from throat to knee. Heat shimmers above the rim of the shield."],
		"Edjet":["Dragonborn Edjet","Dragonborn","The rings of a chain shirt rasp against scales. This dragonborn soldier handles a halberd with the practiced economy of a veteran in a crowded line."],
		"Elementalist":["Dragonborn Elementalist","Dragonborn","A dragonborn in studded leather traces a sign with the tip of a scimitar. Each of these warriors devotes a lifetime to the study of a single element."],
		"Black Sun Priestess":["Orc Priestess of the Black Sun","Orc","An orc priestess marks the rhythm of a prayer by thumping a greatclub against the ground. The beat is getting faster."],
		"Junk Shaman":["Kobold Junk Shaman","Kobold","Scraps of bent metal clink in the kobold’s pockets. A few pieces twitch in answer to a whispered command."],
		"Knight of the Road":["Shadow Fey Knight of the Road","Shadow Fey","A road-worn knight stands half in shadow. The long, fine features and the faint glimmer in the eyes betray the rider’s fey blood."],
		"Pattern Dancer":["Shadow Fey Pattern Dancer","Shadow Fey","The shadow fey takes three small steps and turns on one heel. The point of a shortsword traces the same pattern in the air."],
		"The Barbed":["The Barbed","Kobold","A small kobold bristles with sharp barbs. It crowds in close, looking for a chance to rake them across exposed skin."]
	},
	"tob-2023":{
		"Alchemist":["Kobold Alchemist","Kobold","The kobold cradles a stoppered flask with both hands. A yellow stain creeps through the cork, filling the air with a sharp chemical tang."],
		"Chieftain":["Kobold Chieftain","Kobold","A high, piercing call carries over the din. The little chieftain holds a spear low and keeps one claw on a catch inside the shield."],
		"Trapsmith":["Kobold Trapsmith","Kobold","The kobold sorts wire, nails and bits of spring steel by touch, all the while watching where you put your feet."],
		"Duelist":["Shadow Fey Duelist","Shadow Fey","A slender fey salutes you with a rapier. Its shadow finishes the gesture a moment later."],
		"Enchantress":["Shadow Fey Enchantress","Shadow Fey","The enchantress speaks in a whisper that sounds very close to your ear. Her fingers rest lightly on the guard of a rapier."],
		"Forest Hunter":["Shadow Fey Forest Hunter","Shadow Fey","A longbow rises from the shadows. The fey holding it has already picked a path through the undergrowth."],
		"Guardian":["Shadow Fey Guardian","Shadow Fey","The fey sets a long pike across the approach. Every small shift keeps its point between you and the figures behind it."],
		"Greyfur":["Greyfur","Lemurfolk","A grey-furred spellcaster leans on a staff. Folds of skin stretch between the limbs as the lemurfolk raises one arm."],
		"Corrupted Chieftain":["Corrupted Ogre Chieftain","Ogre","Dark veins stand out against the ogre’s skin. A barked order is enough to make the nearest warriors straighten up."]
	}
}

# Short observations shared by the arena and adventures. A type label here
# only fills in the broad 'Barovia' placeholder used on adventure records.
const NOTES={
	"Goblin":"A wiry goblin peers out from cover. Its eyes keep slipping back to the nearest way out.",
	"Goblin Warrior":"A scarred little fighter keeps a shortbow close and a curved blade closer. Its ears turn toward every footfall.",
	"Goblin Boss":"The biggest goblin has the cleanest boots. One sharp whistle sends the others scrambling into position.",
	"Kobold Sorcerer":"A little scaled spellcaster cups a flame between its claws. It spits out a word, and the flame splits into bright, darting bolts.",
	"Kobold Warrior":"A small, scaled fighter ducks low. It watches its companions for the moment to rush in.",
	"Giant Centipede":"Rows of jointed legs ripple along a glossy shell. A bead of venom hangs from the hooks beneath its head.",
	"Giant Inferno Spider":"Orange light pulses through the spider’s swollen abdomen. A strand of silk touches the floor and begins to smolder.",
	"Wolf":"The wolf lowers its head and circles. Every few steps it glances to one side, keeping track of the pack.",
	"Giant Rat":"Long whiskers sweep the ground. The rat’s yellow incisors meet with a click loud enough to hear over its scurrying feet.",
	"Skeleton":"Bare joints knock together as old bones turn toward you. The empty sockets track your every step.",
	"Zombie":"One foot drags behind a grey, swollen corpse. The smell reaches you well before its outstretched hands.",
	"Bandit":"This road thief keeps glancing at your purse, then at your sword hand. The second look lasts longer.",
	"Ogre":"A broad-shouldered brute looms overhead. There are old dents in its club deep enough to fit a thumb.",
	"Black Bear":"The bear lifts its nose and draws a long breath. Powerful forepaws press deep into the earth.",
	"Noble":"Fine cloth and an expensive hilt catch the light. The easy balance of this aristocrat suggests years of fencing lessons.",
	"Dire Wolf":"Big enough to look a rider in the eye, this wolf moves with surprising quiet. Its jaws could close around an entire thigh.",
	"Giant Spider":"A faint vibration travels along a thread at your ankle. Eight dark eyes turn toward the source.",
	"Brown Bear":"A heavy ridge of muscle rises behind the bear’s neck. It blows air through its nose and sets its forepaws wide.",
	"Bugbear Warrior":"Long arms hang almost to the ground beneath a coat of shaggy hair. The bugbear closes the distance with barely a sound.",
	"Hobgoblin Warrior":"A disciplined soldier checks the line to either side. Its feet move first and its weapon follows in one measured motion.",
	"Orc":"A tusked warrior rolls a stiff shoulder and shifts into a forward stance. A deep breath swells the broad chest.",
	"Ghoul":"A long tongue searches between jagged teeth. The smell of old graves clings to the corpse-eater’s fingers.",
	"Wight":"A dead soldier raises its head. Behind the sunken eyes is a cold intelligence that still remembers the drill yard.",
	"Mimic":"The surface ripples like wet leather. A seam peels open to reveal a sticky tongue and two uneven rows of teeth.",
	"Troll":"A lanky brute stoops under the weight of its long arms. Torn flesh gathers itself back together as you watch.",
	"Owlbear":"A hooked beak opens in a shriek that ends in a bear’s roar. Feathers stand on end across its massive shoulders.",
	"Minotaur":"A bull’s head turns atop a powerful, upright body. One hoof scrapes the ground as the horns tip forward.",
	"Green Dragon Wyrmling":"The young dragon’s scales have the sheen of wet leaves. A bitter green vapor curls from its nostrils.",
	"Young Red Dragon":"Red scales climb in ridges along a long neck. The air grows hot as the dragon fills its lungs.",
	"Armored Wolf":"Straps hold plates of armor snug against the wolf’s ribs. Someone has taken care to leave its shoulders free to run.",
	"Wounded Owlbear":"Dark blood mats the feathers on one side of the owlbear’s body. It keeps that flank turned away from you.",
	"Flame":"An enormous wolf bares its teeth. Firelight shines up through its jaws and the air smells of singed fur.",
	"Bolt":"Blue sparks jump between the tips of the great wolf’s ears. Static lifts the hair on your arms each time it growls.",
	"Amber Golem":"A figure of cloudy amber moves with a grinding sound. Tiny shapes hang motionless deep inside its translucent chest.",
	"Animated Armor":"A suit of plate turns with a squeal of rusted hinges. Through the open visor you can see the back of the helmet.",
	"Arcanaloth":"A jackal-faced fiend smooths one sleeve before raising a claw. Its eyes follow the movements of your spellcasters.",
	"Baba Lysaga":"An old woman mutters to herself in a cracked, almost tender voice. Her hands draw precise, deliberate shapes in the air.",
	"Barovian Witch":"A smell of crushed herbs rises from the witch’s clothes. The muttering grows clearer as her fingers twist into a sign.",
	"Berserker":"The warrior works up a rhythm with heavy, stamping feet. Each breath comes out as a short, fierce shout.",
	"Creeping Hut":"The whole building lists to one side. Roots as thick as tree trunks wrench free of the mud and take another step.",
	"Cult Fanatic":"An oath spills out in a single practiced breath. White knuckles tighten around the hilt of a knife.",
	"Dretch":"A squat demon shuffles forward on crooked legs. Its loose skin glistens beneath a haze of foul air.",
	"Druid":"There is soil beneath the druid’s nails and fresh sap on the staff. Nearby leaves turn as if listening.",
	"Exethanter":"Dry parchment rustles as a skeletal scholar turns. One bony finger keeps a place on a page only he can see.",
	"Flameskull":"Green fire pours through the eye sockets of a floating skull. Its teeth chatter through the syllables of a spell.",
	"Flesh Golem":"Heavy stitches join limbs of different lengths. A low groan escapes each time the creature puts weight on the shorter leg.",
	"Gargoyle":"A shower of grit falls from a stone wing. The carved face above it slowly rearranges itself into a grin.",
	"Ghast":"A choking stink of decay announces the ghast. Its long fingers twitch with a hungry impatience.",
	"Guard":"The guard plants both feet and levels a spear. The worn grip shows exactly where the hands belong.",
	"Izek Strazni":"One of the man’s arms is thick with red scales and ends in claws. A flicker of fire plays across the palm.",
	"Kiril":"A heavy-set pack leader tests the air. A low warning passes between his teeth as he watches you spread out.",
	"Lorghoth":"Rotten reeds and sodden roots heave themselves into a mound. Water pours from the hollow where a face might be.",
	"Mad Mage":"An unkempt wizard stops mid-sentence and looks straight through you. The next few words make your teeth hum.",
	"Mongrelfolk":"An odd assortment of animal features meets in a single face. One quick, alert eye follows your hands.",
	"Needle Blight":"A dry thicket unfolds into a walking figure. Hundreds of stiff needles rattle along its arms.",
	"Night Hag":"A bent figure draws long, dark nails across a leathery palm. Her laugh has the familiar sound of a half-remembered nightmare.",
	"Phantom Warrior":"Pale armor takes shape around a soldier’s outline. A blade slides free without a sound.",
	"Rahadin":"A dusk elf stands perfectly still, one hand near his blade. As you draw closer, distant screams become a terrible chorus.",
	"Revenant":"The corpse walks with a soldier’s purpose. Its gaze settles on a single face and stays there.",
	"Roc":"The shadow of an enormous bird crosses the ground. Each curved talon looks large enough to close around a horse.",
	"Scarecrow":"Straw spills from a split sleeve as the figure lifts its arm. Something behind the stitched face is looking back.",
	"Shadow":"A patch of darkness detaches itself from the floor. Its fingers stretch toward your own shadow.",
	"Specter":"A translucent face wavers into view. Your breath turns white as the apparition reaches through the cold air.",
	"Strahd Zombie":"A corpse in torn livery lurches forward. A hand hangs by a strip of skin, the fingers still grasping.",
	"Strahd von Zarovich":"The count straightens a cuff and waits for you to meet his eyes. For all his courtly poise, he casts no shadow.",
	"The Abbot":"A serene figure studies you with the patient attention of a surgeon. His smile holds steady even as the fighting starts.",
	"Twig Blight":"A bundle of dry twigs unknots itself and stands. Little branches curl into grasping fingers.",
	"Vampire Spawn":"A pale figure moves in sudden, impossibly quick steps. Its eyes follow the pulse in your throat.",
	"Vine Blight":"Green tendrils twist together into a shambling body. The trailing vines keep inching closer to your boots.",
	"Vrock":"A towering, vulture-headed demon spreads ragged wings. A fine dust shakes loose from its feathers.",
	"Werewolf":"A wolf’s muzzle juts from a broad, upright frame. The long claws curl and uncurl like human fingers.",
	"Wintersplinter":"An immense tree tears itself out of the earth. Its limbs creak like the timbers of a ship caught in a gale."
}
const BAROVIA={
	"Construct":["Amber Golem","Animated Armor","Creeping Hut","Flesh Golem","Scarecrow"],
	"Fiend":["Arcanaloth","Dretch","Night Hag","Vrock"],
	"Humanoid":["Baba Lysaga","Barovian Witch","Berserker","Cult Fanatic","Druid","Guard","Izek Strazni","Kiril","Mad Mage","Mongrelfolk","Rahadin","Werewolf"],
	"Undead":["Exethanter","Flameskull","Ghast","Phantom Warrior","Revenant","Shadow","Specter","Strahd Zombie","Strahd von Zarovich","Vampire Spawn"],
	"Elemental":["Gargoyle"],"Plant":["Lorghoth","Needle Blight","Twig Blight","Vine Blight","Wintersplinter"],
	"Monstrosity":["Roc"],"Celestial":["The Abbot"]
}

const FAMILIAR={
	"Death Dog":"Two snarling heads pull against a single pair of shoulders. One muzzle tests the air while the other snaps at your heels.",
	"Bar Brawl":"A tangle of tavern patrons surges across the floor. A barstool rises above the crowd, followed by a chorus of shouted encouragement.",
	"Commoner":"A local in ordinary work clothes shifts from one foot to the other, trying to look braver than they feel.",
	"Archmage":"The old spellcaster barely moves. Several intricate patterns of light are already forming in the air.",
	"Tarrasque":"At first the ridged shell looks like a line of hills. Then the ground heaves and a horned head rises above it.",
	"Gorgon":"An immense bull paws the ground. Plates of metal slide over one another beneath its hide, and a grey vapor leaks from its nostrils.",
	"Chimera":"A lion’s growl, a goat’s bleat and a reptilian hiss issue from three heads sharing a single winged body.",
	"Frog":"Two round eyes rise above a broad mouth. The little amphibian tucks its legs under itself, ready to spring.",
	"Swarm of Crawling Claws":"A tide of severed hands scuttles forward on fingertips. Nails scratch at the ground as the first few start to climb.",
	"Ghost Dragon":"Through the ribs of a great translucent dragon you can see its wings moving on the far side.",
	"Animated Instrument, Symphony":"A jumble of instruments rises into the air. Each tries to tune itself over the shriek of all the others.",
	"Assassin":"A gloved hand brushes a concealed blade. The assassin has been watching the gaps in your armor.",
	"Bandit Captain":"The others wait for this outlaw’s nod. A faded scar cuts through one eyebrow, and the weapon hand never quite relaxes.",
	"Basilisk":"A low, many-legged reptile drags its belly along the ground. Its pale eyes seek yours with unsettling patience.",
	"Cockatrice":"The head of a fighting cock sits above leathery wings and a twisting, reptilian tail. The beak snaps shut with a dry clack.",
	"Displacer Beast":"A great dark cat crouches beneath two barbed tentacles. Its paws seem to land a little to one side of the prints they leave.",
	"Erinyes":"A winged devil in gleaming armor holds perfectly still in the air. A slow beat of enormous wings betrays how quickly that distance could vanish.",
	"Gelatinous Cube":"Dust and small bones hang suspended in empty air. Then a perfectly straight edge catches the light and the whole mass slides forward.",
	"Giant Bat":"Thin ears swivel toward the scrape of a boot. A single hard beat of leathery wings sends a draft across your face.",
	"Giant Constrictor Snake":"A long, heavy coil unwinds without a sound. The blunt head stays almost still while the rest of the snake draws closer.",
	"Giant Scorpion":"A segmented tail arches high over a pair of heavy pincers. A clear drop swells at the tip of the stinger.",
	"Gnoll":"A hyena-like hunter hunches forward. Its jaws part in a high, breathless cackle.",
	"Griffon":"An eagle’s hooked beak and broad wings rise above the tawny hindquarters of a lion. The front talons flex one at a time.",
	"Harpy":"A woman’s voice issues from a ragged, birdlike shape. There is a surprisingly sweet note beneath the rasp.",
	"Hell Hound":"An enormous black hound pants smoke. With each breath you catch a glimpse of the furnace behind its teeth.",
	"Hippogriff":"The creature paws the ground with an eagle’s talons. Behind the folded wings a horse’s tail swishes impatiently.",
	"Hydra":"Several long necks rise from a single reptilian body. The heads watch different members of the party.",
	"Imp":"A little horned devil grins from ear to ear. A needle-sharp tail curls up behind one shoulder.",
	"Kobold":"A slight, scaly figure keeps low to the ground. Its long snout turns at every small sound.",
	"Lich":"Jewelry hangs loose on a dead spellcaster’s hands. Points of cold light burn deep in the skull.",
	"Mage":"The spellcaster measures the distance between you with two fingers. A few soft syllables make the air tighten.",
	"Medusa":"What looked like hair begins to coil and hiss. Small, bright eyes open all around the woman’s face.",
	"Merfolk":"A broad tail tapers into translucent fins. Water beads along a line of scales beneath the ribs.",
	"Mummy":"The dry smell of resin rises from layers of stained linen. A thin rattle escapes from somewhere inside the wrappings.",
	"Phase Spider":"For a heartbeat the spider’s pale legs are visible through its own body. Then all eight feet touch down at once.",
	"Purple Worm":"The ground hums beneath your boots. A vast ring of teeth opens at the end of a segmented purple body.",
	"Rust Monster":"An insect-like creature sweeps feathery feelers across the floor. They turn sharply toward the sound of metal.",
	"Shambling Mound":"A heap of waterlogged vegetation folds in on itself and rises. A sour marsh smell comes with it.",
	"Stirge":"Two pairs of wings beat to a thin whine. A long, hollow spike probes the air beneath the creature’s eyes.",
	"Swarm of Rats":"The first rat disappears beneath a second, then a dozen more. The whole mass pours forward in a wave of teeth and tails.",
	"Vampire":"The pale stranger looks almost warm in the low light. A smile reveals the long points of two perfect teeth.",
	"Warhorse":"Tack creaks across a deep chest. The horse keeps its head steady even at the clash of steel.",
	"Will-o'-Wisp":"A wandering light sways just out of reach. Nothing seems to be holding it up.",
	"Wraith":"A ragged silhouette hangs above the ground. The light dims around its trailing edges.",
	"Wyvern":"Two clawed feet fold beneath a long, winged body. A venomous barb swings at the end of its tail."
}
const BREATH_SIGNS={
	"fire":"An orange glow flares deep in its throat as it draws breath.",
	"lightning":"A blue spark leaps across its jaws and the air smells of a coming storm.",
	"cold":"A crust of frost forms around its mouth with every breath.",
	"frost":"Its breath falls in tiny crystals that melt on the ground.",
	"acid":"A sharp-smelling drop falls from its jaw and hisses where it lands.",
	"poison":"A sickly haze curls from its nostrils and catches at the back of your throat.",
	"steam":"A jet of hot vapor escapes between its teeth.",
	"molten":"Threads of glowing liquid stretch between its teeth.",
	"tidal":"The air tastes of salt. You hear the rush of water as it opens its mouth.",
	"concussive":"You feel the deep rumble of its breathing in your ribs."
}
const TELLS={
	"Swarm":"From a distance it looks like a single moving shape. Up close you can make out hundreds of small bodies.",
	"False Appearance":"You looked straight past it a moment ago. Then one small movement gave it away.",
	"Web Walker":"Its feet rest on strands of silk so fine they are visible only when they catch the light.",
	"Incorporeal Movement":"Part of its outline sinks into solid matter and slips out again without a sound.",
	"Amorphous":"Its body thins to a quivering film at the edges, feeling its way into every crack.",
	"Echolocation":"You hear a series of tiny clicks. The creature turns before the last echo fades.",
	"Blood Frenzy":"At the first scent of blood its movements become quick and erratic.",
	"Blood Sense":"Its attention sharpens at the faintest trace of blood.",
	"Mimicry":"A familiar sound comes back to you from the wrong direction, perfect down to the last detail.",
	"Earth Glide":"The ground ripples around it like the surface of a pond.",
	"Regeneration":"An old wound pulls itself closed, leaving a thin line of new flesh.",
	"Spider Climb":"It finds purchase on a sheer surface as easily as on level ground.",
	"Keen Hearing and Smell":"It turns at the creak of a belt and pauses to test the air.",
	"Keen Smell":"Its head swings slowly from side to side, following a scent.",
	"Pack Tactics":"It edges around your flank, watching its companions for the right moment to close in.",
	"Pounce":"Its weight settles back. Every muscle is drawn tight for the spring.",
	"Trampling Charge":"A heavy foot stamps twice as it lines up a clear run.",
	"Charge":"It takes a few short steps, lining up a straight run at you.",
	"Flyby":"It sweeps in low, already banking for another pass.",
	"Sunlight Sensitivity":"It flinches at the brightest light and keeps to the darker side of the path.",
	"Illumination":"A steady glow spills from its body, throwing long shadows as it moves.",
	"Amphibious":"It draws air as easily as it breathes beneath the water.",
	"Siege Monster":"Deep gouges in the ground give some idea of what this creature could do to a gate.",
	"Standing Leap":"It bunches up as if ready to spring straight from a standstill.",
	"Keen Sight":"Its gaze follows even the slightest movement at the edge of the fight.",
	"Shapechanger":"For an instant the outline wavers, as though another shape were pressing through.",
	"Innate Spellcasting":"A ripple of magic follows its slightest movement, as natural to it as breathing.",
	"Spellcasting":"A few measured syllables hang in the air. You recognize the opening cadence of a spell."
}
const FORMS={
	"beast":["It pauses long enough to judge your distance, then moves again.","It tests the air and shifts its weight at the sound of your approach."],
	"dragon":["Overlapping scales slide across one another with the sound of coins spilling from a purse.","A long neck turns with slow precision. One bright eye measures the distance between you."],
	"humanoid":["A practiced fighter shifts into a balanced stance and watches your hands.","The figure takes a cautious step back, keeping the whole party in view."],
	"monstrosity":["Something about the creature’s proportions looks wrong. It moves much faster than its shape suggests.","Its strange silhouette changes as it turns, revealing the full length of its body."],
	"undead":["A faint smell of the grave clings to it as it moves.","It holds unnaturally still between movements. There is no wasted motion, no hint of fatigue."],
	"fiend":["A bitter smell hangs in the air where the fiend has passed.","A low sound, almost a laugh, comes from the fiend as it sizes you up."],
	"fey":["A faint scent of crushed leaves drifts past. The fey watches you with open curiosity.","There is an odd, lilting rhythm to the way this fey moves."],
	"construct":["The thing moves in precise, repeated motions. Each one stops at exactly the same point.","It turns in a single measured movement, then waits in perfect stillness."],
	"aberration":["Your eyes struggle to make sense of its shape. Something inside it moves against the rest.","Its motions follow an unsettling rhythm that you can almost predict."],
	"elemental":["Its outline shifts from moment to moment as raw elemental power streams through it.","A living current runs through its body, gathering strength as it moves."],
	"giant":["You feel its heavy tread through the soles of your boots.","The ground shudders under a single long stride."],
	"plant":["A faint rustle runs through its body, although the air is still.","The smell of damp earth grows stronger as the living growth turns toward you."],
	"celestial":["A soft radiance lingers around the celestial’s outline.","For an instant every other sound seems distant in the presence of this celestial."],
	"ooze":["The mass rolls forward, leaving a glistening trail in its wake.","A ripple travels through its translucent bulk as it flows toward you."]
}
const PARTS={
	"bite":"Its jaws open a fraction at a time as it comes within reach.",
	"claw":"Long claws flex and curl as it reaches forward.",
	"claws":"Its claws spread wide, ready to rake across anything within reach.",
	"slam":"It draws its weight to one side, ready to put its whole body into a blow.",
	"beak":"A hard beak snaps shut with a hollow clack.",
	"talons":"Hooked talons stretch out to seize whatever comes close.",
	"pseudopod":"A blunt limb rises from the mass and reaches out across the ground.",
	"gore":"It lowers its head and angles the sharp points toward you.",
	"hooves":"Its hooves strike the ground in a quick, restless rhythm.",
	"sting":"A sharp sting quivers at the end of a graceful curve.",
	"tentacle":"A long tentacle uncoils, searching for a hold.",
	"tail":"A heavy tail sweeps a wide arc behind it.",
	"pincer":"Broad pincers open with a dry scraping sound.",
	"life drain":"Your limbs feel heavy as the distance between you shrinks.",
	"tusk":"Its head swings sideways to bring a tusk to bear."
}
const HELD=["dagger","longsword","shortsword","greatsword","scimitar","mace","club","greatclub","rapier","greataxe","battleaxe","spear","morningstar","warhammer","halberd","lance","quarterstaff","maul","pike","trident","glaive","handaxe","sickle","war pick","flail","javelin","whip"]
const RANGED={
	"shortbow":"A shortbow hangs ready, small enough to draw in a tight space.",
	"longbow":"The stave of a longbow bends as the string draws taut.",
	"light crossbow":"There is a sharp click as a crossbow bolt settles into place.",
	"heavy crossbow":"A heavy crossbow rises slowly into line.",
	"rock":"It weighs a chunk of stone in one hand, judging the throw.",
	"flame bolt":"Fire gathers into a bright point, ready to fly."
}

# Family details describe a visible feature rather than assigning abilities
# that may exist only in another edition of the same stat block.
const FAMILIES={
	"aboleth":"A row of unblinking eyes opens along a broad, glistening head.",
	"scorpion":"A curved tail hangs poised above a low, armored body.",
	"snake":"The coils tighten in slow succession. A forked tongue samples the air.",
	"spider":"Fine hairs on eight jointed legs tremble at the slightest disturbance.",
	"crocodile":"Only a thin line separates the long upper jaw from the lower one.",
	"shark":"A dark fin cuts through the water, then the broad head swings into view.",
	"shambling":"Every step comes with the sound of roots being pulled from wet ground.",
	"mephit":"A small winged elemental darts about, chattering to itself.",
	"elemental":"A wild current curls back on itself, taking the rough shape of a living thing.",
	"manticore":"A disturbingly human face peers out above a lion’s shoulders.",
	"griffon":"A hooked beak turns above the powerful shoulders of a great cat.",
	"wyvern":"The wing joints of this two-legged drake rise high above its back.",
	"unicorn":"A single long horn rises from the center of the creature’s brow.",
	"treant":"A seam in the bark opens into a mouth, and two knots turn out to be eyes.",
	"horse":"Wide nostrils flare as the horse tosses its mane.",
	"bat":"Thin wing membranes stretch taut over long, jointed fingers.",
	"raven":"Its glossy feathers shift from black to blue as it tilts its head.",
	"eagle":"A hooked beak and a sharp, unblinking stare give this hunter away.",
	"hawk":"The raptor holds its head perfectly level as its body turns.",
	"owl":"A broad disc of feathers frames a pair of forward-facing eyes.",
	"penguin":"Short, stiff wings sweep back against a coat of sleek feathers.",
	"wolf":"Its ears flatten and a low growl rolls out between bared teeth.",
	"boar":"A ridge of coarse bristles rises along the animal’s spine.",
	"tiger":"Striped shoulders roll beneath the fur as the great cat stalks forward.",
	"lion":"A deep rumble comes from the chest of the great cat.",
	"panther":"The big cat’s tail flicks once before its whole body goes still.",
	"ape":"Long arms swing below broad, muscular shoulders.",
	"bear":"A blunt muzzle lifts above a great mass of fur and muscle.",
	"rat":"Small ears twitch above a restless nose and long whiskers.",
	"crab":"An armored body scuttles sideways on a row of jointed legs.",
	"shrieker":"A faint tremor runs up the stalk into the cap of an oversized fungus.",
	"fungus":"A fine dust settles around the fleshy growth.",
	"frog":"A soft throat swells and collapses beneath a broad mouth.",
	"toad":"A broad, squat body settles low against the ground.",
	"lizard":"The reptile turns its head in quick, precise jerks.",
	"wasp":"Narrow wings beat so quickly that their edges blur.",
	"beetle":"Rigid plates meet in a straight seam down the insect’s back.",
	"worm":"A long body contracts in rippling bands, each one drawing the next forward.",
	"zombie":"The corpse moves in short, uneven lurches. Something creaks with every step.",
	"skeleton":"Pale bones shift against one another with a sound like dice in a cup.",
	"ghost":"A pale shape drifts into focus, its edges fraying in the air.",
	"golem":"Old tool marks show where its maker shaped the rigid surface.",
	"clockwork":"A tiny ratchet clicks at perfectly even intervals inside the mechanism.",
	"ooze":"A glistening mass gathers itself into a low wave.",
	"slime":"A slick trail marks the creature’s slow progress.",
	"goblin":"Pointed ears twitch above a watchful face as the goblin sizes you up.",
	"hobgoblin":"The hobgoblin comes to a halt with the precision of a soldier on parade.",
	"bugbear":"Coarse fur bristles along the goblinoid’s surprisingly long arms.",
	"dragonborn":"A scaled warrior lifts a broad, reptilian head.",
	"kobold":"A small reptilian figure peeks out, long snout tilted to one side.",
	"ogre":"The ogre stoops forward, its long arms hanging loose at its sides.",
	"gnoll":"The gnoll’s spotted muzzle wrinkles, drawing its lips back over heavy teeth.",
	"orc":"Two tusks show beneath a tightly curled lip.",
	"giant":"One stride carries the giant as far as several of your own.",
	"knight":"The warrior takes up a formal guard, a stance drilled into muscle memory.",
	"priest":"A low, steady chant rises above the noise of the fight.",
	"scout":"The scout checks the lay of the ground, eyes lingering on the nearest cover.",
	"archer":"Two fingers brush the fletching of an arrow, checking it by touch.",
	"sorcerer":"Magic stirs the air around the sorcerer before a single word is spoken.",
	"wizard":"The wizard draws a small, intricate pattern with one finger."
}
const SWARMS={
	"bat":"A cloud of bats wheels overhead. Each pass brings the flutter of wings closer to your face.",
	"raven":"Black wings blot out the light. A hundred voices break into a single harsh cry.",
	"snake":"The ground writhes under a tangle of snakes. A dozen heads rise together.",
	"spider":"A moving carpet of spiders pours over every obstruction in its path.",
	"rat":"A wave of whiskers, claws and yellow teeth spills across the ground.",
	"wasp":"A cloud of wasps hangs in the air, its angry buzzing rising in pitch.",
	"quipper":"The water boils with the flash of tiny scales and snapping jaws.",
	"piranha":"Small fish twist through the water in a tight knot of flashing teeth.",
	"bone":"A mound of loose bones rolls forward, rattling like a cart over cobblestones.",
	"beetle":"Hundreds of hard little shells tick against one another as the swarm advances.",
	"insect":"A droning cloud of insects splits around every obstacle and closes up again.",
	"paper":"Folded scraps of paper take flight, their edges whispering against one another.",
	"butterfly":"Bright wings open and close in unison, briefly hiding everything behind them.",
	"wolf":"A whole pack of pale wolves runs together, one spectral shape flowing into the next."
}
static func family_line(kind,group,src):
	var lower=kind.to_lower().replace(","," ").replace("-"," ")
	var words=lower.split(" ",false)
	if group=="dragon" and "dragon" in words:
		var at=words.find("dragon")
		var shade=words[at-1] if at>0 else ""
		if shade in ["red","black","blue","green","white","gold","copper","bronze","silver","brass","amethyst","sapphire","emerald","topaz","crystal"]:
			if "wyrmling" in words:return "A young snout pokes out from under a wing. The little dragon’s %s scales still look freshly polished."%shade
			if "ancient" in words:return "Old scars have left pale seams between the great dragon’s %s scales."%shade
			if "young" in words:return "The young dragon lifts its head, showing the fine %s scales beneath its jaw."%shade
			return "A ripple passes through row upon row of %s scales as the dragon turns its head."%shade
	for word in words:
		if word=="giant" and group!="giant":continue
		if word in ["wolf","boar","lion","bear","rat","shark","hawk","bat","ape","lizard","horse","frog","toad","tiger"] and group in ["humanoid","giant"]:continue
		if FAMILIES.has(word):return FAMILIES[word]
	var armor=src.get("armor_detail","")
	if group=="humanoid" and armor in ["chain shirt","leather armor","plate","scale mail","hide armor","studded leather","breastplate"]:
		return "The figure wears %s, worn smooth where the straps rub."%({"chain shirt":"a chain shirt","breastplate":"a breastplate"}.get(armor,armor))
	return ""

const TRAITS={
	"multi":"Multiattack","pack":"Pack Tactics","nimble":"Nimble Escape","martial":"Martial Advantage",
	"prone":"Knockdown Bite","regen":"Regeneration","fortitude":"Undead Fortitude","parry":"Parry",
	"inferno_bite":"Inferno Bite","centipede_venom":"Venom","poison_bite":"Venomous Bite","burning_web":"Burning Web"
}
const TYPES={"Erinyes":"Devil","Flame":"Wolf","Bolt":"Wolf","Rahadin":"Dusk Elf","Strahd von Zarovich":"Vampire","Kobold Sorcerer":"Kobold","Goblin Warrior":"Goblinoid","Bugbear Warrior":"Goblinoid","Hobgoblin Warrior":"Goblinoid","Goblin Boss":"Goblinoid"}
const SOURCES={"ccdx":"Creature Codex","tob":"Tome of Beasts","tob2":"Tome of Beasts 2","tob3":"Tome of Beasts 3","tob-2023":"Tome of Beasts (2023)","srd-2014":"SRD 2014","srd-2024":"SRD 2024","bfrd":"Black Flag Reference Document","a5e-mm":"Monstrous Menagerie"}

static func creature_type(u,kind):
	var race=str(u.get("race","Creature"))
	if race.ends_with(" Barovia"):
		for family in BAROVIA:
			if kind in BAROVIA[family]:
				race=race.replace("Barovia",family)
				break
		race=race.replace("Barovia","Creature")
	return race

static func type_line(u,kind,ancestry):
	var race=creature_type(u,kind)
	if ancestry!="" and not "(" in race:race+=" ("+ancestry+")"
	var rating=str(u.get("cr","1/4")).trim_suffix(".0")
	return race+"  •  CR "+rating

# Build sensory observations from the matching stat block, without rolling
# dice, inserting rules text, or presuming that every source trait is active.
static func observation(u,src,kind):
	var traits={}
	for item in src.get("traits",[]):traits[item.name]=true
	var group=str(src.get("type",""))
	var forms=FORMS.get(group,["It turns at the sound of your approach."])
	var opening=forms[kind.hash()%forms.size()]
	var sign=""
	var breath=str(u.get("breath_name","")).to_lower()
	if breath!="":
		sign=BREATH_SIGNS.get(breath.get_slice(" ",0),"The air stirs as the creature opens its mouth.")
	elif "Swarm" in traits or kind.to_lower().begins_with("swarm of "):
		for key in SWARMS:
			if key in kind.to_lower():return SWARMS[key]
		return "For a moment the mass looks like one creature. Then it divides and closes ranks again, moving as a swarm."
	else:
		for key in TELLS:
			if traits.has(key):
				opening=TELLS[key]
				break
	var family=family_line(kind,group,src)
	if family!="":
		if opening not in forms and sign=="" and family.length()+opening.length()<186:sign=opening
		opening=family
	var attack=str(u.get("melee",[""])[0]).to_lower()
	var shot=u.get("ranged_attack",[])
	if sign=="" and shot:sign=RANGED.get(str(shot[0]).to_lower(),"")
	if sign=="" and attack in HELD:sign="A well-worn "+attack+" comes up into a guard position."
	if sign=="" and attack in PARTS:sign=PARTS[attack]
	if sign=="" and src.get("tremorsense_range",0):sign="Even the vibration of a footstep draws its attention."
	if sign=="" and src.get("burrow",0):sign="Freshly turned earth marks where it came up from below."
	if sign=="" and src.get("fly",0) and "Flyby" not in traits:sign="It moves as easily through the air as you do on foot."
	if sign=="" and src.get("swim",0) and "Amphibious" not in traits:sign="The way it moves suggests a life spent in the water."
	if sign=="" and u.get("powers",[]):
		var power=u.get("abilities",{}).get(u.powers[0],[])
		if power and power.size()>7:
			sign={"fire":"There is a sudden smell of scorched cloth.","cold":"A thin layer of frost spreads across the ground nearby.","necrotic":"The air around it smells of withered flowers.","lightning":"The hair on your arms stands on end.","acid":"A sharp, sour smell catches in your throat.","psychic":"You feel a momentary pressure behind your eyes.","thunder":"A low vibration passes through your chest."}.get(power[7],"")
	if sign=="" and src.get("darkvision_range",0) and "Sunlight Sensitivity" not in traits:sign="It follows every movement, even in the dark."
	if sign=="" and u.get("speed",0)>=45:sign="It can close a surprising distance in a few heartbeats."
	if sign=="" and u.get("stats",[]).size()==6:
		if u.stats[0]>=19:sign="There is tremendous strength behind even the smallest movement."
		elif u.stats[1]>=17:sign="It changes direction in the blink of an eye."
	if sign=="" or opening.length()+sign.length()>205:return opening
	return opening+" "+sign

static func describe(u,src={}):
	var kind=str(u.get("kind","Goblin"))
	var name=str(u.get("name",kind))
	# A previous skirmish's source must never leak into a campaign card.
	if src.get("name","")!=kind:src={}
	var role=ROLES.get(src.get("document",""),{}).get(kind,[])
	var ancestry=TYPES.get(kind,"")
	var description=""
	if role:
		ancestry=role[1]
		description=role[2]
		if name==kind or name.begins_with(kind+" "):name=role[0]+name.trim_prefix(kind)
	else:
		description=NOTES.get(kind,FAMILIAR.get(kind,""))
		if description=="":description=observation(u,src,kind)
	return {"title":name,"identity":type_line(u,kind,ancestry),"text":description}

static func for_unit(g,u):
	return describe(u,g.skirmish.source if g.skirmish.active else {})

static func add_note(g,page,card):
	var frame=PanelContainer.new()
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel",g.Folio.leaf())
	frame.set_meta("vellum",true)
	page.add_child(frame)
	var note=g.label(frame,card.text,17,Color("#f1e7d0"))
	note.add_theme_constant_override("line_spacing",3)

static func combat_lines(g,u):
	var rows=[]
	var parts=[]
	for tag in u.get("traits_list",[]):
		if tag in ["breath","undead"]:continue
		parts.append(TRAITS.get(tag,str(tag).capitalize()))
	if parts:rows.append("Traits  •  "+", ".join(parts))
	if u.has("melee"):
		var w=u.melee
		var title=w[0]
		if title=="Strike":title=g.AttackArt.STRIKES.get(u.kind,title)
		rows.append("Melee  •  "+str(title)+"  "+g.dice_range(int(w[1]),int(w[2]),int(w[4])))
		if u.get("ranged_attack",[]):
			w=u.ranged_attack
			rows.append("Ranged  •  "+str(w[0])+"  "+g.dice_range(int(w[1]),int(w[2]),int(w[4])))
	for line in g.movement_and_breath(u):
		if line.begins_with("Breath: "):
			line=line.trim_prefix("Breath: ")
			if int(u.get("breath_range",0))>0:
				line+=" %s  •  %d ft %s"%[["STR","DEX","CON","INT","WIS","CHA"][int(u.get("breath_stat",1))],int(u.breath_range),"line" if u.get("breath_line",false) else "cone"]
		rows.append(line)
	var powers=[]
	for code in u.get("powers",g.Tactics.BOOK.get(u.get("kind",""),[])):
		var data=u.get("abilities",{}).get(code,g.Tactics.POWERS.get(code,[]))
		if data and data[0] not in powers:powers.append(data[0])
	if powers:rows.append("Powers  •  "+", ".join(powers))
	var defenses=u.get("defenses",[[],[],[]])
	for j in mini(3,defenses.size()):
		if defenses[j]:rows.append(["Immune","Resistant","Vulnerable"][j]+"  •  "+", ".join(defenses[j]))
	return rows

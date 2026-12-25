extends RefCounted
const ROOMS = {
 "1": "A wrought-iron gate groans on a single hinge. Beyond it the door is unlocked. A shield carved with a windmill hangs between two painted portraits.",
 "2": "The house smells of polished wood and a fire put out only minutes ago. A red staircase climbs out of the light. The faces among the carved vines are easier to see from below.",
 "4": "The shelves are full and the stove is cold. A little brass bell hangs beside a hatch just wide enough for a dinner tray.",
 "5": "Eight places are set at a mahogany table. The silver has been polished so well that you see the whole company upside down in a spoon.",
 "7": "Two narrow straw beds stand with their feet toward the door. A folded uniform still hangs on a peg in the adjoining cupboard.",
 "9": "A narrow sweep in the dust marks where the bookcase pivots. Beyond it a skeleton in a leather coat lies with one arm in an open chest.",
 "10": "A harp and a harpsichord wait on opposite sides of a room made for dancing. Figures in the wall panels turn forever with their partners.",
 "11": "From the balcony you can see the curve of the stairs all the way down to the entrance. A suit of armour stands just beyond reach of your lantern.",
 "13": "A copper pipe rises over a deep tub. The handle gives a rusty turn. Nothing comes out but the sound of the pipe rattling somewhere behind the wall.",
 "15": "A cradle stands under a shroud of cobwebs in the nursery. Through the open door you can see a little balcony looking straight down into the mist.",
 "17": "A spare bed has been made with military precision. The dusty coverlet sags beneath the weight of decades.",
 "18": "Sheets lie in precise stacks under a layer of dust. A shape under a white cloth leans against the wall, tall enough to be mistaken for a person.",
 "20": "A small door has a lock on the outside. Inside, the attic roof slopes low over two little beds. On the floor a perfect model of the house stands open.",
 "23": "Names from the portraits upstairs have been carved into the slabs. Two of the recesses are just long enough to hold a child.",
 "24": "Several people once slept here with their heads to the stone. The mattresses have rotted away, leaving neat rows of blackened straw.",
 "25": "A bucket hangs suspended over a shaft. In the sleeping alcoves nearby, old chests have been pushed under the ends of narrow beds.",
 "26": "An unusually clean stretch of earth crosses the passage. The prints on either side all seem to stop at the same place.",
 "28": "The alcove smells of old meat. Hooks sway gently from a timber rack. There is just enough space for someone to crouch behind it.",
 "29": "The passage broadens. You find a human jawbone in the dirt, crushed at one end as though something wanted the marrow.",
 "30": "The chanting becomes clearer with each step down. You can almost make out the words now, but every voice draws breath at the same time.",
 "32": "Your head is inches from the planks overhead. Directly above you, a square outline in the boards lets through a thread of light.",
 "34": "A bed draped with mouldering curtains fills the recess. A dark stain runs across one pillow and down the wall behind it.",
 "35": "Thirteen niches have been cut into the wall. Each holds some little horror that somebody once thought worth keeping.",
 "37": "An iron grille separates you from a flooded chamber. The chain that raises it runs through a hole beyond the reach of your fingers.",
 "38": "The water closes over the tops of your boots. In the centre of the chamber, chains hang from the ceiling above an altar on a little island.",
 "K1": "Two tracks run through the mud to the great doors. Between them lies a single white glove turned palm upward, slowly filling with rain.",
 "K4": "The smell of old harness oil lingers around a glossy black carriage. Its step is down and the seat is quite dry.",
 "K6": "The valley falls away so suddenly that your stomach turns. Far below you can just pick out a little square of warm light in the village.",
 "K7": "The stone beasts over the arch have their mouths wide open. The marble beneath them is pitted and black.",
 "K9": "Water drips from your clothes onto a faded runner. Somebody has set out a row of hooks exactly high enough for your shortest companion.",
 "K10": "Steam curls from silver dishes. The organ pipes take up nearly an entire wall. A familiar melody breaks off as your boots cross the threshold.",
 "K12": "Narrow slits give a clear view of the approach. A shield has left a clean round mark on the dust of the floor.",
 "K25": "A cold wind moves scraps of paper across an immense chamber. At its far end a throne on a dais faces away from you.",
 "K26": "Broken spear shafts have been stacked by the wall. An old pair of boots stands together beneath them, heels touching.",
 "K29": "The boards sag with a long musical complaint. You cannot tell whether the last creak came from this landing or the one above.",
 "K34": "Low beams force you to duck. Someone has strung a washing line between them and left a single grey stocking to dry.",
 "K36": "A long table stands under a shroud of dust. An overturned goblet has rolled until its stem caught between two boards.",
 "K37": "A fire snaps in the grate. A woman in a portrait above it looks so much like Ireena that someone beside you whispers her name.",
 "K47": "The count looks out from a heavy frame. The light on his painted eyes seems to change when you move across the room.",
 "K49": "Four seats make a close circle. The cushion on one of them is still slowly rising as though its occupant has just got up.",
 "K52": "Soot smears your sleeves. Far below a fire flares and a shower of sparks spins past your faces into the dark.",
 "K56": "Steam carries a bitter herbal smell up from a black cauldron. A long-handled spoon slowly turns in the brew.",
 "K59": "The roof opens to the wind. Loose stone slides off the edge and falls for a very long time before you lose sight of it.",
 "K60": "Here the whole castle seems to sway. You can see rain marching in sheets along the valley and the gleam of the far lake.",
 "K61": "A patch of floor sits slightly proud of the stones around it. Overhead an iron chain passes through a slit in the ceiling.",
 "K67": "An armchair made of ribs faces a table supported on human legs. High on the wall, a skull several times your height gleams in the torchlight.",
 "K73": "The water hides your boots. Every step sends little waves through the bars of the cells on either side.",
 "K74": "A voice from the northern cells asks for help. It is hard to find the speaker with the water reflecting your light back into your eyes.",
 "K75": "Rusted rings hang just above the water in the southern cells. Something pale floats up as the ripples reach the far corner.",
 "K80": "A tight stair winds around a central column slick with condensation. The inner edges of the steps have worn almost smooth.",
 "K82": "The polished marble slopes away into darkness. Your boot begins to slip before you put your full weight on it.",
 "K85": "A young man lies in state. His face is so peaceful that you find yourselves lowering your voices, as though you could wake him.",
 "K86": "A single coffin stands in red earth. Beyond it three deep recesses have been cut into the wall. The air smells of roses left too long in a vase.",
 "K87": "Two figures stand on either side of a narrow way. Your light touches their faces without finding their eyes.",
 "K88": "Dim light falls on two royal tombs. You hear the wind moving past the windows high over the cliff, an almost human sound.",
 "O3": "Flour has settled on the bed and the little wooden crates beside it. A thread of blue wool pokes through a knothole in one lid.",
 "Q3": "Something vast has passed through this foyer. In the soot on the wall its outline looks like a pair of wings spread for flight.",
 "Q4": "The chandelier is suspended in a web of silver strands. Across the dance floor the torn train of a dress stirs without a breeze.",
 "Q5": "The stable roof has fallen in. A row of rusting buckles hangs above a manger full of wet leaves.",
 "Q6": "Cold ashes spill out of a fireplace big enough to stand in. The tip of a wing has been drawn in the ash.",
 "Q8": "An iron gate divides the house. A twist of faded silver cloth is caught where two of the bars have been forced apart.",
 "Q12": "Rain fills the dishes at one end of a ruined banquet table. At the dry end the high-backed chairs are still drawn up for supper.",
 "Q13": "Pale light touches a sunburst on the wall. Kneeling figures in armour keep their backs to you as you enter.",
 "Q14": "Two stairways climb on either side of the chapel. Their railings are carved to suggest the scales of a great serpent.",
 "Q15": "Names recur on the grave markers, sometimes a father beside a son. All the stones look toward the little mausoleum.",
 "Q16": "Silver letters catch your light above the door. Inside, a long space between the bones lies conspicuously empty.",
 "Q18": "From the galleries you can see down into the chapel. Every sound carries, even the touch of a glove against the rail.",
 "Q19": "Overturned beds and splintered wardrobes lie half buried under the fallen outer wall. New grass is growing in a pillow.",
 "Q26": "The northeast room smells of wet plaster. Under the window a travelling case has split along the seam.",
 "Q29": "A narrow bed faces west. The remains of a riding cloak are pinned beneath a fallen beam.",
 "Q30": "A dark curtain hangs several inches away from the stone. Behind it a staircase winds downward.",
 "Q31": "The east steps have been swept clean in a strip about the width of a long cloak. Loose grit crunches on either side.",
 "Q35": "Painted eyes follow you past a line of cracked frames. One picture has been cut out with great care.",
 "Q43": "You see the floor far below through a ragged break in the roof. Wind whistles over the broken tiles.",
 "Q44": "A dragon crouches in stone with its head turned toward the horizon. Rainwater pours in a steady stream from its jaws.",
 "Q45": "An enormous wooden frame leans under the weight of a mountain of rust. The platform around it creaks in the wind.",
 "Q47": "On either side the little turrets rise just high enough to take the force out of the wind. The valley beyond them is silver with mist.",
 "S1": "Two squat buildings stand beneath the wall. Their doors hang open. You see no movement within.",
 "S2": "A watchman squints through a slit. “What are you bringing us?” Behind him someone is struggling to keep a barking dog quiet.",
 "S7": "Small stones crowd a patch of earth on the slope. Fresh pine boughs have been laid over a grave scarcely a day old.",
 "S9": "Neat rows of pale vegetables grow behind the gate. A hoe has been left sticking upright at the end of an unfinished row.",
 "S11": "An assortment of sounds filters through the two low doorways. A bark, a burst of laughter, then a very clear request for bread.",
 "S12": "A chain runs from a post into the shadow of a shed. Above you a shutter opens just long enough for a pair of eyes to look out.",
 "S13": "A man with an unlined face is beating time with a spoon. A young woman in an ill-fitting dress is trying to follow the count.",
 "S17": "A bell rope as thick as your wrist disappears above the beams. The stone beneath it is hollowed by generations of feet.",
 "S18": "The wall gives a clear view down over the village gardens. Here and there the outer stones have slipped away into the ravine.",
 "S21": "Rows of narrow beds stand beneath the windows. A mattress sinks under an invisible weight and slowly rises again.",
 "S22": "A dark cloth covers a long table. A row of instruments has been washed, dried and sorted very carefully by size.",
 "S23": "A row of cradles faces a cold hearth. A painted bird hanging above them turns on a strand of horsehair.",
 "S24": "The air is cold enough to sting your nose. Under a row of stained sheets you can just make out the outlines of feet.",
 "T1": "Ice has grown around the teeth of the gate. The wind drives needles of snow between the bars.",
 "T2": "Two great horned figures watch the road. Snow covers their shoulders but melts on their claws.",
 "T3": "Emerald fire hangs in the opening without giving off any warmth. Your shadows fall toward it.",
 "T4": "Snow has blown in under the door and gathered in a little crescent around the first step.",
 "T7": "The wind under the arch is strong enough to take your breath away. A loose buckle rings against the stone.",
 "U4": "Graves lean at all angles around the drowned chapel. Little bubbles break the surface between the roots of an alder.",
 "V2": "An iron door fills the opening. Eight figures stand around a seal with their arms raised at different angles.",
 "V7": "The top floor smells of oiled leather. A needle trails a length of red thread across the table toward an open travelling bag.",
 "W7": "A crescent of daylight shines through a crack in the boards. Someone has scratched a small raven into the latch.",
 "W9": "Four great wooden vats rise above the walkway. Each breath here tastes of crushed grapes and something unpleasantly bitter.",
 "W15": "Your breath smokes. A brown growth spreads along the wall near the floor, thicker wherever the light from your lantern falls.",
 "W16": "A heavy hook swings above the open loading hatch. The rope is stained purple where the workers grip it to steady the barrels.",
 "W20": "A stack of labels lies beside the press. The top one is still damp. A little black feather has stuck to the ink.",
 "X1": "Six hooded figures rise out of the snow. The dark gap between them looks impossibly small against the height of the stone.",
 "X2": "The mountain wind cuts off at the threshold. Your breath hangs in the air as though time itself moves more slowly inside.",
 "X4": "You stand high over a hall of amber and black marble. Something on the opposite wall catches your light and holds it.",
 "X9": "Stone seats descend in tiers toward a lectern. A faint green light moves along the rows like a reader hunting for a place.",
 "X10": "A narrow strip of amber has peeled from the wall. Under it the stone is black and very cold.",
 "X14": "The northern steps are strewn with fragments of amber. Each footfall sounds like a handful of glass beads spilling across a table.",
 "X15": "Furs have been laid around a little campfire. Six people look up from their meal. One puts an arm out to keep the others seated.",
 "X16": "Holes sized for scrolls have been cut into the southern wall. Dust lies deep inside each cylinder.",
 "X22": "A layer of ice covers the hinges on the inner door. The handle is warm enough to have melted a little ring around it.",
 "X25": "A shelf below the narrow viewing slit holds a dusting of snow. You can see half the temple floor from here.",
 "X26": "The wall turns inward around a recess barely deep enough for the whole party. The air tastes strangely sweet.",
 "X27": "A figure in the remains of a fine robe is sorting index cards. Each time he reaches the end he sighs and begins again.",
 "X28": "Something small has been placed in the centre of an otherwise bare recess. You can hear the soft ticking of a clock with no hands.",
 "X30": "These books are as fresh as the day they were bound. The scent of leather and ink makes the centuries outside the door seem unlikely.",
 "X33": "Tall blocks of amber stand around the walls. Inside each, a dark shape floats a few inches above the floor.",
 "X34": "A pair of slippers waits by an unmade bed. The water in the bedside cup is a solid block of ice.",
 "X40": "Behind the seals the room glitters in a dozen colours. The nearest heap of coins has slid around a pair of enormous feet.",
 "Z3": "The floor is warm from sleeping bodies. A low rumble comes from a ledge above your light.",
 "Z6": "A broad bed of furs fills the dry part of the cave. A string of teeth hangs beside a neatly folded human shirt.",
 "K33": "Even the light from the hall behind you disappears as the panel settles back into the wall. At the other end another rectangle of faint light appears.",
 "O1": "The miller has turned the whole lower floor into a kitchen. Chickens scuffle beneath an old cart. A pie cools beside a bowl of fine white dust.",
 "X31": "Pieces of broken amber lie around the dry bodies of robed men and women. Every ring finger has been stripped bare.",
 "X5": "At the far end of the hall a hooded statue towers forty feet above you. Its hands reach toward you. Inside its hood your light disappears.",
 "8": "A book lies face down on the edge of a heavy desk. Every other volume on the shelves is the same distance from the edge, except for one with a red spine.",
 "36": "The manacles hang open at the back of the alcoves. A row of little marks in the mortar stops in the middle of a group of five.",
 "O2": "The turning stone rattles in its bed. A woman is sweeping the pale powder into a sack. Something small and hard clicks against the rim of the mill.",
 "Z2": "The tunnel divides beneath a high ledge. Two women in torn clothes stand on it, listening. One raises a finger to her lips.",
 "K65": "A pot boils furiously over a great pit of fire. Copper pans and stained aprons hang among the shadows on the wall."
}
const SCENES = {
 "letter": [
  "The wax has taken the print of a ring, right down to a nick in one wing of the crest. Somebody folded the sheet while the ink was wet. Beyond the coach lamps there is only fog, and the man who handed you the letter has gone.",
  "Hold the parchment to the light",
  "A second line shows through. Someone is pleading for the life of a daughter. The folds would let you read the signature without disturbing the seal, if you wanted to show it to someone later.",
  "You read the name aloud. Kolyan Indirovich, burgomaster of Barovia, begs strangers to come quickly. His daughter is in danger. Somewhere ahead a dog starts barking.",
  "You wrap the letter against the rain. Perhaps someone in the village knows that crest well enough to tell you who pressed it into the wax."
 ],
 "courier": [
  "A hand protrudes from the bracken. The fingers have closed around a strip of leather from a dispatch bag. Wet leaves cover the rest of the young man as neatly as a blanket.",
  "Look for a name",
  "The belt is punched with the name Dalvan. Inside his coat you find a message telling anyone still outside the valley to stay away. Both letters bear Kolyan’s name.",
  "The letters slope in opposite directions. The invitation that brought you here was bait. You take both documents with you.",
  "The last stone settles. For a moment the rain sounds like applause on the leaves. You keep his warning dry inside your coat."
 ],
 "bridge": [
  "At the near end of the Ivlis bridge the planks are white with spray. A leather bag is caught on a willow root below the bank. Its strap is parting one stitch at a time.",
  "Watch the tree line",
  "A pair of ears turns with you. Another pair moves sideways among the hazels. The animals are spreading out to either side of the bank.",
  "The planks drum under your boots. Behind you the strap gives way and the bag tumbles into white water.",
  "You get two fingers through the strap. Gravel skitters down the bank behind you and the first wolf springs for your shoulder."
 ],
 "ismark": [
  "At the Blood of the Vine, the barkeep polishes the same glass for the third time. A blond man moves a chair out with his boot. “Ismark Indirovich. Sit on this side, please. I like to see the door.”",
  "“Who are you expecting?”",
  "“My sister, if she has more courage than sense. Our father died three nights ago. Ireena won’t leave him unburied, and I can’t carry a coffin and watch the road.” He turns his cup between both palms. “Will you come to the house?”",
  "Ismark draws a crooked street in spilled wine. “The house with the claws in the door. Tell her I sent you. Better yet, let me come.”",
  "“He calls himself our lord. He’s been inside our house twice. Both times I found Ireena weak and bleeding.” Ismark sets down the cup. “Come see the door for yourself.”"
 ],
 "doru": [
  "Rain falls through holes in the chapel roof. Between two splintered pews a priest kneels beside a rope worn smooth by his hands. A voice below the boards calls for food. The priest loses his place in the prayer. “Please. Don’t answer him.”",
  "“Father, who is down there?”",
  "“Doru. My son. He went up to the castle with a wizard and a crowd of brave fools. A year ago he came scratching at this door. His heart was still. He knew the little prayer I taught him.” Donavich touches the floor. “He hasn’t fed since. I keep thinking the Morninglord will answer before I do.”",
  "You pull the chain tight. Donavich presses his forehead to the boards and asks you to remember Doru’s name if you ever find someone who can help.",
  "With the staircase blocked, Doru has nowhere left to run. He looks once at the ceiling. “Father, forgive me.” He comes off the wall in a blur of hands and teeth."
 ],
 "burial": [
  "The dirt in the cemetery is so wet it slips off the spade. Ismark holds his end of the coffin above the mud. Ireena has brought a little bag of soil from her father’s garden.",
  "“Where will you go after this?”",
  "“Somewhere I can sleep without hearing him at the glass.” She looks at the western road. “My brother says Vallaki. Father Donavich says there’s an abbey farther on. First I want to see the sun touch this grave.”",
  "The last shovel falls. A tall mourner across the fence inclines his head and vanishes into the mist. Ireena takes your arm. “Now we can go.”",
  "Donavich draws the sign of the sun over the earth. “Try the abbey above Krezk. If the road proves too long, Vallaki still has walls.” Ireena shoulders her pack."
 ],
 "mary": [
  "The crying has led you upstairs to a narrow bed with a child’s quilt pulled tight over it. A woman sits on the floor brushing the yarn hair of a doll. “She never goes out. I made quite sure of that.”",
  "“How long has she been away?”",
  "“A week. Gertruda. She’s seventeen.” Mary’s eyes lift to a window that opens from the inside. “She always asked what they eat in the castle. I told her it was a beautiful place. I wanted her to sleep.”",
  "Mary tucks the doll under your arm. “She’ll know who sent you.” On its collar is the tiny stitched name of a toymaker in Vallaki.",
  "Mary holds the doll closer. You repeat Gertruda’s name until Mary nods. Downstairs the open door rattles in its frame."
 ],
 "children": [
  "Two small skeletons lie together beside the attic door. Rose stands over them, translucent fingers pressed to her mouth. Thorn is trying to wind the key of a toy that has rusted solid.",
  "“Can you show us how to get downstairs?”",
  "Rose opens the dollhouse. “They took the baby that way. They locked us in so we’d be safe.” She pushes a little wall aside. “Will you take us to our beds under the house?”",
  "The small bundles fit in the niches marked for them. A child’s sigh travels through the stone. Behind the nursery wall a latch clicks free.",
  "Thorn walks at your elbow as you descend, counting every step twice. Neither child will look at what you carry."
 ],
 "cult": [
  "Cold water reaches your knees. Thirteen patches of darkness gather on the ledge around a bloodstained altar. The chant is so deep you feel it in your back teeth.",
  "Study the offerings",
  "A rusted blade, a shrivelled hand, a little idol wound in hair. The shadows all lean toward the altar when you lift the idol. Something stirs in the heap of refuse behind it.",
  "Your refusal comes back in thirteen voices. A great wet knot of roots pulls itself upright and sweeps the altar clean.",
  "The idol cracks on the slab. Shrieks fill the chamber. The drowned remains of two worshippers heave themselves out of the water."
 ],
 "escape": [
  "Where the entrance hall stood, the house has grown ribs of black timber. Smoke is pouring down the chimney. Behind the wallpaper you hear small feet running for the street.",
  "Feel for moving air",
  "One patch of plaster is cool. Farther on, two child-sized handprints appear in the soot just beyond the swinging blades.",
  "The plaster gives under your shoulders. You tumble into the weeds together, coughing brick dust into clean rain.",
  "You put your feet exactly where the little prints fall. The front door slams behind you. For the first time the attic windows are dark."
 ],
 "gallows": [
  "Four roads meet beneath a crooked beam. The rope hangs empty until the last of you passes under it. Then the beam gives a long, tired creak.",
  "Ask a companion what they see",
  "Your companions describe a stranger in a torn coat. You alone recognise your own boots, and the little scar you thought nobody else could see.",
  "The body unravels into mist before it lands. One pale hand lingers, pointing down the track to Tser Pool.",
  "You turn away together. A fiddle takes up a tune on the lower road, and the rope keeps time against the post."
 ],
 "coach": [
  "Four horses stand steaming at a fork. There are no reins. As you approach, the carriage step folds down and the smell of roast venison drifts out into the cold.",
  "Read the place card",
  "Your names appear in the order you stood at the gates. A line on the back asks that you give the coachman a single word. The box above you is empty.",
  "You whisper the word. The horses turn east together. You copy the password before the ink fades.",
  "The latch catches. All four horses watch you as you walk past, their heads turning at precisely the same speed."
 ],
 "skull": [
  "A dragon’s skull fills the far end of a hall furnished entirely in bone. Silver wire bites into its jaws. A line of dead soldiers stands between you and the mounting.",
  "Look for the order’s insignia",
  "Beneath the dust, each breastplate bears the same silver dragon. The banner still has a socket for a pole. Every helmet turns as you lift it.",
  "The last wire snaps like a harp string. Swords come free along both walls.",
  "The banner opens above you. The soldiers salute it, then lower their blades across your path."
 ],
 "supper": [
  "A place has been laid for every member of your company. Butter melts into the bread. At the organ, the count bows without interrupting the music. “How far you have come for a little hospitality.”",
  "“What do you want from us?”",
  "“For once, an honest account of my country.” His fingers hold the last chord long after his body has faded from the bench. The doors slam. One candle bends toward the organ.",
  "Air whistles past a loose panel behind the pipes. Beyond it a staircase descends into the hollow wall.",
  "Beneath your plate lies a folded letter addressed in the same hand as your invitation. The gravy on the plate is still warm."
 ],
 "heart": [
  "Each pulse of red light shows another turn of the winding stair. The whole tower flexes under your feet. Far above, an enormous crystal heart beats in its iron cradle.",
  "Wait through one heartbeat",
  "The hooks on the wall move a fraction before each shudder. Dust falls from the ceiling. You have time to reach the crystal if you move between beats.",
  "Your first blow sounds like a bell. The stair tilts and suits of armour wrench themselves from their brackets. A pale figure crawls headfirst down the wall."
 ],
 "gertruda": [
  "A girl has arranged silk slippers in a row along the bed. “He says I may choose any pair for dinner.” She still has straw from the village road caught in her hem.",
  "“Do you know how to get home?”",
  "“The stairs change. Yesterday I found the kitchen twice.” At the mention of Mary she stops smiling. “Has she been sleeping at all?”",
  "Gertruda takes off the slippers and carries them in one hand, following you barefoot toward the courtyard.",
  "She slips behind a hanging and finds the narrow servants’ stair. “I’ll wait for the bells. Tell Mother I chose my own way.”"
 ],
 "rahadin": [
  "A dark elf at a desk wipes a key with a square of linen. As you approach, the room fills with the sound of people begging for their lives. He seems unable to hear them.",
  "“What is that sound?”",
  "“My service to this house.” He puts the linen away, edge to edge. “If you wish to see my master, give me your names. I shall add them to the others.”",
  "The key drops into his pocket. The screaming rises until the scrape of his blade is almost gentle by comparison."
 ],
 "brazier": [
  "Seven stones rest in hollows around a basin of flame. A line of verse curls around the rim. An hourglass stands ready to turn as soon as a stone leaves its bed.",
  "Read the verse by firelight",
  "You trace the words. Green leads to coffins, blue to an ancient place of magic. The road to the master’s tomb is the colour of ripe wheat. One stone is worn smooth from use.",
  "The flame turns the colour of summer grain. Through it you can see the outline of a coffin. The first grains of sand begin to fall."
 ],
 "final": [
  "The room you saw in the cards has been waiting for you. The count stands where the candlelight ends. He greets each of you by name, leaving your ally until last.",
  "“Why let us come this far?”",
  "“Have you never kept a guest talking because you dreaded the silence after they left?” For one instant he looks very old. Then he smiles. “Your turn to entertain me.”",
  "The candles die in order, nearest first. When the last flame goes out, he is already among you."
 ],
 "coffin": [
  "Mist runs along the floor against the draft and pours between the lid and the lip of a black coffin. From inside comes one uncertain beat. You have only the length of a few breaths.",
  "Listen before lifting the lid",
  "A voice speaks from behind your own teeth. “There must always be someone to keep the gates. Think what you could do with the key.” One of your companions asks why you are smiling.",
  "You finish what you came to do. Somewhere high above the crypt an ordinary bird begins to sing.",
  "You close your hand around the key. The others walk toward daylight. Your shadow stays on the lid."
 ],
 "orphans": [
  "The millstones grind overhead. From a crate by the flour sacks two children whisper the numbers of passing footsteps. Morgantha wipes her hands. “You’ve come to collect an order?”",
  "“What would you take for those children?”",
  "“A year of your good dreams.” She puts a pen beside a greasy ledger. Freek has worked one nail loose in the crate. Myrtle watches your hand.",
  "You ease the lid up. Flour explodes across the landing as three furious voices cry out from the stairs.",
  "Morgantha blots the signature and opens the crates. That night you wake remembering the shape of a house where you were loved, but no faces."
 ],
 "bones": [
  "Henrik backs into a stack of unfinished coffins. “I was only to keep the bag until the festival.” Above you, a heavy crate shifts on bare boards.",
  "“Why steal bones from a church?”",
  "“They kept things out. Things like the guests upstairs.” He points to a loose board. “Take the sack if you must. Please don’t let them hear the nails.”",
  "You carry the little bundle down against your chest. When it is back beneath the church, the air in the nave grows warm.",
  "A lid bursts upward. A white hand catches the next crate and tips it open. Henrik bolts down the stairs."
 ],
 "festival": [
  "Rain runs from the wicker sun into the baron’s eyes. His last torch goes out. One unfortunate guard laughs and the crowd parts around him. A rider is already uncoiling a rope.",
  "Find a way through the crowd",
  "Lady Wachter offers a gloved hand from a doorway. Across the square the inn’s kitchen door is ajar. The children beside you still have a basket of firecrackers.",
  "You hold the horse fast. Izek swings his axe at you. The swordsman lunges past the horse’s shoulder while the prisoner scrambles clear of its hooves.",
  "You slice the rope and shout Lady Wachter’s name. Her servants lift the guard and carry him behind the gate. By the time Izek reaches it, the bolt has dropped. Half the square heard who gave the order.",
  "Firecrackers snap under the empty stalls. Izek spins toward the noise. You cut through the rope, haul the guard to his feet and duck behind the stalls. The cook pulls you into the Blue Water Inn and hides him in the pantry."
 ],
 "rictavio": [
  "The carnival master has held half the inn spellbound with a tale of a tiger and a tax collector. When a raven taps the pane he drops his accent in the middle of a word.",
  "“What does three taps mean?”",
  "“That someone has been watching the road for us.” He closes his notebook. The page you glimpse is a meticulous drawing of a vampire’s jaw. “Tell me what the cards said.”",
  "He shows you the seam of his disguise. “Van Richten. Keep calling me Rictavio until we are well away from here.”",
  "The raven hops along the sill and drops a strip of wine-stained paper. The Martikov family is asking for help."
 ],
 "arabelle": [
  "A fishing boat drifts broadside across the grey lake. The man in it heaves a wriggling sack overboard, then calmly puts his line back in the water. A small hand pushes through the weave.",
  "Judge the drift",
  "The sack is sinking just beyond the reeds. Bubbles mark its path. You can reach it from the bank with a cast or go into the water yourself.",
  "The cold closes over your head. You catch the sack by its neck and break the surface with a coughing girl in your arms.",
  "The loop catches a torn corner. All four of you haul together. “Arabelle,” the girl manages, spitting lake water. “My name’s Arabelle.”"
 ],
 "mage": [
  "An elk rises on its hind legs and becomes a wild-haired man in a torn robe. Lightning crawls between his fingers. “How many of you are real this time?”",
  "“Who else has been here?”",
  "“A hundred villagers. A boy from the church. We marched on the castle.” He frowns. “Or will march. I cannot seem to get the river on the right side of yesterday.”",
  "He lowers his staff. “Never trust a victory in that castle until you have seen the crypt.” The clouds begin to part.",
  "You reach through the nearest image. All the others raise their staves at once. The smell of scorched wool fills the air."
 ],
 "knights": [
  "A mailed corpse sits so still that a spider has bridged the gap between his gauntlets. Godfrey steps around the web. “Vladimir, listen to them. We have kept this vigil long enough.”",
  "“Why protect the creature who killed you?”",
  "“Protect him?” Vladimir laughs and the web snaps. “Every day in this prison is punishment. Would you give him the mercy of an ending?” Godfrey looks toward the empty chapel.",
  "Godfrey traces a dragon in the dust. “Bring our lord’s skull back from the hall of bones. Perhaps he can still call us home.”",
  "Vladimir rises. The sword across his knees has left a groove in the stone. His knights rise with him."
 ],
 "beacon": [
  "The skull fits the empty place in the tomb. A thin silver line runs along the join. From the tower above comes the slow beat of enormous wings.",
  "Call to the knights",
  "For the first time the dead turn away from the castle. Godfrey removes his helm. “Please. Let him see what is left of us.”",
  "White fire climbs the tower. For miles around, people step out to see the beacon. Empty suits of armour settle softly against the walls."
 ],
 "abbot": [
  "A young woman in a patched dress repeats the same three steps between the tables. The Abbot counts time with a spoon. “A wedding gown will finish the work. In exchange, perhaps a miracle?”",
  "“Has anyone asked Vasilka?”",
  "The spoon stops. “She was made for happiness.” Vasilka reaches toward the window. The Abbot gently moves her hand back to the proper position for a dance.",
  "You push the spoon away. The Abbot stands, unfolding wings that fill the hall. A hulking figure covered in stitches steps out between you and the door.",
  "You offer your hand and wait. Vasilka passes it by and walks out into the garden, choosing each step for herself."
 ],
 "sergei": [
  "The pool reflects a blue sky you have never seen in this valley. A man in bright armour reaches up through the reflection. Ireena whispers a name she has never told you.",
  "“Ireena, do you know him?”",
  "“I remember his hands. I remember a wedding morning. And I remember being Ireena.” She grips your sleeve. “Will you stay with me while I decide?”",
  "She takes his hand. The two figures on the water walk away together, leaving the surface quite still.",
  "She releases your sleeve. “He knew me once. Today I choose the road.” Your reflections return beneath the clouds."
 ],
 "flame": [
  "An emerald curtain stretches across the arch without burning the wooden gate. On the battlements two horned statues lean forward as if straining to hear your plans.",
  "Test the edge with a twig",
  "It comes back rimed in green fire. Above the arch the stone is bare, though fresh scratches cross the ledge beside the statues.",
  "Halfway up, a claw closes over the lip above your hands. Stone flakes away from a pair of opening wings.",
  "The curtain folds inward. Through the green glare a single winged shape drops from the parapet."
 ],
 "roc": [
  "A single feather longer than a spear sails over the bridge. Your shadows vanish. The pack straps across your shoulders pull upward in a sudden gale.",
  "Find an anchor",
  "An iron ring is set into the stone under the arch. Beyond its shelter the narrow span leaves room for scarcely two abreast.",
  "You knot your belts through the ring and hold each other down. A vast wing brushes snow from the entire span and passes on.",
  "You brace against the parapet. Talons the size of scythes close around the stone where you stood."
 ],
 "huts": [
  "A cradle rocks in a hut raised on black roots. A woman hums to the bundle inside. Under the floorboards something green glows in time with the song.",
  "Look into the cradle",
  "The baby has no breath. Lysaga watches you see it. “A mother is entitled to her memories.” Behind you, stepping stones lead out across the bog.",
  "The lullaby breaks off. The floor kicks upward, splitting planks around the hidden gem.",
  "You retreat across the stones. Lysaga points after you. A scarecrow jerks free of its stake to bar your way."
 ],
 "marina": [
  "Water laps against the feet of a stone woman with Ireena’s face. A drowned man in fine clothes kneels before her, wringing river water from his sleeves.",
  "“What did you do to her?”",
  "“We thought death would save Marina from him.” He looks across the flooded fields. “He took the whole village in payment.” Ireena has turned quite pale.",
  "Ireena touches the stone cheek. “There was another name before Marina. And a man called Sergei.”",
  "You let the old man finish. By the time he fades, you can trace the streets of the drowned village by the places he pointed."
 ],
 "towerdoor": [
  "A band of iron seals the door. Eight little figures hold their arms at improbable angles. There is a word in the lintel, half hidden under a nest of dried reeds.",
  "Clear the reeds and copy the figures",
  "The letters read K H A Z A N. You copy each pose in order. When you finish, the iron mouths shape six silent letters. Perhaps the door expects a name.",
  "The last dancer bows. Iron slides into stone and the air of a long-shut library rolls over you."
 ],
 "ez": [
  "A woman is sewing up a cut in her sleeve while still wearing it. Her sword lies across her knees. “If a man in a ridiculous hat sent you, tell him I can find my own way home.”",
  "“Who taught you to hunt?”",
  "“Rudolph van Richten. He taught me to leave a room by a different door. Now he seems surprised that I can follow him.” She bites through the thread. “Your turn.”",
  "She studies the scars. “If you can get a spawn into running water, keep it there.” She marks a crossing on your map.",
  "You both lay down your blades. Ezmerelda spreads out a creased plan and weights the corners with silver coins."
 ],
 "vats": [
  "Purple foam runs down the side of the last full vat. A man in a coat of leaves is shaking the last drops from a black vial. Behind him a little boy hides under the tasting table.",
  "Look for a way to save the wine",
  "The outlet is still closed. A clean cask sits under a separate spout. The boy points to a lantern hanging just above a trail of spilt spirit.",
  "You pull the boy clear and reach for the spout. The druid whistles through his teeth. Thorny limbs punch through the doors.",
  "The spirit catches with a soft thump. Shapes move through the smoke, dragging roots behind them."
 ],
 "wine": [
  "Davian runs a hand along the wagon axle. “One more trip before that splits. Two customers. You tell me who needs a little hope more.”",
  "“What happens to the other customer?”",
  "“Krezk shuts its gates a little tighter. Or the Blue Water runs dry and half Vallaki stops coming in to trade news.” He passes you the reins. “There’s no spare wagon.”",
  "A keg rattles over the stones toward Krezk. At the gate someone recognises the winery brand and starts calling for help unloading.",
  "Urwin rolls the first barrel into the Blue Water himself. “You’ll have beds here whenever you need them.” The shutters open before dusk."
 ],
 "lich": [
  "A skeletal librarian is sliding index cards through fingers without flesh. “I know where the book is filed. I know the year it was bound. Would you be so kind as to tell me who wrote it?”",
  "Read the dedication",
  "The dedication is to the author himself, Exethanter. A tiny portrait shows the same high cheekbones. His eyes follow your finger toward a lacquered box.",
  "“Of course. How embarrassing.” Exethanter straightens a collar that rotted away centuries ago and ushers you into the stacks.",
  "The box cracks. Every card in the room lifts into the air. The librarian remembers enough of his old wrath to speak a killing word."
 ],
 "gift": [
  "There is a shape inside the amber where your reflection ought to be. It stands a little straighter than you do. It is already holding out a hand.",
  "“What do you take in return?”",
  "“Only the right to be remembered when you are offered a throne.” On the other side of the glass your companions have begun to back away from you.",
  "The amber is warm as skin. Your reflection stays behind when you turn away. Its smile follows you into the dark.",
  "You press the broken seal into place. For three heartbeats a fist strikes the amber from the inside. Then you see your own tired face again."
 ],
 "ritual": [
  "Lightning sketches the ribs of a giant woven from living branches. Inside its chest the missing winery stone rises a handspan with every verse the druids sing.",
  "Count the voices",
  "One singer is always half a beat ahead. His staff marks the change of verse. The gem will be within reach at the next change, if the giant stays still that long.",
  "You step into the circle in the silence between verses. The leader points his staff at you and every voice turns to a snarl.",
  "A wooden hand closes around the stone before you can reach it. The hillside shakes as the giant plants its first foot."
 ],
 "tree": [
  "The hilltop smells of pennies. A black axe hangs in the side of a tree and dark sap creeps up the handle toward the hand that cut it.",
  "Follow a root downhill",
  "The root threads through a dead vine and ends in a shoot of brilliant green. When you touch the shoot, the whole tree contracts.",
  "The first cut spills black sap over your boots. Smaller trees pull their roots free and close around the trunk.",
  "The cutting curls around a fleck of green stone. You wrap it in waxed cloth and mark the direction of the root."
 ],
 "prisoners": [
  "Children sit in pairs behind wicker bars. A woman with a wolfskin over her shoulders slides a key along the floor with her foot. “Kiril makes them fight. Only the winner gets to join the pack.”",
  "“What do you want from us, Zuleika?”",
  "“A different leader. And enough time to get them out.” She looks toward the tunnel. Someone is whistling down there. The children all stand up.",
  "Zuleika lifts her chin and calls Kiril a coward in front of his pack. The whistling stops. Claws rake the stone.",
  "The key sticks once, then turns. As the children run for the spring, a grey shape leaps across the tunnel mouth."
 ]
}
const PLACES = {
 "road": [
  "The coach tracks stop abruptly in a wall of fog. Ahead two stone pillars rise above the pines. In your hand the letter is growing damp."
 ],
 "gates": [
  "Headless statues flank an iron gate. As you approach it swings inward with a shriek that sends a thousand birds up out of the valley.",
  "Look behind the pillars",
  "Both heads lie in the weeds, facing the road you came from. The gates close behind the last of you."
 ],
 "forest": [
  "A sweet, sick smell hangs beneath the firs. Ravens are dropping one by one into a patch of bracken a few yards off the road."
 ],
 "river": [
  "A cold wind comes upstream. A village clings to the far bank under an impossibly high cliff. A few lights still burn there."
 ],
 "village": [
  "You smell wet wool and wood smoke. Most windows are bricked up. A woman is crying upstairs. Across the square a man in a wine-stained apron turns a sign to OPEN."
 ],
 "house": [
  "Two children stand in their nightclothes beside a wrought-iron gate. “There’s a monster in the cellar. Our little brother is still inside.”"
 ],
 "crossroads": [
  "The sign points west to Vallaki and down to Tser Pool. Beyond it a set of wooden steps goes up to an empty gallows. Fresh mud marks the top step."
 ],
 "pool": [
  "Painted wagons form a horseshoe beside the pool. A fiddler stops halfway through a dance. “She said you’d arrive before I learned the ending.” He points to a lighted tent."
 ],
 "falls": [
  "Spray from the falls tastes of stone. High above you a narrow bridge spans the gorge.",
  "Peer through the spray",
  "A raven follows the high road from perch to perch. You see where the trail doubles back to reach the bridge."
 ],
 "carriage": [
  "A wheel taller than a child turns in the mud and stops. Steam gathers around the heads of four motionless horses."
 ],
 "gatehouse": [
  "Wind pours out of the chasm. Every time the drawbridge chains tighten the pins slide in their sockets.",
  "Check the crossing",
  "In the middle the planks are worn by wheels. At the edges three have rotted through. You agree to follow the wheel marks in single file."
 ],
 "castle": [
  "Somewhere in the keep a musician plays the same four bars over and over. Wet footprints lead through bronze doors toward the music."
 ],
 "mill": [
  "The wind is still, yet the sails creep round. A pie cools above a heap of little white chips. A child coughs between turns of the wheel."
 ],
 "vallaki": [
  "The guards ask you to smile before they open the gate. Rain has loosened the last festival posters. A painted blue waterfall swings above the only crowded doorway."
 ],
 "lake": [
  "One boat remains on the grey water. Its owner keeps glancing down as though something inside is trying to stand up."
 ],
 "mountain": [
  "A line of blackened trees climbs the bare slope. An elk watches you with the weary expression of a man kept awake too long."
 ],
 "luna": [
  "The roads part beside a low stone wall. A shelf of dry ground under the pines would take four bedrolls.",
  "Check the ruts",
  "Wheels turn toward the marsh. Hoof prints take the upper road. Between them are marks like a heavy sword dragging in the dirt."
 ],
 "manor": [
  "A dragon watches from a mansion with half its roof gone. A pale light moves from one empty window to another. You hear a mailed hand knocking from inside."
 ],
 "raven": [
  "Three ravens perch on a weathered sign. One has a purple stain on its beak.",
  "Offer a hand",
  "It drops a grape stem into your palm and hops along the arm pointing to the winery."
 ],
 "krezk": [
  "Smoke rises from little chimneys inside a high wall. The abbey bell sounds for a meal. Something on the hill answers with a long, uneven howl."
 ],
 "pass": [
  "A green light spills through the snow where the road crosses under an arch. Far below a white river threads the gorge."
 ],
 "berez": [
  "The road sinks into a street of drowned cottages. Chairs float against the eaves. A lullaby drifts from a hut high above the water."
 ],
 "tower": [
  "Wheel marks end beside a painted wagon. A causeway leads to a square tower wrapped in scaffolding. Its door has neither hinge nor handle."
 ],
 "wines": [
  "A cart lies tipped among the vines. Someone has tied white linen to a rake above the pressing shed. A man urgently signals you to get down."
 ],
 "temple": [
  "Ice glitters in the seams of the black stone. Six colossal figures hide their faces inside. Your lantern burns blue."
 ],
 "hill": [
  "Thunder travels through the ground before you hear it. You climb past cairns crowned with rusted blades. Voices count in time on the summit."
 ],
 "den": [
  "A wolf’s head carved into the mountainside opens its jaws onto a tunnel. A child inside is trying very hard to keep quiet."
 ]
}
const LOCAL = {
 "Brewery": [
  "A gnome on the hill waves both arms. Behind him the brewery chimney belches blue smoke. Between gusts you can hear the clatter of men nailing boards over something.",
  "Study the warning",
  "The chalk is fresh. Someone has drawn a rat beside a boot for scale. The rat is larger."
 ],
 "Merchant": [
  "A woman hefts a crate onto the one cart still upright. “If you’re going up there, take a light. Two if you can spare the coin.”",
  "“What happened to that wagon?”",
  "“The driver heard knocking inside the load. Stopped to let whoever it was out. He’s still running.”"
 ],
 "Glowkindle": [
  "The gnome has a green brace over one shoulder and a pint going flat in each hand. “One moment I’m planning a new taproom. Next, the crew are screaming and something’s eating through the oak.”",
  "“Start with the last normal thing you saw.”",
  "“Nell took a lantern down to check an old wall. She came back for a pick. I told her to make the hole wider.” He looks at the hatch. “I should have gone with her.”"
 ],
 "Foreman": [
  "The foreman has ticked off every name on a slate except the last. His thumb has rubbed that one almost away.",
  "“Who is missing?”",
  "“Nell. Blue coat. If she found a way out it’d be through the old coal chute. She showed me how to work it.”"
 ],
 "Cellar hatch": [
  "The crew lift a heavy sack off the trapdoor. A draught snuffs the candle at your knee. From below comes the sound of an iron hoop rolling in smaller and smaller circles."
 ],
 "Hill road": [
  "Across the yard a mule is tugging at its hitch. The road drops past the merchant’s cart and out of sight among the trees."
 ],
 "Coal chute": [
  "Behind a stack of split staves, a square of daylight shines through a keyhole. The wood below the latch is scored by fingernails."
 ],
 "Barrel stacks": [
  "Something small scurries under the first rack. The next sound is much heavier. Your lantern throws a dozen moving shadows across the ceiling.",
  "Listen without moving",
  "The scratching dies when you hold your breath. Whatever is behind the beer can hear you too."
 ],
 "The breach": [
  "The new cut in the wall exposes dressed stone, quite different from the brewer’s brick. Through the gap you can see four colours repeated across the floor."
 ],
 "Upstairs": [
  "A warm square of light opens above you. A worker holds the hatch just wide enough for a whispered question. “Anyone with you?”"
 ],
 "Four panels": [
  "A dead rat lies neatly divided at the join between two tiles. The blade has slid back into the wall. The first row is close enough to touch with a boot while you keep your weight on safe stone."
 ],
 "Well room": [
  "The sound of dripping water carries around a bend. An iron chain slides once against the stone, then stops as if someone is listening."
 ],
 "Laboratory": [
  "A copper line disappears through the lintel. The plaster around it is black, and the sweet burnt smell catches in your throat."
 ],
 "Cellar": [
  "You can smell the spilled ale again. A boot print in the dust marks the safe side of the last blade."
 ],
 "Well shaft": [
  "Your light reaches a gap between two stones. A scrap of blue cloth hangs there. A dozen tiny legs feel their way along the underside of the bucket.",
  "“Can you hear me?”",
  "Your own voice returns much louder than you expected. Something below scrapes across the lining in answer."
 ],
 "Silver dishes": [
  "A silver rim gleams beneath the dust. The cup beside it has tipped over without spilling a drop. Its contents have hardened to a skin."
 ],
 "Corridor": [
  "The line of painted tiles leads back to the crossroads under the old tower. Above it the ceiling is lined with blade slots."
 ],
 "Blue pipe": [
  "A threaded brass wheel turns a fraction each time the pipe knocks. Someone has tied it open with wire. Nell’s invoice might explain which line it feeds."
 ],
 "Scorched bones": [
  "A blackened hand still grips a pair of tongs. Silken threads run from the fingers to the rafters. One goes taut as you lean closer."
 ],
 "Bookshelves": [
  "The lower shelves are charred through. A row of notebooks survives behind a warped iron strip, beyond the reach of the fire."
 ],
 "Store": [
  "An open door gives on to rows of little stoppered bottles. A soft clicking, like a spoon against a tooth, comes from near the floor."
 ],
 "Blue vial": [
  "A little animal puts both forepaws in the spill and drinks. A crack runs down the glass beneath its claws. You have a moment to reach it before it drinks again."
 ],
 "Potions": [
  "The surviving bottles are sealed with wax. A faded hand has drawn a heart on one label and a running man on another."
 ],
 "foreman": [
  "“If I give you this key I’ll have to explain why I had it.” He glances toward the office. “The locks were supposed to come off when the night shift started.”",
  "“Why lock a coal chute?”",
  "“Someone was moving stock after hours. I thought it was beer. Now I’m not so sure.”"
 ],
 "chute": [
  "The ladder ends in two broken prongs above a dark drop. A little light from the grate shows a free end of rope and a boot wedged against the stone."
 ],
 "ledge": [
  "Nell holds on to your wrist after her feet reach solid ground. “That paper goes upstairs with me. They’ll say I opened the wrong line otherwise.”",
  "“What’s on the other side?”",
  "“A floor that cuts. Look for the little brass catch against the skirting. You can lock it from this side.”"
 ],
 "shaft": [
  "The chain will take her weight, but the winch has no brake. Someone will have to hold the handle until the others can get her over the lip."
 ],
 "drain": [
  "The pressure needle has gone past the last painted mark. A full turn should close the feed. If the glass breaks, the spray will hit the ward circles behind you."
 ],
 "dry": [
  "In the sudden silence a strand of web slides across the back of your neck. There is still time to take a position by the door."
 ],
 "burst": [
  "The room smells of hot sugar. Above the spray, eight points of light turn as one to follow your lantern."
 ],
 "report": [
  "An empty space waits for your signature. Nell keeps a hand on the invoice. Glowkindle has put a second purse on the counter, out of sight of the crew.",
  "“What would make this right?”",
  "“Put a second pair of hands on every night shift,” a worker says. “Even if that means we have to tell the guild why.”"
 ],
 "Shepherds": [
  "Two dogs are barking at a line of grey backs. As the flock splits, one shepherd goes down beneath a hurdle. Another wolf peels away to head off the leading ewe.",
  "Look at the way they move",
  "The lead animal waits until the last straggler is past, then swings wide. Someone has taught these wolves to herd."
 ],
 "Bell ringer": [
  "A child beneath the market bell is sounding a much smaller one. Each time it rings she listens in the direction of the river.",
  "“May we sit with you?”",
  "She nods and makes space on the step. “You have to wait between rings. She thinks it’s a game.”"
 ],
 "Shepherd’s Crook": [
  "A lamp burns in an upstairs window in broad daylight. The sign over the inn door has been wrapped in cloth to stop it knocking."
 ],
 "Council hall": [
  "Two men are arguing on the other side of the door. You catch the words “winter grain” and “eight hundred” before a clerk ushers you forward."
 ],
 "General store": [
  "The grocer has turned the empty flour bins into seats for waiting customers. “I’ll sell you what I have. Leave the last sack for the families on the hill.”",
  "“How long can you hold out?”",
  "“Until the next grain cart. If the council lets that one leave too, we’ll be eating next spring’s seed.”"
 ],
 "Westly’s farm": [
  "The road to the western pastures is marked by scraps of wool on the hedges. Beyond the last cottage you can see a fence lying flat."
 ],
 "Willen": [
  "The door upstairs is open a finger’s width. Father Merriksonn comes out with a stained cloth. “He’s awake. Please don’t all stand over him.”",
  "“Can he manage visitors?”",
  "“One question at a time. And try to keep a straight face. The last visitor laughed and he wouldn’t speak for an hour.”"
 ],
 "Innkeeper": [
  "The innkeeper lays four bowls on the bar and scrapes the bottom of the pot to fill the last. “If you came to buy wool, you’ve picked a fine week.”",
  "“Who saw the first raid?”",
  "“Ask the families out west. Ask them separately, mind. They’ve spent so long telling one another the story it’s turned into a song.”"
 ],
 "Square": [
  "Outside, the auctioneer takes down another chalk price. Across the square a clerk holds the council door open."
 ],
 "Tillus Merrion": [
  "Tillus straightens a column of coins and begins again when one rolls away. “Every animal lost costs a family a winter. Can you put an end to it?”",
  "“What are you actually paying us for?”",
  "“A flock that stays where we put it. I’d prefer proof I can lay on this table.” Father Merriksonn clears his throat. “Peace would do.”"
 ],
 "Corel": [
  "A hunter sets a muddy boot on a stool and unrolls a hide map across his knee. “Tell me how close you want to get before they know you’re there.”",
  "“Which route would you take?”",
  "“Along the water. Stone takes less of a print. If we take live bait, though, they’ll hear it a mile away.”"
 ],
 "Inn": [
  "A thread of cooking smoke curls above the Crook. The door is propped open for the councillors’ return."
 ],
 "Ford": [
  "A small hoof has punched through the soft bank. A second trail, much deeper, follows it into the reeds. You hear the thin clank of a bell."
 ],
 "Wolf tracks": [
  "At the fence the paw prints divide. One trail is evenly spaced. On the other the front paws have sunk deep and there are no hoof marks beside them."
 ],
 "Flock": [
  "A pen of ewes presses tight against its gate. Beyond the fence is an empty strip of meadow with cover on either side. A good place to wait, if you can bear the bleating."
 ],
 "Welton": [
  "The village bell calls the workers in from the fields. Every gate between here and the square stands open."
 ],
 "Woods": [
  "The last pasture ends at a wall of thorn. Beyond it the ground falls away into wet, uneven country."
 ],
 "Owlbear": [
  "A great hooked beak snaps shut where your shoulder would have been. The creature keeps turning to protect one side. A patch of its feathers has burned down to the skin."
 ],
 "Farm": [
  "Through the trees you can still make out the white line of hurdles and the roof of Westly’s barn."
 ],
 "Cave mouth": [
  "The smoke curls out of a deliberate ring of stones. Between you and the first sentry, pale bits of bone hang from a cord at ankle height.",
  "Wait for the sentry to turn",
  "It looks back toward the fire and calls a change of watch in perfectly ordinary Common."
 ],
 "Smoke hole": [
  "Hot air rises from a crack in the hillside. If you lie flat and edge forward, you can hear two voices arguing over the noise of the fire."
 ],
 "Treeline": [
  "At the forest edge your scent will carry away from the den. You could gather yourselves there and try another approach."
 ],
 "Drawings": [
  "Four sets of claw marks frame a charcoal figure with both arms raised. The youngest pup stands on tiptoe to add one more line."
 ],
 "Return trail": [
  "The tracks run east toward Welton and west along a high, dry ridge. Bolt is waiting to see which way you turn."
 ],
 "rumors": [
  "The innkeeper draws a map in a spill of flour. The farms are miles apart. On the night in question the moon was bright enough to see the latch on a barn door."
 ],
 "featherock": [
  "Willen is sitting upright against a stack of coats. “They’ve told you I took a knock on the head, haven’t they?” He motions for you to shut the door."
 ],
 "testimony": [
  "His shoulders drop. For the first time he looks you in the eye. “One of them sounded more frightened than I was. What do you suppose could frighten a wolf?”"
 ],
 "corel": [
  "He uses a little twist of wool to mark the flock. “I’ll follow the sign. If you put sheep out there I need to know who’s bringing them home.”"
 ],
 "owlbear_fight": [
  "The creature has caught your scent. Its head comes up and it drives its good shoulder through a sapling to reach you."
 ],
 "owlbear_after": [
  "The sudden quiet is broken by the ticking of embers in the fur. The injury on its flank is old enough for the skin to have started knitting."
 ],
 "clue": [
  "The tooth marks form a neat half circle. Scorching starts at the centre and spreads outward. You mark the distance between the canines in your notebook."
 ],
 "approach": [
  "A sentry pads into the gap, one foot on the alarm cord. “Another step and the whole hill hears it. Say what you came for.”"
 ],
 "alarm": [
  "The last bone stops rattling. “You have ten breaths,” says a voice from the dark. A smaller voice starts counting them."
 ],
 "backdoor": [
  "Bolt insists the pups must have somewhere to live when winter comes. Flame says there will be no winter for them if the hunters find this entrance."
 ],
 "parley": [
  "A grey wolf pushes a flat stone across the fire with his paw. A map of Welton has been scratched into its face. “Show me where we may eat without someone coming after us.”",
  "“Why did you spare Willen?”",
  "Bolt glances at Flame. “He asked us to. Until that morning no one had ever asked us anything.”"
 ],
 "betrayal": [
  "“Enough promises,” Flame spits. Hot air rushes across the fire. Bolt is trying to get up, but one foreleg folds every time he puts weight on it."
 ],
 "after_flame": [
  "A pup comes out with a strip of cloth in its teeth. Bolt lets you bind his foreleg. “Tell me exactly what you intend to say when you stand in their hall.”"
 ],
 "after_pack": [
  "A limping guardian places herself between you and a knot of pups. “They don’t remember being anything but this. Please let them grow up somewhere.”"
 ],
 "drawings": [
  "A pup taps the figure and tries out a human name. “Alexi.” The older wolves fall silent. Someone has drawn a fork of lightning where his face should be."
 ],
 "settlement": [
  "The clerk turns the map so all five seats can see it. A farmer lays a broken latch on the table. “Which of those lines keeps this from happening again?”"
 ],
 "vote": [
  "Each councillor gets a pale stone and a dark one. The clerk draws a line down the middle of the table and looks to you for the last word."
 ],
 "relocated": [
  "As the pack disappears over the ridge, the clerk offers you a statement with one blank line. An accurate account may be harder to sell than a clean victory."
 ],
 "ending_force": [
  "At the edge of the yard a shepherd hangs up his spear. Inside, Tillus counts the agreed sum twice before pushing it across the table."
 ],
 "ending_treaty": [
  "The first boundary post goes in before supper. Willen holds it steady while the farmer who laughed at him drives the mallet."
 ],
 "ending_relocation": [
  "A runner reports that the western track is empty. The shepherds open their gates a little at a time and watch the hillside."
 ],
 "bell": [
  "The child shows you a dent in the brass. “Clover did that kicking the bucket over. I told her off for it. I didn’t know it would be the last time.”"
 ],
 "ford": [
  "The young wolf’s paws are sliding on the stones. Every time it loses its grip, the current takes the lamb a little farther under. It cannot hold her and bark for help at the same time."
 ],
 "lamb": [
  "The bell rings once. Clover stumbles into your knees and the wolf sits down hard in the shallows, too tired to run."
 ],
 "flood": [
  "You catch a root and haul yourself clear. Across the ford the young wolf has braced its back against the lamb until she can find her feet."
 ],
 "circle": [
  "The pack closes around the map. Flame scratches a line through a row of farms. “And when the snow covers your pretty boundary, who is going to feed us?”"
 ],
 "bluff": [
  "Sand rattles over the wet ink. The clerk blows it away, folds the paper and files your names beside the claim."
 ],
 "exposed": [
  "The drover describes the last limping pup so precisely that nobody looks at you when the clerk takes a stack of coins back."
 ]
}
const AFTER = {
 "bridge1": "The last wolf slips into the current. You pull the satchel ashore and empty out the river water. The road to the village is clear.",
 "cult0": "The mound collapses into dead leaves. For a moment you hear two children laughing far above the water. Then the walls begin to close in.",
 "cult1": "The bones settle at the foot of the altar. The thirteen shadows gutter out together. Smoke starts coming down the stairs.",
 "doru1": "Donavich climbs down one step at a time. He kneels beside his son and puts his coat around him. He spends a long time straightening the collar before he asks you to leave.",
 "orphans0": "Myrtle pushes the lid off with both feet. Freek has her hand before she hits the floor. You lead them down past the silent wheel.",
 "bones1": "Henrik points with a trembling finger. Beneath the loose board you find a bundle wrapped in church linen. You carry it back to Saint Andral’s before dark.",
 "festival0": "With Izek and the other guard beaten back, you steady the horse and cut the rope from the young guard’s ankle. A woman helps him up. For once, nobody in the square is smiling on command.",
 "mage1": "The duplicates flicker out. An old man sits in the wet grass, staring at his palms. “That was real,” he says with astonishment. “All of you are real.”",
 "knights1": "A silver banner lies where Vladimir stood. Godfrey kneels and smooths it across the flagstones. “One day we must all be allowed to rest.”",
 "skull0": "You ease the skull down from its mounting. A gust of clean mountain air comes from between its teeth. Somewhere west of here an empty tomb waits.",
 "skull1": "A mailed hand releases the flag. You lower the banner and lift the great skull from its resting place in the hall.",
 "vats0": "The boy turns the spout with both hands. A clear red stream splashes into the good barrel. For the first time Davian lets himself smile.",
 "vats1": "When the smoke clears the spoiled wine is gone. Davian counts the intact barrels. “Enough for one wagon. Help me get them down.”",
 "ritual0": "The giant’s knees fold. The last singer falls silent. You fish the warm green stone out of the wreckage before it rolls down the hill.",
 "ritual1": "Wintersplinter tears itself apart trying to stand again. The gem tumbles into the churned earth at your feet.",
 "tree0": "The black roots uncurl from the soil. Halfway down the hill, a single living vine shakes itself free.",
 "huts0": "The hut settles into the mud. Among its broken floorboards the second gem pulses, green and warm as a leaf in sunlight.",
 "huts1": "The last bundle of straw falls into the water. Without the lullaby, all you hear is the quiet slap of water against the stones.",
 "abbot0": "The spoon lies bent in two. Vasilka steps past the fallen guardian and walks out through the open door. Nobody counts her steps.",
 "prisoners0": "Zuleika opens the cages herself. A child asks if the contest is over. “There will be no more contests,” she tells him.",
 "prisoners1": "Wet footprints lead to the spring. You follow them until you can count every child twice. They are all there.",
 "flame0": "Fragments of stone rain into the gorge. The ledge is clear and a narrow track descends to the far side of the gate.",
 "flame1": "The emerald curtain gutters down to sparks. Beyond it the high bridge disappears into windblown snow.",
 "roc1": "The shadow shrinks against the clouds. You scramble past the broken parapet while the bird is still circling wide.",
 "lich1": "The light goes out in the librarian’s eyes. His last index card lands at the foot of a shelf that leads into the amber vaults.",
 "heart0": "The last red fragment bounces down the stairs. For the first time since you entered Ravenloft the stone beneath your boots is utterly still.",
 "rahadin0": "The key rings against the stone. A thousand voices fall quiet so suddenly that you can hear the ink dripping from Rahadin’s overturned bottle.",
 "final0": "Where the count stood there is only mist. It spills through a crack under the door and sinks toward the crypts. You have won a few minutes. Find his coffin before he can recover."
}

extends RefCounted
const F=preload("res://field_magic.gd")
const M=preload("res://grimoire.gd")
# Alternatives share a resolution key. Reopening an interaction never pays twice.
# spell names / intent / resolution / narration / excluded flags / required flags
const ROUTES={
"Coal chute":[["Knock","Open the locked chute","chute_open","A single knock rolls through the casks. The bolt shoots back, scattering flakes of rust. A draft smells of wet rope. From somewhere below, a woman calls, “Is that you, boss?”",["key","rope"]]],
"Barrel stacks":[["Light|Dancing Lights|Darkvision|Detect Poison and Disease","Look between the casks","rats_spotted","You pick out dozens of greasy tracks. The first pair of eyes is a distraction. The others are waiting behind the barrels to your left.",["cellar_clear"]]],
"Four panels":[["Knock","Release the maintenance lock","mosaic_safe","The brass cover jumps. Under it a spring winds down with a long metallic sigh. The last blade sinks into its slot and stays there."],["Find Traps|Detect Magic|Identify","Trace the mechanism","tile_hint","The blades answer four separate catches. Above them an apprentice has scratched a reminder. A bird circles a hill, a stream runs down it, and a campfire waits on the bank.",["mosaic_safe"]]],
"Well shaft":[["Silence|Pass without Trace|Fly","Get across without disturbing the nest","well_resolved","You reach the far curb. The mass of little legs stays curled beneath the lip. Now you can hear someone tapping from behind the lining."],["Message|Locate Creature","Find the trapped worker","nell_voice","“Here! Behind the third stone!” Nell can hear you. She says the little things wake when the bucket chain rattles.",["rescued"]]],
"Silver dishes":[["Mage Hand|Telekinesis","Retrieve the service one piece at a time","silver_taken","A saucer skims above the nest, then another. The last teaspoon comes to rest in your pack without a clink."]],
"chute":[["Fly|Levitate|Spider Climb|Mending","Reach Nell past the broken ladder","rope","You bridge the rotten stretch. A hand reaches out of the dark and grips your sleeve. “Mind the rung below me. It’s hanging by a nail.”",["rescued"]]],
"Blue pipe":[["Detect Magic|Identify|Detect Poison and Disease","Trace the blue liquid","pipe_seen","The blue glow runs against the flow of the brew. It branches at a little wheel behind the web. There’s your shutoff.",["drained","drained_loud","lab_clear"]]],
"Scorched bones":[["Speak with Dead","Ask what happened at the workbench","pipe_seen","“The blue pipe. We left the wheel open. Don’t let the stuff reach the vats.” The jaw falls still. A strand of web trembles above you.",["drained","drained_loud","lab_clear"]]],
"drain":[["Telekinesis|Mage Hand","Work the release from a distance","quiet_valve","A wire loop comes free of the spokes. The wheel turns almost by itself. The ticking in the sight glass stops.",["drained","drained_loud"]]],
"Bookshelves":[["Detect Magic|Locate Object|Identify","Find a surviving spellbook","book_check","A violet stitch glimmers through the soot. The binding falls apart in your hands but the pages inside are intact.",[],["lab_clear"]]],
"Blue vial":[["Detect Magic|Identify|Detect Poison and Disease","Study the growing rat’s reflection","vial_seen","The rat’s reflection doubles before its body does. Another mouthful will do it again. You still have time to interrupt it.",["store_clear"]]],
"Featherock":[["Healing Word|Cure Wounds|Lesser Restoration|Heal|Calm Emotions","Help the frightened patient speak","witness","His breathing slows. “They talked. They argued about whether to let me go.” He asks for a drink, then reaches for his coat. “I’ll tell the council myself.”"]],
"Wolf tracks":[["Locate Animals or Plants|Speak with Animals|Locate Creature","Follow the pack’s route","trail","The tracks run two ways but only the high trail carries the smell of wool. You mark the right fork for the hunters.",["tracked"]]],
"Flock":[["Mending","Repair the split hurdle","fence","The grain draws together under your fingers. A ewe tests the rail with her shoulder. It holds. The shepherd raises a hand in thanks."]],
"ford":[["Animal Friendship|Speak with Animals|Calm Emotions|Water Walk","Guide Clover out of the current","ford_safe","Clover turns at the sound of your voice. One careful step, then a scramble, and a very wet lamb leans into your knees.",["lamb"]]],
"Owlbear":[["Pass without Trace|Invisibility|Silence","Slip past the wounded owlbear","quiet_woods","You skirt the clearing. The great head lifts once, then settles back against a tree. Ahead you smell woodsmoke."]],
"Cave mouth":[["Find Traps|Mage Hand|Silence|Detect Magic","Locate and silence the warning bells","bells","A cord just above the leaves runs through a crack. You catch the clapper before it strikes. Across the clearing the sentry keeps looking the other way."]],
"Drawings":[["Comprehend Languages|Tongues|Speak with Animals|Legend Lore","Interpret the marks along the river","boundary","The repeated strokes count grazing days. The wolves are proposing a boundary, not marking kills. You copy the terms for the forester."]],
"parley":[["Detect Thoughts|Calm Emotions|Speak with Animals","Listen for the pack’s fears","pack_insight","The smallest wolves press against Bolt. “There must be a place where our young can eat.” Flame watches the cave mouth. Bolt lets you finish speaking."]],
"hatch":[["Knock","Unlock the chain on the church trapdoor","door_lifted","The padlock strikes the boards like a bell. Donavich closes his eyes. Below you, someone takes a long, trembling breath."]],
"event:letter":[["Detect Magic|Identify","Examine the letter’s seal","letter_seen","No charm binds the seal. A second impression sits beneath the first, as if someone pressed the wax twice. You copy both marks into your journal."]],
"event:burial":[["Gentle Repose","Bless the body before the burial","repose","Ireena watches you lay the coins in place. “Thank you. I kept thinking I would have to hear him knocking at the door.” She takes her brother’s arm."]],
"event:mary":[["Locate Object|Detect Magic|Identify","Examine the doll for a trace of its owner","doll_seen","Beneath the hem you find a tuft of human hair tied with faded thread. Mary says Gertruda used to tuck little treasures into the seams."]],
"event:skull":[["Locate Object|Legend Lore|Identify","Trace the skull’s journey","skull_seen","For an instant you hear a hundred mail shirts rustling as their wearers kneel. Across the valley an empty beacon waits for the dragon to come home."]],
"event:ritual":[["Detect Magic|Arcane Eye|Clairvoyance","Follow the druids’ chant","ritual_seen","The voices converge on a single point inside the effigy. Each time the chant falls silent, a green pulse moves up through the roots."]],
"event:tree":[["Speak with Plants|Detect Magic|Legend Lore","Listen beneath the bark","tree_seen","A hundred thirsty roots pull in one direction. The deeper they reach, the more insistently you hear the sound of a heartbeat under the hill."]],
"event:arabelle":[["Water Breathing|Water Walk|Fly|Telekinesis","Reach the sinking bundle","save_child","You reach the sack before the lake can swallow it. A little hand closes around your thumb. The girl coughs, then draws breath."]],
"event:bones":[["Locate Object|Detect Magic","Find the right crate without forcing the others","holy_bones","Behind the last of the pine boards you find the bones wrapped in linen. The other lids remain undisturbed."]],
"event:lich":[["Greater Restoration","Restore the scholar’s memories","restore_name","He turns a brittle page and speaks his name aloud. For a moment he sounds like a man coming home."]],
"event:children":[["Detect Magic|See Invisibility","Study the little footprints","ghost_hint","Two sets of prints stop at a solid wall. One small hand keeps reaching through it for a stair rail."]],
"event:towerdoor":[["Comprehend Languages|Identify","Read the worn inscription","tower_hint","A name survives in the grooves above the dancers. KHAZAN. The last letter is almost hidden beneath a lichen bloom."]],
"event:brazier":[["Identify|Detect Magic|Legend Lore","Study the stones without touching them","stone_hint","A thread of yellow light sinks through the floor. The smell of old earth and funeral wax follows it."]],
"event:vats":[["Detect Poison and Disease|Purify Food and Drink","Examine the vintage","wine_hint","The liquid on the ladle runs clear, but a bitter film clings to the wood inside the vat. Someone has been here ahead of you."]],
"event:heart":[["Detect Magic|Identify","Follow the pulse beyond the glass","heart_hint","With every beat a strand of red light runs away through the stone. Whatever is at the other end draws strength from this heart."]],
"event:prisoners":[["Knock","Unfasten a cage before helping the children","cage_open","One lock falls open. Your head start grants +2 defense while covering the escape. You hold a finger to your lips. The children crouch by the door, ready to run as soon as you give the word."]],
"event:mage":[["True Seeing|See Invisibility|Detect Magic","Look through the shifting image","mage_hint","The image moves a heartbeat before the man. Behind the spectacle stands a frightened survivor, mouthing the same words over and over."]]}
const ROOM_HINTS={
"9":"A faint shimmer joins the back of the bookcase to a hidden catch. The hinges are on your left.",
"21":"The air ripples in a descending spiral behind the wall. A hidden stair leads down.",
"32":"A thin square shines beneath the dirt. The trapdoor opens toward the wall.",
"K20":"Each pulse of the crystal sends a shiver of red light toward the upper floors.",
"K31":"Every third gear answers a pressure plate. Follow the narrow strip beside the wall.",
"K38":"The brightest gleam is a reflection. This room was meant to draw your eye away from the real treasury.",
"K61":"A counterweight stirs far above. The floor is the trigger.",
"Q25":"The mortar between these stones holds a glimmer of old malice. The flagstones nearest the wall are clean.",
"V1":"A thread of magic stretches across the wagon door. The slightest movement would pull it taut.",
"X30":"Several empty spaces on the shelves hold the outlines of books that vanished long ago.",
"X40":"The seal runs into the frame as deep as your arm. A key alone will never turn it.",
"X42":"Something inside the amber leans closer as your magic touches the surface."}
static func key_for(g,p):
	if g.active_module().points.has(g.campaign.location):return p[0]
	return "Featherock" if g.campaign.location=="featherock" else g.campaign.location
static func allowed(g,row):
	if g.flag(row[2]):return false
	if row.size()>4:
		for f in row[4]:
			if g.flag(f):return false
	if row.size()>5:
		for f in row[5]:
			if not g.flag(f):return false
	return true
static func users(g,n):
	if not M.ALL.has(n):return []
	return g.adventure_members().filter(func(h):return F.can(g,h,n))
static func has_route(g,key):
	if g.Trail.users(g,key):return true
	for row in ROUTES.get(key,[]):
		if allowed(g,row):
			for n in row[0].split("|"):
				if users(g,n).size():return true
	return false
static func offer(g,page,key,back,context=null):
	g.Trail.offer(g,page,key,back,context)
	var rows=ROUTES.get(key,[])
	if ROOM_HINTS.has(key):
		rows=[["Detect Magic|Find Traps|True Seeing|Identify","Examine the room for hidden workings","insight_"+key,ROOM_HINTS[key]]]
		if g.flag("insight_"+key):g.label(page,ROOM_HINTS[key],16,F.COLOR)
	for row in rows:
		if not allowed(g,row):continue
		for n in row[0].split("|"):
			if not users(g,n).is_empty():
				var b=g.adventure_choice(page,"Cast "+n+"   •   "+row[1],select.bind(g,row,n,back,context))
				b.tooltip_text=row[1]+"\n"+g.Magic.Table.tip(g,n)
				g.color_action(b,Color("#27585c"))
static func select(g,row,n,back,context):
	var page=g.Scenes.sheet(g,n+"   /   Choose a caster")
	g.label(page,row[1],18,F.COLOR)
	g.button(page,"‹ Return without casting",back)
	for h in users(g,n):
		for l in M.options(g,h,n,true):
			var cost=M.Origin.free_label(h,l) if l<=-100 else "Natural Recovery" if l==-2 else "Cantrip" if l==0 else "L%d    •    %d remaining"%[l,h[g.Kit.pool(h)][l-1]]
			g.adventure_choice(page,h.name+"   /   "+cost,resolve.bind(g,row,n,h,l,back,context,g.campaign.location)).tooltip_text=row[1]+" • "+cost
static func resolve(g,row,n,h,l,back,context,location,confirmed=false):
	if g.campaign.location!=location or not allowed(g,row) or not users(g,n).has(h) or l not in M.options(g,h,n,true):return
	var key=row[2]
	if not confirmed and g.Focus.field_ask(g,h,n,resolve.bind(g,row,n,h,l,back,context,location,true)):return
	g.Focus.field_replace(g,h,n)
	M.pay(h,n,l)
	g.Records.cast(h,l,true)
	if key.begins_with("help:"):
		g.campaign.check_help={"skill":key.trim_prefix("help:"),"location":location,"name":n,"bonus":g.rng.randi_range(1,4) if n=="Guidance" else (10 if n=="Pass without Trace" else 3)}
		g.checkpoint()
		back.call()
		return
	g.set_flag(key)
	var result=h.name+" casts "+n+".\n"+row[3]
	var next=back
	var dest=""
	match key:
		"rats_spotted":g.set_flag("rat_check")
		"silver_taken":result+="\n"+g.Carry.award(g,["Silver tableware"],h)
		"book_check":result+="\n"+g.Carry.award(g,["Recovered spellbook"],h)
		"trail":g.set_flag("tracked")
		"rope":dest="ledge"
		"quiet_valve":dest="dry"
		"ford_safe":dest="lamb"
		"quiet_woods":dest="den"
		"save_child","holy_bones","restore_name":
			g.Raven.commit(g,context,0)
			next=g.Raven.events.bind(g)
	if dest!="":
		g.campaign.location=dest
		if dest not in g.campaign.visited:g.campaign.visited.append(dest)
		next=g.show_exploration
	g.note(result)
	g.exploration_message=""
	g.checkpoint()
	var page=g.Scenes.sheet(g,n)
	g.label(page,result,19,F.COLOR)
	g.adventure_choice(page,"Continue",next)

static func aid(g,p,skill,back):
	var active=g.campaign.get("check_help",{})
	if active.get("skill","")==skill and active.get("location","")==g.campaign.location:
		g.label(p,active.name+"   •   +%d to the next %s check here."%[active.bonus,skill],16,F.COLOR)
		return
	var names=["Enhance Ability"] if skill=="Investigation" else ["Guidance","Enhance Ability"]
	if skill=="Stealth":names.append_array(["Invisibility","Pass without Trace"])
	if skill=="Survival":names.append_array(["Locate Creature","Druidcraft"])
	if skill in ["Stealth","Deception"]:names.append_array(["Minor Illusion","Enthrall"])
	if skill in ["Intimidation","Performance"]:names.append("Thaumaturgy")
	if skill in ["Sleight of Hand","Performance"]:names.append("Prestidigitation")
	if skill in ["Persuasion","Deception","Intimidation"]:names.append_array(["Detect Thoughts","Suggestion"])
	if skill=="Animal Handling":names.append("Speak with Animals")
	if skill in ["Investigation","Perception"]:names.append_array(["Detect Magic","Find Traps"])
	for n in names:
		if users(g,n).is_empty():continue
		var bonus="1d4" if n=="Guidance" else ("10" if n=="Pass without Trace" else "3")
		var row=[n,"Aid the next "+skill+" check here (+"+bonus+")","help:"+skill,""]
		g.adventure_choice(p,"Cast "+n+"   •   +"+bonus,select.bind(g,row,n,back,null)).tooltip_text=row[1]
static func consume(g,skill):
	var a=g.campaign.get("check_help",{})
	var bonus=0
	if a.get("location","")==g.campaign.location and a.get("skill","")==skill:
		g.campaign.erase("check_help")
		bonus=int(a.bonus)
		if a.name=="Guidance":return bonus
	if skill=="Investigation" and not users(g,"Guidance").is_empty():bonus+=g.rng.randi_range(1,4)
	return bonus

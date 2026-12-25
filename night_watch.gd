extends RefCounted

# A single check for a committed night, using the road/wilderness thresholds
# and nighttime table in chapter 2. Keep groups small enough for a camp fight.
const ROADS=["road","gates","crossroads","luna","raven","carriage","gatehouse"]
const WILDS=["forest","river","falls","lake","mountain"]
const ENCOUNTER="roam_watch"
const QUIET=[
	"The wind shifts before dawn. When the last sentry stirs the ashes, the coals still glow red. Nothing crossed the firelight.",
	"The wolves call to one another until the moon sets. By the change of watch their voices are far away.",
	"A branch snaps in the dark. A doe picks her way past your packs, ears turning at the sound of someone snoring."
]
const SIGNS=[
	"A pale traveler pauses at the edge of the light. Through his coat you can see the trees. He tips his hat and fades away.",
	"Something snaps shut in the undergrowth. You mark the spot for the others and keep clear of it until morning.",
	"In the firelight you notice a low mound of earth. Someone has left a spray of fresh flowers on it.",
	"A child’s wooden top spins beside the fire. It falls still just as you call out to the others.",
	"The fog lifts from a fallen traveler in a gray cloak. No tracks lead to the body, or away from it.",
	"A bundle of old clothes lies tucked in a hollow log. The name stitched into the collar has been carefully cut away.",
	"Hooves drum along a road you cannot see. A rider of bare bone passes, searching the mist with an empty gaze."
]
# creature, dice, sides, maximum and first warning
const GROUPS={
	9:["Swarm of Bats",1,8,3,"A sound like tearing canvas fills the treetops. Bats pour into the circle of firelight."],
	10:["Dire Wolf",1,6,3,"A huge wolf steps across the ashes. Its shoulders come level with the low branches."],
	11:["Wolf",3,6,6,"Amber eyes appear between the trees. The pack closes around the sleepers."],
	12:["Berserker",1,4,3,"A cry splits the night. A warrior in sodden furs crashes through the branches."],
	13:["Twig Blight",2,6,5,"A hooded figure whispers to the thorn bushes. They tear free of the earth and rush the fire."],
	14:["Needle Blight",2,4,5,"The pine needles in your blankets begin to move. Spindly figures rise among the trunks."],
	15:["Werewolf",1,6,2,"A wolf stands upright at the edge of the firelight and bares a mouthful of teeth."],
	16:["Zombie",3,6,6,"The smell reaches you first. Then the dead stumble into camp, feet tangled in the guy ropes."],
	17:["Scarecrow",1,6,3,"A ragged figure turns its straw head. Its stitched mouth twists into a grin as it springs forward."],
	18:["Strahd Zombie",1,8,3,"Rotten fingers reach under a bedroll. The dead are already inside the circle of light."],
	19:["Will-o'-Wisp",1,1,1,"A little light slips between the bedrolls. Blue sparks jump from it to a sleeping hand."],
	20:["Revenant",1,1,1,"A dead knight looks from face to face. Recognition flashes in its eyes and it lunges."]
}

static func exposed(g):
	if g.Shelter.Refuges.overworld(g):return true
	return g.campaign.module=="strahd" and (g.campaign.location in ROADS or g.campaign.location in WILDS) and not (g.campaign.location=="mountain" and g.flag("mage_0"))

static func threshold(g):
	var hearth=2 if g.adventure_members().any(func(h):return h.hp>0 and g.NewPaths.path(h)=="Circle of Dreams" and h.level>=6) else 0
	var road=g.Shelter.Refuges.map_terrain(g) in ["road","bridge"] if g.Shelter.Refuges.overworld(g) else g.campaign.location in ROADS
	return (18 if road else 15)+(g.Carry.WATCH_BONUS if g.Carry.outfitter(g) else 0)+hearth

static func watch_line(g):
	var h=g.Carry.outfitter(g)
	var chance=(21-threshold(g))*5
	if h:return "%s uses the Explorer pack’s rope to screen your fire. Night event chance %d%% → %d%%."%[h.name,chance+5*g.Carry.WATCH_BONUS,chance]
	return "Night event chance %d%%. One Explorer pack lowers this by %d percentage points."%[chance,5*g.Carry.WATCH_BONUS]

static func shelter_line(g):
	if g.world_mode():return g.current_node().get("night","The watch passes quietly. You wake to birdsong.")
	if g.campaign.module=="brew":return "The kiln ticks as it cools. A light burns in the yard until dawn. The crew keeps watch."
	if g.campaign.module=="welton":
		return "A sheepdog noses the hay, then curls up at the foot of the ladder. Nothing troubles the flock." if g.campaign.location=="farm" else "The last conversation downstairs fades. By morning the smell of hot bread has found its way upstairs."
	match g.campaign.location:
		"village":return "A church bell marks midnight. A green shimmer moves among the graves. The shutters are barred and the house is still."
		"vallaki":return "A raven taps once on the shutter. Down below, the last log in the hearth breaks in two. The town sleeps."
		"krezk":return "The guards trade places on the wall. A dog barks, then settles. Your hosts have left fresh water by the door."
		"pool":return "The sentries pass a fiddle between them. The tune changes with each watch, but the music never stops."
		"wines":return "A barrel creaks beneath the loft. The Martikovs change watch without waking anyone."
		"manor":return "The beacon shines through the broken roof. For tonight, the empty halls are at peace."
		"tower":return "The lake laps at the causeway. Your sentry sees only the reflection of the stars."
	return "The watch passes quietly. Nothing disturbs your shelter."

static func begin(g,draft,price):
	if g.DM.locked(g) or not g.overnight_safe() or not g.party_conscious():return
	g.Journeys.mark(g)
	var c=g.campaign
	var result=0
	var text=shelter_line(g)
	var frontier_enemies=[]
	if exposed(g):
		text="The watch passes between cold stars and the first pale light. You screen the coals and keep your weapons close; nothing approaches the camp." if g.campaign.module=="stormking" else QUIET[g.rng.randi_range(0,QUIET.size()-1)]
		if g.rng.randi_range(1,20)>=threshold(g):
			if g.campaign.module=="stormking":
				if g.rng.randi_range(1,3)==1:
					result=2;text="A distant lantern moves along the road. The traveler keeps their distance, then disappears over the rise. Your watch continues without a fight."
				else:
					result=9
					var world=load("res://campaigns/stormking/world.gd")
					var zone=world.zone(world.cell(world.ensure(g).pos))
					frontier_enemies=[["Wolf"],["Bandit","Bandit","Scout"],["Orc","Orc","Orc"],["Winter Wolf","Wolf","Wolf"],["Ogre","Orc","Orc"],["Veteran","Veteran"]][clampi(zone,0,5)].duplicate()
					text="Your sentry hears movement beyond the screened fire. Shapes close in on the sleeping camp. Wake the company and defend the bedrolls before anyone can recover."
			else:
				result=g.rng.randi_range(1,12)+g.rng.randi_range(1,8)
				text=SIGNS[result-2] if result<9 else GROUPS[result][4]
	var party=g.adventure_members().filter(func(h):return h.hp>0 and not h.get("dead",false))
	var sentry=party[int(c.get("camp_count",0))%party.size()].name
	var data={"place":c.location,"sentry":sentry,"text":text,"roll":result,"price":price,"draft":draft.duplicate(true),"enemies":[],"secured":false}
	if result>=9:
		if not frontier_enemies.is_empty():data.enemies=frontier_enemies
		else:
			var spec=GROUPS[result]
			var count=0
			for die in spec[1]:count+=g.rng.randi_range(1,spec[2])
			if result==13:data.enemies.append("Druid")
			for i in mini(count,spec[3]):data.enemies.append(spec[0])
		c.flags.erase(ENCOUNTER+"_clear")
		g.Journeys.capture_before_combat(g,ENCOUNTER)
		c.pending_scene=[ENCOUNTER,sentry+" raises the alarm. "+text+"\n\nYour long rest is interrupted. Defend the camp before you can recover."]
	c.camp_watch=data
	c.erase("view")
	c.erase("free_bed")
	g.resume_view={}
	g.exploration_message=""
	g.checkpoint()
	g.show_exploration()

static func install(g):
	var night=g.campaign.get("camp_watch",{})
	if night.get("enemies",[]).is_empty() or night.get("secured",false):return
	var module=g.active_module()
	# Two nighttime creatures come from the existing Open5e catalogue.
	for name_ in ["Swarm of Bats","Will-o'-Wisp"]:
		if name_ not in night.enemies or module.foes.has(name_):continue
		var file=FileAccess.open("res://creatures.txt",FileAccess.READ)
		if not file:break
		while file.get_position()<file.get_length():
			var line=file.get_line()
			if name_ not in line.left(55) or "srd-2014" not in line:continue
			var pair=JSON.parse_string(line)
			if pair and pair[0].kind==name_:
				var monster=g.skirmish.numbers(pair[0])
				g.Planner.prepare(monster,pair[1])
				module.foes[name_]=monster
				break
		file.close()
	var enemies=[]
	for enemy in night.enemies:
		enemies.append(enemy if g.MONSTERS.has(enemy) or module.foes.has(enemy) else "Wolf")
	module.encounters[ENCOUNTER]={"name":"Night watch   /   "+g.current_node().name,"monsters":enemies,"size":[18,15],"goal":"Defend the camp.","return":night.place}

static func show(g):
	var night=g.campaign.camp_watch
	g.reset_ui()
	g.adventure_header("Night watch",g.current_node().name)
	var p=g.Scenes.sheet(g,"The camp is secure" if night.secured else "Night watch",false)
	g.sound.change(24 if exposed(g) else 22)
	g.label(p,night.sentry+" on watch",19,Color("#9edacb"))
	g.SceneScroll.mount(g,p,g.current_node().name,"Your companions bind their wounds and rekindle the fire. The rest of the night passes quietly." if night.secured else night.text)
	if g.campaign.module=="strahd" and night.place=="village":
		if night.get("graves",false):
			g.label(p,"From the window you see the dead climb from the earth. A woman carrying a broken lute offers a knight her arm. One by one, the procession turns toward the castle. No dog barks as they pass.",17,Color("#dfc897"))
		else:g.adventure_choice(p,"Watch the churchyard from the window",graves.bind(g))
	p.add_child(HSeparator.new())
	g.label(p,"At dawn, surviving companions regain health and resources. Your spell preparations will take effect then.",16)
	g.adventure_choice(p,"Finish long rest",dawn.bind(g))

static func graves(g):
	if not g.campaign.has("camp_watch"):return
	g.campaign.camp_watch.graves=true
	g.checkpoint()
	show(g)

static func dawn(g):
	if not g.campaign.has("camp_watch") or g.campaign.has("pending_scene") or g.campaign.has("engaged"):return
	var night=g.campaign.camp_watch
	if night.place!=g.campaign.location or (night.enemies and not night.secured):return
	var draft={}
	for key in night.draft:
		draft[int(key) if str(key).is_valid_int() else key]=night.draft[key]
	g.campaign.erase("camp_watch")
	g.campaign.camp_count=int(g.campaign.get("camp_count",0))+1
	g.party_gold=snappedf(g.party_gold-float(night.price),0.01)
	g.campaign.erase("check_help")
	g.Camp.apply_rest(g,g.travellers(),draft,false)

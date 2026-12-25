extends RefCounted
const NAMES=["Smally Bigs","Alonzo Von Whiskar","Gronk Gronk"]
const CLASSES=[6,3,4]
const RACES=["Dwarf","Tabaxi","Half-Orc"]
const STATS=[[14,10,15,8,17,10],[8,15,13,10,12,14],[17,14,15,8,10,10]]
const BACKGROUNDS=["Acolyte","Entertainer","Soldier"]
const SKILLS=["Insight, Religion, Medicine, Persuasion","Acrobatics (Expertise), Sleight of Hand (Expertise), Deception, Persuasion, Perception, Stealth","Athletics, Intimidation, Perception, Survival"]
static func fill(g):
	if not g.guild.is_empty() or not g.party_ids.is_empty():return false
	for i in 3:
		var h=g.make_record(CLASSES[i],NAMES[i],RACES[i],STATS[i])
		h.token="Boyz|"+str(i)
		h.background=BACKGROUNDS[i]
		h.origin_feat=g.CREATOR_BG[h.background][2]
		h.tool_proficiency="Pan flute, thieves' tools" if i==1 else g.CREATOR_BG[h.background][3]
		h.skills=SKILLS[i]
		h.preferred_subclass=["Life Domain","Swashbuckler","Path of the Berserker"][i]
		h.equipment["Main hand"]=["Warhammer","Rapier","Greatsword"][i]
		h.weapon=h.equipment["Main hand"]
		if i==1:h.pack.append("Whip");h.size="Small"
		if i==2:h.pack.append("Handaxe")
		if i==0:h.picked_spells=true
		h.biography=["Smally Bigs — dwarf healer and companion of Alonzo and Gronk. Hammer, shield, and a long braided beard.","Alonzo Von Whiskar — small orange Tabaxi duelist with green eyes, a dramatic hat, rapier and whip. Swashbuckler training begins at level 3.","Gronk Gronk — Bonk Bonk's brother. A towering half-orc who carries a giant sword and remembers his brother's carved wooden token."][i]
		g.recalc_record_ac(h)
		g.Carry.fit_record(g,h)
		g.guild.append(h);g.party_ids.append(h.id)
	return true
static func summon(g,delve=false):
	# New slot; existing journeys stay in Saved Journeys.
	g.reset_play_state()
	g.journey_id=g.Journeys.allocate()
	g.journey_label="The Boyz"
	g.delve_setup=delve
	fill(g)
	g.guild_status="THE BOYZ ARE HERE! Three level-one heroes. Choose an adventure, enter Dungeon Delve, or open Training & Options for a practice battle. Smally and Gronk use editable starting builds; Alonzo's Swashbuckler path unlocks at level 3."
	g.save_guild();g.show_party()
static func delve(g):
	if not g.campaign.is_empty() or not g.Hall.ready(g):return
	g.delve_setup=true
	g.save_guild();g.show_party()

extends RefCounted
const Trials=preload("res://tarokka_trials.gd")
# Fortunes of Ravenloft, ch. 1. Key the spread by card, not just by region.
# Subrooms share the enclosing room in Ironbound. The clue identifies the object.
const COMMON={
	"Warrior":["castle","K86","In the count’s own tomb, search the earth beneath his resting place."],
	"Avenger":["manor","Q36","A knight guards a dead dragon’s hall. Search beside Vladimir’s throne."],
	"Paladin":["castle","K85","The brother left in the dark still wears a look of peace. Examine Sergei’s tomb."],
	"Soldier":["pass","T6","At the frozen pass, search the guard tower where the white knights kept watch."],
	"Mercenary":["castle","Crypt 31","Count the coins of the dead. Search the hoard of the tax collector in crypt 31."],
	"Myrmidon":["den","Z7","Look among the offerings to Mother Night at the shrine in the wolves’ den."],
	"Berserker":["castle","Crypt 38","Find the general they called Mad Dog. Search the stone bier in crypt 38."],
	"Hooded One":["temple","X5","Look through the eyes of a god. Search inside the head of the great statue."],
	"Dictator":["castle","K25","Who sits in judgment over an empty court? Search the throne in the audience hall."],
	"Torturer":["vallaki","N3","In the burgomaster’s mansion, climb to the attic and look among the silent shapes."],
	"Wizard":["tower","V7","The lake keeps a wizard’s reflection. Search the uppermost room of his tower."],
	"Transmuter":["castle","K60","Climb the north tower to its peak. Look where the stone seems alive."],
	"Diviner":["pool","","Sometimes even I miss what lies at my feet. Search the camp beside my tent."],
	"Enchanter":["berez","U5","Find a girl made of stone, kneeling in the drowned village. Search Marina’s monument."],
	"Abjurer":["manor","Q53","Climb above the dragon’s empty halls. Search the beacon at the top of the tower."],
	"Elementalist":["temple","X20","Find a castle small enough to hold in your hands. Examine the model of Ravenloft."],
	"Evoker":["castle","Crypt 37","A wizard’s staff outlived its master. Search Gralmore’s tomb in crypt 37."],
	"Illusionist":["vallaki","N5","Look behind the painted promise of a carnival. Examine the wagon at the stockyard."],
	"Necromancer":["castle","K37","A painted woman gazes into the fire. Look above the hearth in the study."],
	"Conjurer":["berez","U3","Search the old woman’s hut in the marsh. Take care where you put your feet."],
	"Rogue":["vallaki","N2","Beneath the rafters of the Blue Water Inn, search the ravens’ attic."],
	"Swashbuckler":["castle","Crypt 7","Two grotesque sentinels guard a stone chest. Search Endorovich’s crypt, number 7."],
	"Philanthropist":["krezk","S23","No lullaby has been sung here in years. Search the abbey nursery."],
	"Trader":["wines","W10","Where the wine begins its journey, search the winery’s glass workshop."],
	"Merchant":["castle","K63","Wine ages where daylight cannot reach. Search the racks in the castle cellar."],
	"Guild Member":["castle","Crypt 5","A vintner sleeps among his bottles. Search Artank’s grave in crypt 5."],
	"Beggar":["vallaki","N9","Look for the dusk elf with very little left to lose. Search Kasimir’s home at the Vistani camp."],
	"Thief":["crossroads","","Beneath the gallows the earth has been disturbed. Search the graves at the crossroads."],
	"Tax Collector":["vallaki","N9","A father keeps his wealth on wheels. Search the treasure wagon at the Vistani camp."],
	"Miser":["castle","K41","The count has more gold than living subjects. Search his vault in the castle treasury."],
	"Priest":["castle","K15","Broken glass glitters where prayers once rose. Search the ruined chapel."],
	"Monk":["krezk","S13","In the abbey’s main hall, look behind the sun."],
	"Missionary":["krezk","S9","The garden has watchmen of straw. Search a scarecrow in the abbey garden."],
	"Healer":["krezk","S4","Look beside the blessed pool. Search the shrine of the White Sun."],
	"Shepherd":["castle","K88","His parents lie together beneath the castle. Search the royal tomb."],
	"Druid":["hill","Y4","The dead have fed its roots. Search at the foot of the great black tree."],
	"Anarchist":["castle","K67","Even the furniture was once alive. Search beneath the table in the hall of bones."],
	"Charlatan":["mill","O4","Above the turning stones, look under the eaves in the windmill attic."],
	"Bishop":["temple","X40","The color of honey seals away a fortune. Search the treasury behind the amber doors."],
	"Traitor":["vallaki","N4","A friend of the count keeps her dead close. Search the master bedroom of Wachterhaus."]
}
# Upper-deck identities for the NPC paths available in this campaign.
const ALLY={
	"ismark":["Executioner","village","The brother they call the Lesser has more courage than his name suggests. Ask at the Blood of the Vine."],
	"rictavio":["Artifact","vallaki","Seek a traveling entertainer with a monkey. Ask about Rictavio at the Blue Water Inn."],
	"ez":["Mists","tower","A hunter follows her teacher’s trail. Climb the lakeside tower to find her."],
	"mage":["Broken One","mountain","Find the wizard whose own thoughts betray him, high on Mount Baratok."],
	"doru":["Broken One","village","A priest hears his son calling from the dark. Seek him at the village church."],
	"knights":["Ghost","manor","A knight still serves a fallen dragon. Find Sir Godfrey in the knights’ hall."],
	"wine":["Raven","wines","Seek the father of the flock. Speak to Davian in the winery yard."],
	"arabelle":["Tempter","lake","A young life hangs by a thread over dark water. Search the lake’s southern shore."]
}
# Laid out in the same order as appendix E. The Mists allow a DM-selected site.
const HIGH={
	"Artifact":"K15","Beast":"K25","Broken One":"K85","Darklord":"K86","Donjon":"K67",
	"Ghost":"K88","Executioner":"K6","Horseman":"K86","Innocent":"K85","Marionette":"K60",
	"Mists":"K10","Raven":"K88","Seer":"K37","Tempter":"K41"
}
const LAIRS={
	"K15":"the ruined chapel","K25":"the throne in the audience hall","K85":"Sergei’s tomb",
	"K86":"Strahd’s own tomb","K67":"the hall of bones","K88":"the tomb of the king and queen",
	"K6":"the overlook above the valley","K60":"the north tower peak","K10":"the dining hall",
	"K20":"the Heart of Sorrow","K37":"the study by the fire","K41":"the treasury"
}
# Appendix E. Symbolism is distinct from the job of a card in this spread.
const OMEN={
	"Artifact":"An object worth risking everything to guard or destroy.",
	"Beast":"Fury behind a familiar face.",
	"Broken One":"Someone left hollow by loss.",
	"Darklord":"One person’s wicked ambition shapes many lives.",
	"Donjon":"A prison built of stone or of certainty.",
	"Ghost":"Something buried in the past has returned.",
	"Executioner":"A judgment that may cost an innocent life.",
	"Horseman":"A death or ruin that ends a family’s fortunes.",
	"Innocent":"A precious life in danger, perhaps without knowing it.",
	"Marionette":"Someone moves at another’s command.",
	"Mists":"An unavoidable journey that tests the spirit.",
	"Raven":"Help or knowledge from a hidden source.",
	"Seer":"A moment when quick thinking can change the future.",
	"Tempter":"A promise that leads someone astray.",
	"Warrior":"The will to settle a matter by force.",
	"Avenger":"A wrong so great it demands an answer.",
	"Paladin":"Honor upheld even when it hurts.",
	"Soldier":"The sacrifices that make endurance possible.",
	"Mercenary":"Strength put at the service of ambition or coin.",
	"Myrmidon":"An unlikely champion turns the tide.",
	"Berserker":"Battle fury that outlives the battle.",
	"Hooded One":"A stranger and the suspicion that greets them.",
	"Dictator":"Authority maintained through fear.",
	"Torturer":"Cruelty and the suffering it leaves behind.",
	"Wizard":"A hunger for secrets and magical power.",
	"Transmuter":"A discovery with unforeseen consequences.",
	"Diviner":"The wisdom to recognize the truth.",
	"Enchanter":"Fear and doubt fed by a falsehood.",
	"Abjurer":"A careful mind can recover an overlooked clue.",
	"Elementalist":"Nature reclaiming what people built.",
	"Evoker":"Power that breaks free of its wielder.",
	"Illusionist":"A deception with more than one participant.",
	"Necromancer":"An obsession that crosses a forbidden threshold.",
	"Conjurer":"An unexpected danger from beyond the ordinary world.",
	"Rogue":"Faith in what money can buy.",
	"Swashbuckler":"A rogue as quick to give away gold as to take it.",
	"Philanthropist":"Wealth spent to ease another’s suffering.",
	"Trader":"An exchange, in daylight or in secret.",
	"Merchant":"An enticing bargain with a hidden risk.",
	"Guild Member":"Pride in a craft and a shared purpose.",
	"Beggar":"A sudden reversal of fortune.",
	"Thief":"A loss that reaches further than a purse.",
	"Tax Collector":"Integrity put to the test by corruption.",
	"Miser":"Wealth that brings its keeper no joy.",
	"Priest":"Devotion to a purpose greater than oneself.",
	"Monk":"Quiet strength that needs no audience.",
	"Missionary":"A message that can spread either faith or fear.",
	"Healer":"An affliction and the hands that might lift it.",
	"Shepherd":"A protector carrying too much alone.",
	"Druid":"The wild’s indifference to human hopes.",
	"Anarchist":"Belief tested until something gives way.",
	"Charlatan":"A conviction worn as a disguise.",
	"Bishop":"A careful plan in the service of an unbending belief.",
	"Traitor":"A bond broken from within."
}
const TAGS=["The Tome","Holy Symbol","Sunsword","The ally","The meeting"]
const ROLES=[
	"The count’s own account of the tragedy that made him a vampire. His secrets give your party an opening.",
	"A sacred emblem of the sun. Its light is a defense against vampires.",
	"A lost blade of living sunlight. Its power can turn the fight against the undead.",
	"This person could turn against Strahd. A meeting is only the beginning. Learn what they need and ask for their help.",
	"This is where the count will face you inside Castle Ravenloft. He can still appear elsewhere. After the battle, follow the trail to his coffin."
]
const EFFECTS=[
	"The Tome lowers Strahd’s Armor Class from 19 to 17.",
	"The Holy Symbol stops Strahd regaining 20 HP at the start of each turn.",
	"The Sunsword adds 3 radiant damage to party weapon hits throughout Barovia.",
	"Win their support for +1 to party weapon attack rolls while they help. An introduction alone does not secure their help.",
	"Finding the room opens the confrontation. You can face him without all three treasures, at greater risk."
]
const GOLD=Color("#f2ce87")
const TEAL=Color("#93d8c6")
const MUTED=Color("#b3c7cb")

static func deal(g):
	var common=COMMON.keys()
	common.shuffle()
	var k=ALLY.keys().pick_random()
	# Deal once. Avoid stacking objectives, and put the sword in a dungeon.
	var used=[ALLY[k][1]]
	var sword=common.filter(func(card):return COMMON[card][0] in ["castle","manor","temple","den","tower","pass","wines","krezk"] and COMMON[card][0] not in used)[0]
	used.append(COMMON[sword][0])
	var chosen=[]
	for card in common:
		if COMMON[card][0] in used:continue
		chosen.append(card)
		used.append(COMMON[card][0])
		if chosen.size()==2:break
	common=[chosen[0],chosen[1],sword]
	var high=HIGH.keys()
	high.erase(ALLY[k][0])
	var last=high.pick_random()
	g.campaign.tarokka=[common[0],common[1],common[2],ALLY[k][0],last]
	g.campaign.fate=[COMMON[common[0]][0],COMMON[common[1]][0],COMMON[common[2]][0],k,HIGH[last]]

static func revealed(g,i):
	return g.flag("reading") or g.flag("card_"+str(i))

static func count(g):
	var n=0
	for i in 5:
		if revealed(g,i):n+=1
	return n

static func name_of(g,i):
	var f=g.campaign.fate[i]
	if g.campaign.has("tarokka"):return g.campaign.tarokka[i]
	# Older saves contain regional draws. Keep their original names and objectives.
	if i<3:return g.Raven.CARDS[f]
	if i==3:return ALLY[f][0]
	return HIGH.find_key(f) if f in HIGH.values() else "Mists"

static func rank_of(card):
	if card in HIGH:return "High deck"
	var n=COMMON.keys().find(card)
	return ("Master" if n%10==0 else str(n%10))+" of "+["Swords","Stars","Coins","Glyphs"][floori(n/10.0)]

static func face(g,i,cache={}):
	if not revealed(g,i):return null
	var card=name_of(g,i)
	var n=HIGH.keys().find(card) if card in HIGH else 14+COMMON.keys().find(card)
	var page=246+floori(n/9.0)
	if not cache.has(page):cache[page]=g.Raven.page(page)
	var tex=AtlasTexture.new()
	tex.atlas=cache[page]
	# Opposite margins on the even and odd leaves.
	var x=[4.0,7.34,4.6,7.45,4.35,7.35][page-246]+(n%3)*27.18
	var y=[4.8,4.8,4.85,4.65,5.5,5.2][page-246]+floori((n%9)/3.0)*29.7
	var size=tex.atlas.get_size()*.01
	tex.region=Rect2(Vector2(x,y)*size,Vector2(25.1,27.25)*size)
	return tex

static func area(g,i):
	if i<3:return g.campaign.fate[i]
	if i==4:return "castle"
	var k=g.campaign.fate[3]
	if k=="arabelle" and g.flag("arabelle_home"):return "vallaki"
	if k=="wine" and g.flag("wine") and not g.flag("reconciled"):return "vallaki"
	return ALLY[k][1]

static func clue(g,i):
	var f=g.campaign.fate[i]
	if i<3:
		if not g.campaign.has("tarokka"):return "The trail leads to "+g.active_module().locations[f].name+"."
		return COMMON[name_of(g,i)][2]
	if i==3:return ALLY[f][2]
	return "In Castle Ravenloft, look for "+LAIRS[f]+". There he will meet you."

const MILESTONES=["relic0","relic1","relic2","relic3","final"]
static func complete(g,i):
	return g.flag(MILESTONES[i])

static func status(g,i):
	if not revealed(g,i):return "Unturned"
	if i==4 and g.flag("relic4") and not complete(g,i):return "Room found"
	if i==3:
		var k=g.campaign.fate[3]
		if not g.Friends.alive(g,k):return "Lost"
		if g.Friends.active(g)==k:return "Traveling"
		if g.flag("pledge_"+k):return "Pledged"
		if k=="arabelle" and g.flag("arabelle_home"):return "Home"
		if complete(g,i):return "Ally found"
	if i<3 and Trials.outstanding(g,i):return "Follow the ward"
	if i<3 and not complete(g,i) and Trials.won(g,i):return "Unsealed"
	if complete(g,i):return "Recovered" if i<3 else "Defeated"
	return "Follow clue"

static func benefit(g,i):
	var info=EFFECTS[i]
	if i<3:info+=" Recovering it grants a one-time story XP bonus."
	if i==3 and g.campaign.fate[3]=="arabelle":
		info="Arabelle can travel with you and inspire +1 on weapon attacks. She stays out of combat. Once home, ask her family for guidance to keep the bonus in the final battle."
	if i==3 and g.campaign.fate[3]=="ez":info+=" Securing her help grants a one-time story XP bonus."
	return info

static func can_read_at_wagon(g):
	return g.campaign.location=="tower" and g.Routes.current(g)=="V1" and g.Friends.active(g)=="ez" and g.Friends.alive(g,"ez") and g.Friends.guest(g).hp>0 and not g.flag("reading") and not g.DM.locked(g)

static func wagon(g,turn=-1):
	# Ezmerelda has access to her own silk-wrapped deck at V1. Both readers
	# progress the same saved spread. Never reroll a revealed lead.
	if not can_read_at_wagon(g):return
	var n=count(g)
	if turn>=0 and turn!=n:return
	if turn==5:
		g.set_flag("reading")
		g.campaign.tarokka_reader="Ezmerelda"
		g.Friends.sync(g)
		g.checkpoint()
		g.show_exploration()
		open(g)
		return
	if turn>=0:
		g.set_flag("card_"+str(n))
		n+=1
		g.checkpoint()
	var p=g.Scenes.sheet(g,"Ezmerelda   /   At the wagon")
	if n==0:
		g.label(p,"Ezmerelda ducks out of sight and returns with a small wooden box. She unwraps a deck from a fold of silk.",17)
		g.label(p,"“I can show you three things he fears, one person who might help, and where he’ll face you. If you sit down here, I want you listening.”",18,GOLD)
	else:
		var art=TextureRect.new()
		art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		art.custom_minimum_size=Vector2(150,205)
		art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.texture=face(g,n-1)
		p.add_child(art)
		var card=name_of(g,n-1)
		g.label(p,"%d of 5   /   %s   •   %s"%[n,card,g.Raven.RELICS[n-1]],19,GOLD)
		g.label(p,OMEN[card],16,MUTED)
		g.label(p,"“"+clue(g,n-1)+"”",17,TEAL)
		g.label(p,ROLES[n-1],16)
	var prompt=g.DM.Talk.QUESTIONS[n] if n<5 else "Record the five cards and open Prophecy"
	g.adventure_choice(p,prompt,wagon.bind(g,n))

static func next_step(g,i):
	if can_read_at_wagon(g):return "Ask Ezmerelda to read her cards at the wagon."
	if not revealed(g,i):return "Visit Madam Eva at Tser Pool beyond the Ivlis crossroads. Ask her to turn this card."
	if not g.flag("reading"):return "Finish the reading with Madam Eva at Tser Pool and record the five cards."
	if i<3 and complete(g,i):return "Its power is active. No equipment change is needed."
	if i<3 and Trials.started(g,i):return Trials.hint(g,i)
	if i==3:
		var k=g.campaign.fate[3]
		var s=status(g,i)
		if s=="Lost":return "Your ally has died. The castle remains open."
		if s=="Home":
			return "She is safe. Her family will guide you during the final battle." if g.flag("family_watch") else "Ask Luvash and Arabelle for a path into the castle at the Vistani camp outside Vallaki."
		if s=="Traveling" and k=="arabelle":return "Get Arabelle home to the Vistani camp outside Vallaki. Ask her family to guide you in the final battle."
		if s=="Traveling":return "They are at your side. If you part ways, find them again at "+g.active_module().allies[k][1]+"."
		if s=="Pledged":return "They have promised to meet you for the confrontation." + (" Bring all three treasures or the mage will stay away." if k=="mage" else "")
		if k=="arabelle" and g.flag("arabelle"):return "Bring Arabelle home to her father at the Vistani camp outside Vallaki. Ask how her family can help."
		if k=="ez" and g.flag("ez") and not g.flag("recruited_ez") and not g.flag("relic3"):
			if Trials.hunt_open(g):return "Search Kiril’s cave in the werewolf den for the stolen map."
			if not g.flag("hunter_job"):return "Ask Ezmerelda about the missing map at the top of the tower."
			return "Take the stolen map to the fourth floor of the tower. Ask Ezmerelda to join or pledge her help."
		if k=="rictavio" and g.flag(k) and not g.flag("bones") and not g.Friends.eligible(g,k):return "Recover the missing bones for St. Andral’s church. Then speak to Rictavio at the inn."
		if k=="doru" and g.flag("doru_0") and not g.flag("chain_fixed"):
			return "Return to Father Donavich to fit the chain at the church." if g.flag("chain_found") else "Help Donavich reinforce the undercroft. Bring him a consecrated chain from the abbey hospital."
		if g.Friends.eligible(g,k):return "Arrange their help in person at "+g.active_module().allies[k][1]+"."
		if g.flag(k):return {"ismark":"See Ireena to safety before asking him to leave.","rictavio":"Tell the entertainer about the cards at the Blue Water Inn.","ez":"Seek the hunter at the tower.","mage":"Help the mage with Greater Restoration.","doru":"The priest can leave only once his son has been laid to rest.","knights":"Restore the order’s beacon and speak to Sir Godfrey.","wine":"Ask Urwin at the Blue Water Inn to reconcile with his father.","arabelle":"Find her by the lake."}[k]
	if i==4:
		if complete(g,i):return "The count has fallen. Check the journal for the fate of his remains."
		if g.flag("relic4"):return "You found the foretold room. Return prepared and confront him there."
		return "Gather what help you can before going to Castle Ravenloft."
	var place=g.active_module().locations[area(g,i)].name
	if i==3:return "Seek your ally at "+place+"."
	if g.campaign.location=="berez" and area(g,i)=="berez":return "Open People & events, choose Explore areas and follow the star."
	if not g.campaign.has("tarokka"):return "Investigate the clue at "+place+" / "+Trials.home(g,i)+"."
	var room=COMMON[name_of(g,i)][1]
	if room=="":return "Open People & events at "+place+" and investigate the clue."
	if g.campaign.location==area(g,i) and room=="S4" and g.Routes.current(g)==room:return "You are here. Select Look around and investigate the clue."
	if g.campaign.location==area(g,i) and g.Routes.active(g) and g.Routes.current(g)==room:return "You are here. Use the room’s star to investigate the clue."
	return "Travel to "+place+". Follow the clue and investigate the marked spot."

static func summary(g,i):
	if not revealed(g,i):return next_step(g,i)
	return name_of(g,i)+"   •   "+clue(g,i)+"   "+next_step(g,i)

static func leads(g,region):
	var out=[]
	for i in 5:
		if not revealed(g,i) or Trials.destination(g,i)!=region:continue
		if i==3 and not complete(g,i) and status(g,i)!="Lost":out.append(TAGS[i])
		elif i!=3 and not complete(g,i):out.append(TAGS[i])
	return ", ".join(out)

static func fits(g,i,room):
	if not g.flag("reading") or i>=3 or complete(g,i) or area(g,i)!=g.campaign.location:return false
	return room==Trials.home(g,i)

static func in_room(g,room):
	var extra=Trials.marker(g,room)
	if not g.flag("reading"):return extra
	var messages=[]
	if extra!="":messages.append(extra)
	if g.campaign.location=="castle" and room==g.campaign.fate[4] and not g.flag("final"):
		messages.append("The fifth card. This is where the count will face you. Use the star when ready.")
	for i in 3:
		if fits(g,i,room):
			messages.append(Trials.hint(g,i) if Trials.started(g,i) else name_of(g,i)+"   •   A clue to "+g.Raven.RELICS[i]+" is here.")
	return "\n".join(messages)

static func search(g,i,room):
	if not fits(g,i,room) or g.DM.locked(g):return
	if g.Routes.active(g) and room!=g.Routes.current(g):return
	Trials.investigate(g,i,room)

static func offer(g,p,room):
	Trials.offer(g,p,room)
	if room=="V1" and can_read_at_wagon(g):
		g.adventure_choice(p,"Ask Ezmerelda for a Tarokka reading",wagon.bind(g))
	for i in 3:
		if not fits(g,i,room):continue
		g.label(p,"Tarokka   •   "+name_of(g,i),16,GOLD)
		g.label(p,clue(g,i),16)
		if Trials.outstanding(g,i):g.label(p,Trials.hint(g,i),16,TEAL)
		else:g.adventure_choice(p,Trials.RELEASE[i] if Trials.won(g,i) else "Investigate the clue   /   "+TAGS[i],search.bind(g,i,room))

static func open(g,selected=-1,cache={}):
	if g.DM.locked(g):return
	var p=g.Scenes.sheet(g,"Tarokka   /   Fortunes of Ravenloft")
	var n=count(g)
	if selected<0:
		selected=0
		for i in 5:
			if revealed(g,i) and not complete(g,i):
				selected=i
				break
	var active=g.flag("reading")
	var line=g.campaign.get("tarokka_reader","Madam Eva")+"’s reading   •   Three treasures, one possible ally and the place to face Strahd. Select a card for its meaning."
	if not active:
		line="Five cards shape this journey. Seek Madam Eva at Tser Pool beyond the Ivlis crossroads. Your reading stays with this adventure."
		if g.Friends.active(g)=="ez":line+=" Ezmerelda can also read her deck at the wagon by the tower."
	g.label(p,line,16)
	var deck=HBoxContainer.new()
	deck.add_theme_constant_override("separation",7)
	p.add_child(deck)
	for i in 5:
		var box=VBoxContainer.new()
		box.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		deck.add_child(box)
		var b=g.button(box,"",open.bind(g,i,cache))
		b.custom_minimum_size=Vector2(47,136)
		b.tooltip_text=g.Raven.RELICS[i]+("   /   "+name_of(g,i) if revealed(g,i) else "   /   Unturned")
		b.add_theme_font_size_override("font_size",27)
		b.add_theme_color_override("font_color",GOLD)
		var border=StyleBoxFlat.new()
		border.set_corner_radius_all(5)
		border.set_border_width_all(2)
		border.border_color=GOLD if i==selected else Color("#426664")
		border.bg_color=Color("#583849") if i==selected else Color("#182732")
		b.add_theme_stylebox_override("normal",border)
		var bright=border.duplicate()
		bright.border_color=Color("#ffda95")
		bright.bg_color=Color("#354550")
		b.add_theme_stylebox_override("hover",bright)
		if revealed(g,i):
			var art=TextureRect.new()
			art.texture=face(g,i,cache)
			art.mouse_filter=Control.MOUSE_FILTER_IGNORE
			art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			b.add_child(art)
			art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			art.offset_top=6
			art.offset_bottom=-6
		else:b.text=["I","II","III","IV","V"][i]
		g.label(box,TAGS[i],15,GOLD if i==selected else Color.WHITE).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		g.label(box,status(g,i),14,TEAL if revealed(g,i) else MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(HSeparator.new())
	var title="%d   /   %s"%[selected+1,g.Raven.RELICS[selected]]
	if revealed(g,selected):title+="   •   "+name_of(g,selected)+"   /   "+rank_of(name_of(g,selected))
	g.label(p,title,19,GOLD)
	if revealed(g,selected):g.label(p,"The omen   •   "+OMEN[name_of(g,selected)],15,MUTED)
	g.label(p,ROLES[selected],16)
	if revealed(g,selected):
		g.label(p,"“"+clue(g,selected)+"”",17,TEAL)
		g.label(p,"In Ironbound   •   "+benefit(g,selected),15,MUTED)
	g.label(p,"Next   •   "+next_step(g,selected),16,GOLD)
	if active:
		if selected==3 and g.flag(g.campaign.fate[3]) and not complete(g,3):
			g.adventure_choice(p,"Review the ally’s card",g.Friends.card.bind(g))
		if not g.campaign.has("tarokka"):
			g.label(p,"Earlier reading   •   The original regions and recovered rewards are preserved.",14,MUTED)
		if g.Routes.can_leave(g):
			g.button(p,"View travel map",g.Raven.travel.bind(g))
	elif can_read_at_wagon(g):g.button(p,"Read with Ezmerelda",wagon.bind(g))
	elif g.campaign.location=="pool":
		g.button(p,("Complete the reading" if n else "Sit with Madam Eva"),g.DM.Talk.eva.bind(g))

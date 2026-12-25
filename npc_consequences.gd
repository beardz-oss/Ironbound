extends RefCounted

# First matching outcome wins. Use the same durable flags as the journal, so
# an old save or a quest finished outside dialogue has the same consequences.
# Optional last pair is a one-time exchange, kept in conversation memories.
const LINES={
"Luvash":[
	["family_watch","Arabelle’s drawn your route on the bottom of my good pan. Don’t laugh. It’s the first time she’s sung since the lake. You’ll have our help at the castle."],
	["arabelle_home","There you are! Arabelle, fetch the good cups. Every morning I hear her feet thumping on the wagon boards and think how quiet it nearly was. Thank you, my friends.",
	"How is Arabelle sleeping?","Badly, at first. She’d wake and ask me to check the knots on the boat. Last night she stole every blanket in the wagon and slept till noon. Best cold night of my life."],
	["arabelle","That scarf… you found her? Please, let me see my little girl."],
	["find_arabelle","I’ve kept a horse saddled. If you’ve found so much as a footprint by the lake, I’ll ride with you."]],
"Arrigal":[
	["arabelle_home","My brother has been trying to thank you all day. Let me do it his way. There’s always a place by our fire for the people who brought my niece home."],
	["arabelle","My brother’s by the wagons. Tell him before you tell anyone else."]],
"ismark":[
	["sergei_0","I still take two cups down in the morning. I wish I’d had a chance to say goodbye. Thank you for letting her choose."],
	["ireena_safe","A message came. Three little scratches under the seal, just like when we were children. She’s safe. I can finally sleep.","What will you do now?","First, finish the repairs on the door. Then I can leave it open for a change."],
	["sergei_1","She chose to face him. I keep trying to find the words to stop her. Perhaps I ought to be asking how I can help."],
	["burial","You stood with us when half the village wouldn’t open their shutters. I’ll remember that. Have you found a safe place for my sister?"],
	["pallbearer","I’ve put the straps by the gate. We’ll meet you at the churchyard at dawn."],
	["offered_help","She let you inside? Good. What did she ask of me?"],
	["ismark","She’ll want to hear it from you. The house with the claw marks, at the far end of the street."]],
"E4":[
	["sergei_1","You gave me time to make up my own mind by the pool. I’ll need that same courage when we face him."],
	["ireena_safe","For once I slept with the window open. Thank you for getting me here."],
	["burial_0","When the gate rattled you stayed beside the grave. I could say goodbye to Father without looking over my shoulder. Thank you."],
	["burial","Father has his grave. I’m ready to go. Let’s find somewhere the count can’t reach."],
	["pallbearer","Ismark’s on his way. Thank you for helping us carry Father."],
	["offered_help","I’ve folded his coat for the journey. Please bring my brother from the tavern. I can’t carry him alone."]],
"doru":[
	["doru_buried","There are two little white flowers on his grave this morning. I hadn’t the strength to put him there alone. Thank you.","May we sit with you?","Please. His mother used to sing here after the last service. Sometimes I sit until I can remember the tune."],
	["doru_1","My boy is dead. I know what he became, but you must give me time before I can bear to hear how it ended."],
	["chain_fixed","I slept through the night. The new chain held. For the first time in months I can leave the church."],
	["doru_0","I hear him call out some nights. Then I hear the chain hold. Thank you for leaving me a little hope."],
	["burial","I said Kolyan’s name at morning prayers. I’m grateful you stood by his children."]],
"mary":[
	["mary_news","I made you a little parcel of bread for the road. When I had worn out every ear in this village, you went and looked for my girl.","May we give her a message?","Tell her I took the lock off her door. Tell her I’m sorry it took me this long."],
	["mary_0","Every time I hear a knock I think she’s come for her doll. Have you news of Gertruda?"],
	["mary_1","I’ve mended the doll’s little sleeve. Please tell me you’ve heard something."]],
"gertruda":[
	["gertruda_0","I keep thinking about Mother waiting at the window. I’ll watch the courtyard, like you said."],
	["gertruda_1","I’ve found a place by the servants’ stairs. If I keep quiet even the dogs go past."]],
"children":[
	["dursts_rest","Only the soft creak of the floorboards answers. The children are at rest."],
	["children_0","For a moment the two small hands clasp. Then even the footprints fade."],
	["children_1","You promised you’d take us downstairs. There’s a place for us there, with our names on it."]],
"N1":[
	["bones_1","They heard the fighting all the way here. Tonight we can open the doors without fear. Thank you for that."],
	["bones","I watched a child fall asleep in the front pew. You brought that peace back when you brought the bones home."],
	["find_bones","Have you had a chance to speak to Henrik? We haven’t much time."]],
"Milivoj":[["bones","I’ve told Father Lucian how it happened. I expected him to throw me out. He handed me a broom. Thank you for giving me another chance."]],
"bones":[
	["bones_1","I’m still pulling splinters out of the walls. You got what you came for. Please leave me in peace."],
	["bones_0","Nobody saw you leave with them. I’ve shut the shop for the day. I need to go and speak to the priest."]],
"N2":[
	["reconciled","Father came by again yesterday. No business, just a game of tables. I can’t remember the last time we did that. Sit down, friends."],
	["wine_1","Hear that? Singing. That wagon you sent put the life back in this room. Pull up a chair."],
	["wine_0","I know why you sent the wagon to Krezk. Doesn’t make an empty barrel any easier to tap. There’s still stew, if you’re hungry.","Do you blame us for sending it there?","For the first hour, yes. Then my boy asked what they’d have done up there without it. I wish I’d thought of that before he did."],
	["festival_2","The guard’s boots nearly gave him away. My cook planted a sack of onions on them. Clever work in the square."],
	["find_wine","We’re down to the heel of the last cask. Any word from the winery?"]],
"N3":[["festival_0","They’re still asking who stood up to the baron. You’d best conduct your business quickly."],["festival_1","You came out of Lady Wachter’s door. People in this house notice things like that."],["festival_2","The baron has banned fireworks. Even the children know why."]],
"N4":[["festival_1","I opened my door to you in the square. One day I shall knock on yours. I do hope you’ll be as gracious."],["festival_0","You made a public enemy of a very small man. An admirable thing, if you can afford it."],["festival_2","Firecrackers! I had a speech prepared. Yours was shorter."]],
"N7":[["arabelle_home","A little girl has ordered a doll with a red scarf. She says the bravest people in the valley will know why."]],
"S2":[["krezk_entry","Your watch is on the slate. I keep my bargains. You’re welcome inside."],["wine_0","I counted every barrel myself. You kept your word. Come in and get out of the wind."]],
"S3":[["wine_0","We raised the first cup to the people who got that wagon through. I saved another for your return."]],
"W2":[["wine_1","Vallaki it was. You should’ve seen the innkeeper’s face when I came round the bend."],["wine_0","The guards at Krezk carried the last barrel in themselves. Good call."]],
"wine":[["reconciled","My boy poured me a glass and asked how the vines were doing. I came all that way to hear him call me Father. Thank you."],["wine_1","My son got the wagon. I hope he knows I still think about him."],["wine_0","The gates of Krezk opened for our barrels. I wish I’d had enough to send my son some too."],["vats_1","I smelled the smoke from the road. Those were good casks once. Better to lose them than the people who’d have drunk from them."]],
"ez":[
	["hunter_trail_clear","Let me see that oilskin. Even the little pinholes match. Tonight those families can sleep. You came through for me.","What will you do with the map?","I’ll memorize every mark. Then burn it. The only copy will be in my head."],
	["hunter_job","Any sign of the oilskin in Kiril’s cave? Every hour the pack has that map costs us another hiding place."],
	["ez","There’s a second map. The pack took it, and it names people who risked their lives for me. Ask me about it before you leave."]],
"rictavio":[["told_cards","Keep your voice down. I’ve been thinking about the reading since you told me. We may yet have a chance."],["rictavio_0","I’ve taken your reading seriously. Until we move, I’d appreciate it if you’d keep calling me Rictavio."],["rictavio_1","The bird found its way. You have a talent for discretion."]],
"orphans":[["orphans_0","The little cage hangs open. A crude drawing on the wall shows two children running hand in hand."],["orphans_1","The children are gone. A sweet voice from the stairs calls after you. “A bargain is a bargain. Sleep well.”"]],
"mage":[["mind_restored","I remember their faces again. Even the ones I failed. You’ve given me my own mind back, and I intend to use it."],["mage_1","Quite a blow. Was that you? There were so many of you."],["mage_0","The uprising. Yes. Stay where I can see you. When I look away the faces change."]],
"knights":[["beacon","The light on the hill is ours again. For the first time in centuries we can see the road home."],["skull","You’ve brought our lord back to us. Now let his light shine from the tower."],["knights_1","We heard the clash of steel. Vladimir would sooner fight forever than forgive. You know that now."],["knights_0","I have held my watch as promised. Have you found what they took from our lord?"]],
"abbot":[["abbot_1","She told me no again this morning. I find I am still learning what you taught her."],["abbot_0","The workshop is silent. A half-finished bridal veil lies on the floor."]],
"sergei":[["sergei_0","Two reflections pass across the water. No one stands on the bank."],["sergei_1","I meant what I said at the pool. This life is mine. Thank you for standing beside me."]],
"lich":[["lich_0","Exethanter. A fine name, isn’t it? Each morning I write it down. I owe you that much."],["lich_1","Only fragments remain. No voice answers from the stacks."]],
"prisoners":[["prisoners_0","You stood beside me against Kiril. The pack remembers who was willing to bleed with us."],["prisoners_1","I watched the last child get clear of the cages. You took a risk for them. I won’t forget."]],
"Z2":[["prisoners_0","Zuleika has spoken for you. Go through."],["prisoners_1","We found those open cages. Best keep your distance."]],
"U6":[["huts","For the first time in years I crossed the reeds without looking over my shoulder. You’ve done us a kindness."]],
"X15":[["gift_0","Something’s changed in you since you went down there. Please, stay on your side of the fire."],["gift_1","I heard the stone close. I know what it cost you to walk away."]],
"supper":[["heart","I felt the very instant the crystal broke. Did you imagine I would fail to recognize the hands that struck it?"],["supper","You have already tasted my hospitality. Now I wonder what you will offer in return."]],
"rahadin":[["rahadin","The key is gone. A dark line across the carpet marks where the chamberlain fell."]],
"eva":[["relic2","You have brought a little dawn into my tent. Mind where you point it."],["reading","The cards are as you left them. You must decide what to do with them."]],
"bildrath":[["pool_route","Did the ledger get you where you needed to go? Good. Let’s talk prices."]],
"Glowkindle":[["public","The whole street knows now. I suppose you had your reasons. Don’t expect me to like it."],["fund","I’ve put the money aside, just as we agreed."],["rescued","You got my people out of there. That’s worth more than all the beer in the cellar."],["audit","I’ve kept the books open, as you asked. I’d prefer to keep this between us."],["candor","You gave me a fair hearing. I owe you the same."]],
"Foreman":[["rescued","I never thought I’d miss the smell of the mash. Glad you came looking."]],
"featherock":[["privacy","You kept my story between us. I can breathe a little easier knowing that."],["witness","I’ll tell them what I saw. Just stay where I can see you when I do."]],
"corel":[["pledge","I’m holding you to that promise. The flock’s no good to us if it’s dead."],["bait_plan","I’m trusting you with my livelihood. Please remember that."]],
"parley":[["treaty","The pack will keep its word. See that your village keeps theirs."],["spared","You could have killed us. You chose to listen instead. I remember."],["relocation","We will move. Do not mistake our leaving for permission to follow."],["passage","You promised our young a safe path. I will walk at the back and count every one."],["ridge","I marked our boundary on the ridge. You will find my tracks on our side of it."]],
"Willen":[["treaty","First quiet night we’ve had in weeks. There’s a place for you here."]],
"Tillus Merrion":[["treaty","I’ve signed my name. I’ll stand by what we agreed."]]
}

static func reaction(g,s):
	var k=s.key
	if s.kind=="folk":k={"N9":"Arrigal","N1":"Milivoj"}.get(k,k)
	elif s.kind=="room" and k=="N9":k="Luvash"
	elif k=="burial" and g.flag("burial"):k="E4"
	elif s.kind=="point":k={"foreman":"Foreman","testimony":"featherock","after_flame":"parley","circle":"parley","rumors":"Willen","Innkeeper":"Willen","settlement":"Tillus Merrion","vote":"Tillus Merrion"}.get(k,k)
	if g.campaign.module=="strahd":
		if k in ["Luvash","Arrigal"] and not g.Friends.alive(g,"arabelle"):return ["lost","We laid her scarf beside the lake. Please give us a moment alone."]
		if k=="ismark" and not g.Friends.alive(g,"ireena"):return ["lost","I trusted you to bring my sister back. Today I can’t bear to see you."]
		if k=="E4" and g.flag("sergei_0"):return ["gone","There is no answer. A single pressed flower rests on the sill."]
		if k=="ez" and g.flag("relic3") and g.Friends.fated(g,"ez") and not g.flag("recruited_ez") and not g.flag("hunter_job"):
			return ["legacy","Our agreement stands. Do you want me beside you on the road, or shall we meet at the castle?"]
	var result=[]
	for row in LINES.get(k,[]):
		if g.flag(row[0]):
			result=row.duplicate()
			break
	if g.campaign.module=="strahd" and g.active_module().allies.has(k):
		var closing=""
		if g.flag("pledge_"+k):closing="I gave you my word. When you face the count, I’ll be there."
		elif g.campaign.get("released_"+k,false):closing="I wondered when I’d see you again. Have you come to ask me back?"
		elif g.Friends.active(g)==k:closing="We’ve walked this far together. What’s on your mind?"
		if closing!="":
			if result.is_empty() or k=="ez":return ["companion",closing]
			result[1]+=" "+closing
	return result

static func scene(g,k):
	if k=="N9":
		if not g.Friends.alive(g,"arabelle"):return "A red scarf hangs from the wagon. The camp is very still."
		if g.flag("arabelle_home"):return "Arabelle sits on the wagon steps, teaching her father a string game. Luvash tangles his thumbs on purpose just to hear her laugh."
		if g.flag("arabelle"):return "Luvash drops the reins. He looks from you to the path behind you, hardly daring to breathe."
	if k=="N1" and g.flag("bones"):return "The evening service has begun. Light spills through the open church doors onto the street."
	if k=="N2" and g.flag("wine_1"):return "Cups clatter down in time with a drinking song. Urwin raises his ladle in greeting."
	if k=="E3" and g.flag("mary_news"):return "Mary sits by the open door, sewing a neat new hem into a travelling dress."
	if k=="E4" and g.flag("burial"):return "The table where the coffin lay has been scrubbed clean. The house smells of beeswax."
	if k=="V7" and g.flag("hunter_trail_clear"):return "A candle burns low on the map table. A torn piece of oilskin lies beside it."
	return ""

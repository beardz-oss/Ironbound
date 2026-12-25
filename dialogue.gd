extends RefCounted

const GOLD=Color("#f3d398")
const JADE=Color("#9edacb")
const PEOPLE={
"ismark":"Ismark","doru":"Father Donavich","burial":"Ireena","mary":"Mary","children":"Rose & Thorn","supper":"The count","gertruda":"Gertruda","rahadin":"Rahadin","final":"Strahd","orphans":"The mill","bones":"Henrik","rictavio":"Rictavio","mage":"The mad mage","knights":"The knights","abbot":"The Abbot","sergei":"Ireena","ez":"Ezmerelda","wine":"Davian","lich":"The librarian","prisoners":"Zuleika"}
const REPLIES={
"ismark":["“Tell her you came of your own accord. She’s had enough men deciding things for her.”","“If I say his name, half this room will leave. Let me show you where to find my sister.”"],
"doru":["“If you find a cure, knock twice. I’ll know it’s you.”",""],
"mary":["“Mind the stitching under her arm. My daughter did that bit herself.”","“Then I’ll keep her here by the window. There should be something familiar when she comes home.”"],
"festival":["","“You saw who gave him shelter,” Lady Wachter says. “When someone asks tomorrow, I hope you’ll remember.”","A boy slips past with an empty basket. “He’s in the kitchen. I told them to hide his uniform.”"],
"children":["","“Look for our names,” Rose whispers. “We each have a little door.”"],
"wine":["",""]}
const QUESTIONS=["“What could tell us how he thinks?”","“How do we hold back the dead?”","“Is there anything he fears?”","“Who will stand with us?”","“Where will we find him?”"]
const ANSWERS=["“His own words. He kept a book, and he would dearly like it back.”","“A holy symbol. Look for the raven with its wings outstretched.”","“Daylight. I see a hilt in your hand, and where the blade should be, the sun.”","“You cannot order this person to follow you. Find them. Give them a reason to come.”","“When you’re ready to face him, look here. He knows the way as well as you do.”"]

static func exchange(g,p,who,words,portrait=""):
	var box=g.book_frame(p,Color("#1c2b33"))
	box.get_parent().size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	g.label(box,who,15,JADE)
	g.DM.speak(g,box,portrait,words)

static func ask(g,p,lines):
	if lines.size()<3:return
	# Only one turn is on the page. Keep the other questions and actions live.
	var turn=p.get_node_or_null("CurrentTurn")
	if not turn:
		turn=VBoxContainer.new()
		turn.name="CurrentTurn"
		p.add_child(turn)
	var b=g.adventure_choice(p,lines[1],func():pass)
	b.pressed.connect(func():
		if not p.is_inside_tree():return
		for child in p.get_children():
			if child==turn:break
			if g.has_node("Interaction") and g.get_node("Interaction").is_ancestor_of(p) and not child is BaseButton:child.hide()
		for child in turn.get_children():
			turn.remove_child(child)
			child.queue_free()
		g.label(turn,"You   •   "+lines[1],16,GOLD)
		g.label(turn,lines[2],18,JADE)
		b.hide()
		if p.get_parent() is ScrollContainer:p.get_parent().scroll_vertical=0)

static func fortune(g,i):
	return g.Raven.Cards.summary(g,i)

static func eva(g):
	if g.campaign.location=="pool" and not g.flag("reading"):
		preload("res://conversation.gd").start(g,{"kind":"special","key":"eva"})
	else:review(g)

static func review(g):
	g.Raven.Cards.open(g)

# Pre-conversation saves enter the same scene as new games.
static func festival(g,e,_stage=0):
	preload("res://conversation.gd").start(g,{"kind":"event","key":e.key})

static func outcome(g):
	var data=g.campaign.get("last_exchange",{})
	if data.is_empty():return
	var p=g.Scenes.sheet(g,data.title,false)
	g.label(p,"You   •   "+data.choice,16,GOLD)
	if data.result!="":g.label(p,data.result,18)
	if data.reply!="":exchange(g,p,data.speaker,data.reply)
	g.adventure_choice(p,"Continue",finish.bind(g,data.key))

static func finish(g,key):
	if g.campaign.get("last_exchange",{}).get("key","")!=key:return
	var dest=g.campaign.last_exchange.get("dest","")
	var point=g.campaign.last_exchange.get("point","")
	g.campaign.erase("last_exchange")
	g.exploration_message=""
	if dest!="":
		g.go_room(dest)
		return
	g.checkpoint()
	if point!="" and g.campaign.location==point:
		g.Scenes.interact(g,g.Scenes.Story.point_for(g,point),true)
	else:g.show_exploration()

# Replies for conversations which end by moving the party to another scene.
const SENDOFF={
"contract":["Tillus Merrion","“Eight hundred, when the flocks are safe. You have my signature. Corel knows where the last attack took place.”"],
"key":["Night foreman","“Feel for the lock under the lip of the chute. And if you hear Nell, tell her I’m still here.”"],
"bell":["The bell ringer","“She comes when she hears this.” The girl holds the bell out by its frayed ribbon. “Bring Clover home, please.”"],
"lamb":["The shepherd","“That’s her!” He checks Clover’s legs, then looks back at you. “Wait. You’re saying the wolves actually helped?”"],
"guided":["Corel","“Keep to my footprints. Where the ground goes soft, you’ll see what I meant about them walking in single file.”"],
"bait_plan":["Corel","“I’ll bring the flock around. You get between them and the woods. And stay there.”"],
"treaty":["Bolt","“Then we’ll put our marks beside yours.” He turns to the pack. “Who will witness it?”"],
"relocation":["Bolt","“The pups can’t manage a forced march. We leave at their pace, or we stay.”"],
"spared":["The guardian","“Come, little ones. Don’t look back.” She waits until the last pup is past you before lowering her head."],
"bloodless":["Bolt","“Take the stone with you. Tell the council the marks on this side are ours. Theirs go here, beside them.”"],
"passage":["Bolt","“Then walk with us as far as the ridge. I want the shepherds to see us leave together.”"],
"testimony":["Willen","“Leave the door open a crack, would you? I’d like to hear the people downstairs.”"]}
static func departure(g,c):
	var key=c.get("set","")
	if not SENDOFF.has(key) or not c.get("to","") or c.has("check") or c.has("encounter"):return false
	if g.campaign.has("last_exchange") or not g.choice_available(c) or not g.party_conscious():return true
	var line=SENDOFF[key]
	g.set_flag(key)
	g.note(line[0]+"   •   "+line[1])
	g.campaign.last_exchange={"title":g.current_node().name,"speaker":line[0],"key":key,"choice":str(c.text).split(" • ")[0],"result":"","reply":line[1],"dest":c.to}
	g.exploration_message=""
	g.checkpoint()
	outcome(g)
	return true

extends RefCounted
const LINES = {
	"road":"The cart has gone over on its side. The wheels are still spinning.",
	"cellar":"A hoop clinks against stone. Another answers from the far wall.",
	"mosaic":"Four rows of worn stone. Beneath your boot, a spring slowly unwinds.",
	"well":"The bucket comes up bone dry. Something on the rope is moving.",
	"lab":"Each time the copper pipes knock, the web above your heads quivers.",
	"store":"Between the teeth marks on the lower shelves you spot a paper seal.",
	"west_road":"One shepherd drops his crook to lift a lamb. His dogs have already turned back.",
	"farm":"There is wool on the fence but no blood. Something lifted the sheep over it.",
	"woods":"One print cuts across all the others. The pack posted a lookout.",
	"den":"A glint between the roots. Behind it, a thin copper wire runs uphill.",
	"settlement":"The clerk sets out five stones. Three must cross the table before the bell."
}
const TALKS = {
	"brewery":["Glowkindle","If the guild hears about this, I lose the brewery. What do you plan to put in your report?",
		["Let me see the books. We can fix this together.","He passes you a key. “Look for a copper valve under the tower.”","candor"],
		["Every missing shift gets recorded.","He folds his arms. “Then I suppose you’ll want the signed receipt too.”","audit"]],
	"featherock":["Willen","They spoke. If you write that down, the whole village will laugh at me again.",
		["Tell me what you heard. Your name stays out of it.","“One said to leave the smallest lamb. I remember because the other one obeyed.”","privacy"],
		["Will you speak before the council?","“Only if you stand beside me.” He holds out a shaking hand.","witness"]],
	"corel":["Corel","I can replace a dozen sheep. I can’t replace a shepherd. Give me your word.",
		["We’ll leave the flock out of this.","“Good. Take the high trail. You can see the whole valley.”","pledge"],
		["We may need the flock as bait.","“Then mend that broken fence before you leave.”","bait_plan"]],
	"parley":["Bolt","You call the valley yours because you put stones around it. What would you give us in writing?",
		["A hunting boundary beyond the ridge.","Bolt draws a line in the earth. “Then remember where my paw stopped.”","ridge"],
		["Safe passage for your young.","“I will hold you to that.” A pair of small eyes withdraws into the dark.","passage"]]
}

const PROMPT={"brewery":"Ask about the guild report","featherock":"Pull up a chair and hear him out","corel":"Discuss the safety of the flock","parley":"Kneel beside the map and discuss terms"}
static func render(g,card,point):
	var key=g.campaign.location
	if not TALKS.has(key) or not g.party_conscious():return false
	var t=TALKS[key]
	for a in t.slice(2):
		if g.flag(a[2]):return false
	g.adventure_choice(card,PROMPT[key],question.bind(g,key,point))
	# The reporting question is optional. Personal assurances precede negotiations.
	return key!="brewery"

static func question(g,key,point):
	if key!=g.campaign.location:return
	var t=TALKS[key]
	for a in t.slice(2):
		if g.flag(a[2]):return
	var page=g.Scenes.sheet(g,t[0])
	g.remember_view("talk",key)
	g.DM.Talk.exchange(g,page,t[0],"“"+t[1]+"”")
	g.label(page,"Choose your reply  •  This decision stands",14,g.DM.GOLD)
	for a in t.slice(2):
		g.adventure_choice(page,a[0],answer.bind(g,key,a))
	g.adventure_choice(page,"Give it a moment",g.Scenes.interact.bind(g,point))

static func answer(g,key,a):
	if key!=g.campaign.location or not TALKS.has(key):return
	var t=TALKS[key]
	if a not in t.slice(2):return
	for other in t.slice(2):
		if g.flag(other[2]):return
	g.set_flag(a[2])
	g.note(t[0]+" • "+a[0]+"  "+a[1])
	g.campaign.last_exchange={"title":t[0],"key":a[2],"choice":a[0],"result":"","speaker":t[0],"reply":a[1],"point":key}
	g.exploration_message=""
	g.checkpoint()
	g.DM.Talk.outcome(g)

static func point_for(g,key):
	if key=="brewery":return g.active_module().points.brewery[0]
	var loc=g.current_node()
	return [loc.name,"npc",50,48,range(loc.choices.size())]

static func roll(g,who:String,skill:String,die:int,bonus:int,dc:int):
	var passed=die+bonus>=dc
	await preload("res://adventure_roll.gd").wait_result(g,{"hero":who,"skill":skill,"die":die,"bonus":bonus,"dc":dc,"passed":passed,"message":"The check succeeds. Continue to see what changes." if passed else "The check fails. Continue to see the consequences."})

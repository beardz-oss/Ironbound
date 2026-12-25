extends RefCounted
const Story=preload("res://story_threads.gd")
const R=preload("res://dialogue_resource.gd")
# Original dialogue expansions. Source facts and quest consequences remain in module data.
# Name, first greeting, repeat greeting, confidant line, personality.
const ROOM_NAMES={"E2":"Arik","E4":"Ireena","N1":"Father Lucian","N2":"Urwin Martikov","N3":"The baron's servant","N4":"Lady Wachter","N5":"The stockyard merchant","N7":"Blinsky","N9":"Luvash","S3":"The farmer","W2":"The wagon driver"}
const ROOM_OPENINGS={
"E2":["Wine?","Another glass?","One copper. The people at the door know more than I do."],
"E4":["Ismark says you came to help. I should like to hear that from you. What brings you to my door?","Thank you for coming back. What have you decided?","Nobody would come to help carry Father. I think they were afraid the count would remember their faces."],
"N1":["Welcome. Take a blanket if you need one. People sleep here when they fear their own houses.","Come in out of the cold. What can I do for you?","Without the bones, I cannot promise the sanctuary people believe they have here."],
"N2":["Sit down. Bread comes with the soup. What brings you to Vallaki?","Back on the road soon? Eat first.","My father and I have our differences, but a missed delivery means something is wrong at the winery."],
"N3":["Are you here to help with the festival? Please tell me you're here to help.","What is it now? I still have six signs to finish.","Being seen smiling is safer than being heard complaining."],
"N4":["Tea? You needn't repeat what the Baron says about me. I have heard it all.","Have the festivities improved your opinion of our burgomaster?","Fear holds a town together until someone offers it a better bargain."],
"N5":["Watch where you stand. That wagon in the corner makes the horses nervous.","Buying something, or looking at the wagon again?","Ask the man in the hat why an empty wagon needs meat."],
"N7":["Welcome to Blinsky's! Something cheerful, perhaps? My little friends are all waiting for homes.","You have returned! Piccolo, greet our guests.","The big man with the dreadful arm keeps ordering the same red-haired doll. I have never met the girl."],
"N9":["Have you seen a girl near the lake? Arabelle. Tell me you've seen her.","Have you brought her back?","Tell her I am not angry. Tell her whatever will bring her home."],
"S3":["If you can split wood, I can find you a seat beside the stove.","Come to warm your hands?","We grow what we can and share what we must. There isn't much room for pride when winter comes."],
"W2":["Steady, now. The horses have heard enough shouting. What do you need?","Is the way clear yet?","I can drive a wagon. I cannot fill it while those things have the winery."]
}

static func cond(op,args=[]):return {"op":op,"args":args}
static func action(op,args=[]):return {"op":op,"args":args}
static func response(id,text,next="hub",conditions=[],actions=[]):
	return {"response_id":id,"text":text,"conditions":conditions,"actions":actions,"next_state":next}
static func node(id,text,replies,entry=[]):
	return {"state_id":id,"entry_conditions":entry,"npc_text":text,"voice_bark_audio":"","responses":replies}

static func build(g,source):
	if source.kind=="world":return g.Modules.dialogue(g.active_module(),source.key)
	var r=R.new()
	var key=source.key
	if key=="festival":return festival(g)
	var kind=source.kind
	var lines=[]
	var name_=key
	var combat=""
	var e={}
	if kind=="event":
		e=event_record(g,key)
		if e.is_empty():return null
		lines=g.DM.V.SCENES[key]
		name_=g.DM.Talk.PEOPLE.get(key,e.title)
		for a in e.acts:
			if a[2]!="":combat=a[2]
	elif kind=="folk":
		var folk=g.DM.FOLK[key]
		name_=folk[0]
		lines=[folk[1],folk[2],folk[3]]
	elif kind=="room":
		lines=g.DM.ROOMS[key]
		name_=ROOM_NAMES[key]
	elif kind=="point":
		var p=source.point
		lines=g.DM.V.LOCAL.get(p[0] if g.active_module().points.has(g.campaign.location) else g.campaign.location,[])
		name_=p[0]
	var profile=g.active_module().profiles.get(key,[name_,lines[0] if lines.size() else "You have my attention. What did you want to ask?","You're back. What else did you want to know?",lines[2] if lines.size()>2 else "Ask your question. I'll tell you what I can.",""])
	profile=profile.duplicate()
	if kind=="folk":profile=[name_,lines[0],"You're back. What would you like to know?",lines[2],""]
	if kind=="room":profile=[name_,ROOM_OPENINGS[key][0],ROOM_OPENINGS[key][1],ROOM_OPENINGS[key][2],""]
	r.npc_id=g.campaign.module+":"+{"sergei":"burial","corel":"Corel","foreman":"Foreman","after_flame":"parley","circle":"parley","testimony":"featherock","rumors":"Willen","Innkeeper":"Willen","settlement":"Tillus Merrion","vote":"Tillus Merrion","supper":"final"}.get(key,key)
	if kind=="room":
		r.npc_id=g.campaign.module+":"+{"E2":"Arik","E4":"burial","N1":"Lucian","N2":"N2","N7":"N7","N9":"Luvash"}.get(key,key)
	r.display_name=profile[0]
	r.portrait=key if kind!="room" else {"E4":"burial","N7":"N7"}.get(key,"")
	r.combat_encounter=combat if key in ["rahadin","final","supper","mage","abbot","lich"] else ""
	r.charm_immune=key in ["children","knights","lich","final","supper","abbot"]
	r.humanoid=key not in ["parley","circle","after_flame","after_pack","approach","alarm","prisoners","children","knights","lich","final","supper","abbot"]
	r.wisdom_save=3 if key in ["rictavio","ez","doru","eva"] else 0
	var replies=[]
	g.Trail.talk(g.active_module(),r,key,replies)
	if Story.INTRO.has(key):
		var intro=Story.INTRO[key]
		branch(r,replies,"intro",intro[0],intro[1])
	if key=="ismark":
		if g.flag("offered_help") and not g.flag("pallbearer"):profile[2]="How is my sister? Did she ask for me?"
		branch(r,replies,"pallbearer","Ireena asked us to carry the coffin. Will you take the other end?","Let me put down this glass. We’ll take the back lane, past the church. Meet us in the cemetery at dawn.","pallbearer")
		if g.flag("pallbearer"):profile[2]="We have done what we could for Father. Now we must look to the living." if g.flag("burial") else "Meet us by the churchyard at dawn."
	if key=="mary":
		profile[1]+=" She made this little doll. It’s the only thing she left on the bed."
		if g.flag("gertruda"):branch(r,replies,"news","We found Gertruda. May we come in?","Oh, please. Come near the fire. I want to hear every word.","mary_news")
	if kind=="room":
		if key=="E4" and g.flag("offered_help"):profile[2]="My brother will know the way to the church." if not g.flag("burial") else "Thank you for standing beside us."
		if key=="N1":branch(r,replies,"promise_job","We'll ask the coffin maker about the missing bones.","Speak quietly when you reach the shop. Henrik startles easily.","find_bones")
		if key=="N2":branch(r,replies,"promise_job","We'll check on the winery for you.","Take the western road to the Raven River crossroads. Follow the wagon ruts from there.","find_wine")
		if key=="N9":branch(r,replies,"promise_job","We'll search the lakeshore for Arabelle.","Start on the south bank. She likes to watch the fishing boats.","find_arabelle")
		if key in ["N1","N2"]:
			branch(r,replies,"shelter","Ireena is looking for sanctuary. Could she stay here?","Ireena takes the key herself. “I’ll stay. Tell Ismark I’m safe.” He waits in the common room at the Blue Water Inn." if key=="N2" else "“The bones are back where they belong. She has my protection.” Ireena nods. Ismark waits at the Blue Water Inn.","ireena_safe")
	if kind=="folk" and key=="S2":
		branch(r,replies,"entry","We sent that wagon to Vallaki. We can unload your next delivery and work a watch instead.","Dmitri eyes your packs. “You’ll stand the night watch beside my guards. A service for a service. Open the gate!”","krezk_entry")
		branch(r,replies,"wine_job","We'll ask the winery to send a wagon.","Look for Davian at the Wizard of Wines. Tell him the last barrel’s empty.","wine_job")
	if key=="burial" and g.flag("burial"):profile[2]="Thank you for coming with us. Where do we go from here?"
	if key=="burial" and not g.flag("burial"):
		profile[1]="Thank you for coming. Ismark has the other end. Father Donavich is waiting by the grave. Will you stand with us?"
		profile[2]=profile[1]
	if key=="doru":
		replies.append(response("hatch","Return to the trapdoor","EXIT",[],[action("hatch")]))
		if g.flag("burial"):profile[2]="May your friend’s father rest in the morning light."
	if key=="doru" and g.flag("doru_1"):
		profile[2]="I lit a candle for my son. Sit here with me for a moment."
		branch(r,replies,"grave","May we help you lay Doru to rest?","Yes. I have a little plot beside his mother. Hold the lantern for me.","doru_buried")
	var topics=preload("res://npc_topics.gd").TOPICS.get(key,[])
	for i in topics.size():
		var t=topics[i]
		if key not in ["final","burial","Foreman"]:replies.append(response("topic_"+str(i),t[0],"topic_"+str(i)))
		replies.append(response("follow_"+str(i),t[2],"follow_"+str(i)))
		r.states.append(node("topic_"+str(i),t[1],[response("follow_"+str(i),t[2],"follow_"+str(i)),response("back","I wanted to ask something else.")]))
		r.states.append(node("follow_"+str(i),t[3],[response("back","There is something else.")]))
	if key=="foreman":lines=[lines[0],"Why lock the service passage?",lines[2]]
	if key=="Tillus Merrion":lines=[lines[0],lines[1],"“Eight hundred gold. Bring me proof that the flocks can graze safely again.” Father Merriksonn clears his throat. “Peace would do.”"]
	if key=="Glowkindle":profile[1]+=" The guild rate is twenty-five gold apiece if you clear the cellar."
	if key=="orphans":lines=[lines[0],"Who has the key to your cage?","“The woman downstairs. She wants dreams in return for us.” Myrtle shows you a nail Freek has worked loose in the crate."]
	if key=="rahadin":lines=[lines[0],"What is that key at your belt?",lines[2]+" He folds his fingers around a small iron key."]
	if key=="lich":lines=[lines[0],"May we read the dedication?",lines[2]+" “My phylactery,” he says, almost to himself."]
	if key=="prisoners":lines=[lines[0],"What do you want from us?",lines[2]]
	if key=="rictavio" and not g.Friends.fated(g,key):lines=[lines[0],"Who sends the signal?","The birds. They can tell me more about a stranger than an hour of conversation."]
	if kind=="room" and key=="N9":lines=[lines[0],"Where did you last see her?",lines[2]]
	if lines.size()>2 and lines[1]!="":
		replies.append(response("source_question",lines[1],"source_answer"))
		r.states.append(node("source_answer",lines[2],[response("continue","I have another question.")]))
	if kind=="folk":
		var f=g.DM.FOLK[key]
		replies.append(response("second_question",f[4],"second_answer"))
		r.states.append(node("second_answer",f[5],[response("continue","Thank you. There is something else.")]))
	# A single eligible hero must satisfy all checks for a reply.
	var insight=Story.WISDOM.get(key,["",profile[3]]) if kind!="folk" else ["",profile[3]]
	if insight[0]!="":replies.append(response("insight","[Wisdom] "+insight[0],"insight",[cond("speaker_stat_gte",["WIS",14])]))
	r.states.append(node("insight",insight[1],[response("continue","I understand. Let's talk about what we can do.")]))
	if kind not in ["room","folk"] and key not in ["lich","rictavio","eva","Glowkindle"]:replies.append(response("friendly","Is there anything you would rather say in private?","help",[cond("reaction_tier",["friendly"])]))
	r.states.append(node("help",profile[3],[response("continue","Thank you for trusting me.")]))
	if key=="featherock":
		replies.append(response("kinship","[Halfling] Take your time. You have a neighbour listening.","kinship",[cond("speaker_race",["Halfling"])]))
		r.states.append(node("kinship","Thank you. Would you pull the chair closer? Everybody has been standing over me.",[response("continue","Tell me when you're ready.")]))
	if key=="gertruda":
		replies.append(response("doll","Your mother sent something for you.","doll",[cond("any",[cond("has_item",["Gertruda's doll",1]),cond("has_flag",["mary_0",true])])]))
		r.states.append(node("doll","She kept it? I thought she would be too angry. Please tell her I didn't mean to hurt her.",[response("continue","She wants you home.")]))
	if key in ["doru","abbot","knights"]:
		replies.append(response("faith","[Cleric] What remains when prayer brings no answer?","faith",[cond("speaker_class",["Cleric"])]))
		r.states.append(node("faith","Then you attend to the person beside you. I have needed reminding of that.",[response("continue","We can begin there.")]))
	if key in ["lich","rictavio","eva","Glowkindle"]:
		replies.append(response("reason","[Intelligence] Let us separate what we know from what we suspect.","reason",[cond("speaker_stat_gte",["INT",14])]))
		r.states.append(node("reason",profile[3],[response("continue","That gives us something concrete to work with.")]))
	if kind=="event":
		for i in e.acts.size():
			var text=reply_text(key,i,e.acts[i][0])
			if key=="ismark" and i==1:
				branch(r,replies,"decision_1",text,g.DM.V.SCENES[key][4])
				continue
			replies.append(response("decision_"+str(i),text,"result_"+str(i),[cond("event_ready",[e])],[action("event",[key,i])]))
			var outcome=g.DM.Talk.REPLIES.get(key,[])
			var answer=outcome[i] if i<outcome.size() and outcome[i]!="" else e.acts[i][1]
			if key=="ez":answer+="\n\n“Before you go, ask me about the oilskin map. The pack stole it. Every house on it is in danger.”"
			r.states.append(node("result_"+str(i),answer,[response("leave","Until we meet again.","EXIT")]))
	elif kind=="point":
		var p=source.point
		var loc=g.campaign.location
		var talk=g.Scenes.Story.TALKS.get(loc,[])
		if talk.size() and (loc!="brewery" or key=="Glowkindle"):
			var unset=[]
			for a in talk.slice(2):unset.append(cond("has_flag",[a[2],false]))
			replies.append(response("promise","Before we go further, what do you need from us?","promise",unset))
			var promises=[]
			for i in range(2,talk.size()):
				var a=talk[i]
				promises.append(response("promise_"+str(i),a[0],"promise_answer_"+str(i),unset,[action("set_flag",[a[2],true])]))
				r.states.append(node("promise_answer_"+str(i),a[1],[response("continue","Agreed. Now, about the work.")]))
			r.states.append(node("promise",talk[1],promises))
		for raw_index in p[4]:
			var i=int(raw_index)
			var c=g.current_node().choices[i]
			var conditions=[cond("choice",[c])]
			if c.has("check") and c.check.skill in ["Persuasion","Deception","Intimidation"]:
				conditions.append(cond("social_check",[int(c.check.dc)]))
			if loc in ["corel","featherock","parley"] and talk.size():
				conditions.append(cond("any",talk.slice(2).map(func(a):return cond("has_flag",[a[2],true]))))
			var answer=point_answer(g,c,profile[0])
			replies.append(response("choice_"+str(i),point_reply(c),"choice_result_"+str(i),conditions,[action("queue_choice",[i])]))
			r.states.append(node("choice_result_"+str(i),answer,[response("continue","Continue.","EXIT",[],[action("choice",[i])])]))
	elif key=="bildrath":
		replies.append(response("prices","Why are your prices so high?","prices"))
		r.states.append(node("prices","I wait for wagons that may never arrive. Until you find a second shop, these are the prices.",[response("continue","I see."),response("goods","Show me what you have.","EXIT",[],[action("open_merchant")])]))
		replies.append(response("directions","We're helping the village. Where should we ask for news?","route",[cond("any",[cond("speaker_stat_gte",["CHA",14]),cond("reaction_tier",["friendly"]),cond("is_charmed")])],[action("set_flag",["pool_route",true])]))
		r.states.append(node("route","Tser Pool. Ask for Madam Eva. You can copy the road from my ledger, but don't drip wax on it.",[response("continue","We'll remember the favour.")]))
		replies.append(response("goods","Show me what you have.","EXIT",[],[action("open_merchant")]))
	elif key=="son":
		r.display_name="Doru"
		r.charm_immune=true
		r.humanoid=false
		r.combat_encounter="doru1"
		replies.append(response("retreat","We'll give you room. We will go back upstairs.","EXIT",[],[action("event",["doru",0])]))
		replies.append(response("corner","You cannot leave. We are blocking the stairs.","EXIT",[],[action("event",["doru",1])]))
	elif key=="eva":
		for i in 5:
			var conditions=[cond("has_flag",["card_"+str(i-1),true])] if i else []
			replies.append(response("card_"+str(i),g.DM.Talk.QUESTIONS[i],"card_"+str(i),conditions,[action("set_flag",["card_"+str(i),true])]))
			r.states.append(node("card_"+str(i),g.DM.Talk.ANSWERS[i]+"\n"+g.Raven.Cards.name_of(g,i)+"   /   "+g.Raven.RELICS[i]+"\n"+g.Raven.Cards.OMEN[g.Raven.Cards.name_of(g,i)]+"\n“"+g.Raven.Cards.clue(g,i)+"”",[response("continue","What else do the cards show?")],[]))
		replies.append(response("record","Record the five cards in our journal.","recorded",[cond("has_flag",["card_4",true])],[action("set_flag",["reading",true])]))
		r.states.append(node("recorded","Follow whichever thread you dare. My first three cards hide things he fears. The fourth is a person, with a choice to make. The fifth is where he waits for you.\n\nOpen Prophecy at any time for your clues, the powers of each treasure and your next steps.",[response("leave","Thank you, Madam Eva.","EXIT")]))
	if kind=="room" and key=="E4":
		replies.append(response("coffin","We will help carry your father to the church.","coffin", [cond("has_flag",["burial",false])],[action("set_flag",["offered_help",true])]))
		r.states.append(node("coffin","Thank you. Find Ismark at the Blood of the Vine. We'll need him at the other end. Ask him to meet us at the church.",[response("continue","We'll bring him.")]))
	if kind=="room" and key=="N9":
		if g.Friends.alive(g,"arabelle"):
			replies.append(response("reunite","Arabelle, go on. Your father’s right here.","embrace",[cond("has_flag",["arabelle",true]),cond("has_flag",["arabelle_home",false])],[action("set_flag",["arabelle_home",true])]))
		r.states.append(node("embrace","He drops to his knees and folds her into his coat. “I thought I’d lost you.” For a long while he can’t speak. Then he looks up at you. “Thank you for bringing my girl home.”",[response("leave","We’ll give you two some time.","EXIT")]))
	if kind=="event" and key=="ez":
		var ask=response("ask_map","Who’s in danger? Tell us about the stolen map.","map_details",[cond("has_flag",["ez",true]),cond("has_flag",["hunter_job",false]),cond("has_flag",["recruited_ez",false])])
		if not g.Friends.eligible(g,"ez") and g.Friends.alive(g,"ez"):
			replies.append(ask)
			for i in e.acts.size():r.state("result_"+str(i)).responses.push_front(ask)
		r.states.append(node("map_details","I marked every house that would shelter a hunter. The pack stole the oilskin. I followed the tracks to Kiril’s cave in the werewolf den. Get it back and I can leave the tower to fight with you.",[
			response("accept_map","We’ll recover the map. Warn the families.","map_job",[cond("has_flag",["hunter_job",false])],[action("set_flag",["hunter_job",true])]),
			response("leave","We need time to think.","EXIT")]))
		r.states.append(node("map_job","Here. This corner came away in my hand. Match the tear. I’ll be on the fourth floor when you get back.",[response("leave","Keep watch for us.","EXIT")]))
	if kind=="room" and key in ["N2","S3"]:
		replies.append(response("beds","Could we stay here tonight?","EXIT",[],[action("lodging")]))
	if key=="doru":
		replies.append(response("sanctuary","Where could Ireena be safe?","sanctuary"))
		r.states.append(node("sanctuary","Vallaki is nearer. The abbey above Krezk may offer sanctuary."+("" if g.flag("burial") else " When she is ready, I can bury her father here at dawn."),[response("continue","We will speak to her.")]))
	if key in ["Innkeeper","Willen"]:
		replies.append(response("beds","We need beds for the night.","EXIT",[],[action("lodging")]))
	var spell_key="event:"+key if kind=="event" else g.SpellsInScene.key_for(g,source.point) if kind=="point" else ""
	for row in g.SpellsInScene.ROUTES.get(spell_key,[]):
		for spell in row[0].split("|"):
			replies.append(response("utility_"+row[2]+spell,"Cast "+spell+" — "+row[1],"hub",[cond("scene_spell",[row,spell])],[action("scene_spell",[row,spell,e])]))
	for spell in ["Charm Person","Charm Monster"]:
		replies.append(response("cast_"+spell,"Cast "+spell+" on "+r.display_name,"hub",[cond("charm_spell",[spell])],[action("charm",[spell])]))
	replies.append(response("leave","Farewell.","EXIT"))
	var impact=preload("res://npc_consequences.gd").reaction(g,source)
	if not impact.is_empty():
		# Keep lodging, deals, quest hand-ins, spell choices and open objectives.
		# A closed topic may not replay its original request on the next visit.
		if (kind=="event" and g.flag(key)) or (kind in ["room","folk"] and key!="S2" and not (key=="N2" and not g.flag("wine"))) or (key=="eva" and g.flag("reading")):
			replies=replies.filter(func(a):
				var id=a.response_id
				return id not in ["source_question","second_question","promise_job","intro","friendly","reason","insight","hatch","doll"] and not id.begins_with("topic_") and not id.begins_with("follow_") and not id.begins_with("decision_") and not id.begins_with("utility_"))
			profile[3]=impact[1]
		if impact[0] in ["lost","gone"]:replies=[response("leave","Leave quietly.","EXIT")]
		if impact.size()==4:branch(r,replies,"after_"+impact[0],impact[2],impact[3])
	var return_reply=[response("continue","There is something else I wanted to ask.")]
	r.states.push_front(node("hub","",replies))
	r.states.push_front(node("first",profile[1],replies,[cond("times_talked_to",["==",0])]))
	r.states.push_front(node("repeat",profile[2],replies,[cond("times_talked_to",[">",0])]))
	r.states.push_front(node("cold","I'll hear you out. Be brief.",[response("civil","Then I'll get to the point."),response("leave","Another time.","EXIT")],[cond("reaction_tier",["hostile"])]))
	if not impact.is_empty():r.states.push_front(node("consequence",impact[1],replies,[cond("always")]))
	r.states.push_front(node("resentful","I remember what you did to my thoughts. Do not expect me to forget it.",[response("apology","I owe you an apology."),response("leave","I will leave you in peace.","EXIT")],[cond("resentful")]))
	r.states.push_front(node("confidant",profile[3],return_reply,[cond("is_charmed")]))
	return r

static func branch(r,replies,id,text,answer,flag=""):
	var actions=[action("set_flag",[flag,true])] if flag!="" else []
	var checks=[cond("has_flag",[flag,false])] if flag!="" else []
	replies.append(response(id,text,id,checks,actions))
	r.states.append(node(id,answer,[response("continue","Continue.")]))

static func event_record(g,key):
	for loc in g.active_module().locations.values():
		for e in loc.get("events",[]):
			if e.key==key:return e
	return {}

static func reply_text(key,i,fallback):
	var pairs={
	"rahadin":["Hand over the key."],
	"mage":["Tell us what happened at the castle.","Show us which of these images is real."],
	"lich":["Your name is Exethanter. Look at the dedication.","We cannot leave your phylactery intact."],
	"ez":["We are hunting the count too. How can we help?","We have the same enemy. Let us work together."],
	"ismark":["We will help Ireena. Let her decide how we proceed.","Tell us what we are facing before we promise."],
	"doru":["Keep him safe behind the door. We will seek a cure.","We need to see your son."],
	"mary":["May we take the doll? It might help her trust us.","Keep it here for her. We will ask after her."],
	"children":["We will see that you can rest.","We will carry your bones to the family crypts."],
	"burial":["We will stand beside you at the burial.","Let us ask Donavich for sanctuary."],
	"bones":["Tell us where they are. We will be careful.","Stand aside. We are opening the crates."],
	"gertruda":["Your mother is waiting for you. Come home.","Find somewhere to hide until we can return."],
	"rictavio":["Madam Eva said someone might help us. Hear what she told us.","We will follow your lead."],
	"wine":["We will take the wagon to Krezk.","Vallaki needs the wine. We will send it there."],
	
	"prisoners":["We will stand with you against Kiril.","Open the cages. We are taking the children."]}
	return pairs.get(key,[])[i] if i<pairs.get(key,[]).size() else fallback

static func point_reply(c):
	var t=str(c.text).split(" • ")[0]
	if c.get("action","")=="meet":return "We accept. Show us where to begin."
	if c.get("action","")=="shop":return "Show me your supplies."
	return t

static func point_is_npc(g,p):
	if p[1]=="info":return false
	return (g.active_module().points.has(g.campaign.location) and p[1]=="npc") or g.campaign.location in ["foreman","featherock","testimony","corel","rumors","parley","circle","after_flame","after_pack","approach","alarm","settlement","vote","report","ledge","shaft","bell","lamb","bluff","exposed"]


static func point_answer(g,c,who):
	var line=g.DM.Talk.SENDOFF.get(c.get("set",""),[])
	if line.size():return line[1]
	match c.get("action",""):
		"meet":return "Twenty-five gold for each of you when it is safe. The hatch is over there. Please bring everyone back."
		"shop":return "Of course. Let us see what you need."
		"finish","brew_finish":return "You have done what we asked. Let us settle the payment."
		"vote":return "Then let the council give its answer."
		"report":return "Tell me everything. The workers should hear it too."
	if c.has("check"):return "Very well. We will see what comes of it."
	if c.has("encounter"):return "So that is your answer."
	return "Agreed. Go carefully."

# Each decision is grounded in the current beat. Only the three commitments
# below execute an event. Looking around or making inquiries is reversible.
static func festival(g):
	var r=R.new()
	r.npc_id="strahd:festival"
	r.display_name="Festival of the Blazing Sun"
	r.portrait=""
	var town="Vallaki  •  Town Square"
	var withdraw=response("leave","Step back into the crowd for now.","EXIT")
	var close=response("guard","Push through the crowd to the fallen guard.","guard")
	var brace=response("shield","Move up to the bridle and face Izek.","confront")
	var scenes=[
		["opening",town,"Rain drums on a great sun woven from wicker and straw. Beneath it, Baron Vallakovich raises a torch. At his signal the townsfolk cheer. The flame sputters out against the wet straw. A young guard lets out one short laugh.\n\nThe cheering stops. A woman beside you pulls her daughter close. The Baron points at the guard. “Izek! Tie him to my horse. Let him laugh all the way through town!” Two men seize the guard and throw him to the cobbles.",[close,response("witness","Ask the woman beside you why the Baron is doing this.","witness"),withdraw]],
		["witness","A woman in the crowd","“He says these festivals keep the devil away. Every week we come here and smile when we’re told.” She nods at the guard on the ground. “That poor fool laughed at the Baron. They’ll drag him through the streets for that.”",[close,withdraw]],
		["guard","Beside the Baron’s horse","Izek cinches a rope around the fallen guard’s ankle. He ties the other end to the saddle. A second guard takes the bridle. The horse stamps, drawing the rope tight. The young man slides a handspan over the stones.\n\n“Please,” he whispers, clawing at the knot. “Once they get him moving, I’m dead.” Izek’s hand rests on his axe.",[brace,response("look","Look for anyone in the crowd who might help.","look"),withdraw]],
		["confront","At the bridle","You put a hand on the bridle. The horse stops pulling. Izek lifts his axe, and the guard beside him draws a sword. “Let go,” Izek says. Behind you, the prisoner struggles to reach the rope.",[response("stand","Hold the horse still and defend the prisoner against both men.","shield",[],[action("event",["festival",0])]),response("back","Let go of the bridle and look for another way.","look")]],
		["look","Across the square","A few paces behind the horse, the rope still holds the young guard by the ankle. A woman in a fur collar catches your eye. She opens a carriage gate behind her and beckons. Two servants wait inside.\n\nNearer at hand, two children shelter under a stall. One holds a string of red firecrackers. The other points to a cook waving from the open kitchen door of the Blue Water Inn. A clear path runs behind the stalls.",[response("wachter","Go to the woman at the gate. “Can you help him?”","wachter"),response("children","Crouch by the children. “Why is the cook waving at us?”","children"),response("guard","Return to the guard beside the horse.","return_guard"),withdraw]],
		["return_guard","Back at the horse","The young guard has managed to work a finger under the knot. He shakes his head. It won’t give. The second guard holds the bridle while Izek scans the crowd, axe in hand.",[brace,response("look","Look back toward the gate and the children.","look"),withdraw]],
		["wachter","Lady Wachter","“Fiona Wachter.” She slips a small knife into your palm. “Cut the rope. My men will carry him through this gate.” The servants step forward, her crest sewn bright on their sleeves. “I ask one thing. When people ask who saved him, tell them my name. Loudly.”",[response("agree","Take her offer. Cut the rope and call out Lady Wachter’s name.","shelter",[],[action("event",["festival",1])]),response("back","Hand back the knife and look for another way.","look")]],
		["children","The older child","“That’s my aunt. She’ll hide him in the inn.” The boy shows you a smoldering length of cord in a little tin. “We’ll set these off by the empty stalls. When the guards turn to look, you cut him loose. Go behind the stalls, straight to the kitchen. Ready?”",[response("agree","Signal the children, cut the rope and help him into the kitchen.","kitchen",[],[action("event",["festival",2])]),response("back","“Wait. Keep those dry.” Look for another way.","look")]],
		["shield","The young guard","He rubs his ankle. “You stood up to Izek for me. I thought I was going to die out there.”",[response("leave","Leave the square.","EXIT")]],
		["shelter","Lady Wachter","“My physician will see to his ankle.” She smiles as the crowd takes up her name. “You kept your word.”",[response("leave","Leave the gate.","EXIT")]],
		["kitchen","The cook","“There, lad. Keep that foot up.” She turns to you as boots pound past the door. “If anyone asks, I’ve been here alone all morning.”",[response("leave","Slip back into the square.","EXIT")]]]
	var memory="The wicker sun hangs cold and sodden above the empty square."
	if g.flag("festival_0"):memory="The young guard walks with a limp. He stops to shake your hand. “You stood between me and that horse. I’ll remember that.”"
	elif g.flag("festival_1"):memory="Lady Wachter’s servants are telling a knot of townsfolk how she saved the young guard. Through the gate you see him resting with his ankle bandaged."
	elif g.flag("festival_2"):memory="Wet scraps of red paper cling to the stones. At the inn’s kitchen door the cook spots you and nods. “He’s safe. They searched the whole square and never looked in my pantry.”"
	r.states.append(node("completed",memory,[response("leave","Move on.","EXIT")],[cond("has_flag",["festival",true])]))
	r.states[0].speaker=town
	for beat in scenes:
		var n=node(beat[0],beat[2],beat[3],[cond("always")] if beat[0]=="opening" else [])
		n.speaker=beat[1]
		r.states.append(n)
	return r

extends RefCounted
# Facts and promises belong to the whole expedition. The person who knows how
# to ask a particular question is checked separately on every response.
const WISDOM={
	"bildrath":["You keep the shutters barred even in daylight. Is it the road you fear?","Look at the dust on that shelf. The last wagon I paid for never came. I sell what is left. When it is gone, I shut the door for good."],
	"mary":["You keep smoothing that seam. Did Gertruda mend it herself?","Here, under the arm. See those crooked stitches? She made me promise I would never fix them. She said that was how she'd know this one was hers."],
	"ismark":["You keep checking the door. Are you afraid someone followed you?","No. I keep hoping my sister will come in and say she has changed her mind. Ireena won't leave our father unburied."],
	"E4":["The wolves stopped the night he died. Does that feel like mercy to you?","It feels like waiting. The shutters used to rattle and I could count the minutes until dawn. Now I can hear every breath my brother takes."],
	"doru":["He still knows the prayer. Does he answer when you sing it?","Only the last line. I leave it for him, even on the nights he just screams. It is the one thing we can still do together."],
	"N1":["You lowered your voice when the boy came in. Are you protecting him?","Milivoj feeds his little brothers and sisters. Give him a chance to tell you what happened before you judge him."],
	"bones":["You're watching the ceiling. Who else is in the house?","They paid me to leave the upstairs alone. I sleep down here now, and only when the sun is up."],
	"rictavio":["You watch the door even during the applause. Waiting for someone?","Watching who leaves before the punch line. A man with a secret seldom waits to hear the end of a story."],
	"featherock":["Would it be easier if we sat where you can see the door?","Yes. Thank you. They all stood round my bed talking about what I'd seen. Nobody asked me."],
	"parley":["You keep looking behind you. Who are you guarding?","Our young. When you raise your voice, the smallest one stops breathing. Say your terms quietly."],
	"Glowkindle":["You're counting aprons. Is someone still below?","Nell. Hers is the blue one on the last peg. She would never leave at the end of a shift without taking it home to wash."],
	"Foreman":["You paused after the last name. Who didn't answer?","Nell. Listen by the chute. She always knocks twice before she sends a barrel down."]
}
const INTRO={
	"Willen":["Who is upstairs?","Willen Featherock. The shepherds carried him back here. He says he heard the wolves speaking, but the last man he told laughed at him."],
	"ismark":["Who needs our help?","My sister, Ireena. The count has come to our house twice. I want to get her behind Vallaki's walls. Will you come and speak to her?"],
	"bones":["You seem in a hurry to close up. What's wrong?","Keep your voice down. I paid a boy to bring me the bones of Saint Andral. I can give them back. Just keep away from the crates upstairs."],
	"abbot":["Who is the woman by the window?","Vasilka. I made her to be the count's bride. If he learns to love her, perhaps this valley will see the sun again. Will you help me teach her?"],
	"prisoners":["Why are you guarding these cages?","Kiril makes the children fight. My husband Emil defied him. Help me get the little ones out before Kiril comes back."],
	"knights":["Whose hall was this?","Argynvost's. Our order fell defending him. Vladimir still commands us, and he would keep the count here forever to suffer for what he did."],
	"rictavio":["There's a tapping at the window. Is that part of the act?","Three taps? That's a signal. Follow the bird when it leaves. And close the window before my audience sees the trick."],
	"wine":["Where is this wagon bound?","Only enough for one delivery. Krezk needs the wine to get through the winter. My son in Vallaki needs it to keep the Blue Water open. You tell me where to send it."],
	"parley":["Do you speak for the whole pack?","For those who will listen. Flame thinks we have talked enough. I would rather she hear what you have to say."]
}

static func safe(g):
	return g.flag("ireena_safe") or g.flag("sergei_0")

static func refused(g,key):
	if g.campaign.get("module","")!="strahd":return ""
	match key:
		"E4":
			if not (g.flag("ismark") or g.flag("offered_help") or g.flag("burial")):
				return "The door is barred. A voice behind the shutters tells you to leave. Someone at the Blood of the Vine might be able to introduce you."
		"N6":
			if not (g.flag("missing_bones") or g.flag("bones") or g.flag("holy_bones")):
				return "The sign says closed. A boy with a shovel hurries away toward the church of Saint Andral."
		"S3","S4","S5":
			if not (g.flag("krezk_entry") or g.flag("wine_0") or g.flag("sergei") or g.flag("abbot") or g.campaign.get("walked",{}).has("S5")):
				return "The gate is shut. Speak to the gatekeeper before entering Krezk."
	return ""

static func event_open(g,key):
	match key:
		"burial":return g.flag("burial") or (g.flag("ismark") and g.flag("offered_help") and g.flag("pallbearer"))
		"bones":return refused(g,"N6")==""
		"sergei":return g.flag("sergei") or (g.flag("burial") and not g.flag("ireena_safe") and g.Friends.alive(g,"ireena") and (not g.flag("recruited_ireena") or g.Friends.active(g)=="ireena"))
		"gertruda":return g.flag("mary")
	return true

static func source_open(g,s):
	if s.kind=="world":
		if s.key not in g.current_node().get("npcs",[]) or s.key not in g.active_module().npcs:return false
		# A response can change the very flag that exposed this speaker.
		return g.campaign.get("dialogue_session",{}).get("source",{})==s or g.Modules.allowed(g,g.active_module().npcs[s.key])
	if s.kind=="event":return event_open(g,s.key)
	if s.kind in ["room","folk"]:return refused(g,s.key)==""
	return true

static func token(s,id):
	return "heard/"+s.kind+"/"+s.key+"/"+id

static func allowed(g,s,id):
	if s.kind=="world":return true
	var k=s.key
	var heard=func(q):return g.flag(token(s,q))
	if id.begins_with("follow_") and not heard.call(id.replace("follow_","topic_")):return false
	if s.kind=="point":
		if k=="Willen" and id in ["source_question","choice_0"]:return g.flag("knows_witness") or g.flag("witness") or "featherock" in g.campaign.visited
		if k=="parley" and id=="source_question":return g.flag("testimony") or g.flag("privacy") or g.flag("witness")
		if k=="foreman" and id=="source_question":return heard.call("topic_0") or g.flag("nell_voice")
		if k=="corel" and id=="choice_1" and g.flag("pledge"):return false
		if k=="Tillus Merrion" and id=="choice_0":return heard.call("source_question") or heard.call("topic_0")
		if k=="Glowkindle" and id=="choice_1":return heard.call("source_question") or heard.call("topic_0") or g.flag("audit") or g.flag("candor")
	if id=="insight" and k in ["E4","doru","N1"]:return heard.call("source_question")
	if s.kind=="folk":
		match k:
			"E2":return id!="source_question" or g.flag("letter") or g.flag("courier")
			"N1":
				if id=="source_question":return g.flag("missing_bones") or g.flag("bones")
				if id=="second_question":return heard.call("source_question")
			"N9":return id!="source_question" or g.flag("arabelle_lead")
			"U6","Z2":return id!="second_question" or heard.call("source_question")
			"S2":
				if id=="entry":return not g.flag("krezk_entry") and g.flag("wine_1") and heard.call("second_question")
				if id=="wine_job":return heard.call("second_question") and not g.flag("wine")
		return true
	if s.kind=="room":
		match k:
			"E4":
				if id=="coffin":return heard.call("source_question") and not g.flag("offered_help")
				if id=="source_question":return not g.flag("offered_help") and not g.flag("burial")
			"N1","N2","N9":
				if id=="promise_job":return heard.call("source_question") and not g.flag({"N1":"bones","N2":"wine","N9":"arabelle"}[k])
				if id=="shelter":return g.flag("burial") and not safe(g) and g.Friends.alive(g,"ireena") and (g.Friends.active(g)=="ireena" or not g.flag("recruited_ireena")) and (k=="N2" or g.flag("bones"))
		return true
	if id=="grave":return g.flag("doru_1")
	if id=="pallbearer":return g.flag("offered_help") and g.flag("ismark") and not g.flag("pallbearer") and not g.flag("burial")
	var decision=id.begins_with("decision_")
	var context=heard.call("intro") or g.flag(k)
	match k:
		"ismark":
			if id=="decision_1" and g.flag("ismark"):return false
			if decision:return heard.call("intro") or heard.call("source_question") or heard.call("topic_0") or g.flag("offered_help")
			if id=="intro":return not g.flag("ismark") and not heard.call("source_question")
		"doru":
			if id=="sanctuary":return (g.flag("met_ireena") or g.flag("knows_ireena") or g.flag("ismark") or g.flag("offered_help")) and not safe(g)
			if id=="hatch":return heard.call("decision_1") and not g.flag("doru")
			if id=="source_question" and g.flag("doru_1"):return false
			if id in ["topic_0","hatch"] or decision:return (heard.call("source_question") or g.flag("doru")) and not g.flag("doru_1")
		"mary":
			if decision or id.begins_with("utility_"):return heard.call("source_question") or heard.call("topic_0") or heard.call("insight")
		"children": 
			if decision:return heard.call("source_question") or heard.call("topic_0")
		"rictavio":
			if id=="decision_0":return g.Friends.fated(g,"rictavio")
			if id in ["source_question","decision_1"]:return context
		"mage":
			if id=="topic_0" or decision:return heard.call("source_question")
		"lich":
			if decision:return heard.call("source_question") or g.flag("restore_name")
		"knights","abbot","bones","wine","prisoners":
			if id in ["topic_0","source_question","insight"] or decision or id.begins_with("utility_"):return context
		"parley":
			if id=="topic_0":return context
		"eva":
			if id.begins_with("card_"):return not g.flag(id) and not g.flag("reading")
			if id=="record":return not g.flag("reading")
	return true

static func heard_line(g,s,id):
	g.campaign.flags[token(s,id)]=true
	if s.kind=="world":return
	if s.key=="ismark" and id in ["intro","topic_0","source_question","insight","decision_0"]:g.campaign.flags.knows_ireena=true
	if s.kind=="room" and s.key=="N1" and id=="source_question":g.campaign.flags.missing_bones=true
	if s.kind=="room" and s.key=="N9" and id=="source_question":g.campaign.flags.arabelle_lead=true
	if s.key in ["Foreman","Glowkindle"] and id in ["source_question","insight"] or s.key=="Foreman" and id in ["topic_0","follow_0"]:g.campaign.flags.nell_voice=true
	if (s.key in ["Innkeeper","Corel"] and id=="topic_0") or (s.key=="Willen" and id in ["intro","follow_0"]):g.campaign.flags.knows_witness=true

static func persistent(id):
	return id not in ["leave","back","continue","goods","beds","hatch","civil","apology","guard","wachter","children","promise"] and not id.begins_with("choice_") and not id.begins_with("utility_") and not id.begins_with("cast_")

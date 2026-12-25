extends RefCounted

static func trust(g) -> int:
	if g.campaign.module=="brew":
		return int(g.flag("candor"))-int(g.flag("audit"))+int(g.flag("valve"))+int(g.flag("receipt"))
	return int(g.flag("ambush_clear"))+int(g.flag("fence"))+int(g.flag("accounts"))+int(g.flag("witness"))-2*int(g.flag("broken_word"))-int(g.flag("watched"))

static func pack(g) -> int:
	return int(g.flag("pack_insight"))+int(g.flag("lamb"))+int(g.flag("snare"))+int(g.flag("ridge"))+int(g.flag("passage"))+int(g.flag("mercy"))-int(g.flag("bait_clear"))-int(g.campaign.visited.has("alarm"))

static func seats(g) -> Array:
	return [
		["Elder","Willen agrees to testify",g.flag("witness")],
		["Shepherd","Repair the fence and keep the flock safe",g.flag("lamb") or (g.flag("fence") and not g.flag("bait_clear"))],
		["Merchant","Publish the market accounts",g.flag("accounts")],
		["Hunter","Track the pack successfully",g.flag("trail")],
		["Forester","Bring a boundary tablet or win pack trust (2)",g.flag("boundary") or pack(g)>=2]
	]

static func describe(g) -> String:
	if g.campaign.module=="strahd":return "Barovia   /   %d deeds   •   %d areas searched"%[g.campaign.deeds.size(),g.campaign.scouted.size()]
	if g.campaign.module=="brew":
		var goal := "Speak to Glowkindle to choose a side job."
		if g.flag("audit"): goal = "Independent audit • find the storeroom receipt (20 GP)"
		if g.flag("candor"): goal = "Damage control • shut the lab valve (20 GP)"
		return "Glowkindle trust %+d   /   "%trust(g)+goal+("   ✓" if bonus(g)>0 else "")
	var goal := "Council support %d/5 secured"%seats(g).filter(func(s): return s[2]).size()
	if g.flag("broken_word"): goal+="  •  Broken promise"
	elif g.flag("pledge"): goal+="  •  Keep the flock out of danger"
	return "Welton %+d   /   Pack %+d   /   "%[trust(g),pack(g)]+goal

static func bonus(g) -> int:
	return 20 if (g.flag("audit") and g.flag("receipt")) or (g.flag("candor") and g.flag("valve")) else 0

static func dc(g) -> int:
	return 12-clampi(trust(g),-3,3)-int(g.flag("speech"))*2

static func preview(g,page):
	for s in seats(g):
		g.label(page,s[0]+("   •   Secured" if s[2] else "   •   "+s[1]),16,Color("#9bdfad") if s[2] else Color("#d6cdbf"))

static func vote(g,id:int):
	var h=g.guild_find(id)
	if h.is_empty():return
	var score=int(h.stats[5])+clampi(trust(g),-3,3)+2*int(g.flag("speech"))
	var total=0
	var lines=[]
	var seats_=seats(g)
	for i in seats_.size():
		var seat=seats_[i]
		var threshold=[17,18,16,17,16][i]
		var yes=seat[2] or score>=threshold
		total+=int(yes)
		lines.append(seat[0]+" votes "+("yes" if yes else "no")+(" on the evidence presented." if seat[2] else " after hearing "+h.name+"."))
	g.campaign.location="ending_treaty" if total>=3 else "relocated"
	if g.campaign.location not in g.campaign.visited:g.campaign.visited.append(g.campaign.location)
	g.note("Council • %d of 5 in favour.\n"%total+"\n".join(lines))
	g.checkpoint()
	g.show_exploration()

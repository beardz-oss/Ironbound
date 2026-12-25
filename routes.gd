extends RefCounted
# Each chain describes walkable links in both directions. Unnumbered corridors
# are compressed into the connection. Only explicitly linked destinations move.
const Stairways=preload("res://stairways.gd")
const Depths=preload("res://depths.gd")
const FLOORS=["Ground floor","Second floor","Third floor","Attic","Dungeon","Lower dungeon"]
const GOLD=Color("#f2cf8b")
const TEAL=Color("#8fd6c2")
static func active(g):
	return g.active_module().get("driver")=="valley" and g.campaign.location in g.active_module().dungeon_data
static func connect_pair(graph,a,b):
	for n in [a,b]:
		if not graph.has(n):graph[n]=[]
	if not b in graph[a]:graph[a].append(b)
	if not a in graph[b]:graph[b].append(a)
static func prefix(g,area):
	return g.active_module().dungeon_data[area].prefix
static func graph(g,area):
	var m=g.active_module()
	if not m.has("graphs"):m.graphs={}
	var graphs=m.graphs
	if graphs.has(area):return graphs[area]
	var net={}
	for chain in m.dungeon_data[area].links.split(" "):
		var prev=""
		for part in chain.split("-"):
			var n=prefix(g,area)+part
			if prev!="":connect_pair(net,prev,n)
			prev=n
	if area=="castle":
		for i in 40:connect_pair(net,"K84","Crypt "+str(i+1))
	graphs[area]=net
	return net
static func current(g):
	var a=g.campaign.location
	var pos=g.campaign.get("inside",{})
	if pos.get("area","")==a and graph(g,a).has(pos.get("room","")):return pos.room
	return prefix(g,a)+"1"
static func record(g,id):
	for r in g.current_node().rooms:
		if r[0]==id:return r
	return []
static func name_for(g,id):
	var r=record(g,id)
	return g.DM.name_for(r) if not r.is_empty() else "Passage"
static func floor_index(id):
	var n=int(id)
	for i in 6:
		if n<=[5,10,15,21,34,38][i]:return i
	return 0
static func nearby(g,id=""):
	var a=g.campaign.location
	if id=="":id=current(g)
	var exits=graph(g,a)[id].duplicate()
	if a=="house":
		if id=="31" and not g.flag("shrine_door") and not g.flag("trapdoor_open") and not seen(g,"32"):exits.erase("32")
		if id=="8" and not g.flag("bookcase") and not seen(g,"9"):exits.erase("9")
		if id=="16" and not g.flag("stairs_open"):exits.erase("21")
		if id=="3" and not g.flag("trapdoor_open"):exits.erase("32")
	if id=="K78" and g.flag("brazier"):exits.append("K86")
	return exits
static func lock(g,to,here=""):
	var a=g.campaign.location
	if here=="":here=current(g)
	if a in Depths.SITES and to==prefix(g,a)+"5" and here==prefix(g,a)+"2" and not Depths.open_gate(g,a):return "The inner door is sealed."
	if a=="house" and to=="32" and here=="3" and not g.flag("trapdoor_open"):return "Barred from below"
	if a=="house" and here=="32":return ""
	if a=="krezk" and here in ["S1","S2"] and to=="S3":return g.Raven.Story.refused(g,to)
	var entry=g.active_module().locks.get(a,{}).get(here+"/"+to,[])
	if entry.size() and not g.flag(entry[0]):return entry[1]
	return ""
static func can_leave(g):
	if g.campaign.location=="house" and not g.flag("escape") and (g.Raven.intro(g) or g.flag("cult")):return false
	return not active(g) or current(g)==prefix(g,g.campaign.location)+"1" or (g.campaign.location=="pass" and current(g)=="T9")
static func road(g,dest):
	if dest in Depths.SITES:
		return g.flag("found_"+dest) and g.campaign.location==Depths.SITES[dest].road
	if g.campaign.location in Depths.SITES:
		return can_leave(g) and dest in g.current_node().roads
	if g.campaign.location=="village" and g.Raven.intro(g) and dest not in ["house","river"]:return false
	if not active(g):return true
	if not can_leave(g) or dest not in g.current_node().roads:return false
	if g.campaign.location=="pass":return dest==("temple" if current(g)=="T9" else "luna")
	return true
static func enter(g,origin,dest):
	g.campaign.erase("inside")
	if g.active_module().dungeon_data.has(dest):
		g.campaign.inside={"area":dest,"room":"T9" if origin=="temple" and dest=="pass" else prefix(g,dest)+"1"}
static func step(g,to):
	if g.campaign.has("room_arrival"):return
	if g.DM.locked(g) or not active(g) or to not in nearby(g) or lock(g,to)!="" or not g.party_conscious():return
	if not Stairways.allowed(g,current(g),to):return
	g.Journeys.mark(g)
	if g.campaign.location=="house" and ((current(g)=="33" and to=="31") or (current(g)=="31" and to=="33")) and not g.flag("room_33_clear"):
		g.DM.Observations.trigger(g,"33")
		return
	var r=record(g,to)
	if r.is_empty():return
	preload("res://dialogue_blackboard.gd").advance(g,1)
	var old=current(g)
	Stairways.land(g,old,to)
	var a=g.campaign.location
	if a=="house" and to=="32":g.set_flag("trapdoor_open")
	g.campaign.inside={"area":a,"room":to,"previous":old}
	if not g.campaign.has("walked"):g.campaign.walked={}
	g.campaign.walked[old]=true
	g.checkpoint()
	g.show_exploration()
	
static func show_current(g):
	var r=record(g,current(g))
	if not r.is_empty():g.Raven.room(g,r)
static func caption(g,to):
	var marked=seen(g,to)
	var tag=""
	if g.campaign.location=="house":
		var diff=floor_index(to)-floor_index(current(g))
		if diff!=0:
			var below=[0,1,2,3,-1,-2]
			tag="Up   /   " if below[floor_index(to)]>below[floor_index(current(g))] else "Down   /   "
	if current(g)=="K78" and to=="K86":tag="Yellow flame   /   "
	if g.campaign.get("inside",{}).get("previous","")==to:tag="Return   /   "
	if marked:return tag+name_for(g,to)+"   ✓"
	if tag!="":return tag+"Unexplored"
	return "Passage "+String.chr(65+nearby(g).find(to))+"   •   Unexplored"
static func seen(g,id):
	return g.campaign.get("walked",{}).has(id) or g.campaign.scouted.has(id)
static func buttons(g,page):
	var id=current(g)
	if g.campaign.location=="house":
		if id=="16" and not g.flag("stairs_open") and g.Raven.clue(g):
			g.adventure_choice(page,"Search the attic wall",g.Raven.stairs.bind(g))
		if id=="1" and not g.flag("cult") and not can_leave(g):g.label(page,"The mist presses against the door. A child cries upstairs.",15)
	g.label(page,"CONNECTED PASSAGES",14,TEAL)
	for to in nearby(g):
		var block=lock(g,to)
		if block=="" and not Stairways.allowed(g,id,to):block="Stand on the marked stair to use it."
		var title=caption(g,to)
		if block!="":title=block
		var b=g.adventure_choice(page,title,step.bind(g,to))
		b.tooltip_text=block if block!="" else "Travel from "+name_for(g,id)+" • "+title
		b.disabled=block!=""
	if can_leave(g):g.adventure_choice(page,"Leave this area",g.Raven.travel.bind(g))
static func render(g):
	var id=current(g)
	if g.campaign.location=="krezk" and id in ["S1","S2","S3","S4"]:
		if not g.campaign.has("walked"):g.campaign.walked={}
		g.campaign.walked[id]=true
		preload("res://town_map.gd").strahd(g)
		return
	preload("res://crawler.gd").mount(g)

extends RefCounted
# Compute from the full floor plan, independent of fog, locks and visit order.
# The same lookup assigns the marker, validates travel and locates the exit.
const PLANS=preload("res://crawl_plans.gd").MAPS
const UP=[Vector2i(-1,-1),Vector2i(1,1),Vector2i.UP,Vector2i(0,-2)]
const DOWN=[Vector2i(-1,1),Vector2i.DOWN,Vector2i.RIGHT,Vector2i(0,2)]

static func walkable(r,p):
	var x=p.x-r[0]+r[2]
	var y=p.y-r[1]+r[3]
	return y>=0 and y<r[7].size() and x>=0 and x<r[7][y].length() and r[7][y][x]=="."

static func layout(plan,id):
	var exits={}
	for pair in plan[2]:
		if id==pair[0]:exits[pair[1]]={"up":true}
		if id==pair[1]:exits[pair[0]]={"up":false}
	if not exits:return {}
	var r=plan[0][id]
	var origin=Vector2i(r[0],r[1])
	var blocked={origin:true,origin+Vector2i(1,-1):true}
	for path in plan[1]:
		if id!=path[0] and id!=path[1]:continue
		var xy=path[2].front() if id==path[0] else path[2].back()
		blocked[Vector2i(xy[0],xy[1])]=true
	# The central K61 counterweight is a trap, not a new landing.
	if id=="K61":
		blocked[origin+Vector2i.UP]=true
		blocked[origin+Vector2i.RIGHT]=true
	var reachable={origin:true}
	var queue=[origin]
	var free=[]
	var cursor=0
	while cursor<queue.size():
		var p=queue[cursor]
		cursor+=1
		for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.DOWN,Vector2i.RIGHT]:
			var q=p+d
			if q in reachable or not walkable(r,q):continue
			reachable[q]=true
			queue.append(q)
			if q not in blocked:free.append(q)
	for dest in exits:
		var prefer=UP if exits[dest].up else DOWN
		var at=free.front()
		for delta in prefer:
			if origin+delta in free:
				at=origin+delta
				break
		exits[dest].at=at
		free.erase(at)
	return exits

static func plan_for(g):
	if g.world_mode():
		var floor=g.current_node().get("floor","")
		return g.active_module().plans.get(floor,[]) if floor else []
	if g.campaign.get("module")=="strahd":return PLANS.get(g.campaign.location,[])
	return []

static func allowed(g,here,dest):
	var plan=plan_for(g)
	if not plan or not plan[2].any(func(pair):return here in pair and dest in pair and dest!=here):return true
	var saved=g.campaign.get("crawl",{})
	var zone=g.current_node().floor if g.world_mode() else g.campaign.location
	if saved.get("room","")!=here or saved.get("zone","")!=zone or saved.get("hall",false):return false
	return saved.has_all(["x","y"]) and layout(plan,here)[dest].at==Vector2i(saved.x,saved.y)

static func land(g,here,dest):
	var plan=plan_for(g)
	if not plan or not plan[2].any(func(pair):return here in pair and dest in pair and dest!=here):return
	var point=layout(plan,dest)[here].at
	var next=g.campaign.crawl.duplicate()
	next.merge({"x":point.x,"y":point.y,"room":dest,"hall":false},true)
	g.campaign.crawl=next

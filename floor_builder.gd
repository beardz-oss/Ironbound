extends RefCounted
# Compile simple authored room coordinates into the exact same tiles,
# thresholds and stairs that the full hand-drawn plans use.
static func compile(m,key):
	var cfg=m.dungeon_data[key]
	if not cfg is Dictionary or not cfg.get("rooms") is Dictionary or not cfg.get("links") is Array or not cfg.has("title"):return "Invalid dungeon "+key
	var grid=int(cfg.get("map_style",{}).get("grid",11))
	if grid<8 or grid>20:return "Invalid room grid in "+key
	var rooms={}
	var used={}
	for id in cfg.rooms:
		var xy=cfg.rooms[id]
		if not xy is Array or xy.size()<2 or not (xy[0] is int and xy[1] is int) or id not in m.locations:return "Invalid room "+id
		var node=m.locations[id]
		var layer=str(xy[2]) if xy.size()>2 else cfg.title
		var pos=Vector2i(xy[0],xy[1])*grid
		var mark=layer+str(pos)
		if used.has(mark) or node.has("floor"):return "Overlapping room "+id
		used[mark]=true
		node.floor=key
		var mat=node.get("material",cfg.get("material","stone"))
		if not mat in preload("res://crawl_land.gd").BASE:return "Unknown material in "+id
		var style=node.get("map_style",{})
		if not style is Dictionary:return "Invalid map style in "+id
		var organic=mat in ["cave","damp","ice","earth","grass","moor","ruin"]
		var seed_value=absi((key+id).hash())
		var w=3+seed_value%2
		var h=3+(seed_value>>1)%2
		var shape_name=str(style.get("shape","cave" if organic else "rect"))
		if not shape_name in ["rect","cave","oct","round"]:return "Unknown room shape in "+id
		if style.has("half_size"):
			var size=style.half_size
			if not size is Array or size.size()!=2:return "Invalid room dimensions in "+id
			w=int(size[0]);h=int(size[1])
			if w<2 or h<2 or w>maxi(4,floori((grid-2)/2.0)) or h>maxi(4,floori((grid-2)/2.0)):return "Room dimensions outside lattice in "+id
		var rows=[]
		for y in range(-h,h+1):
			var line=""
			for x in range(-w,w+1):
				var mark_tile="."
				var noise=absi(hash(Vector2i(x+seed_value%1024,y)))%3
				if shape_name=="cave" and abs(x)>1 and abs(y)>1 and abs(x)+abs(y)>=w+h-noise:mark_tile=" "
				elif shape_name=="oct" and abs(x)+abs(y)>w+h-1:mark_tile=" "
				elif shape_name=="round" and abs(x)>1 and abs(y)>1 and pow(float(x)/(w+.2),2)+pow(float(y)/(h+.2),2)>1:mark_tile=" "
				elif style.is_empty() and abs(x)==2 and abs(y)==2 and noise==0:mark_tile="^" if organic else "o"
				line+=mark_tile
			rows.append(line)
		# Furnish only off-axis squares: all four thresholds and the central
		# cross remain unobstructed, including wide village lane entrances.
		var spots=[Vector2i(-w+1,-h+1),Vector2i(w-1,-h+1),Vector2i(-w+1,h-1),Vector2i(w-1,h-1)]
		var prop_keys=preload("res://crawl_land.gd").PROP_KEYS
		for prop in style.get("props",[]):
			if not prop in prop_keys:return "Unknown furnishing in "+id+": "+str(prop)
			if spots.is_empty():break
			var spot=spots.pop_front()+Vector2i(w,h)
			# Authored furnishings are solid, never decorative walk-throughs.
			if rows[spot.y][spot.x]==".":rows[spot.y][spot.x]=prop_keys[prop]
		# Jagged cave edges can otherwise leave a single isolated floor tip.
		# Remove only unreachable generated floor before placing authored objects.
		var reachable=_reachable_floor(rows,Vector2i(w,h))
		for y in rows.size():
			for x in rows[y].length():
				if rows[y][x]=="." and not reachable.has(Vector2i(x,y)):rows[y][x]=" "
		# Explicit furniture footprints use the same cells for drawing and movement.
		for item in style.get("furnishings",[]):
			if not item is Dictionary or not item.get("kind","") in prop_keys:return "Unknown authored furnishing in "+id
			var at=item.get("at",[]);var extent=item.get("size",[1,1])
			if not at is Array or at.size()!=2 or not extent is Array or extent.size()!=2:return "Invalid furnishing footprint in "+id
			if int(extent[0])<1 or int(extent[1])<1:return "Empty furnishing footprint in "+id
			for y in range(int(at[1]),int(at[1])+int(extent[1])):
				for x in range(int(at[0]),int(at[0])+int(extent[0])):
					if abs(x)>=w or abs(y)>=h or Vector2i(x,y)==Vector2i.ZERO:return "Furnishing blocks threshold or arrival in "+id
					if rows[y+h][x+w]!=".":return "Furnishing overlaps solid or absent floor in "+id
					rows[y+h][x+w]=prop_keys[item.kind]
		if style.has("furnishings"):
			reachable=_reachable_floor(rows,Vector2i(w,h))
			for y in rows.size():
				for x in rows[y].length():
					if rows[y][x]=="." and not reachable.has(Vector2i(x,y)):return "Furnishing disconnects walkable floor in "+id
		rooms[id]=[pos.x,pos.y,w,h,mat,shape_name,layer,rows,style]
	var edges=[]
	var stairs=[]
	var pairs=[]
	for link in cfg.links:
		if not link is Array or link.size()!=2 or link[0] not in rooms or link[1] not in rooms:return "Unknown passage in "+key
		var a=link[0]
		var b=link[1]
		if a==b or [a,b] in pairs or [b,a] in pairs:return "Duplicate passage in "+key
		pairs.append(link)
		for pair in [[a,b],[b,a]]:
			var roads=m.locations[pair[0]].roads
			if pair[1] not in roads:roads.append(pair[1])
		var u=rooms[a]
		var v=rooms[b]
		if u[6]!=v[6]:
			stairs.append(link)
			continue
		var start=Vector2i(u[0],u[1])
		var end=Vector2i(v[0],v[1])
		var step=(end-start).sign()
		if step.abs().x+step.abs().y!=1:return "Passages need aligned rooms in "+key
		if (end-start)!=step*grid and not cfg.get("map_style",{}).get("long_passages",false):return "Passages need neighbouring rooms in "+key
		var axis=2 if step.x else 3
		var p=start+step*u[axis]
		var stop=end-step*v[axis]
		var path=[[p.x,p.y]]
		while p!=stop:
			p+=step
			path.append([p.x,p.y])
		edges.append([a,b,path])
	for id in rooms:
		for dest in m.locations[id].roads:
			if dest in rooms and not ([id,dest] in pairs or [dest,id] in pairs):return "Missing physical passage in "+id
	m.plans[key]=[rooms,edges,stairs]
	return ""

static func _reachable_floor(rows,start):
	var found={start:true};var pending=[start]
	while not pending.is_empty():
		var p=pending.pop_back()
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q=p+d
			if q.y<0 or q.y>=rows.size() or q.x<0 or q.x>=rows[q.y].length():continue
			if rows[q.y][q.x]!="." or found.has(q):continue
			found[q]=true;pending.append(q)
	return found

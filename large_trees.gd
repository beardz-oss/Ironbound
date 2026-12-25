extends RefCounted
static func plant(f,kind):
	if kind not in ["forest","wild","river","bog","farm","vineyard"]:return
	var limit=6 if kind=="forest" else 3
	var candidates=f.skin.keys().filter(func(p):return f.skin[p]=="tree")
	for p in candidates:
		if f.large_trees.size()>=limit:break
		var size=3 if (p.x+p.y+f.style)%3==0 else 2
		var free=true
		if p.x+size>=f.w-1 or p.y+size>=f.h-1:continue
		for x in range(p.x,p.x+size):
			for y in range(p.y,p.y+size):
				var q=Vector2i(x,y)
				if f.skin.get(q,"") not in ["","tree"] or (f.walls.has(q) and f.walls[q]!="tree"):free=false
		for old in f.large_trees:
			if Rect2i(old[0],old[1],old[2],old[2]).grow(1).intersects(Rect2i(p,Vector2i.ONE*size)):free=false
		if not free:continue
		f.rect(p.x,p.y,size,size,"tree")
		f.large_trees.append([p.x,p.y,size])
static func clear(f,p):
	for group in f.large_trees.duplicate():
		var box=Rect2i(group[0],group[1],group[2],group[2])
		if not box.has_point(p):continue
		for x in range(box.position.x,box.end.x):
			for y in range(box.position.y,box.end.y):
				var q=Vector2i(x,y)
				if f.skin.get(q,"")=="tree":f.skin.erase(q);f.walls.erase(q)
		f.large_trees.erase(group)

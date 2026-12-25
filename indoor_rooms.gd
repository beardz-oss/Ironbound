extends RefCounted
# Furnish before deployment clearing; all furniture uses established table rules.
static func furnish(f,kind,layout):
	if kind not in ["house","keep"] or layout in ["winery","storeroom","temple"]:return
	if kind=="house":
		for x in [3,f.w-5]:
			if not f.skin.has(Vector2i(x,2)) and not f.skin.has(Vector2i(x,3)):f.rect(x,2,1,2,"bed")
		if not f.skin.has(Vector2i(f.cx,3)):f.put(f.cx,3,"table")
	elif layout=="hall" or layout=="":
		if not f.skin.has(Vector2i(f.cx,2)):f.put(f.cx,2,"throne")
		for x in [3,f.w-4]:
			if not f.skin.has(Vector2i(x,2)):f.put(x,2,"armor stand")
	for p in f.skin.keys():
		if f.skin[p]!="table":continue
		for d in [Vector2i.UP,Vector2i.DOWN]:
			var q=p+d
			if q.y>1 and q.y<f.h-2 and not f.walls.has(q) and not f.skin.has(q):f.put(q.x,q.y,"chair")

# Only dress existing one-square openings between interior walls. Never invent
# an exit in the perimeter, block a lane, or imply a closed door is passable.
static func doorways(f,kind):
	if kind not in ["house","keep","crypt","chapel"]:return
	var count=0
	for y in range(2,f.h-2):
		for x in range(2,f.w-2):
			var p=Vector2i(x,y)
			if f.walls.has(p) or f.skin.has(p):continue
			if f.walls.get(p+Vector2i.LEFT,"")=="wall" and f.walls.get(p+Vector2i.RIGHT,"")=="wall" and not f.walls.has(p+Vector2i.UP) and not f.walls.has(p+Vector2i.DOWN):
				f.skin[p]="open door"
				count+=1
				if count==2:return

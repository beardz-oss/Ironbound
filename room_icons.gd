extends RefCounted
# Floor markings are decorative. They never change movement or use the encounter table.
const HOME={
"1":"shield rug","2":"hearth rug","3":"rug chair hearth","4":"shelf stove table","5":"chair table chair","6":"armor lamp armor","7":"bed bed dresser","8":"shelf desk shelf","9":"chest shelf bones","10":"harp rug chair","11":"lamp rug","12":"bed dresser rug","13":"tub basin","14":"shelf shelf","15":"bed chair dresser","16":"lamp web","17":"bed dresser","18":"chest chair mirror","19":"bed basin dresser","20":"bed bed doll","21":"web lamp","22":"stone lamp","23":"coffin coffin coffin","24":"bed bed straw","25":"well bed chest","26":"stone stone","27":"table chair bones","28":"stone water","29":"stone stone","30":"lamp stone","31":"statue bones bones","32":"wood lamp","33":"chair table chair lamp lamp","34":"bed dresser chest","35":"shelf skull shelf","36":"chain bones chain","37":"gate water","38":"water altar water"
}
const THEMES=[
["crypt|tomb|catacomb|grave|mausoleum|morgue","coffin coffin lamp"],
["bed|guest room|quarters|barracks|suite|nursery|hospital","bed bed dresser"],
["cave|larder|grotto|cavern|tunnel|fissure|shaft","spire stone spire"],
["shrine|altar|chapel|church|temple","altar lamp lamp"],
["kitchen|dining|inn|tavern|lounge|parlor","table chair stove"],
["passage|landing|corridor|stairs|staircase|balcony|bridge|gate|walkway","lamp stone"],
["study|library|scroll|office|accountant|workshop","shelf desk shelf"],
["cellar|cask|vats|wine|barrel|store|storage|pantry|stable","barrel crate barrel"],
["garden|courtyard|road|hill|trail|pool|grove|yard|tree","tree stone tree"],
["bath|spring","tub water"],
["statue|gallery|hero|audience|grand|portrait","statue rug lamp"],
["vault|treasury|amber","pillar pillar"],
["roof|ruin|collapse|ledge|wall|turret","stone stone wood"],
["hall|entry|entrance|foyer|ballroom","pillar rug pillar"]]
const SPECIAL={"Z4":"water spire water","Z7":"altar lamp spire","Z8":"stone stone spire","O1":"stove table barrel","O2":"mill crate bag","V1":"wood crate","W6":"well stone","W20":"desk shelf","Y2":"stone stone stone","Y3":"stone stone tree","Y4":"tree tree stone","K40":"bell wood","K78":"fire pillar pillar","K84":"coffin coffin pillar","X20":"tower desk","cellar":"barrel barrel crate","mosaic":"tile tile tile","well":"well table","lab":"desk shelf stove","store":"shelf crate barrel","shaft":"water stone","drain":"water wood"}
static func arrange(v):
	var result={}
	for id in v.seen:
		# Authored maps already contain solid, location-specific furniture.
		if v.rooms[id].size()>8 and not v.rooms[id][8].is_empty():continue
		# These landmarks already have furniture or terrain drawn to scale.
		if id in ["K84","Y2","Y3","Y4","V1","V2","V3","Z4","T1","T2","T3","T7","T8","T9","X5","W9","circle"]:continue
		var seed_num=absi((v.zone+id).hash())
		var title=(v.g.Routes.name_for(v.g,id) if v.strahd else v.g.active_module().locations[id].name).to_lower()
		var list=HOME.get(id,"") if v.zone=="house" else SPECIAL.get(id,"")
		if id.begins_with("Crypt "):list="coffin"
		if id=="O2":list="crate bag"
		if id=="parley":list="bones spire"
		if id in ["V4","V5","V6","V7"]:list="wood crate"
		if list=="" and v.rooms[id][4] in ["grass","moor"]:list="tree stone"
		if list=="" and v.zone in ["welton","den"]:list=["spire stone","stone spire","spire stone spire"][seed_num%3]
		if list=="":
			for group in THEMES:
				for term in group[0].split("|"):
					if term in title:list=group[1];break
				if list!="":break
		if list=="":list=["lamp stone","wood lamp","stone pillar","rug lamp","web stone"][seed_num%5]
		var center=v.center(id)
		var w=v.rooms[id][2]
		var h=v.rooms[id][3]
		var x=maxi(1,w-1)
		var y=maxi(1,h-1)
		var spots=[Vector2i(-x,-y),Vector2i(x,-y),Vector2i(0,-y),Vector2i(-x,y),Vector2i(x,y),Vector2i(-w,0),Vector2i(w,0),Vector2i(0,-h),Vector2i(-1,1),Vector2i(1,1)]
		if v.zone!="house" and seed_num%2==0:
			for i in spots.size():spots[i].x*=-1
		if v.zone=="house":
			if id=="33":spots=[Vector2i(-1,-2),Vector2i(0,-2),Vector2i(1,-2),Vector2i(-2,1),Vector2i(2,2)]
			if id=="11" and not v.g.flag("room_11_clear"):result[center+Vector2i(-2,-1)]="armor"
			if id=="14" and not v.g.flag("room_14_clear"):result[center+Vector2i(2,0)]="broom"
			if id=="26" and v.g.flag("pit_known"):result[center]="pit"
		for item in list.split(" "):
			while spots:
				var delta=spots.pop_front()
				var pt=center+delta
				if pt in v.doors or pt in result or v.cells.get(pt,"")!=id:continue
				if pt in v.stair_marks or delta==Vector2i(1,-1):continue
				if v.rooms[id][4]=="rug" and item=="rug":break
				if delta==Vector2i(-1,0) and id=="1":continue
				result[pt]=item
				break
	return result

# Draw in a 16-unit local square. Each miniature scales with the crawler zoom.
const OUT=Color("#423022")
const OAK=Color("#986037")
const LIGHT=Color("#eab968")
const STONE=Color("#766d5f")
const IVORY=Color("#fff0c3")
const RED=Color("#9f4035")
const IRON=Color("#627581")
const BLACK=Color("#2b2422")
static func rect(v,x,y,w,h,c):
	v.draw_rect(Rect2(x,y,w,h),c)
static func line(v,a,b,c,w=1.2):
	v.draw_line(Vector2(a[0],a[1]),Vector2(b[0],b[1]),c,w,true)
static func shape(v,pts,c):
	var points=PackedVector2Array()
	for pair in pts:points.append(Vector2(pair[0],pair[1]))
	v.draw_colored_polygon(points,c)
	points.append(points[0])
	v.draw_polyline(points,OUT,1,true)
static func draw_icon(v,pt,item):
	var scale=v.tile/17.0
	v.draw_set_transform(v.pos(pt)-Vector2.ONE*8*scale,0,Vector2.ONE*scale)
	v.draw_circle(Vector2(8,11),5.1,Color("#3a25183b"))
	match item:
		"bed":
			rect(v,2,0,12,16,OUT);rect(v,3,1,10,14,OAK);rect(v,4,2,8,11,IVORY);rect(v,4,6,8,7,RED);rect(v,4,6,8,1,LIGHT);rect(v,5,3,6,2,Color.WHITE)
		"coffin":
			shape(v,[[5,1],[11,1],[14,5],[12,15],[4,15],[2,5]],STONE)
			line(v,[8,3],[8,12],IVORY,1.6);line(v,[5,6],[11,6],IVORY,1.6)
		"broom":
			line(v,[4,12],[13,1],OUT,2);shape(v,[[5,8],[8,10],[6,15],[1,12]],LIGHT)
		"armor","statue","shield":
			shape(v,[[1,5],[8,3],[15,5],[12,12],[8,15],[4,12]],IRON)
			rect(v,5,0,6,6,OUT);rect(v,6,1,4,3,IVORY);rect(v,7,7,2,5,LIGHT)
		"lamp","fire","hearth","stove":
			rect(v,3,11,10,4,OUT);shape(v,[[3,10],[5,5],[7,7],[10,1],[13,9],[10,12],[6,12]],Color("#df6926"));rect(v,7,7,3,4,Color("#ffe580"))
		"chair","table","desk","altar","doll","piano":
			var chair=item=="chair"
			var n=4 if chair else 1
			rect(v,n,2,16-2*n,12,OUT);rect(v,n+1,3,14-2*n,9,STONE if item=="altar" else OAK);rect(v,n+1,4,14-2*n,2,LIGHT)
			if not chair:rect(v,4,6,5,4,IVORY);v.draw_circle(Vector2(11,8),1.7,OUT)
		"rug","tile":
			rect(v,2,1,12,14,RED);rect(v,3,2,10,12,LIGHT);rect(v,4,3,8,10,RED);shape(v,[[8,4],[11,8],[8,12],[5,8]],IVORY)
		"chest","crate","dresser","shelf","wood","bag":
			rect(v,1,2,14,12,OUT);rect(v,2,3,12,10,OAK)
			for y in [4,8,11]:rect(v,2,y,12,1,LIGHT)
			if item=="shelf":
				for x in [3,6,9,11]:rect(v,x,4,2,6,RED if x%2 else IRON)
			else:rect(v,7,6,2,4,OUT)
		"barrel","pillar","tower":
			shape(v,[[3,2],[13,2],[15,8],[13,14],[3,14],[1,8]],OAK if item=="barrel" else STONE)
			for y in [4,10]:rect(v,2,y,12,2,OUT)
			rect(v,5,2,6,1,IVORY)
		"spire","tree":
			for x in [4,10]:
				var h=6 if x==4 else 1
				shape(v,[[x-4,14],[x,h],[x+5,14]],Color("#3b6241") if item=="tree" else STONE)
				line(v,[x,h+3],[x-1,12],Color("#a4bf74") if item=="tree" else IVORY)
		"pit","well","mill","mirror","tub","basin":
			v.draw_circle(Vector2(8,8),7,OUT);v.draw_circle(Vector2(8,8),6,STONE);v.draw_circle(Vector2(8,8),4.6,BLACK if item in ["pit","well"] else Color("#719b9a"))
			if item=="well":line(v,[1,5],[15,5],OAK,2);line(v,[8,5],[8,9],IVORY)
		"water":
			for y in [4,8,12]:
				v.draw_polyline(PackedVector2Array([Vector2(1,y),Vector2(6,y-2),Vector2(10,y),Vector2(15,y-2)]),Color("#386a7a"),2,true)
		"bones","skull":
			for side in [0,1]:
				line(v,[3,4+side*9],[13,13-side*9],OUT,3);line(v,[3,4+side*9],[13,13-side*9],IVORY,1.9)
			v.draw_circle(Vector2(8,5),4,IVORY);rect(v,5,4,2,2,OUT);rect(v,9,4,2,2,OUT)
		"web","harp","gate","chain","bell","straw":
			for x in [2,6,10,14]:line(v,[x,2],[x,14],OUT)
			for y in [4,11]:line(v,[1,y],[15,y],LIGHT if item in ["straw","harp"] else STONE,2)
		_:
			shape(v,[[1,11],[3,5],[8,3],[12,6],[14,12],[6,14]],STONE);line(v,[4,7],[8,5],IVORY)
	v.draw_set_transform(Vector2.ZERO)

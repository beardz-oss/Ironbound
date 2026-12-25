extends RefCounted

# Physical tiles use the engine's existing movement, sight and cover rules.
# The separate surface layer gives the same rules different local appearances.
const BLOCK={"chair":"table","bed":"table","throne":"table","armor stand":"table","open door":"","closed door":"wall","minecart":"table","crystal":"boulder","stalagmite":"wall","mushrooms":"boulder","roots":"rubble","statue":"wall","broken column":"boulder","sarcophagus":"table","chain":"rubble","bones":"rubble","forge":"wall","anvil":"table","ice crystal":"boulder","chest":"table","brazier":"table","obelisk":"wall","altar":"table","post":"wall","masonry":"wall","roof":"wall","barn":"wall","rock":"wall","split rail":"table","fallen trunk":"table","cart":"table","pew":"table","grave":"boulder","corn":"rubble","scree":"rubble","bog":"rubble","snowdrift":"rubble","broken plank":"rubble","shallow water":"rubble","pit":"river","chasm":"river","water":"river","vine":"rubble","crate":"barrel","reed":"rubble","coffin":"table","counter":"table","log pile":"table","mud":"rubble","bank":"rubble","road":"","bridge":"","flagstone":"","rug":""}
const THEMES={
"desert":["#b18a58","Sunken caravan","Salt flats","Dry wash","Broken mesa"],
"forest":["#485c40","Windthrow","Hunters’ cut","Pine ridge","Hollow oak"],
"town":["#71675e","Market lane","Stable alley","Wagon yard","Bell square"],
"farm":["#797143","Barnyard","Harvest rows","Stock pens","Threshing floor"],
"cave":["#59493e","Sinkhole","Limestone ribs","Split cavern","Choked gallery"],
"keep":["#524c56","Pillared hall","Guardroom","Shattered arcade","Inner court"],
"crypt":["#474754","Sunken vault","Ossuary","Burial aisle","Broken tombs"],
"house":["#715442","Long gallery","Great room","West chambers","Back stairs"],
"river":["#445c50","Old ford","Twin bridges","Mill crossing","River bend"],
"bog":["#465242","Drowned lane","Peat banks","Rush island","Flood channel"],
"pass":["#647482","Ice bridge","Sheer drop","High saddle","Frozen cut"],
"chapel":["#604b40","Church undercroft","Church undercroft","Church undercroft","Church undercroft"],
"vineyard":["#5c603d","Press yard","Vine rows","Cellar ramp","Winery gate"],
"wild":["#545f38","Hill track","Stone ring","Grazing land","Barrow path"]}
static func biome(g)->String:
	var k:String=g.module_encounter
	if g.adventure_battle and g.encounter_rules().has("biome"):return g.encounter_rules().biome
	if g.active_module().driver!="valley":return g.driver().terrain(g)
	if k=="doru1":return "chapel"
	if k.begins_with("room_Crypt") or k in ["room_K84","room_K87","skull0","skull1"]:return "crypt"
	if k in ["room_S15","abbot0","room_N4","bones1","orphans0","room_O2","supper0","vats0","vats1","room_W14"]:return "house"
	if k=="final0" and g.campaign.fate[4]=="K86":return "crypt"
	if k in ["cult0","cult1","room_29","room_31","room_34"]:return "cave"
	match g.campaign.location:
		"village","vallaki","krezk":return "town"
		"castle","manor","temple","tower","gatehouse":return "keep"
		"mill","house":return "house"
		"river","falls","lake","pool":return "river"
		"wines":return "vineyard"
		"den":return "cave"
		"hill","crossroads","raven","luna":return "wild"
		"pass","mountain":return "pass"
		"berez":return "bog"
	return "forest"

var rng:=RandomNumberGenerator.new()
var walls:Dictionary
var skin:Dictionary
var w:int
var h:int
var mid:int
var cx:int
var style:int
var large_trees:Array=[]
var large_rocks:Array=[]
func put(x:int,y:int,key:String):
	if x<1 or y<1 or x>=w-1 or y>=h-1:return
	var p:=Vector2i(x,y)
	var tile:String=BLOCK.get(key,key)
	if tile=="":walls.erase(p)
	else:walls[p]=tile
	skin[p]=key

func rect(x:int,y:int,dx:int,dy:int,key:String):
	for i in range(x,x+dx):
		for j in range(y,y+dy):put(i,j,key)

func scatter(keys:Array,count:int):
	for i in count:
		var x:=rng.randi_range(2,w-3)
		var y:=rng.randi_range(1,h-2)
		if not skin.has(Vector2i(x,y)):put(x,y,keys[rng.randi_range(0,keys.size()-1)])

func generate(g,forced:String=""):
	if forced=="" and preload("res://campaigns/stormking/battlefields.gd").build(self,g):return
	rng.seed=g.seed_value
	var kind:=biome(g) if forced=="" else forced
	style=rng.randi_range(0,3)
	if kind=="chapel":style=0
	w=g.map_size.x
	h=g.map_size.y
	if forced=="" and g.rules().get("vary_size",false) and kind!="chapel" and not g.encounter_rules().get("fixed_size",false):
		w+=rng.randi_range(-1,4)
		h+=rng.randi_range(0,3)
	g.map_size=Vector2i(w,h)
	cx=floori(w*.5)
	mid=clampi(floori(h*.5)+rng.randi_range(-2,2),5,h-6)
	g.landscape={"base":THEMES[kind][0],"cells":{},"kind":kind,"bridge_style":style}
	large_trees=[]
	large_rocks=[]
	g.landscape.large_rocks=large_rocks
	g.landscape.large_trees=large_trees
	skin=g.landscape.cells
	walls=g.terrain
	g.map_title=THEMES[kind][style+1]
	for x in w:
		walls[Vector2i(x,0)]="wall"
		walls[Vector2i(x,h-1)]="wall"
	for y in h:
		walls[Vector2i(0,y)]="wall"
		walls[Vector2i(w-1,y)]="wall"
	match kind:
		"desert":
			for i in range(3,w-3,5):
				rect(i,rng.randi_range(2,h-5),2,2,"rock")
				rect(i-1,rng.randi_range(2,h-4),4,1,"scree")
			scatter(["scree","boulder","crate" if style==0 else "rock"],w)
		"forest","wild":
			var center:=Vector2i(cx,rng.randi_range(4,h-5))
			for x in range(1,w-1):
				for y in range(1,h-1):
					var d:=Vector2i(x,y).distance_to(center)
					if style==0 and y<mid-2 and x%4==1:put(x,y,"tree")
					if style==1 and absi(y-mid-roundi(2*sin(x*.5)))<2:put(x,y,"road")
					if style==2 and absf(d-4)<0.7:put(x,y,"bank")
					if style==3 and d<2.3:put(x,y,"pit")
					if kind=="wild" and absf(d-5)<0.5 and y%2==0:put(x,y,"boulder")
			for i in 3:rect(rng.randi_range(3,w-6),rng.randi_range(2,h-3),rng.randi_range(2,4),1,"fallen trunk")
			scatter(["tree","tree","boulder","bank","tree"] if kind=="forest" else ["boulder","scree","tree","bank"],floori(w*h*.13))
		"farm","vineyard":
			var upper:=style%2==0
			var barn_y:=1 if upper else h-6
			rect(4+style,barn_y,6,5,"barn")
			rect(6+style,barn_y+(4 if upper else 0),2,1,"road")
			for x in range(cx, w-2,2):
				rect(x,2 if upper else mid+2,1,4,"vine" if kind=="vineyard" else "corn")
			for x in range(3,w-3):
				if x%6>1:put(x,mid+3 if upper else mid-3,"split rail")
			rect(cx-1,mid-2,2,1,"cart")
			if style>1:rect(cx+2,h-5 if upper else 2,1,4,"split rail")
			scatter(["mud","barrel","crate","tree","log pile"],14)
		"town":
			rect(1,mid-2,w-2,5,"road")
			for x in range(3,w-3,5):
				var depth:=rng.randi_range(3,mini(6,mid-2))
				var frontage:=rng.randi_range(3,4)
				rect(x,mid-2-depth,frontage,depth,"roof")
				var south_y:=mid+3+rng.randi_range(0,1)
				rect(x+style%2,south_y,rng.randi_range(3,4),mini(rng.randi_range(3,5),h-1-south_y),"roof")
			if style==1:rect(cx-1,1,3,h-2,"road")
			if style==2:rect(cx-3,mid-4,7,9,"flagstone")
			if style==3:rect(cx-2,2,5,5,"flagstone");put(cx,4,"well")
			rect(cx-2,mid-2,2,1,"cart")
			rect(cx+1,mid+2,2,1,"cart")
			scatter(["crate","barrel","mud","boulder"],15)
		"river":
			preload("res://river_crossings.gd").build(self)
		"pass","bog":
			var depth:String={"river":"water","pass":"chasm","bog":"water"}[kind]
			for y in range(1,h-1):
				var offset:=roundi(2*sin(y*.5+style))
				rect(cx-1+offset,y,2+style%2,1,depth)
				if kind=="bog":rect(cx-3+offset,y,2,1,"reed")
			rect(cx-4,mid,9,2,"shallow water" if style==0 and kind=="river" else "bridge")
			if style==1 or style==3:rect(cx-4,2,9,2,"bridge")
			if style==2:rect(cx-4,h-4,9,2,"bridge")
			scatter(["snowdrift","boulder","rock","scree"] if kind=="pass" else (["bog","reed","tree","water"] if kind=="bog" else ["tree","boulder","shallow water","fallen trunk"]),32)
		"cave":
			for x in range(1,w-1):
				var n:=rng.randi_range(1,3)
				rect(x,1,1,n,"rock")
				rect(x,h-n-1,1,n,"rock")
				if style==1 and x%5==0:rect(x,1,2,mid-1,"rock")
			if style==0:rect(cx-2,mid-4,4,3,"pit")
			if style==2:rect(cx,1,2,h-2,"rock");rect(cx,mid,2,3,"scree")
			if style==3:rect(cx-4,h-5,7,2,"rock")
			scatter(["rock","boulder","scree","scree"],28)
		"chapel":
			for x in [5,9,13]:
				for y in [3,7,11]:put(x,y,"post")
			rect(1,6,2,4,"bridge")
			put(2,2,"crate")
			scatter(["mud","broken plank"],14)
		_:
			var block:String="coffin" if kind=="crypt" else ("counter" if kind=="house" else "pew")
			for x in range(4,w-3,4+style%2):
				for y in [3,h-4]:
					if style==0:put(x,y,"post")
					elif style==1:rect(x,y,1,3,"masonry")
					elif style==2:rect(x,y-1,2,2,"masonry")
					else:rect(x,y,3,1,"masonry")
					put(x+1,y+1,block)
			if kind=="house":rect(cx-3,mid-1,6,4,"rug")
			if kind=="crypt":rect(cx-2,2,4,1,"grave")
			scatter(["broken plank" if kind=="house" else "scree",block,"post","bookcase" if kind=="house" else "boulder"],15)
	if forced=="":
		preload("res://barovia_battles.gd").dress(self,g.encounter_rules().get("layout",""))
		var theme=g.encounter_rules().get("delve_biome","")
		if theme!="":
			preload("res://delve/battlefields.gd").dress(self,g.encounter_rules())
			g.landscape.visual_theme=theme
			g.landscape.base=preload("res://delve/battlefields.gd").COLORS[preload("res://delve/battlefields.gd").BIOMES.find(theme)]
		if g.encounter_rules().get("fixed_size",false):g.map_title=g.encounter_rules().name+" • %d × %d"%[w,h]
	preload("res://indoor_rooms.gd").furnish(self,g.landscape.get("visual_theme",kind),g.encounter_rules().get("layout","") if forced=="" else "")
	preload("res://large_trees.gd").plant(self,g.landscape.get("visual_theme",kind))
	preload("res://large_rocks.gd").place(self,g.landscape.get("visual_theme",kind))
	# Preserve connected deployment zones and a wide passage for large enemies.
	var edge:=16 if forced=="" and g.module_encounter=="ambush" else w-5
	var width:=2
	for u in g.units:width=maxi(width,int(u.get("footprint",1)))
	for i in g.units.size():
		var j:int=i-g.heroes.size()
		if g.units[i].has("guest_key"):continue
		var pos:=Vector2i(2,7+i) if j<0 else Vector2i(edge-floori(j/4.0)*3,2+(j%4)*3)
		if forced!="":
			var rows=maxi(1,floori(float(h-2)/width))
			pos=Vector2i(2,mid-2+i) if j<0 else Vector2i(edge-floori(float(j)/rows)*width,1+(j%rows)*width)
		g.units[i].pos=pos
		var n:int=int(g.units[i].get("footprint",1))
		for x in range(pos.x,pos.x+maxi(width,n)):
			for y in range(mini(pos.y,mid),maxi(pos.y+n,mid+width)):clear_cell(x,y)
	var elbow:=clampi(mid+(3 if style==1 else -3),2,h-width-2)
	if style%2==0 or kind in ["river","pass","bog"]:elbow=mid
	var a:=floori(edge*.37)
	var b:=floori(edge*.72)
	for x in range(2,edge+width):
		var lane:=elbow if x>=a and x<b else mid
		for y in range(lane,lane+width):clear_cell(x,y)
	for corner in [a,b]:
		for x in range(corner,corner+width):
			for y in range(mini(mid,elbow),maxi(mid,elbow)+width):clear_cell(x,y)
	for t in (g.encounter_rules().get("targets",[]) if forced=="" else []):
		var lane:=elbow if t[0]>=a and t[0]<b else mid
		for y in range(mini(lane,t[1]),maxi(lane,t[1])+1):clear_cell(t[0],y)
	for i in g.units.size():
		if g.units[i].has("guest_key"):continue
		for p in g.footprint_cells(i,g.units[i].pos):clear_cell(p.x,p.y)
	preload("res://indoor_rooms.gd").doorways(self,g.landscape.get("visual_theme",kind))
func clear_cell(x:int,y:int):
	var p:=Vector2i(x,y)
	preload("res://large_trees.gd").clear(self,p)
	preload("res://large_rocks.gd").clear(self,p)
	if not walls.has(p):return
	if walls[p]=="river":put(x,y,"bridge")
	else:
		walls.erase(p)
		skin.erase(p)

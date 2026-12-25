extends RefCounted
# Fixed encounter footprints replace the old nearly universal 18 x 15 arena.
# Small homes remain small; wilderness set pieces and major halls gain space.
const MAPS={
"doru1":[[14,14],"chapel",""],"orphans0":[[16,14],"house",""],
"bones1":[[18,16],"house","storeroom"],"festival0":[[32,24],"town",""],
"bridge1":[[34,14],"river",""],"mage1":[[34,26],"pass",""],
"knights1":[[28,22],"keep","hall"],"skull0":[[28,18],"crypt","tombs"],
"skull1":[[28,18],"crypt","tombs"],"vats0":[[30,22],"house","winery"],
"vats1":[[30,22],"house","winery"],"ritual0":[[44,32],"wild","circle"],
"ritual1":[[44,32],"wild","circle"],"tree0":[[36,26],"wild","circle"],
"huts0":[[38,28],"bog",""],"huts1":[[38,28],"bog",""],
"abbot0":[[28,24],"keep","hall"],"prisoners0":[[30,22],"cave",""],
"prisoners1":[[30,22],"cave",""],"flame0":[[36,14],"pass",""],
"flame1":[[36,14],"pass",""],"roc1":[[48,22],"pass",""],
"lich1":[[36,28],"keep","temple"],"heart0":[[24,28],"keep","temple"],
"rahadin0":[[32,20],"keep","hall"],"final0":[[34,24],"keep","hall"],
"crypt_guard":[[22,18],"crypt","tombs"],"room_K15":[[32,18],"keep","hall"],
"room_K76":[[28,18],"crypt","tombs"],"room_K84":[[36,24],"crypt","tombs"],
"room_K87":[[24,16],"crypt","tombs"],"room_W14":[[28,20],"house","winery"]}
const GROUPS={
"festival0":["Izek Strazni","Guard","Guard","Guard","Guard"],
"knights1":["Revenant","Revenant","Phantom Warrior","Phantom Warrior"],
"vats0":["Druid","Vine Blight","Vine Blight","Needle Blight","Needle Blight","Twig Blight"],
"vats1":["Druid","Druid","Twig Blight","Twig Blight","Needle Blight","Vine Blight"],
"ritual0":["Druid","Druid","Berserker","Berserker","Needle Blight","Needle Blight"],
"ritual1":["Wintersplinter","Druid","Vine Blight","Vine Blight","Needle Blight"],
"tree0":["Vine Blight","Vine Blight","Needle Blight","Needle Blight","Twig Blight"],
"huts1":["Baba Lysaga","Scarecrow","Scarecrow","Scarecrow"],
"prisoners0":["Kiril","Werewolf","Werewolf","Dire Wolf","Wolf"],
"prisoners1":["Dire Wolf","Dire Wolf","Werewolf","Werewolf"],
"lich1":["Exethanter","Flameskull","Flameskull","Animated Armor"],
"skull0":["Wight","Wight","Skeleton","Skeleton","Vampire Spawn"]}
static func install(m):
	for key in MAPS:
		if not m.encounters.has(key):continue
		var spec=MAPS[key]
		# Explicit room tile maps retain their authored objectives and spawn positions.
		if m.encounters[key].has("tiles") or m.get("encounter_options",{}).get(key,{}).has("tiles"):continue
		m.encounters[key].merge({"size":spec[0],"biome":spec[1],"layout":spec[2],"fixed_size":true},true)
	for key in GROUPS:
		if m.encounters.has(key):m.encounters[key].monsters=GROUPS[key].duplicate()
static func dress(f,key):
	if key=="":return
	# Rebuild only the interior dressing; generator will reconnect every spawn.
	f.walls.clear();f.skin.clear()
	for x in f.w:
		f.walls[Vector2i(x,0)]="wall";f.walls[Vector2i(x,f.h-1)]="wall"
	for y in f.h:
		f.walls[Vector2i(0,y)]="wall";f.walls[Vector2i(f.w-1,y)]="wall"
	match key:
		"circle":
			for i in 16:
				var a=i*TAU/16
				f.put(f.cx+roundi(cos(a)*f.w*.29),f.mid+roundi(sin(a)*f.h*.32),"post" if i%2==0 else "boulder")
			f.rect(f.cx-1,f.mid-3,3,2,"altar")
			f.scatter(["tree","vine","scree"],28)
		"hall":
			f.rect(3,f.mid-1,f.w-6,3,"rug")
			for x in range(6,f.w-5,6):
				for y in [f.mid-5,f.mid+4]:
					f.put(x,y,"table");f.put(x+1,y,"table")
					f.put(x,2,"post");f.put(x,f.h-3,"post")
		"winery","storeroom":
			for x in range(5,f.w-5,5):
				for y in range(3,f.h-3,5):
					f.put(x,y,"barrel" if key=="winery" else "crate")
					f.put(x+1,y,"barrel" if key=="winery" else "coffin")
			f.rect(f.cx-2,3,4,1,"counter")
		"temple":
			for x in range(6,f.w-5,6):
				for y in range(4,f.h-3,6):f.put(x,y,"post")
			f.rect(f.w-7,f.mid-2,3,2,"altar")
			f.scatter(["bookcase","masonry","scree"],14)
		"tombs":
			for x in range(5,f.w-4,5):
				for y in range(3,f.h-2,5):
					f.put(x,y,"coffin");f.put(x+1,y,"grave")

static func adapt(g,e):
	if g.campaign.get("module","")!="strahd" or g.module_encounter!="final0":return
	var tomb=g.campaign.get("fate",["","","","",""])[4] in ["K84","K85","K86","K87","K88"]
	e.size=[28,22] if tomb else [34,24]
	e.biome="crypt" if tomb else "keep"
	e.layout="tombs" if tomb else "hall"

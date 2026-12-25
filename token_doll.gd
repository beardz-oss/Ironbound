extends RefCounted
# Layered pixel portrait recipes: compact save data, cached textures, no RNG
# during rendering and no coupling to combat/random-encounter rolls.
const Adjust=preload("res://portrait_adjust.gd")
const Portrait=preload("res://portrait_renderer.gd")
const PREFIX="Doll|"
const HERITAGES=["Human","Elf","Dwarf","Halfling","Gnome","Orc","Goliath","Tiefling","Aasimar","Dragonborn","Tabaxi","Minotaur","Gearforged","Mushroomfolk","Erina"]
const STYLES={
"features":["Rugged","Soft"],"height":["Short","Average","Tall"],"build":["Slender","Average","Broad"],
"face":["Oval","Round","Angular","Square"],"eyes":["Almond","Round","Narrow","Heavy-lidded"],
"brows":["Soft","Straight","Arched","Heavy"],"nose":["Small","Broad","Long","Feline","Draconic","Bovine"],
"mouth":["Neutral","Smile","Stern"],"ears":["Round","Pointed","Long","Feline"],
"hair":["None","Cropped","Swept","Long","Braids","Curls","Mohawk","Topknot","Receding","Mushroom cap","Spines","Pixie","Bob","Low ponytail","High ponytail","Dreadlocks","Loc bun","Twin braids"],
"beard":["None","Stubble","Moustache","Goatee","Full","Braided","Forked","Handlebar","Wizard","Pencil moustache","Chevron","Horseshoe","Walrus","Van Dyke","Mutton chops","Short boxed","Chin braid"],
"headwear":["None","Hood","Helmet","Circlet","Wizard hat","Wide-brim hat","Bandana","Crown","Open helm","Nasal helm","Sallet","Leather cap","Turban","Feather cap","Laurel","Tiara"],
"horns":["None","Curved","Swept","Antlers"],"outfit":["Tunic","Leather","Plate","Robes","Furs","Wraps"],
"gear":["None","Sword","Axe","Staff","Bow","Rapier","Lute"],
"jewelry":["None","Earrings","Nose ring","Pendant","Glasses","Eyepatch","Monocle","Round spectacles","Square spectacles","Goggles","Left eyepatch","Right eyepatch","Hoop earrings","Stud earrings"],
"markings":["None","Freckles","Scar","Cheek scar","Brow scar","War paint","Stripes","Rivets","Scales"],"age":["Youthful","Adult","Weathered"]}
const COLORS={"skin":"b67d58","eyes_color":"559f9a","hair_color":"302522","beard_color":"302522","cloth":"355e6d","metal":"b9c3c8","accent":"dab869","background":"203443"}
const SKINS=["f1c9a5","d9a77e","b77c56","905b41","623e31","3e2b28"]
const HAIRS=["211c22","483027","8e5730","d0ad61","ded5c2","9a432f","647080"]
const IRIS=["5e4132","679092","65986d","d0ac53","8b74b9","bd5e42"]
const CLOTH=["355e6d","694151","3b6657","62507c","854633","41495d","867044"]
static var cache={}
static func family(race):
	var key=race.to_lower()
	for special in ["Gearforged","Mushroomfolk","Erina"]:
		if key.contains(special.to_lower()):return special
	if key.contains("drow"):return "Elf"
	if key.contains("satarre"):return "Dragonborn"
	if key.contains("cat") or key.contains("tabaxi"):return "Tabaxi"
	if key.contains("minotaur"):return "Minotaur"
	if key.contains("kobold") or key.contains("dragonborn"):return "Dragonborn"
	if key.contains("derro"):return "Dwarf"
	if key.contains("troll"):return "Orc"
	if key.contains("alseid"):return "Elf"
	for h in HERITAGES:
		if key.contains(h.to_lower()):return h
	return "Human"
static func class_style(job):
	return {"Fighter":["Helmet","Plate","Sword"],"Paladin":["Circlet","Plate","Sword"],"Barbarian":["None","Furs","Axe"],"Cleric":["Circlet","Plate","Staff"],"Rogue":["Hood","Leather","Rapier"],"Ranger":["Hood","Leather","Bow"],"Wizard":["Wizard hat","Robes","Staff"],"Sorcerer":["Circlet","Robes","Staff"],"Warlock":["Hood","Robes","Staff"],"Bard":["Wide-brim hat","Tunic","Lute"],"Druid":["None","Furs","Staff"],"Monk":["Bandana","Wraps","None"]}.get(job,["None","Tunic","None"])
static func base(race,job):
	var d={"version":2,"heritage":family(race),"adjustments":{},"headwear_fit":"Fitted","tuck_hair":true}
	for key in STYLES:d[key]=STYLES[key][0]
	d.merge(COLORS,true);d.height="Average";d.build="Average";d.age="Adult";d.hair="Swept"
	var c=class_style(job);d.headwear=c[0];d.outfit=c[1];d.gear=c[2]
	match d.heritage:
		"Dwarf":d.height="Short";d.build="Broad";d.face="Square";d.beard="Braided"
		"Elf":d.height="Tall";d.build="Slender";d.ears="Pointed"
		"Halfling":d.height="Short";d.face="Round"
		"Gnome":d.height="Short";d.ears="Long";d.nose="Long"
		"Orc":d.build="Broad";d.face="Square";d.skin="7a8e64";d.ears="Pointed"
		"Goliath":d.height="Tall";d.build="Broad";d.skin="a8aaa5";d.markings="War paint"
		"Tiefling":d.skin="ac6c72";d.horns="Curved";d.ears="Pointed"
		"Aasimar":d.eyes_color="e9cb71"
		"Dragonborn":d.skin="9d7350";d.nose="Draconic";d.horns="Swept";d.hair="None";d.ears="Pointed"
		"Tabaxi":d.skin="bf884e";d.nose="Feline";d.ears="Feline";d.markings="Stripes";d.hair="Cropped"
		"Minotaur":d.build="Broad";d.height="Tall";d.nose="Bovine";d.horns="Curved";d.skin="7a5541"
		"Gearforged":d.skin="b6a180";d.hair="None";d.markings="Rivets";d.face="Square"
		"Mushroomfolk":d.skin="c5c0a1";d.hair="Mushroom cap";d.hair_color="966e8b";d.headwear="None"
		"Erina":d.height="Short";d.skin="bba187";d.hair="Spines";d.hair_color="705141";d.nose="Bovine";d.headwear="None"
	var source=race.to_lower()
	if source.contains("drow"):d.skin="77718c";d.hair_color="deddea"
	if source.contains("derro"):d.skin="bbc0ca"
	if source.contains("alseid"):d.horns="Antlers"
	if source.contains("darakhul"):d.skin="a2a395";d.age="Weathered"
	if source.contains("shade"):d.skin="6a7586"
	if source.contains("satarre"):d.skin="494b53";d.markings="Scales"
	if source.contains("kobold") or (source.contains("gearforged") and (source.contains("dwarf") or source.contains("gnome"))):d.height="Short"
	return d
static func pick(rng,a):return a[rng.randi_range(0,a.size()-1)]
static func randomize_look(race,job,rng=null):
	if rng==null:rng=RandomNumberGenerator.new();rng.randomize()
	var d=base(race,job)
	d.features=pick(rng,STYLES.features);d.face=pick(rng,STYLES.face);d.eyes=pick(rng,STYLES.eyes);d.brows=pick(rng,STYLES.brows);d.mouth=pick(rng,STYLES.mouth)
	d.age=pick(rng,STYLES.age);d.jewelry=pick(rng,STYLES.jewelry)
	if d.heritage in ["Human","Elf","Dwarf","Halfling","Gnome","Aasimar"] and not ["drow","derro","darakhul","shade"].any(func(word):return race.to_lower().contains(word)):d.skin=pick(rng,SKINS)
	d.eyes_color=pick(rng,IRIS);d.hair_color=pick(rng,HAIRS);d.beard_color=d.hair_color;d.cloth=pick(rng,CLOTH)
	if d.heritage not in ["Dragonborn","Minotaur","Gearforged","Mushroomfolk","Erina"]:d.hair=pick(rng,STYLES.hair.filter(func(style):return style not in ["Mushroom cap","Spines"]))
	d.beard=pick(rng,["None","None"]+STYLES.beard.slice(1) if d.heritage not in ["Tabaxi","Dragonborn"] else ["None","None","Goatee"])
	if d.heritage in ["Gearforged","Mushroomfolk","Erina"] or d.features=="Soft":d.beard="None"
	if rng.randf()<.35:d.headwear="None"
	return d
static func normalize(raw):
	var d=base(str(raw.get("heritage","Human")),"Fighter")
	for key in STYLES:
		if raw.get(key,"") in STYLES[key]:d[key]=raw[key]
	for key in COLORS:
		var value=str(raw.get(key,COLORS[key])).trim_prefix("#")
		d[key]=Color.from_string(value,Color(COLORS[key])).to_html(false) if value.length() in [6,8] else COLORS[key]
	d.adjustments=Adjust.normalize(raw.get("adjustments",{}))
	d.headwear_fit="Original" if raw.get("headwear_fit","")=="Original" else "Fitted"
	d.tuck_hair=raw.get("tuck_hair",true)!=false
	return d
static func encode(d):return PREFIX+JSON.stringify(normalize(d))
static func decode(key):
	if not key.begins_with(PREFIX):return {}
	var parser=JSON.new()
	if parser.parse(key.trim_prefix(PREFIX))!=OK or not parser.data is Dictionary:return {}
	return normalize(parser.data)
static func texture(key):
	if cache.has(key):return cache[key]
	var d=decode(key)
	if d.is_empty():return null
	var image=Portrait.render(d,layer_strings(d))
	if image==null:return null
	var tex=ImageTexture.create_from_image(image)
	if cache.size()>=64:cache.erase(cache.keys()[0])
	cache[key]=tex
	return tex
static func path(shape,fill,stroke="#33302d",width=1.0):return '<path d="%s" fill="%s" stroke="%s" stroke-width="%s" stroke-linejoin="round" stroke-linecap="round"/>'%[shape,fill,stroke,width]
static func ellipse(x,y,rx,ry,fill,stroke="none",width=2):return '<ellipse cx="%s" cy="%s" rx="%s" ry="%s" fill="%s" stroke="%s" stroke-width="%s"/>'%[x,y,rx,ry,fill,stroke,width]
static func svg(d):
	var skin="#"+d.skin;var hair="#"+d.hair_color;var beard="#"+d.beard_color;var cloth="#"+d.cloth;var metal="#"+d.metal;var gold="#"+d.accent
	var darkskin="#"+Color(skin).darkened(.26).to_html(false);var light="#"+Color(skin).lightened(.2).to_html(false)
	var s='<svg xmlns="http://www.w3.org/2000/svg" width="256" height="256" viewBox="0 0 256 256"><defs><clipPath id="disc"><circle cx="128" cy="128" r="119"/></clipPath>'
	for spec in [["skin",light,skin,darkskin],["hair",Color(hair).lightened(.18).to_html(false),hair,Color(hair).darkened(.3).to_html(false)],["beard",Color(beard).lightened(.14).to_html(false),beard,Color(beard).darkened(.3).to_html(false)],["cloth",Color(cloth).lightened(.18).to_html(false),cloth,Color(cloth).darkened(.38).to_html(false)],["metal","e9ece7",d.metal,"596574"]]:
		s+='<linearGradient id="%s" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#%s"/><stop offset=".45" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></linearGradient>'%[spec[0],str(spec[1]).trim_prefix("#"),str(spec[2]).trim_prefix("#"),str(spec[3]).trim_prefix("#")]
	s+='</defs>'+ellipse(128,128,125,125,"#101b23",gold,3)+ellipse(128,128,119,119,"#"+d.background)+ '<g clip-path="url(#disc)">'
	s+=ellipse(116,94,90,92,"#"+Color(d.background).lightened(.13).to_html(false))+path("M20 230 Q128 167 236 230 L236 260 L20 260 Z","#14242b","none")
	var sy={"Short":.88,"Average":1.0,"Tall":1.08}[d.height];var sx={"Slender":.88,"Average":1.0,"Broad":1.12}[d.build]
	s+='<g transform="translate(128 235) scale(%s %s) translate(-128 -235)">'%[sx,sy]
	s+="<!--BODY-->"
	# Equipment behind the shoulders.
	match d.gear:
		"Rapier":s+=path("M64 202 L77 41 L80 33 L82 42 L72 202 Z","url(#metal)")+path("M62 166 Q98 166 74 193 M53 171 L86 176","none",gold,4)
		"Sword":s+=path("M56 202 L71 53 L77 37 L83 54 L68 203 Z","url(#metal)")+path("M49 172 L85 176",gold,"#17232b",5)
		"Axe":s+=path("M62 211 L76 55","none","#6e4932",10)+path("M73 60 Q24 45 35 98 Q59 91 72 82 L91 95 L100 64 Z","url(#metal)")
		"Staff":s+=path("M192 225 L185 54 Q169 32 188 27 Q213 28 199 51","none","#80603e",9)+ellipse(188,41,8,12,gold)
		"Bow":s+=path("M48 209 Q5 116 57 41","none","#a2774c",7)+path("M48 209 L57 41","none","#d4c1a0",1)
		"Lute":s+=ellipse(194,177,27,39,"#b77745","#17232b",3)+path("M188 160 L198 59 L211 60 L203 163 Z","#765036")+ellipse(195,177,9,12,"#342728")
	s+="<!--CLOTHING-->"
	# Hair behind the face and layered clothing.
	if false:s+=path("M79 89 Q68 42 128 44 Q187 43 180 91 L193 203 L65 203 Z","url(#hair)")
	s+=path("M103 166 L153 166 L156 190 Q204 193 225 234 L225 269 L31 269 L31 234 Q51 194 99 190 Z","url(#cloth)")
	s+=path("M108 157 L148 157 L153 196 Q127 215 103 196 Z","url(#skin)")
	match d.outfit:
		"Plate":
			s+=path("M54 202 L97 189 L111 210 L145 210 L159 189 L202 202 L219 233 L174 239 L169 260 L86 260 L80 239 L37 233 Z","url(#metal)")
			s+=path("M91 221 L128 231 L165 221 M128 231 L128 258","none","#69777d",3)
		"Leather":s+=path("M89 191 L108 212 L118 256 L69 258 L65 210 Z","#765139")+path("M167 191 L148 212 L138 256 L187 258 L191 210 Z","#765139")
		"Robes":s+=path("M88 190 L128 236 L169 190 L182 207 L143 266 L107 266 L73 207 Z","url(#cloth)")+path("M87 193 L128 238 L168 193","none",gold,3)
		"Furs":
			for x in range(50,210,13):s+=ellipse(x,205+abs(x-128)*.15,12,17,"#78665a","#28303a",2)
		"Wraps":
			for y in range(207,270,14):s+=path("M52 %d L195 %d"%[y+15,y],"none","#d4c2a4",9)
	s+=path("M81 206 L167 255","none",gold if d.outfit=="Plate" else "#302c2c",7)
	s+=ellipse(126,230,8,9,gold,"#23303a",2)+ellipse(126,229,3,4,"#"+d.eyes_color)
	s+="<!--EARS-->"
	# Distinct ear and horn silhouettes.
	match d.ears:
		"Pointed":s+=path("M88 112 L54 77 L67 126 L88 137 Z",skin)+path("M168 112 L202 77 L189 126 L168 137 Z",skin)
		"Long":s+=ellipse(75,114,17,24,skin,"#263039",2)+ellipse(181,114,17,24,skin,"#263039",2)
		"Feline":s+=path("M85 87 L72 39 L111 65 Z",skin)+path("M171 87 L184 39 L145 65 Z",skin)+path("M87 74 L80 51 L102 68 Z",darkskin,"none")+path("M169 74 L176 51 L154 68 Z",darkskin,"none")
		_:s+=ellipse(82,119,10,17,skin,"#263039",2)+ellipse(174,119,10,17,skin,"#263039",2)
	s+="<!--HORNS-->"
	if d.horns!="None":
		var horn="M91 75 Q42 38 73 17 Q61 46 106 56 Z" if d.horns=="Curved" else "M91 78 Q58 48 65 12 L107 60 Z"
		if d.horns=="Antlers":horn="M93 79 L78 28 L65 13 M80 38 L98 20 M77 28 L57 30"
		s+=path(horn,"none" if d.horns=="Antlers" else "#c5ab88","#9c8163",5)
		s+='<g transform="translate(256 0) scale(-1 1)">'+path(horn,"none" if d.horns=="Antlers" else "#c5ab88","#9c8163",5)+'</g>'
	s+="<!--FACE-->"
	var face={"Oval":"M86 91 Q84 54 128 53 Q172 54 170 91 L168 137 Q161 175 128 184 Q95 175 88 137 Z","Round":"M82 92 Q80 50 128 52 Q177 51 174 92 L175 137 Q169 177 128 180 Q87 177 81 137 Z","Angular":"M88 91 L93 66 L128 52 L163 66 L169 91 L168 130 L151 161 L128 181 L105 161 L88 130 Z","Square":"M84 91 Q84 54 128 53 Q172 54 172 91 L170 148 L151 177 L105 177 L86 148 Z"}[d.face]
	s+=path(face,"url(#skin)")
	s+=path("M91 134 Q98 148 109 149 M165 134 Q158 148 147 149","none",darkskin,3)
	# Eyes: whites, colored irises, pupils, highlights and editable brow shapes.
	var ry={"Almond":6,"Round":8,"Narrow":3.5,"Heavy-lidded":5}[d.eyes]
	for x in [106,150]:
		s+=ellipse(x,114,11,ry,"#f1e5cf","#283039",2)+ellipse(x,114,4.5,ry*.85,"#"+d.eyes_color)+ellipse(x,114,2,ry*.7,"#17242b")+ellipse(x-1,112,1.2,1.4,"#fff5df")
		var tilt={"Soft":0,"Straight":-1,"Arched":-4,"Heavy":2}[d.brows]
		s+=path("M%d 102 Q%d %d %d 102"%[x-12,x,98+tilt,x+10],"none",hair,5 if d.brows=="Heavy" else 3)
	match d.nose:
		"Feline","Bovine":
			s+=ellipse(118,146,17,13,light)+ellipse(138,146,17,13,light)+path("M119 136 Q128 132 137 136 L128 144 Z","#593f3d")
			if d.nose=="Feline":
				for y in [144,150,156]:s+=path("M107 %d L79 %d M149 %d L177 %d"%[y,y-4,y,y-4],"none","#50443f",1)
		"Draconic":s+=path("M109 122 L147 122 L154 148 L142 158 L114 158 L102 148 Z",light)+ellipse(116,141,3,2,darkskin)+ellipse(140,141,3,2,darkskin)
		_:s+=path({"Small":"M126 119 L122 138 Q128 143 134 138","Broad":"M125 119 L116 138 Q127 146 140 138","Long":"M126 116 L122 145 L136 140"}[d.nose],"none",darkskin,2.5)
	var mouth={"Neutral":"M117 158 Q128 160 139 158","Smile":"M115 155 Q128 167 141 155","Stern":"M117 161 Q128 155 139 161"}[d.mouth]
	s+=path(mouth,"none","#69473f",2)
	if d.heritage=="Orc":s+=path("M110 161 L108 147 L119 161 Z", "#f0dec1")+path("M146 161 L148 147 L137 161 Z","#f0dec1")
	if d.age=="Youthful":s+=ellipse(100,139,7,3,"#"+Color(skin).lerp(Color("#d28c81"),.3).to_html(false))+ellipse(156,139,7,3,"#"+Color(skin).lerp(Color("#d28c81"),.3).to_html(false))
	if d.age=="Weathered":s+=path("M91 120 L99 123 M157 123 L165 120 M108 92 Q128 87 148 92 M113 148 L110 158 M143 148 L146 158","none",darkskin,1.5)
	s+="<!--BEARD-->"
	# Facial hair layers, kept separate from scalp hair.
	match d.beard:
		"Stubble":
			for y in [162,168,174]:
				for x in range(109,149,6):s+=ellipse(x,y,1,1.4,beard)
		"Moustache":s+=path("M128 147 Q112 141 103 155 Q117 158 128 151 Q140 160 154 151 Q141 142 128 147 Z","url(#beard)")
		"Goatee":s+=path("M117 165 L139 165 L136 191 L128 198 L119 185 Z","url(#beard)")
		"Full","Braided","Forked":
			s+=path("M88 132 Q99 151 109 148 L117 157 L139 157 L148 148 Q160 150 169 132 L162 175 L144 202 L128 213 L110 202 L94 175 Z","url(#beard)")
			for x in [105,116,128,140,151]:s+=path("M%d 168 Q%d 185 %d 197"%[x,x-3,128+(x-128)*.5],"none","#"+Color(beard).lightened(.18).to_html(false),1.5)
			if d.beard=="Braided":
				for y in [177,187,197]:s+=path("M117 %d Q128 %d 139 %d"%[y,y+9,y],"none",gold,2)
			if d.beard=="Forked":s+=path("M127 181 L118 212 L128 222 L138 211 Z",skin,"none")
	s+="<!--HAIR-->"
	# Scalp hair is layered over the forehead but under headwear.
	match d.hair:
		"Cropped":s+=path("M84 98 L83 79 Q92 48 128 49 Q166 48 174 80 L171 98 L157 73 L104 76 Z","url(#hair)")
		"Swept":s+=path("M83 102 Q74 62 108 48 Q140 38 173 70 L175 100 L158 75 Q126 91 94 82 Z","url(#hair)")+path("M96 71 Q125 76 151 58","none","#"+Color(hair).lightened(.3).to_html(false),2)
		"Long","Braids":
			s+=path("M80 112 L80 78 Q88 44 128 47 Q170 43 178 79 L177 179 L160 189 L162 92 Q136 83 128 64 Q119 84 94 91 L96 189 L77 179 Z","url(#hair)")
			if d.hair=="Braids":
				for y in range(108,181,12):s+=path("M79 %d L94 %d M163 %d L177 %d"%[y,y+7,y+7,y],"none","#"+Color(hair).lightened(.28).to_html(false),2)
		"Curls":
			for x in range(86,177,14):s+=ellipse(x,65+abs(x-128)*.2,13,14,"url(#hair)","#263039",2)
		"Mohawk":s+=path("M116 78 L109 49 L119 24 L130 37 L140 26 L147 48 L140 79 Z","url(#hair)")
		"Mushroom cap":
			s+=path("M56 80 Q65 24 128 24 Q191 24 200 80 Q128 105 56 80 Z","url(#hair)")
			for x in [83,110,148,175]:s+=ellipse(x,52+absi(x-128)*.15,8,5,light)
			s+=path("M64 82 Q128 100 192 82","none",light,3)
		"Spines":
			for x in range(74,183,12):s+=path("M%d 88 L%d %d L%d 87 Z"%[x-8,x-12,28+abs(x-128)*.7,x+9],"url(#hair)")
		"Topknot":s+=path("M84 89 Q83 48 128 48 Q173 48 172 89 L155 69 L101 69 Z","url(#hair)")+ellipse(128,38,19,17,"url(#hair)","#263039",2)
	s+="<!--WEARABLES-->"
	# Wearable silhouettes remain editable regardless of class.
	match d.headwear:
		"Hood":s+=path("M64 180 L67 88 Q71 36 128 30 Q187 37 189 88 L193 180 L165 168 L172 99 Q155 62 128 56 Q100 62 84 99 L91 167 Z","url(#cloth)")+path("M76 161 L77 92 Q91 53 128 45 Q165 53 180 92 L181 161","none",gold,2)
		"Helmet":s+=path("M77 103 L79 71 Q87 36 128 36 Q169 36 177 71 L179 103 L163 94 L157 72 L99 72 L93 94 Z","url(#metal)")+path("M124 39 L132 39 L135 103 L128 113 L121 103 Z",metal)+path("M81 99 L95 102 L94 144 L81 130 Z","url(#metal)")+path("M175 99 L161 102 L162 144 L175 130 Z","url(#metal)")
		"Circlet":s+=path("M84 82 Q128 65 172 82 L170 91 Q128 76 86 91 Z",gold)+path("M128 72 L137 83 L128 95 L119 83 Z","#"+d.eyes_color)
		"Wizard hat":s+=path("M65 83 L103 24 L151 13 L143 39 L178 82 Z","url(#cloth)")+path("M47 86 Q128 61 207 86 Q128 106 47 86 Z","url(#cloth)")+path("M84 68 Q128 59 169 70","none",gold,5)
		"Wide-brim hat":s+=path("M85 67 L88 35 L163 35 L174 70 Z","url(#cloth)")+path("M43 78 Q58 61 83 67 Q128 75 173 67 L211 57 Q213 88 175 91 L77 89 Z","url(#cloth)")+path("M95 62 L162 62","none",gold,6)+path("M169 61 Q178 14 192 20 Q195 44 169 61 Z","#ede2c7")
		"Bandana":s+=path("M82 80 Q128 66 174 80 L173 94 Q128 80 83 94 Z","url(#cloth)")+path("M173 86 L191 93 L185 125 L175 101 Z","url(#cloth)")
		"Crown":s+=path("M86 85 L78 48 L102 63 L128 38 L151 63 L179 48 L170 85 Z",gold)+ellipse(128,65,5,8,"#"+d.eyes_color)
	s+="<!--MARKINGS-->"
	# Small finishing details remain independent of hair and equipment.
	match d.markings:
		"Freckles":
			for x in [96,102,109,147,154,160]:s+=ellipse(x,131+(x%3)*2,1.3,1.3,darkskin)
		"Scar":s+=path("M147 94 L153 135 M147 101 L153 99 M149 112 L155 110 M151 125 L157 123","none",light,2)
		"Cheek scar":s+=path("M149 132 L162 149 M150 135 L155 133 M156 142 L161 140","none",light,1.5)
		"Brow scar":s+=path("M102 92 L108 118","none",light,2)
		"War paint":s+=path("M91 125 L112 131 M146 131 L166 125 M128 91 L128 107","none",cloth,6)
		"Rivets":
			s+=path("M99 87 L99 146 L114 163 M157 87 L157 146 L142 163 M112 88 L144 88","none",darkskin,2)
			for pos in [Vector2(96,92),Vector2(160,92),Vector2(100,145),Vector2(156,145)]:s+=ellipse(pos.x,pos.y,3,3,gold,"#323e49",1)
		"Scales":
			for y in [91,137,145]:
				for x in [96,104,152,160]:s+=path("M%d %d l4 4 l4 -4"%[x,y],"none",darkskin,1.5)
		"Stripes":s+=path("M93 96 L105 98 M151 98 L163 96 M88 130 L101 136 M168 130 L155 136 M116 82 L122 92 M140 82 L134 92","none",darkskin,4)
	s+="<!--JEWELRY-->"
	match d.jewelry:
		"Earrings":s+=ellipse(77,137,5,7,"none",gold,3)+ellipse(179,137,5,7,"none",gold,3)
		"Nose ring":s+=ellipse(128,145,5,6,"none",gold,2)
		"Pendant":s+=path("M101 196 L128 218 L155 196","none",gold,2)+path("M128 211 L135 222 L128 234 L121 222 Z",gold)
		"Glasses":s+=ellipse(105,115,15,12,"none",gold,2)+ellipse(151,115,15,12,"none",gold,2)+path("M120 114 L136 114","none",gold,2)
		"Eyepatch":s+=path("M83 98 L173 128","none","#222c36",4)+path("M93 108 Q105 102 119 109 L116 123 Q103 131 94 121 Z","#26303a")
	s+='<!--END--></g></g>'+ellipse(128,128,120,120,"none",gold,3)+ellipse(128,128,115,115,"none","#e7d6ae",.7)+'</svg>'
	return s

static func layer_strings(d):
	var drawing=svg(d)
	var prolog=drawing.substr(0,drawing.find("</defs>")+7)
	var names=["BODY","CLOTHING","EARS","HORNS","FACE","BEARD","HAIR","WEARABLES","MARKINGS","JEWELRY","END"]
	var result={}
	for i in names.size()-1:
		var begin=drawing.find("<!--"+names[i]+"-->")+names[i].length()+7
		var end=drawing.find("<!--"+names[i+1]+"-->")
		result[names[i]]=prolog+drawing.substr(begin,end-begin)+"</svg>"
	var detail_begin=drawing.find("<!--MARKINGS-->")+15
	result.DETAILS=prolog+drawing.substr(detail_begin,drawing.find("<!--END-->")-detail_begin)+"</svg>"
	return result

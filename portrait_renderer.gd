extends RefCounted
# Original grayscale production art, tinted and composed locally. No network,
# random numbers, or gameplay state is used while building a portrait.
const Adjust=preload("res://portrait_adjust.gd")
const HAIR_EXTRA=preload("res://tokens/portraits/hair_extra.png")
const GEAR_EXTRA=preload("res://tokens/portraits/gear_extra.png")
const FACES=preload("res://tokens/portraits/faces.png")
const GEAR=preload("res://tokens/portraits/gear.png")
const HAIR=preload("res://tokens/portraits/hair.png")
const FAMILIES=["Human","Elf","Dwarf","Halfling","Gnome","Orc","Goliath","Tiefling","Aasimar","Dragonborn","Tabaxi","Minotaur","Gearforged","Mushroomfolk","Erina"]
const HAIRS={"Cropped":0,"Swept":1,"Long":2,"Braids":3,"Curls":4,"Mohawk":5,"Topknot":6,"Receding":7}
const BEARDS={"Stubble":8,"Moustache":9,"Goatee":10,"Full":11,"Braided":12,"Forked":13,"Handlebar":14,"Wizard":15}
const EYES=[
		[Vector2(.40,.41),Vector2(.73,.40)], [Vector2(.43,.41),Vector2(.75,.41)],
		[Vector2(.39,.41),Vector2(.75,.41)], [Vector2(.40,.42),Vector2(.72,.41)],
		[Vector2(.43,.44),Vector2(.72,.43)], [Vector2(.44,.37),Vector2(.76,.36)],
		[Vector2(.43,.35),Vector2(.75,.35)], [Vector2(.46,.40),Vector2(.78,.41)],
		[Vector2(.38,.39),Vector2(.70,.39)], [Vector2(.30,.39),Vector2(.83,.32)],
		[Vector2(.36,.49),Vector2(.75,.48)], [Vector2(.40,.39),Vector2(.74,.39)],
		[Vector2(.38,.39),Vector2(.73,.40)], [Vector2(.43,.44),Vector2(.76,.42)],
		[Vector2(.45,.43),Vector2(.82,.42)], [Vector2(.40,.40),Vector2(.72,.39)]]
const MOUTHS=[Vector2(.59,.70),Vector2(.59,.70),Vector2(.60,.66),Vector2(.60,.68),Vector2(.61,.70),Vector2(.59,.70),Vector2(.60,.66),Vector2(.62,.70),Vector2(.59,.70),Vector2(.66,.75),Vector2(.60,.79),Vector2(.64,.75),Vector2(.59,.70),Vector2(.60,.72),Vector2(.68,.76),Vector2(.60,.70)]
const EXTRA_HAIR={"Pixie":0,"Bob":1,"Low ponytail":2,"High ponytail":3,"Dreadlocks":4,"Loc bun":5,"Twin braids":6}
const EXTRA_BEARD={"Pencil moustache":8,"Chevron":9,"Horseshoe":10,"Walrus":11,"Van Dyke":12,"Mutton chops":13,"Short boxed":14,"Chin braid":15}
const EXTRA_HATS={"Open helm":0,"Nasal helm":1,"Sallet":2,"Leather cap":3,"Turban":4,"Feather cap":5,"Laurel":6,"Tiara":7}
const EXTRA_JEWELRY={"Monocle":8,"Round spectacles":9,"Square spectacles":10,"Goggles":11,"Left eyepatch":12,"Right eyepatch":13,"Hoop earrings":14,"Stud earrings":15}
const ORDER=["gear","outfit","face","markings","jewelry","beard","hair","horns","headwear"]
static var parts_cache={}
static var cells={}
static var sources={}

static func cell(atlas,index):
	var key=str(atlas)+"/"+str(index)
	if cells.has(key):return cells[key]
	if not sources.has(atlas):sources[atlas]={"face":FACES,"hair":HAIR,"gear":GEAR,"hair_extra":HAIR_EXTRA,"gear_extra":GEAR_EXTRA}[atlas].get_image()
	var source=sources[atlas]
	var columns=[0,source.get_width()/4,source.get_width()/2,source.get_width()*3/4,source.get_width()]
	var rows=[0,source.get_height()/4,source.get_height()/2,source.get_height()*3/4,source.get_height()] if atlas!="hair" else [0,330,628,889,source.get_height()]
	var col=index%4;var row=int(index/4)
	var cropped=source.get_region(Rect2i(columns[col],rows[row],columns[col+1]-columns[col],rows[row+1]-rows[row]))
	cropped.convert(Image.FORMAT_RGBA8)
	# Remove semitransparent edge fringe before finding the sprite bounds.
	for y in cropped.get_height():
		for x in cropped.get_width():
			var p=cropped.get_pixel(x,y)
			if p.a<.65 or (maxf(p.r,maxf(p.g,p.b))>.94):cropped.set_pixel(x,y,Color.TRANSPARENT)
	var rect=cropped.get_used_rect()
	var result=cropped.get_region(rect)
	cells[key]=result
	return result

static func tinted(source,color,kind="hair"):
	var result=source.duplicate()
	var shadow=color.darkened(.69)
	var highlight=color.lerp(Color("e9dcc7"),.40)
	if kind=="face":shadow=color.darkened(.62);highlight=color.lerp(Color("fff0d9"),.40)
	for y in result.get_height():
		for x in result.get_width():
			var p=result.get_pixel(x,y)
			if p.a==0:continue
			var value=snappedf((p.r+p.g+p.b)/3.0,.075)
			var mid=.62 if kind=="face" else .52
			var low=.16 if kind=="face" else .0
			var c=shadow.lerp(color,clampf((value-low)/(mid-low),0,1)) if value<mid else color.lerp(highlight,clampf((value-mid)/(.88-mid),0,1))
			c.a=p.a;result.set_pixel(x,y,c)
	return result

static func blit(canvas,sprite,rect):
	var scaled=sprite.duplicate();scaled.resize(maxi(1,int(rect.size.x)),maxi(1,int(rect.size.y)),Image.INTERPOLATE_NEAREST)
	canvas.blend_rect(scaled,Rect2i(Vector2i.ZERO,scaled.get_size()),Vector2i(rect.position))

static func svg_layer(canvas,xml):
	var layer=Image.new()
	if layer.load_svg_from_string(xml)==OK:
		layer.convert(Image.FORMAT_RGBA8);canvas.blend_rect(layer,Rect2i(0,0,256,256),Vector2i.ZERO)

static func feature_warp(face,d):
	# Local remapping preserves the painted light and shadow when reshaping
	# features; unlike drawing a second face, it does not cover the original art.
	var src=face.duplicate();var w=face.get_width();var h=face.get_height()
	var eye_scale={"Almond":1.0,"Round":1.22,"Narrow":.70,"Heavy-lidded":.84}[d.eyes]
	var nose_scale={"Small":.86,"Broad":1.28,"Long":1.06,"Feline":1.14,"Draconic":1.32,"Bovine":1.44}[d.nose]
	for y in h:
		for x in w:
			var u=float(x)/w;var v=float(y)/h;var sx=float(x);var sy=float(y)
			if v>.31 and v<.47 and u>.23 and u<.86:sy=(v-.40)/eye_scale*h+.40*h
			if v>.44 and v<.65 and u>.43 and u<.75:sx=(u-.59)/nose_scale*w+.59*w
			if d.nose=="Long" and v>.46 and v<.66:sy=(v-.46)*.85*h+.46*h
			if v>.65 and v<.76 and u>.32 and u<.82:
				var smile={"Neutral":0.0,"Smile":.022,"Stern":-.018}[d.mouth]
				sy+=absf(u-.58)*smile*h*12
			if d.features=="Soft" and v>.48:sx=(u-.5)*1.04*w+.5*w
			face.set_pixel(x,y,src.get_pixel(clampi(roundi(sx),0,w-1),clampi(roundi(sy),0,h-1)))
	return face

# Accessory art is painted front-on; heads face slightly to one side. Piecewise
# fitting preserves the outside silhouette while lining openings up with eyes.
static func map_anchor(value,from,to):
	for i in range(1,from.size()):
		if value<=from[i]:return lerpf(to[i-1],to[i],clampf((value-from[i-1])/maxf(.001,from[i]-from[i-1]),0,1))
	return to[-1]
static func warped_blit(canvas,sprite,tx,ty,sx,sy):
	for y in range(maxi(0,floori(ty[0])),mini(256,ceili(ty[-1]))):
		var v=clampi(roundi(map_anchor(y,ty,sy)),0,sprite.get_height()-1)
		for x in range(maxi(0,floori(tx[0])),mini(256,ceili(tx[-1]))):
			var u=clampi(roundi(map_anchor(x,tx,sx)),0,sprite.get_width()-1)
			var ink=sprite.get_pixel(u,v)
			if ink.a>0:canvas.set_pixel(x,y,canvas.get_pixel(x,y).blend(ink))
static func fitted_rect(rect,face_rect,center):
	var scale_=face_rect.size.x/116.0
	return Rect2(center+(rect.position.x-128)*scale_,rect.position.y,rect.size.x*scale_,rect.size.y)
static func fitted_helmet(canvas,art,face_rect,eyes):
	var w=art.get_width()-1;var h=art.get_height()-1
	var eye_y=(eyes[0].y+eyes[1].y)*.5
	warped_blit(canvas,art,
		[face_rect.position.x+3,eyes[0].x,eyes[1].x,face_rect.end.x+3],
		[face_rect.position.y-10,eye_y,eye_y+55],
		[0,w*.30,w*.72,w],[0,h*.61,h])
static func fitted_details(canvas,xml,eyes,mouth):
	var art=Image.new()
	if art.load_svg_from_string(xml)!=OK:return
	art.convert(Image.FORMAT_RGBA8)
	var fitted=Image.create(256,256,false,Image.FORMAT_RGBA8);fitted.fill(Color.TRANSPARENT)
	warped_blit(fitted,art,[0,eyes[0].x,mouth.x,eyes[1].x,255],
		[0,(eyes[0].y+eyes[1].y)*.5,mouth.y-13,mouth.y,255],
		[0,106,128,150,255],[0,114,145,158,255])
	canvas.blend_rect(fitted,Rect2i(0,0,256,190),Vector2i.ZERO)
	# Necklaces fit the clothing, not the mouth.
	canvas.blend_rect(art,Rect2i(0,190,256,66),Vector2i(0,190))

static func blank():
	var out=Image.create(256,256,false,Image.FORMAT_RGBA8);out.fill(Color.TRANSPARENT);return out
static func build_parts(d,layers):
	var parts={};var character=blank()
	svg_layer(character,layers.BODY)
	parts.gear=character;character=blank()
	var outfit_index={"Tunic":8,"Leather":9,"Plate":10,"Robes":11,"Furs":12,"Wraps":13}[d.outfit]
	var outfit_color=Color(d.metal) if d.outfit=="Plate" else Color(d.cloth)
	blit(character,tinted(cell("gear",outfit_index),outfit_color),Rect2(27,182,202,96))
	parts.outfit=character;character=blank()
	var index=FAMILIES.find(d.heritage)
	if index<0:index=0
	if d.heritage=="Human" and d.features=="Soft":index=15
	var face=cell("face",index).duplicate()
	face.resize(120,160,Image.INTERPOLATE_NEAREST)
	face=feature_warp(tinted(face,Color(d.skin),"face"),d)
	var face_width={"Oval":116,"Round":124,"Angular":112,"Square":128}[d.face]
	var face_rect=Rect2(128-face_width/2,44,face_width,160)
	blit(character,face,face_rect)
	# Native ears are retained for the species default. Alternative silhouettes
	# remain editable rather than changing the character's actual species.
	var native_ear={"Elf":"Pointed","Gnome":"Long","Orc":"Pointed","Tiefling":"Pointed","Dragonborn":"Pointed","Tabaxi":"Feline"}.get(d.heritage,"Round")
	if d.ears!=native_ear:
		for rect in [Rect2i(60,74,28,72),Rect2i(169,74,28,72)]:character.fill_rect(rect,Color.TRANSPARENT)
		svg_layer(character,layers.EARS)
	var skin=Color(d.skin);var shade=skin.darkened(.24)
	# Small, realistic irises, with eyes placed on the painted sockets.

	var eyes=[]
	for uv in EYES[index]:eyes.append(Vector2i(face_rect.position+uv*face_rect.size))
	var mouth=face_rect.position+MOUTHS[index]*face_rect.size
	var head_center=(eyes[0].x+eyes[1].x)*.5
	var iris=Color(d.eyes_color)
	for eye in eyes:
		# Tint the socket locally instead of laying a cartoon eye over the art.
		for y in range(eye.y-1,eye.y+2):
			for x in range(eye.x-1,eye.x+2):
				var p=character.get_pixel(x,y)
				character.set_pixel(x,y,p.lerp(iris,.5))
		var brow={"Soft":0,"Straight":1,"Arched":2,"Heavy":3}[d.brows]
		if brow>0:
			for x in range(-6,7):
				var y=eye.y-6-(2 if brow==2 and absi(x)<3 else 0)
				character.set_pixel(eye.x+x,y,Color(d.hair_color).darkened(.2))
				if brow==3:character.set_pixel(eye.x+x,y-1,Color(d.hair_color).darkened(.2))
	if d.age=="Weathered":
		for rect in [Rect2i(103,90,16,1),Rect2i(123,88,20,1),Rect2i(105,137,2,12),Rect2i(151,134,1,13)]:character.fill_rect(rect,shade)
	elif d.age=="Youthful":
		for point in [Vector2i(108,130),Vector2i(155,130)]:character.fill_rect(Rect2i(point,Vector2i(7,2)),skin.lightened(.12))
	# Skin markings and jewelry belong beneath hair and headwear.
	parts.face=character;character=blank()
	if d.markings!="None":fitted_details(character,layers.MARKINGS,eyes,mouth)
	parts.markings=character;character=blank()
	if d.jewelry in EXTRA_JEWELRY:
		var mid=(Vector2(eyes[0])+Vector2(eyes[1]))*.5
		var rect=Rect2(mid.x-43,mid.y-15,86,32)
		if d.jewelry=="Monocle":rect=Rect2(eyes[1].x-10,eyes[1].y-12,24,48)
		elif d.jewelry in ["Hoop earrings","Stud earrings"]:rect=Rect2(face_rect.position.x-4,125,face_width+8,35)
		var jewelry_color=Color(d.cloth).darkened(.45) if d.jewelry in ["Left eyepatch","Right eyepatch","Goggles"] else Color(d.accent)
		blit(character,tinted(cell("gear_extra",EXTRA_JEWELRY[d.jewelry]),jewelry_color),rect)
	elif d.jewelry!="None":fitted_details(character,layers.JEWELRY,eyes,mouth)
	parts.jewelry=character;character=blank()
	if d.beard in BEARDS:
		var rect={"Stubble":Rect2(85,139,85,44),"Moustache":Rect2(109,145,43,15),"Goatee":Rect2(113,158,36,35),"Full":Rect2(84,133,88,64),"Braided":Rect2(81,137,94,96),"Forked":Rect2(83,136,90,92),"Handlebar":Rect2(98,143,65,23),"Wizard":Rect2(82,136,92,102)}[d.beard]
		var beard=tinted(cell("hair",BEARDS[d.beard]),Color(d.beard_color))
		if d.beard=="Stubble":
			for y in beard.get_height():
				for x in beard.get_width():
					var p=beard.get_pixel(x,y);p.a*=.48;beard.set_pixel(x,y,p)
		var scale_=face_width/116.0
		if d.beard in ["Moustache","Handlebar"]:
			rect=Rect2(mouth.x-rect.size.x*scale_*.5,mouth.y-11,rect.size.x*scale_,rect.size.y)
		else:
			rect=Rect2(mouth.x+(rect.position.x-128)*scale_,mouth.y+(rect.position.y-158),rect.size.x*scale_,rect.size.y)
		blit(character,beard,rect)
	elif d.beard in EXTRA_BEARD:
		var size_=Vector2(48,18)
		match d.beard:
			"Pencil moustache":size_=Vector2(44,10)
			"Horseshoe":size_=Vector2(54,43)
			"Walrus":size_=Vector2(58,27)
			"Van Dyke":size_=Vector2(54,57)
			"Mutton chops":size_=Vector2(93,62)
			"Short boxed":size_=Vector2(88,62)
			"Chin braid":size_=Vector2(28,67)
		size_.x*=face_width/116.0
		var y=mouth.y-11
		if d.beard in ["Mutton chops","Short boxed"]:y=mouth.y-28
		if d.beard=="Chin braid":y=mouth.y+8
		blit(character,tinted(cell("hair_extra",EXTRA_BEARD[d.beard]),Color(d.beard_color)),Rect2(mouth.x-size_.x*.5,y,size_.x,size_.y))
	parts.beard=character;character=blank()
	var hair_layer=blank()
	if d.hair in HAIRS:
		var rect={"Cropped":Rect2(77,37,101,67),"Swept":Rect2(72,32,110,79),"Long":Rect2(61,33,133,163),"Braids":Rect2(64,32,128,165),"Curls":Rect2(68,32,118,88),"Mohawk":Rect2(78,18,100,85),"Topknot":Rect2(77,15,102,90),"Receding":Rect2(76,40,103,65)}[d.hair]
		blit(hair_layer,tinted(cell("hair",HAIRS[d.hair]),Color(d.hair_color)),fitted_rect(rect,face_rect,head_center))
	elif d.hair in EXTRA_HAIR:
		var rect=Rect2(66,29,130,148)
		if d.hair=="Pixie":rect=Rect2(72,30,114,87)
		if d.hair=="Loc bun":rect=Rect2(65,13,124,107)
		if d.hair=="High ponytail":rect=Rect2(53,8,142,176)
		blit(hair_layer,tinted(cell("hair_extra",EXTRA_HAIR[d.hair]),Color(d.hair_color)),fitted_rect(rect,face_rect,head_center))
	elif d.hair=="Mushroom cap":blit(hair_layer,tinted(cell("gear",7),Color(d.hair_color)),Rect2(57,20,143,90))
	elif d.hair=="Spines":svg_layer(hair_layer,layers.HAIR)
	if d.tuck_hair and (d.headwear=="Hood" or (d.headwear=="Helmet" and d.hair not in ["Long","Braids","Bob","Low ponytail","High ponytail","Dreadlocks","Twin braids"])):
		hair_layer.fill(Color.TRANSPARENT)
	elif d.tuck_hair and d.headwear=="Helmet":
		hair_layer.fill_rect(Rect2i(0,0,256,int(mouth.y-8)),Color.TRANSPARENT)
	elif d.tuck_hair and d.headwear in ["Wizard hat","Wide-brim hat","Bandana"]:
		hair_layer.fill_rect(Rect2i(0,0,256,80),Color.TRANSPARENT)
	parts.hair=hair_layer
	if d.horns=="Antlers":svg_layer(character,layers.HORNS)
	elif d.horns!="None":blit(character,tinted(cell("gear",14 if d.horns=="Curved" else 15),Color("b9a18a")),fitted_rect(Rect2(48,14,154,82),face_rect,head_center))
	parts.horns=character;character=blank()
	if d.headwear in EXTRA_HATS:
		var color=Color(d.metal) if d.headwear in ["Open helm","Nasal helm","Sallet"] else (Color(d.accent) if d.headwear in ["Laurel","Tiara"] else Color(d.cloth))
		var rect=Rect2(61,28,137,103)
		if d.headwear in ["Laurel","Tiara"]:rect=Rect2(73,51,117,48)
		if d.headwear=="Sallet":rect=Rect2(63,27,130,132)
		var art=tinted(cell("gear_extra",EXTRA_HATS[d.headwear]),color)
		rect=fitted_rect(rect,face_rect,head_center)
		if d.headwear_fit=="Original":rect.size.y=rect.size.x*art.get_height()/float(art.get_width())
		blit(character,art,rect)
	elif d.headwear!="None":
		var hats={"Hood":0,"Helmet":1,"Circlet":2,"Wizard hat":3,"Wide-brim hat":4,"Bandana":5,"Crown":6}
		var hat_rects={"Hood":Rect2(61,30,134,170),"Helmet":Rect2(74,31,110,145),"Circlet":Rect2(79,69,99,31),"Wizard hat":Rect2(45,0,165,100),"Wide-brim hat":Rect2(47,5,167,101),"Bandana":Rect2(78,72,116,67),"Crown":Rect2(72,40,116,51)}
		var color=Color(d.metal) if d.headwear=="Helmet" else (Color(d.accent) if d.headwear in ["Circlet","Crown"] else Color(d.cloth))
		var art=tinted(cell("gear",hats[d.headwear]),color)
		if d.headwear=="Helmet" and d.headwear_fit=="Fitted":fitted_helmet(character,art,face_rect,eyes)
		else:
			var rect=fitted_rect(hat_rects[d.headwear],face_rect,head_center)
			if d.headwear_fit=="Original":rect.size.y=rect.size.x*art.get_height()/float(art.get_width())
			blit(character,art,rect)
	parts.headwear=character
	return parts
static func render(d,layers):
	var base=d.duplicate(true);base.erase("adjustments")
	var key=JSON.stringify(base)
	if not parts_cache.has(key):
		if parts_cache.size()>=12:parts_cache.erase(parts_cache.keys()[0])
		parts_cache[key]=build_parts(d,layers)
	var parts=parts_cache[key];var character=blank();var front=[]
	for name_ in ORDER:
		if name_!="face" and Adjust.get_part(d,name_).front:front.append(name_);continue
		var part=parts[name_] if name_=="face" else Adjust.apply(parts[name_],Adjust.get_part(d,name_))
		character.blend_rect(part,Rect2i(0,0,256,256),Vector2i.ZERO)
	for name_ in front:
		character.blend_rect(Adjust.apply(parts[name_],Adjust.get_part(d,name_)),Rect2i(0,0,256,256),Vector2i.ZERO)
	# Pixel density is deliberate and identical at every zoom; UI controls use
	# nearest sampling so editor, character sheet and combat share one portrait.
	character.resize(128,128,Image.INTERPOLATE_NEAREST);character.resize(256,256,Image.INTERPOLATE_NEAREST)
	var scaled=Image.create(256,256,false,Image.FORMAT_RGBA8);scaled.fill(Color.TRANSPARENT)
	var sx={"Slender":.90,"Average":1.0,"Broad":1.10}[d.build]
	var sy={"Short":.90,"Average":1.0,"Tall":1.05}[d.height]
	blit(scaled,character,Rect2(128-128*sx,235-235*sy,256*sx,256*sy))
	var result=Image.create(256,256,false,Image.FORMAT_RGBA8);result.fill(Color.TRANSPARENT)
	var bg=Color(d.background);var rim=Color(d.accent)
	for y in 256:
		for x in 256:
			var distance=Vector2(x-127.5,y-127.5).length()
			if distance>125:continue
			if distance>121:result.set_pixel(x,y,rim.darkened(.22));continue
			if distance>119:result.set_pixel(x,y,Color("151a20"));continue
			var p=scaled.get_pixel(x,y)
			var ground=bg.lightened(.08*(1.0-float(y)/256))
			result.set_pixel(x,y,ground.blend(p))
	return result

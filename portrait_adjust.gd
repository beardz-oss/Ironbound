extends RefCounted
# Local, saved cosmetic transforms. No changes to species, equipment or combat.
const PARTS={"hair":"Hair","beard":"Facial hair","headwear":"Headwear","horns":"Horns / antlers","jewelry":"Jewelry / eyewear","markings":"Scars / markings","outfit":"Clothing / armor","gear":"Back equipment"}
const FIELDS={"x":["Left / right",-96.0,96.0,0.0],"y":["Up / down",-96.0,96.0,0.0],"width":["Width %",25.0,250.0,100.0],"height":["Height %",25.0,250.0,100.0],"rotation":["Rotation °",-180.0,180.0,0.0],"skew_x":["Horizontal skew °",-45.0,45.0,0.0],"skew_y":["Vertical skew °",-45.0,45.0,0.0]}
static func defaults():
	var result={"front":false,"flip":false}
	for key in FIELDS:result[key]=FIELDS[key][3]
	return result
static func clean(raw):
	var result=defaults()
	if not raw is Dictionary:return result
	for key in FIELDS:
		var value=raw.get(key,result[key])
		if (value is int or value is float) and is_finite(float(value)):result[key]=clampf(float(value),FIELDS[key][1],FIELDS[key][2])
	for key in ["front","flip"]:result[key]=raw.get(key,false)==true
	return result
static func normalize(raw):
	var result={}
	if raw is Dictionary:
		for key in PARTS:
			if raw.has(key):result[key]=clean(raw[key])
	return result
static func get_part(d,key):return clean(d.get("adjustments",{}).get(key,{}))
static func apply(source,raw):
	var a=clean(raw)
	if a==defaults():return source
	var bounds=source.get_used_rect()
	if not bounds.has_area():return source
	var pivot=Vector2(bounds.position)+(Vector2(bounds.size)-Vector2.ONE)*.5
	var scale_x=a.width*.01*(-1 if a.flip else 1);var scale_y=a.height*.01
	# Sequential shears keep the matrix invertible even at both +/-45° limits.
	var hx=tan(deg_to_rad(a.skew_x));var hy=tan(deg_to_rad(a.skew_y))
	var axis_x=Vector2(scale_x,hy*scale_x).rotated(deg_to_rad(a.rotation))
	var axis_y=Vector2(hx*scale_y,(1+hy*hx)*scale_y).rotated(deg_to_rad(a.rotation))
	var transform=Transform2D(axis_x,axis_y,pivot+Vector2(a.x,a.y)-axis_x*pivot.x-axis_y*pivot.y)
	var inverse=transform.affine_inverse()
	var region=Rect2(transform*Vector2(bounds.position),Vector2.ZERO)
	for point in [bounds.position,bounds.end,Vector2i(bounds.position.x,bounds.end.y),Vector2i(bounds.end.x,bounds.position.y)]:region=region.expand(transform*Vector2(point))
	var out=Image.create(256,256,false,Image.FORMAT_RGBA8);out.fill(Color.TRANSPARENT)
	for y in range(maxi(0,floori(region.position.y)-1),mini(256,ceili(region.end.y)+1)):
		for x in range(maxi(0,floori(region.position.x)-1),mini(256,ceili(region.end.x)+1)):
			var from=inverse*Vector2(x,y);var ix=roundi(from.x);var iy=roundi(from.y)
			if ix>=0 and iy>=0 and ix<256 and iy<256:out.set_pixel(x,y,source.get_pixel(ix,iy))
	return out

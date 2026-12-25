extends RefCounted

static func banner(g,p,id):
	var frame=PanelContainer.new()
	var style=StyleBoxFlat.new()
	style.bg_color=Color("#121d22")
	style.border_color=Color("#819957")
	style.set_border_width_all(2)
	frame.add_theme_stylebox_override("panel",style)
	p.add_child(frame)
	var pic=TextureRect.new()
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.custom_minimum_size.y=170
	frame.add_child(pic)
	if g.campaign.module=="brew":
		var scene=Cellar.new()
		scene.blue=id in ["drain","lab","store","dry","burst"]
		pic.add_child(scene)
		scene.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		pic.clip_contents=true
	elif g.campaign.module=="welton":
		pic.texture=crop(load("res://art/a147.jpeg"),[0,0,100,45])
	elif g.campaign.location=="house" and id in ["20","23"]:
		pic.texture=crop(g.Raven.page(213),[4,13,42,45])
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	elif g.campaign.location in ["castle","temple","tower"] or (g.campaign.location=="house" and int(id)>=21):
		pic.texture=crop(g.Raven.page(61),[4,2,84,52])
	elif g.campaign.location in ["hill","den","pass","mill","wines"]:
		pic.texture=crop(g.Raven.page(181),[3,48,85,42])
	else:pic.texture=g.Raven.art(35)

static func crop(texture,rect):
	var cut=AtlasTexture.new()
	cut.atlas=texture
	var s=texture.get_size()*.01
	cut.region=Rect2(Vector2(rect[0],rect[1])*s,Vector2(rect[2],rect[3])*s)
	return cut

# A small, static illustration for the brewery's underground rooms.
class Cellar extends Control:
	var blue=false
	func _draw():
		draw_set_transform(Vector2.ZERO,0,size/Vector2(356,85))
		var light=Color("#65ebff") if blue else Color("#ffc260")
		var glow=Vector2(176,28)
		draw_rect(Rect2(0,0,356,85),Color("#130f1b"))
		for row in 8:
			for col in 17:
				var pt=Vector2(col*23-(row%2)*11,row*9)
				var warmth=clampf(1.0-(pt+Vector2(11,4)).distance_to(glow)/140.0,0,1)
				var brick=Color("#292333").lerp(light,.46*warmth*warmth).darkened(((col*23+row*17)%9)*.024)
				draw_rect(Rect2(pt,Vector2(22,8)),brick)
				draw_rect(Rect2(pt,Vector2(22,1)),brick.lightened(.06))
		for x in [70,274]:
			for radius in [35,30,27]:
				var hue=Color("#100e18") if radius!=30 else Color("#524048")
				draw_circle(Vector2(x,44),radius,hue)
				draw_rect(Rect2(x-radius,44,radius*2,29),hue)
			for post in range(-20,25,8):
				draw_rect(Rect2(x+post,26+abs(post)*.45,3,47-abs(post)*.45),Color("#342831"))
			draw_rect(Rect2(x-27,45,54,4),Color("#342831"))
		for r in range(40,6,-2):
			draw_circle(glow,r,Color(light,.035))
		draw_rect(Rect2(175,0,2,22),Color("#19131b"))
		draw_rect(Rect2(170,20,12,18),Color("#281521"))
		draw_rect(Rect2(172,22,8,13),light)
		draw_rect(Rect2(174,25,4,9),Color("#fffada"))
		for cask in [Vector2(17,74),Vector2(42,80),Vector2(104,75),Vector2(126,82),Vector2(252,76),Vector2(303,80),Vector2(327,76),Vector2(317,54)]:
			for y in 22:
				var width=10 if y<3 or y>18 else 11
				var band=y in [3,4,16,17]
				var base=Color("#615667") if band else Color("#90432a")
				draw_rect(Rect2(cask.x-width,cask.y-22+y,2*width,1),base.darkened(.52))
				draw_rect(Rect2(cask.x-width+3,cask.y-22+y,12,1),base.darkened(.18))
				draw_rect(Rect2(cask.x-width+5,cask.y-22+y,4,1),base.lerp(light,.36))
			draw_rect(Rect2(cask.x-10,cask.y-23,20,2),Color("#d19359"))
		for x in [147,202,211]:
			var h=14 if x==202 else 9
			draw_rect(Rect2(x+2,74-h,3,h),Color("#b3ceab"))
			draw_rect(Rect2(x,78-h,7,h-4),Color("#2c6060"))
			draw_rect(Rect2(x+1,79-h,5,h-6),light.darkened(.28))

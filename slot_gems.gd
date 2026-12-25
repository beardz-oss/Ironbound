extends Control
# Every diamond is one physical slot at that level. Warlock pact slots
# and the level-six Arcanum use the same pools as the spell picker.
var ranks=[]
var small=false
const LIT=Color("#84f4da")
const DARK=Color("#547278")

func set_hero(g,h,compact=false):
	small=compact
	ranks.clear()
	var hints=[]
	if h.get("hero",true) and g.Kit.caster(h) and h.has(g.Kit.pool(h)):
		var cap=g.Kit.cap(g,h,h.level)
		var pool=h[g.Kit.pool(h)]
		for k in mini(cap.size(),pool.size()):
			if cap[k]<=0 and pool[k]<=0:continue
			ranks.append([k+1,pool[k],maxi(pool[k],cap[k])])
			hints.append("Level %d   •   %d of %d available"%[k+1,pool[k],cap[k]])
	tooltip_text="Spell slots   /   Lit = ready, hollow = spent\n"+"\n".join(hints)
	visible=not ranks.is_empty()
	custom_minimum_size.y=43 if small or ranks.size()>4 else 30
	size_flags_horizontal=SIZE_EXPAND_FILL
	queue_redraw()

func _draw():
	if not ranks:return
	var step=size.x/float(ranks.size())
	var split=step<115 or custom_minimum_size.y>34
	var font=get_theme_default_font()
	for k in ranks.size():
		var r=ranks[k]
		var x=k*step
		var c=x+step*.5
		var active=r[1]>0
		if k:draw_line(Vector2(x,5),Vector2(x,size.y-5),Color("#446067"),1)
		var label="L%d  %d/%d"%[r[0],r[1],r[2]]
		var w=step if split else step*.53
		draw_string(font,Vector2(x,16 if split else 20),label,HORIZONTAL_ALIGNMENT_CENTER,w,12 if small else 14,LIT if active else Color("#a0acaf"))
		var span=minf(13,((step-5) if split else step*.44)/maxf(1,r[2]))
		var radius=minf(5.3,span*.43)
		for j in r[2]:
			var pos=Vector2((c if split else x+step*.755)+(j-(r[2]-1)*.5)*span,30 if split else 15)
			var pts=PackedVector2Array([pos+Vector2.UP*radius,pos+Vector2.RIGHT*radius,pos+Vector2.DOWN*radius,pos+Vector2.LEFT*radius])
			if j<r[1]:
				draw_circle(pos,radius*1.42,Color("#43edc128"))
				draw_colored_polygon(pts,Color("#2aaf9b"))
				draw_colored_polygon(PackedVector2Array([pts[3],pts[0],pts[1],pos]),LIT)
			else:draw_colored_polygon(pts,Color("#111e25"))
			pts.append(pts[0])
			draw_polyline(pts,Color("#cefbe9") if j<r[1] else DARK,1.1,true)


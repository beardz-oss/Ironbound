extends RefCounted

const GOLD=Color("#ffcf72")
const ICE=Color("#89e7ff")
const SMOKE=Color("#cddd65")

static func hints(g,p):
	var lines=[]
	for f in g.Hazards.active(g):
		if f.spell=="Wall of Fire" and p in f.hot:lines.append("Hot side • %dd8 fire at turn end"%(f.level+1))
		if p not in f.cells:continue
		match f.spell:
			"Wall of Fire":lines.append("Wall of Fire • passable • %dd8 fire on first entry and at turn end"%(f.level+1))
			"Grease":lines.append("Grease • difficult ground • DEX DC %d or fall prone"%f.dc)
			"Cloudkill":lines.append("Cloudkill • heavy fog • %dd8 poison • CON DC %d"%[f.level,f.dc])
			"Globe of Invulnerability":lines.append("Globe • outside spells through level 5 have no effect here")
			"Call Lightning":lines.append("Under the storm cloud • "+g.units[f.owner].name)
	return lines

static func moving(units):
	for t in units:
		if t.get("arc_states",[]) or t.get("chaos_clock",{}) or t.get("focus",{}).has("terrain_ready"):return true
	return false

static func flame(v,c,s,time,outer,inner):
	var shiver=sin(time*7+c.x*.4+c.y*.2)
	var sway=cos(time*6.4+c.x*.18)
	var apex=c+Vector2(.14*shiver,-.7-.12*sway)*s
	var left=c+Vector2(-.25,-.26)*s
	var right=c+Vector2(.25,-.22)*s
	v.draw_circle(c-Vector2(0,.22*s),s*.40,Color(outer,.21))
	v.draw_colored_polygon(PackedVector2Array([c+Vector2(0,.02)*s,left,left+Vector2(-.02,-.23)*s,left+Vector2(.14,.01)*s,apex,right+Vector2(-.11,-.1)*s,right+Vector2(.018,-.17)*s,right]),outer)
	v.draw_colored_polygon(PackedVector2Array([c+Vector2(-.135,-.08)*s,c+Vector2(.04*sway,-.39)*s,c+Vector2(.14,-.09)*s,c]),inner)
	v.draw_circle(apex-Vector2(0,.07*s),s*.029,inner)

static func ground(v,g,start,s):
	var time=Time.get_ticks_msec()*.001
	for f in g.Hazards.active(g):
		if f.spell=="Wall of Fire":
			for q in f.hot:
				var r=Rect2(start+Vector2(q)*s,Vector2.ONE*s).grow(-1)
				v.draw_rect(r,Color(1,.32,.06,.17))
				for k in 2:
					var dot=r.position+s*Vector2(.3+.4*k,.9-.65*fposmod(.5*time+k*.6+q.y*.7+q.x*.46,1))
					v.draw_circle(dot,s*.022,Color(GOLD,.8))
		if f.spell=="Call Lightning":
			v.draw_arc(start+(Vector2(f.anchor)+Vector2.ONE*.5)*s,s*12,0,TAU,150,Color(ICE,.48),maxf(1,s*.05),true)
			continue
		for q in f.cells:
			var rect=Rect2(start+Vector2(q)*s,Vector2.ONE*s)
			var center=rect.get_center()
			var phase=q.x*2.7+q.y*1.33
			match f.spell:
				"Wall of Fire":
					v.draw_rect(rect,Color(.67,.12,.027,.6))
					for k in 3:
						flame(v,center+s*Vector2((k-1)*.285,.34+.09*sin(phase+k)),s*(.88 if k==1 else .68),time+k*.7,Color("#ff7027"),Color("#ffdf63"))
				"Grease":
					v.draw_rect(rect.grow(-1),Color(.09,.07,.13,.53))
					for k in 4:
						var a=phase+k*1.6
						var c=center+s*Vector2(.27*sin(a),.23*cos(a))
						v.draw_circle(c,s*.205,Color(.05,.045,.09,.82))
						v.draw_arc(c,s*.16,3.5,4.84,9,Color("#a392bf"),maxf(.8,s*.032),true)
						v.draw_circle(c+Vector2(.12,.08)*s,s*.038,Color("#e6c389"))
				"Cloudkill":
					v.draw_rect(rect,Color(.27,.38,.02,.50))
					for k in 4:
						var a=time*.62+phase+k*1.6
						v.draw_circle(center+Vector2(cos(a),sin(a))*.253*s,s*(.325+.05*cos(a*3)),Color(SMOKE,.28))
					v.draw_circle(center+Vector2(sin(time+phase),cos(phase))*.21*s,.04*s,Color("#e0e99e"))
				"Globe of Invulnerability":
					v.draw_rect(rect,Color(.28,.61,1,.18))
					for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
						if q+d in f.cells:continue
						var a=center+Vector2(d)*s*.49
						var side=Vector2(d).orthogonal()*s*.5
						v.draw_line(a-side,a+side,Color(ICE,.7),maxf(1.4,s*.055),true)
		if f.spell=="Globe of Invulnerability":
			var c=start+(Vector2(f.anchor)+Vector2.ONE*.5)*s
			v.draw_circle(c,s*2.15,Color(.33,.64,1,.11))
			for k in 5:
				var a=k*TAU/5+time*.43
				v.draw_arc(c,s*2.14,a,a+.95,24,Color(ICE,.85),maxf(1,s*.046),true)
	if v.spell_mode=="Wall of Fire" and v.current>=0:
		var mode=v.units[v.current].get("spell_mode",0)
		if g.wall_points:
			for p in g.wall_points:v.draw_rect(Rect2(start+Vector2(p)*s,Vector2.ONE*s).grow(-2),GOLD,false,2)
		if v.spell_cells.has(v.hover):
			var wall=g.Hazards.wall_cells(g,v.hover,mode)
			if mode or g.wall_points.size()==2:
				for q in g.Hazards.hot_side(g,wall,v.hover,mode):v.draw_rect(Rect2(start+Vector2(q)*s,Vector2.ONE*s).grow(-2),Color(1,.44,.04,.43))
			for q in wall:v.draw_rect(Rect2(start+Vector2(q)*s,Vector2.ONE*s).grow(-3),Color("#ff672d"),false,3)

static func prompt(v,g):
	if v.spell_mode!="Wall of Fire" or v.current<0 or v.locked:return
	var mode=v.units[v.current].get("spell_mode",0)
	var label=("Ring • choose center • heat "+("inside" if mode==1 else "outside")) if mode else ["1 / 3   Choose the first tile","2 / 3   Set the end • 12 tiles maximum","3 / 3   Click the hot side • orange tiles burn at turn end"][mini(2,g.wall_points.size())]
	var font=ThemeDB.fallback_font
	var w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+32
	var left=(v.size.x-w)*.5
	var y=v.size.y-47 if v.get_local_mouse_position().y<55 else 12
	v.draw_rect(Rect2(left,y,w,32),Color("#162130ef"))
	v.draw_rect(Rect2(left,y,w,32),GOLD,false,1)
	v.draw_string(font,Vector2(left+16,y+22),label,HORIZONTAL_ALIGNMENT_LEFT,-1,15,GOLD)

static func token(v,g,t,c,s,portrait):
	var time=Time.get_ticks_msec()*.001
	wild_token(v,t,c,s,time)
	var count=g.Charms.get_effect(t,"Mirror Image").get("images",t.get("chaos_images",0))
	for k in count:
		var a=time*.88+TAU*k/float(count)+.4
		var at=c+s*(.343+.028*sin(3*time+k))*Vector2.from_angle(a)
		var r=s*.19
		v.draw_circle(at,r*1.16,Color(.18,.45,.69,.78))
		if portrait:v.draw_texture_rect(portrait,Rect2(at-Vector2.ONE*r,Vector2.ONE*2*r),false,Color(.63,.83,1,.89))
		else:v.draw_circle(at,r,Color(ICE,.75))
		v.draw_arc(at,r,0,TAU,24,Color(ICE,.87),maxf(1,s*.031),true)
	var shield=g.Charms.get_effect(t,"Fire Shield")
	if shield:
		var fire=shield.mode==0
		for k in 7:
			var a=time*.57+k*TAU/7
			flame(v,c+s*(Vector2.from_angle(a)*.41+Vector2(0,.085)),s*.34,time+k,Color("#f77b31") if fire else Color("#4ba5fa"),GOLD if fire else ICE)
	if t.get("spell_invisible",false):
		for k in 3:
			var a=k*TAU/3-time*.62
			v.draw_arc(c,.40*s,a,a+1.2,22,Color(ICE,.91),maxf(1,s*.032),true)
	if g.Charms.has(t,"Searing Smite") or t.get("heat_pain",false):
		flame(v,c+Vector2(-.31,.14)*s,s*.5,time,Color("#ff6231"),GOLD)

static func spell(v,g,a,b,s,n,t):
	if n=="Call Lightning":
		var prev=b-Vector2(0,s*6)
		for k in range(1,14):
			var pt=b-Vector2(.34*sin(36*t+k*2.4) if k<13 else 0,6*(1-k/13.0))*s
			v.draw_line(prev,pt,Color(.3,.66,1,sin(t*PI)),s*.145,true)
			v.draw_line(prev,pt,Color(1,1,1,sin(t*PI)),maxf(1,s*.053),true)
			prev=pt
		v.draw_arc(b,s*t,0,TAU,32,Color(ICE,1-t),maxf(1,s*.07),true)
		return true
	if n=="Chromatic Orb" and v.current>=0:
		var mode=v.units[v.current].get("spell_mode",0)
		var col=Color(["#beee51","#96eefc","#ff682d","#809dff","#86bc45","#c697ff"][clampi(mode,0,5)])
		for k in 8:
			var point=a.lerp(b,clampf(t*1.12-k*.017,0,1))
			v.draw_circle(point,s*(.245-k*.025),Color(col,.82-k*.092))
		v.draw_circle(a.lerp(b,minf(t*1.12,1)),s*.098,Color.WHITE)
		return true
	return false


# These little stage effects follow the unit, including all eight at once.
# Keep them on the portrait layer so status pips and health stay readable.
static func wild_token(v,t,c,s,time):
	if t.get("chaos_clock",{}).is_empty() or t.hp<=0:return
	var ink=Color("#19102c")
	var butter=Color("#ffdfa7")
	var violet=Color("#dc93ff")
	var teal=Color("#6cffe8")
	var pink=Color("#ff80c1")
	var w=maxf(1,s*.026)
	if t.has("odd_7"):v.draw_circle(c,s*.36,Color("#1369ffc9"))
	if t.has("odd_1"):
		v.draw_arc(c,s*(.42+.025*sin(time*5)),0,TAU,42,Color("#4b2266"),w*2.6,true)
	if t.has("odd_3"):
		for side in [0,PI]:
			for k in 2:v.draw_arc(c,s*(.34+fposmod(time*.22+k*.06,.115)),side-.32,side+.32,10,butter,w,true)
	if t.has("odd_2"):
		for k in range(-2,3):
			var p=c+s*Vector2(.065*k,.166)
			v.draw_line(p,p+Vector2(.021*k,.145-.038*abs(k))*s,butter,2*w,true)
	if t.has("odd_5"):
		var p=c-Vector2(0,s*.19)
		v.draw_circle(p,s*.096,ink)
		v.draw_circle(p,s*.077,butter)
		v.draw_circle(p,s*.05,teal)
		v.draw_circle(p,s*.032,ink)
	for k in 3:
		var dir=Vector2.from_angle(time*1.44+k*TAU/3)
		if t.has("odd_4"):
			var p=c+s*.395*dir
			for sign_ in [-1,1]:v.draw_circle(p+dir.orthogonal()*s*sign_*(.031+.021*sin(time*15)),s*.052,[pink,teal,butter][k])
			v.draw_line(p-dir*s*.06,p+dir*s*.06,ink,w,true)
		if t.has("odd_6"):
			var r=fposmod(time*.7+k/3.0,1.0)
			var p=c+Vector2(.24+.05*sin(6*r),.16-r*.58)*s
			v.draw_circle(p,s*.063,Color(pink,.62))
			v.draw_arc(p,s*.064,0,TAU,16,pink,w,true)
		if t.has("odd_0"):
			var p=c+Vector2(-.36+sin(k+time*3)*.08,.23-.21*k)*s
			v.draw_circle(p,s*.048,butter)
			v.draw_line(p+Vector2(.031,0)*s,p+Vector2(.031,-.122)*s,butter,w,true)
	if t.has("chaos_plant"):
		v.draw_circle(c,s*.354,ink)
		var pot=PackedVector2Array()
		for p in [Vector2(-.184,.012),Vector2(.184,.012),Vector2(.122,.238),Vector2(-.122,.238)]:pot.append(c+p*s)
		v.draw_colored_polygon(pot,Color("#e6834a"))
		for side in [-1,0,1]:
			var p=c+Vector2(.148*side+.024*sin(time*4),-.214+.124*abs(side))*s
			v.draw_line(c,p,Color("#9dd664"),w*1.5,true)
			v.draw_circle(p,s*.091,Color("#a5ed6d") if side==0 else Color("#5cba58"))
		v.draw_line(c-Vector2(.206,0)*s,c+Vector2(.206,0)*s,butter,w*2.6,true)
	elif t.has("chaos_goat"):
		v.draw_circle(c,s*.354,ink)
		for side in [-1,1]:
			v.draw_line(c+Vector2(side*.091,-.059)*s,c+Vector2(side*.165,-.295)*s,Color("#c48b62"),w*2.6,true)
			v.draw_line(c+Vector2(side*.11,-.091)*s,c+Vector2(side*.245,-.01)*s,butter,w*3,true)
		v.draw_circle(c,s*.181,butter)
		v.draw_circle(c+Vector2(0,.142)*s,s*.109,Color("#ecab7e"))
		for side in [-1,1]:
			v.draw_circle(c+Vector2(side*.076,-.024)*s,s*.029,ink)
			v.draw_circle(c+Vector2(side*.046,.145)*s,s*.019,ink)
	if t.get("chaos_echo",false) or t.get("chaos_glow",false):
		for j in 6:
			var dir=Vector2.from_angle(j*PI/3+time)
			v.draw_line(c+s*.36*dir,c+s*.45*dir,violet if t.get("chaos_echo",false) else butter,w*1.5,true)


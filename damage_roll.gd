extends Control

# Per-hit snapshots only. A damage picture cannot roll, change, or apply damage.
const Solid=preload("res://poly_dice.gd")
const Tray=preload("res://dice_stage.gd")
const GOLD=Color("#f4ca82")
const TEXT=Color("#fff1d6")
const MINT=Color("#86f0d5")
const MUTED=Color("#becce2")
const STEP=.89
var spec={}
var elapsed=0.0
var pace=1.0
var marked=[]

# A pair contains the die size and the face that counted. Single-sided
# constants belong to the fixed modifier. No random draws in this file.
static func record(pool,sides,value):
	if pool!=null and sides>1:pool.append([int(sides),int(value)])
	return value

static func same(sides,values):
	var pool=[]
	for value in values:record(pool,sides,int(value))
	return pool

static func addend(amount):
	return (" + "+str(amount)) if amount>0 else (" − "+str(-amount)) if amount<0 else ""

static func build(title,faces,total,crit=false,flags={}):
	var counts={}
	var results=[]
	var subtotal=0
	for pair in faces:
		counts[pair[0]]=counts.get(pair[0],0)+1
		results.append(str(pair[1]))
		subtotal+=pair[1]
	var bonus=total-subtotal
	var terms=[]
	for n in counts:terms.append("%dd%d"%[counts[n],n])
	var formula=" + ".join(terms)+addend(bonus)
	var expression=" + ".join(results)+addend(bonus)
	var count=faces.size()+int(bonus!=0)
	var period=clampf(.63/maxi(count,1),.032,.116)
	var shared=flags.get("shared",false)
	var complete=STEP+.055+period*count
	var tag="CRITICAL" if crit else "MAXIMUM" if flags.get("maxed",false) else "DAMAGE"
	var report=title+(" • critical" if crit else "")+(" • maximum" if flags.get("maxed",false) else "")
	report+=" • "+formula+" • ["+", ".join(results)+"]"+addend(bonus)+" = %d damage"%total
	if shared:report+=" before saves"
	return {"title":title,"faces":faces.duplicate(true),"total":total,"bonus":bonus,"sum":subtotal,
		"formula":formula,"crit":crit,"tag":tag,"shared":shared,"expression":expression,
		"report":report,"period":period,"count":count,"complete":complete}

static func play(g,epoch,title,point,faces,total,critical=false,flags={}):
	if epoch!=g.generation or not faces:return
	var data=build(title,faces,total,critical,flags)
	if flags.get("shared",false) and is_instance_valid(g.arena) and g.arena.areas:
		g.arena.areas.back().incoming=total
	if not g.Catalogue.damage_dice or not is_instance_valid(g.arena):
		g.combat_note(data.report,"damage")
		return
	var v=load("res://damage_roll.gd").new()
	v.name="DamageDice"
	v.spec=data
	v.mouse_filter=Control.MOUSE_FILTER_IGNORE
	v.z_index=64
	v.pace=[.84,1.0,1.31,1.7][clampi(g.Catalogue.text_speed,0,3)]
	if flags.get("quick",false):v.pace*=1.48
	v.pace*=g.Catalogue.rate(g)
	var targets=g.arena.areas.back().units.keys() if g.arena.areas else []
	var grid=g.arena.CELL*g.arena.zoom
	for index in targets:
		var unit=g.units[index]
		var side=grid*unit.get("footprint",1)
		var center=g.arena.origin()+g.MonsterFX.center(unit)*grid
		v.marked.append(Rect2(center-Vector2.ONE*side*.5,Vector2.ONE*side))
	if not targets:
		var where=g.arena.origin()+g.arena.point_for(point)*grid
		v.marked.append(Rect2(where-Vector2.ONE*grid*.5,Vector2.ONE*grid))
	g.arena.add_child(v)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	g.sound.cue("dice")
	var tree=g.get_tree()
	var logged=false
	var finish=data.complete+(.99 if critical or data.shared else .80)
	while is_instance_valid(v) and v.is_inside_tree() and epoch==g.generation and g.Catalogue.damage_dice:
		if v.elapsed>=data.complete and not logged:
			g.combat_note(data.report,"damage")
			logged=true
		if v.elapsed>=finish:break
		await tree.process_frame
	if not logged and epoch==g.generation:g.combat_note(data.report,"damage")
	if is_instance_valid(v):
		if v.is_inside_tree():v.get_parent().remove_child(v)
		v.queue_free()

func _process(delta):
	elapsed+=delta*pace
	queue_redraw()

func _draw():
	if spec and size.x>20 and size.y>20:paint(self,ThemeDB.fallback_font,spec,size,elapsed,marked)

static func grid_layout(count,extent,marked=[]):
	var cols=count if count<=5 else ceili(count/2.0) if count<=12 else ceili(count/3.0) if count<=27 else ceili(sqrt(count*1.9))
	var rows=ceili(float(count)/cols)
	var pitch=minf(90 if count<4 else 72,minf(414.0/cols,219.0/rows))
	var width=maxf(270,cols*pitch+24)
	var height=maxf(119,rows*pitch+14)
	var dimensions=Vector2(width+154,height+96)
	var k=clampf(minf((extent.x-12)/dimensions.x,(extent.y-12)/dimensions.y),.05,1.12)
	var wh=dimensions*k
	var center=extent*.5
	var score=INF
	var edge=(extent-wh)*.5-Vector2.ONE*6
	for dir in [Vector2.UP,Vector2.DOWN,Vector2.ZERO,Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
		var p=extent*.5+dir*edge
		var panel=Rect2(p-wh*.5,wh)
		var cost=absf(dir.x)+int(dir.y==0)*.5
		for body in marked:
			if panel.intersects(body):cost+=100+panel.intersection(body).get_area()
		if cost<score:
			score=cost
			center=p
			if score==0:break
	var box=Rect2(center-wh*.5,wh)
	var well=Rect2(box.position+Vector2(10,48)*k,Vector2(width,height)*k)
	var slots=[]
	for i in count:
		var row=floori(float(i)/cols)
		var length=mini(count-row*cols,cols)
		slots.append(well.get_center()+Vector2(i%cols-(length-1)*.5,row-(rows-1)*.5)*pitch*k)
	return {"box":box,"well":well,"slots":slots,"k":k,"r":pitch*k*.435}

static func tally(s,t):
	var shown=clampi(floori((t-STEP-.055)/s.period),0,s.count)
	if t>=s.complete:shown=s.count
	var sum_=0
	var terms=[]
	for i in mini(shown,s.faces.size()):
		sum_+=s.faces[i][1]
		terms.append(str(s.faces[i][1]))
	var expression=" + ".join(terms)
	if shown>s.faces.size():
		sum_+=s.bonus
		expression+=addend(s.bonus)
	return {"n":shown,"value":sum_,"done":shown==s.count,"expression":expression}

static func jewel(v,c,r,tint):
	v.draw_colored_polygon(PackedVector2Array([c+Vector2.UP*r,c+Vector2.RIGHT*r,c+Vector2.DOWN*r,c+Vector2.LEFT*r]),tint)

static func paint(v,font,s,extent,t,marked=[]):
	var grid=grid_layout(s.faces.size(),extent,marked)
	var k=grid.k
	var box=grid.box
	var origin=box.position
	var well=grid.well
	var center=box.get_center()
	var right=Vector2(well.end.x+72*k,center.y)
	var progress=tally(s,t)
	var color=Color("#ffc56d") if s.crit else MINT
	var line=color if progress.done else GOLD
	var finish=clampf((t-s.complete)/.31,0,1)
	var punch=sin(PI*finish)
	v.draw_rect(Rect2(origin+Vector2(2,5)*k,box.size),Color("#070b16ab"))
	v.draw_rect(box,Color("#0c1221fc"))
	v.draw_rect(box,Color(line,.92),false,maxf(1.2,k*1.68))
	v.draw_rect(box.grow(-4*k),Color("#52607d99"),false,1)
	for j in [1,-1]:
		for i in [1,-1]:jewel(v,center+Vector2(i,j)*(box.size*.5-Vector2.ONE*10*k),3*k,line)
	v.draw_rect(well,Color("#19263c"))
	v.draw_rect(well.grow(-1),Color("#34415b"),false,1)
	Tray.text(v,font,Vector2(well.get_center().x,origin.y+25*k),s.title,22*k,TEXT,well.size.x-26*k)
	Tray.text(v,font,Vector2(right.x,origin.y+26*k),s.tag,15*k,Color("#ffbb71") if s.crit else GOLD,114*k)
	var rule=right.x-64*k
	for side in [-1,1]:
		var y=center.y+side*well.size.y*.45
		v.draw_line(Vector2(rule,center.y),Vector2(rule,y),Color("#475473"),k,true)
		jewel(v,Vector2(rule,y),2.5*k,line)
	if s.formula.length()>13:
		var pieces=s.formula.split(" + ")
		var cut=ceili(pieces.size()*.5)
		Tray.text(v,font,right-Vector2(0,49*k)," + ".join(pieces.slice(0,cut)),15*k,GOLD,115*k)
		Tray.text(v,font,right-Vector2(0,33*k),"+ "+" + ".join(pieces.slice(cut)),15*k,GOLD,115*k)
	else:Tray.text(v,font,right-Vector2(0,42*k),s.formula,19*k,GOLD,113*k)
	var number=str(progress.value) if progress.n else "…"
	var ink=color if progress.done else TEXT if progress.n else MUTED
	Tray.text(v,font,right+Vector2(0,1.5*k),number,(53+8*punch)*k,ink,115*k)
	Tray.text(v,font,right+Vector2(0,43*k),"TOTAL" if progress.done else "ADDING" if progress.n else "ROLLING",16*k,ink,115*k)
	var desc="Before saves" if s.shared else "Damage roll"
	if progress.n:
		desc=progress.expression+("  =  "+str(s.total) if progress.done else "")
		if desc.length()>58:desc="%d dice  •  %d"%( [mini(progress.n,s.faces.size()),s.sum if progress.done else progress.value] )+(addend(s.bonus)+"  =  "+str(s.total) if progress.done else "")
	var footer=Vector2(center.x,box.end.y-24*k)
	Tray.text(v,font,footer,desc,19*k,color if progress.done else MUTED,box.size.x-44*k)
	var all=[]
	for j in s.faces.size():
		var lag=.127*fposmod(j*.613,1)
		if t<lag:continue
		var span=STEP-lag-.104*fposmod(j*.377,1)
		var u=clampf((t-lag)/span,0,1)
		var r=grid.r*(.82+.18*smoothstep(0,.3,u))
		var bump=1.0-smoothstep(0,.17,t-(STEP+.055+s.period*(j+1))) if progress.n>j else 0.0
		var state=Solid.flight(j,grid.slots[j],r,u,well)
		state.index=j
		state.u=u
		state.r=r
		state.bump=bump
		all.append(state)
		Solid.Twenty.shadow(v,state.ground+Vector2(.04,.7)*r,r*.89,.9/(1+state.rise/maxf(1,r)))
	all.sort_custom(func(a,b):return a.rise<b.rise)
	for die in all:
		var pair=s.faces[die.index]
		var r=die.r*(1+.096*die.bump)
		var c=die.pos-Vector2(0,r*.076*die.bump)
		if progress.n>die.index:
			v.draw_circle(c,r*1.09,Color(color,.055+.18*die.bump))
			if die.bump>.04:v.draw_arc(c,r*1.08,0,TAU,28,Color(color,die.bump),maxf(1,k*1.7),true)
		if pair[0] in Solid.TINTS:
			var rotation=die.rot
			if pair[0]==6:
				var phase=die.index*2.4
				rotation=Basis(Vector3.BACK,.143*sin(phase-.31))*Basis(Vector3.RIGHT,.076*cos(phase))*rotation
			Solid.draw(v,font,pair[0],pair[1],c,r,rotation,die.bump)
		elif pair[0]==20:Solid.Twenty.toss(v,font,c,0,r,pair[1],die.u)
		elif pair[0]==3:Solid.draw(v,font,6,pair[1],c,r,die.rot,die.bump)
		else:
			v.draw_circle(c,r*.87,Color("#334d6b"))
			v.draw_arc(c,r*.87,0,TAU,20,GOLD,1.4,true)
			Tray.text(v,font,c,str(pair[1]) if die.u>.86 else "d"+str(pair[0]),r*.81,TEXT,r)


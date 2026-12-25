extends RefCounted

const TITLE="Spiritual Weapon"
const GOLD=Color("#ffd888")
const AQUA=Color("#93ffef")

# A force effect has a position and an owner, but no initiative, HP, flanking
# or opportunity attacks. Creatures can pass through its square.
static func open_square(g,p):
	if p.x<0 or p.y<0 or p.x>=g.map_size.x or p.y>=g.map_size.y:return false
	return g.terrain.get(p,"") not in ["wall","arcane"] and g.occupant(p)<0 and not g.units.any(func(u):return u.has("spirit") and u.spirit.pos==p)

static func available(g,i):
	var h=g.units[i]
	return h.has("spirit") and h.hp>0 and not h.get("lethargy",false) and not h.has("guest_key") and (not h.bonus_spent or h.spirit.get("strike",false))

static func aiming(g):
	return g.spell_choice==TITLE and g.spell_payment=="spirit"

static func targets(g,i):
	var out=[]
	var from=g.units[i].spirit.pos
	for j in g.units.size():
		var t=g.units[j]
		if t.hero or t.hp<=0 or t.hidden or not g.present(j):continue
		if g.footprint_cells(j,t.pos).any(func(p):return g.distance_ft(from,p)<=5 and g.visible_between(from,p)):
			out.append(j)
	return out

static func moves(g,i):
	var h=g.units[i]
	var out={}
	if h.bonus_spent:return out
	var wave=[h.spirit.pos]
	var visited={h.spirit.pos:true}
	for step in 4:
		var next=[]
		for p in wave:
			for x in range(-1,2):
				for y in range(-1,2):
					var q=p+Vector2i(x,y)
					if visited.has(q) or q.x<0 or q.y<0 or q.x>=g.map_size.x or q.y>=g.map_size.y:continue
					if g.terrain.get(q,"") in ["wall","arcane"] or not g.visible_between(p,q):continue
					if x and y and g.terrain.get(p+Vector2i(x,0),"") in ["wall","arcane"] and g.terrain.get(p+Vector2i(0,y),"") in ["wall","arcane"]:continue
					visited[q]=true
					next.append(q)
					if open_square(g,q):out[q]=(step+1)*5
		wave=next
	return out

static func summon(g,i,p,level,meta):
	var h=g.units[i]
	h.spirit={"pos":p,"level":level,"strike":true,"meta":meta}
	g.arena.focus_cell(p)
	g.combat_note("%s summons a Spiritual Weapon • %dd8 %+d force on a hit."%[h.name,level-1,g.Magic.modifier(g,h,"Spiritual Weapon")],"status")
	offer_strike(g,i)

static func offer_strike(g,i):
	if targets(g,i):
		g.spell_choice=TITLE
		g.spell_payment="spirit"
		g.combat_note("Select a highlighted enemy to strike now • no additional cost.","status")
	else:
		g.spell_choice=""
		g.combat_note("No enemy within 5 ft. Select the weapon on your next turn.","status")

static func select(g):
	var i=g.order[g.turn]
	if g.busy or g.finished or g.modal_pending or g.auto_combat or not available(g,i):return
	if aiming(g):
		g.cancel_targeting()
		return
	g.targeting=false
	g.spell_choice=TITLE
	g.spell_payment="spirit"
	g.arena.focus_cell(g.units[i].spirit.pos)
	g.refresh_combat()

static func update(g,i):
	var h=g.units[i]
	var b=g.spirit_button
	b.visible=h.has("spirit")
	if not b.visible:return
	b.disabled=g.end_button.disabled or not available(g,i)
	b.text="Cancel weapon selection" if aiming(g) else ("Spiritual Weapon  •  Strike" if h.spirit.strike else "Spiritual Weapon  •  Command")
	b.tooltip_text=tip(g,i)
	if aiming(g):
		g.action_status.text="Weapon • Click a gold target to strike" if h.bonus_spent else "Weapon • Move to teal or strike gold"
		g.spell_button.text="Cancel weapon selection"
		g.spell_button.tooltip_text="Leave weapon selection. A move already made still costs the bonus action."
	elif g.spell_choice==TITLE:
		g.action_status.text="Summon • Choose an empty square within 60 ft"

static func tip(g,i):
	var h=g.units[i]
	var next="Click to move up to 20 ft and/or strike an adjacent enemy for one bonus action."
	if h.bonus_spent:next="Click to make the included attack within 5 ft." if h.spirit.strike else "Already commanded this turn."
	if g.order[g.turn]!=i:next="Command on "+h.name+"’s turn."
	return "%s’s Spiritual Weapon • %dd8 %+d force • %d rounds left\n%s"%[h.name,h.spirit.level-1,g.Magic.modifier(g,h,"Spiritual Weapon"),(maxi(0,h.war_spirit_until-g.round_no) if h.has("war_spirit_until") else g.Focus.left(g,i)),next]

static func command(g,p):
	var i=g.order[g.turn]
	if not aiming(g) or g.busy or g.finished or g.auto_combat or g.modal_pending or not available(g,i):return
	var h=g.units[i]
	var s=h.spirit
	var j=g.occupant(p)
	if j<0:
		var options=moves(g,i)
		if not options.has(p):return
		h.bonus_spent=true
		s.pos=p
		s.strike=true
		g.play_sound("spell")
		g.combat_note("%s moves Spiritual Weapon %d ft • bonus action."%[h.name,options[p]],"status")
		offer_strike(g,i)
		g.refresh_combat()
		return
	if j not in targets(g,i):return
	h.bonus_spent=true
	s.strike=false
	g.spell_choice=""
	g.busy=true
	var epoch=g.generation
	g.refresh_combat()
	g.arena.focus_cell(s.pos)
	if g.Hazards.blocked(g,h.get("focus",{}).get("cast_origin",h.pos),s.level,g.units[j].pos,true):
		g.busy=false
		g.refresh_combat()
		return
	var mod=g.Magic.modifier(g,h,"Spiritual Weapon")
	var roll=await g.visible_attack(i,j,TITLE,mod+g.Progress.pb(h.level),false,5,epoch,s.get("meta","")=="Seeking Spell",s.pos)
	if epoch!=g.generation or roll.is_empty():return
	await g.MonsterFX.run(g,g.attack_profile(i,TITLE,"melee","force"),i,j,epoch,roll.hit,[],[],s.pos)
	if epoch!=g.generation:return
	if roll.hit:
		var dice=(s.level-1)*(2 if roll.critical else 1)
		var rolls=[]
		var dmg=mod
		var rerolls=maxi(1,g.mod(h.stats[5])) if s.get("meta","")=="Empowered Spell" else 0
		for k in dice:
			var d=g.rng.randi_range(1,8)
			if d<=4 and rerolls>0:
				d=g.adjust(h,"Empowered Spell",d,g.rng.randi_range(1,8))
				rerolls-=1
			rolls.append(d)
			dmg+=d
		dmg=g.Magic.Origin.damage_penalty(g,h,dmg)
		var giant=g.SpeciesCore.extra_on_hit(g,h,g.units[j],roll.critical)
		await g.Damage.play(g,epoch,TITLE,g.units[j].pos,g.Damage.same(8,rolls),maxi(0,dmg),roll.critical)
		if epoch!=g.generation:return
		var before=g.units[j].hp
		var total=g.element_damage(g.units[j],"force",maxi(0,dmg))+g.element_damage(g.units[j],giant.get("element",""),giant.get("amount",0))
		await g.wizard_damage(j,total,roll.critical,epoch,true,TITLE,i)
		if epoch==g.generation and g.units[j].hp<before:await g.ExtendedSpecies.life_drain(g,i,j,epoch)
		if epoch!=g.generation:return
		g.Kit.kill(g,h,g.units[j])
	g.busy=false
	g.arena.fx.clear()
	g.check_end()
	g.refresh_combat()

static func paint(a,g,start,size):
	for i in g.units.size():
		var h=g.units[i]
		if not h.has("spirit"):continue
		var center=start+(Vector2(h.spirit.pos)+Vector2.ONE*.5)*size
		var s=size
		if g.occupant(h.spirit.pos)>=0:
			center+=Vector2(.29,-.28)*size
			s*=.56
		var active=a.current==i and available(g,i)
		var selected=active and aiming(g)
		var edge=GOLD if selected else (AQUA if active else Color("#93a8c2"))
		a.draw_circle(center,s*.49,Color(edge,.25))
		a.draw_circle(center,s*.406,Color("#102839"))
		a.draw_circle(center,s*.414,edge,false,maxf(1,s*.043),true)
		# Draw the glowing blade, fuller, crossguard and pommel at any zoom.
		var axis=Vector2(.57,-.82)
		var side=Vector2(.82,.57)
		var hand=center-axis*s*.115
		a.draw_line(center-axis*s*.29,hand,GOLD,maxf(1,s*.07),true)
		a.draw_circle(center-axis*s*.29,s*.051,GOLD)
		a.draw_colored_polygon(PackedVector2Array([hand-side*s*.072,center+axis*s*.205-side*s*.06,center+axis*s*.345,center+axis*s*.205+side*s*.06,hand+side*s*.072]),AQUA)
		a.draw_line(hand,center+axis*s*.31,Color.WHITE,maxf(1,s*.042),true)
		a.draw_line(hand-side*s*.155,hand+side*s*.155,GOLD,maxf(1,s*.064),true)
		if selected:
			for j in a.targets:
				var t=g.units[j]
				var box=Rect2(start+Vector2(t.pos)*size,Vector2.ONE*size*int(t.get("footprint",1)))
				a.draw_rect(box.grow(-2),GOLD,false,maxf(2,size*.06))

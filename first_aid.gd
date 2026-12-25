extends RefCounted
# 2024 Help action: first aid, DC 10 Wisdom (Medicine), no healing.
static func targets(g,i):
	var out=[]
	if i<0 or i>=g.units.size():return out
	var a=g.units[i]
	if not a.hero or a.hp<=0 or a.get("dead",false) or a.get("incapacitated",false) or not g.present(i):return out
	for j in g.units.size():
		var t=g.units[j]
		if j==i or t.hero!=a.hero or t.hp!=0 or t.get("dead",false) or t.get("stable",false) or not g.present(j) or t.has("swallowed_by"):continue
		if g.unit_distance(i,j,a.pos,t.pos)<=5 and g.visible_between(a.pos,t.pos):out.append(j)
	return out

static func stabilize(t):
	if t.hp!=0 or t.get("dead",false):return false
	t.stable=true
	t.death_success=0
	t.death_failure=0
	return true

static func choose(g):
	if g.busy or g.finished or g.auto_combat or g.modal_pending or g.order.is_empty():return
	var i=g.order[g.turn]
	if g.Focus.normal(g.units[i])<=0:return
	var js=targets(g,i)
	if js.is_empty():return
	g.MapTargets.single(g,"Stabilize • Help action",func(j):return j in targets(g,i),func(j):await attempt(g,i,j),5)

static func attempt(g,i,j):
	if g.busy or g.finished or g.auto_combat or g.order.is_empty() or g.order[g.turn]!=i or j not in targets(g,i):return
	if not g.use_action():return
	g.busy=true
	g.refresh_combat()
	var epoch=g.generation
	var a=g.units[i];var t=g.units[j]
	var trace={"who":i}
	var die=g.ControlMagic.check(g,i,4,false,false,trace)
	var bonus=g.skill_modifier(a,"Medicine")
	var passed=die+bonus>=10
	var detail=t.name+(" is stable at 0 HP: unconscious, no death saves unless damaged." if passed else " is still dying and must continue death saves.")
	g.combat_note("%s • Stabilize %s • Wisdom (Medicine): d20 [%d] %+d = %d vs DC 10 • %s."%[a.name,t.name,die,bonus,die+bonus,"SUCCESS" if passed else "FAILURE"],"roll")
	await g.check_animation(t.pos,die+bonus,10,bonus,epoch,"STABILIZE • Medicine",{"tag":"STABLE" if passed else "STILL DYING","detail":detail,"burst":false},trace)
	if epoch!=g.generation:return
	if passed:stabilize(t)
	g.combat_note(detail,"status")
	g.busy=false
	g.refresh_combat()

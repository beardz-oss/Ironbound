extends RefCounted
static func swash(h):return h.get("subclass","")=="Swashbuckler" and h.get("level",1)>=3
static func duel(g,i,j):
	if not swash(g.units[i]) or g.unit_distance(i,j,g.units[i].pos,g.units[j].pos)>5:return false
	for k in range(g.units.size()):
		if k!=i and k!=j and g.present(k) and g.unit_distance(i,k,g.units[i].pos,g.units[k].pos)<=5:return false
	return true
static func attacked(g,i,j):
	var h=g.units[i]
	if not swash(h) or h.ranged or g.order[g.turn]!=i:return
	if h.get("footwork_stamp",-1)!=g.turn_stamp:h.footwork=[]
	h.footwork_stamp=g.turn_stamp
	if j not in h.footwork:h.footwork.append(j)
static func avoids(g,i,j):
	return g.units[i].get("footwork_stamp",-1)==g.turn_stamp and j in g.units[i].get("footwork",[])
static func cat(h):return h.get("race","")=="Tabaxi"
static func agility(g):
	if g.busy or g.finished or g.modal_pending:return
	var h=g.units[g.order[g.turn]]
	if not cat(h) or h.get("feline_spent",false) or h.remaining<=0:return
	h.feline_spent=true;h.feline_active=true
	h.remaining+=h.turn_speed*(1+h.get("dash_count",0))
	h.turn_speed*=2
	g.combat_note(h.name+" • FELINE AGILITY • speed doubled this turn. Move 0 feet on a later turn to recharge.")
	g.refresh_combat()
static func end_turn(h):
	if cat(h) and not h.get("feline_active",false) and not h.get("feline_moved",false):h.feline_spent=false
	h.erase("feline_active")
static func panache_owner(g,j):
	var t=g.units[j]
	var i=int(t.get("panache_owner",-1))
	if i<0 or i>=g.units.size():return -1
	if g.round_no>=t.get("panache_until",0) or not g.present(i) or g.unit_distance(i,j,g.units[i].pos,g.units[j].pos)>60:
		t.erase("panache_owner");return -1
	return i
static func panache(g,i,j):
	var h=g.units[i];var t=g.units[j]
	if not swash(h) or h.level<9 or g.unit_distance(i,j,g.units[i].pos,g.units[j].pos)>60 or t.stats[3]<6 or t.get("deafened",false) or h.get("silenced",false):return
	if not g.use_action():return
	var a=g.rng.randi_range(1,20)+g.skill_modifier(h,"Persuasion")
	var b=g.rng.randi_range(1,20)+g.mod(t.stats[4])
	g.combat_note("Panache • %s Persuasion %d vs %s Insight %d — %s"%[h.name,a,t.name,b,"TAUNTED" if a>b else "resisted"])
	if a>b:t.panache_owner=i;t.panache_until=g.round_no+10
static func break_panache(g,actor,target):
	var owner=panache_owner(g,target)
	if owner>=0 and actor!=owner and g.units[actor].hero==g.units[owner].hero:g.units[target].erase("panache_owner")

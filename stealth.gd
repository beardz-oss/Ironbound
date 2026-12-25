extends RefCounted

# Hide and Search use two distinct DCs in the 2024 rules.
const SpeciesCore=preload("res://species_core.gd")
const HIDE_DC=15
const HIGH_COVER=["boulder","tree","bookcase"]
const SILENT=["Counterspell","Demiplane","Hypnotic Pattern","Ice Knife","Illusory Script","Message","Mind Spike","Minor Illusion","Mislead","True Strike"]

static func opponents(g,i):
	var out=[]
	for j in g.units.size():
		var t=g.units[j]
		if t.hero!=g.units[i].hero and g.present(j) and t.hp>0:out.append(j)
	return out

static func modifier(g,u,skill):
	if u.hero and u.has("class") and u.has("level"):return g.skill_modifier(u,skill)
	if skill=="Stealth":
		return int(u.get("stealth",6 if not u.has("melee") or u.get("kind","") in ["Goblin","Goblin Warrior"] else g.mod(u.stats[1])))
	return int(u.get("perception",int(u.get("passive",10+g.mod(u.stats[4])))-10))

# Directly behind a tall obstacle the hider can duck completely out of view.
# An intervening low object, other creature or glancing edge is only half cover.
static func high_cover(g,origin,dest):
	var diff=origin-dest
	var steps=maxi(absi(diff.x),absi(diff.y))
	if steps<2:return false
	var delta=Vector2(diff)/float(steps)
	var offset=delta.round()
	return delta.distance_to(offset)<=.38 and g.terrain.get(dest+Vector2i(offset),"") in HIGH_COVER

# A creature can conceal a naturally stealthy halfling without becoming terrain.
static func creature_cover(g,hider,observer,where):
	var origin=g.units[observer].pos
	var steps=maxi(absi(origin.x-where.x),absi(origin.y-where.y))
	for k in range(1,steps):
		var cell=Vector2i(Vector2(where).lerp(Vector2(origin),float(k)/steps).round())
		var j=g.occupant(cell)
		if j>=0 and j!=hider and j!=observer and SpeciesCore.hide_behind(g.units[hider],g.units[j]):return true
	return false

# Tremorsense locates grounded creatures. It is deliberately not a visual sense.
static func tremor_location(g,observer,target,where=null):
	var o=g.units[observer];var t=g.units[target]
	if o.get("stonecunning_rounds",0)<=0 or o.get("flying",false) or t.get("flying",false):return false
	if where==null:where=t.pos
	if not SpeciesCore.stone_contact(g,o) or not SpeciesCore.stone_contact(g,t,where):return false
	return g.distance_ft(o.pos,where)<=60

# Explicit unlit maps can use darkness without confusing it with magical fog.
static func natural_darkness(g,observer,target,where=null):
	if not g.landscape.get("dark",false):return false
	if where==null:where=g.units[target].pos
	for bearer in g.units:
		if bearer.get("torch_lit",false) and g.distance_ft(bearer.pos,where)<=40:return false
	return g.distance_ft(g.units[observer].pos,where)>maxi(int(g.units[observer].get("darkvision",0)),maxi(SpeciesCore.darkvision(g.units[observer]),g.ExtendedSpecies.darkvision(g.units[observer])))

static func sense(g,observer,target,where=null,origin=null):
	var o=g.units[observer]
	var blind=int(o.get("blindsight",60 if o.get("kind","")=="Animated Armor" else 0))
	var true_range=int(o.get("truesight",0))
	if maxi(blind,true_range)<=0:return ""
	if where==null:where=g.units[target].pos
	if origin==null:origin=o.pos
	var dist=g.unit_distance(observer,target,origin,where)
	if dist>maxi(blind,true_range):return ""
	for a in g.footprint_cells(observer,origin):
		for b in g.footprint_cells(target,where):
			if not g.visible_between(a,b):continue
			if dist<=blind:return "Blindsight"
			if dist<=true_range and not g.Charms.blind(o) and not g.fog_between(a,b) and not high_cover(g,a,b):return "Truesight"
	return ""

# Special senses bypass invisibility only for the observer with that sense.
# They never remove the saved Stealth check for everyone else.
static func unseen(g,target,observer,where=null,origin=null):
	var t=g.units[target]
	if t.get("banished",false) or t.get("astral",false):return true
	if natural_darkness(g,observer,target,where) and sense(g,observer,target,where,origin)=="":return true
	if (t.get("spell_invisible",false) or t.has("potion_veil")) and not t.has("wisp_by") and not t.get("outlined",false) and not g.units[observer].get("chaos_sight",false):
		return sense(g,observer,target,where,origin)==""
	if g.units[target].get("chaos_invisible",false) and not g.units[observer].get("chaos_sight",false):return sense(g,observer,target,where,origin)==""
	return g.units[target].hidden and sense(g,observer,target,where,origin)==""

static func seen_foes(g,i):
	var out=[]
	for j in opponents(g,i):
		if not unseen(g,j,i):out.append(j)
	return out

static func blocker(g,i,where):
	if g.units[i].get("outlined",false):return "Faerie Fire outlines you in light."
	if g.units[i].has("wisp_by"):return "Starry Wisp outlines you in light."
	var rivals=opponents(g,i)
	if not rivals:return "No opponents in the encounter."
	var concealed=g.fog.has(where)
	for j in rivals:
		var foe=g.units[j]
		var special=sense(g,j,i,where)
		if special!="":return foe.name+" can see you with "+special+"."
		for a in g.footprint_cells(j,foe.pos):
			for b in g.footprint_cells(i,where):
				if not g.visible_between(a,b) or high_cover(g,a,b) or creature_cover(g,i,j,where) or natural_darkness(g,j,i,where):
					concealed=true
					continue
				if g.fog_between(a,b) or g.Charms.blind(foe):continue
				return foe.name+" has a clear view."
	return "" if concealed else "You need heavy obscurement or substantial cover."

static func eligible(g,i):
	var u=g.units[i]
	return u.hp>0 and not u.hidden and not u.get("lethargy",false) and g.present(i) and blocker(g,i,u.pos)==""

static func bonus_hide(g,i):
	return g.units[i].hero and g.class_index(i)==3 and g.hero_level(i)>=2

static func hint(g,i):
	var u=g.units[i]
	if u.hidden:return "Hidden • Invisible • Search DC %d. You can move into the open.\nAn attack roll, loud noise, verbal spell or successful Search ends Hide."%u.stealth_roll
	var why=blocker(g,i,u.pos)
	var prefix=why+"\n" if why!="" else "Concealed. "
	return prefix+"Roll Dexterity (Stealth) d20 %s vs DC 15.\nBreak every enemy’s sight behind a wall, directly behind tall cover\nor in heavy fog. Half cover is insufficient."%g.signed(modifier(g,u,"Stealth"))

static func route_warning(g,i,route):
	if not g.units[i].hidden:return ""
	var foes=opponents(g,i)
	for p in route:
		for j in foes:
			var special=sense(g,j,i,p)
			if special!="" and sense(g,j,i)=="":
				return "%s can see you at (%d, %d) with %s. You will still be hidden from other enemies without special senses."%[g.units[j].name,p.x+1,p.y+1,special]
	return ""

# A passing foe should not spend a player's hidden attack automatically.
static func reaction(g,attacker,mover):
	var u=g.units[attacker]
	if not u.hero or not u.hidden or u.has("guest_key") or g.auto_combat:return true
	if g.modal_pending:return false
	var result={"take":false}
	var msg="%s can strike %s as they pass.\nAttacking will end Hidden, even on a miss."%[u.name,g.units[mover].name]
	var dialog=g.confirm_combat("Opportunity attack",msg,func():result.take=true)
	dialog.ok_button_text="Attack"
	dialog.cancel_button_text="Stay hidden"
	await dialog.tree_exited
	return result.take

# Alert only when a special sense begins to see a hidden party member.
static func new_sight(g,mover,step):
	var moving=g.units[mover]
	if moving.hero and not moving.hidden:return []
	var out=[]
	for j in opponents(g,mover):
		var hero=mover if moving.hero else j
		if not g.units[hero].hidden:continue
		var foe=j if moving.hero else mover
		var special=sense(g,foe,hero,step if moving.hero else null,null if moving.hero else step)
		if special!="" and sense(g,foe,hero)=="":
			out.append([hero,foe,special])
			if moving.hero:break
	return out

static func hide_unit(g,i):
	if not eligible(g,i):return
	var u=g.units[i]
	var epoch=g.generation
	var dc=HIDE_DC
	var bonus=modifier(g,u,"Stealth")
	var trace={"who":i}
	var rolled=g.ExtendedSpecies.check_roll(g,u,"Stealth")
	trace.merge(rolled)
	var die=rolled.die
	var score=die+bonus
	await g.check_animation(u.pos,score,dc,bonus,epoch,"STEALTH",{},trace)
	if epoch!=g.generation:return
	u.stealth_roll=score
	u.hidden=score>=dc
	if u.hidden:
		u.hidden_at=u.pos
		g.Records.add(u,"hidden")
	if u.hidden:g.combat_note(u.name+" • HIDDEN • Search DC "+str(score),"status")

static func verbal(n,meta=""):
	return meta!="Subtle Spell" and n not in SILENT

static func spell_warning(u,n,meta=""):
	if not u.hidden or not verbal(n,meta):return ""
	return "%s has a verbal component. %s will lose Hidden before the spell takes effect."%[n,u.name]

static func cast(g,u,n,meta=""):
	g.Potions.reveal(g,u,"cast "+n)
	u.erase("chaos_invisible")
	if verbal(n,meta):reveal(g,u,"verbal component of "+n)

static func reveal_attack(g,u,action):
	g.Potions.reveal(g,u,"attacked")
	reveal(g,u,"attack roll • "+action)

static func reveal(g,u,action):
	if not u.hidden:return
	u.hidden=false
	u.erase("hidden_at")
	g.combat_note("%s loses Hidden • %s."%[u.name,action],"status")

static func candidates(g,i,cells=null):
	var out=[]
	var o=g.units[i]
	for j in opponents(g,i):
		var t=g.units[j]
		if not t.hidden:continue
		if tremor_location(g,i,j):out.append(j);continue
		if not unseen(g,j,i):continue
		var close=g.unit_distance(i,j,o.pos,t.pos)<=10
		for p in g.footprint_cells(j,t.pos):
			if cells!=null and not cells.has(p):continue
			if not g.visible_between(o.pos,p):continue
			if not close and g.fog and g.fog_between(o.pos,p):continue
			out.append(j)
			break
	return out

# A search costs an action, not an action per opponent. Roll once, then
# compare the same roll to each saved Stealth total in the searched area.
static func resolve(g,i,targets,epoch,method="Search"):
	var o=g.units[i]
	if not targets or o.hp<=0 or epoch!=g.generation:return
	var wounded=targets.filter(func(j):return g.units[j].hp<g.units[j].max_hp)
	if not wounded.is_empty() and wounded.size()!=targets.size() and g.ExtendedSpecies.has(o,"Supernatural Senses"):
		await resolve(g,i,wounded,epoch,method)
		if epoch==g.generation:await resolve(g,i,targets.filter(func(j):return j not in wounded),epoch,method)
		return
	if g.Charms.deaf(o):
		targets=targets.filter(func(j):return not g.Charms.blind(o) and not g.fog_between(o.pos,g.units[j].pos) and not high_cover(g,o.pos,g.units[j].pos))
		if not targets:
			g.combat_note(o.name+" • Deafened • Cannot locate targets by sound.")
			return
	var bonus=modifier(g,o,"Perception")
	var die=g.ExtendedSpecies.check_roll(g,o,"Perception",{"wounded":not wounded.is_empty()},o.has("odd_5")).die
	var score=die+bonus
	g.arena.focus_point(g.MonsterFX.center(o))
	g.combat_note("%s • %s • Perception d20 %d %s = %d"%[o.name,method,die,g.signed(bonus),score],"roll")
	await g.flash(o.pos,"ability","%s  •  %d"%[method.to_upper(),score],epoch,.72)
	if epoch!=g.generation:return
	for j in targets:
		var t=g.units[j]
		if not t.hidden or t.hp<=0:continue
		var detail="%s • Perception %d vs DC %d"%[o.name,score,t.stealth_roll]
		if score<t.stealth_roll and not tremor_location(g,i,j):
			g.combat_note(detail+" • "+t.name+" stays hidden.","status")
			continue
		t.hidden=false
		t.erase("hidden_at")
		g.arena.focus_point(g.MonsterFX.center(t))
		g.arena.queue_redraw()
		await g.announce(j,"Spotted",epoch,detail,1.85)
		if epoch!=g.generation:return

static func search(g):
	if g.busy or g.finished or g.modal_pending or not g.order:return
	var i=g.order[g.turn]
	var u=g.units[i]
	if not u.hero or u.hp<=0 or u.has("guest_key") or g.auto_combat:return
	var targets=candidates(g,i)
	if not targets or not g.use_action():return
	g.busy=true
	g.refresh_combat()
	var epoch=g.generation
	await resolve(g,i,targets,epoch)
	if epoch!=g.generation:return
	g.busy=false
	g.refresh_combat()

# Use witnessed damage this fight, active magic and the danger of the best
# available attack. No peeking at the hidden character’s roll to decide.
static func threat(u):
	var dealt=maxi(0,int(u.get("career",{}).get("damage",0))-int(u.get("damage_at_entry",0)))
	return minf(3.0,float(dealt)/12.0)+1.0*int(u.has("focus"))+.5*int(u.get("ranged",false))

static func search_chance(g,i,plan,enemies):
	var u=g.units[i]
	if g.Focus.normal(u)<=0 or u.hidden:return 0.0
	var targets=candidates(g,i)
	if not targets:return 0.0
	if not enemies:return 1.0
	var hidden_threat=0.0
	for j in targets:hidden_threat=maxf(hidden_threat,threat(g.units[j]))
	var danger=0.0
	for j in enemies:
		var t=g.units[j]
		if g.unit_distance(i,j,u.pos,t.pos)<=5 and g.visible_between(u.pos,t.pos):return 0.0
		danger=maxf(danger,threat(t))
	if plan.get("mode","")=="breath" or plan.get("targets",[]).size()>1:return 0.0
	if plan.get("count",1)>1 and hidden_threat<=danger+1.0:return 0.0
	if plan.has("target") and plan.score>=g.units[plan.target].hp:return 0.0
	var urgency=.48 if plan.mode=="advance" else .16-minf(.16,plan.score*.009)
	var instinct=clampi(modifier(g,u,"Perception"),-2,8)*.022
	var chance=clampf(urgency+instinct+.14*(hidden_threat-danger),.0,.80)
	# Once one foe has looked this round, others usually keep fighting.
	for ally in g.units:
		if ally.hero==u.hero and ally.get("searched_round",-1)==g.round_no:return chance*.15
	return chance

# With no visible opponents, approach a last known position before searching.
static func investigate(g,i,epoch):
	var u=g.units[i]
	if u.hp<=0 or g.Focus.normal(u)<1:return
	var targets=candidates(g,i)
	if not targets and u.remaining>0 and not u.get("restrained",false):
		var traces=[]
		for j in opponents(g,i):
			var t=g.units[j]
			if t.hidden:traces.append(t.get("hidden_at",u.pos))
		if traces:
			var route=[]
			var best=INF
			for last in traces:best=minf(best,g.distance_ft(u.pos,last)*100)
			var options=g.paths(i,u.remaining)
			for p in options:
				for last in traces:
					var rank=g.distance_ft(p,last)*100+options[p].cost
					if rank<best:
						best=rank
						route=options[p].path
			if route:
				await g.move_route(i,route,epoch)
				if epoch!=g.generation or u.hp<=0:return
				targets=candidates(g,i)
	if not targets:
		if g.Focus.spend(u,false):u.dodging=true
		g.combat_note(u.name+" cannot see a target and takes Dodge.","status")
		return
	if not g.Focus.spend(u,false):return
	u.searched_round=g.round_no
	await resolve(g,i,targets,epoch)

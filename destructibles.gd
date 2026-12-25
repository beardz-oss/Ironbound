extends RefCounted
# Destructible battlefield objects: carts, barrels, barricades and the like.
# Each occupied square is its own object with HP/AC, stored in landscape.objects
# so it rides along with the existing battle snapshot (landscape is saved).
# Destroyed objects become rubble (difficult, passable) and open the lane.
const PROPS={
	"cart":{"hp":27,"ac":13,"name":"Cart"},
	"minecart":{"hp":27,"ac":13,"name":"Minecart"},
	"barrel":{"hp":13,"ac":12,"name":"Barrel"},
	"crate":{"hp":13,"ac":12,"name":"Crate"},
	"chest":{"hp":13,"ac":12,"name":"Chest"},
	"table":{"hp":13,"ac":12,"name":"Table"},
	"chair":{"hp":13,"ac":12,"name":"Chair"},
	"bed":{"hp":13,"ac":12,"name":"Bed"},
	"pew":{"hp":13,"ac":12,"name":"Pew"},
	"coffin":{"hp":13,"ac":12,"name":"Coffin"},
	"counter":{"hp":13,"ac":12,"name":"Counter"},
	"log pile":{"hp":13,"ac":12,"name":"Log pile"},
	"split rail":{"hp":13,"ac":12,"name":"Split rail"},
	"bookcase":{"hp":27,"ac":13,"name":"Bookcase"},
	"fallen trunk":{"hp":27,"ac":13,"name":"Fallen trunk"},
	"post":{"hp":27,"ac":13,"name":"Post"},
	"well":{"hp":27,"ac":15,"name":"Well"},
	"crystal":{"hp":27,"ac":13,"name":"Crystal"},
	"ice crystal":{"hp":27,"ac":13,"name":"Ice crystal"},
	"altar":{"hp":27,"ac":13,"name":"Altar"},
	"throne":{"hp":27,"ac":13,"name":"Throne"},
	"armor stand":{"hp":13,"ac":12,"name":"Armor stand"},
	"sarcophagus":{"hp":45,"ac":15,"name":"Sarcophagus"},
	"anvil":{"hp":45,"ac":15,"name":"Anvil"},
	"broken column":{"hp":45,"ac":15,"name":"Broken column"},
	"boulder":{"hp":90,"ac":17,"name":"Boulder"},
	"tree":{"hp":45,"ac":13,"name":"Tree"},
	"statue":{"hp":90,"ac":17,"name":"Statue"},
	"obelisk":{"hp":90,"ac":17,"name":"Obelisk"},
	"masonry":{"hp":90,"ac":17,"name":"Masonry"}}
const WOOD=["cart","minecart","barrel","crate","chest","table","chair","bed","pew","coffin","counter","log pile","split rail","bookcase","fallen trunk","post","armor stand","throne"]

static func spec_for(g,p):
	var skin:String=str(g.landscape.get("cells",{}).get(p,""))
	if PROPS.has(skin):
		var s:Dictionary=(PROPS[skin] as Dictionary).duplicate()
		s.kind=skin
		return s
	var kind:String=str(g.terrain.get(p,""))
	if PROPS.has(kind):
		var s2:Dictionary=(PROPS[kind] as Dictionary).duplicate()
		s2.kind=kind
		return s2
	return {}

static func objects(g) -> Dictionary:
	if not g.landscape.has("objects") or not (g.landscape.objects is Dictionary):g.landscape.objects={}
	return g.landscape.objects

static func object_at(g,p) -> Dictionary:
	var store:Dictionary=objects(g)
	if store.has(p):
		var o:Dictionary=store[p]
		if int(o.get("hp",0))<=0:
			store.erase(p)
			return {}
		return o
	var spec:Dictionary=spec_for(g,p)
	if spec.is_empty():return {}
	var made:Dictionary=spec.duplicate()
	made.hp=int(spec.hp)
	made.max_hp=int(spec.hp)
	store[p]=made
	return made

static func is_destructible(g,p) -> bool:
	return not object_at(g,p).is_empty()

static func status(g,p) -> String:
	var o:Dictionary=object_at(g,p)
	if o.is_empty():return ""
	return "%s %d/%d HP \u00b7 AC %d - smash it!"%[str(o.name),int(o.hp),int(o.max_hp),int(o.ac)]

static func damage(g,p,amount,element="bludgeoning") -> int:
	var o:Dictionary=object_at(g,p)
	if o.is_empty() or amount<=0:return 0
	if element=="poison":
		g.combat_note("%s is immune to poison damage."%str(o.name),"damage")
		return 0
	var note:=""
	if element=="fire" and str(o.get("kind","")) in WOOD:
		amount*=2
		note=" (fire doubles against wood)"
	var taken:int=mini(int(o.hp),maxi(0,int(amount)))
	o.hp=int(o.hp)-taken
	if is_instance_valid(g.arena):g.arena.focus_cell(p)
	if int(o.hp)<=0:
		objects(g).erase(p)
		g.terrain[p]="rubble"
		if g.landscape.has("cells"):g.landscape.cells[p]="rubble"
		g.combat_note("%s smashed to splinters! The lane opens."%str(o.name)+note,"damage")
		g.play_sound("hit")
	else:
		g.combat_note("%s - %d %s damage%s - %d/%d HP remaining."%[str(o.name),taken,element,note,int(o.hp),int(o.max_hp)],"damage")
	if is_instance_valid(g.arena):g.arena.queue_redraw()
	return taken

static func nearest_origin(g,index,p) -> Vector2i:
	var best:Vector2i=g.units[index].pos
	var score:int=99999
	for c in g.footprint_cells(index,g.units[index].pos):
		var d:int=g.distance_ft(c,p)
		if d<score:score=d;best=c
	return best

static func smash_target(g,index) -> Dictionary:
	var u:Dictionary=g.units[index]
	if u.hp<=0 or u.get("dead",false):return {}
	var reach:int=g.melee_reach(index)
	var bryn:bool=g.landscape.get("bryn_ramparts",false)
	var gate_center:Vector2i=Vector2i(20,10)
	var best:Dictionary={}
	var best_score:int=99999
	for p in g.terrain.keys():
		if not is_destructible(g,p):continue
		var from:Vector2i=nearest_origin(g,index,p)
		var dist:int=g.distance_ft(from,p)
		if dist>reach:continue
		if not g.visible_between(from,p):continue
		var score:int=g.distance_ft(p,gate_center) if bryn else dist
		if score<best_score:
			best_score=score
			best={"cell":p,"distance":dist,"origin":from}
	return best

static func attack(g,index,cell,epoch) -> bool:
	if epoch!=g.generation or index<0 or index>=g.units.size():return false
	var u:Dictionary=g.units[index]
	if u.hp<=0 or u.get("dead",false) or not is_destructible(g,cell):return false
	var origin:Vector2i=nearest_origin(g,index,cell)
	var dist:int=g.distance_ft(origin,cell)
	var ranged:bool=dist>g.melee_reach(index) and not u.get("flying",false)
	var data:Array=[]
	var count:int=1
	var element:String="bludgeoning"
	if u.hero:
		var wd:Dictionary=g.weapon_data(index)
		if wd.is_empty():return false
		data=[wd.name,int(wd.dice),int(wd.sides),int(wd.bonus),int(wd.damage),int(wd.normal),int(wd.long)]
		element=g.Inspect.base_type(g,str(wd.name),u.ranged)
	else:
		var w:Dictionary=g.Planner.weapon(g,index,ranged)
		if w.is_empty() or not w.has("data"):return false
		g.set_loadout(index,ranged)
		if u.ranged!=ranged:return false
		data=(w.data as Array).duplicate()
		count=maxi(1,int(w.get("n",1)))
		if u.get("spell_slow",false):count=1
		element=str(u.get("ranged_element" if ranged else "melee_element", w.get("element","bludgeoning")))
	if not u.hero:
		u.actions_left=0
		u.acted=true
	g.combat_note("%s swings at the %s!"%[u.name,str(object_at(g,cell).get("name","obstacle"))],"status")
	if is_instance_valid(g.arena):g.arena.focus_cell(cell)
	for swing in count:
		if epoch!=g.generation or not is_destructible(g,cell):break
		var o:Dictionary=object_at(g,cell)
		var adv:Array=[]
		var dis:Array=[]
		if u.get("reckless",false) and not ranged:adv.append("Reckless Attack")
		if g.Bestiary.poisoned(u):dis.append("Poisoned")
		if g.Charms.blind(u):dis.append("Blinded attacker")
		if u.get("prone",false):dis.append("Attacker prone")
		if u.get("restrained",false):dis.append("Attacker restrained")
		if ranged:
			if dist>int(data[5]):dis.append("Long range (%d ft; normal %d ft)"%[dist,int(data[5])])
			if g.threatened(index):dis.append("Hostile creature within 5 ft of ranged attacker")
		g.log_roll_reasons({"adv":adv,"dis":dis})
		var mode:int=int(not adv.is_empty())-int(not dis.is_empty())
		var first:int=g.rng.randi_range(1,20)
		var second:int=g.rng.randi_range(1,20) if mode!=0 else first
		var roll:int=maxi(first,second) if mode>0 else mini(first,second) if mode<0 else first
		var ac:int=int(o.ac)
		var critical:bool=roll==20
		var hit:bool=roll!=1 and (critical or roll+int(data[3])>=ac)
		var verdict:String="CRITICAL HIT!" if critical else "HIT!" if hit else "MISS"
		var natural:String=str(roll) if mode==0 else "[%d, %d] -> %d"%[first,second,roll]
		var report:String="%s attacks %s (%s): d20 %s %+d = %d vs AC %d -> %s"%[u.name,str(o.name),str(data[0]),natural,int(data[3]),roll+int(data[3]),ac,verdict]
		g.Effects.clear_penalty(u,"sap")
		g.Stealth.reveal_attack(g,u,str(data[0]))
		await g.Dice.play(g,epoch,g.Dice.build(first,second,mode,int(data[3]),ac,str(data[0])+" -> "+str(o.name),verdict,hit,"AC",critical),cell,report)
		if epoch!=g.generation:return true
		var art:Dictionary=g.attack_profile(index,str(data[0]),"ranged" if ranged else "melee")
		var cue:String="critical" if critical else ("hit" if hit else "miss")
		if ranged and str(data[0]).to_lower().contains("rock") and not hit:cue="throw"
		await g.MonsterFX.run(g,art,index,-1,epoch,hit,[],[],origin,cue,cell)
		if epoch!=g.generation:return true
		if not hit:continue
		var pool:Array=[]
		var amount:int=int(data[4])
		for die in int(data[1])*(2 if critical else 1):
			var face:int=g.rng.randi_range(1,int(data[2]))
			amount+=face
			g.Damage.record(pool,int(data[2]),face)
		amount=maxi(0,amount)
		await g.Damage.play(g,epoch,str(data[0])+" -> "+str(o.name),cell,pool,amount,critical)
		if epoch!=g.generation:return true
		damage(g,cell,amount,element)
	return true

static func draw(view,start,s):
	if not view.battle:return
	var store:Dictionary=view.battle.landscape.get("objects",{})
	var font:Font=ThemeDB.fallback_font
	for p in store.keys():
		var o:Dictionary=store[p]
		if int(o.get("hp",0))<=0:continue
		var center:Vector2=start+(Vector2(p)+Vector2.ONE*.5)*s
		var frac:float=clampf(float(o.hp)/maxf(1.0,float(o.max_hp)),0.0,1.0)
		view.draw_rect(Rect2(center+Vector2(-s*.31,s*.40),Vector2(s*.62,maxf(3.0,s*.09))),Color('#242b2b'))
		view.draw_rect(Rect2(center+Vector2(-s*.31,s*.40),Vector2(s*.62*frac,maxf(3.0,s*.09))),Color('#91c77b') if frac>.3 else Color('#e26d5a'))
		if s>30.0:
			var hp_label:String="%d/%d"%[int(o.hp),int(o.max_hp)]
			var hp_size:int=maxi(8,int(s*.21))
			var hp_width:float=font.get_string_size(hp_label,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size).x
			var hp_pos:Vector2=center+Vector2(-hp_width/2,s*.30)
			view.draw_rect(Rect2(hp_pos+Vector2(-2,-hp_size),Vector2(hp_width+4,hp_size+3)),Color('#182229'))
			view.draw_string(font,hp_pos,hp_label,HORIZONTAL_ALIGNMENT_LEFT,-1,hp_size,Color.WHITE)


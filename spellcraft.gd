extends RefCounted

const LIST=["Shillelagh","True Strike","Chromatic Orb","Ensnaring Strike","Grease","Hideous Laughter","Searing Smite","Mirror Image","Heat Metal","Blindness/Deafness","Call Lightning","Fear","Slow","Banishment","Greater Invisibility","Wall of Fire","Fire Shield","Cloudkill","Globe of Invulnerability","Irresistible Dance"]
const FIELD_BUFFS=["Mirror Image","Shillelagh","Fire Shield","Greater Invisibility"]
const STRIKES=["Ensnaring Strike","Searing Smite"]
const SELF=["Mirror Image","Shillelagh","Globe of Invulnerability","Fire Shield"]
const EXTRA=["Hideous Laughter","Blindness/Deafness","Banishment"]
const STAFF=["Quarterstaff","Club","Gulthias Staff","Staff of Frost"]
const ELEMENTS=["Acid","Cold","Fire","Lightning","Poison","Thunder"]
const MODES={
	"Thorn Whip":["Pull target up to 10 ft","Do not pull"],
	"Lesser Restoration":["Paralyzed","Poisoned","Blinded","Deafened"],
	"Greater Restoration":["Restore lost Strength","Restore maximum HP"],
	"Shillelagh":["Force • casting ability","Bludgeoning • casting ability","Force • Strength","Bludgeoning • Strength"],
	"True Strike":["Radiant damage","Normal weapon damage"],
	"Chromatic Orb":ELEMENTS,
	"Fire Shield":["Warm • resist cold, return fire","Chill • resist fire, return cold"],
	"Blindness/Deafness":["Blindness • lose sight","Deafness • lose hearing"],
	"Wall of Fire":["Line • choose start, end, then hot side","20 ft ring • hot inside","20 ft ring • hot outside"]
}

static func metal(t):
	var items=[]
	for key in ["Armor","Main hand","Off hand"]:
		var item=str(t.get("equipment",{}).get(key,""))
		if key=="Armor" and item=="":item=str(t.get("metal_armor",""))
		if not item:continue
		var metal_item=false
		for word in ["sword","scimitar","dagger","sickle","axe","mace","morningstar","flail","glaive","hammer","plate","mail","chain","cuirass","rapier","trident","pike","metal","halberd","lance","spear","javelin","falchion","blade","pick","breastplate","shield"]:
			if word in item.to_lower():metal_item=true;break
		if not metal_item or "wooden" in item.to_lower():continue
		items.append({"slot":key,"item":item})
	return items

static func armed(h):
	return h.get("equipment",{}).get("Main hand","")

static func allowed(g,h,n):
	if n=="Shillelagh":return armed(h) in STAFF
	if n=="True Strike":return (armed(h) in g.WEAPONS or armed(h) in g.Bag.WEAPON_DICE) and g.shop_usable(h,armed(h)) and not g.Wild.active(h)
	return n not in STRIKES

static func valid(g,i,n,p):
	var h=g.units[i]
	if n=="Wall of Fire":return g.Hazards.valid_wall(g,i,p,h.get("spell_mode",0))
	if n in SELF:return h.pos==p
	if n=="Grease":return g.Hazards.floor_cell(g,p)
	if n=="Call Lightning":
		var under=h.pos.distance_squared_to(p)<=144
		if g.slot_level==-4:under=p in h.get("focus",{}).get("cells",[])
		return under and not g.Charms.blind(h) and not g.fog_between(h.pos,p)
	if n in ["Cloudkill","Slow"]:return true
	if n=="Fear":return p!=h.pos
	var j=g.occupant(p)
	if j<0 or not g.present(j):return false
	var t=g.units[j]
	if n=="Greater Invisibility":return t.hero
	if t.hero or t.hp<=0:return false
	if n=="True Strike":return g.legal_attack(i,j)
	if n=="Chromatic Orb":return not g.Stealth.unseen(g,j,i)
	if not g.Charms.visible(g,i,j):return false
	if n=="Heat Metal":return not metal(t).is_empty()
	return true

static func plan(g,i,n,p,l,meta,confirmed):
	var h=g.units[i]
	var mode=h.get("spell_mode",0)
	var r={"targets":[],"mode":mode,"careful":[]}
	var rank=g.Magic.cast_level(h,n,l)
	var resume=func(ids):
		if g.spell_choice!=n or g.slot_level!=l:return
		r.targets=ids
		g.Magic.cast(g,p,confirmed,r)
	var j=g.occupant(p)
	if n in SELF:r.targets=[i]
	if n in g.Hazards.NAMES:
		if not g.Hazards.locate(g,i,n,p,rank,r):return {}
		if n=="Globe of Invulnerability":return r
		r.empowered=meta=="Empowered Spell"
	elif n in ["Fear","Slow"]:r.cells=g.Magic.preview(g,p)
	else:r.targets=[j]
	if n in EXTRA and rank>g.Magic.ALL[n].l:
		var options=[j]
		var cap=rank-g.Magic.ALL[n].l+1
		for k in g.units.size():
			if k==j or not g.present(k) or g.units[k].hero or g.units[k].hp<=0:continue
			if g.footprint_cells(k,g.units[k].pos).any(func(q):return g.Magic.valid(g,q)):options.append(k)
		if options.size()>1:
			g.Arcana.select(g,n,"Choose up to %d targets."%cap,options,1,mini(options.size(),cap),[j],resume)
			return {}
	if n=="Heat Metal":
		var items=metal(g.units[j])
		if items.size()>1:
			g.Arcana.select(g,n,"Choose the metal object.",range(items.size()),1,1,[0],func(pick):
				r.object=items[pick[0]]
				resume.call([j]),items.map(func(item):return item.slot+" • "+item.item))
			return {}
		r.object=items[0]
	if r.has("cells"):
		var friends=[]
		var all=[]
		for k in g.units.size():
			var t=g.units[k]
			if not g.present(k) or t.hp<=0 or t.has("swallowed_by") or not g.Zones.overlaps(g,k,t.pos,r.cells):continue
			if n=="Slow" and t.hero:continue
			if n=="Grease" and t.get("flying",false):continue
			if t.hero:friends.append(k)
			all.append(k)
		r.targets=all
		if n=="Slow" and not all:
			g.combat_note("Choose an area containing at least one foe.")
			return {}
		if n=="Slow" and all.size()>1:
			g.Arcana.select(g,n,"Choose up to six foes to slow.",all,1,mini(6,all.size()),all.slice(0,6),resume)
			return {}
		if meta=="Heightened Spell":
			for k in all:
				if not g.units[k].hero:r.heightened=k;break
		if friends and not confirmed:
			if meta=="Careful Spell":
				var max_safe=mini(friends.size(),maxi(1,g.mod(h.stats[5])))
				g.Arcana.select(g,n,"Choose allies to protect on this cast.",friends,0,max_safe,friends.slice(0,max_safe),func(keep):
					r.careful=keep
					resume.call(all))
			else:
				g.confirm_combat("Friendly fire",n+" covers "+", ".join(friends.map(func(k):return g.units[k].name))+". Continue?",resume.bind(all))
			return {}
	return r

static func resolve(g,i,p,n,l,meta,plan,epoch):
	var h=g.units[i]
	var dc=8+g.Magic.modifier(g,h,n)+g.Progress.pb(h.level)
	var mode=plan.get("mode",0)
	var primary=g.occupant(p)
	if n in g.Hazards.NAMES:
		await g.Hazards.place(g,i,n,p,l,dc,plan,epoch)
		return
	if n in SELF:
		g.Charms.add(g,i,i,n,l,dc,mode)
		g.arena.queue_redraw()
		return
	var heightened=meta=="Heightened Spell"
	var ids=plan.targets.filter(func(j):return not g.Hazards.blocked(g,h.pos,l,g.units[j].pos,true))
	if not ids:
		if g.Magic.ALL[n].con:g.Focus.end(g,i)
		return
	match n:
		"True Strike":
			h.true_strike=mode
			await g.resolve_attack(i,primary,false,epoch)
			h.erase("true_strike")
			return
		"Chromatic Orb":
			await orb(g,i,primary,l,mode,meta,epoch)
			return
		"Heat Metal":
			h.focus.object=plan.object
			h.focus.contact=primary
			h.focus.dc=dc
			h.focus.heightened=heightened
			await heat(g,i,epoch,h.erase("chaos_max"),h.erase("chaos_save"))
			return
		"Greater Invisibility":
			g.Charms.add(g,i,primary,n,l,dc)
			return
	var failures=[]
	var unstable=h.erase("chaos_save")
	for j in ids:
		var t=g.units[j]
		if g.Charms.immune(t,n,mode):
			g.combat_note(t.name+" • Immune to "+n+".","status")
			continue
		var dis=heightened and not t.hero
		if dis:heightened=false
		var saved=j in plan.get("careful",[]) or await g.Charms.visible_save(g,j,g.Magic.ALL[n].save,dc,n,epoch,false,dis or unstable)
		if epoch!=g.generation:return
		if not saved or n=="Irresistible Dance":failures.append([j,saved,dis])
	for result in failures:
		var j=result[0]
		if n=="Hideous Laughter":
			if "prone" not in g.Charms.g_tags(g.units[j]):g.units[j].prone=true
			await g.ControlMagic.inflict(g,i,j,n,dc,l,epoch,result[2])
		else:
			var e=g.Charms.add(g,i,j,n,l,dc,int(result[1]) if n=="Irresistible Dance" else mode,result[2])
			await g.flash(g.units[j].pos,"ability",g.Charms.label(e).to_upper(),epoch,.47)
		if epoch!=g.generation:return
	if n=="Hideous Laughter":g.ControlMagic.finish_empty(g,i)
	elif n in g.Charms.HELD:g.Charms.finish(g,i,n)

static func orb(g,i,j,l,mode,meta,epoch):
	var n="Chromatic Orb"
	var h=g.units[i]
	var element=ELEMENTS[mode].to_lower()
	var maximum=h.erase("chaos_max")
	if maximum:g.combat_note("Wild Magic • maximum Chromatic Orb dice.")
	var seen=[]
	var empowered=meta=="Empowered Spell"
	var attack=g.Magic.modifier(g,h,n)+g.Progress.pb(h.level)
	for jump in range(l+1):
		var t=g.units[j]
		var source=h.pos if not seen else g.units[seen.back()].pos
		if g.Hazards.blocked(g,h.pos,l,t.pos,true):break
		seen.append(j)
		var result=await g.visible_attack(i,j,"Chromatic Orb",attack,true,90,epoch,meta=="Seeking Spell",source)
		if epoch!=g.generation or not result:return
		if result.rerolled:meta=""
		await g.spell_effect("Chromatic Orb",source,t.pos,[t.pos],epoch,result.hit)
		if epoch!=g.generation or not result.hit:return
		var dice=[]
		var total=0
		var match_found=false
		var retries=maxi(1,g.mod(h.stats[5])) if empowered else 0
		for k in range((l+2)*(2 if result.critical else 1)):
			var value=8 if maximum else g.rng.randi_range(1,8)
			if value<=4 and retries>0:value=g.rng.randi_range(1,8);retries-=1
			if value in dice:match_found=true
			dice.append(value)
			total+=value
		empowered=false
		if jump==0 and h.get("subclass","")=="Evoker" and h.level>=10:total+=g.mod(h.stats[3])
		if jump==0 and h.get("subclass","")=="Draconic Sorcery" and h.level>=6 and element==h.get("affinity","fire"):total+=g.mod(h.stats[5])
		g.combat_note("Chromatic Orb • %s • %s • %d%s"%[element,str(dice),total," • matching dice" if match_found else ""],"damage")
		total=g.Magic.Origin.damage_penalty(g,h,total)
		var pool=g.Damage.same(8,dice)
		var hex=g.ControlMagic.hex_damage(g,i,j,result.critical,pool)
		await g.Damage.play(g,epoch,"Chromatic Orb",t.pos,pool,total+hex,result.critical,{"quick":jump>0,"maxed":maximum})
		if epoch!=g.generation:return
		var dmg=g.element_damage(t,element,total)
		if hex:dmg+=g.element_damage(t,"necrotic",hex)
		await g.wizard_damage(j,dmg,result.critical,epoch,true,"Chromatic Orb",i,false)
		if epoch!=g.generation or h.hp<=0:return
		g.Kit.kill(g,h,t)
		if not match_found or jump>=l:return
		var choices=[]
		for k in g.units.size():
			var other=g.units[k]
			if k in seen or other.hero or not g.present(k) or other.hp<=0 or other.has("swallowed_by"):continue
			if g.unit_distance(j,k,t.pos,other.pos)<=30 and g.visible_between(t.pos,other.pos) and not g.Stealth.unseen(g,k,i):
				choices.append([k+1,"%s • %d HP • (%d, %d)"%[other.name,other.hp,other.pos.x+1,other.pos.y+1]])
		if not choices:return
		var next=await g.Triggers.choose(g,h,"Chromatic Orb","Matching d8s! Choose a new foe within 30 ft. Leap %d of %d."%[jump+1,l],choices,epoch)
		if epoch!=g.generation or not next:return
		j=next-1

static func heat_contact(g,f):
	var j=f.contact
	var t=g.units[j]
	if t.hp<=0 or not g.present(j):return -1
	for obj in metal(t):
		if obj==f.object:return j
	return -1

static func heat(g,i,epoch,maximum=false,unstable=false):
	var f=g.units[i].focus
	var j=heat_contact(g,f)
	if j<0:return
	var t=g.units[j]
	f.last_use=g.turn_stamp
	var pool=[]
	var raw=g.Magic.Origin.damage_penalty(g,g.units[i],g.Magic.dice(g,f.level,8,pool,maximum))
	await g.Damage.play(g,epoch,"Heat Metal",t.pos,pool,raw,false,{"maxed":maximum})
	if epoch!=g.generation:return
	var damage=g.element_damage(t,"fire",raw)
	await g.wizard_damage(j,damage,false,epoch,true,"Heat Metal",i,false)
	if epoch!=g.generation or t.hp<=0 or damage<=0 or g.Focus.name_of(g,i)!="Heat Metal":return
	var saved=await g.Charms.visible_save(g,j,2,f.dc,"Heat Metal",epoch,false,f.heightened or unstable)
	if epoch!=g.generation:return
	if not saved and f.object.slot in ["Main hand","Off hand"]:
		g.ControlMagic.drop(g,j,f.object.slot)
		if not t.equipment.get(f.object.slot,""):
			f.ground=t.pos
			return
	g.Charms.add(g,i,j,"Heat Metal",f.level,f.dc)

static func can_repeat(g,i):
	var h=g.units[i]
	var f=h.get("focus",{})
	if not g.Triggers.capable(h) or f.get("last_use",g.turn_stamp)>=g.turn_stamp:return false
	if f.spell=="Call Lightning":return g.Focus.normal(h)>0
	if f.spell=="Heat Metal":
		var j=heat_contact(g,f)
		return j>=0 and not h.bonus_spent and g.unit_distance(i,j,h.pos,g.units[j].pos)<=60
	return false

static func repeat(g):
	if g.busy or g.modal_pending or g.finished:return
	var i=g.order[g.turn]
	if not can_repeat(g,i):return
	var h=g.units[i]
	var n=h.focus.spell
	g.slot_level=-4
	g.spell_choice=n
	g.spell_payment="index"
	g.targeting=false
	g.refresh_combat()
	if n=="Heat Metal":await repeat_at(g,i,g.units[h.focus.contact].pos,true)
	else:g.combat_note("Call Lightning • Choose another point under the storm cloud.","status")

static func repeat_at(g,i,p,confirmed):
	var h=g.units[i]
	if not can_repeat(g,i):return
	var f=h.focus
	var epoch=g.generation
	var heat_again=f.spell=="Heat Metal"
	if heat_again:h.bonus_spent=true
	else:
		var cells=g.Hazards.filter_cells(g,f.origin,f.level,g.Zones.cells(g,p,1))
		if not confirmed and g.units.any(func(t):return t.hero and t.hp>0 and g.Zones.overlaps(g,g.units.find(t),t.pos,cells)):
			g.confirm_combat("Friendly fire","An ally is in the bolt area. Continue?",func():
				if g.spell_choice=="Call Lightning" and g.slot_level==-4:g.Magic.cast(g,p,true))
			return
		if not g.use_action():return
	g.spell_choice=""
	g.busy=true
	f.last_use=g.turn_stamp
	if heat_again:await heat(g,i,epoch)
	else:await g.Hazards.lightning(g,f,p,epoch)
	if epoch!=g.generation:return
	g.busy=false
	g.arena.fx.clear()
	g.check_end()
	g.refresh_combat()


# Use the regular weapon pipeline so advantage, cover, critical hits, reactions
# and typed damage follow the same path as an ordinary equipped attack.
static func weapon(g,i,w):
	return held_weapon(g,g.units[i],w)

static func held_weapon(g,h,w):
	var staff=g.Charms.get_effect(h,"Shillelagh")
	if staff and (staff.weapon!=w.name or h.ranged):staff={}
	var guided=h.has("true_strike")
	if not guided and not staff:return w
	var opt=w.duplicate()
	if staff:
		opt.sides=12 if h.level>=11 else 10 if h.level>=5 else 8
		opt.element="force" if staff.mode%2==0 else "bludgeoning"
	if guided or (staff and staff.mode<2):
		var ability=g.Magic.modifier(g,h,"True Strike" if guided else "Shillelagh")
		var plus=int(g.Bag.PLUS.get(w.name,0))
		opt.bonus=ability+g.Progress.pb(h.level)+plus
		opt.damage=ability+plus
	if guided and h.true_strike==0:opt.element="radiant"
	return opt

static func strike(g,i,j,weapon,crit,epoch,parts,pool=null):
	var h=g.units[i]
	var t=g.units[j]
	if h.has("true_strike") and h.level>=5:
		var radiant=g.Magic.dice(g,(2 if h.level>=11 else 1)*(2 if crit else 1),6,pool)
		g.Impact.part(g,t,parts,"radiant",radiant)
		g.combat_note("True Strike • +%d radiant"%radiant,"damage")
	if not h.hero or g.order[g.turn]!=i or h.bonus_spent:return
	if g.Kit.index(h)==9:return await g.Triggers.smite(g,i,j,weapon,crit,epoch,parts,pool)
	var n="Ensnaring Strike" if g.Kit.index(h)==2 else ""
	if n=="" or not g.Triggers.ready(g,h,n):return
	if n=="Ensnaring Strike" and "unarmed" in weapon.to_lower():return
	var choices=[]
	for l in g.Triggers.slots(g,i):
		var tag=" • Restrained • %dd6 piercing per turn"%l
		choices.append([l,"Level "+str(l)+tag])
	var msg="%s hit %s. Spend your bonus action?"%[weapon,t.name]
	if n=="Ensnaring Strike" and h.has("focus"):msg+=" This ends "+h.focus.spell+"."
	var level=await g.Triggers.choose(g,h,n,msg,choices,epoch)
	if epoch!=g.generation or not level or level not in g.Triggers.slots(g,i):return
	h.bonus_spent=true
	g.slot_cast_this_turn=true
	if await g.Reactions.counter(g,i,n,epoch):
		if epoch==g.generation:g.slot_cast_this_turn=false
		return
	if epoch!=g.generation:return
	g.Triggers.spend(g,i,n,level)
	g.Stealth.cast(g,h,n)
	if g.Hazards.blocked(g,h.pos,level,t.pos,true):
		if n=="Ensnaring Strike" and h.has("focus"):g.Focus.end(g,i)
		return
	var dc=8+g.Progress.pb(h.level)+g.Magic.modifier(g,h,n)
	g.Focus.begin(g,i,n)
	h.focus.level=level
	var large=t.get("footprint",1)>1 or str(t.race).get_slice(" ",0) in ["Large","Huge","Gargantuan"]
	if g.Charms.immune(t,n) or g.Charms.save(g,j,0,dc,n,large):
		g.Focus.end(g,i)
		return
	g.Charms.add(g,i,j,n,level,dc)
	await g.flash(t.pos,"ability",n.to_upper(),epoch,.56)

static func images(g,i,j):
	var t=g.units[j]
	var a=g.units[i]
	var c=g.Charms.get_effect(t,"Mirror Image")
	var count=c.get("images",t.get("chaos_images",0))
	if not count or g.Charms.blind(a) or g.fog_between(a.pos,t.pos) or g.Stealth.sense(g,i,j)!="":return false
	var dice=[]
	for k in count:dice.append(g.rng.randi_range(1,6))
	var hit=dice.max()>=3
	if hit:
		count-=1
		if c:
			c.images=count
			if not count:g.Charms.remove(g,j,c)
		else:t.chaos_images=count
		g.arena.queue_redraw()
	g.combat_note("Mirror Image • d6 %s • %s"%[str(dice),("illusion shattered • %d left"%count) if hit else "the real target was hit"],"roll")
	return hit

static func shield_hit(g,i,j,epoch):
	var h=g.units[i]
	var t=g.units[j]
	var f=g.Charms.get_effect(t,"Fire Shield")
	if not f or h.hp<=0 or g.unit_distance(i,j,h.pos,t.pos)>5:return
	var kind="fire" if f.mode==0 else "cold"
	var pool=[]
	var damage=g.Magic.Origin.damage_penalty(g,t,g.Magic.dice(g,2,8,pool))
	await g.Damage.play(g,epoch,"Fire Shield",h.pos,pool,damage,false,{"quick":true})
	if epoch!=g.generation:return
	await g.wizard_damage(i,g.element_damage(h,kind,damage),false,epoch,true,"Fire Shield",j,false)

static func resists(g,t,kind):
	var f=g.Charms.get_effect(t,"Fire Shield")
	return not f.is_empty() and kind==("cold" if f.mode==0 else "fire")

static func gesture(g,h,n):
	if not h.get("spell_slow",false) or n.to_lower() in ["aura of life","blindness/deafness","blur","command","contact other plane","darkness","dimension door","dissonant whispers","divine smite","ensnaring strike","faerie fire","feather fall","geas","guardian of faith","healing word","hunter's mark","irresistible dance","knock","light","mass healing word","mass suggestion","misty step","prayer of healing","searing smite","shining smite","suggestion","teleportation circle","thaumaturgy","tongues","vicious mockery","word of recall"]:return false
	if g.rng.randi_range(1,4)!=1:return false
	g.combat_note(h.name+" • Slow • Somatic casting failed • "+n,"status")
	return true


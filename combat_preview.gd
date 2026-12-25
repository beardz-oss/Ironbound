extends Control

# A read-only forecast. Rolls, resources and prompt decisions belong exclusively
# to resolution. Use the active unit's attack rules even when just inspecting.
const GOLD=Color("#ffdc94")
const GREEN=Color("#9ae8ce")
const RED=Color("#ff967b")
const PALE=Color("#e0e6df")
const DIM=Color("#a8c3cc")
var g
var v
var warnings={}
var lines=[]
var last
var area={}
var dirty=true

func build(game,board):
	g=game
	v=board
	name="CombatForecast"
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	board.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index=14
	clip_contents=true

static func odds(bonus,ac,mode,champion=false,lucky=false,bless=false,bane=false,helpless=false,precision=0,parry=0):
	var hit=0.0
	var critical=0.0
	var prev=0.0
	# Cumulative probabilities handle high/low dice and Halfling Luck without RNG.
	for face in range(1,21):
		var p=(face-1)*.05+face*.0025 if lucky else face*.05
		var cum=p*p if mode>0 else 1.0-(1.0-p)*(1.0-p) if mode<0 else p
		var mass=cum-prev
		prev=cum
		if face==1:continue
		if face==20 or (champion and face==19):
			hit+=mass
			critical+=mass
			continue
		var b=[1,2,3,4] if bless else [0]
		var d=[1,2,3,4] if bane else [0]
		for plus in b:
			for minus in d:
				var gap=ac-face-bonus-plus+minus
				var need=gap+parry if gap<=0 else gap
				var chance=1.0 if need<=0 else 0.0
				if precision and need>0:chance=clampf(float(precision-need+1)/precision,0,1)
				hit+=chance*mass/(b.size()*d.size())
	return {"hit":hit,"crit":hit if helpless else critical}

static func pct(p):
	var val=roundi(p*10000)
	return ("%d%%"%roundi(p*100)) if val%100==0 else ("%.1f%%"%(p*100) if val%10==0 else "%.2f%%"%(p*100))

static func damage(count,sides,addition,kind,heavy=false):
	var formula=("%dd%d"%[count,sides]+("%+d"%addition if addition else "")) if count else str(addition)
	var low=maxi(0,count*(3 if heavy else 1)+addition)
	var high=maxi(0,count*sides+addition)
	var mean=clampf(count*((sides+1)*.5+(3.0/sides if heavy else 0.0))+addition,low,high)
	return "%s %s  (%d–%d)  •  %.1f avg"%[formula,kind,low,high,mean]

static func spell_damage(game,h,n,level):
	var x=game.Magic.ALL.get(n,{})
	if not x or x.k!="damage" or not x.d[0]:return ""
	var scale=1+int(h.level>=5)+int(h.level>=11) if x.l==0 and n!="Eldritch Blast" else 1
	var count=x.d[0]*scale+x.up[0]*maxi(0,level-x.l)
	var flat=x.d[2]
	if (n=="Eldritch Blast" and "Agonizing Blast" in h.get("invocations",[])) or n=="Spiritual Weapon":flat+=game.Magic.modifier(game,h,n)
	var kind=x.el
	if n=="Chromatic Orb":kind=game.Craft.ELEMENTS[h.get("spell_mode",0)%6].to_lower()
	if n=="Sorcerous Burst":kind=h.get("burst_element","fire")
	var boost=0
	if n not in game.Craft.LIST:
		if x.l==0 and game.Wild.druid(h) and h.level>=7 and h.get("fury","")=="Potent Spellcasting":boost+=game.Magic.modifier(game,h,n)
		if h.get("subclass","")=="Evoker" and h.level>=10 and x.school=="evocation":boost+=game.Magic.modifier(game,h,n)
		if h.get("subclass","")=="Draconic Sorcery" and h.level>=6 and kind==h.get("affinity","fire"):boost+=game.Magic.modifier(game,h,n)
	var shots=level+2 if n=="Magic Missile" else level+1 if n=="Scorching Ray" else 1+int(h.level>=5)+int(h.level>=11) if n=="Eldritch Blast" else 1
	var suffix={"Ice Storm":" + 4d6 cold","Flame Strike":" + %dd6 radiant"%level}.get(n,"")
	if boost and shots>1:suffix+="  %+d first hit"%boost
	else:flat+=boost
	return ("%d × "%shots if shots>1 else "")+damage(count,x.d[1],flat,kind)+suffix

static func forecast(game,i,j,n=""):
	var a=game.units[i]
	var t=game.units[j]
	var x=game.Magic.ALL.get(n,{})
	var martial=n in ["","True Strike"]
	var weapon=game.weapon_data(i)
	if n=="True Strike":
		var copy=a.duplicate()
		copy.true_strike=a.get("spell_mode",0)
		weapon=game.Craft.held_weapon(game,copy,weapon)
	var ranged=a.ranged if martial else x.get("r",0)>5
	var cover=game.cover_between(a.pos,t.pos) if martial or ranged else 0
	var ac=game.effective_ac(t,cover,true)
	var w=weapon.name
	var why=game.attack_roll_reasons(i,j,ranged,weapon.normal if martial else x.get("r",0),martial)
	var level=maxi(x.get("l",0),game.slot_level)
	var desc={"ac":ac,"moves":game.swings_available(i),"extras":[],"why":why,"title":w if not n else n,"damage":"","alert":game.Bestiary.HINTS.get(t.get("revised",t.get("kind","")),"")}
	var bonus=weapon.bonus
	var element=weapon.get("element",game.Inspect.base_type(game,w,ranged))
	var part=weapon.damage
	var distance=game.unit_distance(i,j,a.pos,t.pos)
	if not martial:
		element=x.get("el","")
		desc.damage=spell_damage(game,a,n,level)
		bonus=game.Magic.modifier(game,a,n)+game.Progress.pb(a.level)
		if not x.get("hit",false):
			if n=="Magic Missile":
				desc.note="Blocked by Shield" if t.get("shielded",false) else "Automatic hit unless Shield intervenes"
			elif x.get("save",-1)>=0:desc.note="%s save   •   DC %d"%[game.Aoe.STATS[x.save],8+bonus]
			return desc
		if a.get("innate",false):why.adv.append("Innate Sorcery")
		if not ranged and game.flanked(i,j):why.adv.append("Flanking")
	var mode=int(not why.adv.is_empty())-int(not why.dis.is_empty())
	var extra=desc.extras
	if a.get("focus",{}).get("hex_target",-1)==j:extra.append("Hex +1d6 necrotic")
	if martial:
		if w=="Staff of Frost":extra.append("+1d6 cold")
		if w=="Silvered Shortsword" and t.get("kind","") in ["Kiril","Werewolf"]:extra.append("+1d4 piercing")
		if w=="Gulthias Battleaxe" and ("plant" in t.race.to_lower() or "Blight" in t.get("kind","") or t.get("kind","")=="Wintersplinter"):extra.append("+1d8 slashing")
		if a.get("companion",0)>0:extra.append("Companion +1d6+%d"%a.companion)
		if a.get("style","")=="Dueling" and w not in game.TWO_HANDED and not ranged and w in game.WEAPONS:extra.append("Dueling +2 included")
		if game.class_index(i)==2 and a.level>=2 and a.get("style","")!="Defense" and w in ["Shortbow","Longbow","Light Crossbow"]:extra.append("Archery +2 included")
		if game.adventure_battle:
			var value=game.driver().attack(game,a,bonus,part,true)
			bonus=value[0]
			part=value[1]
			if value.size()>2:
				for key in value[2]:extra.append("+%d %s"%[value[2][key],key])
		if a.get("rage",false) and not ranged:
			var rage=3 if a.level>=9 else 2
			part+=rage
			extra.append("Rage +%d included"%rage)
			if a.get("subclass","")=="Path of the Berserker" and a.get("frenzy",-1)!=game.turn_stamp:extra.append("Frenzy +%dd6"%rage)
		if game.class_index(i)==3 and a.sneak_stamp!=game.turn_stamp and w in ["Shortsword","Shortsword +1","Silvered Shortsword","Rapier","Whip","Dagger","Shortbow","Light Crossbow","Longbow"] and mode>=0 and (mode>0 or game.ally_near_target(i,j) or game.BoyzTraits.duel(game,i,j)) and game.Triggers.mode(a,"Sneak Attack")!="Never":
			extra.append("Sneak Attack +%dd6"%ceili(a.level/2.0))
		if game.Paths.path(a)=="Hunter" and t.hp<t.max_hp and a.get("hunter_stamp",-1)!=game.turn_stamp:extra.append("Colossus Slayer +1d8")
		if game.Paths.path(a)=="Gloom Stalker" and a.get("ambush",0)<maxi(1,game.mod(a.stats[4])) and a.get("ambush_stamp",-1)!=game.turn_stamp:extra.append("Dread Ambusher +2d6")
		if a.get("divine_favor",false) and w.to_lower()!="unarmed strike":extra.append("Divine Favor +1d4")
		if game.Kit.index(a)==9 and a.level>=11 and game.Triggers.qualifies(a,w):extra.append("Radiant Strikes +1d8")
		if a.get("sacred",false):extra.append("Sacred Weapon +1d8")
		if a.get("focus",{}).get("mark",-1)==j:extra.append(a.focus.spell+" +1d6")
		if a.get("maneuver","") in ["Trip","Menacing"] and a.superiority>0:extra.append(a.maneuver+(" +1d10" if a.level>=10 else " +1d8"))
		if n=="True Strike" and a.level>=5:extra.append("+%dd6 radiant"%(2 if a.level>=11 else 1))
		var heavy=a.get("style","")=="Great Weapon Fighting" and w in ["Greatsword","Greataxe"]
		desc.damage=damage(weapon.dice,weapon.sides,part,element,heavy)
	var adjust=game.HeroPlan.multiplier(t,element)
	if adjust!=1:extra.append(("Immune" if adjust==0 else "Resistant" if adjust<1 else "Vulnerable")+" • "+element)
	bonus+=int(a.get("inspired",0))-int(a.get("weakened",0))
	var parry=0
	if martial and game.has_trait(j,"parry") and t.reaction and not ranged and (t.get("kind","")!="Erinyes" or not t.ranged):
		parry=int(t.get("parry_bonus",2))
		extra.append("Parry +%d AC"%parry)
	var precise=martial and a.get("maneuver","")=="Precision" and a.superiority>0
	var lucky=not game.Wild.active(a) and str(a.race).to_lower().contains("halfling")
	var result=odds(bonus,ac,mode,martial and a.get("subclass","")=="Champion",lucky,bool(a.get("blessed",false)),bool(a.get("bane",false)),game.ControlMagic.helpless(t) and distance<=5,(10 if a.level>=10 else 8) if precise else 0,parry)
	var images=game.Charms.get_effect(t,"Mirror Image").get("images",t.get("chaos_images",0))
	if images and not game.Charms.blind(a) and not game.fog_between(a.pos,t.pos) and game.Stealth.sense(game,i,j)=="":
		result.hit*=pow(1.0/3.0,images)
		result.crit*=pow(1.0/3.0,images)
		extra.append("Mirror Image ×%d"%images)
	if a.get("blessed",false):extra.append("Bless +1d4 to hit")
	if a.get("bane",false):extra.append("Bane −1d4 to hit")
	if cover:extra.append("Cover +%d AC"%cover)
	desc.merge(result)
	desc.mode=mode
	desc.bonus=bonus
	if not n and not game.legal_attack(i,j):desc.note=("No clear shot" if ranged else "Out of reach")+"   •   %d ft"%distance
	elif not n and not desc.moves:desc.note="No attacks left"
	return desc


static func exposure(game,i,p):
	var n=game.spell_choice
	var h=game.units[i]
	var cells=game.wizard_preview(p)
	var spec=game.Magic.ALL.get(n,{})
	var rank=maxi(game.slot_level,spec.get("l",0))
	var options={"player":true,"quota":2+rank,"safe":[]}
	if spec:
		cells=game.Hazards.filter_cells(game,h.pos,rank,cells)
		options.sculpt=game.Magic.safe_allies(h,n)
		if h.get("cast_meta","")=="Careful Spell" and n not in game.Craft.LIST and n not in game.Arcana.LIST:options.protect=maxi(1,game.mod(h.stats[5]))
	if n in ["Slow","Spirit Guardians","Conjure Woodland Beings"]:
		for k in game.units.size():
			if game.units[k].hero:options.safe.append(k)
	if game.spell_payment=="breath":options.safe.append(i)
	var marked=game.Aoe.marks(game,n,cells,options)
	var result={"allies":0,"foes":0,"safe":0,"names":[],"marked":{},"cells":cells}
	for j in marked:
		var t=game.units[j]
		if not t.hero and game.Stealth.unseen(game,j,i):continue
		result.marked[j]=marked[j]
		if marked[j]=="safe":
			if t.hero:result.safe+=1
		elif t.hero:
			result.allies+=1
			result.names.append(t.name)
		else:result.foes+=1
	if n=="Slow":result.foes=mini(6,result.foes)
	return result

func rebuild():
	dirty=true
	area={}
	warnings.clear()
	var i=v.current
	if i<0 or v.locked or not g.units[i].hero or not v.reachable:return
	# The same route will be traversed on click. Evaluate each distinct step
	# once, then carry its warning forward to every destination beyond it.
	var a=g.units[i]
	var near=[]
	for j in g.units.size():
		var enemy=g.units[j]
		if not enemy.hero and g.present(j) and not enemy.ranged and enemy.reaction and not enemy.get("flying",false):near.append(j)
	var fields=g.Hazards.active(g)
	var edges={}
	var floors={}
	for end in v.reachable:
		var previous=a.pos
		var causes=[]
		var danger=[]
		for cell in v.reachable[end].path:
			if not floors.has(cell):
				var hazards=[]
				if g.Zones.known_thorns(g,i,cell):hazards.append("Spike Growth")
				if g.Zones.slowed(g,i,cell):hazards.append("Spirit Guardians")
				for f in fields:
					if f.spell in ["Call Lightning","Globe of Invulnerability"] or (f.spell=="Grease" and a.get("flying",false)):continue
					if g.Hazards.covers(g,f,i,cell):hazards.append(f.spell)
				if cell in g.vines and not a.get("flying",false):hazards.append("Entangle")
				floors[cell]=hazards
			for label in floors[cell]:
				if label not in danger:danger.append(label)
			var pair=Vector4i(previous.x,previous.y,cell.x,cell.y)
			if not edges.has(pair):
				edges[pair]=[]
				for j in near:
					var t=g.units[j]
					if g.unit_distance(j,i,t.pos,previous)<=t.get("reach",5):
						edges[pair]=g.threats(i,previous,cell)
						break
			for j in edges[pair]:
				if j not in causes:causes.append(j)
			previous=cell
		for f in fields:
			if f.spell=="Wall of Fire" and g.Zones.overlaps(g,i,end,f.hot):danger.append("Hot side of the wall")
		if causes or danger:warnings[end]={"threats":causes,"danger":danger}

func add_line(s,tint=PALE,pt=15):
	if s!="":lines.append([s,tint,pt])

func inspect_cell(p):
	lines.clear()
	area={}
	var i=v.current
	if i<0 or v.locked or not v.active or g.modal_pending or not g.units[i].hero:return
	var h=g.units[i]
	var j=g.occupant(p)
	var n=g.spell_choice
	if n!="":
		if not v.spell_cells.has(p):return
		var x=g.Magic.ALL.get(n,{})
		if g.Aoe.is_area(g,n) or g.spell_payment in ["breath","wild"] or n in ["Spirit Guardians","Slow","Wall of Fire","Grease","Thunderwave"]:
			area=exposure(g,i,p)
			add_line(n.to_upper()+"   /   AREA",GOLD,17)
			add_line(("Up to " if n=="Slow" else "")+"%d enemies    •    %d allies"%[area.foes,area.allies],RED if area.allies and v.danger else GREEN,18)
			if area.names:add_line(", ".join(area.names),RED if v.danger else PALE)
			if area.safe:add_line("%d allies protected or excluded"%area.safe,DIM,13)
			if n in ["Slow","Sleep","Spirit Guardians","Hypnotic Pattern"] or h.get("cast_meta","")=="Careful Spell":add_line("Before individual selections",DIM,13)
			add_line(spell_damage(g,h,n,maxi(g.slot_level,x.get("l",0))))
			if x.get("save",-1)>=0:add_line("%s save   •   DC %d"%[g.Aoe.STATS[x.save],8+g.Progress.pb(h.level)+g.Magic.modifier(g,h,n)],DIM,14)
			return
		if not x:return
	if j>=0 and not g.units[j].hero and not g.Stealth.unseen(g,j,i):
		var t=g.units[j]
		var f=forecast(g,i,j,n)
		add_line(t.name.to_upper(),GOLD,18)
		add_line("%d/%d HP    •    AC %d"%[t.hp,t.max_hp,f.ac])
		add_line(f.title+("   %+d to hit"%f.bonus if f.has("bonus") else ""),GOLD,16)
		if f.has("note"):add_line(f.note,RED if n=="" else GREEN)
		if f.has("hit") and not f.has("note"):
			add_line("%s hit    •    %s critical"%[pct(f.hit),pct(f.crit)],GREEN,18)
		if f.has("mode") and (f.why.adv or f.why.dis):
			add_line(("Advantage" if f.mode>0 else "Disadvantage" if f.mode<0 else "Normal roll • effects cancel")+"   /   "+", ".join(f.why.adv+f.why.dis),GREEN if f.mode>=0 else RED,14)
		add_line(f.damage)
		add_line("   •   ".join(f.extras),DIM,14)
		if not n:add_line("Attacks remaining   %d"%f.moves,GOLD)
		add_line(f.alert,RED,14)
		return
	if not n and warnings.has(p):
		var risks=warnings[p]
		add_line("MOVE    /    %d ft"%v.reachable[p].cost,GOLD,16)
		if risks.threats:add_line("Opportunity attack   •   "+", ".join(risks.threats.map(func(k):return g.units[k].name)),GOLD)
		if risks.danger:add_line("Hazard   •   "+", ".join(risks.danger),RED)

func _process(_delta):
	if not is_instance_valid(v) or not is_instance_valid(g) or v!=g.arena:return
	var key=[v.hover,v.active,v.locked,g.modal_pending]
	if not dirty and key==last:return
	last=key
	dirty=false
	inspect_cell(v.hover)
	queue_redraw()
	v.queue_redraw()

func _draw():
	if not lines or size.x<200 or size.y<80:return
	var font=ThemeDB.fallback_font
	var width=minf(324,size.x*.49)
	var cursor=v.origin()+(Vector2(v.hover)+Vector2(.5,.5))*v.CELL*v.zoom
	var x=10.0 if cursor.x>size.x*.5 else size.x-width-10
	var y=10.0
	var rows=[]
	var height=19.0
	for row in lines:
		var extent=font.get_multiline_string_size(row[0],HORIZONTAL_ALIGNMENT_LEFT,width-24,row[2])
		if height+extent.y>size.y-28:break
		rows.append([row,height-10])
		height+=extent.y+4
	var rect=Rect2(x,y,width,height)
	draw_rect(rect.grow(3),Color("#0911149c"))
	draw_rect(rect,Color("#11262df9"))
	draw_rect(rect,Color("#be995d"),false,1.4)
	draw_line(rect.position,rect.position+Vector2(width,0),GOLD,2)
	for item in rows:
		var row=item[0]
		draw_multiline_string(font,Vector2(x+12,y+item[1]+font.get_ascent(row[2])),row[0],HORIZONTAL_ALIGNMENT_LEFT,width-24,row[2],-1,row[1])


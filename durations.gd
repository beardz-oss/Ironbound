extends RefCounted

# Timed, non-concentration effects live on the recipient. Battle records
# are snapshots and only replace the journey's timers on settlement.
const SPELLS={"Aid":[28800,"field_aid","aided"],"Death Ward":[28800,"field_death_ward","death_ward"],"Mage Armor":[28800,"field_armor","mage_armor"],"Longstrider":[3600,"field_speed","longstrider"],"Divine Favor":[60,"field_favor","divine_favor"]}

static func left(h,n):
	return int(h.get("spell_seconds",{}).get(n,0))

static func time(h,n):
	var s=left(h,n)
	return "%dh %02dm %02ds"%[floori(s/3600.0),floori(s/60.0)%60,s%60]

static func describe(h):
	var out=[]
	for n in SPELLS:
		if left(h,n)>0:out.append(n+"   /   "+time(h,n)+" left")
	for n in h.get("travel_buffs",{}):
		var remain=int(h.travel_buffs[n].seconds)
		out.append("%s   /   %dm %02ds left"%[n,floori(remain/60.0),remain%60])
	if h.has("journey_focus"):
		var seconds=int(h.journey_focus.seconds)
		out.append("%s   /   %dh %02dm %02ds left"%[h.journey_focus.spell,floori(seconds/3600.0),floori(seconds/60.0)%60,seconds%60])
	return "     •     ".join(out)

static func apply(g,h,n,i=-1,level=0):
	if not h.has("spell_ranks"):h.spell_ranks={}
	h.spell_ranks[n]=level if level>0 else g.Magic.ALL[n].l
	if n=="Mage Armor" and h.equipment.get("Armor","")!="":return
	if not h.has("spell_seconds"):h.spell_seconds={}
	h.spell_seconds[n]=SPELLS[n][0]
	h[SPELLS[n][1]]=true
	if i>=0:
		h[SPELLS[n][2]]=true
		if n=="Mage Armor":g.update_equipment_stats(i)
		g.combat_note("%s • %s • %s left"%[h.name,n,time(h,n)])
	elif n=="Mage Armor":record_ac(g,h)

static func record_ac(g,h):
	if h.has("natural_ac"):
		h.ac=maxi(h.natural_ac,13+g.mod(h.stats[1])) if h.get("field_armor",false) else h.natural_ac
	elif h.has("class"):g.recalc_record_ac(h)

static func clear(h,n):
	h.get("spell_ranks",{}).erase(n)
	if n=="Aid":
		var extra=int(h.get("aid_hp",0))
		h.max_hp=maxi(0,h.max_hp-extra)
		if h.max_hp==0 and h.has("max_drain"):h.dead=true
		h.hp=maxi(0,h.hp-extra)
		h.erase("aid_hp")
		h.erase("aid_layers")
	h.get("spell_seconds",{}).erase(n)
	h.erase(SPELLS[n][1])
	if h.has(SPELLS[n][2]):h[SPELLS[n][2]]=false

static func reset(g,h):
	h.erase("travel_buffs")
	if h.has("journey_focus"):h.erase("field_focus")
	h.erase("journey_focus")
	h.erase("field_focus_rank")
	if not h.get("field_armor",false) and not h.get("field_speed",false) and not h.has("spell_seconds"):return
	for n in SPELLS:clear(h,n)
	h.erase("spell_seconds")
	record_ac(g,h)

static func donned(h):
	if h.equipment.get("Armor","")=="" or not (h.get("field_armor",false) or h.get("mage_armor",false)):return false
	clear(h,"Mage Armor")
	return true

static func load_battle(h):
	# In 4.6 the old field version of Shield stored a permanent +5 guard.
	if h.get("field_guard",0)==5:
		h.erase("field_guard")
		h.guard=0
	h.spell_seconds=h.get("spell_seconds",{}).duplicate(true)
	for n in SPELLS:
		var spec=SPELLS[n]
		# Migrate legacy field Mage Armor. The older speed flag was also
		# used for several unrelated spells, so don't extend that flag.
		if n=="Mage Armor" and h.get(spec[1],false) and not h.spell_seconds.has(n):h.spell_seconds[n]=spec[0]
		if left(h,n)>0:h[spec[2]]=true

static func settle(g,h,u):
	g.Focus.carry_focus(g,h,u)
	g.Charms.carry(g,h,u)
	h.spell_seconds=u.get("spell_seconds",{}).duplicate(true)
	for key in ["aid_layers","aid_hp","spell_ranks"]:
		if not u.has(key):h.erase(key)
		elif u[key] is Dictionary:h[key]=u[key].duplicate(true)
		else:h[key]=u[key]
	for n in SPELLS:
		var key=SPELLS[n][1]
		if left(h,n)>0:h[key]=true
		else:h.erase(key)
	record_ac(g,h)

static func tick(g,h,seconds,i=-1):
	g.Potions.tick(g,h,seconds,i)
	if i<0 and h.has("travel_buffs"):
		for n in h.travel_buffs.keys():
			var c=h.travel_buffs[n]
			c.seconds-=seconds
			if c.seconds<=0 or (n=="Shillelagh" and c.weapon!=g.Craft.armed(h)):h.travel_buffs.erase(n)
		if not h.travel_buffs:h.erase("travel_buffs")
	if i<0 and h.has("journey_focus"):
		h.journey_focus.seconds-=seconds
		if h.journey_focus.seconds<=0 or h.hp<=0:
			h.erase("journey_focus")
			h.erase("field_focus")
	if not h.has("spell_seconds"):return
	for n in SPELLS:
		if not h.spell_seconds.has(n):continue
		if n=="Aid" and h.has("aid_layers"):
			for level in h.aid_layers.keys():
				h.aid_layers[level]-=seconds
				if h.aid_layers[level]<=0:h.aid_layers.erase(level)
			if h.aid_layers:
				refresh_aid(h)
				continue
		h.spell_seconds[n]=left(h,n)-seconds
		if left(h,n)>0:continue
		var old=h.hp
		clear(h,n)
		if old>0 and h.hp==0:
			if not intercept(g,h,old,i):
				if i>=0:
					h.prone=true
					h.reaction=false
					g.Focus.end(g,i)
		var msg="%s • %s expires."%[h.name,n]
		if i>=0:
			if n=="Mage Armor":g.update_equipment_stats(i)
			g.combat_note(msg,"status")
		else:
			if n=="Mage Armor":record_ac(g,h)
			g.note(msg)

static func travel(g,minutes):
	for h in g.travellers():tick(g,h,int(minutes*60))

static func round_tick(g):
	for i in g.units.size():tick(g,g.units[i],6,i)

static func refresh_aid(t):
	var highest=t.aid_layers.keys().max()
	var bonus=(int(highest)-1)*5
	var diff=bonus-int(t.get("aid_hp",0))
	t.max_hp+=diff
	t.hp=maxi(0,t.hp+diff)
	t.aid_hp=bonus
	t.spell_ranks.Aid=int(highest)
	t.spell_seconds.Aid=t.aid_layers[highest]

static func protect(g,t,n,level,j=-1):
	var prior=t.hp
	apply(g,t,n,j,level)
	if n=="Aid":
		if not t.has("aid_layers"):t.aid_layers={}
		t.aid_layers[str(level)]=SPELLS.Aid[0]
		refresh_aid(t)
		if j>=0:
			if prior==0 and t.hp>0:g.revive(j)
			g.combat_note("%s • Aid • +%d HP • %d/%d"%[t.name,t.hp-prior,t.hp,t.max_hp],"restore")

static func intercept(g,t,prior,j=-1,instant=false):
	if left(t,"Death Ward")<=0 or (not instant and (t.hp>0 or prior<=0)):return false
	clear(t,"Death Ward")
	if not instant:t.hp=1
	var msg=t.name+" • Death Ward • "+("instant death prevented" if instant else "survives at 1 HP")
	if j>=0:
		g.combat_note(msg,"restore")
		g.play_sound("heal")
	else:g.note(msg)
	return true

static func field_damage(g,h,prior,amount):
	intercept(g,h,prior)
	if amount<=0 or not h.has("journey_focus"):return
	var dc=clampi(floori(amount*.5),10,30)
	var die=g.rng.randi_range(1,20)
	if "Eldritch Mind" in h.get("invocations",[]):die=maxi(die,g.rng.randi_range(1,20))
	var bonus=g.mod(h.stats[2])
	var ci=g.Kit.index(h)
	if ci>=0 and 2 in g.Kit.SAVES[ci]:bonus+=g.Progress.pb(h.level)
	bonus+=g.Bag.save_bonus(h)
	var kept=h.hp>0 and die+bonus>=dc
	g.note("%s • %s • CON %d %+d vs DC %d • Concentration %s."%[h.name,h.journey_focus.spell,die,bonus,dc,"held" if kept else "lost"])
	if not kept:
		h.erase("journey_focus")
		h.erase("field_focus")


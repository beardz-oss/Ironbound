extends RefCounted

# Adventure statistics live on hero records. Battles operate on a deep copy
# until victory, just like HP. A retry cannot duplicate kills, XP or healing.
static func add(h,key,value=1):
	if h.has("tally"):h.tally[key]=h.tally.get(key,0)+int(value)
	if h.is_empty() or not h.get("hero",true) or not h.has("id"):return
	if not h.has("career"):h.career={}
	h.career[key]=int(h.career.get(key,0))+int(value)

static func damage(a,t,before):
	var loss=maxi(0,before-t.hp)
	if loss==0:return
	if t.get("hero",true):
		add(t,"taken",loss)
		if t.hp==0:add(t,"down")
		if a.get("hero",false) and a.get("id",-1)!=t.get("id",-1):add(a,"friendly",loss)
		return
	if not a.get("hero",false):return
	preload("res://battle_report.gd").hit(a,t,loss)
	add(a,"damage",loss)
	if not a.has("id"):
		if t.hp==0:add(a,"kills")
		return
	a.career.best=maxi(a.career.get("best",0),loss)
	if not t.has("contributors"):t.contributors=[]
	if a.id not in t.contributors:t.contributors.append(a.id)
	if t.hp==0:
		add(a,"kills")
		a.career.last=t.get("kind",t.name)
		t.finisher=a.id

static func heal(a,t,gain):
	if gain<=0:return
	# Final guard for legacy healing callers, which record after adding HP.
	# Spell/potion UI also rejects ineligible targets before spending resources.
	if not preload("res://extended_species.gd").can_heal(t):
		t.hp=maxi(0,t.hp-gain)
		return
	add(a,"healing",gain)
	add(t,"received",gain)
	if t.hp==gain and not is_same(a,t) and (a.has("tally") or a.get("id",-1)!=t.get("id",-1)):add(a,"rescues")

static func attack(a,hit,critical,natural):
	add(a,"attacks")
	if hit:add(a,"hits")
	if critical and hit:add(a,"critical")
	if natural==1:add(a,"ones")
	if natural==20:add(a,"twenties")

static func cast(h,slot,field=false):
	add(h,"spells")
	if slot==0:add(h,"cantrips")
	if slot>0:
		add(h,"slots")
		if h.has("tally"):
			var paid=h.tally.level_slots
			paid[str(slot)]=paid.get(str(slot),0)+1
	if field:add(h,"field")

static func bank(g,h):
	var level=int(h.level)
	while level<cap(g) and h.xp>=g.XP_LEVELS[level]:level+=1
	return level

static func uses_xp(g):
	return g.rules().get("progression","milestones")=="xp"
static func cap(g):
	return int(g.rules().get("level_cap",12))

static func rank(g):
	if g.campaign.is_empty():return 1
	if uses_xp(g) or not g.campaign.has("adventure_level"):
		var top=1
		for h in g.adventure_members():top=maxi(top,bank(g,h))
		g.campaign.adventure_level=top
	return clampi(int(g.campaign.adventure_level),1,cap(g))

static func starting(g):
	return maxi(1,rank(g)-int(g.rules().get("recruit_gap",2)))

static func eligible(g,h):
	if uses_xp(g):return false
	return not g.campaign.is_empty() and h.get("id",-1) in g.campaign.party and h.get("catch_up",false) and not h.get("dead",false) and bank(g,h)<rank(g)

static func cost(g,lv):
	# Accelerated catch-up uses one quarter of a normal level's XP interval.
	return maxi(1,ceili((g.XP_LEVELS[lv]-g.XP_LEVELS[lv-1])/4.0)) if lv<cap(g) else 0

static func grant(g,h,to_level):
	if to_level>bank(g,h):
		g.Progress.award(g,h,g.XP_LEVELS[mini(cap(g),to_level)-1]-h.xp)

static func advance(g,h,amount):
	if not eligible(g,h):return
	h.catch_points=int(h.get("catch_points",0))+amount
	while eligible(g,h):
		var lv=bank(g,h)
		var need=cost(g,lv)
		if h.catch_points<need:break
		h.catch_points-=need
		grant(g,h,lv+1)
		add(h,"caught")
		g.campaign.journal.append("%s earned level %d through monster XP."%[h.name,lv+1])
	if bank(g,h)>=rank(g):
		h.catch_points=0
		h.catch_up=false

# Maximum awards per surviving hero. Old milestone flags remain the receipt.
static func milestone(g,key,target):
	if g.flag("milestone_"+key):return ""
	if not uses_xp(g) and g.rules().has("milestones"):
		if key not in g.rules().milestones:return ""
		target=int(g.rules().milestones[key])
	if uses_xp(g):
		var bonus=int(g.rules().get("bounty",{}).get(key,0)*float(g.rules().get("story_percent",100))/100.0)
		if bonus<=0:return ""
		# Ordinary campaigns retain their existing party-rank cap. The North caps each
		# hero at their actual trained level, so veterans/banked XP cannot boost newcomers.
		var individual=g.rules().get("story_cap_per_hero",false)
		var tier=rank(g)
		if not individual and tier<cap(g):bonus=mini(bonus,floori((g.XP_LEVELS[tier]-g.XP_LEVELS[tier-1])*float(g.rules().get("story_cap_percent",100))/100.0))
		if bonus<=0:return ""
		g.set_flag("milestone_"+key)
		var lines=[]
		for h in g.adventure_members():
			if h.get("dead",false):continue
			var earned=bonus
			if individual and h.level<cap(g):earned=mini(earned,floori((g.XP_LEVELS[h.level]-g.XP_LEVELS[h.level-1])*float(g.rules().get("story_cap_percent",10))/100.0))
			add(h,"milestones")
			add(h,"story_xp",earned)
			g.Progress.award(g,h,earned)
			lines.append("%s +%d XP"%[h.name,earned])
		rank(g)
		return "\nStory reward   •   "+"; ".join(lines) if individual else "\nStory reward   •   +%d XP per surviving hero."%bonus
	g.set_flag("milestone_"+key)
	var level=rank(g)
	var goal=mini(cap(g),level+1) if target==0 else mini(cap(g),target)
	goal=mini(goal,level+1)
	var increase=maxi(0,goal-level)
	g.campaign.adventure_level=maxi(level,goal)
	var changed=false
	for h in g.adventure_members():
		if h.get("dead",false):continue
		add(h,"milestones")
		var earned=bank(g,h)
		# A story level preserves the gap. An absolute target never promotes a recruit to the veterans' level.
		if earned<cap(g) and (increase>0 or (level==cap(g) and target==0)):
			grant(g,h,earned+1)
			changed=true
		if bank(g,h)>=rank(g):
			h.catch_points=0
			h.catch_up=false
	return ("\nMilestone • Adventure level %d. Select a green character tab to review each new level."%rank(g)) if changed else ""

static func settle(g):
	var total=0
	var active=[]
	var defeated=[]
	for u in g.units:
		if u.hero:
			if u.get("carried",false):continue
			if uses_xp(g) and (u.has("guest_key") or u.get("dead",false) or u.id not in g.campaign.party):continue
			active.append(u)
		elif u.hp<=0 and not u.get("escaped",false) and not u.get("pending_arrival",false) and not u.get("surrendered",false):
			defeated.append(u)
			total+=int(g.rules().get("foe_xp",{}).get(u.get("kind",""),g.Progress.foe(u)))
	if uses_xp(g):total=floori(total*float(g.rules().get("monster_percent",100))/100.0)
	var count=active.size()
	if count==0:return ""
	var summary=[]
	for i in count:
		var u=active[i]
		if u.has("guest_key"):continue
		var h=g.guild_find(u.id)
		if h.is_empty():continue
		var share=floori(total/float(count))+int(i<total%count)
		for t in defeated:
			if u.id in t.get("contributors",[]) and u.id!=t.get("finisher",-1):add(u,"assists")
		if not u.get("career",{}).has("wins"):add(u,"wins",maxi(0,int(h.get("battles",1))-1))
		add(u,"wins")
		add(u,"monster_xp",share)
		if u.has("tally"):u.tally.xp=share
		h.career=u.career.duplicate(true)
		var lev=bank(g,h)
		if uses_xp(g):
			g.Progress.award(g,h,share)
			summary.append("%s  +%d%s"%[h.name,share,"  •  Level ready" if bank(g,h)>lev else ""])
		elif eligible(g,h):
			advance(g,h,share)
			summary.append("%s +%d XP%s"%[h.name,share," • Level ready" if bank(g,h)>lev else ""])
	var text="Monster XP   •   %d shared among %d heroes"%[total,count]
	if active.any(func(u):return u.has("guest_key")):text="Monster XP   •   %d divided by %d participants (NPC shares unclaimed)"%[total,count]
	if uses_xp(g):
		rank(g)
		text+="\n"+"    ".join(summary)
	elif summary:text+="\nCatch-up   •   "+", ".join(summary)
	return text

const SECTIONS=[
	["ADVENTURES",[["Victories","wins"],["Story milestones","milestones"],["Story XP earned","story_xp"],["Monster XP earned","monster_xp"],["Catch-up levels earned","caught"],["Rooms searched","searches"],["Battle turns","turns"],["Distance moved (ft)","feet"]]],
	["OFFENSE",[["Kills","kills"],["Assists","assists"],["Damage dealt","damage"],["Biggest hit","best"],["Attack rolls","attacks"],["Hits","hits"],["Critical hits","critical"],["Natural 20s on attacks","twenties"],["Natural 1s on attacks","ones"],["Opportunity attacks","opportunities"],["Successful hides","hidden"]]],
	["SURVIVAL & SUPPORT",[["Damage taken","taken"],["Times downed","down"],["Turns downed","down_turns"],["Death saves rolled","saves"],["Times killed","deaths"],["Healing done","healing"],["Healing received","received"],["Allies revived from 0 HP","rescues"],["Friendly damage","friendly"],["Potions used","potions"]]],
	["MAGIC",[["Spells cast","spells"],["Cantrips cast","cantrips"],["Spells using slots","slots"],["Field & story spells","field"]]]
]
static func page(g,tabs,h):
	var page=g.sheet_page(tabs,"Statistics")
	var stats=h.get("career",{})
	var title="ADVENTURE RECORD"
	if not g.campaign.is_empty() and h.get("id",-1) in g.campaign.party:
		title+="     /     Adventure level %d"%rank(g)
	g.label(page,title,18,Color("#f2d292"))
	if eligible(g,h):
		var earned=bank(g,h)
		var need=cost(g,earned)
		g.label(page,"Catch-up to level %d   •   %d / %d monster XP   •   Stops at level %d"%[earned+1,h.get("catch_points",0),need,rank(g)],16,Color("#91e7bf"))
		var bar=ProgressBar.new()
		bar.max_value=need
		bar.value=h.get("catch_points",0)
		bar.custom_minimum_size.y=13
		bar.show_percentage=false
		page.add_child(bar)
	elif h.get("dead",false):g.label(page,"Fallen • Record preserved",15,Color("#efa299"))
	elif uses_xp(g):
		g.label(page,"Shared monster XP and one-time story rewards advance your level. Training is manual.",15)
		if h.level<cap(g):
			var bar=ProgressBar.new()
			bar.min_value=g.XP_LEVELS[h.level-1]
			bar.max_value=g.XP_LEVELS[h.level]
			bar.value=h.xp
			bar.custom_minimum_size.y=14
			bar.show_percentage=false
			page.add_child(bar)
			g.label(page,"%d / %d XP   •   %d to level %d"%[h.xp,bar.max_value,maxi(0,int(bar.max_value)-int(h.xp)),h.level+1],16,Color("#91e7bf"))
	elif g.campaign.is_empty():g.label(page,"Select an adventure to see its advancement rules.",15)
	else:g.label(page,"Monster XP is recorded for your career. Story milestones grant levels.",15)
	if g.adventure_battle:g.label(page,"Includes this fight. Changes are saved on victory.",14)
	elif g.skirmish.active:g.label(page,"Practice battle • This preview will not change your adventure record.",14)
	if bank(g,h)>int(h.level):
		g.label(page,"Training available through level %d. Open Character to review your next level."%bank(g,h),15,Color("#91e7bf"))
	if stats.get("attacks",0)>0:
		g.label(page,"Hit rate %.1f%%    •    Last kill  %s"%[100.0*stats.get("hits",0)/stats.attacks,stats.get("last","—")],15,Color("#8edccd"))
	for group in SECTIONS:
		var panel=g.book_frame(page,Color("#20323a"))
		g.label(panel,group[0],14,Color("#ebcc8a"))
		var cols=GridContainer.new()
		cols.columns=4
		cols.add_theme_constant_override("h_separation",16)
		panel.add_child(cols)
		for pair in group[1]:
			g.label(cols,pair[0],15).size_flags_horizontal=3
			var n=stats.get(pair[1],h.get("battles",0) if pair[1]=="wins" else 0)
			var value=g.label(cols,str(int(n)),16,Color("#ace1cf"))
			value.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			value.custom_minimum_size.x=60
	g.label(page,"Damage and healing count actual HP lost or restored. Monster XP is shared for defeated enemies, regardless of who landed the final blow.",14)

static func town(g):
	if g.campaign.is_empty() or not g.in_exploration or g.DM.locked(g) or g.campaign.has("battle") or not g.party_conscious():return false
	return g.driver().town(g)

static func manage(g):
	if not town(g):return
	var page=g.Scenes.sheet(g,"Party Management")
	g.label(page,"Adventure level %d    /    Recruits start at level %d"%[rank(g),starting(g)],19,Color("#efcf93"))
	g.label(page,"Replace a fallen companion here. Their record and belongings stay with them at the guild. Newcomers share in combat and story rewards.",16)
	for h in g.adventure_members():
		var panel=g.book_frame(page,Color("#24353b"))
		g.label(panel,"%s   •   %s %d   •   %s"%[h.name,h["class"],h.level,"Fallen" if h.get("dead",false) else "%d / %d HP"%[h.hp,h.max_hp]],17,Color("#e6cb93"))
		if not h.get("dead",false):continue
		g.adventure_choice(panel,"Create a replacement for "+h.name,create.bind(g,h.id))
		for candidate in g.guild:
			if available(g,candidate):
				g.adventure_choice(panel,"Recruit %s   •   %s %d"%[candidate.name,candidate["class"],candidate.level],replace.bind(g,h.id,candidate.id))
		g.label(panel,"You can also leave the slot alone and use resurrection magic on the journey.",14)

static func available(g,h):
	return not h.is_empty() and h.id not in g.campaign.party and h.hp>0 and not h.get("dead",false) and bank(g,h)<=starting(g)

static func create(g,old):
	if not town(g) or not g.guild_find(old).get("dead",false) or old not in g.campaign.party:return
	g.create_character(old)

static func enroll(g,h):
	var target=starting(g)
	if bank(g,h)<target:
		grant(g,h,target)
		h.training_to=target
	h.catch_up=bank(g,h)<rank(g)
	h.catch_points=0

static func depart(g):
	# A new guild member can also join between modules. Never take a level away.
	var top=rank(g)
	for h in g.adventure_members():
		if bank(g,h)>=top:
			h.catch_up=false
			h.catch_points=0
		elif not h.get("adventure_started",false) and h.level==1 and h.xp==0:
			enroll(g,h)
		else:h.catch_up=true

static func replace(g,old,id):
	if not town(g) or old not in g.campaign.party or not g.guild_find(old).get("dead",false):return
	var h=g.guild_find(id)
	if not available(g,h):return
	var slot=g.campaign.party.find(old)
	g.campaign.party[slot]=id
	g.party_ids=g.campaign.party.duplicate()
	h.adventure_started=true
	h.hit_dice=h.get("hit_dice",h.level)
	h.dead=false
	enroll(g,h)
	g.note("%s joins in place of %s. Adventure level %d. %s"%[h.name,g.guild_find(old).name,rank(g),"Review each starting level on the green character tab." if g.Progress.ready(g,h) else "The company is ready."])
	if g.Progress.ready(g,h):g.exploration_message=""
	g.checkpoint()
	g.show_exploration()
	if g.Progress.ready(g,h):g.Training.open(g,h,true)

extends RefCounted
const NAMES=["Fighter","Wizard","Ranger","Rogue","Barbarian","Bard","Cleric","Druid","Monk","Paladin","Sorcerer","Warlock"]
const SUB=["Champion","Evoker","Hunter","Thief","Path of the Berserker","College of Lore","Life Domain","Circle of the Land","Warrior of the Open Hand","Oath of Devotion","Draconic Sorcery","Fiend Patron"]
const DIE=[10,6,10,8,12,8,8,8,8,10,6,8]
const STAT=[0,3,4,1,0,5,4,4,1,5,5,5]
const SAVES=[[0,2],[3,4],[0,1],[1,3],[0,2],[1,5],[4,5],[3,4],[0,1],[4,5],[2,5],[4,5]]
const MELEE=["Longsword","Dagger","Rapier","Shortsword","Greatsword","Rapier","Longsword","Scimitar","Shortsword","Longsword","Dagger","Dagger"]
const RANGED=["Javelin","Light Crossbow","Longbow","Shortbow","Javelin","Shortbow","Light Crossbow","Shortbow","Dagger","Javelin","Light Crossbow","Light Crossbow"]
const ARMOR=["Chain mail","","Leather armor","Leather armor","","Leather armor","Chain mail","Leather armor","","Chain mail","","Leather armor"]
const STYLE=["Defense","Arcane magic","Spellcasting","Expertise","Rage • resist bludgeoning, piercing and slashing and hit harder","Inspiration • bolster an ally’s next attack","Divine Spark • restore an ally’s HP","Wild Shape • assume a known Beast form","Martial arts • bonus strikes in reach","Lay on Hands • touch healing","Innate Sorcery • stronger spells","Pact Magic • pact slots return on short rest"]
const POWER=["","","","","Rage","Inspire","Divine Spark","Wild Shape","Flurry","Lay on Hands","Innate Sorcery",""]
const LEVEL2=["Action Surge","Scholar","Archery","Cunning Action","Reckless Attack","Jack of All Trades","Channel Divinity","Wild Shape","Focus","Divine Smite","Sorcery Points","Invocations"]
static func index(h):return NAMES.find(h.get("class",""))
static func caster(h):return index(h) in [1,2,5,6,7,9,10,11]
static func pool(h):return "ranger_slots" if index(h)==2 else "wizard_slots"
static func cap(g,h,lv):
	var i=index(h)
	if i==11:
		var p=[0,0,0,0,0,0]
		p[mini(4,floori((lv-1)/2.0))]=1 if lv==1 else (3 if lv>=11 else 2)
		if lv>=11:p[5]=1
		return p
	return g.Progress.slots(lv,i in [2,9]) if caster(h) else [0,0,0,0,0,0]
static func charges(g,h,lv):
	match index(h):
		4:return 2+int(lv>=3)+int(lv>=6)+int(lv>=12)
		5:return maxi(1,g.mod(h.stats[5]))
		6,7:return 0 if lv<2 else (3 if lv>=6 else 2)
		8:return 0 if lv<2 else lv
		9:return 5*lv
		10:return 2
	return 0
static func restore(g,h,full):
	var i=index(h)
	var mx=charges(g,h,h.level)
	if full or i==8 or (i==5 and h.level>=5):h.power=mx
	elif i in [4,6,7]:h.power=mini(mx,h.get("power",0)+1)
	if full or i==11:
		var p=cap(g,h,h.level)
		if not full:p[5]=h.wizard_slots[5]
		h[pool(h)]=p
		h.slots=p[0]
	if h.get("subclass","")!="Battle Master":h.superiority=0
static func armor(g,h):
	if not h.get("hero",true) or h.equipment.Armor!="":return
	var base=10+g.mod(h.stats[1])
	match index(h):
		4:h.ac=maxi(h.ac,base+g.mod(h.stats[2])+2*int(preload("res://overworld/relics.gd").base(h.equipment["Off hand"])=="Shield"))
		8:
			if h.equipment["Off hand"]=="":h.ac=maxi(h.ac,base+g.mod(h.stats[4]))
		10:
			if h.get("subclass","")=="Draconic Sorcery":h.ac=maxi(h.ac,base+g.mod(h.stats[5]))
static func absorb(g,t,d):
	d=g.SpeciesCore.reaction_reduce(g,t,d)
	d=g.NewPaths.absorb(g,t,d)
	if t.get("ward",0)>0:
		var absorb_ward=mini(d,t.ward)
		t.ward-=absorb_ward
		d=g.adjust(t,"Arcane Ward",d,d-absorb_ward)
	var block=mini(t.get("buffer",0),d)
	if block>0:
		t.buffer-=block
		t.absorbed_hit=t.get("absorbed_hit",0)+block
		g.adjust(t,"Temporary HP",d,d-block)
		g.combat_note("%s • temporary HP absorb %d damage • %d temporary HP remain."%[t.name,block,t.buffer],"status")
	var final=d-block if g.Wild.active(t) else g.Ancestry.reduce_hit(g,t,d-block)
	if final!=d-block:g.adjust(t,"Relentless Endurance",d-block,final)
	return final
static func strike(g,a,t,d,element,parts=null,crit=false,pool=null):
	if a.get("rage",false) and not a.ranged:
		var extra=3 if a.level>=9 else 2
		d=g.adjust(a,"Rage",d,d+extra)
		if a.get("subclass","")=="Path of the Berserker" and a.get("frenzy",-1)!=g.turn_stamp:
			a.frenzy=g.turn_stamp
			var total=d
			total+=g.Magic.dice(g,extra,6,pool)
			d=g.adjust(a,"Frenzy",d,total)
	
	var extra_dmg=g.NewPaths.weapon(g,a,t,parts,crit,pool)
	if not g.conserving() and g.Paths.path(a)=="Gloom Stalker" and a.get("ambush",0)<maxi(1,g.mod(a.stats[4])) and a.get("ambush_stamp",-1)!=g.turn_stamp:
		a.ambush_stamp=g.turn_stamp
		a.ambush=a.get("ambush",0)+1
		var points=g.Magic.dice(g,4 if crit else 2,6,pool)
		g.combat_note("Dread Ambusher • %d psychic"%points,"damage")
		extra_dmg+=g.Impact.part(g,t,parts,"psychic",points)
	if a.get("sacred",false):
		var glow=g.Magic.dice(g,2 if crit else 1,8,pool)
		g.combat_note("Sacred Weapon • +%d radiant"%glow)
		extra_dmg+=g.Impact.part(g,t,parts,"radiant",glow)
	if a.get("companion",0)>0:d=g.adjust(a,"Companion",d,d+g.Magic.dice(g,2 if crit else 1,6,pool)+a.companion)
	if a.hero and a.get("focus",{}).get("mark",-1)==g.units.find(t):
		var spell=a.focus.spell
		var type="force" if spell in ["Hunter's Mark","Hunter’s Mark"] else g.Magic.ALL.get(spell,{}).get("el",element)
		var add=g.Magic.dice(g,2 if crit else 1,6,pool)
		g.combat_note("%s • +%d %s"%[spell,add,type])
		extra_dmg+=g.Impact.part(g,t,parts,type,add)
	return extra_dmg+g.Impact.part(g,t,parts,element,d)
static func kill(g,a,t):
	if a.get("subclass","")=="Fiend Patron" and t.hp==0 and not t.hero:
		a.buffer=g.adjust(a,"Dark One’s Blessing • temporary HP",a.get("buffer",0),maxi(a.get("buffer",0),a.level+g.mod(a.stats[5])))
		g.combat_note("Dark One’s Blessing • %d temporary HP"%a.buffer, "status")
static func guides_pack(h):
	return index(h)==2 and h.get("focus",{}).get("spell","")=="Conjure Animals" and h.focus.has("center")
static func power(g,confirmed=false):
	var actor=g.order[g.turn]
	var h=g.units[actor]
	if g.Wild.druid(h):g.Grove.menu(g,h,actor);return
	if guides_pack(h):
		if h.get("pack_move",false):g.Feral.aim(g,actor,"Guide pack")
		return
	if g.busy or g.finished or h.bonus_spent or h.get("power",0)<=0:return
	var i=index(h)
	if i in [4,5] and h.hidden and not confirmed:
		var msg="Your war cry will end Hidden." if i==4 else "Inspiring an ally will end Hidden."
		if i==4 and h.has("focus"):msg+="\n"+g.Focus.warning(g,actor,"Entering Rage")
		g.confirm_combat("Leave hiding?",msg,func():
			if g.order[g.turn]==actor:power(g,true))
		return
	if i==4 and h.has("focus"):
		if not confirmed:
			g.confirm_combat("End concentration?",g.Focus.warning(g,actor,"Entering Rage"),power.bind(g,true))
			return
		g.end_concentration(actor)
	if i==8:aim(g,"Flurry");return
	if i in [4,10]:
		apply(g,actor,actor)
		return
	g.MapTargets.single(g,POWER[i],func(j):return power_target(g,actor,j),func(j):apply(g,actor,j),60 if i==5 else 30 if i==6 else 5)
static func power_target(g,actor,j):
	var h=g.units[actor];var t=g.units[j];var i=index(h)
	if i not in [5,6,9] or h.bonus_spent or h.get("power",0)<=0 or not g.Triggers.capable(h):return false
	if not g.present(j) or t.get("dead",false) or t.has("swallowed_by") or t.hero!=h.hero:return false
	if g.unit_distance(actor,j,h.pos,t.pos)>(60 if i==5 else 30 if i==6 else 5) or not g.visible_between(h.pos,t.pos):return false
	if i==5:return j!=actor and t.hp>0 and not t.get("deafened",false)
	return t.hp<t.max_hp and not t.has("chill_until")
static func apply(g,actor,j,single=false):
	var h=g.units[actor]
	var t=g.units[j]
	var i=index(h)
	if i in [5,6,9] and (g.busy or g.finished or g.order[g.turn]!=actor or not power_target(g,actor,j)):return
	if i==7:g.Grove.menu(g,h,actor);return
	h.bonus_spent=true
	if not single:h.power-=1
	g.combat_note("%s • %s → %s"%[h.name,"Unarmed Strike" if single else POWER[i],t.name], "status")
	match i:
		4:
			g.Stealth.reveal(g,h,"war cry")
			h.rage=true
			h.erase("fanatical_used")
			g.arena.war_cry(actor)
			g.sound.cue("rage")
			g.combat_note(h.name+" • RAGE • resistance and +%d melee damage"%(3 if h.level>=9 else 2))
		5:
			g.Stealth.reveal(g,h,"Bardic Inspiration")
			t.inspired=g.rng.randi_range(1,10 if h.level>=10 else (8 if h.level>=5 else 6))
			g.combat_note("%s • Inspiration +%d to next attack"%[t.name,t.inspired])
			if g.Paths.path(h)=="College of Valor":t.guard=2
		6,9:
			var heal=mini(t.max_hp-t.hp,mini(10,h.power+1) if i==9 else g.rng.randi_range(1,8)+g.mod(h.stats[4])+int(g.Paths.path(h)=="Life Domain")*h.level)
			if i==9:h.power-=heal-1
			if t.hp==0:g.revive(j)
			t.hp+=heal
			g.Records.heal(h,t,heal)
			g.play_sound("heal")
			g.combat_note("%s restores %d HP."%[t.name,heal])
		8:
			var epoch=g.generation
			g.busy=true
			if not single and g.NewPaths.path(h)=="Warrior of Mercy" and h.level>=11 and g.NewPaths.ensure(g,h).get("mercy",0)>0 and g.NewPaths.state(h).get("harm",false):
				g.NewPaths.state(h).mercy-=1;h.mercy_free_harm=g.turn_stamp
			for k in (1 if single else (3 if h.level>=10 else 2)):
				if t.hp<=0:break
				var title="Unarmed Strike" if single else "Flurry "+str(k+1)
				var roll=await g.visible_attack(actor,j,title,g.mod(h.stats[1])+g.Progress.pb(h.level),false,5,epoch)
				if roll.is_empty() or epoch!=g.generation:return
				await g.MonsterFX.run(g,g.attack_profile(actor,"Unarmed Strike","melee"),actor,j,epoch,roll.hit)
				if epoch!=g.generation:return
				if not roll.hit:continue
				if g.Paths.path(h)=="Warrior of the Open Hand" and not single and not t.prone:
					t.prone=true
					g.combat_note(t.name+" • Open Hand • knocked prone")
				var sides=10 if h.level>=11 else (8 if h.level>=5 else 6)
				var damage=g.mod(h.stats[1])
				var dice=[]
				for count in (2 if roll.critical else 1):
					var value=g.rng.randi_range(1,sides)
					damage+=value
					dice.append(str(value))
				await g.Damage.play(g,epoch,title,t.pos,g.Damage.same(sides,dice),damage,roll.critical,{"quick":not single})
				if epoch!=g.generation:return
				await g.wizard_damage(j,g.element_damage(t,"bludgeoning",damage)+g.NewPaths.mercy_hit(g,h,t,roll.critical),roll.critical,epoch,false,title)
				if epoch!=g.generation:return
			g.busy=false
			g.arena.fx.clear()
			g.check_end()
		10:h.innate=true
	g.refresh_combat()

const NOTES=["Critical on 19–20, initiative advantage","Sculpt Evocations at level 6","Hunter’s Mark can transfer from a defeated enemy","Fast Hands","Raging melee attacks are reckless and gain Frenzy once per turn","Inspiration grants +2 defense","Bonus healing on spells and Divine Spark","Change land spells at camp","Flurry hits knock enemies prone","Sacred Weapon adds 1d8, Aura of Protection at level 6","Unarmored defense, elemental affinity at level 6","Defeating an enemy grants temporary HP"]
static func status(u):
	var tags=[]
	for pair in [["guard","Defense"],["buffer","Temp HP"],["inspired","Inspiration"],["blessed","Blessed"],["weakened","Weakened"]]:
		if u.get(pair[0],0)>0:tags.append(pair[1]+" "+str(u[pair[0]]))
	for tag in ["rage","reckless","haste","shielded","beast","sacred","innate","bound","companion","longstrider"]:
		if u.get(tag,false):tags.append(u.get("wild_form","Beast") if tag=="beast" else tag.capitalize())
	return " • ".join(tags)
static func technique(g):
	var idx=g.order[g.turn]
	var h=g.units[idx]
	if g.busy or g.finished:return
	if index(h)==4:
		if h.level<2 or h.get("attack_started",false):return
		h.reckless_pending=not h.get("reckless_pending",false)
		g.write_log(h.name+" • Reckless Attack "+("selected for the first attack." if h.reckless_pending else "cancelled."))
		g.refresh_combat()
		return
	if index(h)==8:aim(g,"Unarmed Strike");return
	if index(h)==11:
		var j=mini(4,floori((h.level-1)/2.0))
		var top=cap(g,h,h.level)[j]
		if h.wizard_slots[j]>=top:g.write_log("Pact slots are full.");return
		if h.get("cunning_used",false) or not g.use_action():return
		h.cunning_used=true
		h.wizard_slots[j]=mini(top,h.wizard_slots[j]+ceili(top/2.0))
		g.write_log("Magical Cunning • pact slots restored.")
		g.refresh_combat()
		return
	if h.bonus_spent:return
	var d=AcceptDialog.new()
	g.add_child(d)
	d.title="Font of Magic"
	var box=g.book_frame(d,Color("#263342"))
	g.label(box,"Spend Sorcery Points to restore one expended spell slot.",18)
	var top=cap(g,h,h.level)
	for j in 5:
		if top[j]<=0:continue
		var cost=[2,3,5,6,7][j]
		var b=g.button(box,"Level %d    /    %d SP"%[j+1,cost],func():
			h.sp-=cost
			h.wizard_slots[j]+=1
			h.bonus_spent=true
			d.hide()
			g.refresh_combat())
		b.disabled=h.sp<cost or top[j]<=h.wizard_slots[j]
		b.tooltip_text="Bonus action • Spend %d Sorcery Points\nRestore one expended level %d spell slot. Requires a missing slot and enough points; cannot exceed your normal slot maximum. Sorcery Points recover on a long rest.\n%d SP available. %d of %d slots currently ready."%[cost,j+1,h.sp,h.wizard_slots[j],top[j]]
	d.visibility_changed.connect(func():
		if not d.visible:d.queue_free())
	g.popup_safe(d,Vector2i(520,390))

const HINTS={4:"Rage • Bonus action. Halve bludgeoning, piercing and slashing damage and increase melee damage for this encounter.",5:"Inspire an ally within 60 ft. Add a die to their next attack. Costs a bonus action.",6:"Divine Spark • Bonus action. Restore HP to a wounded ally within 30 ft.",7:"Wild Shape • Bonus action. Change form, use Beast actions or call a familiar.",8:"Flurry • Spend 1 Focus and a bonus action to strike one adjacent enemy twice, three times from level 10. Click a highlighted enemy. Open Hand hits knock it prone.",9:"Lay on Hands • Bonus action. Heal an adjacent ally using up to 10 points from your pool.",10:"Innate Sorcery • Bonus action. Improve your spell attack rolls and spell save DC for the encounter."}
static func eligible(g,j):
	if j<0 or g.busy or g.finished or g.modal_pending:return false
	var i=g.order[g.turn]
	var a=g.units[i]
	var t=g.units[j]
	return index(a)==8 and a.hp>0 and not a.bonus_spent and (g.spell_choice!="Flurry" or a.get("power",0)>0) and not t.hero and not t.hidden and t.hp>0 and g.present(j) and g.melee_allowed(i,j) and g.unit_distance(i,j,a.pos,t.pos)==5 and g.visible_between(a.pos,t.pos)
static func aim(g,n):
	if g.spell_choice==n:g.cancel_targeting();return
	g.spell_choice=n
	g.spell_payment="monk"
	g.targeting=false
	g.refresh_combat()
	if g.arena.targets.is_empty():
		g.write_log("No enemy in reach. Move adjacent to a visible enemy first.")
		g.cancel_targeting()
	else:g.write_log(n+" • Click a highlighted enemy. Right-click or Esc cancels.")
static func hit(g,j):
	if not eligible(g,j):return
	var single=g.spell_choice=="Unarmed Strike"
	g.spell_choice=""
	g.arena.targets.clear()
	g.arena.spell_cells.clear()
	await apply(g,g.order[g.turn],j,single)

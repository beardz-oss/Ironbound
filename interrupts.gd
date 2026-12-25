extends RefCounted

const SPELLS=["Counterspell","Hellish Rebuke","Feather Fall","Shield"]
const NOTES={"Counterspell":"When you see a creature casting within 60 ft, force a Constitution save. On failure it loses the action and keeps its spell slot.","Hellish Rebuke":"When a visible enemy within 60 ft damages you, retaliate for 2d10 fire plus 1d10 per slot above first. Dexterity saves for half.","Feather Fall":"Protect a falling ally within 60 ft from impact damage and a hard landing. Does not stop spikes.","Shield":"Block Magic Missile or turn a hit into a miss with +5 AC until your next turn."}

static func register(h,key,desc):
	for n in SPELLS:
		var s=n.to_lower()
		var listed=key==s or key.begins_with(s+" (")
		if "spellcast" in key or "protective magic" in key:
			var clean=desc.replace("fire shield","").replace("shield of faith","").replace("shield, +","")
			var regex=RegEx.new()
			regex.compile("\\b"+s+"\\b")
			listed=regex.search(clean)!=null
		if not listed:continue
		if not h.has("interrupts"):h.interrupts={}
		var count=1
		for k in [2,3,4]:
			if str(k)+"/day" in key:count=k
		if "at will" in key:count=99
		for line in desc.split("\n"):
			if s not in line:continue
			if "at will" in line and "spell" not in line or "without expending a spell slot" in line:count=99
			for k in [1,2,3,4]:
				if str(k)+"/day" in line or str(k)+" slots" in line:count=k
		h.interrupts[n]=maxi(count,h.interrupts.get(n,0))
		var test=RegEx.new()
		test.compile("save dc (\\d+)")
		var match_dc=test.search(desc)
		if match_dc:h.interrupt_dc=int(match_dc.get_string(1))

static func dc(g,h,n=""):
	if g.Triggers.player(h):return 8+g.Progress.pb(h.level)+g.Magic.modifier(g,h,n)
	return h.get("interrupt_dc",8+int(h.get("prof",2))+g.mod(maxi(h.stats[5],h.stats[3])))

static func sees(g,i,j):
	if i==j:return true
	var a=g.units[i]
	var t=g.units[j]
	return g.unit_distance(i,j,a.pos,t.pos)<=60 and g.Charms.visible(g,i,j)

static func costs(g,i,name):
	var h=g.units[i]
	var tier=g.Magic.ALL[name].l
	if not h.get("reaction",false) or not g.Triggers.capable(h):return []
	if h.get("silenced",false) or h.get("rage",false):return []
	if not g.Triggers.player(h):
		return [[tier,name]] if h.get("interrupts",{}).get(name,0)>0 else []
	if not g.Triggers.ready(g,h,name):return []
	var opts=[]
	for token in g.Magic.Origin.free_options(h,name):opts.append([token,g.Magic.Origin.free_label(h,token)])
	for lv in g.Triggers.slots(g,i):
		if lv<tier:continue
		var extra="   •   %dd10 fire"%(lv+1) if name=="Hellish Rebuke" else ""
		opts.append([lv,"%s   /   Level %d   •   %d left%s"%[name,lv,h[g.Kit.pool(h)][lv-1],extra]])
	return opts

# Reserve the reaction first. The stack is finite, even if two casters
# interrupt each other's Counterspells. A failed cast retains its slot.
static func request(g,i,n,info,epoch):
	if epoch!=g.generation:return 0
	var h=g.units[i]
	var lv=await g.Triggers.choose(g,h,n,info,costs(g,i,n),epoch)
	if not lv or epoch!=g.generation or not h.reaction:return 0
	h.reaction=false
	g.combat_note("%s reacts with %s."%[h.name,n],"status")
	if not g.Triggers.player(h):
		h.interrupts[n]-=1
		await g.announce(i,n,epoch,"Reaction",1.15)
	if epoch!=g.generation:return 0
	if await counter(g,i,n,epoch):
		if lv<=-100 and epoch==g.generation:g.Magic.pay(h,n,lv)
		return 0
	if epoch!=g.generation:return 0
	if g.Triggers.player(h):
		h.reaction_payment=g.Triggers.spend(g,i,n,lv)
		await g.Surge.after(g,i,lv,epoch)
		if epoch!=g.generation:return 0
	else:g.Stealth.cast(g,h,n)
	return g.Magic.cast_level(h,n,lv)

static func counter(g,caster,name,epoch):
	if epoch!=g.generation:return false
	var h=g.units[caster]
	for i in g.order:
		if epoch!=g.generation:return false
		var t=g.units[i]
		if t.hero==h.hero or costs(g,i,"Counterspell").is_empty() or not sees(g,i,caster):continue
		var goal=dc(g,t,"Counterspell")
		if g.Hazards.blocked(g,t.pos,3,h.pos):continue
		if not await request(g,i,"Counterspell","%s is casting %s. Interrupt with a DC %d Constitution save?"%[h.name,name,goal],epoch):continue
		if epoch!=g.generation:return false
		var bonus=g.saving_bonus(caster,2)
		var trace={"who":caster}
		var total=g.Focus.save_die(g,caster,2,false,trace)+bonus
		await g.check_animation(h.pos,total,goal,bonus,epoch,"Counterspell • CON save",{},trace)
		if epoch!=g.generation:return false
		if total<goal:
			g.combat_note("%s interrupts %s • %s fails. Action spent, no spell slot lost."%[t.name,h.name,name],"status")
			await g.flash(h.pos,"ability","COUNTERED",epoch,.48)
			return true
		g.combat_note(h.name+" holds the spell together.","status")
	return false

static func rebuke(g,i,j,epoch):
	if j<0 or j>=g.units.size() or i==j:return
	var h=g.units[i]
	var t=g.units[j]
	if h.hero==t.hero or t.hp<=0 or costs(g,i,"Hellish Rebuke").is_empty() or not sees(g,i,j):return
	var lv=await request(g,i,"Hellish Rebuke","%s hurt you. Wreathe them in flames? Dexterity saves for half damage."%t.name,epoch)
	if not lv or epoch!=g.generation:return
	var goal=dc(g,h,"Hellish Rebuke")
	var bonus=g.saving_bonus(j,1)
	var trace={"who":j}
	var total=g.Focus.save_die(g,j,1,false,trace)+bonus
	var pool=[]
	var raw=g.Magic.Origin.damage_penalty(g,h,g.Magic.dice(g,lv+1,10,pool))
	await g.flash(t.pos,"ability","HELLISH REBUKE",epoch,.45)
	if epoch!=g.generation:return
	await g.check_animation(t.pos,total,goal,bonus,epoch,"Hellish Rebuke • DEX save",{},trace)
	if epoch!=g.generation:return
	await g.Damage.play(g,epoch,"Hellish Rebuke",t.pos,pool,raw)
	if epoch!=g.generation:return
	var amount=raw if total<goal else floori(raw*.5)
	g.combat_note("Hellish Rebuke • %dd10 = %d → %d fire"%[lv+1,raw,amount],"damage")
	await g.wizard_damage(j,g.element_damage(t,"fire",amount),false,epoch,true,"Hellish Rebuke",i)

static func feather(g,j,epoch):
	var t=g.units[j]
	for i in g.order:
		if epoch!=g.generation:return false
		if g.units[i].hero!=t.hero or not sees(g,i,j):continue
		if await request(g,i,"Feather Fall",t.name+" is falling. Soften the landing?",epoch):
			g.combat_note(t.name+" drifts safely to the ground.","status")
			return true
	return false

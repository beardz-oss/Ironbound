extends RefCounted

# Remember only changes since Auto was enabled. Resuming with an existing
# injury must not cause the same announcement every turn.
const DANGER={"banished":"Banished","astral":"Removed from combat","incapacitated":"Incapacitated","bound":"Bound","restrained":"Restrained","stunned":"Stunned","spell_blind":"Blinded","chaos_blind":"Blinded","chaos_goat":"Transformed","chaos_plant":"Transformed","lethargy":"Lethargy","blind":"Blinded","spell_slow":"Slowed","paralyzed":"Paralyzed"}
var previous={}
var reason=""
var epoch=-1

func events(g):
	var state={}
	for i in g.units.size():
		var h=g.units[i]
		if not h.hero:continue
		if h.hp<=0:
			state[str(i)+"/down"]=h.name+(" has fallen" if h.get("dead",false) else " is unconscious")
			continue
		var impair=g.ControlMagic.state(h)
		if impair:state[str(i)+"/"+impair]=h.name+" • "+impair
		if h.has("swallowed_by"):state[str(i)+"/swallowed"]=h.name+" • Swallowed"
		for k in DANGER:
			if h.get(k,false):state[str(i)+"/"+k]=h.name+" • "+DANGER[k]
		for k in ["str_drain","max_drain"]:
			if h.get(k,0)>0:state["%d/%s/%d"%[i,k,h[k]]]=h.name+(" • Strength drained" if k=="str_drain" else " • Maximum HP drained")
	return state

func arm(g):
	reason=""
	epoch=g.generation
	previous=events(g)

func check(g):
	if not g.auto_combat or g.finished or epoch!=g.generation:return
	var current=events(g)
	for k in current:
		if not previous.has(k):
			pause(g,current[k])
			break
	previous=current

func pause(g,cause):
	if not g.auto_combat or g.finished or not g.Catalogue.pauses:return
	reason=cause
	g.auto_combat=false
	# Finish the interrupting action under the old spending policy.
	if g.busy:g.auto_action_epoch=g.generation
	g.combat_note("AUTO-COMBAT PAUSED • "+cause+". Manual control resumes at your next opportunity.","status")
	if is_instance_valid(g.auto_button):g.auto_button.text="Resume Auto-Combat"
	if is_instance_valid(g.arena):g.arena.notices.announce("AUTO-COMBAT PAUSED",cause,"Manual control",3.2)

static func injuries(h):
	var rows=[]
	if h.get("dead",false):rows.append(["×","Fallen","Requires revival.",Color("#f4998b")])
	if h.get("str_drain",0)>0:
		var strength=h.get("wild_base",{}).get("stats",h.stats)[0]
		rows.append(["S","Strength drained","−%d STR   •   %d → %d    /    Long rest or Greater Restoration."%[h.str_drain,strength+h.str_drain,strength],Color("#f4998b")])
	if h.get("max_drain",0)>0:
		rows.append(["H","Maximum HP drained","−%d maximum HP   •   Healing capped at %d    /    Long rest or Greater Restoration."%[h.max_drain,h.max_hp],Color("#f4998b")])
	return rows

static func sheet(g,page,h,i=-1):
	var rows=injuries(h)
	if i>=0:
		for r in g.Effects.list(g,i):
			if r[1] not in ["Strength drained","Maximum HP drained"]:rows.append(r)
	else:
		if h.has("potion_veil"):rows.append(["I","Invisibility","%d min left. Ends on an attack, a spell or dealing damage."%ceili(h.potion_veil/60.0),g.Effects.GOOD])
		if h.has("potion_vital"):rows.append(["V","Vitality","Maximum healing from Hit Dice for %d more min."%ceili(h.potion_vital/60.0),g.Effects.GOOD])
		var timers=g.Durations.describe(h)
		if timers:rows.append(["+","Active magic",timers,g.Effects.GOOD])
		if g.Wild.active(h):rows.append(["W","Wild Shape",h.wild_form+"   •   Revert in the Druid menu.",g.Effects.GOOD])
	var section=g.book_frame(page,Color("#253739") if not rows else Color("#27343a"))
	section.name="StatusEffects"
	g.label(section,"STATUS EFFECTS",15,Color("#f0cf8e"))
	if not rows:g.label(section,"No active effects",15,Color("#9cbbba"))
	for r in rows:
		var card=g.label(section,r[1].to_upper()+"   •   "+r[2],16,Color(r[3]))
		card.tooltip_text=r[2]


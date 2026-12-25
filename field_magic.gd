extends RefCounted
const M=preload("res://grimoire.gd")
const K=preload("res://kit.gd")
const COLOR=Color("#bde5d3")
const GROUPS={"heal":"Healing","stabilize":"Healing","revive":"Healing","armor":"Protection","cleanse":"Protection","ward":"Protection","swift":"Movement","bless":"Enhancement","social":"Conversation","skill":"Skill checks","scout":"Investigation","light":"Investigation","survival":"Travel","supply":"Supplies"}

static func awake(h):
	return h.hp>0 and not h.get("dead",false) and (K.caster(h) or not M.source_grants(h).is_empty())
static func can(g,h,n):
	return awake(h) and n in M.available(g,h) and not M.options(g,h,n,true).is_empty()
static func group(n):
	return M.ALL[n].s in ["party","sphere"] and M.ALL[n].k!="light" or n in ["Heroes' Feast","Pass without Trace","Water Breathing","Water Walk","Wind Walk"]
static func targets(g,h,n):
	var x=M.ALL[n]
	var out=[]
	if n in g.Craft.FIELD_BUFFS:
		if n=="Greater Invisibility":return g.travellers().filter(func(a):return not a.get("dead",false))
		return [h]
	for t in g.travellers():
		if n in ["Aid","Death Ward"]:
			if not t.get("dead",false):out.append(t)
			continue
		if x.r==0 and not group(n) and x.k not in M.FIELD and t.id!=h.id:continue
		if not M.valid_friend(t,n):continue
		if x.k=="swift" and t.get("field_haste" if n=="Haste" else "field_speed",false):continue
		if x.k=="armor" and (t.get("field_armor",false) if n=="Mage Armor" else t.get("field_guard",0)>=2):continue
		if x.k=="bless" and (t.get("field_favor",false) if n=="Divine Favor" else t.get("field_bless",0)>0):continue
		if n=="Lesser Restoration":continue
		if x.k=="ward" and not M.options(g,h,n,true).any(func(l):return 12+maxi(0,l-1)*5>t.get("field_buffer",0)):continue
		if ("scout" if x.k=="light" else x.k) in t.get("skill_magic",[]):continue
		out.append(t)
	return out
static func prepared(g,h):
	var out=[]
	if not awake(h):return out
	for n in M.available(g,h):
		if n not in g.Catalogue.LIVE:continue
		var x=M.ALL[n]
		if n in ["Knock","Arcane Lock","Charm Person","Charm Monster"]:continue
		if not GROUPS.has(x.k) or M.options(g,h,n,true).is_empty():continue
		if not targets(g,h,n).is_empty():out.append(n)
	return out
static func casters(g):
	var page=g.Scenes.sheet(g,"Field magic   /   Choose a caster")
	var found=false
	g.label(page,"To charm an NPC, speak to them with a character who has Charm Person or Charm Monster prepared.",15,COLOR)
	for h in g.adventure_members():
		var names=prepared(g,h)
		if names.is_empty():continue
		found=true
		var counts=[]
		for i in 6:
			var value=h.get(K.pool(h),[0,0,0,0,0,0])[i]
			if value>0:counts.append("L%d × %d"%[i+1,value])
		g.adventure_choice(page,"%s    •    %s    /    %d spells\n%s"%[h.name,h["class"],names.size(),"    ".join(counts)],spells.bind(g,h))
	if not found:g.label(page,"No conscious caster has a prepared field spell with a valid target and available casting resource. Check your preparations at camp.",17)
	if g.adventure_members().any(func(h):return h.pack.has("Potion of Healing")) and g.travellers().any(func(t):return t.hp<t.max_hp and not t.get("dead",false)):
		g.button(page,"Use a healing potion",potions.bind(g))
static func potions(g):
	var page=g.Scenes.sheet(g,"Healing potions")
	g.button(page,"‹ Casters",casters.bind(g))
	for h in g.adventure_members():
		if h.pack.has("Potion of Healing"):
			for t in g.travellers():
				if t.hp<t.max_hp and not t.get("dead",false):g.adventure_choice(page,"%s’s potion   →   %s   •   %d/%d HP"%[h.name,t.name,t.hp,t.max_hp],g.Camp.potion.bind(g,h,t))
static func spells(g,h):
	var page=g.Scenes.sheet(g,h.name+"   /   Prepared field spells")
	g.button(page,"‹ Casters",casters.bind(g))
	var search=LineEdit.new()
	search.placeholder_text="Filter spells or effects"
	page.add_child(search)
	var entries=VBoxContainer.new()
	page.add_child(entries)
	var names=prepared(g,h)
	for lv in 7:
		var first=true
		for n in names:
			var x=M.ALL[n]
			if x.l!=lv:continue
			if first:
				g.label(entries,"CANTRIPS" if lv==0 else "LEVEL %d"%lv,14,COLOR)
				first=false
			var caption="%s    •    %s    /    %s"%[n,"L%d"%x.l if x.l else "Cantrip",GROUPS[x.k]]
			g.adventure_choice(entries,caption,choose.bind(g,h,n)).tooltip_text=description(n)
	search.text_changed.connect(func(value):
		var head=null
		for child in entries.get_children():
			if child is Label:
				head=child
				head.hide()
			else:
				child.visible=value.is_empty() or child.text.to_lower().contains(value.to_lower())
				if child.visible:head.show())
static func description(n):
	if n in M.Cat.RULES:return M.Cat.RULES[n]
	var x=M.ALL[n]
	if x.k=="heal":
		if n=="Goodberry":return "Restore up to 10 HP."
		if n=="Heal":return "Restore up to 70 HP."
		return "Restore %dd%d HP plus the spellcasting modifier at base level."%[x.d[0],x.d[1]]
	if n=="Haste":return "Next battle • Concentration for 10 rounds. Double speed, +2 AC, advantage on DEX saves and one limited extra action. Ends with lethargy."
	if x.k=="light":return M.HELP.scout+" Until long rest. Look for extra options when inspecting objects."
	if x.k=="cleanse":return M.detail(n)
	if n in ["Mage Armor","Longstrider","Divine Favor"]:return M.detail(n).get_slice("\n",1)
	if n in ["Shield","Divine Smite"]:return M.detail(n)
	if x.k=="armor":return "+2 defense for the next battle."
	if x.k in M.FIELD:return M.HELP[x.k]+" Until long rest."
	return M.HELP[x.k]+(" Next battle." if x.k in ["ward","swift","bless"] else "")
static func choose(g,h,n):
	if n not in prepared(g,h):casters(g);return
	var list=targets(g,h,n)
	if group(n) and n!="Aid":
		confirm(g,h,n,list[0]);return
	preload("res://party_targets.gd").choose(g,n,func(t):return can(g,h,n) and t in targets(g,h,n),func(selected):
		if n=="Aid":aid_slots(g,h,selected)
		else:confirm(g,h,n,selected[0]),3 if n=="Aid" else 1)
static func aid_slots(g,h,selected):
	var n="Aid"
	var page=g.Scenes.sheet(g,h.name+" / Aid")
	g.button(page,"‹ Targets",choose.bind(g,h,n))
	g.label(page,"Targets • "+", ".join(selected.map(func(t):return t.name)),17,COLOR)
	for l in M.options(g,h,n,true):
		var tier=M.cast_level(h,n,l)
		g.adventure_choice(page,(M.Origin.free_label(h,l) if l<=-100 else "Free cast" if l==-2 else "Level %d • %d left"%[l,h[K.pool(h)][l-1]])+" / +%d HP for 8 hours"%(5*(tier-1)),func():
			if can(g,h,n) and l in M.options(g,h,n,true) and selected.all(func(t):return t in targets(g,h,n)):
				M.field_cast(g,h,selected[0],n,l,selected.duplicate()))
static func confirm(g,h,n,t):
	var page=g.Scenes.sheet(g,h.name+"   /   "+n)
	g.button(page,"‹ Targets",choose.bind(g,h,n))
	var party=group(n)
	g.label(page,"Target   •   "+("Eligible party members" if party else t.name),19,COLOR)
	g.label(page,description(n),16)
	var choices=OptionButton.new()
	for choice in g.Craft.MODES.get(n,[]):choices.add_item(choice)
	page.add_child(choices)
	choices.visible=choices.item_count>0
	for l in M.options(g,h,n,true):
		if n not in g.Craft.FIELD_BUFFS and n!="Death Ward" and M.ALL[n].k=="ward" and not targets(g,h,n).any(func(a):return (party or a.id==t.id) and a.get("field_buffer",0)<12+maxi(0,l-1)*5):continue
		g.adventure_choice(page,M.Origin.free_label(h,l) if l<=-100 else "Natural Recovery • free" if l==-2 else "Cast cantrip" if l==0 else "Cast at level %d    •    %d slots left"%[l,h[K.pool(h)][l-1]],func():cast(g,h,t,n,l,false,maxi(0,choices.selected))).tooltip_text=description(n)
static func cast(g,h,t,n,l,confirmed=false,mode=0):
	if n not in prepared(g,h) or not targets(g,h,n).has(t) or l not in M.options(g,h,n,true):casters(g);return
	if not confirmed and g.Focus.field_ask(g,h,n,cast.bind(g,h,t,n,l,true,mode)):return
	M.field_cast(g,h,t,n,l,[],mode)

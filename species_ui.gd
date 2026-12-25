extends RefCounted

const CORE=preload("res://species_core.gd")
const ORIGIN=preload("res://origin_feats.gd")
const PERSIST=["species_lineage","species_ability","species_skills","giant_ancestry","adrenaline_used","stonecunning_used","giant_used","large_form_used","draconic_flight_used","heroic_inspiration","breaths","origin_magic","human_origin_feat","source_spell_uses","spell_source_choice","high_elf_cantrip","high_elf_cantrip_changed","species_choices_locked","human_origin_locked","origin_choices_locked","keen_skill","inspiration_threshold","clockwork_devices","torch_lit","soiled","savage_enabled"]

static func show(g,parent,h):
	CORE.init(h);ORIGIN.ensure(h)
	g.label(parent,str(h.get("race","")),16,Color("#9acfb0"))
	var flow=HFlowContainer.new();flow.name="AncestryKeywords";flow.add_theme_constant_override("h_separation",8);flow.add_theme_constant_override("v_separation",6);parent.add_child(flow)
	for row in (g.ExtendedSpecies.trait_rows(h) if g.ExtendedSpecies.supported(h) else CORE.trait_rows(h)):
		preload("res://trait_chip.gd").add(g,flow,row.name,row.get("tooltip",row.text))

static func settle(h,u):
	for key in PERSIST:
		if not u.has(key):continue
		h[key]=u[key].duplicate(true) if u[key] is Dictionary or u[key] is Array else u[key]

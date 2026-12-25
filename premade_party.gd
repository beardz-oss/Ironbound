extends RefCounted
const Quick=preload("res://delve/quick_party.gd")
static func forming(g):
	return g.campaign.is_empty() and not g.delve_setup and g.adventure_history.is_empty() and g.guild.size()==4 and g.guild.all(func(h):return h.get("premade_party",false) and h.level==1 and h.xp==0)
static func create(g):
	g.skirmish.restore(g)
	g.reset_play_state()
	g.journey_id=g.Journeys.allocate()
	g.journey_label="Adventure • Premade party"
	fill_empty(g)
static func fill_empty(g):
	if not g.campaign.is_empty() or g.delve_setup or not g.guild.is_empty() or not g.party_ids.is_empty():return false
	var rng=RandomNumberGenerator.new();rng.randomize()
	if not Quick.fill(g,rng):return false
	for h in g.guild:h.premade_party=true
	g.guild_status="Four level-one heroes are ready, with random names, races, backgrounds and distinct classes. Review their tokens, equipment and spells, reroll the party, or choose Start Adventure."
	g.save_guild();g.show_party();return true
static func reroll(g):
	if not forming(g):return false
	g.guild=[];g.party_ids=[];g.next_id=1;g.party_gold=0;g.shared_storage=[]
	return fill_empty(g)

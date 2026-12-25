extends RefCounted

# Encounter IDs and clocks are local to a module. Everything needed to resume
# between the initial warning and rolling initiative is rebuilt at boot.
static func quiet(g,z):
	var rules=g.active_module().get("patrols",{}).get(z,{})
	if not rules or int(g.rules().get("patrol_percent",100))==0:return true
	return rules.get("stop",[]).any(func(flag):return g.flag(flag))

static func install(m):
	for zone in m.get("patrols",{}):
		var rules=m.patrols[zone]
		var i=0
		for row in rules.groups:
			i+=1
			var key="roam_step_"+zone+"_"+str(i)
			m.encounters[key]={"name":row.title,"monsters":row.monsters.duplicate(),"size":row.get("size",[15+i*2,13+i]),"goal":"Survive the patrol.","return":rules.get("return",zone),"biome":rules.biome,"intro":row.intro,"repeat":true}

static func patrol(key):return key.begins_with("roam_step_")

static func stride(v):
	var g=v.g
	var z=v.zone
	if g.DM.locked(g) or not g.party_conscious() or quiet(g,z):return false
	if v.at==v.star or v.door_in_reach() or (v.at not in v.lanes and g.Shelter.tier(g,v.here)>0):return false
	var tables=g.active_module().patrols
	var rules=tables[z]
	if v.here in rules.get("skip",[]):return false
	var table=rules.get("variants",{}).get(v.here,z)
	var pacing=float(g.rules().get("patrol_percent",100))/100.0
	var c=g.campaign
	if not c.has("patrols"):c.patrols={}
	if not c.patrols.has(z):
		var first=rules.get("first",[17,32])
		c.patrols[z]={"left":maxi(1,roundi(g.rng.randi_range(first[0],first[1])*pacing)),"last":""}
	var clock=c.patrols[z]
	if c.get("wild_lookout",0)>0:
		c.wild_lookout-=1
		if c.wild_lookout%2==0:return false
	clock.left-=1
	if clock.left>0:return false
	var gap=rules.get("interval",[24,44])
	clock.left=maxi(1,roundi(g.rng.randi_range(gap[0],gap[1])*pacing))
	var choices=[]
	for i in tables[table].groups.size():
		var k="roam_step_"+table+"_"+str(i+1)
		if k!=clock.last or tables[table].groups.size()==1:choices.append(k)
	var key=choices[g.rng.randi_range(0,choices.size()-1)]
	clock.last=key
	g.DM.erupt(g,key,g.active_module().encounters[key].intro)
	return true

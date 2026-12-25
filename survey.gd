extends Control
# A saved local survey. Indices are row-major; only the lit frontier can be entered.
const SITES = {
	"road":["Overturned cart","A barrel bears claw marks on the inside. Something rode out with the last delivery."],
	"brewery":["Shift ledger","The night crew vanished from the roster three days before the first complaint. Glowkindle has known about this for days."],
	"cellar":["Loose hoops","You wedge the loose hoops against the barrels. The rats scatter into view. No surprise penalty.","rats_spotted"],
	"mosaic":["Apprentice’s slate","A rhyme is scratched under the chalk dust. Sky above, hill below, river next and fire aglow."],
	"well":["Frayed rope","The rope is slick with venom. A second line lets you lower the bucket without disturbing the nest.","quiet_line"],
	"lab":["Copper valve","You close the gas line. The spider follows the hiss away from you. Gain +3 initiative here.","valve"],
	"store":["Sealed receipt","The same hand signed for both pest feed and barrels of growth tonic. You have proof of the source.","receipt"],
	"west_road":["Broken crook","Two sets of boot prints lead away from the cart. The shepherds are still on foot."],
	"village":["Market board","You pin a copy of the flock counts beside the prices. The merchant can now check the losses.","accounts"],
	"inn":["Discarded coat","Inside a torn coat you find a wolf hair wrapped in a page of careful handwriting."],
	"farm":["Split fence","You fasten the loose rails. A lamb stops bleating and noses your glove.","fence"],
	"woods":["Snare","You cut a poacher’s snare. A grey muzzle watches from the bracken, then disappears.","snare"],
	"den":["Bell cord","You pad the bells with moss. You can now approach without sounding the alarm.","bells"],
	"caverns":["Clay tablet","A paw has traced the boundary between the grazing land and the pack’s hunting grounds.","boundary"]
}
var game
var state: Dictionary
var site: Array
var walls: Array
var target: int
var outside: bool
var caption: Label
var inspect_button: Button
var lit: Array = []

func setup(g):
	game = g
	var key := str(g.campaign.location)
	site = SITES[key]
	outside = key in ["road","west_road","farm","woods","den","village"]
	var seed_index := posmod(key.hash(),3)
	walls = [[3,12,20,22,24,31,38,42],[11,12,13,15,21,30,32,33,39],[4,10,13,16,19,25,29,30,31,41]][seed_index]
	target = [16,43,34][seed_index]
	if not g.campaign.has("surveys"): g.campaign.surveys = {}
	if not g.campaign.surveys.has(key): g.campaign.surveys[key] = {"pos":27,"seen":{}}
	state = g.campaign.surveys[key]
	custom_minimum_size = Vector2(306,204)
	mouse_filter = Control.MOUSE_FILTER_STOP

func adjacent(i: int) -> Array:
	var out := []
	for j in [i-9,i+9,i+1,i-1]:
		if j>=0 and j<54 and abs(int(j)%9-i%9)<=1: out.append(j)
	return out

func reveal():
	lit.clear()
	var p := int(state.pos)
	lit.append(p)
	for i in adjacent(p):
		lit.append(i)
		if not walls.has(i): lit.append_array(adjacent(i))
	for i in lit: state.seen[str(i)] = true
	var near := p == target or adjacent(p).has(target)
	caption.text = "Click a lit square to move. Find the gold marker."
	if state.seen.has(str(target)): caption.text = str(site[0])+"  •  Move alongside to inspect."
	inspect_button.visible = near and not state.get("done",false)
	inspect_button.text = "Inspect  •  "+str(site[0])
	if state.get("done",false): caption.text = str(site[1])
	queue_redraw()

func inspect():
	if not inspect_button.visible or state.get("done",false) or not game.party_conscious(): return
	state.done = true
	game.sound.cue("discover")
	if site.size()>2: game.set_flag(site[2])
	game.note(str(site[0])+" • "+str(site[1]))
	game.checkpoint()
	game.show_exploration()

func walk(dest: int):
	if not game.party_conscious() or not lit.has(dest) or walls.has(dest): return
	var p := int(state.pos)
	if not adjacent(p).has(dest) and dest!=p:
		var reachable := false
		for i in adjacent(p):
			if not walls.has(i) and adjacent(i).has(dest): reachable = true
		if not reachable: return
	state.pos = dest
	reveal()
	game.checkpoint()

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		walk(floori(event.position.x*9/size.x)+9*floori(event.position.y*6/size.y))
		accept_event()

func _draw():
	var step := size/Vector2(9,6)
	for i in range(54):
		var r := Rect2(Vector2(i%9,floori(i/9.0))*step,step)
		var c := r.get_center()
		draw_rect(r,Color("#121a21"))
		if not state.seen.has(str(i)): continue
		var base := Color("#45624f") if outside else Color("#545665")
		draw_rect(r.grow(-1),base.lightened(0.035*(i%3)) if lit.has(i) else base.darkened(0.51))
		if walls.has(i):
			if outside:
				draw_circle(c,13,Color("#162f2a"))
				draw_circle(c-Vector2(2,3),9,Color("#285044"))
			else:
				draw_rect(r.grow(-3),Color("#232a33"))
				draw_line(r.position+Vector2(4,4),r.position+Vector2(step.x-4,4),Color("#97999a"),2)
		if i==target:
			draw_circle(c,13,Color("#eab758") if not state.get("done",false) else Color("#80b39d"))
			draw_string(ThemeDB.fallback_font,c+Vector2(-3,6),"!",0,-1,18,Color.BLACK)
		if i==int(state.pos):
			draw_circle(c,10,Color("#182230"))
			for v in [Vector2(-4,-4),Vector2(4,-4),Vector2(-4,4),Vector2(4,4)]: draw_circle(c+v,3,Color("#9bdff5"))

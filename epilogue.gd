extends RefCounted
const ART="res://epilogue/barovia.png"
const MOMENTS={"vasilka":9,"arabelle":10,"bones":11,"bridge":12,"burial":13,"children":14,"mage":15,"prisoners":16,"ritual":17,"beacon":18,"vats":19,"wine":19,"orphans":20,"towerdoor":21,"gift":22,"sergei":23,"festival":24}
const PLACES={"house":4,"village":3,"vallaki":3,"mill":6,"lake":3,"manor":5,"krezk":7,"wines":6,"hill":6,"berez":6,"tower":7,"temple":7,"mountain":7,"den":7,"castle":0}
const MISSED={
"house":"The windows of Death House remain dark. Your road never led inside; whatever waited there received no answer from you.",
"mill":"The old windmill still stands against the sky. You never climbed its steps. Victory over the Count cannot tell you what was hidden behind that door.",
"lake":"The lake reflects the first pale light. Its shore was a road you never took, its stories still unknown to you.",
"manor":"At Argynvostholt, a ruined dragon watches a road without your footprints. You never learned what the dead there were waiting for.",
"krezk":"Far above Krezk, the abbey's windows catch the light. You never crossed its threshold. The lives behind those walls remain outside your story.",
"wines":"The vineyard lies beyond the road you chose. You never went to the Wizard of Wines. The victory feast leaves a question in every empty cup.",
"hill":"Yester Hill rises beyond the trees. You never stood among its stones. Whatever answers it held, you leave without them.",
"berez":"Floodwater creeps through Berez. You never walked its drowned streets; the ruined village has no memory of your footsteps.",
"tower":"A lonely tower waits beside the water. Its door never opened for your party. Someone else's story remained on the other side.",
"temple":"Snow gathers before the Amber Temple. You never entered its halls. Some secrets are safer untouched—but you will never know what understanding you left behind.",
"mountain":"Mount Baratok disappears into the clouds. Your party never made that climb. The mountain keeps its unanswered voices.",
"den":"Beyond the woods, the werewolf den lies outside the path you traveled. You never saw who waited inside, or whom you might have helped."}
static func card(title,body,art,kind="memory"):
	return {"title":title,"body":body,"art":art,"kind":kind}
static func chapters(g):
	var freed=g.flag("coffin_0")
	var pages=[card("The night you challenged eternity","Castle Ravenloft rose above a valley that had forgotten how to hope. You entered its halls and faced the lord who called every life below his own.",0)]
	var names=[]
	for h in g.campaign.get("epilogue_cast",g.adventure_members()):names.append("%s — %s, level %d"%[h.name,h.get("class","Adventurer"),h.level])
	pages.append(card("The names Barovia will remember","This was your company at the end of the journey:\n\n"+"\n".join(names)+"\n\nBehind those names lie the choices that brought you here.",0))
	var events={}
	for place in g.active_module().locations:
		for e in g.active_module().locations[place].get("events",[]):events[e.key]={"title":e.title,"place":place}
	for key in g.campaign.get("deeds",{}):
		if key in ["final","coffin"]:continue
		var e=events.get(key,{"title":str(key).replace("_"," ").capitalize(),"place":"village"})
		var place=g.active_module().locations.get(e.place,{}).get("name","Barovia")
		pages.append(card(e.title,"You remember "+place+".\n\n"+str(g.campaign.deeds[key]),MOMENTS.get(key,PLACES.get(e.place,3))))
	pages.append(card("The Count falls","Where Strahd stood, there was only mist. The battle was won, but the curse still had a heartbeat. His trail led down into the crypts.",1))
	pages.append(card("The last heartbeat",str(g.campaign.get("deeds",{}).get("coffin","You finished what you came to do. Somewhere high above the crypt, an ordinary bird began to sing." if freed else "You accepted the throne. The valley gained a new prisoner.")),2))
	if freed:
		pages.append(card("Morning comes to Barovia","Shutters open. For a moment, no one speaks. Beyond the eastern gate, the mist draws back and the road continues farther than anyone remembers.\n\n"+str(g.campaign.get("outcome","The mists part")),3))
	else:
		pages.append(card("A throne is still a cage","From the highest tower, every road turns back toward you. The Count is gone. The valley has not been freed.\n\n"+str(g.campaign.get("outcome","A new darklord")),0))
	var unfinished=g.Ledger.tasks(g).filter(func(q):return not q.done)
	for q in unfinished:
		pages.append(card("Unfinished • "+q.title,"Your journal still holds a promise:\n\n“"+q.detail+"”\n\n"+("The Count's defeat did not finish this work. Somewhere beyond your victory, a question still waits for the answer you never brought." if freed else "The throne does not erase this unfinished work. This is one of the promises you left behind."),PLACES.get(q.get("place",""),0),"unfinished"))
	var visited=g.campaign.get("visited",[])
	for place in MISSED:
		if visited.has(place) or g.campaign.get("location","")==place:continue
		pages.append(card("The road not taken • "+g.active_module().locations[place].name,MISSED[place],PLACES[place],"unvisited"))
	pages.append(card("What you leave behind","You could not walk every road or answer every cry. What you did mattered. So did the things you left undone.\n\n"+("At the gate, the world is wider than it was yesterday. You step into the light, carrying both your victory and the names you will never quite forget." if freed else "Above the valley, the castle waits for your first command. Below it, doors close against the dark."),8 if freed else 0,"closing"))
	return pages
static func texture(index):
	var grid=3 if index<9 else 4
	var path=ART if index<9 else "res://epilogue/memories.png"
	if index>=9:index-=9
	var source=load(path) if ResourceLoader.exists(path) else ImageTexture.create_from_image(Image.load_from_file(path))
	var atlas=AtlasTexture.new()
	atlas.atlas=source
	var size=source.get_size()/float(grid)
	atlas.region=Rect2(Vector2(index%grid,floori(index/float(grid)))*size,size)
	return atlas
static func show(g,index=-1):
	if not g.flag("coffin"):return
	if not g.campaign.has("epilogue_cast"):
		g.campaign.epilogue_cast=g.adventure_members().map(func(h):return {"name":h.name,"class":h.get("class","Adventurer"),"level":h.level})
	var pages=chapters(g)
	if index<0:index=int(g.campaign.get("epilogue_page",0))
	index=clampi(index,0,pages.size()-1)
	g.campaign.epilogue_page=index
	g.checkpoint()
	g.in_exploration=false
	g.adventure_battle=false
	g.reset_ui()
	g.sound.stop_prophecy()
	g.sound.change(28)
	g.adventure_header("Barovia • The final chapter","%d / %d  •  %s"%[index+1,pages.size(),"Unfinished stories" if pages[index].kind=="unfinished" else "Roads not taken" if pages[index].kind=="unvisited" else "Your adventure"])
	var page=g.adventure_scroll(g.root)
	var panel=g.panel(page)
	var picture=TextureRect.new()
	picture.name="EpiloguePicture"
	picture.texture=texture(pages[index].art)
	picture.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size=Vector2(0,clampf(g.get_viewport_rect().size.y*.36,160,360))
	panel.add_child(picture)
	picture.modulate.a=0
	picture.create_tween().tween_property(picture,"modulate:a",1.0,.6)
	g.label(panel,pages[index].title,25,Color("#f2d398"))
	g.label(panel,pages[index].body,20,Color("#e5e0cf"))
	var nav=HBoxContainer.new()
	g.root.add_child(nav)
	g.button(nav,"Previous",show.bind(g,index-1)).disabled=index==0
	g.button(nav,"Continue →" if index<pages.size()-1 else "Return to guild",show.bind(g,index+1) if index<pages.size()-1 else g.show_party)
	g.button(nav,"Restart story",show.bind(g,0)).disabled=index==0
	g.button(nav,"Leave epilogue",g.show_party)
	var music=g.button(nav,"Music • "+("On" if g.sound.music else "Off"),func():pass)
	music.pressed.connect(g.sound.toggle.bind(music,true))

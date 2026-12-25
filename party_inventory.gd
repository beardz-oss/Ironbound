extends VBoxContainer

# Both sheets build this same control. Moves carry a reference to the open
# sheet and the source slot, never an extra copy of the item in the campaign.
const Tile=preload("res://inventory_tile.gd")
const GOLD=Color("#efcf92")
const MINT=Color("#9ae2c2")
const EQUIPPED=Color("#253f42")
const PACK=Color("#262d37")
const EMPTY=Color("#192429")
const ORDER=["Main hand","Off hand","Armor","Headgear","Cloak","Amulet","Gloves","Footwear","Ring 1","Ring 2","Instrument"]
var g
var hero
var dialog
var tabs
var index=-1
var field=false
var combat=false
var party
var detail
var now
var selected_name
var equipped_name
var equipped_box
var comparison
var hint_bar
var hint_text
var previews={}
var actions
var selected={}
var cells=[]
var pack_order=[]
var group=[]

func setup(game,h,d,adventure,idx):
	g=game
	hero=h
	index=idx
	name="Loadout"
	combat=idx>=0
	field=adventure
	dialog=g.sheet if combat else d
	tabs=get_parent().get_parent().get_parent()
	if combat and not h.hero:
		for r in g.Bag.entries(h):
			g.label(self,"%s    •    %s"%[r[0],r[1] if r[1]!="" else "Pack"],15)
		return
	add_theme_constant_override("separation",6)
	build_party()
	draw_slots()

func build_party():
	var host=tabs.get_parent()
	var prior=host.get_node_or_null("PartyRoster")
	if prior:
		host.remove_child(prior)
		prior.queue_free()
	party=HBoxContainer.new()
	party.name="PartyRoster"
	party.add_theme_constant_override("separation",5)
	host.add_child(party)
	host.move_child(party,tabs.get_index())
	if combat:
		group=g.units.filter(func(m):return m.hero and not m.has("guest_key"))
	elif field:group=g.adventure_members().filter(func(m):return not m.has("guest_key"))
	else:
		group=g.party_ids.map(func(id):return g.guild_find(id)).filter(func(m):return not m.is_empty())
		if not hero in group:group.push_front(hero)
	party.visible=group.size()>1
	for m in group:
		var b=Tile.new()
		party.add_child(b)
		b.name="Hero_"+str(int(m.id))
		b.text="%s\n%d/%d HP   ·   AC %d"%[m.name,m.hp,m.max_hp,m.ac]
		if g.TempHP.value(m)>0:b.text+="\n+%d TEMP HP"%g.TempHP.value(m)
		b.tooltip_text=g.TempHP.HELP
		b.custom_minimum_size=Vector2(104,70 if g.TempHP.value(m)>0 else 52)
		b.clip_text=true
		b.size_flags_horizontal=SIZE_EXPAND_FILL
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size",14)
		b.add_theme_constant_override("h_separation",7)
		g.tokens.icon(b,m,35)
		g.color_action(b,Color("#725232") if m==hero else Color("#253d42"))
		b.add_theme_color_override("font_color",GOLD if m==hero else Color("#e6ecdf"))
		b.tooltip_text="%s   •   %s %d\n%s\nClick to view this character. Drop an item here to give one."%[m.name,m["class"],m.level,g.Carry.line(g,m)]
		if combat:b.tooltip_text+="\nOn your turn, hand an item to an adjacent ally using your item interaction."
		b.pressed.connect(switch_to.bind(m))
		b.destination="party/"+str(int(m.id))
		b.allowed=can_drop
		b.dropped=drop

func switch_to(m):
	if not live() or m==hero:return
	var tab=tabs.get_current_tab_control().name
	if combat:
		g.close_sheet()
		g.open_sheet(g.units.find(m),tab)
	else:
		dialog.hide()
		dialog.queue_free()
		g.manage_adventure_inventory(m.id,field,tab=="Inventory",0,tab)

func live():
	return is_inside_tree() and is_instance_valid(dialog) and not dialog.is_queued_for_deletion() and (not combat or g.sheet_index==index and g.sheet==dialog)

func editable():
	if not live() or hero.has("guest_key") or g.Wild.active(hero):return false
	if combat:return not g.finished and not g.auto_combat and not g.modal_pending and not hero.get("incapacitated",false) and g.inventory_editable(index)
	return not hero.get("dead",false)

func recipient(dest):
	for m in group:
		if "party/"+str(int(m.id))==dest:return m
	return {}

func owns(data):
	if data.get("panel",0)!=get_instance_id() or not data.has_all(["source","item"]) or data.item=="":return false
	if data.source=="BACKPACK":return data.item in hero.pack
	return hero.equipment.get(data.source,"")==data.item

func compatible(item,dest):
	var natural=g.Bag.slot(g,hero,item)
	if natural=="" or not hero.equipment.has(dest):return false
	if natural!=dest and not (natural.begins_with("Ring ") and dest in ["Ring 1","Ring 2"]):return false
	if dest=="Off hand" and g.Relics.base(hero.equipment["Main hand"]) in g.TWO_HANDED:return false
	return true

func reachable(data,dest):
	if not data is Dictionary or not owns(data) or not editable():return false
	if dest.begins_with("party/"):
		var m=recipient(dest)
		if not m or m==hero or m.get("dead",false) or g.Wild.active(m):return false
		if not combat:return true
		var j=g.units.find(m)
		return j>=0 and g.present(j) and m.hp>0 and not m.has("swallowed_by") and g.unit_distance(index,j,hero.pos,m.pos)<=5 and g.visible_between(hero.pos,m.pos)
	if dest.begins_with("pack/"):
		var at=int(dest.get_slice("/",1))
		return at>=0 and at<pack_order.size() and (data.source!="BACKPACK" or pack_order[at]!=data.item)
	return dest!=data.source and compatible(data.item,dest)

func eligible(data,dest):
	if not reachable(data,dest):return false
	return not dest.begins_with("party/") or g.Carry.fits(g,recipient(dest),data.item)

func warn(msg=""):
	hint_bar.text=msg if msg else hint_text
	hint_bar.add_theme_color_override("font_color",Color("#ffad91") if msg else Color("#b4cfce"))

func can_drop(data,dest):
	if not reachable(data,dest):return false
	var msg=g.Carry.reason(g,recipient(dest),data.item) if dest.begins_with("party/") else ""
	warn(msg)
	return msg==""

func drop(data,dest):
	if not can_drop(data,dest):return
	var item=data.item
	var in_pack=data.source=="BACKPACK"
	var to_pack=dest.begins_with("pack/")
	var giving=dest.begins_with("party/")
	var to=recipient(dest) if giving else {}
	var place=int(dest.get_slice("/",1)) if to_pack else -1
	if to_pack and in_pack:
		var old=pack_order.find(item)
		if old<0:return
		pack_order[old]=pack_order[place]
		pack_order[place]=item
		hero.pack_order=pack_order.duplicate()
		if not combat:g.checkpoint()
		refresh()
		return
	if giving and not g.Carry.receive(g,to,item):return
	if in_pack:hero.pack.erase(item)
	else:hero.equipment[data.source]=""
	if to_pack:
		hero.pack.append(item)
		if item not in pack_order and not pack_order[place]:pack_order[place]=item
	elif not giving:
		var previous=hero.equipment[dest]
		if previous!="":
			if not in_pack and compatible(previous,data.source):hero.equipment[data.source]=previous
			else:hero.pack.append(previous)
		if dest=="Main hand" and g.Relics.base(item) in g.TWO_HANDED and hero.equipment["Off hand"]!="":
			hero.pack.append(hero.equipment["Off hand"])
			hero.equipment["Off hand"]=""
		hero.equipment[dest]=item
	hero.pack_order=pack_order.duplicate()
	var message=("%s gives %s to %s."%[hero.name,item,to.name]) if giving else hero.name+" • "+item+" → "+("backpack" if to_pack else dest)
	if combat:
		g.update_equipment_stats(index)
		if giving:
			hero.other_spent=true
			g.equipment_session_changed=false
		else:g.equipment_session_changed=true
		g.combat_note(message,"status")
	else:
		g.recalc_record_ac(hero)
		if giving and field:g.note(message)
		g.checkpoint()
	refresh()

func refresh():
	if combat:
		g.refresh_combat()
		g.arena.active=false
		g.sheet_summary.text=g.record_summary(index)
		g.sheet_summary.tooltip_text=g.record_tooltip(index)
		g.fill_equipment(g.equipment_view,index)
	else:
		var offset=get_parent().get_parent().scroll_vertical
		dialog.hide()
		dialog.queue_free()
		g.manage_adventure_inventory(hero.id,field,true,offset)

func make_grid(host,title,columns,weight):
	var box=VBoxContainer.new()
	box.size_flags_horizontal=SIZE_EXPAND_FILL
	box.size_flags_stretch_ratio=weight
	host.add_child(box)
	g.label(box,title,15,GOLD)
	var grid=GridContainer.new()
	grid.columns=columns
	grid.add_theme_constant_override("v_separation",4)
	grid.add_theme_constant_override("h_separation",5)
	box.add_child(grid)
	return grid

func tile(parent,dest,src,item,count=1):
	var b=Tile.new()
	var gear=src!="BACKPACK"
	var caption=dest.to_upper() if gear else ""
	parent.add_child(b)
	b.name="Item_"+dest.replace("/","_").replace(" ","_")
	b.destination=dest
	b.custom_minimum_size=Vector2(68,48)
	b.size_flags_horizontal=SIZE_EXPAND_FILL
	b.size_flags_vertical=SIZE_EXPAND_FILL
	b.clip_text=true
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.add_theme_font_size_override("font_size",13)
	var display=item if item else "—"
	if count>1:display+="  ×"+str(count)
	if not gear and item.length()>16 and " " in item:
		var cut=item.find(" ",maxi(0,int(item.length()/2)-5))
		if cut>0:display=display.left(cut)+"\n"+display.substr(cut+1)
	b.text=(caption+"\n" if gear else "")+display
	b.add_theme_color_override("font_color",Color("#84928e") if not item else MINT if gear else GOLD if item in g.Potions.TYPES else Color("#efe7d0"))
	b.tooltip_text=tip(item,not gear) if item else ("Equip here • "+dest if gear else "Backpack • drop an item here")
	b.can_drag=editable
	b.allowed=eligible
	b.dropped=drop
	if item:b.payload={"panel":get_instance_id(),"source":src,"item":item,"idx":index}
	b.pressed.connect(choose.bind(b))
	b.mouse_entered.connect(hover.bind(b))
	b.focus_entered.connect(hover.bind(b))
	cells.append(b)
	b.set_meta("base_tint",EMPTY if not item else EQUIPPED if gear else PACK)
	g.color_action(b,b.get_meta("base_tint"))

func preview(item,backpack):
	var key=("pack/" if backpack else "gear/")+item
	if not previews.has(key):previews[key]=g.Inspect.view(g,hero,item,backpack,combat)
	return previews[key]

func tip(item,backpack=true):
	if not item:return ""
	return g.Inspect.tip(preview(item,backpack))

func inspect_item(data,empty=""):
	var card=preview(data.item,data.source=="BACKPACK") if data else {}
	equipped_box.visible=bool(card and card.current)
	comparison.text=""
	if not card:
		selected_name.text="ITEM DETAILS"
		detail.text=empty if empty else "Hover for details. Select a weapon, shield or armor in your backpack to compare it."
		return
	selected_name.text=("BACKPACK   /   " if data.source=="BACKPACK" else "EQUIPPED   /   ")+g.Inspect.heading(card.chosen)
	detail.text=card.chosen.text+("\n"+card.chosen.traits if card.chosen.traits else "")
	if card.current:
		equipped_name.text="EQUIPPED   /   "+g.Inspect.heading(card.current)
		now.text=card.current.text+("\n"+card.current.traits if card.current.traits else "")
		comparison.text=card.change
		comparison.add_theme_color_override("font_color",Color("#ffae8e") if card.warning else Color("#ffe7bc"))

func hover(b):
	if not selected and is_instance_valid(detail):inspect_item(b.payload,b.tooltip_text)

func choose(b):
	if not live():return
	if selected and eligible(selected,b.destination) and (not b.destination.begins_with("pack/") or not b.payload):
		drop(selected,b.destination)
		return
	selected={} if selected==b.payload else b.payload
	for cell in cells:
		var tint=cell.get_meta("base_tint")
		if selected and cell.payload==selected:tint=Color("#795330")
		elif selected and not cell.destination.begins_with("pack/") and eligible(selected,cell.destination):tint=Color("#24644f")
		g.color_action(cell,tint)
	warn()
	inspect_item(selected)
	var scroll=get_parent().get_parent()
	if selected and scroll is ScrollContainer:scroll.scroll_vertical=0
	tools()

func action_button(title,fn,why=""):
	var b=g.Bag.action(g,actions,title,fn,why)
	b.disabled=why!=""
	return b

func down_potion(item):
	if combat:g.Potions.drink(g,index,item)
	else:g.inventory_record_action(dialog,hero.id,item,"","drink",true)

func offer():
	for child in actions.get_children():
		actions.remove_child(child)
		child.queue_free()
	for m in group:
		var dest="party/"+str(int(m.id))
		if reachable(selected,dest):
			var b=action_button(m.name.left(18),drop.bind(selected,dest))
			var msg=g.Carry.reason(g,m,selected.item)
			b.tooltip_text=msg if msg else g.Carry.line(g,m)
			if msg:b.add_theme_color_override("font_color",Color("#ffac8f"))
	action_button("Cancel",tools)

func tools():
	for node in actions.get_children():
		actions.remove_child(node)
		node.queue_free()
	var can=editable()
	if selected and can:
		var target=g.Bag.slot(g,hero,selected.item)
		if selected.source!="BACKPACK":action_button("Stow",drop.bind(selected,"pack/0"))
		elif target!="":action_button("Equip",drop.bind(selected,target),"" if eligible(selected,target) else "Free the off hand first.")
		if group.any(func(m):return reachable(selected,"party/"+str(int(m.id)))):action_button("Give",offer)
		if not combat and selected.source=="BACKPACK":
			action_button("Drop" if field else "Discard",g.inventory_record_action.bind(dialog,hero.id,selected.item,"","drop",field))
	if (combat or field) and not g.Wild.active(hero) and not hero.get("dead",false):
		var stock=g.Potions.TYPES.filter(func(n):return n in hero.pack and (not selected or selected.item==n))
		for n in stock:
			var reason=g.Potions.blocked(g,index,n) if combat else g.Potions.unnecessary(hero,n)
			var b=action_button("Drink" if selected or stock.size()==1 else "Drink "+n.trim_prefix("Potion of "),down_potion.bind(n),reason)
			if reason=="":b.tooltip_text=tip(n)
	if not actions.get_child_count():
		g.label(actions,"Choose an item to equip, stow or give." if can else "Equipment locked. Inspect items by selecting them.",14,Color("#b3c6c5"))

func draw_slots():
	previews.clear()
	var items=hero.pack.duplicate()
	pack_order=hero.get("pack_order",[]).duplicate()
	for i in pack_order.size():
		if pack_order[i] not in items:pack_order[i]=""
	for item in items:
		if item in pack_order:continue
		var pos=pack_order.find("")
		if pos<0:pack_order.append(item)
		else:pack_order[pos]=item
	while pack_order.size()<18 or pack_order.size()%3!=0 or not "" in pack_order:pack_order.append("")
	var hint="Drag to a slot or portrait to move gear. Click a hero to switch." if editable() else "Select any item to inspect it."
	if combat:hint+="   •   Drinking uses a bonus action."
	hint_text=hint
	hint_bar=g.label(self,hint,14,Color("#b4cfce"))
	hint_bar.name="InventoryFeedback"
	var panes=HBoxContainer.new()
	panes.add_theme_constant_override("separation",15)
	add_child(panes)
	var gear=make_grid(panes,"EQUIPPED   /   AC %d"%hero.ac,2,1.05)
	var pack=make_grid(panes,"BACKPACK   /   "+g.Carry.line(g,hero),3,1.25)
	var slots=ORDER.duplicate()
	for key in hero.equipment:
		if key not in slots:slots.append(key)
	for key in slots:
		if hero.equipment.has(key):tile(gear,key,key,hero.equipment[key])
	for i in pack_order.size():
		var item=pack_order[i]
		tile(pack,"pack/"+str(i),"BACKPACK",item,hero.pack.count(item))
	var footer=g.book_frame(self,Color("#242f33"))
	footer.add_theme_constant_override("separation",3)
	var pair=HBoxContainer.new()
	pair.add_theme_constant_override("separation",14)
	pair.custom_minimum_size.y=70
	footer.add_child(pair)
	var left=VBoxContainer.new()
	left.size_flags_horizontal=SIZE_EXPAND_FILL
	pair.add_child(left)
	selected_name=g.label(left,"ITEM DETAILS",15,GOLD)
	detail=g.label(left,"",15,Color("#ede9da"))
	detail.name="InspectedItem"
	equipped_box=VBoxContainer.new()
	equipped_box.size_flags_horizontal=SIZE_EXPAND_FILL
	pair.add_child(equipped_box)
	equipped_name=g.label(equipped_box,"",15,MINT)
	now=g.label(equipped_box,"",15,Color("#d0e7dc"))
	now.name="EquippedItem"
	comparison=g.label(footer,"",14,GOLD)
	comparison.name="EquipChanges"
	comparison.custom_minimum_size.y=21
	inspect_item({})
	actions=HBoxContainer.new()
	actions.custom_minimum_size.y=30
	footer.add_child(actions)
	move_child(footer.get_parent(),panes.get_index())
	tools()


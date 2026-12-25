extends RefCounted
# Guaranteed saving goals: fixed, finite stock; no very rare/legendary rewards.
const PRICES={"Wayfarers Blink Band":1200,"Gloves of the Steady Heart":1500,"Oathkeepers Longsword":1800,"Cloak of Patient Shadows":1600,"Watchkeepers Chain":2400,"Marshwalkers Leathers":2000,"Captains Rally Ring":1400,"Cold Vigil Shortsword":2200}
const ORDINARY={"Light Crossbow":25,"Heavy Crossbow":50,"Hand Crossbow":75,"Javelin":0.5,"Quarterstaff":0.2,"Club":0.1,"Greatclub":0.2,"Spear":1,"Handaxe":5,"Light Hammer":2,"Mace":5,"Sickle":1,"Dart":0.05,"Sling":0.1,"Battleaxe":10,"Greataxe":30,"Greatsword":50,"Warhammer":15,"Maul":10,"Rapier":25,"Scimitar":25,"Halberd":20,"Glaive":20,"Pike":5,"Lance":10,"Trident":5,"Flail":10,"Morningstar":15,"War Pick":5,"Whip":2,"Chain Shirt":50,"20 arrows":1,"20 bolts":1,"Rope":1,"Crowbar":2,"Lantern":5,"Oil":0.1,"Healer’s kit":5,"Chalk":0.01,"Tinderbox":0.5,"Travel boots":2}
const STOCK={"village":["Wayfarers Blink Band","Gloves of the Steady Heart"],"vallaki":["Oathkeepers Longsword","Cloak of Patient Shadows","Watchkeepers Chain"],"krezk":["Marshwalkers Leathers","Captains Rally Ring","Cold Vigil Shortsword"]}
static func specials(g):
	if g.home_shop:return []
	if g.campaign.get("module","")=="stormking":return preload("res://campaigns/stormking/social.gd").stock(g).get("stock",{}).keys()
	if g.campaign.get("module","")!="strahd":return []
	return STOCK.get(g.campaign.get("location",""),[])
static func price(g,item):
	if g.campaign.get("module","")=="stormking":return preload("res://campaigns/stormking/social.gd").stock(g).get("stock",{}).get(item,0)
	return PRICES.get(item,0)
static func sold_key(g,item):return "rare_stock/"+str(g.campaign.get("location",""))+"/"+item
static func sold(g,item):return g.campaign.get("shop",{}).get(sold_key(g,item),false)
static func mark_sold(g,item):
	if item not in specials(g):return
	if not g.campaign.has("shop"):g.campaign.shop={}
	g.campaign.shop[sold_key(g,item)]=true
static func stock(g,regular):
	var result={}
	for item in specials(g):
		if not sold(g,item):result[item]=price(g,item)
	result.merge(regular)
	return result
static func pitch(g,parent,items):
	if items.is_empty():return
	if g.campaign.get("module","")=="stormking":
		var n=preload("res://campaigns/stormking/social.gd").stock(g)
		g.label(parent,n.get("title","")+" • "+n.get("name",""),20,Color("#e7c783"))
		g.label(parent,n.get("intro",""),16)
		g.label(parent,"RARE RESERVE • One of each • Fixed prices",14)
		return
	g.label(parent,"The shopkeeper lowers their voice. “I keep a few rare pieces in the back for travelers like you. They aren't cheap, but I'll keep them here until you can afford them.”",17,Color("#e7c783"))
	g.label(parent,"SPECIAL RESERVE • One of each • Fixed stock • Recharges after a long rest where stated",14)
static func sellable(g,item):
	return (item in g.SALE_VALUES or item in g.Delve.Loot.values or item in g.Relics.data or item in ORDINARY) and g.sell_price(item)>0
static func sales(g,parent,members,callback):
	g.label(parent,"SELL • PARTY BACKPACKS",22,Color("#e7c783"))
	g.label(parent,"All unequipped items • Prices are per item • Click to sell one",14)
	var total=0
	for h in members:
		var counts={}
		for item in h.get("pack",[]):counts[item]=int(counts.get(item,0))+1
		if counts.is_empty():continue
		g.label(parent,h.name+" • "+g.Carry.line(g,h),16,Color("#9fd5c8"))
		for item in counts:
			total+=1
			var can_sell=sellable(g,item)
			var b=g.button(parent,"%s ×%d\n%s\n%s"%[item,counts[item],h.name,"%.2f GP • SELL"%g.sell_price(item) if can_sell else "Not for sale"],callback.bind(int(h.id),str(item)))
			b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			b.disabled=not can_sell
			b.tooltip_text=g.Inspect.tip(g.Inspect.view(g,h,item,true,false))
	if total==0:g.label(parent,"The party has no unequipped items.",16)
static func battle_gold(g,room):
	if g.Delve.active(g) or g.units.is_empty():return 0
	if g.units[0].get("coins_paid",false):return 0
	if g.flag(room+"_clear") and not room.begins_with("roam_") and not g.encounter_rules().get("repeat_loot",false):return 0
	var xp=0
	var count=0
	for u in g.units:
		if not u.hero and u.hp<=0 and not u.get("escaped",false) and not u.get("exiled",false) and not u.get("pending_arrival",false) and not u.get("surrendered",false):
			xp+=g.Progress.foe(u);count+=1
	if count==0:return 0
	var coins=clampi(12+roundi(xp*.1),20,600)
	g.units[0].coins_paid=true
	g.party_gold+=coins
	return coins

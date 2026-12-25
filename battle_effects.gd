extends RefCounted
const GOOD="#80e5ca"
const BAD="#ffa696"
const SPECIAL="#f6cf7d"
const MAGIC="#b3c9ff"
# A single description drives the token, hover, inspector and character sheet.
const CONDITIONS={
	"chill_until":["C","Chill Touch","Cannot regain hit points until the caster’s next turn ends.",BAD],
	"bane":["B","Bane","Subtract 1d4 from attacks and saves.",BAD],
	"outlined":["F","Faerie Fire","Attackers have advantage. Cannot hide.",BAD],
	"guiding_until":["G","Guiding Bolt","Advantage on the next attack against you.",BAD],
	"adhered":["A","Adhered","Speed 0. The mimic attacks you with advantage. Break Free uses an action and a DC 13 check with disadvantage.",BAD],
	"poisoned":["P","Poisoned","Disadvantage on attacks. Curative magic can remove the poison.",BAD],
	"entangled_rope":["X","Entangling Rope","Restrained. Attacks have Disadvantage, and attackers have Advantage. Break Rope uses an action and a DC 16 Strength check.",BAD],
	"burning_web":["W","Burning Web","Restrained. Takes 1d6 fire damage at the start of its turn until freed.",BAD],
	"restrained":["X","Restrained","Cannot move. Attacks have Disadvantage and attacks against it have Advantage.",BAD],
	"bound":["B","Bound","Loses its next turn, then breaks free.",BAD],
	"prone":["P","Prone","Disadvantage on attacks. Attacks within 5 ft gain Advantage, farther attacks have Disadvantage. Standing costs half speed.",BAD],
	"sap":["S","Sapped","Disadvantage on the next attack roll.",BAD],
	"slow":["−","Slowed","Speed reduced by 10 ft on the next turn.",BAD],
	"slow_active":["−","Slowed","Speed reduced by 10 ft this turn.",BAD],
	"hidden":["H","Hidden","Invisible while hidden. Move freely. Unseen attacks have Advantage. Attack rolls, loud noise, verbal spells or a successful Search end Hide. Special senses can see through it.",GOOD],
	"rage":["R","Rage","Resistance to bludgeoning, piercing and slashing. Bonus melee damage.",SPECIAL],
	"reckless":["!","Reckless Attack","Advantage on qualifying attacks. Attacks against this combatant gain Advantage until its next turn.",BAD],
	"reckless_pending":["!","Reckless Attack ready","The first qualifying attack will commit to Reckless Attack.",SPECIAL],
	"dodging":["D","Dodging","Visible opponents have Disadvantage on attacks until this combatant’s next turn.",GOOD],
	"disengaged":["E","Disengaged","Movement this turn does not trigger opportunity attacks.",GOOD],
	"flying":["F","Flying","Uses flying speed. Melee is unavailable while airborne.",MAGIC],
	"divine_favor":["✧","Divine Favor","Weapon hits deal an extra 1d4 radiant damage.",MAGIC],
	"shielded":["+","Shield","+5 AC and immunity to Magic Missile until the start of your next turn.",GOOD],
	"lethargy":["L","Lethargy","No movement, actions, bonus actions or reactions through the end of the next turn.",BAD],
	"haste":["H","Haste","Double speed, +2 AC and Dexterity save Advantage. Extra action allows one attack, Dash, Disengage, Hide or Utilize.",GOOD],
	"longstrider":["L","Swift","+10 ft to speed.",GOOD],
	"mage_armor":["A","Mage Armor","Base AC becomes 13 + Dexterity modifier while unarmored.",MAGIC],
	"beast":["W","Wild Shape","Uses Beast attacks, physical scores and movement. Gear is merged.",GOOD],
	"sacred":["✦","Sacred Weapon","Adds 1d8 radiant to weapon damage.",SPECIAL],
	"innate":["I","Innate Sorcery","+1 spell modifier and Advantage on sorcerer spell attacks.",MAGIC]
}
const VALUES={
	"buffer":["T","Temporary HP","Absorbs %d damage before HP is lost.",GOOD],
	"guard":["G","Guard","+%d AC.",GOOD],
	"inspired":["I","Inspiration","+%d on the next attack roll.",GOOD],
	"blessed":["B","Blessed","+%dd4 on attacks and saving throws.",GOOD],
	"weakened":["−","Weakened","−%d on attacks and saving throws.",BAD],
	"companion":["C","Companion","Adds 1d6 + %d to weapon damage.",MAGIC]
}
# The combat rules store one pending speed penalty and one pending attack
# penalty. Remember their sources alongside those flags until they are spent.
const CONTACT_NAMES={
	"Numbing Claws":"Numbed", "Grasping Mass":"Grasped",
	"Draining Touch":"Drained", "Chilling Touch":"Chilled", "Raking Claws":"Raked"
}

static func costs_reaction(source):
	return source in ["Numbing Claws","Grasping Mass"]

static func penalty_name(key,source):
	return CONTACT_NAMES.get(source,"Sapped" if key=="sap" else "Slowed")

static func penalty_text(key,source):
	if key=="sap":return "Disadvantage on the next attack roll."
	if key=="slow_active":return "Speed reduced by 10 ft this turn."
	if costs_reaction(source):return "No reaction until their next turn starts. Speed reduced by 10 ft that turn."
	return "Speed reduced by 10 ft next turn."

static func penalty_result(u,key,source,saved):
	if saved:
		var avoided="Avoided disadvantage on the next attack roll." if key=="sap" else "Avoided the 10 ft speed penalty."
		if costs_reaction(source):avoided="Avoided losing a reaction and 10 ft of speed."
		if u.get(key,false):avoided+=" The earlier penalty remains."
		return {"tag":"SAVED","detail":avoided}
	var detail=penalty_text(key,source)
	if u.get(key,false):detail+=" Does not stack."
	return {"tag":penalty_name(key,source).to_upper(),"detail":detail}

static func damage_result(saved,evasion=false):
	if evasion:
		if saved:return {"tag":"EVADED","detail":"Evasion prevents all damage."}
		return {"tag":"HALF","detail":"Evasion still halves the damage.","good":true}
	if saved:return {"tag":"HALF","detail":"Half damage before defenses."}
	return {"tag":"FAILED","detail":"Full damage before defenses.","burst":false}

static func apply_penalty(u,key,source):
	u[key]=true
	# A later speed-only effect must not hide an existing loss of reaction.
	if key=="slow" and costs_reaction(u.get("slow_source","")) and not costs_reaction(source):return
	u[key+"_source"]=source

static func clear_penalty(u,key):
	u[key]=false
	u.erase(key+"_source")

static func start_speed_turn(u):
	u.slow_active=u.slow
	if u.slow and u.has("slow_source"):u.slow_active_source=u.slow_source
	else:u.erase("slow_active_source")
	clear_penalty(u,"slow")

static func attack_penalty(u):
	var source=u.get("sap_source","")
	if source=="":return "Sapped"
	return penalty_name("sap",source)+" ("+source+")"

static func expire_vex(u):
	var marks=u.get("vex",{})
	for target in marks.keys():
		var remaining=int(marks[target])-1
		if remaining<=0:marks.erase(target)
		else:marks[target]=remaining

static func list(g,i):
	var rows=[]
	var u=g.units[i]
	rows.append_array(g.ExtendedSpecies.status_rows(u))
	if u.hp<=0:
		if u.hero and not u.get("dead",false):
			rows.append(["+","Stable","Unconscious and stable until healed or injured.",GOOD] if u.get("stable",false) else ["!","Downed","Death saves • %d successes, %d failures."%[u.get("death_success",0),u.get("death_failure",0)],BAD])
		return rows
	for tag in u.get("chaos_clock",{}):
		if not u.get(tag,false):continue
		var summary=g.Surge.status(u,tag)
		var left=u.chaos_clock[tag]
		rows.append(["✦",summary[0],summary[1]+"   •   "+str(left)+(" turn" if left==1 else " turns"),SPECIAL])
	if u.get("surge_return",0)>0:rows.append(["✦","Second life","Wild Magic • Return to full HP once on death. %d turns left."%u.surge_return,SPECIAL])
	if u.get("chaos_blind",false):rows.append(["✦","Blinded","Wild Magic • Blinded through the end of your turn.",BAD])
	g.ControlMagic.rows(g,i,rows)
	g.Charms.rows(g,i,rows)
	if u.get("ward",0)>0:rows.append(["W","Arcane Ward","Absorbs "+str(u.ward)+" more damage.",GOOD])
	var vex=[]
	var aura=0
	for j in g.units.size():
		var other=g.units[j]
		if other.hp<=0:continue
		if other.get("vex",{}).has(i):
			var left=int(other.vex[i])
			var when="this turn" if left==1 and j==g.order[g.turn] else "their next turn"
			vex.append("%s has Advantage on their next attack against %s before the end of %s."%[other.name,u.name,when])
		if u.hero and g.Kit.index(other)==9 and other.level>=6 and g.distance_ft(other.pos,u.pos)<=10:
			aura=maxi(aura,g.mod(other.stats[5]))
	if u.has("wisp_by"):rows.append(["✧","Starry Wisp","Glowing until the caster’s next turn. Cannot Hide.",BAD])
	if u.has("moon_lock"):rows.append(["M","Revealed","Leave the Moonbeam before transforming.",BAD])
	if u.has("swallowing"):rows.append(["S","Swallowed prey","Your captive has total cover and takes acid damage. Release it through your Druid menu.",GOOD])
	if u.has("potion_veil"):rows.append(["I","Invisible • Potion","Ends on an attack, damage dealt or casting a spell. %d min left."%ceili(u.potion_veil/60.0),GOOD])
	if u.has("potion_vital"):rows.append(["V","Vitality","Hit Dice give maximum healing rolls. %d min left."%ceili(u.potion_vital/60.0),GOOD])
	if u.has("str_drain"):rows.append(["S","Strength drained","−%d Strength. Now %d. Zero kills. Long rest or Greater Restoration."%[u.str_drain,u.stats[0]],BAD])
	if u.has("max_drain"):rows.append(["H","Maximum HP drained","−%d maximum HP. Healing capped at %d. Long rest or Greater Restoration."%[u.max_drain,u.max_hp],BAD])
	if u.has("claw_lock"):rows.append(["P","Paralyzed • "+u.claw_source,"No movement, actions or reactions. Fail STR and DEX saves. Attacks have Advantage. Hits within 5 ft are critical. Ends after your next turn.",BAD])
	if u.has("fire_aversion"):rows.append(["F","Aversion to Fire","Disadvantage on attacks and ability checks through the end of the next turn.",BAD])
	if u.has("stench"):rows.append(["P","Poisoned • Stench","Disadvantage on attacks and ability checks until your next turn starts.",BAD])
	if u.has("venoms"):rows.append(["P","Poisoned • Bite","Disadvantage on attacks and checks until the centipede’s next turn.",BAD])
	if u.has("engulfed"):rows.append(["E","Engulfed","Blinded and restrained. 3d6 lightning damage at turn start. Escape DC 14.",BAD])
	if u.has("wild_web"):rows.append(["W","Webbed","Restrained. Cut the web (AC 10, %d HP)."%u.wild_web,BAD])
	if u.has("gripped_by"):rows.append(["G","Grappled","Speed 0. Escape DC "+str(u.grip_dc),BAD])
	if u.has("help_by"):rows.append(["H","Distracted","The next ally has Advantage against this creature.",BAD])
	if u.has("flash_by"):rows.append(["B","Blinded","Disadvantage on attacks. Attacks against this target have Advantage.",BAD])
	if u.get("moon_adv",false):rows.append(["M","Moonlight Step","Advantage on the next attack this turn.",GOOD])
	if vex:rows.append(["V","Vex"," ".join(vex),SPECIAL])
	var fear=u.get("fear",-1)
	if fear>=0 and fear<g.units.size() and g.units[fear].hp>0:
		rows.append(["!","Frightened","Disadvantage on attacks while %s is in sight."%g.units[fear].name,BAD])
	var owner=u.get("marked_by",g.concentration_owner if i==g.mark_target else -1)
	if owner>=0 and owner<g.units.size():rows.append(["M","Hunter’s Mark","%s deals an extra 1d6 on a weapon hit."%g.units[owner].name,BAD])
	var focus=g.Focus.name_of(g,i)
	if focus!="":rows.append(["C","Concentration","Maintaining %s • %d rounds remaining. Damage can break concentration."%[focus,g.Focus.left(g,i)],MAGIC])
	if u.get("war_shield",0)>g.round_no:rows.append(["W","War God’s Blessing","Shield of Faith • +2 AC without concentration. %d rounds left."%(u.war_shield-g.round_no),GOOD])
	if u.get("flourish_ac",0)>0:rows.append(["F","Defensive Flourish","+%d AC until your next turn."%u.flourish_ac,GOOD])
	if u.has("nature_wrath"):rows.append(["N","Nature’s Wrath","Restrained • repeat STR save DC %d at turn end."%u.nature_wrath.dc,BAD])
	if u.has("zealous_by"):rows.append(["Z","Zealous Presence","Advantage on attacks and saves until the Barbarian’s next turn.",GOOD])
	if u.get("law_dice",0)>0:rows.append(["L","Bastion of Law","%d d8 damage-reduction dice remain."%u.law_dice,GOOD])
	for key in CONDITIONS:
		if not u.get(key,false):continue
		if key=="restrained" and (u.get("burning_web",false) or u.get("entangled_rope",false)):continue
		var row=CONDITIONS[key]
		if key in ["sap","slow","slow_active"] and u.has(key+"_source"):
			var source=u[key+"_source"]
			var title=penalty_name(key,source)
			row=[title.left(1),title,source+" • "+penalty_text(key,source),BAD]
		if key in ["mage_armor","longstrider","divine_favor"]:
			var spell=key.capitalize()
			if g.Durations.left(u,spell)>0:row=[row[0],spell,row[2]+" "+g.Durations.time(u,spell)+" left.",row[3]]
		if key=="beast" and g.Wild.active(u):row=["W",u.wild_form,g.Wild.clock(u)+" left. "+g.Grove.info(g,u,u.wild_form),GOOD]
		if key=="haste" and u.has("haste_owner"):row=["H","Haste",row[2]+" %d rounds left. When it ends, you cannot act or move through your next turn."%g.Focus.left(g,u.haste_owner),GOOD]
		if key=="poisoned" and u.get("poison_turns",0)>0:row=["P","Poisoned",row[2]+" Repeat the DC 16 Constitution save at turn end. %d turns left."%u.poison_turns,BAD]
		if key=="hidden":row=["H","Hidden","Search DC %d. "%u.get("stealth_roll",0)+row[2],GOOD]
		rows.append(row)
	for key in VALUES:
		if u.get(key,0)>0:
			var row=VALUES[key]
			rows.append([row[0],row[1],row[2]%u[key],row[3]])
	if aura:rows.append(["A","Aura of Protection","+%d to saving throws near a conscious paladin."%aura,GOOD])
	if g.fog.has(u.pos):rows.append(["~","Fog","Obscured. Unseen attacker and target modifiers can cancel.",MAGIC])
	if u.get("maneuver","")!="":rows.append(["*","Maneuver ready",str(u.maneuver)+" is armed for the next attack.",SPECIAL])
	return rows

static func text(rows):
	var lines=[]
	for row in rows:lines.append("[%s] %s  •  %s"%[row[0],row[1],row[2]])
	return "\n".join(lines)

static func badges(v,rows,center,width,font):
	if rows.is_empty():return
	var diameter=clampf(floor(width*.31),10,19)
	var cols=clampi(floori(width/diameter),1,5)
	var show=mini(cols,rows.size())
	for n in show:
		var point=center+Vector2((n-(show-1)*.5)*diameter,-width*.49+diameter*.43)
		var more=rows.size()>cols and n==cols-1 and cols>1
		var key="+" if more else rows[n][0]
		var col=Color("#f1ecda") if more else Color(rows[n][3])
		v.draw_circle(point,diameter*.52,Color("#0c1421"))
		v.draw_circle(point,diameter*.445,col)
		v.draw_string(font,point+Vector2(-diameter*.5,diameter*.25),key,HORIZONTAL_ALIGNMENT_CENTER,int(diameter),maxi(8,int(diameter*.78)),Color("#0e1b25"))

static func resisted(v,target):
	burst(v,target,"RESISTANT",true,true)

# Non-blocking feedback tracks the token while the camera moves. Keep the
# result above the damage number and within the edges of the battlefield.
static func burst(v,target,word,good,defense=false):
	if not is_instance_valid(v) or not v.is_inside_tree() or not target.has("pos"):return
	var tag=Label.new()
	tag.name="ResistanceBurst" if defense else "SaveBurst"
	tag.mouse_filter=Control.MOUSE_FILTER_IGNORE
	tag.text=word
	tag.z_index=24
	tag.add_theme_font_size_override("font_size",13 if defense else 16)
	tag.add_theme_color_override("font_color",Color("#c4ffff" if defense else ("#bdffdc" if good else "#ffe0c1")))
	var skin=StyleBoxFlat.new()
	skin.bg_color=Color("#f0153041" if defense else ("#11382df5" if good else "#491e24f5"))
	skin.border_color=Color("#74d8ee" if defense else ("#7de2bc" if good else "#ff9a70"))
	skin.set_border_width_all(1)
	skin.set_corner_radius_all(4)
	skin.content_margin_left=7
	skin.content_margin_right=7
	skin.content_margin_top=3
	skin.content_margin_bottom=3
	tag.add_theme_stylebox_override("normal",skin)
	v.add_child(tag,true)
	tag.size=tag.get_minimum_size()
	var move=func(q):
		var tile=v.CELL*v.zoom
		var size=target.get("footprint",1)
		var at=v.origin()+(Vector2(target.pos)+Vector2(size*.5,0))*tile
		var destination=at-Vector2(tag.size.x*.5,tag.size.y+(17 if defense else 43)+q*27)
		if not defense:
			var top=4.0
			if at.x-tag.size.x*.5<460 and v.notices.visible_rows:
				top=v.notices.visible_rows.back().rect.end.y+4
			if at.y-tag.size.y-70<top:
				destination.y=maxf(top,at.y+tile*size+8+q*16)
			# A second roll (e.g. concentration) can start while this label fades.
			tag.visible=not (v.fx.get("phase","") in ["attack","check"] and v.fx.get("pos")==target.pos)
		tag.position=destination.clamp(Vector2(3,4),(v.size-tag.size-Vector2(3,4)).max(Vector2(3,4)))
		tag.modulate.a=1-smoothstep(.69,1.0,q)
	move.call(0.0)
	var tween=tag.create_tween()
	tween.tween_method(move,0.0,1.0,1.12 if defense else 1.45)
	tween.tween_callback(tag.queue_free)

static func end_poison_turn(g,idx):
	var u=g.units[idx]
	if not u.get("poisoned",false) or u.get("poison_turns",0)<=0:return
	u.poison_turns-=1
	var trace={"condition":"poisoned"}
	var die=g.Focus.save_die(g,idx,2,false,trace)
	var bonus=g.saving_bonus(idx,2)
	u.poisoned=die+bonus<16 and u.poison_turns>0
	var saved=die+bonus>=16
	var text="Poison ended. No further attack penalty from poison."
	if u.poisoned:text="Still poisoned. Disadvantage on attacks. Save again at turn end (%d turns left)."%u.poison_turns
	elif not saved:text="Poison expired after 10 turns. No further attack penalty from poison."
	var dice_text=str(die) if not trace.has("second") else "[%d, %d] → %d"%[trace.first,trace.second,die]
	g.combat_note("%s • Poison • CON save • d20 %s %+d = %d vs DC 16 • %s • %s"%[u.name,dice_text,bonus,die+bonus,"SAVED" if saved else "FAILED",text],"roll")
	burst(g.arena,u,"POISONED" if u.poisoned else "CLEARED",not u.poisoned)

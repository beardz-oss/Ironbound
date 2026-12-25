extends Resource
# Ordered states. Empty entry_conditions means an internal-only state.
@export var npc_id: String
@export var display_name: String
@export var portrait: String
@export var times_talked_to: int = 0
@export var states: Array[Dictionary] = []
@export var combat_encounter: String
@export var charm_immune: bool = false
@export var humanoid: bool = true
@export var wisdom_save: int = 0
@export var resent_charm: bool = true

func state(id):
	for row in states:
		if row.state_id==id:return row
	return {}

func validate():
	var errors=[]
	if npc_id=="":errors.append("Missing NPC id")
	var action_ops=["campaign_effect","recruit","set_flag","increment_talk_count","adjust_reputation","give_item","take_item","start_combat","open_merchant","event","choice","queue_choice","hatch","lodging","charm","scene_spell"]

	var ids=[]
	for row in states:
		if row.get("state_id","") in ids:errors.append("Duplicate state "+row.state_id)
		ids.append(row.get("state_id",""))
	for row in states:
		var replies=[]
		for reply in row.get("responses",[]):
			if reply.get("response_id","") in replies:errors.append("Duplicate response")
			replies.append(reply.get("response_id",""))
			for a in reply.get("actions",[]):
				if a.get("op","") not in action_ops:errors.append("Unknown action "+str(a.get("op","")))
			if reply.get("next_state","EXIT")!="EXIT" and reply.next_state not in ids:errors.append("Missing destination "+reply.next_state)
	return errors

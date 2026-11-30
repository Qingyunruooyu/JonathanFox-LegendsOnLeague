extends "res://singletons/run_data.gd"


func dr_weapon_matches(weapon, filter: int, set_hash: int) -> bool:
	if filter == 0:
		return weapon.type == 0
	elif filter == 1:
		return weapon.type == 1
	for weapon_set in weapon.sets:
		if weapon_set.my_id_hash == set_hash:
			return true
	return false


######## 扩展 ######


func resume_from_state(state: Dictionary) -> void:
	.resume_from_state(state)
	for i in players_data.size():
		update_item_related_effects(i)


func unapply_item_effects(item_data, player_index: int) -> void:
	.unapply_item_effects(item_data, player_index)

	for effect in item_data.effects:
		if effect.get_id().begins_with("dr_"):
			effect.cleanup(player_index)


func update_additional_weapon_bonuses(player_index: int) -> void:
	.update_additional_weapon_bonuses(player_index)
	
	var effects = get_player_effects(player_index)
	var player_data = players_data[player_index]
	
	for weapon in get_player_weapons(player_index):
		for entry in effects[Utils.dr_weapon_number_bonus_hash]:
			if dr_weapon_matches(weapon, entry[0], entry[1]):
				effects[entry[2]] += entry[entry.size() - 1]
				player_data.additional_weapon_effects.push_back([entry[2], entry[entry.size() - 1]])

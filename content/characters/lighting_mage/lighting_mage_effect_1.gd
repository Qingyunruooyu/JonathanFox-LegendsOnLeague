extends "res://effects/items/projectile_effect.gd"


export (float) var chance = 0.335


static func get_id() -> String:
	return "dr_lighting_mage_effect"


func apply(player_index: int) -> void:
	RunData.get_player_effect(key_hash, player_index).push_back([value, weapon_stats, auto_target_enemy, cooldown, chance])


func unapply(player_index: int) -> void:
	var effects = RunData.get_player_effect(key_hash, player_index)
	for i in effects.size():
		var entry = effects[i]
		if entry.size() == 5 and entry[0] == value and entry[2] == auto_target_enemy and entry[3] == cooldown and entry[4] == chance:
			effects.remove(i)
			return


func apply_connection(_player) -> void:
	pass


func _on_desert_rose_wave_start(_player) -> void:
	pass


func connect_weapon(_weapon) -> void:
	pass


func cleanup(_player_index: int) -> void:
	pass


func get_args(player_index: int) -> Array:
	var chance_text = "%.1f" % (chance * 100.0)

	var current_stats = WeaponService.init_ranged_stats(weapon_stats, player_index)
	var damage_text = current_stats.get_damage_text(weapon_stats, player_index, [])

	return [chance_text, damage_text, _get_colored_bounce_text(current_stats.bounce)]


func _get_colored_bounce_text(bounce: int) -> String:
	return ("[color=#" + ProgressData.settings.color_positive + "]%s[/color]") % bounce


func serialize() -> Dictionary:
	var serialized = .serialize()

	serialized.dr_chance = chance

	return serialized


func deserialize_and_merge(serialized: Dictionary) -> void:
	.deserialize_and_merge(serialized)

	chance = serialized.dr_chance


func _add_custom_args() -> void:
	var chance_arg = CustomArg.new()
	chance_arg.arg_index = 0
	chance_arg.arg_sign = Sign.FROM_ARG
	custom_args.append(chance_arg)


func _remove_custom_args() -> void:
	custom_args.pop_back()

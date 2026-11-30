extends "res://items/global/effect.gd"


export (float) var chance = 0.335
export (Resource) var lighting_projectiles_stats


static func get_id() -> String:
	return "lol_lighting_mage_effect"


func apply(player_index: int) -> void:
	RunData.get_player_effects(player_index)[Utils.dr_lighting_mage_effect_hash].push_back([chance, lighting_projectiles_stats])


func unapply(player_index: int) -> void:
	RunData.get_player_effects(player_index)[Utils.dr_lighting_mage_effect_hash].erase([chance, lighting_projectiles_stats])


func get_args(player_index: int) -> Array:
	var chance_text = "%.1f" % (chance * 100.0)

	var current_stats = WeaponService.init_ranged_stats(lighting_projectiles_stats, player_index)
	var damage_text = current_stats.get_damage_text(lighting_projectiles_stats, player_index, [])

	return [chance_text, damage_text, _get_colored_bounce_text(current_stats.bounce)]


func _get_colored_bounce_text(bounce: int) -> String:
	return ("[color=#" + ProgressData.settings.color_positive + "]%s[/color]") % bounce


func serialize() -> Dictionary:
	var serialized = .serialize()

	serialized.dr_chance = chance
	if lighting_projectiles_stats != null:
		serialized.dr_stats_path = lighting_projectiles_stats.resource_path

	return serialized


func deserialize_and_merge(serialized: Dictionary) -> void:
	.deserialize_and_merge(serialized)

	chance = serialized.dr_chance
	lighting_projectiles_stats = load(serialized.dr_stats_path)


func _add_custom_args() -> void:
	var chance_arg = CustomArg.new()
	chance_arg.arg_index = 0
	chance_arg.arg_sign = Sign.FROM_ARG
	custom_args.append(chance_arg)


func _remove_custom_args() -> void:
	custom_args.pop_back()

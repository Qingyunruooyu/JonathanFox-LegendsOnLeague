extends "res://singletons/player_run_data.gd"


static func init_effects() -> Dictionary:
	var vanilla_effects = .init_effects()
	var mod_effects = {
		Utils.dr_character_elites_killer_effect_hash: 0,
		Utils.dr_weapon_number_bonus_hash: [],
		Utils.dr_max_range_cap_hash: Utils.LARGE_NUMBER,
		Utils.dr_killed_enemies_hash: {},
		Utils.dr_killed_mutant_enemies_hash: {},
		Utils.dr_pride_reaver_handbook_hash: [],
		Utils.dr_lighting_mage_effect_hash: [],
	}
	
	vanilla_effects.merge(mod_effects)
	return vanilla_effects

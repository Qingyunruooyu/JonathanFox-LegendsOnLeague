extends "res://global/entity_spawner.gd"


signal dr_enemy_group_deleted()

var dr_delete_normal_enemies = false


func on_group_spawn_timing_reached(group_data: WaveGroupData) -> void:
	if dr_delete_normal_enemies and not group_data.is_loot and not group_data.is_boss and not group_data.is_neutral and not _current_wave_data.spawn_holes:
		emit_signal("dr_enemy_group_deleted")
		return
	
	.on_group_spawn_timing_reached(group_data)

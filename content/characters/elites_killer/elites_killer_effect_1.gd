extends "res://mods-unpacked/JonathanFox-LegendsOnLeague/content/effects/desert_rose_effect_parent.gd"


const DR_ELITE_CONVERT_THRESHOLD: int = 20
const DR_ELITE_MAX_ALIVE: int = 5

var _entity_spawner = null
var _wave_ended = false
var _elite_scenes = []
var _deleted_groups = 0


static func get_id() -> String:
	return "dr_elites_killer_effect"


func apply(player_index: int) -> void:
	RunData.get_player_effects(player_index)[key_hash] += value


func unapply(player_index: int) -> void:
	RunData.get_player_effects(player_index)[key_hash] -= value


func _on_last_owner_removed() -> void:
	if is_instance_valid(_entity_spawner):
		_entity_spawner.dr_delete_normal_enemies = false


func _on_desert_rose_wave_start(player) -> void:
	._on_desert_rose_wave_start(player)
	
	if not once_per_wave("elites_killer"):
		return
	
	_entity_spawner = _main._entity_spawner
	
	connect_safely(_entity_spawner, "enemy_spawned", self, "_on_enemy_spawned")
	connect_safely(_entity_spawner, "dr_enemy_group_deleted", self, "_on_dr_enemy_group_deleted")
	
	_wave_ended = false
	_deleted_groups = 0
	connect_safely(_main._wave_timer, "timeout", self, "_on_wave_timer_timeout")
	
	_elite_scenes.clear()
	var zone_data = ZoneService.get_zone_data(RunData.current_zone)
	var elites = zone_data.elites
	if ZoneService.has_evolved_elites(RunData.current_zone):
		var team = TeamEvolution.new()
		if team.has_any_camp() and Utils.get_chance_success(team.elite_chance):
			var camp = EliteCamp.MECA if team.draw_is_meca() else EliteCamp.MUTANT
			var camp_elites = ZoneService.get_elites_by_camp(RunData.current_zone, camp)
			if not camp_elites.empty():
				elites = camp_elites
	for elite in elites:
		_elite_scenes.push_back(elite.scene)
	
	_entity_spawner.dr_delete_normal_enemies = RunData.sum_all_player_effects(key_hash) > 0
	
	spawn_elite()


func _on_wave_timer_timeout() -> void:
	_wave_ended = true


func _on_dr_enemy_group_deleted() -> void:
	_deleted_groups += 1
	
	if _deleted_groups < DR_ELITE_CONVERT_THRESHOLD:
		return
	
	if not is_instance_valid(_entity_spawner) or _entity_spawner.bosses.size() >= DR_ELITE_MAX_ALIVE:
		return
	
	_deleted_groups -= DR_ELITE_CONVERT_THRESHOLD
	spawn_elite()


func spawn_elite() -> void:
	if _elite_scenes.empty():
		return
	
	var unit = WaveUnitData.new()
	unit.type = EntityType.BOSS
	unit.unit_scene = Utils.get_rand_element(_elite_scenes)
	
	var group_data = WaveGroupData.new()
	group_data.is_boss = true
	group_data.wave_units_data = [unit]
	
	_entity_spawner.on_group_spawn_timing_reached(group_data)


func _on_enemy_spawned(enemy) -> void:
	if enemy is Boss:
		enemy.connect("died", self, "_on_boss_died")


func _on_boss_died(_boss, _args) -> void:
	if not _wave_ended:
		if is_instance_valid(_entity_spawner):
			var timer = Timer.new()
			_entity_spawner.add_child(timer)
			timer.connect("timeout", self, "_on_extra_spawn_timer_timeout", [timer])
			timer.wait_time = rand_range(5.0, 8.0)
			timer.one_shot = true
			timer.start()


func _on_extra_spawn_timer_timeout(timer) -> void:
	if is_instance_valid(timer):
		timer.queue_free()
	check_boss()


func check_boss() -> void:
	if not _wave_ended and is_instance_valid(_entity_spawner):
		if _entity_spawner.bosses.empty():
			spawn_elite()


func get_args(_player_index: int) -> Array:
	return []

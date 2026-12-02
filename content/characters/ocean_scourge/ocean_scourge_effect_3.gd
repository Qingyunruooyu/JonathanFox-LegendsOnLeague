extends "res://mods-unpacked/JonathanFox-LegendsOnLeague/content/effects/desert_rose_effect_parent.gd"


const EXPLOSION_BASE_RADIUS: float = 147.34


export (Resource) var exploding_effect
export (PackedScene) var mark_scene: PackedScene
export (float) var interval = 5.0
export (int) var base_damage = 10
export (Array, Array) var stats_scaled = [["stat_max_hp", 0.5]]
export (float) var radius = 147.34

var _last_positions: Dictionary = {}
var _current_exploding_effect = null
var _damage_stats: WeaponStats = null
var _players_by_pid: Dictionary = {}
var _timers: Dictionary = {}


static func get_id() -> String:
	return "dr_ocean_scourge_explosion"


func serialize() -> Dictionary:
	var serialized = .serialize()
	
	serialized.dr_interval = interval
	serialized.dr_base_damage = base_damage
	serialized.dr_stats_scaled = stats_scaled
	serialized.dr_radius = radius
	if exploding_effect != null:
		serialized.dr_exploding_effect_path = exploding_effect.resource_path
	if mark_scene != null:
		serialized.dr_mark_scene_path = mark_scene.resource_path
	
	return serialized


func deserialize_and_merge(serialized: Dictionary) -> void:
	.deserialize_and_merge(serialized)
	
	interval = serialized.dr_interval
	base_damage = serialized.dr_base_damage
	stats_scaled = serialized.dr_stats_scaled
	radius = serialized.get("dr_radius", radius)
	exploding_effect = load(serialized.dr_exploding_effect_path)
	mark_scene = load(serialized.dr_mark_scene_path)


func _on_owner_removed(player_index: int) -> void:
	var timer = _timers.get(player_index)
	if timer != null and is_instance_valid(timer):
		disconnect_safely(timer, "timeout", self, "_on_timer_timeout")
		timer.queue_free()
	
	_timers.erase(player_index)
	_players_by_pid.erase(player_index)
	_last_positions.erase(player_index)


func _on_desert_rose_wave_start(_p_player) -> void:
	._on_desert_rose_wave_start(_p_player)
	
	var pid: int = _p_player.player_index
	var old_timer = _timers.get(pid)
	if old_timer != null and is_instance_valid(old_timer):
		return
	
	if _current_exploding_effect == null:
		_current_exploding_effect = exploding_effect.duplicate()
		_current_exploding_effect.scale = radius / EXPLOSION_BASE_RADIUS

	_build_damage_stats()
	
	_players_by_pid[pid] = _p_player
	
	var timer = Timer.new()
	_main.add_child(timer)
	timer.wait_time = interval
	timer.one_shot = false
	timer.start()
	
	connect_safely(timer, "timeout", self, "_on_timer_timeout", [pid])
	_timers[pid] = timer
	
	_last_positions[pid] = ZoneService.get_rand_pos()
	var mark = mark_scene.instance()
	mark.init(interval)
	mark.global_position = _last_positions[pid]
	_main.call_deferred("add_child", mark)


func _build_damage_stats() -> void:
	if _damage_stats == null:
		_damage_stats = WeaponStats.new()
	_damage_stats.damage = base_damage
	_damage_stats.scaling_stats = Utils.convert_to_hash_array(stats_scaled)


func _get_damage(player_index: int) -> int:
	if _damage_stats == null:
		_build_damage_stats()
	return WeaponService.get_explosion_damage(_damage_stats, player_index)


func _on_timer_timeout(player_index: int) -> void:
	var owner_player = _players_by_pid.get(player_index)
	if owner_player == null or not is_instance_valid(owner_player):
		return
	
	var args = WeaponServiceExplodeArgs.new()
	args.pos = _last_positions[player_index]
	args.damage = _get_damage(player_index)
	args.accuracy = 1.0
	args.crit_chance = 0.03
	args.crit_damage = 2.0
	args.burning_data = WeaponService.init_burning_data(BurningData.new(), player_index)
	args.from_player_index = player_index
	args.from = owner_player
	args.damage_tracking_key_hash = Utils.character_dr_ocean_scourge_hash
	
	var explosion_instance = WeaponService.explode(_current_exploding_effect, args)
	if explosion_instance != null:
		explosion_instance.set_physics_process(true)
	
	_last_positions[player_index] = ZoneService.get_rand_pos()
	var mark = mark_scene.instance()
	mark.init(interval)
	mark.global_position = _last_positions[player_index]
	_main.call_deferred("add_child", mark)


func get_args(player_index: int) -> Array:
	var interval_text = get_colored_text_by_value(interval, 0, "%.1f")[0]
	
	var damage = _get_damage(player_index)
	var scaling_stats = []
	for stat in stats_scaled:
		scaling_stats.push_back([Keys.generate_hash(stat[0]), stat[1]])
	var scaling_text = WeaponService.get_scaling_stats_icon_text(scaling_stats)
	var damage_text = "%s [color=gray]| %d[/color] (%s)" % [get_colored_text_by_value(damage, base_damage)[0], base_damage, scaling_text]
	
	return [interval_text, damage_text]

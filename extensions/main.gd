extends "res://main.gd"


func _dr_on_enemy_took_damage(enemy, _value, _knockback_direction, _is_crit, _is_dodge, _is_protected, _armor_did_something, args, _hit_type, _is_one_shot) -> void:
	if args == null or args.hitbox == null:
		return

	var from = args.hitbox.from
	if from == null or not is_instance_valid(from) or not from is Weapon:
		return

	var player_index = args.from_player_index
	if player_index < 0 or player_index >= RunData.get_player_count():
		return

	var effects = RunData.get_player_effect(Utils.dr_lighting_mage_effect_hash, player_index)
	if effects.empty():
		return

	var player = null
	for p in _players:
		if p.player_index == player_index:
			player = p
			break
	if player == null:
		return

	if randf() >= effects[0][0]:
		return

	var target = null
	var nearest = Utils.get_nearest(_entity_spawner.get_all_enemies(), enemy.global_position, 1)
	if not nearest.empty():
		target = nearest[0]

	var direction = rand_range(0, 2 * PI)
	if target != null and is_instance_valid(target):
		direction = (target.global_position - enemy.global_position).angle()

	var stats = WeaponService.init_ranged_stats(effects[0][1], player_index)
	var spawn_args = WeaponServiceSpawnProjectileArgs.new()
	spawn_args.damage_tracking_key_hash = Utils.character_dr_lighting_mage_hash
	spawn_args.from_player_index = player_index
	WeaponService.manage_special_spawn_projectile(enemy, stats, direction, false, _entity_spawner, player, spawn_args)


######## 扩展 ######


func _on_EntitySpawner_enemy_spawned(enemy) -> void:
	._on_EntitySpawner_enemy_spawned(enemy)
	var _error = enemy.connect("took_damage", self, "_dr_on_enemy_took_damage")

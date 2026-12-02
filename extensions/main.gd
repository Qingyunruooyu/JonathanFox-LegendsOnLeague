extends "res://main.gd"


func _dr_on_enemy_took_damage(enemy, _value, _knockback_direction, _is_crit, _is_dodge, _is_protected, _armor_did_something, args, _hit_type, _is_one_shot) -> void:
	if args == null or args.hitbox == null:
		return

	var from = args.hitbox.from
	if is_instance_valid(from) and from is PlayerExplosion:
		from = from.source
	if from == null or not is_instance_valid(from) or not from is Weapon:
		return

	var player_index = args.from_player_index
	if player_index < 0 or player_index >= RunData.get_player_count():
		return

	var effects = RunData.get_player_effect(Utils.dr_lighting_mage_effect_hash, player_index)
	if effects.empty():
		return

	var player = _players[player_index]

	for entry in effects:
		if entry.size() < 5 or randf() >= entry[4]:
			continue

		var stats = WeaponService.init_ranged_stats(entry[1], player_index)
		for _i in range(entry[0]):
			var spawn_args = WeaponServiceSpawnProjectileArgs.new()
			spawn_args.damage_tracking_key_hash = Utils.character_dr_lighting_mage_hash
			spawn_args.from_player_index = player_index
			WeaponService.manage_special_spawn_projectile(enemy, stats, rand_range( - PI, PI), entry[2], _entity_spawner, player, spawn_args)


######## 扩展 ######


func _on_EntitySpawner_enemy_spawned(enemy) -> void:
	._on_EntitySpawner_enemy_spawned(enemy)
	var _error = enemy.connect("took_damage", self, "_dr_on_enemy_took_damage")

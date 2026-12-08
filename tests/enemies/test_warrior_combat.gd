extends GdUnitTestSuite
## Integration: the chanca warrior's attacks, guard and reactions in enemy_test.tscn.
## Warrior1 at (-8,0,-4) facing +Z; the player stands 1.6 m in front, facing it.

const TEST_SCENE: String = "res://scenes/tests/enemy_test.tscn"

var _runner: GdUnitSceneRunner
var _player: PlayerController
var _w: EnemyController
var _data: EnemyData


func before_test() -> void:
	_runner = scene_runner(TEST_SCENE)
	_player = _runner.find_child("Player") as PlayerController
	_w = _runner.find_child("Warrior1") as EnemyController
	(_runner.find_child("Warrior2") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	(_runner.find_child("Warrior3") as Node).process_mode = Node.PROCESS_MODE_DISABLED
	_use_own_data()
	_player.global_position = Vector3(-8, 0.05, -2.4)
	_player.rotation.y = 0.0
	_player.velocity = Vector3.ZERO
	# Attack tests drive EnemyCombat directly: freeze the AI so it does not wander off.
	_w.state_machine.set_physics_process(false)
	_w.combat.set_cooldown(99.0)
	await _frames(3)


func after_test() -> void:
	Engine.time_scale = 1.0
	Input.action_release(&"block")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _enable_ai() -> void:
	_w.state_machine.set_physics_process(true)


## Tests tweak values; give this warrior its own copy so other tests keep the shipped data.
func _use_own_data() -> void:
	_data = _w.data.duplicate() as EnemyData
	_w.data = _data
	_w.perception.data = _data
	_w.guard.data = _data
	_w.combat.data = _data


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _state() -> String:
	return String(_w.state_machine.current_name())


func _attack(id: String) -> AttackData:
	return load("res://resources/combat/attacks/enemy/%s.tres" % id) as AttackData


func _until_attack_done() -> void:
	for i: int in 240:
		if not _w.combat.is_attacking():
			return
		await get_tree().physics_frame


func _player_health() -> HealthComponent:
	return _player.get_node("Health") as HealthComponent


func _hit_enemy(posture_damage: float) -> void:
	var hurt := _w.get_node("Hurtbox") as Hurtbox
	hurt.receive_hit(HitInfo.create(10.0, posture_damage, _player))


func test_wiring() -> void:
	assert_int(_w.data.attacks.size()).is_equal(2)
	assert_object((_w.get_node("Hurtbox") as Hurtbox).defense).is_same(_w.guard)
	assert_int(_w.combat.hitbox.faction).is_equal(HitRules.Faction.CHANCA)
	assert_int(_w.combat.telegraphs.size()).is_equal(2)


func test_telegraph_only_in_windup_and_lasts_06_to_08_s() -> void:
	_w.combat.start(_attack("chanca_golpe"))
	var visible_frames: int = 0
	for i: int in 150:
		await get_tree().physics_frame
		if not _w.combat.is_attacking():
			break
		var winding: bool = _w.combat.get_phase() == AttackRules.Phase.WINDUP
		assert_bool(_w.combat.is_telegraphing()).is_equal(winding)
		assert_bool(_w.combat.hitbox.is_active()).is_equal(
			_w.combat.get_phase() == AttackRules.Phase.ACTIVE
		)
		if winding:
			visible_frames += 1
	assert_int(visible_frames).is_between(35, 49)


func test_undefended_player_takes_the_hit() -> void:
	_w.combat.start(_attack("chanca_golpe"))
	await _until_attack_done()
	assert_float(_player_health().current).is_equal(_player_health().get_maximum() - 14.0)


func test_player_block_stops_it() -> void:
	Input.action_press(&"block")
	await _frames(12)
	_w.combat.start(_attack("chanca_golpe"))
	await _until_attack_done()
	assert_float(_player_health().current).is_equal(_player_health().get_maximum())


func _parried_attack() -> void:
	var defense := _player.get_node("Defense") as DefenseComponent
	_w.global_position = Vector3(-8, 0.05, -4)
	Input.action_press(&"block")
	_w.combat.start(_attack("chanca_golpe"))
	for i: int in 240:
		defense.press_block()  # keeps the parry window open: every contact is a parry
		await get_tree().physics_frame
		if not _w.combat.is_attacking():
			break


func test_parry_hurts_the_attackers_posture() -> void:
	await _parried_attack()
	assert_float(_player_health().current).is_equal(_player_health().get_maximum())
	assert_float(_w.posture.current).is_greater_equal(38.0)


func test_cooldown_between_attacks() -> void:
	_w.combat.set_cooldown(0.0)
	_w.combat.start(_attack("chanca_golpe_rapido"))
	await _until_attack_done()
	assert_bool(_w.combat.is_ready()).is_false()
	await _frames(int(_data.attack_cooldown_min * 60.0) - 10)
	assert_bool(_w.combat.is_attacking() and _w.combat.get_current() != null).is_false()


func test_occasional_block_after_a_hit_and_block_still_costs_posture() -> void:
	_enable_ai()
	_data.block_chance = 1.0
	_w.combat.set_cooldown(99.0)
	await _frames(10)
	_hit_enemy(10.0)
	await _frames(2)
	assert_str(_state()).is_equal("block")
	var health_before: float = _w.health.current
	var posture_before: float = _w.posture.current
	_hit_enemy(10.0)
	assert_float(_w.health.current).is_equal(health_before)
	assert_float(_w.posture.current).is_equal_approx(
		posture_before + 10.0 * _data.block_posture_factor, 0.01
	)


func test_heavy_hit_makes_it_back_off() -> void:
	_enable_ai()
	_data.block_chance = 0.0
	_w.combat.set_cooldown(99.0)
	await _frames(10)
	var before: float = _w.distance_to(_player.global_position)
	_hit_enemy(_data.retreat_posture_threshold)
	await _frames(2)
	assert_str(_state()).is_equal("retreat")
	await _frames(20)
	assert_float(_w.distance_to(_player.global_position)).is_greater(before + 0.8)


func test_hit_react_when_not_attacking_but_attack_goes_on_when_hit() -> void:
	_enable_ai()
	_data.block_chance = 0.0
	_w.combat.set_cooldown(99.0)
	await _frames(10)
	_hit_enemy(5.0)
	var flash := _w.get_node("HitFlash") as HitFlash
	assert_bool(flash.is_flashing()).is_true()
	# The Chanka's clothes (F12 task 5) flash with his body.
	var clothes := flash.mesh.get_parent().get_node(^"Garments") as MeshInstance3D
	assert_object(clothes.material_override).is_same(flash.mesh.material_override)
	_w.combat.start(_attack("chanca_golpe"))
	await _frames(5)
	_hit_enemy(5.0)
	assert_bool(_w.combat.is_attacking()).is_true()


func test_dead_warrior_stops_attacking() -> void:
	_w.combat.start(_attack("chanca_golpe"))
	await _frames(5)
	_w.health.apply_damage(_w.health.get_maximum())
	await _frames(2)
	assert_str(_state()).is_equal("dead")
	assert_bool(_w.combat.is_attacking()).is_false()
	assert_bool(_w.combat.hitbox.is_active()).is_false()


func test_lunge_stops_at_contact_distance() -> void:
	_w.global_position = Vector3(-8, 0.05, -4.0)  # 1.6 m: a full lunge (0.8 m) would overshoot
	await _frames(2)
	_w.combat.start(_attack("chanca_golpe"))
	await _until_attack_done()
	assert_float(_w.distance_to(_player.global_position)).is_greater(
		_data.attack_contact_distance - 0.25
	)


func test_every_attack_connects_with_a_still_player_in_front() -> void:
	# Regression: the old "estocada" (Punch_Cross) kept the mace pointing up and back, so it
	# never reached the player. Every attack must land at its usual distances.
	var health := _player_health()
	for attack: AttackData in _w.data.attacks:
		for gap: float in [1.3, 1.6, 2.0]:
			_w.global_position = Vector3(-8, 0.05, -4)
			_w.rotation.y = PI
			_player.global_position = Vector3(-8, 0.05, -4 + gap)
			_player.velocity = Vector3.ZERO
			health.reset()
			await _frames(2)
			_w.combat.start(attack)
			await _until_attack_done()
			(
				assert_float(health.current)
				. override_failure_message("%s does not connect at %.1f m" % [attack.id, gap])
				. is_less(health.get_maximum())
			)


func test_two_parries_break_its_posture() -> void:
	# GDD §6.5: 2-3 parries break a basic warrior (posture 70, 40 per parry).
	for i: int in 2:
		await _parried_attack()
	assert_bool(_w.posture.is_broken()).is_true()


func test_characters_do_not_pull_the_camera_in() -> void:
	# The warrior stands right behind the player, between it and the camera.
	var rig := _runner.find_child("CameraRig") as CameraController
	_player.global_position = Vector3(-8, 0.05, 2)
	_w.global_position = Vector3(-8, 0.05, 3.5)
	rig.yaw = 0.0
	rig.pitch = 0.0
	rig.snap_to_target()
	await _frames(5)
	assert_int(_player.collision_layer).is_equal(1 << 1)
	assert_int(_w.collision_layer).is_equal(1 << 1)
	assert_float(rig.spring_arm.get_hit_length()).is_equal_approx(rig.tuning.distance, 0.05)


func test_lock_and_target_hud_drop_the_moment_the_target_dies() -> void:
	var lock := _player.get_node("LockOn") as LockOnController
	var hud := _runner.find_child("Hud") as Hud
	var rig := _runner.find_child("CameraRig") as CameraController
	rig.yaw = 0.0  # the warrior is at -Z of the player
	rig.snap_to_target()
	await _frames(3)
	lock.toggle_lock()
	assert_bool(lock.is_locked()).is_true()
	assert_object(lock.get_target().get_parent()).is_same(_w)
	_w.health.apply_damage(_w.health.get_maximum())
	await _frames(2)
	assert_bool(is_instance_valid(_w)).is_true()  # the body is still there...
	assert_bool(lock.is_locked()).is_false()  # ...but no longer a target
	await get_tree().process_frame
	await get_tree().process_frame
	assert_bool(hud.target_panel.visible).is_false()
	assert_bool(hud.reticle.visible).is_false()


func test_same_seed_replays_the_same_attacks() -> void:
	var first: Array[StringName] = _attack_sequence(7)
	assert_array(_attack_sequence(7)).is_equal(first)


func _attack_sequence(rng_seed: int) -> Array[StringName]:
	_w.seed_rng(rng_seed)
	var ids: Array[StringName] = []
	for i: int in 8:
		_w.combat.start()
		ids.append(_w.combat.get_current().id)
		_w.combat.cancel()
	return ids

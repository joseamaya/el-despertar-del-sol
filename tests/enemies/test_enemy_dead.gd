extends GdUnitTestSuite
## A warrior killed by a blow (F15): he falls, stays down on the ground and lets his weapon
## go; the body leaves only when its time is over and the camera does not see it. Warrior1
## stands at the foot of a slope and falls along it.

const TEST_SCENE: String = "res://scenes/tests/enemy_test.tscn"
const LANCER: String = "res://scenes/enemies/chanca_lancer.tscn"

var _runner: GdUnitSceneRunner
var _warrior: EnemyController
var _dead: EnemyDead
var _camera: Camera3D
var _landed: int = 0


func before_test() -> void:
	_landed = 0
	_runner = scene_runner(TEST_SCENE)
	for warrior: String in ["Warrior2", "Warrior3"]:
		(_runner.find_child(warrior) as Node).process_mode = Node.PROCESS_MODE_DISABLED
	(_runner.find_child("Player") as Node3D).global_position = Vector3(18, 0.05, 18)
	_warrior = _runner.find_child("Warrior1") as EnemyController
	_dead = _warrior.state_machine.get_node(^"dead") as EnemyDead
	# Its own copy: the time a body stays is shortened in some tests.
	_warrior.data = _warrior.data.duplicate() as EnemyData
	_camera = auto_free(Camera3D.new()) as Camera3D
	_runner.scene().add_child(_camera)
	_camera.make_current()
	_look_away()
	await _frames(3)


func after_test() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _look_at_him() -> void:
	_camera.global_position = _warrior.global_position + Vector3(0.0, 3.0, 5.0)
	_camera.look_at(_warrior.global_position)


func _look_away() -> void:
	_camera.global_position = _warrior.global_position + Vector3(0.0, 3.0, 5.0)
	_camera.look_at(_camera.global_position + Vector3(0.0, 0.0, 5.0))


## A blow from in front of him that kills.
func _kill(warrior: EnemyController = _warrior) -> void:
	var foe := auto_free(Node3D.new()) as Node3D
	_runner.scene().add_child(foe)
	foe.global_position = warrior.global_position - warrior.global_basis.z * 1.5
	warrior.hurtbox.receive_hit(HitInfo.create(9999.0, 0.0, foe))


func _height_over_ground(at: Vector3) -> float:
	var from: Vector3 = at + Vector3.UP
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 5.0, 1)
	var hit: Dictionary = _warrior.get_world_3d().direct_space_state.intersect_ray(query)
	return at.y - (hit["position"] as Vector3).y if not hit.is_empty() else INF


func test_he_no_longer_collides_nor_can_be_hit() -> void:
	_kill()
	await _frames(2)
	assert_str(String(_warrior.state_machine.current_name())).is_equal("dead")
	assert_int(_warrior.collision_layer).is_equal(0)
	assert_int((_warrior.get_node(^"Hurtbox") as Area3D).collision_layer).is_equal(0)


func test_he_stays_on_the_ground_and_the_blow_pushes_him_back() -> void:
	var at: Vector3 = _warrior.global_position
	var back: Vector3 = _warrior.global_basis.z
	_kill()
	await _frames(150)
	assert_bool(_warrior.is_on_floor()).is_true()
	assert_float(_height_over_ground(_warrior.global_position)).is_between(-0.05, 0.05)
	assert_float((_warrior.global_position - at).dot(back)).is_greater(0.2)


func test_he_ends_lying_down_and_stays_so() -> void:
	_dead.body_landed.connect(func() -> void: _landed += 1)
	_kill()
	await _frames(180)
	var skeleton := _warrior.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var head: int = skeleton.find_bone("Head")
	var at: Vector3 = (skeleton.global_transform * skeleton.get_bone_global_pose(head)).origin
	assert_float(_height_over_ground(at)).is_between(0.0, 0.4)
	assert_bool(_warrior.animator.is_holding()).is_true()
	assert_int(_landed).is_equal(1)


func test_the_weapon_falls_from_his_hand_to_the_ground() -> void:
	var drop := _warrior.get_node(^"WeaponDrop") as WeaponDrop
	_kill()
	await _frames(120)
	assert_bool(drop.is_dropped()).is_true()
	assert_float(_height_over_ground(drop.weapon.global_position)).is_between(0.0, 0.2)


func test_the_lancer_lets_his_spear_go_too() -> void:
	var lancer := (load(LANCER) as PackedScene).instantiate() as EnemyController
	lancer.position = Vector3(-4, 0.05, -4)
	_runner.scene().add_child(lancer)
	await _frames(3)
	_kill(lancer)
	await _frames(120)
	var drop := lancer.get_node(^"WeaponDrop") as WeaponDrop
	assert_float(_height_over_ground(drop.weapon.global_position)).is_between(0.0, 0.2)


func test_the_body_does_not_vanish_while_it_is_seen() -> void:
	_warrior.data.corpse_time = 0.5
	_look_at_him()
	_kill()
	await _frames(90)
	assert_bool(is_instance_valid(_warrior)).is_true()
	_look_away()
	await _frames(5)
	assert_bool(is_instance_valid(_warrior)).is_false()


func test_the_body_leaves_only_late_and_unseen() -> void:
	assert_bool(EnemyDead.can_leave(1.0, 20.0, false)).is_false()
	assert_bool(EnemyDead.can_leave(30.0, 20.0, true)).is_false()
	assert_bool(EnemyDead.can_leave(30.0, 20.0, false)).is_true()


func test_a_fallen_warrior_leaves_the_director() -> void:
	var director := auto_free(EncounterDirector.new()) as EncounterDirector
	director.tuning = EncounterTuning.new()
	_runner.scene().add_child(director)
	director.register(_warrior)
	_warrior.director = director
	var other := auto_free(Node3D.new()) as Node3D
	_runner.scene().add_child(other)
	other.global_position = _warrior.global_position + Vector3(0.2, 0.0, 0.0)
	assert_bool(director.request_token(_warrior)).is_true()
	assert_float(director.separation(other).length()).is_greater(0.0)
	_kill()
	assert_int(director.token_count()).is_equal(0)
	assert_float(director.separation(other).length()).is_equal(0.0)

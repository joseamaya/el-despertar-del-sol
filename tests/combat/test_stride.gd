extends GdUnitTestSuite
## A warrior's feet hold the ground while he circles, backs off and lunges (F15): StridePose
## and FootPlant on the chanca's own scene, and their pure parts.

const WARRIOR: String = "res://scenes/enemies/chanca_warrior.tscn"
const STRIDE: String = "res://resources/tuning/enemy_stride.tres"
const ANIMATION: String = "res://resources/tuning/enemy_animation.tres"
## Toes lower than this stand on the ground (m).
const STANDING: float = 0.06

var _enemy: EnemyController


func before_test() -> void:
	var floor_body := auto_free(StaticBody3D.new()) as StaticBody3D
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 60)
	shape.shape = box
	shape.position.y = -0.5
	floor_body.add_child(shape)
	add_child(floor_body)
	_enemy = auto_free((load(WARRIOR) as PackedScene).instantiate()) as EnemyController
	add_child(_enemy)
	_enemy.state_machine.process_mode = Node.PROCESS_MODE_DISABLED


func test_the_legs_turn_to_the_side_and_step_backwards() -> void:
	var t := load(STRIDE) as StrideTuning
	assert_array(StridePose.legs_for(deg_to_rad(90.0), false, t)).is_equal([PI * 0.5, false])
	var back: Array = StridePose.legs_for(deg_to_rad(170.0), false, t)
	assert_bool(back[1]).is_true()
	assert_float(back[0]).is_equal_approx(deg_to_rad(-10.0), 0.001)
	# Near the edge he goes on as he was.
	assert_bool(StridePose.legs_for(deg_to_rad(t.backwards_from), true, t)[1]).is_true()
	assert_bool(StridePose.legs_for(deg_to_rad(t.backwards_from), false, t)[1]).is_false()


func test_the_knee_keeps_the_length_of_the_leg() -> void:
	var hip := Vector3(0, 0.9, 0)
	var knee := Vector3(0, 0.5, 0.08)
	var foot := Vector3(0, 0.1, 0)
	var goal := Vector3(0.1, 0.25, -0.15)
	var bent: Vector3 = FootPlant.knee_at(hip, knee, foot, goal)
	assert_float(bent.distance_to(hip)).is_equal_approx(hip.distance_to(knee), 0.001)
	assert_float(bent.distance_to(goal)).is_equal_approx(knee.distance_to(foot), 0.001)
	assert_float(bent.z).is_greater(lerpf(hip.z, goal.z, 0.5))


func test_the_pace_of_one_gait_covers_the_ground() -> void:
	var t := load(ANIMATION) as PlayerAnimationTuning
	for speed: float in [1.2, 1.8, 3.0, 4.2, 7.0]:
		var gait: float = LocomotionAnimMath.blend_position(speed, t)
		assert_array([t.walk_cycle_speed, t.jog_cycle_speed, t.sprint_cycle_speed]).contains([gait])
		assert_float(LocomotionAnimMath.time_scale(speed, t, gait) * gait).is_equal_approx(
			speed, 0.01
		)


func test_circling_he_does_not_slide() -> void:
	var circle := func() -> void:
		var target := Vector3(0, 0, -2.6)
		_enemy.face(target)
		_enemy.strafe_around(target, 2.6, 1, _enemy.data.strafe_speed)
	assert_float(await _slip(circle)).is_less(0.2)


func test_backing_off_he_does_not_slide() -> void:
	var back := func() -> void:
		_enemy.face(Vector3(0, 0, -40))
		_enemy.move_direction(Vector3.BACK, _enemy.data.retreat_speed)
	assert_float(await _slip(back)).is_less(0.6)
	assert_bool(_enemy.animator.is_stepping_back()).is_true()


## Mean speed over the ground (m/s) of the foot he stands on, while `move` drives him.
func _slip(move: Callable) -> float:
	var skeleton := _enemy.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var toes: Array[BoneAttachment3D] = []
	for bone: String in ["LeftToes", "RightToes"]:
		var at := BoneAttachment3D.new()
		skeleton.add_child(at)
		at.bone_name = bone
		toes.append(at)
	var last: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
	var clock: int = Engine.get_physics_frames()
	var sum: float = 0.0
	var count: int = 0
	for i: int in 110:
		move.call()
		await get_tree().physics_frame
		await get_tree().process_frame
		var now: Array[Vector3] = [toes[0].global_position, toes[1].global_position]
		var low: int = 0 if now[0].y < now[1].y else 1
		var frames: int = maxi(Engine.get_physics_frames() - clock, 1)
		clock = Engine.get_physics_frames()
		if i > 40 and now[low].y < STANDING and last[low].y < STANDING:
			var gone: Vector3 = (now[low] - last[low]) * Vector3(1, 0, 1)
			sum += gone.length() * Engine.physics_ticks_per_second / frames
			count += 1
		last = now
	assert_int(count).is_greater(10)
	return sum / count

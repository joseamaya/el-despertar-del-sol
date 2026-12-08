extends GdUnitTestSuite
## TrunkShaper (F12 task 5): Vicaquirao's wider build. The trunk widens after the
## animation; the head keeps its size and the arms their length; the garments add the
## shaper only for a look with a body.

const UAL1: PackedScene = preload("res://assets/characters/stock/ual1_standard.glb")
const WIDE: GarmentLook = preload("res://resources/characters/garments/vicaquirao_ropa.tres")
const PLAIN: GarmentLook = preload("res://resources/characters/garments/cusi_ropa.tres")
const WIDE_CLOTHES: PackedScene = preload("res://assets/characters/f12/vicaquirao_ropa.glb")
const PLAIN_CLOTHES: PackedScene = preload("res://assets/characters/f12/cusi_ropa.glb")


func test_counter_scale_undoes_the_parents_stretch() -> void:
	var parent := Basis.from_scale(Vector3(1.3, 1.0, 1.2))
	var same: Vector3 = TrunkShaper.counter_scale(parent, Basis.IDENTITY)
	assert_vector(same).is_equal_approx(Vector3(1.0 / 1.3, 1.0, 1.0 / 1.2), Vector3.ONE * 1e-4)
	# A child turned a quarter round Z (a shoulder) swaps width and height.
	var turned: Vector3 = TrunkShaper.counter_scale(parent, Basis(Vector3.BACK, PI * 0.5))
	assert_vector(turned).is_equal_approx(Vector3(1.0, 1.0 / 1.3, 1.0 / 1.2), Vector3.ONE * 1e-4)


func test_the_trunk_widens_and_the_head_and_arms_keep_their_size() -> void:
	var plain: Dictionary = await _posed(PLAIN_CLOTHES, PLAIN)
	var wide: Dictionary = await _posed(WIDE_CLOTHES, WIDE)
	var expected: float = pow(WIDE.body.width, 3)
	var chest: float = _bone_scale(wide, &"UpperChest").x / _bone_scale(plain, &"UpperChest").x
	assert_float(chest).is_equal_approx(expected, 0.02)
	for axis: int in 3:
		var head: float = _bone_scale(wide, &"Head")[axis] / _bone_scale(plain, &"Head")[axis]
		assert_float(head).is_equal_approx(1.0, 0.03)
	for side: String in ["Left", "Right"]:
		var arm_plain: float = _length(plain, side + "UpperArm", side + "Hand")
		var arm_wide: float = _length(wide, side + "UpperArm", side + "Hand")
		assert_float(arm_wide / arm_plain).is_equal_approx(1.0, 0.03)


func test_only_a_look_with_a_body_shapes_the_trunk_once() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	add_child(model)
	var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	CharacterGarments.apply(model, WIDE_CLOTHES, WIDE)
	CharacterGarments.apply(model, WIDE_CLOTHES, WIDE)
	await await_idle_frame()
	assert_int(skeleton.find_children("*", "TrunkShaper", false, false).size()).is_equal(1)
	CharacterGarments.apply(model, PLAIN_CLOTHES, PLAIN)
	await await_idle_frame()
	assert_int(skeleton.find_children("*", "TrunkShaper", false, false).size()).is_equal(0)


## Final global poses (after the modifiers) of a dressed mannequin in guard, by bone name.
## Read in skeleton_updated: once the frame is over the skeleton holds the plain pose again.
func _posed(clothes: PackedScene, look: GarmentLook) -> Dictionary:
	var model: Node3D = auto_free(UAL1.instantiate())
	add_child(model)
	CharacterGarments.apply(model, clothes, look)
	var player := model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	player.play(&"Sword_Idle")
	player.seek(0.3, true)
	player.pause()
	var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var poses: Dictionary = {}
	skeleton.skeleton_updated.connect(
		func() -> void:
			for bone: int in skeleton.get_bone_count():
				poses[skeleton.get_bone_name(bone)] = skeleton.get_bone_global_pose(bone)
	)
	for i: int in 3:
		await await_idle_frame()
	return poses


func _bone_scale(poses: Dictionary, bone: StringName) -> Vector3:
	return (poses[String(bone)] as Transform3D).basis.get_scale()


func _length(poses: Dictionary, from: String, to: String) -> float:
	var a: Vector3 = (poses[from] as Transform3D).origin
	return a.distance_to((poses[to] as Transform3D).origin)

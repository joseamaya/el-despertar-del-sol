extends GdUnitTestSuite
## CrowdDetour (F11 task 9): a stretch is clear unless the world's collision crosses it at
## knee height; characters do not count.

var _root: Node3D


func before_test() -> void:
	_root = auto_free(Node3D.new())
	add_child(_root)


func _box(at: Vector3, size: Vector3, layer: int) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = layer
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	_root.add_child(body)
	body.global_position = at


func _space() -> PhysicsDirectSpaceState3D:
	await get_tree().physics_frame
	await get_tree().physics_frame
	return _root.get_world_3d().direct_space_state


func test_a_wall_across_the_way_blocks_it() -> void:
	_box(Vector3(0, 0.4, 2), Vector3(4, 0.75, 0.3), SectorBuilder.WORLD_LAYER)
	var space: PhysicsDirectSpaceState3D = await _space()
	var through := PackedVector3Array([Vector3.ZERO, Vector3(0, 0, 4)])
	assert_bool(CrowdDetour.is_clear(space, through)).is_false()
	var beside := PackedVector3Array([Vector3.ZERO, Vector3(3, 0, 0), Vector3(3, 0, 4)])
	assert_bool(CrowdDetour.is_clear(space, beside)).is_true()


func test_characters_do_not_block_it() -> void:
	_box(Vector3(0, 0.9, 2), Vector3(0.6, 1.8, 0.6), SectorCrowd.CHARACTER_LAYER)
	var space: PhysicsDirectSpaceState3D = await _space()
	var through := PackedVector3Array([Vector3.ZERO, Vector3(0, 0, 4)])
	assert_bool(CrowdDetour.is_clear(space, through)).is_true()


func test_a_step_onto_a_wall_top_blocks_it() -> void:
	var space: PhysicsDirectSpaceState3D = await _space()
	var onto := PackedVector3Array([Vector3.ZERO, Vector3(1, 0.75, 1)])
	assert_bool(CrowdDetour.is_clear(space, onto)).is_false()
	var slope := PackedVector3Array([Vector3.ZERO, Vector3(1, 0.2, 1)])
	assert_bool(CrowdDetour.is_clear(space, slope)).is_true()

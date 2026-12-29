extends GdUnitTestSuite
## The boulders above the huaca of Carmenca that its vision wakes (F15).

const LAYOUT: String = "res://resources/levels/carmenca_layout.tres"


func test_every_stone_has_its_warrior_and_rests_as_a_boulder() -> void:
	var palette: PaletteTuning = _palette()
	for i: int in StandingStones.VARIANTS:
		var mesh: ArrayMesh = StandingStones.mesh(i, palette)
		assert_int(mesh.get_blend_shape_count()).is_equal(1)
		assert_str(String(mesh.get_blend_shape_name(0))).is_equal(String(StandingStones.SHAPE))
		var size: Vector3 = mesh.get_aabb().size
		assert_float(size.y).is_between(1.8, 3.2)
		var colours: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		assert_int(SurfaceKind.of(colours[0])).is_equal(SurfaceKind.Kind.STONE)
		assert_int(colours.size()).is_less(4000)


func test_the_stones_leave_the_way_free_and_stand_above_the_huaca() -> void:
	var layout := load(LAYOUT) as SectorLayout
	assert_int(layout.standing_stones.size()).is_greater(5)
	for s: Vector3 in layout.standing_stones:
		var xz := Vector2(s.x, s.y)
		assert_float(layout.distance_to_path(xz)).is_greater(4.0)
		assert_float(xz.distance_to(layout.huaca)).is_greater(8.0)
		assert_float(s.y).is_less(layout.huaca.y)
		assert_float(layout.height_at(s.x, s.y)).is_greater_equal(
			layout.height_at(layout.huaca.x, layout.huaca.y) - 0.01
		)


func test_they_are_built_with_a_collider_each_and_at_rest() -> void:
	var layout := load(LAYOUT) as SectorLayout
	var root := auto_free(Node3D.new()) as Node3D
	add_child(root)
	StandingStones.build(root, layout, _palette())
	var stones: Array[MeshInstance3D] = StandingStones.of(root)
	assert_int(stones.size()).is_equal(layout.standing_stones.size())
	assert_int(root.find_children("*", "CollisionShape3D", true, false).size()).is_equal(
		stones.size()
	)
	StandingStones.manifest(stones[0], 0.5)
	assert_float(StandingStones.shown(stones[0])).is_equal_approx(0.5, 0.001)
	assert_float(StandingStones.shown(stones[1])).is_equal(0.0)


func _palette() -> PaletteTuning:
	return SurfaceKind.tagged(PaletteTuning.new())

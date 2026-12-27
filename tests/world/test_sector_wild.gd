extends GdUnitTestSuite
## Wild ground (F15, the sample of the gorge): the corridor winds, trees and boulders keep out
## of the way, and a sector without bends stays as it was.

const GORGE: SectorLayout = preload("res://resources/levels/presos_layout.tres")
const VALLEY: SectorLayout = preload("res://resources/levels/provisiones_layout.tres")


func test_the_corridor_winds_and_a_straight_one_does_not() -> void:
	var low: float = INF
	var high: float = -INF
	for z: int in range(-135, 136):
		low = minf(low, GORGE.centre_at(z))
		high = maxf(high, GORGE.centre_at(z))
		assert_float(VALLEY.centre_at(z)).is_equal(0.0)
	assert_float(high - low).is_greater(15.0)


## No sudden turn: from one metre to the next the centre moves less than Cusi walks forward.
func test_the_bends_are_smooth() -> void:
	for z: int in range(-135, 135):
		assert_float(absf(GORGE.centre_at(z + 1) - GORGE.centre_at(z))).is_less(1.0)


func test_the_path_and_the_fights_stay_inside_the_bends() -> void:
	for at: Vector2 in GORGE.path:
		assert_float(GORGE.outside_at(at.x, at.y)).override_failure_message(str(at)).is_less(-4.0)
	for e: Vector3 in GORGE.encounters:
		assert_float(GORGE.outside_at(e.x, e.y)).override_failure_message(str(e)).is_less(0.0)


## The far edge of the ground is never where the hills are still climbing out of the corridor.
func test_the_ground_is_wide_enough_for_its_bends() -> void:
	assert_float(GORGE.corridor_reach() + 15.0).is_less(GORGE.size.x * 0.5)


func test_every_grove_has_its_trees_out_of_the_way() -> void:
	assert_int(GORGE.grove_kinds.size()).is_equal(GORGE.groves.size())
	var placed: Array[Array] = SectorWild.grove_placements(GORGE)
	for i: int in placed.size():
		assert_int(placed[i].size()).override_failure_message("grove %d" % i).is_greater(1)
		for xf: Transform3D in placed[i]:
			var xz := Vector2(xf.origin.x, xf.origin.z)
			assert_float(GORGE.distance_to_path(xz)).is_greater(SectorWild.TREE_CLEAR_PATH)
			assert_float(GORGE.distance_to_stream(xz)).is_greater(GORGE.stream_half_at(xz.y))
			for e: Vector3 in GORGE.encounters:
				assert_float(xz.distance_to(Vector2(e.x, e.y))).is_greater(e.z)


func test_the_boulders_leave_the_path_free() -> void:
	var count: int = 0
	var placed: Dictionary[String, Array] = SectorWild.rock_placements(GORGE)
	for variant: String in placed:
		for xf: Transform3D in placed[variant]:
			var r: float = xf.basis.get_scale().x
			var to_path: float = GORGE.distance_to_path(Vector2(xf.origin.x, xf.origin.z))
			assert_float(to_path - r).is_greater(GORGE.path_width * 0.5 - 0.3)
			count += 1
	assert_int(count).is_greater_equal(GORGE.rock_count)


func test_the_outcrops_stay_on_the_hills() -> void:
	var placed: Dictionary[String, Array] = SectorWild.outcrop_placements(GORGE)
	for variant: String in placed:
		assert_int(placed[variant].size()).is_greater(5)
		for xf: Transform3D in placed[variant]:
			assert_float(GORGE.outside_at(xf.origin.x, xf.origin.z)).is_greater(1.5)


func test_the_same_layout_grows_the_same() -> void:
	assert_array(SectorWild.grove_placements(GORGE)).is_equal(SectorWild.grove_placements(GORGE))


func test_the_water_has_no_notch_at_the_bends() -> void:
	var mesh: ArrayMesh = AmbienceRibbons.water(GORGE, 1.0)
	var points: PackedVector3Array = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	# Two triangles a piece, corners 0 1 3 0 3 2: each piece starts where the last one ended.
	for i: int in range(6, points.size(), 6):
		assert_vector(points[i]).is_equal_approx(points[i - 1], Vector3.ONE * 0.001)
		assert_vector(points[i + 1]).is_equal_approx(points[i - 2], Vector3.ONE * 0.001)

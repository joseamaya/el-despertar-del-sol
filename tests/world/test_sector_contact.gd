extends GdUnitTestSuite
## What stands on the ground settles in it (DECISIONS/0030), only where a level asks for it.

const LAYOUT: SectorLayout = preload("res://resources/levels/carmenca_layout.tres")
const CARMENCA: AmbienceTuning = preload("res://resources/ambience/carmenca.tres")
const AMBIENCES: String = "res://resources/ambience"


func _at(image: Image, xz: Vector2) -> float:
	var pixel := Vector2i(((xz + LAYOUT.size * 0.5) * SectorContact.DETAIL).floor())
	return image.get_pixelv(pixel).r


func test_the_ground_is_shaded_at_the_foot_of_a_house_and_not_far_from_it() -> void:
	var image: Image = SectorContact.contact_map(LAYOUT)
	for i: int in LAYOUT.houses.size():
		var h: Vector3 = LAYOUT.houses[i]
		var size: Vector3 = LAYOUT.house_size_at(i)
		# Just outside its front, turned as the builder turns the house.
		var front := Basis(Vector3.UP, deg_to_rad(h.z)) * Vector3(0, 0, size.z * 0.5 + 0.15)
		var spot := Vector2(h.x + front.x, h.y + front.z)
		assert_float(_at(image, spot)).is_greater(0.6)
	assert_float(_at(image, LAYOUT.start)).is_equal_approx(0.0, 0.01)


func test_grass_grows_outside_the_houses_and_off_the_path() -> void:
	var spots: Array[Transform3D] = SectorContact.foot_placements(LAYOUT)
	assert_int(spots.size()).is_greater(100)
	for spot: Transform3D in spots:
		var xz := Vector2(spot.origin.x, spot.origin.z)
		assert_float(LAYOUT.distance_to_path(xz)).is_greater_equal(LAYOUT.path_width * 0.5)
		for i: int in LAYOUT.houses.size():
			var h: Vector3 = LAYOUT.houses[i]
			var size: Vector3 = LAYOUT.house_size_at(i)
			var local: Vector2 = (xz - Vector2(h.x, h.y)).rotated(deg_to_rad(h.z)).abs()
			var inside: bool = local.x < size.x * 0.5 and local.y < size.z * 0.5
			assert_bool(inside).is_false()


func test_the_straw_of_the_eaves_hangs_down_from_the_roof() -> void:
	var straws: Array[Transform3D] = SectorContact.fringe_placements(LAYOUT)
	assert_int(straws.size()).is_greater(100)
	for straw: Transform3D in straws:
		assert_float(straw.basis.y.y).is_less(0.0)
		var ground: float = LAYOUT.height_at(straw.origin.x, straw.origin.z)
		assert_float(straw.origin.y).is_greater(ground + 1.0)


func test_the_placements_do_not_change_between_visits() -> void:
	assert_array(SectorContact.foot_placements(LAYOUT)).is_equal(
		SectorContact.foot_placements(LAYOUT)
	)


## The sample is Carmenca's: the others wait for the developer's word.
func test_only_carmenca_has_the_new_looks() -> void:
	for file: String in DirAccess.get_files_at(AMBIENCES):
		var tuning := load(AMBIENCES.path_join(file)) as AmbienceTuning
		if tuning == null:
			continue
		var sample: bool = tuning == CARMENCA
		assert_bool(tuning.grass_cards).override_failure_message(file).is_equal(sample)
		assert_bool(tuning.contact > 0.0).override_failure_message(file).is_equal(sample)
		assert_bool(tuning.people_wear > 0.0).override_failure_message(file).is_equal(sample)
		assert_bool(tuning.photo_surfaces).override_failure_message(file).is_equal(sample)


func test_the_shared_materials_go_back_with_the_next_level() -> void:
	SectorContact.settle(LAYOUT, 1.0)
	assert_float(SurfaceKind.material().get_shader_parameter(&"grime") as float).is_equal(1.0)
	SectorContact.settle(LAYOUT, 0.0)
	assert_float(SurfaceKind.material().get_shader_parameter(&"grime") as float).is_equal(0.0)


## Round stones and crags of tilted beds, instead of the faceted ones.
func test_the_worn_stones_keep_to_their_budget() -> void:
	var palette := PaletteTuning.new()
	var plain := LAYOUT.duplicate() as SectorLayout
	plain.worn_stones = false
	var more: int = _triangles(LAYOUT, palette) - _triangles(plain, palette)
	assert_int(more).is_greater(0).is_less(55000)


func _triangles(layout: SectorLayout, palette: PaletteTuning) -> int:
	var root := auto_free(Node3D.new()) as Node3D
	SectorDressing.dress(root, layout, palette)
	var out: int = 0
	for node: Node in root.find_children("*", "GeometryInstance3D", true, false):
		if node is MultiMeshInstance3D:
			var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
			out += mm.mesh.get_faces().size() / 3 * mm.instance_count
		elif node is MeshInstance3D:
			out += (node as MeshInstance3D).mesh.get_faces().size() / 3
	return out

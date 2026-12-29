extends GdUnitTestSuite
## What stands on the ground settles in it (DECISIONS/0030), only where a level asks for it.

const LAYOUT: SectorLayout = preload("res://resources/levels/carmenca_layout.tres")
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


## The look of the sample of Carmenca, approved for every level (DECISIONS/0030).
func test_every_level_has_the_new_looks() -> void:
	for file: String in DirAccess.get_files_at(AMBIENCES):
		var tuning := load(AMBIENCES.path_join(file)) as AmbienceTuning
		if tuning == null:
			continue
		assert_bool(tuning.grass_cards).override_failure_message(file).is_true()
		assert_bool(tuning.contact > 0.0).override_failure_message(file).is_true()
		assert_bool(tuning.people_wear > 0.0).override_failure_message(file).is_true()
		assert_bool(tuning.photo_surfaces).override_failure_message(file).is_true()


## A second sun costs about 3 ms on the reference GPU: the sky lights the shade instead.
func test_no_level_pays_for_a_fill_light() -> void:
	for file: String in DirAccess.get_files_at("res://scenes/levels"):
		if file.get_extension() != "tscn":
			continue
		var scene := load("res://scenes/levels".path_join(file)) as PackedScene
		var root := auto_free(scene.instantiate()) as Node
		var level := root.find_child("SectorLevel", true, false) as SectorLevel
		assert_float(level.palette.fill_energy).override_failure_message(file).is_equal(0.0)


func test_the_boundary_walls_and_the_pens_settle_too() -> void:
	var layout := load("res://resources/levels/disputa_layout.tres") as SectorLayout
	var image: Image = SectorContact.contact_map(layout)
	var wall: Vector4 = layout.boundary_walls[0]
	var from := Vector2(wall.x, wall.y)
	var along: Vector2 = Vector2(wall.z, wall.w) - from
	for share: float in [0.1, 0.5, 0.9]:
		var foot: Vector2 = from + along * share - along.orthogonal().normalized() * 0.4
		var pixel := Vector2i(((foot + layout.size * 0.5) * SectorContact.DETAIL).floor())
		if Rect2i(Vector2i.ZERO, image.get_size()).has_point(pixel):
			assert_float(image.get_pixelv(pixel).r).is_greater(0.6)
	var pen: Vector3 = layout.corrals[0]
	# Opposite its opening, that faces +Z.
	var back := Vector2(pen.x, pen.y - pen.z - 0.4)
	var at := Vector2i(((back + layout.size * 0.5) * SectorContact.DETAIL).floor())
	assert_float(image.get_pixelv(at).r).is_greater(0.6)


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

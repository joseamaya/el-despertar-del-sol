extends GdUnitTestSuite
## The scenery kit from Blender (F12 task 6): every piece takes its colours from the
## palette, keeps its variants and its triangle budget, and BlenderKit puts it in the same
## frame as the code piece it replaces. Only Carmenca switches to it, and there the
## scenery costs fewer triangles than with the code kit.

const PALETTE: PaletteTuning = preload("res://resources/style/palette_amanecer_calido.tres")
const CARMENCA: String = "res://resources/levels/carmenca_layout.tres"
const BACKDROP: String = "res://resources/levels/carmenca_backdrop.tres"
## Variants each .glb must hold.
const VARIANTS: Dictionary[String, Array] = {
	"pirca_terraza": ["v0", "v1", "v2"],
	"pirca_linde": ["v0", "v1", "v2", "c0", "c1", "c2"],
	"escalon": ["s0", "s1", "s2"],
	"rocas": ["r0", "r1", "r2", "g0"],
	"penon": ["crag"],
	"apu": ["a0", "a1", "a2"],
}
## Triangles allowed per variant prefix (the code piece's cost in brackets):
## a 2 m terrace module (263), a 2 m x 1 m boundary module plus its cap (696), a step
## (27), a rock (90), the pebble (90), the crag (270) and an apu (55, seen far bigger).
const BUDGETS: Dictionary[String, int] = {
	"pirca_terraza/v": 263,
	"pirca_linde/v": 380,
	"pirca_linde/c": 140,
	"escalon/s": 40,
	"rocas/r": 90,
	"rocas/g": 40,
	"penon/c": 400,
	"apu/a": 600,
}
## Scenery nodes the kit builds (SectorBuilder and SectorDressing).
const KIT_NODES: Array[String] = [
	"Terrace", "Boundary", "Stairs", "Houses", "PathEdge", "Rocks", "Crag"
]


func test_every_piece_uses_only_palette_colours() -> void:
	for file: String in VARIANTS:
		var scene: PackedScene = load(BlenderKit.PATH % file) as PackedScene
		assert_object(scene).override_failure_message(file).is_not_null()
		assert_array(Array(KitGlb.unknown_materials(scene, PALETTE))).is_empty()


func test_every_piece_keeps_its_variants() -> void:
	for file: String in VARIANTS:
		var names: PackedStringArray = KitGlb.variants(load(BlenderKit.PATH % file))
		for wanted: String in VARIANTS[file]:
			assert_bool(names.has(wanted)).override_failure_message(file + " " + wanted).is_true()


func test_every_variant_keeps_its_budget() -> void:
	for file: String in VARIANTS:
		for variant: String in VARIANTS[file]:
			var limit: int = BUDGETS["%s/%s" % [file, variant.left(1)]]
			var tris: int = _triangles(BlenderKit.piece(file, variant, PALETTE))
			assert_int(tris).override_failure_message("%s %s: %d" % [file, variant, tris])
			assert_int(tris).is_greater(0).is_less_equal(limit)


func test_terrace_wall_fills_the_code_walls_frame() -> void:
	var box: AABB = BlenderKit.terrace_wall(9.0, 1.6, 1.0, 3, PALETTE).get_aabb()
	assert_float(box.position.x).is_equal_approx(0.0, 0.05)
	assert_float(box.end.x).is_equal_approx(9.0, 0.05)
	assert_float(box.position.y).is_equal_approx(0.0, 0.03)
	assert_float(box.end.y).is_between(1.55, 1.8)
	# Front at thickness / 2, plus the coping's jut.
	assert_float(box.end.z).is_between(0.5, 0.65)
	var taller: AABB = BlenderKit.terrace_wall(4.0, 2.4, 1.2, 3, PALETTE).get_aabb()
	assert_float(taller.end.y).is_between(2.3, 2.7)
	assert_float(taller.end.z).is_between(0.6, 0.8)


func test_boundary_wall_stacks_to_its_height_with_the_cap_on_top() -> void:
	for height: float in [1.1, 2.6]:
		var box: AABB = BlenderKit.boundary_wall(7.0, height, 5, PALETTE).get_aabb()
		assert_float(box.position.x).is_equal_approx(0.0, 0.15)
		assert_float(box.end.x).is_equal_approx(7.0, 0.15)
		assert_float(box.end.y).is_between(height - 0.15, height + 0.15)
		assert_float(box.get_center().z).is_equal_approx(0.0, 0.05)
		assert_float(box.size.z).is_between(0.45, 0.6)


func test_stairs_climb_like_the_code_stairs() -> void:
	var code: AABB = KitWalls.stairs(1.6, 1.8, 0.2, 0.3, 3, PALETTE).get_aabb()
	var blender: AABB = BlenderKit.stairs(1.6, 1.8, 0.2, 0.3, 3, PALETTE).get_aabb()
	assert_float(blender.end.y).is_equal_approx(code.end.y, 0.05)
	assert_float(blender.end.z).is_equal_approx(code.end.z, 0.05)
	assert_float(blender.size.x).is_equal_approx(code.size.x, 0.05)


func test_open_houses_are_the_ichu_house_and_the_others_stay_in_code() -> void:
	var size := Vector3(4.5, 2.2, 3.6)
	var house: ArrayMesh = BlenderKit.house(size, 1, PALETTE)
	assert_int(_triangles(house)).is_equal(_triangles(BlenderKit.piece("casa_ichu", "", PALETTE)))
	var closed: ArrayMesh = BlenderKit.house(size, 1, PALETTE, true)
	assert_int(_triangles(closed)).is_equal(_triangles(KitBuildings.house(size, 1, PALETTE, true)))


func test_rocks_and_crag_are_about_the_code_pieces_size() -> void:
	for size: int in 3:
		var code: AABB = KitBuildings.loose_rock(size, 90, PALETTE).get_aabb()
		var blender: AABB = BlenderKit.loose_rock(size, 90, PALETTE).get_aabb()
		assert_float(blender.size.y / code.size.y).is_between(0.7, 1.3)
		assert_float(blender.size.x / code.size.x).is_between(0.7, 1.3)
	var crag: AABB = BlenderKit.crag(6.0, 1, PALETTE).get_aabb()
	assert_float(crag.size.y).is_between(5.0, 6.5)


func test_apus_are_normalised_like_the_code_mountain() -> void:
	var box: AABB = BlenderKit.mountain(4, PALETTE).get_aabb()
	assert_float(box.position.y).is_equal_approx(0.0, 0.01)
	assert_float(box.end.y).is_equal_approx(1.0, 0.03)
	assert_float(box.size.x).is_between(1.6, 2.6)
	# A new mesh each time: the backdrop bakes the sun into its colours.
	assert_object(BlenderKit.mountain(4, PALETTE)).is_not_same(BlenderKit.mountain(4, PALETTE))


func test_only_carmenca_has_the_target_art() -> void:
	for path: String in DirAccess.get_files_at("res://resources/levels"):
		if not path.ends_with("_layout.tres"):
			continue
		var layout := load("res://resources/levels/" + path) as SectorLayout
		if layout == null:
			continue
		assert_bool(layout.target_art).override_failure_message(path).is_equal(
			path == "carmenca_layout.tres"
		)


func test_carmencas_scenery_costs_fewer_triangles_than_with_the_code_kit() -> void:
	var target: SectorLayout = load(CARMENCA) as SectorLayout
	var code: SectorLayout = target.duplicate() as SectorLayout
	code.target_art = false
	var with_blender: int = _kit_triangles(auto_free(SectorBuilder.build(target, PALETTE)))
	var with_code: int = _kit_triangles(auto_free(SectorBuilder.build(code, PALETTE)))
	assert_int(with_blender).is_greater(0).is_less_equal(with_code)


func test_carmencas_apus_come_from_the_blender_kit() -> void:
	var layout: SectorLayout = load(CARMENCA) as SectorLayout
	var backdrop: BackdropLayout = load(BACKDROP) as BackdropLayout
	var root: Node3D = auto_free(BackdropBuilder.build(backdrop, layout, PALETTE, Vector3.ZERO))
	var apu := root.get_node("Apu0") as MeshInstance3D
	var ours: int = _triangles(BlenderKit.piece("apu", "a0", PALETTE))
	assert_int(_triangles(apu.mesh)).is_equal(ours)


func _kit_triangles(sector: Node3D) -> int:
	var total: int = 0
	for node: Node in sector.find_children("*", "GeometryInstance3D", true, false):
		var key: String = String(node.name).rstrip("0123456789_")
		if not KIT_NODES.has(key):
			continue
		if node is MeshInstance3D:
			total += _triangles((node as MeshInstance3D).mesh)
		elif node is MultiMeshInstance3D:
			var mm: MultiMesh = (node as MultiMeshInstance3D).multimesh
			total += _triangles(mm.mesh) * mm.instance_count
	return total


func _triangles(mesh: Mesh) -> int:
	var am := mesh as ArrayMesh
	if am == null or am.get_surface_count() == 0:
		return 0
	var n: int = am.surface_get_array_index_len(0)
	return (n if n > 0 else am.surface_get_array_len(0)) / 3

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
	"casa_grande": ["g0", "g1"],
	"casa_piedra": ["normal", "grande"],
	"casa_lejana": ["l0", "l1", "l2"],
	"puerta_tapiada": ["p0", "p1", "p2"],
	"jamba": ["j0", "j1", "j2"],
	"orilla": ["o0", "o1", "o2"],
	"objetos": ["fogon", "olla0", "olla1", "fardo0", "fardo1", "cesto", "asiento0", "asiento1"],
	"adoratorio": ["piedra", "cerco", "ofrendas"],
	"canto": ["s0", "s1", "b0", "b1", "b2", "c0", "c1", "c2"],
	"canto_rodado": ["p0", "p1", "p2"],
	"arboles": ["a0", "a1", "a2", "a0l", "a1l", "a2l", "q0", "q1", "q2", "q0l", "q1l", "q2l"],
}
## Triangles allowed per variant prefix (the code piece's cost in brackets):
## a 2 m terrace module (263), a 2 m x 1 m boundary module plus its cap (696), a step
## (27), a rock (90), the pebble (90), the crag (270) and an apu (55, seen far bigger).
## F13 task 4: the houses keep to the style guide's 3 000 (1 100-1 400 in code), a far house
## (66), the stones in a door, a gate post (48) and a bank's stones (90).
const BUDGETS: Dictionary[String, int] = {
	"pirca_terraza/v": 263,
	"pirca_linde/v": 380,
	# Rounded field stones, not split ones (DECISIONS/0030).
	"pirca_linde/c": 300,
	"escalon/s": 40,
	"rocas/r": 90,
	"rocas/g": 40,
	"penon/c": 400,
	# Ten of them in the horizon: under 50 000 triangles in all (DECISIONS/0027).
	"apu/a": 4800,
	"casa_grande/g": 3000,
	"casa_piedra/n": 3000,
	"casa_piedra/g": 3000,
	"casa_lejana/l": 110,
	"puerta_tapiada/p": 260,
	"jamba/j": 400,
	"orilla/o": 90,
	# The bundles are soft (DECISIONS/0030); the prologue has 22.
	"objetos/f": 1350,
	# Round pots and a woven basket, without facets (F15); a level has a couple of dozen.
	"objetos/o": 1400,
	"objetos/c": 1400,
	"objetos/a": 1400,
	"adoratorio/p": 400,
	"adoratorio/c": 1500,
	"adoratorio/o": 400,
	# F15, wild ground: worn stones and crags, and trees with a simple one for afar.
	"canto/s": 80,
	"canto_rodado/p": 80,
	"canto/b": 320,
	"canto/c": 1500,
	"arboles/a": 3700,
	"arboles/q": 3100,
}
## The two house sizes of the layouts.
const SMALL: Vector3 = Vector3(4.5, 2.2, 3.6)
const BIG: Vector3 = Vector3(7.0, 2.6, 4.2)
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


func test_a_boundary_wall_shows_its_stones_on_both_sides() -> void:
	# F13: the back's stones were inside out, so that side was a bare dark wall.
	var wall: ArrayMesh = BlenderKit.boundary_wall(4.0, 1.18, 5, PALETTE)
	var front: int = _facing(wall, 1.0)
	var back: int = _facing(wall, -1.0)
	assert_int(front).is_greater(200)
	assert_int(back).is_greater(200)


func test_merging_blender_and_code_pieces_keeps_both() -> void:
	# F13: the hub lost its water and the stone of the square to this.
	var code: ArrayMesh = KitBuildings.standing_huaca(1, PALETTE)
	var blender: ArrayMesh = BlenderKit.wall_end(1.7, 0.75, 1, PALETTE)
	for order: Array in [[code, blender], [blender, code]]:
		var parts: Array[Array] = [
			[order[0], Transform3D.IDENTITY], [order[1], Transform3D.IDENTITY]
		]
		assert_int(_triangles(KitWalls.merge(parts))).is_equal(
			_triangles(code) + _triangles(blender)
		)


func test_stairs_climb_like_the_code_stairs() -> void:
	var code: AABB = KitWalls.stairs(1.6, 1.8, 0.2, 0.3, 3, PALETTE).get_aabb()
	var blender: AABB = BlenderKit.stairs(1.6, 1.8, 0.2, 0.3, 3, PALETTE).get_aabb()
	assert_float(blender.end.y).is_equal_approx(code.end.y, 0.05)
	assert_float(blender.end.z).is_equal_approx(code.end.z, 0.05)
	assert_float(blender.size.x).is_equal_approx(code.size.x, 0.05)


func test_every_house_stands_on_the_code_houses_lot() -> void:
	for size: Vector3 in [SMALL, BIG]:
		for stone: bool in [false, true]:
			var box: AABB = BlenderKit.house(size, 1, PALETTE, false, stone).get_aabb()
			var code: AABB = KitBuildings.house(size, 1, PALETTE, false, stone).get_aabb()
			var label: String = "%s stone %s" % [size, stone]
			assert_float(box.position.y).override_failure_message(label).is_equal_approx(0.0, 0.05)
			assert_float(box.get_center().x).override_failure_message(label).is_equal_approx(0, 0.1)
			assert_float(box.size.x - code.size.x).override_failure_message(label).is_between(
				-0.3, 0.7
			)
			assert_float(box.size.y - code.size.y).override_failure_message(label).is_between(
				-0.3, 0.7
			)


func test_a_closed_house_has_stones_in_its_door_and_an_open_one_does_not() -> void:
	for size: Vector3 in [SMALL, BIG]:
		var open: ArrayMesh = BlenderKit.house(size, 1, PALETTE)
		var closed: ArrayMesh = BlenderKit.house(size, 1, PALETTE, true)
		assert_int(_in_doorway(open, size)).override_failure_message(str(size)).is_equal(0)
		assert_int(_in_doorway(closed, size)).override_failure_message(str(size)).is_greater(50)


## F14 task 7: the door reads as an opening also with the front in shadow.
func test_what_shows_through_the_door_is_darker_than_the_front() -> void:
	for size: Vector3 in [SMALL, BIG]:
		for stone: bool in [false, true]:
			var faces: Array = _towards_the_door(BlenderKit.house(size, 1, PALETTE, false, stone))
			var label: String = "%s stone %s" % [size, stone]
			assert_float(faces[0]).override_failure_message(label).is_greater(0.0)
			assert_float(faces[1]).override_failure_message(label).is_less(
				PALETTE.stone_dark.get_luminance()
			)


func test_the_far_house_keeps_the_outline_and_costs_little() -> void:
	var near: AABB = BlenderKit.house(SMALL, 1, PALETTE).get_aabb()
	var far: AABB = BlenderKit.far_house(SMALL, 1, PALETTE).get_aabb()
	assert_float(far.size.x).is_equal_approx(near.size.x, 0.5)
	assert_float(far.size.y).is_equal_approx(near.size.y, 0.4)
	assert_float(far.size.z).is_equal_approx(near.size.z, 0.4)


func test_a_gate_post_reaches_its_height_and_covers_the_walls_end() -> void:
	for height: float in [1.7, 2.2]:
		var box: AABB = BlenderKit.wall_end(height, 0.75, 2, PALETTE).get_aabb()
		assert_float(box.end.y).is_equal_approx(height, 0.08)
		assert_float(box.position.y).is_equal_approx(0.0, 0.05)
		# Thicker than the 0.5 m boundary wall it ends, and inside its 0.8 m collider.
		assert_float(box.size.z).is_between(0.75, 0.95)
		assert_float(box.size.x).is_between(0.55, 0.8)


func test_props_are_small_and_on_the_ground_like_the_code_ones() -> void:
	for kind: int in KitProps.Kind.size():
		var label: String = KitProps.Kind.keys()[kind]
		for seed: int in 4:
			var box: AABB = BlenderKit.prop(kind as KitProps.Kind, seed, PALETTE).get_aabb()
			assert_float(box.position.y).override_failure_message(label).is_between(-0.1, 0.02)
			assert_float(box.end.y).override_failure_message(label).is_between(0.05, 0.6)
			var wide: float = maxf(box.size.x, box.size.z)
			assert_float(wide).override_failure_message(label).is_between(0.3, 1.2)


func test_the_shrine_leaves_its_opening_free_and_its_stone_fills_its_collider() -> void:
	# SectorTown's collider for the rock is 1.4 m wide and 3 m high.
	var stone: AABB = BlenderKit.piece("adoratorio", "piedra", PALETTE).get_aabb()
	assert_float(stone.end.y).is_between(2.8, 3.2)
	assert_float(stone.end.x).is_between(0.5, 0.85)
	assert_float(stone.position.x).is_between(-1.35, -0.7)
	# The ring opens to +Z, as SectorTown's colliders do.
	var ring: ArrayMesh = BlenderKit.piece("adoratorio", "cerco", PALETTE)
	for v: Vector3 in ring.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
		assert_bool(v.z > 0.0 and absf(v.x) < 0.7).is_false()
		assert_float(Vector2(v.x, v.z).length()).is_between(2.1, 3.05)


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


## F12: Carmenca. F13: the hub. F14: the prologue, Susurpuquio and the four missions.
func test_every_level_has_the_target_art() -> void:
	for path: String in DirAccess.get_files_at("res://resources/levels"):
		if not path.ends_with("_layout.tres"):
			continue
		var layout := load("res://resources/levels/" + path) as SectorLayout
		if layout == null:
			continue
		assert_bool(layout.target_art).override_failure_message(path).is_true()


func test_carmencas_scenery_costs_fewer_triangles_than_with_the_code_kit() -> void:
	var target: SectorLayout = (load(CARMENCA) as SectorLayout).duplicate() as SectorLayout
	# The worn stones are neither kit's, and have a budget of their own (test_sector_contact).
	target.worn_stones = false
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


## What a ray through the door meets, at three heights: the nearest distance and the
## lightest luminance.
func _towards_the_door(mesh: ArrayMesh) -> Array:
	var nearest: float = INF
	var lightest: float = 0.0
	for height: float in [0.3, 0.9, 1.4]:
		var from := Vector3(0.1, height, 8.0)
		var best: float = INF
		var colour := Color.WHITE
		for s: int in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var c: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
			var index: PackedInt32Array = PackedInt32Array()
			if arrays[Mesh.ARRAY_INDEX] != null:
				index = arrays[Mesh.ARRAY_INDEX]
			var count: int = index.size() if index.size() > 0 else v.size()
			for i: int in range(0, count, 3):
				var a: int = index[i] if index.size() > 0 else i
				var b: int = index[i + 1] if index.size() > 0 else i + 1
				var d: int = index[i + 2] if index.size() > 0 else i + 2
				var hit: Variant = Geometry3D.ray_intersects_triangle(
					from, Vector3.FORWARD, v[a], v[b], v[d]
				)
				if hit != null and from.distance_to(hit as Vector3) < best:
					best = from.distance_to(hit as Vector3)
					colour = c[a]
		nearest = minf(nearest, best)
		lightest = maxf(lightest, colour.get_luminance())
	return [nearest, lightest]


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


## Vertices of `mesh` in the opening of its door, between the jambs and off the floor.
func _in_doorway(mesh: ArrayMesh, size: Vector3) -> int:
	var count: int = 0
	for v: Vector3 in mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array:
		var inside: bool = absf(v.x) < 0.35 and v.y > 0.2 and v.y < 1.5
		if inside and v.z > size.z * 0.5 - 0.35 and v.z < size.z * 0.5 + 0.1:
			count += 1
	return count


## Triangles of `mesh` on the `side` (+1 or -1) half of Z whose front looks that way.
func _facing(mesh: ArrayMesh, side: float) -> int:
	var arrays: Array = mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var index: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var count: int = 0
	for i: int in range(0, index.size(), 3):
		var a: Vector3 = v[index[i]]
		# Godot's front faces wind clockwise.
		var normal: Vector3 = (v[index[i + 2]] - a).cross(v[index[i + 1]] - a).normalized()
		if a.z * side > 0.1 and normal.z * side > 0.3:
			count += 1
	return count


func _triangles(mesh: Mesh) -> int:
	var am := mesh as ArrayMesh
	if am == null or am.get_surface_count() == 0:
		return 0
	var n: int = am.surface_get_array_index_len(0)
	return (n if n > 0 else am.surface_get_array_len(0)) / 3

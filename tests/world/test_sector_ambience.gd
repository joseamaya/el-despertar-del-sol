extends GdUnitTestSuite
## A sector with ambience (F15): the gorge of the prisoners has wind, natural ground, clouds
## and dust, with the same collisions as before; a level without the resource is untouched.

const GORGE: String = "res://scenes/levels/mision_presos.tscn"
const VALLEY: String = "res://scenes/levels/mision_provisiones.tscn"
const LEVELS: PackedStringArray = [
	"prologo",
	"carmenca",
	"centro",
	"mision_provisiones",
	"mision_presos",
	"mision_disputa",
	"mision_combate",
	"susurpuquio",
]
const LAYOUT: SectorLayout = preload("res://resources/levels/presos_layout.tres")
const PALETTE: PaletteTuning = preload("res://resources/style/palette_quebrada.tres")


func _level(path: String) -> SectorLevel:
	var runner: GdUnitSceneRunner = scene_runner(path)
	await runner.simulate_frames(2)
	return runner.find_child("SectorLevel") as SectorLevel


func _shader_of(node: Node) -> String:
	var mat := (node as GeometryInstance3D).material_override as ShaderMaterial
	return mat.shader.resource_path.get_file().get_basename() if mat != null else ""


func test_the_gorge_has_wind_ground_clouds_and_dust() -> void:
	var level: SectorLevel = await _level(GORGE)
	assert_object(level.ambience).is_not_null()
	var grounds: int = 0
	for node: Node in level.sector.get_children():
		if node is MeshInstance3D and String(node.name).begins_with("Ground"):
			assert_str(_shader_of(node)).is_equal("ground_natural")
			grounds += 1
	assert_int(grounds).is_equal(3)
	assert_str(_shader_of(level.sector.get_node(^"Path"))).is_equal("path_natural")
	for node: Node in level.sector.get_node(^"Vegetation").get_children():
		assert_str(_shader_of(node)).is_equal("plant_wind")
	assert_str(_shader_of(level.sector.get_node(^"Clouds"))).is_equal("cloud_dome")
	assert_object(level.sector.get_node_or_null(^"WindMotes")).is_not_null()
	assert_object(level.player.get_node_or_null(^"FootDust")).is_not_null()


func test_a_level_without_ambience_keeps_its_look() -> void:
	var root: Node = auto_free((load(GORGE) as PackedScene).instantiate())
	var level := root.find_child("SectorLevel") as SectorLevel
	level.ambience = null
	add_child(root)
	await get_tree().process_frame
	assert_object(level.sector.get_node_or_null(^"Clouds")).is_null()
	assert_object(level.player.get_node_or_null(^"FootDust")).is_null()
	var path := level.sector.get_node(^"Path") as MeshInstance3D
	assert_object(path.material_override).is_same(SurfaceKind.material())


func test_every_level_of_the_chapter_has_its_own_ambience() -> void:
	var seen: Array[String] = []
	for level_name: String in LEVELS:
		var root: Node = auto_free(
			(load("res://scenes/levels/%s.tscn" % level_name) as PackedScene).instantiate()
		)
		var ambience: AmbienceTuning = (root.find_child("SectorLevel") as SectorLevel).ambience
		assert_object(ambience).override_failure_message(level_name).is_not_null()
		assert_array(seen).not_contains([ambience.resource_path])
		seen.append(ambience.resource_path)


func test_the_valley_has_running_water_and_maize_in_the_wind() -> void:
	var level: SectorLevel = await _level(VALLEY)
	assert_str(_shader_of(level.sector.get_node(^"StreamWater"))).is_equal("water_stream")
	for i: int in level.layout.fields.size():
		assert_str(_shader_of(level.sector.get_node("Maize%d" % i))).is_equal("plant_wind")


func test_a_llama_wears_its_own_wool() -> void:
	var mesh: ArrayMesh = SectorAmbience.llama(Color.RED, Color.BLUE, PALETTE)
	var colours: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_bool(colours.has(Color.RED)).is_true()
	assert_bool(colours.has(Color.BLUE)).is_true()
	assert_bool(colours.has(KitGlb.MISSING)).is_false()
	var box: AABB = mesh.get_aabb()
	assert_float(box.position.y).is_between(-0.05, 0.05)
	assert_float(box.end.y).is_between(1.7, 2.1)
	# The head looks to +Z, where LlamaPen turns them to walk.
	assert_float(box.end.z).is_greater(-box.position.z)


func test_ambience_adds_and_moves_no_collision() -> void:
	var sector: Node3D = auto_free(SectorBuilder.build(LAYOUT, PALETTE))
	var before: Array[Transform3D] = _shapes(sector)
	SectorAmbience.apply(sector, LAYOUT, PALETTE, AmbienceTuning.new())
	assert_array(_shapes(sector)).is_equal(before)
	assert_int(before.size()).is_greater(5)


func _shapes(sector: Node3D) -> Array[Transform3D]:
	var out: Array[Transform3D] = []
	for node: Node in sector.find_children("*", "CollisionShape3D", true, false):
		var shape := node as CollisionShape3D
		out.append((shape.get_parent() as Node3D).transform * shape.transform)
	return out


func test_the_ribbon_covers_the_path_and_its_margin() -> void:
	var half: float = LAYOUT.path_width * 0.5 + SectorAmbience.PATH_MARGIN
	var box: AABB = AmbienceRibbons.path(LAYOUT, half, Color.WHITE).get_aabb()
	assert_float(box.position.z).is_less_equal(-103.0)
	assert_float(box.end.z).is_greater_equal(127.0)
	assert_float(box.size.x).is_greater(half * 2.0)


func test_the_path_faces_the_slope_it_climbs() -> void:
	# Upright normals left Carmenca's path black under the low sun.
	var carmenca := load("res://resources/levels/carmenca_layout.tres") as SectorLayout
	var mesh: ArrayMesh = AmbienceRibbons.path(carmenca, 1.5, Color.WHITE)
	var data: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var tilted: int = 0
	for t: int in range(0, verts.size(), 3):
		var face: Vector3 = (verts[t + 1] - verts[t]).cross(verts[t + 2] - verts[t]).normalized()
		assert_float(absf(face.dot(normals[t]))).is_greater(0.97)
		assert_float(normals[t].y).is_greater(0.0)
		tilted += 1 if normals[t].y < 0.999 else 0
	assert_int(tilted).is_greater(20)


func test_blender_plants_use_palette_colours_and_stay_cheap() -> void:
	var scene := load(SectorAmbience.PLANTS) as PackedScene
	assert_array(KitGlb.unknown_materials(scene, PALETTE)).is_empty()
	var names: PackedStringArray = KitGlb.variants(scene)
	for kind: String in ["i", "s", "m"]:
		for v: int in SectorVegetation.VARIANTS:
			assert_bool(names.has(kind + str(v))).is_true()
	for variant: String in names:
		var mesh: ArrayMesh = KitGlb.mesh_from(scene, PALETTE, variant)
		@warning_ignore("integer_division")
		assert_int(mesh.surface_get_array_index_len(0) / 3).is_less_equal(80)
		assert_float(mesh.get_aabb().position.y).is_between(-0.15, 0.05)


func test_dust_only_from_someone_running_on_the_ground() -> void:
	assert_bool(FootDust.wants_dust(5.0, true, 3.0)).is_true()
	assert_bool(FootDust.wants_dust(1.5, true, 3.0)).is_false()
	assert_bool(FootDust.wants_dust(7.0, false, 3.0)).is_false()


func test_wind_is_a_direction_on_the_ground() -> void:
	var tuning := AmbienceTuning.new()
	tuning.wind_deg = 90.0
	assert_vector(tuning.wind()).is_equal_approx(Vector2(0, 1), Vector2.ONE * 0.001)


func test_only_the_free_ends_of_a_path_are_rounded() -> void:
	var l := SectorLayout.new()
	l.path = PackedVector2Array([Vector2(0, 0), Vector2(0, 20)])
	var branch := PackedVector2Array([Vector2(0, 10), Vector2(15, 10)])
	l.roads = [branch]
	assert_bool(AmbienceRibbons.is_free_end(l, l.path, 0, 1.5)).is_true()
	assert_bool(AmbienceRibbons.is_free_end(l, l.path, 1, 1.5)).is_true()
	assert_bool(AmbienceRibbons.is_free_end(l, branch, 0, 1.5)).is_false()
	assert_bool(AmbienceRibbons.is_free_end(l, branch, 1, 1.5)).is_true()


func test_the_ribbon_measures_its_way_to_the_end() -> void:
	var data: Array = AmbienceRibbons.path(LAYOUT, 1.5, Color.WHITE).surface_get_arrays(0)
	var uvs: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
	var least: float = INF
	var most: float = 0.0
	for uv: Vector2 in uvs:
		least = minf(least, uv.y)
		most = maxf(most, uv.y)
	assert_float(least).is_equal_approx(0.0, 0.001)
	assert_float(most).is_greater(20.0)


## The puffs stand on the ground: centred on it, it cut them in a straight line (F15).
func test_the_dust_stands_on_the_ground() -> void:
	var quad: QuadMesh = FootDust._puff(PaletteTuning.new())
	assert_float(quad.center_offset.y - quad.size.y * 0.5).is_greater(-0.1)

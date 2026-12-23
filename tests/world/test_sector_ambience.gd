extends GdUnitTestSuite
## A sector with ambience (F15): the gorge of the prisoners has wind, natural ground, clouds
## and dust, with the same collisions as before; a level without the resource is untouched.

const GORGE: String = "res://scenes/levels/mision_presos.tscn"
const PLAIN: String = "res://scenes/levels/mision_provisiones.tscn"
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
	assert_str(_shader_of(level.sector.get_node(^"Path"))).is_equal("ground_natural")
	for node: Node in level.sector.get_node(^"Vegetation").get_children():
		assert_str(_shader_of(node)).is_equal("plant_wind")
	assert_str(_shader_of(level.sector.get_node(^"Clouds"))).is_equal("cloud_dome")
	assert_object(level.sector.get_node_or_null(^"WindMotes")).is_not_null()
	assert_object(level.player.get_node_or_null(^"FootDust")).is_not_null()


func test_a_level_without_ambience_keeps_its_look() -> void:
	var level: SectorLevel = await _level(PLAIN)
	assert_object(level.ambience).is_null()
	assert_object(level.sector.get_node_or_null(^"Clouds")).is_null()
	assert_object(level.player.get_node_or_null(^"FootDust")).is_null()
	var path := level.sector.get_node(^"Path") as MeshInstance3D
	assert_object(path.material_override).is_instanceof(StandardMaterial3D)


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
	var box: AABB = SectorAmbience.ribbon(LAYOUT, half, Color.WHITE).get_aabb()
	assert_float(box.position.z).is_less_equal(-103.0)
	assert_float(box.end.z).is_greater_equal(127.0)
	assert_float(box.size.x).is_greater(half * 2.0)


func test_blender_plants_use_palette_colours_and_stay_cheap() -> void:
	var scene := load(SectorAmbience.PLANTS) as PackedScene
	assert_array(KitGlb.unknown_materials(scene, PALETTE)).is_empty()
	var names: PackedStringArray = KitGlb.variants(scene)
	for kind: String in ["i", "s"]:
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

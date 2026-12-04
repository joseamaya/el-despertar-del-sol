extends GdUnitTestSuite
## Each mission, a place of its own (F11, `docs/fases/F11-identidad-lugares.md`). The ayllu
## of the valley (mission A) has maize fields and no terraces; every mission has its own
## light, and only the slope above Cusco keeps the city in its backdrop.

const MISSION_A: String = "res://scenes/levels/mision_provisiones.tscn"
const LAYOUT_A: String = "res://resources/levels/provisiones_layout.tres"
const MISSIONS: Array[String] = [
	"res://scenes/levels/mision_provisiones.tscn",
	"res://scenes/levels/mision_presos.tscn",
	"res://scenes/levels/mision_disputa.tscn",
	"res://scenes/levels/mision_combate.tscn",
]
const CARMENCA: String = "res://scenes/levels/carmenca.tscn"


func test_the_valley_has_fields_and_no_terraces() -> void:
	var layout := load(LAYOUT_A) as SectorLayout
	assert_int(layout.terrace_steps().size()).is_equal(0)
	assert_int(layout.fields.size()).is_greater_equal(4)
	assert_int(layout.streams.size()).is_equal(1)


func test_fields_keep_off_the_path_houses_and_fights() -> void:
	var layout := load(LAYOUT_A) as SectorLayout
	for f: Vector4 in layout.fields:
		for xz: Vector2 in SectorFields.plants(f):
			assert_float(layout.distance_to_path(xz)).is_greater(layout.path_width * 0.5 + 1.0)
			assert_float(layout.distance_to_stream(xz)).is_greater(layout.stream_width)
			for h: Vector3 in layout.houses:
				assert_float(xz.distance_to(Vector2(h.x, h.y))).is_greater(4.0)
			for e: Vector3 in layout.encounters:
				assert_float(xz.distance_to(Vector2(e.x, e.y))).is_greater(e.z)


func test_plants_stand_in_rows_inside_their_field() -> void:
	var f := Vector4(10.0, 20.0, 9.0, 6.0)
	var plants: PackedVector2Array = SectorFields.plants(f)
	assert_int(plants.size()).is_equal(int(9.0 / SectorFields.ROW) * int(6.0 / SectorFields.PLANT))
	for xz: Vector2 in plants:
		assert_float(absf(xz.x - f.x)).is_less_equal(f.z * 0.5)
		assert_float(absf(xz.y - f.y)).is_less_equal(f.w * 0.5)


func test_no_ichu_or_rock_in_the_fields() -> void:
	var layout := load(LAYOUT_A) as SectorLayout
	for c: Dictionary in SectorVegetation.placements(layout):
		for xf: Transform3D in c["ichu"]:
			assert_bool(layout.in_field(Vector2(xf.origin.x, xf.origin.z))).is_false()
	for by_size: Array in SectorDressing.rock_placements(layout):
		for xf: Transform3D in by_size:
			assert_bool(layout.in_field(Vector2(xf.origin.x, xf.origin.z))).is_false()


func test_the_level_builds_its_fields_cheaply() -> void:
	var runner: GdUnitSceneRunner = scene_runner(MISSION_A)
	await runner.simulate_frames(2)
	var level := runner.find_child("SectorLevel") as SectorLevel
	for i: int in level.layout.fields.size():
		assert_object(level.sector.find_child("FieldSoil%d" % i, true, false)).is_not_null()
		var maize := level.sector.find_child("Maize%d" % i, true, false) as MultiMeshInstance3D
		assert_object(maize).is_not_null()
		assert_int(maize.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert_float(maize.visibility_range_end).is_greater(0.0)
		# No collision: Cusi and the Chancas walk through the maize.
		assert_int(maize.find_children("*", "CollisionObject3D").size()).is_equal(0)


func test_each_mission_has_its_own_light() -> void:
	var carmenca := (load(CARMENCA) as PackedScene).instantiate()
	var dawn: PaletteTuning = (carmenca.get_node(^"SectorLevel") as SectorLevel).palette
	carmenca.free()
	var seen: Array[PaletteTuning] = []
	for path: String in MISSIONS:
		var scene := (load(path) as PackedScene).instantiate()
		var level := scene.get_node(^"SectorLevel") as SectorLevel
		assert_object(level.palette).override_failure_message(path).is_not_same(dawn)
		assert_array(seen).override_failure_message(path).not_contains([level.palette])
		seen.append(level.palette)
		# As cheap as Carmenca's light: its shadow cascades (four cost ~70k primitives more).
		assert_int(level.palette.shadow_splits).override_failure_message(path).is_less_equal(
			dawn.shadow_splits
		)
		# Only the slope above Cusco sees the city.
		var city: bool = level.backdrop != null and level.backdrop.houses > 0
		assert_bool(city).override_failure_message(path).is_equal(path.ends_with("combate.tscn"))
		scene.free()

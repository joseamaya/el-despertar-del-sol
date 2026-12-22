extends GdUnitTestSuite
## LookPreset (F11 task 2): the tools can show a level with another palette, without its
## glow or without the spring's light, and the loaded palette is never changed.

const SCENE: String = "res://scenes/tests/night_test.tscn"
const PALETTE: String = "res://resources/style/palette_noche_cerrada.tres"


func _level() -> Node:
	return auto_free((load(SCENE) as PackedScene).instantiate()) as Node


func test_another_palette_and_no_glow() -> void:
	var scene: Node = _level()
	LookPreset.apply(scene, PackedStringArray(["--palette=%s" % PALETTE, "--no-glow"]))
	var level := scene.find_child("SectorLevel", true, false) as SectorLevel
	var loaded := load(PALETTE) as PaletteTuning
	assert_object(level.palette).is_not_same(loaded)
	assert_float(level.palette.sky_energy).is_equal(loaded.sky_energy)
	assert_bool(level.palette.glow_enabled).is_false()
	assert_bool(loaded.glow_enabled).is_true()


func test_no_local_light() -> void:
	var scene: Node = _level()
	var probe := scene.find_child("NightProbe", true, false) as NightProbe
	assert_bool(probe.local_light).is_true()
	LookPreset.apply(scene, PackedStringArray(["--no-local-light"]))
	assert_bool(probe.local_light).is_false()


func test_without_flags_nothing_changes() -> void:
	var scene: Node = _level()
	var level := scene.find_child("SectorLevel", true, false) as SectorLevel
	var before: PaletteTuning = level.palette
	LookPreset.apply(scene, PackedStringArray())
	assert_object(level.palette).is_same(before)


func test_target_art_shows_the_blender_kit_without_touching_the_layout() -> void:
	var path: String = "res://scenes/levels/centro.tscn"
	var scene: Node = auto_free((load(path) as PackedScene).instantiate())
	var level := scene.find_child("SectorLevel", true, false) as SectorLevel
	var shared: SectorLayout = level.layout
	var before: bool = shared.target_art
	LookPreset.apply(scene, PackedStringArray(["--target-art"]))
	assert_bool(level.layout.target_art).is_true()
	assert_bool(shared.target_art).is_equal(before)


func test_code_art_shows_the_code_kit_without_touching_the_layout() -> void:
	var path: String = "res://scenes/levels/centro.tscn"
	var scene: Node = auto_free((load(path) as PackedScene).instantiate())
	var level := scene.find_child("SectorLevel", true, false) as SectorLevel
	var shared: SectorLayout = level.layout
	LookPreset.apply(scene, PackedStringArray(["--code-art"]))
	assert_bool(level.layout.target_art).is_false()
	assert_bool(shared.target_art).is_true()

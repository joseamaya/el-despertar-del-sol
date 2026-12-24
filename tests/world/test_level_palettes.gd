extends GdUnitTestSuite
## Every level names its own palette (F13): the levels inherit Carmenca's scene, so one
## that sets none takes Carmenca's light, and any change to it, without anyone noticing.

const LEVELS_DIR: String = "res://scenes/levels"
## The light the levels had before Carmenca's F12 dawn.
const SOFT_DAWN: String = "res://resources/style/palette_amanecer_suave.tres"
## The hub's own light, chosen by the developer (F13 task 6).
const HUB: String = "res://resources/style/palette_centro_lateral.tres"
const CHOSEN: Dictionary[String, String] = {
	"prologo": "prologo_primera_luz",
	"mision_provisiones": "provisiones_sol_alto",
	"mision_presos": "quebrada_en_sombra",
	"mision_disputa": "disputa_sol_poniente",
	"mision_combate": "combate_tensa",
	"susurpuquio": "susurpuquio_luna_de_frente",
}


## The palette set in the scene file itself, not the inherited one. Null when none is.
func _own_palette(path: String) -> PaletteTuning:
	var state: SceneState = (load(path) as PackedScene).get_state()
	for node: int in state.get_node_count():
		if state.get_node_name(node) != &"SectorLevel":
			continue
		for i: int in state.get_node_property_count(node):
			if state.get_node_property_name(node, i) == &"palette":
				return state.get_node_property_value(node, i) as PaletteTuning
	return null


func test_every_level_sets_its_own_palette() -> void:
	var checked: int = 0
	for file: String in DirAccess.get_files_at(LEVELS_DIR):
		if file.get_extension() != "tscn":
			continue
		var path: String = LEVELS_DIR.path_join(file)
		assert_object(_own_palette(path)).override_failure_message(path).is_not_null()
		checked += 1
	assert_int(checked).is_greater(0)


func test_the_placeholder_mission_keeps_the_soft_dawn() -> void:
	var p := _own_palette(LEVELS_DIR.path_join("mision_esbozo.tscn"))
	assert_str(p.resource_path).is_equal(SOFT_DAWN)
	assert_float(p.sunrise_deg).is_equal(0.0)


## The lights the developer chose (F15 task 8), graded and with a sun that stays still: a
## rising one costs some 25 FPS.
func test_the_other_levels_carry_their_chosen_light() -> void:
	for level: String in CHOSEN:
		var p := _own_palette(LEVELS_DIR.path_join(level + ".tscn"))
		var expected: String = "res://resources/style/palette_%s.tres" % CHOSEN[level]
		assert_str(p.resource_path).override_failure_message(level).is_equal(expected)
		assert_float(p.sunrise_deg).override_failure_message(level).is_equal(0.0)
		assert_float(p.fill_energy).override_failure_message(level).is_equal(0.0)
		assert_int(p.tonemapper).override_failure_message(level).is_not_equal(
			PaletteTuning.new().tonemapper
		)


## A rising sun redraws the sky's reflections every frame, and the hub is the heaviest level.
func test_the_hub_has_its_own_light_with_a_still_sun() -> void:
	var p := _own_palette(LEVELS_DIR.path_join("centro.tscn"))
	assert_str(p.resource_path).is_equal(HUB)
	assert_float(p.sunrise_deg).is_equal(0.0)
	assert_float(p.fill_energy).is_equal(0.0)

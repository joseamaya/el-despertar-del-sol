extends GdUnitTestSuite
## Every level names its own palette (F13): the levels inherit Carmenca's scene, so one
## that sets none takes Carmenca's light, and any change to it, without anyone noticing.

const LEVELS_DIR: String = "res://scenes/levels"
## The light the hub and the prologue had before Carmenca's F12 dawn.
const SOFT_DAWN: String = "res://resources/style/palette_amanecer_suave.tres"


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


func test_the_hub_and_the_prologue_keep_the_light_without_a_sunrise() -> void:
	for level: String in ["centro", "prologo", "mision_esbozo"]:
		var p := _own_palette(LEVELS_DIR.path_join(level + ".tscn"))
		assert_str(p.resource_path).override_failure_message(level).is_equal(SOFT_DAWN)
		assert_float(p.sunrise_deg).is_equal(0.0)

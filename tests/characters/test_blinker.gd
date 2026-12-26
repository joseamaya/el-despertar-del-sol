extends GdUnitTestSuite
## Blinking (F15): everyone made in Blender can shut their eyes, a blink opens them again, and
## the Chancas take turns at their three looks.

const MODEL: String = "res://assets/characters/stock/ual1_standard.glb"
const LOOKS: String = "res://resources/characters"
const WARRIOR: String = "res://scenes/enemies/chanca_warrior.tscn"


func test_everyone_can_shut_their_eyes() -> void:
	for file: String in ResourceLoader.list_directory(LOOKS):
		if not file.ends_with(".tres"):
			continue
		var look := load(LOOKS.path_join(file)) as CharacterLook
		var model := auto_free((load(MODEL) as PackedScene).instantiate()) as Node3D
		add_child(model)
		CharacterOutfit.apply(model, look)
		var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
		var skin := skeleton.get_node(CharacterGarments.SKIN_NODE) as MeshInstance3D
		(
			assert_int(skin.find_blend_shape_by_name(Blinker.SHAPE))
			. override_failure_message(file)
			. is_greater_equal(0)
		)
		assert_object(skeleton.get_node_or_null(CharacterGarments.BLINKER)).is_not_null()
		# Dressed again, still one.
		CharacterOutfit.apply(model, look)
		assert_int(skeleton.find_children("*", "Blinker", false, false).size()).is_equal(1)


func test_a_blink_shuts_the_eyes_and_opens_them() -> void:
	assert_float(Blinker.shut_at(0.0)).is_equal(0.0)
	assert_float(Blinker.shut_at(Blinker.LASTS * Blinker.SHUTTING)).is_equal_approx(1.0, 0.01)
	assert_float(Blinker.shut_at(Blinker.LASTS)).is_equal(0.0)


func test_the_chancas_take_turns_at_their_looks() -> void:
	var seen: Array[CharacterLook] = []
	for i: int in 3:
		var look: CharacterLook = _outfit(null).look
		assert_array(seen).not_contains([look])
		seen.append(look)


## The allies wear a warrior's body: they must not come out dressed as Chancas.
func test_an_ally_in_a_warriors_body_keeps_their_look() -> void:
	var ally := load(LOOKS.path_join("armed_comunero.tres")) as CharacterLook
	for i: int in 3:
		assert_object(_outfit(ally).look).is_same(ally)


## The outfit of a new warrior, with `look` instead of its own if given.
func _outfit(look: CharacterLook) -> CharacterOutfit:
	var warrior := auto_free((load(WARRIOR) as PackedScene).instantiate()) as Node
	var outfit := warrior.get_node("Outfit") as CharacterOutfit
	if look != null:
		outfit.look = look
	add_child(warrior)
	return outfit

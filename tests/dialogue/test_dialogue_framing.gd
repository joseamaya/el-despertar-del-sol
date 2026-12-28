extends GdUnitTestSuite
## The conversations are filmed (F15): the camera shows who speaks and comes back after.

const DISPUTA: String = "res://scenes/levels/mision_disputa.tscn"

var _runner: GdUnitSceneRunner
var _framing: DialogueFraming
var _dialogue: DialoguePlayer


func _load(path: String) -> void:
	_runner = scene_runner(path)
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	(_runner.find_child("SliceDirector") as SliceDirector).autostart = false
	_framing = _runner.find_child("DialogueFraming") as DialogueFraming
	_dialogue = _runner.find_child("DialoguePlayer") as DialoguePlayer


func _script(speakers: Array[StringName]) -> DialogueScript:
	var out := DialogueScript.new()
	for speaker: StringName in speakers:
		var line := DialogueLine.new()
		line.speaker = speaker
		line.text = &"LOADING"
		out.lines.append(line)
	return out


func test_each_line_shows_its_speaker_and_the_view_comes_back() -> void:
	_load(DISPUTA)
	(_runner.find_child("SliceDirector") as SliceDirector).flow = null
	await _runner.simulate_frames(5)
	_framing.view_focus.release()
	_dialogue.play(_script([&"NAME_COMUNERA", &"NAME_CUSI"]))
	assert_bool(_framing.is_framing()).is_true()
	var woman: Node3D = _framing.body_of(&"NAME_COMUNERA")
	assert_bool(_sees(woman)).is_true()
	_dialogue.advance()
	assert_bool(_sees(_framing.player)).is_true()
	_dialogue.advance()
	await _runner.simulate_frames(3)
	assert_bool(_framing.is_framing()).is_false()
	assert_bool(_framing.camera_rig.camera.current).is_true()


func test_someone_who_is_not_there_keeps_the_players_camera() -> void:
	_load(DISPUTA)
	await _runner.simulate_frames(5)
	# Hidden in this level.
	assert_object(_framing.body_of(&"NAME_VICAQUIRAO")).is_null()
	_dialogue.play(_script([&"NAME_VICAQUIRAO"]))
	assert_bool(_framing.is_framing()).is_false()


func test_a_step_that_shows_a_place_keeps_it() -> void:
	_load(DISPUTA)
	await _runner.simulate_frames(5)
	var woman: Node3D = _framing.body_of(&"NAME_COMUNERA")
	_framing.view_focus.focus(woman.global_position + Vector3(30, 0, 0))
	_dialogue.play(_script([&"NAME_COMUNERA"]))
	assert_bool(_framing.is_framing()).is_false()
	_framing.view_focus.focus(woman.global_position)
	_dialogue.play(_script([&"NAME_COMUNERA"]))
	assert_bool(_framing.is_framing()).is_true()


## Every name with lines in a level's story has a body there to film.
func test_the_cast_of_each_level_is_there() -> void:
	var casts: Dictionary = {
		"prologo": [&"NAME_VIRACOCHA", &"NAME_URCO", &"NAME_VICAQUIRAO"],
		"carmenca": [&"NAME_VICAQUIRAO", &"NAME_COMUNERO"],
		"centro":
		[
			&"NAME_VICAQUIRAO",
			&"NAME_APO_MAYTA",
			&"NAME_CURACA_VALLEY",
			&"NAME_CURACA_ROAD",
			&"NAME_CURACA_QUILESCACHIS"
		],
		"mision_disputa": [&"NAME_COMUNERA", &"NAME_ANCIANO"],
		"mision_provisiones": [&"NAME_COMUNERA", &"NAME_ANCIANO"],
	}
	for level: String in casts:
		_load("res://scenes/levels/%s.tscn" % level)
		# A crowd hides who is far from the camera, and the prologue's court waits far from the
		# start: nobody is hidden here, whatever the speed of the machine.
		for node: Node in _framing.cast:
			if node is SectorCrowd:
				node.set_physics_process(false)
		await _runner.simulate_frames(5)
		for speaker: StringName in casts[level] as Array:
			(
				assert_object(_framing.body_of(speaker))
				. override_failure_message("%s: %s" % [level, speaker])
				. is_not_null()
			)


func test_a_freed_prisoner_speaks() -> void:
	_load("res://scenes/levels/mision_presos.tscn")
	await _runner.simulate_frames(5)
	assert_object(_framing.body_of(&"NAME_PRISONER")).is_null()
	var party := _runner.find_child("EscortParty") as EscortParty
	party.members()[1].untie()
	assert_object(_framing.body_of(&"NAME_PRISONER")).is_same(party.members()[1])


func _sees(body: Node3D) -> bool:
	return _framing.camera().is_position_in_frustum(DialogueFraming.head_of(body))


## Soft behind the speaker only in the sample (DECISIONS/0030): the levels inherit
## Carmenca's scene, and it costs milliseconds.
func test_only_carmenca_softens_what_is_behind() -> void:
	for level: String in DirAccess.get_files_at("res://scenes/levels"):
		if level.get_extension() != "tscn" or level == "mision_esbozo.tscn":
			continue
		var scene := load("res://scenes/levels".path_join(level)) as PackedScene
		var root := auto_free(scene.instantiate()) as Node
		var framing := root.find_child("DialogueFraming", true, false) as DialogueFraming
		assert_bool(framing.tuning.blur > 0.0).override_failure_message(level).is_equal(
			level == "carmenca.tscn"
		)

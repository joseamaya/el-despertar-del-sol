extends GdUnitTestSuite
## The prologue (F8 tasks 8 and 11): its three lines are now the chapter's intro, played
## by the game shell before the level shows (F11, tests/ui/test_intro_screen.gd), so the
## level starts with the player and the objective of reaching the square, where the Inca is
## leaving.

const SCENE: String = "res://scenes/levels/prologo.tscn"


func test_it_starts_on_going_up_to_the_square() -> void:
	var runner := scene_runner(SCENE)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(5)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	# First the name of the place, for a few seconds.
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.WAIT)
	assert_bool((runner.find_child("SliceCaption") as SliceCaption).is_showing()).is_true()
	assert_str(tr(slice.flow.current().caption)).is_not_equal("CTX_PROLOGUE")
	await await_signal_on(slice, "step_completed", [slice.flow.current()], 8000)
	await runner.simulate_frames(2)
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.REACH)
	assert_str(String(slice.flow.current().marker)).is_equal("Viracocha")
	assert_bool((runner.find_child("SliceCaption") as SliceCaption).is_showing()).is_false()


## F11 task 3c, bridge P1: meeting him, Vicaquirao says where they are going before the
## prologue ends and Carmenca loads.
func test_vicaquirao_speaks_before_it_ends() -> void:
	var runner := scene_runner(SCENE)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(5)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	var level := runner.find_child("SectorLevel") as SectorLevel
	var stay: SliceStep = slice.sequence.steps[7]
	assert_str(String(stay.marker)).is_equal("Mentor")
	slice.flow.restore(7, [], &"Start")
	level.place_player_at(&"Mentor", Vector3(0.0, 0.0, -1.0))
	await runner.simulate_frames(5)
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.DIALOGUE)
	assert_bool(slice.is_finished()).is_false()
	var box := runner.find_child("DialogueBox") as DialogueBox
	assert_str(box.shown_text()).contains(tr(&"DLG_PROLOGUE_MEET"))


## The way up: Vicaquirao leads, the terraces are climbed on foot, and it ends looking back
## at the town, the view Carmenca opens with.
func test_vicaquirao_leads_up_to_the_look_at_the_town() -> void:
	var runner := scene_runner(SCENE)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(5)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	var level := runner.find_child("SectorLevel") as SectorLevel
	var guide := runner.find_child("Guia") as SectorCrowd
	assert_bool(guide.is_held()).is_true()
	assert_bool(guide.people.wait_in_view).is_true()
	slice.flow.restore(7, [], &"Start")
	level.place_player_at(&"Mentor", Vector3(0.0, 0.0, -1.0))
	await runner.simulate_frames(5)
	slice.dialogue.dialogue_finished.emit()
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.REACH)
	assert_str(tr(slice.flow.current().objective)).is_not_equal("OBJ_PROLOGUE_CLIMB")
	assert_bool(guide.is_held()).is_false()
	level.place_player_at(&"Ending", Vector3(0.0, 0.0, -1.0))
	await runner.simulate_frames(5)
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.DIALOGUE)
	assert_str(String(slice.flow.current().look_at)).is_equal("Plaza")
	assert_bool(slice.is_finished()).is_false()
	slice.dialogue.dialogue_finished.emit()
	assert_bool(slice.is_finished()).is_true()


## The farewell: the Inca asks, Cusi stays whatever he answers, and the court sets off only
## then, down the street.
func test_the_court_leaves_after_cusi_answers() -> void:
	for option: int in 2:
		var runner := scene_runner(SCENE)
		(runner.find_child("CameraRig") as CameraController).capture_mouse = false
		await runner.simulate_frames(5)
		var slice := runner.find_child("SliceDirector") as SliceDirector
		var level := runner.find_child("SectorLevel") as SectorLevel
		var court := runner.find_child("Corte") as SectorCrowd
		assert_bool(court.is_held()).is_true()
		slice.flow.advance()
		level.place_player_at(&"Despedida", Vector3(0.0, 0.0, -1.0))
		await runner.simulate_frames(5)
		assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.DIALOGUE)
		slice.dialogue.dialogue_finished.emit()
		assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.CHOICE)
		assert_bool(court.is_held()).is_true()
		slice.choice.chosen.emit(option)
		assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.DIALOGUE)
		slice.dialogue.dialogue_finished.emit()
		assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.WAIT)
		assert_bool(court.is_held()).is_false()


## What the people say in passing waits while Cusi talks with his father.
func test_lines_in_passing_wait_for_the_talk() -> void:
	var runner := scene_runner(SCENE)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(5)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	var line := runner.find_child("PassingLine") as PassingLine
	slice.flow.advance()
	(runner.find_child("SectorLevel") as SectorLevel).place_player_at(&"Despedida", Vector3.FORWARD)
	await runner.simulate_frames(5)
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.DIALOGUE)
	line.crowd.person_spoke.emit(&"NAME_COMUNERA", &"PROLOGUE_PEOPLE_COMING")
	await runner.simulate_frames(3)
	assert_bool(line.is_showing()).is_false()
	slice.dialogue.dialogue_finished.emit()
	slice.choice.chosen.emit(0)
	slice.dialogue.dialogue_finished.emit()
	await runner.simulate_frames(3)
	assert_bool(line.is_showing()).is_true()


## F11 task 3c, bridge P2, outside the chapter: the 0.2-slice's Carmenca does not say "the
## next day" (it has no prologue before it).
func test_carmenca_alone_skips_the_next_day_caption() -> void:
	var runner := scene_runner("res://scenes/levels/carmenca.tscn")
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(5)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	# Its opening shots keep the act banner: their caption is the band below.
	var hud := runner.find_child("Hud") as Hud
	assert_bool(hud.message_panel.visible).is_true()
	assert_str(hud.message_label.text).is_equal(tr(&"SLICE_ACT_OPENING"))
	slice.skip_intro()
	await runner.simulate_frames(2)
	assert_int(slice.flow.current().kind).is_not_equal(SliceStep.Kind.WAIT)
	assert_str(String(slice.flow.current().caption)).is_empty()

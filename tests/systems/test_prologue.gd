extends GdUnitTestSuite
## The prologue (F8 tasks 8 and 11): its three lines are now the chapter's intro, played
## by the game shell before the level shows (F11, tests/ui/test_intro_screen.gd), so the
## level starts with the player and the objective of meeting Vicaquirao.

const SCENE: String = "res://scenes/levels/prologo.tscn"


func test_it_starts_on_meeting_vicaquirao() -> void:
	var runner := scene_runner(SCENE)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(5)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	assert_bool(slice.is_in_intro()).is_false()
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.REACH)
	assert_str(String(slice.flow.current().marker)).is_equal("Mentor")
	assert_bool((runner.find_child("SliceCaption") as SliceCaption).is_showing()).is_false()


## F11 task 3c, bridge P1: meeting him, Vicaquirao says where they are going before the
## prologue ends and Carmenca loads.
func test_vicaquirao_speaks_before_it_ends() -> void:
	var runner := scene_runner(SCENE)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await runner.simulate_frames(5)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	var level := runner.find_child("SectorLevel") as SectorLevel
	level.place_player_at(&"Mentor", Vector3(0.0, 0.0, -1.0))
	await runner.simulate_frames(5)
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.DIALOGUE)
	assert_bool(slice.is_finished()).is_false()
	var box := runner.find_child("DialogueBox") as DialogueBox
	assert_str(box.shown_text()).contains(tr(&"DLG_PROLOGUE_MEET"))


## F11 task 3c, bridge P2, outside the chapter: the 0.2-slice's Carmenca does not say "that
## same morning" (it has no prologue before it).
func test_carmenca_alone_skips_the_same_morning_caption() -> void:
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

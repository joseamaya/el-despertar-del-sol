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

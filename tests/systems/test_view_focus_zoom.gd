extends GdUnitTestSuite
## The lookout of the prisoners (F15): the view is brought closer to the camp while Cusi
## speaks of it, and opens again after.

const SCENE: String = "res://scenes/levels/mision_presos.tscn"


func test_the_view_comes_closer_and_opens_again() -> void:
	var runner := scene_runner(SCENE)
	var rig := runner.find_child("CameraRig") as CameraController
	rig.capture_mouse = false
	var focus := runner.find_child("ViewFocus") as ViewFocus
	focus.turn_time = 0.1
	# The first steps free the view.
	await runner.simulate_frames(10)
	var open: float = rig.camera.fov
	focus.focus(Vector3(9, 0, -100), -0.2, 2.0)
	await get_tree().create_timer(0.3).timeout
	assert_float(rig.camera.fov).is_equal_approx(open / 2.0, 0.1)
	focus.release()
	await get_tree().create_timer(ViewFocus.RETURN_TIME + 0.2).timeout
	assert_float(rig.camera.fov).is_equal_approx(open, 0.1)


func test_the_lookout_step_asks_for_it() -> void:
	var sequence: SliceSequence = load("res://resources/slice/mision_presos.tres")
	var looks: Array = sequence.steps.filter(func(s: SliceStep) -> bool: return s.look_zoom > 1.0)
	assert_int(looks.size()).is_equal(1)

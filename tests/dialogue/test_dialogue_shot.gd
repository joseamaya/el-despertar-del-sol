extends GdUnitTestSuite
## Where the camera stands to film a conversation (F15).

const SPEAKER := Vector3(0, 1.6, 0)
const LISTENER := Vector3(0, 1.6, 3)

var _tuning := DialogueShotTuning.new()


func test_the_camera_stands_on_the_listeners_side() -> void:
	for eye: Vector3 in DialogueShot.places(SPEAKER, LISTENER, _tuning):
		assert_float(eye.distance_to(SPEAKER)).is_equal_approx(_tuning.distance, 0.01)
		assert_float(eye.z).is_greater(0.0)


func test_the_listener_does_not_cover_the_speaker() -> void:
	for eye: Vector3 in DialogueShot.places(SPEAKER, LISTENER, _tuning):
		var near: Vector3 = Geometry3D.get_closest_point_to_segment(LISTENER, SPEAKER, eye)
		assert_float(near.distance_to(LISTENER)).is_greater(0.5)


func test_the_face_is_high_in_the_picture() -> void:
	var eye: Vector3 = DialogueShot.places(SPEAKER, LISTENER, _tuning)[0]
	var at: Vector3 = DialogueShot.aim(eye, SPEAKER, LISTENER, _tuning).affine_inverse() * SPEAKER
	assert_float(at.z).is_less(0.0)
	var half: float = tan(deg_to_rad(_tuning.fov) * 0.5) * -at.z
	assert_float(at.y / half).is_between(0.15, 0.7)


func test_two_in_the_same_place_still_give_a_shot() -> void:
	for eye: Vector3 in DialogueShot.places(SPEAKER, SPEAKER, _tuning):
		assert_bool(eye.is_finite()).is_true()

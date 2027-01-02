extends GdUnitTestSuite
## The pure part of WeaponDrop: how a weapon falls and how it lies.


func test_lying_rests_on_both_ends() -> void:
	var a := Vector3(0.0, 0.0, 0.0)
	var b := Vector3(2.0, 1.0, 0.0)
	var pose: Transform3D = WeaponDrop.lying(a, b, 0.5)
	var shaft: Vector3 = (b - a).normalized()
	assert_vector(pose.basis.x).is_equal_approx(shaft, Vector3.ONE * 0.001)
	assert_vector(pose.origin).is_equal_approx(a + shaft * 0.5, Vector3.ONE * 0.001)
	assert_float(pose.basis.determinant()).is_equal_approx(1.0, 0.001)
	assert_float(pose.basis.y.y).is_greater(0.0)


func test_it_falls_faster_and_faster_and_ends_lying() -> void:
	var from := Transform3D(Basis(Vector3.FORWARD, 1.0), Vector3(0.0, 1.0, 0.0))
	var to := Transform3D(Basis.IDENTITY, Vector3(0.5, 0.0, 0.0))
	assert_float(WeaponDrop.falling(from, to, 0.5).origin.y).is_equal_approx(0.75, 0.001)
	assert_bool(WeaponDrop.falling(from, to, 0.0).is_equal_approx(from)).is_true()
	assert_bool(WeaponDrop.falling(from, to, 3.0).is_equal_approx(to)).is_true()

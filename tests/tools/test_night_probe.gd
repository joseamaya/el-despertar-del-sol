extends GdUnitTestSuite
## NightProbe (F11 task 2): on the night test level it puts the figure of light (glowing,
## no shadows), the crystal in its pool, one light at the spring and the far fires.

const SCENE: String = "res://scenes/tests/night_test.tscn"


func test_it_puts_what_shines_at_the_spring() -> void:
	var runner := scene_runner(SCENE)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	for i: int in 5:
		await get_tree().physics_frame
	var probe := runner.find_child("NightProbe") as NightProbe
	var level := runner.find_child("SectorLevel") as SectorLevel
	var spring: Vector3 = level.to_global_point(probe.spring)
	var figure := probe.get_node(^"Figure") as Node3D
	assert_float(figure.global_position.distance_to(spring)).is_less(0.5)
	for mesh: Node in figure.find_children("*", "MeshInstance3D", true, false):
		var mi := mesh as MeshInstance3D
		assert_int(mi.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		assert_bool((mi.material_override as StandardMaterial3D).emission_enabled).is_true()
	assert_object(probe.get_node_or_null(^"Crystal")).is_not_null()
	assert_object(probe.get_node_or_null(^"SpringLight")).is_not_null()
	for i: int in probe.fires.size():
		assert_object(probe.get_node_or_null(NodePath("Fire%d" % i))).is_not_null()

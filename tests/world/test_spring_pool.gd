extends GdUnitTestSuite
## SpringPool (F11 task 3a): the pool of the spring at Susurpuquio, its still water made
## from the tuning, and the vision's light and the glow in the water that task 3b turns on.

const SCENE: String = "res://scenes/levels/susurpuquio.tscn"


func test_the_water_material_comes_from_the_tuning() -> void:
	var tuning := SpringTuning.new()
	tuning.deep_color = Color(0.1, 0.2, 0.3)
	tuning.roughness = 0.2
	tuning.ripple_strength = 0.3
	var mat: ShaderMaterial = tuning.water_material()
	assert_object(mat.shader).is_not_null()
	assert_object(mat.get_shader_parameter(&"deep_color")).is_equal(Color(0.1, 0.2, 0.3))
	assert_float(mat.get_shader_parameter(&"roughness_value") as float).is_equal_approx(0.2, 0.001)
	assert_float(mat.get_shader_parameter(&"ripple_strength") as float).is_equal_approx(0.3, 0.001)
	assert_float(mat.get_shader_parameter(&"inner_light") as float).is_equal(0.0)


func test_the_light_and_the_glow_turn_on_and_off() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var pool := runner.find_child("SpringPool") as SpringPool
	var mat := pool.water.material_override as ShaderMaterial
	assert_bool(pool.light.visible).is_false()
	pool.set_vision_light(true)
	assert_bool(pool.light.visible).is_true()
	assert_float(pool.light.omni_range).is_equal(pool.tuning.light_range)
	assert_bool(pool.light.shadow_enabled).is_false()
	pool.set_vision_light(false)
	assert_bool(pool.light.visible).is_false()
	pool.set_inner_light(3.0)
	assert_float(mat.get_shader_parameter(&"inner_light") as float).is_equal(3.0)


func test_the_rim_stops_cusi_at_the_water() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var pool := runner.find_child("SpringPool") as SpringPool
	var body := pool.get_node(^"RimBody") as StaticBody3D
	assert_int(body.collision_layer).is_equal(SectorBuilder.WORLD_LAYER)
	var shape := (body.get_child(0) as CollisionShape3D).shape as CylinderShape3D
	assert_float(shape.radius).is_greater(pool.tuning.radius)


func test_the_tools_can_start_it_lit() -> void:
	var scene: Node = auto_free((load(SCENE) as PackedScene).instantiate()) as Node
	var pool := scene.find_child("SpringPool", true, false) as SpringPool
	LookPreset.apply(scene, PackedStringArray(["--vision-light", "--inner-light=4"]))
	assert_bool(pool.vision_light).is_true()
	assert_float(pool.inner_light).is_equal(4.0)

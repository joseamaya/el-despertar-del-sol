extends GdUnitTestSuite
## The smoke (F15): it read as a ribbon, for it was a tube seen from outside.


func test_a_card_that_is_never_culled_while_it_turns() -> void:
	var smoke: MeshInstance3D = auto_free(SmokeColumn.create(12.0, Color.GRAY, 1.0, 0.1, 0.6))
	assert_object(smoke.mesh).is_instanceof(QuadMesh)
	var card: Vector2 = (smoke.mesh as QuadMesh).size
	assert_float(card.y).is_equal(12.0)
	assert_float(smoke.custom_aabb.size.z).is_equal_approx(card.x, 0.001)
	assert_float(smoke.custom_aabb.size.x).is_equal_approx(card.x, 0.001)
	assert_int(smoke.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)


func test_it_takes_the_light_of_the_level() -> void:
	var smoke: MeshInstance3D = auto_free(SmokeColumn.create(3.0, Color.GRAY, 1.0, 0.1, 0.6))
	var p := load("res://resources/style/palette_prologo_atardecer.tres") as PaletteTuning
	SmokeColumn.light(smoke, p)
	var mat := smoke.material_override as ShaderMaterial
	assert_vector(mat.get_shader_parameter(&"to_sun") as Vector3).is_equal(
		PaletteMaterials.sun_direction(p)
	)

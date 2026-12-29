extends GdUnitTestSuite
## Grass on cards (DECISIONS/0030): cheap, standing on the ground and inside its drawing.


func _arrays(mesh: ArrayMesh) -> Array:
	return mesh.surface_get_arrays(0)


func _triangles(mesh: ArrayMesh) -> int:
	return (_arrays(mesh)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3


func test_a_clump_has_few_triangles() -> void:
	assert_int(_triangles(GrassCards.mesh(GrassCards.Kind.ICHU, 0))).is_equal(12)
	assert_int(_triangles(GrassCards.mesh(GrassCards.Kind.TURF, 0))).is_equal(6)
	assert_int(_triangles(GrassCards.fringe())).is_equal(2)


func test_a_clump_stands_on_the_ground_at_its_height() -> void:
	for kind: GrassCards.Kind in GrassCards.SIZE:
		for variant: int in 3:
			var box: AABB = GrassCards.mesh(kind, variant).get_aabb()
			assert_float(box.position.y).is_equal_approx(0.0, 0.001)
			assert_float(box.end.y).is_equal_approx(GrassCards.SIZE[kind].y, 0.001)


func test_each_kind_keeps_to_its_half_of_the_sheet() -> void:
	for variant: int in 5:
		for uv: Vector2 in _arrays(GrassCards.mesh(GrassCards.Kind.ICHU, variant))[
			Mesh.ARRAY_TEX_UV
		]:
			assert_bool(uv.y > 0.0 and uv.y < 0.5 and uv.x > 0.0 and uv.x < 1.0).is_true()
		for uv: Vector2 in _arrays(GrassCards.mesh(GrassCards.Kind.TURF, variant))[
			Mesh.ARRAY_TEX_UV
		]:
			assert_bool(uv.y > 0.5 and uv.y < 1.0 and uv.x > 0.0 and uv.x < 1.0).is_true()


## Black dashes in the mist of Susurpuquio: the light through the blades is worked out per clump.
func test_the_light_through_the_blades_is_not_worked_out_per_pixel() -> void:
	var code: String = (load("res://resources/shaders/grass_cards.gdshader") as Shader).code
	var pixel: String = code.substr(code.find("void fragment()"))
	assert_str(pixel).contains("BACKLIGHT")
	assert_str(pixel).not_contains("INV_VIEW_MATRIX")

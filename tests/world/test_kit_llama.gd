extends GdUnitTestSuite
## The llama of levels with ambience (F15): its coat, its size and its walk.

const TOLERANCE: float = 0.001
## Three of them in a pen, seen from a few metres.
const BUDGET: int = 14000


func test_it_wears_its_own_wool_and_stands_on_the_ground() -> void:
	var tuning := LlamaPenTuning.new()
	var mesh: ArrayMesh = KitLlama.mesh(Color.RED, tuning, 1)
	assert_int(mesh.get_surface_count()).is_equal(2)
	var skin: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_bool(skin.has(Color.RED)).is_true()
	assert_float(skin[skin.size() - 1].a).is_less(0.5)
	assert_object(mesh.surface_get_arrays(1)[Mesh.ARRAY_TEX_UV]).is_not_null()
	var tris: int = 0
	for i: int in 2:
		tris += (mesh.surface_get_arrays(i)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	assert_int(tris).is_less_equal(BUDGET)
	var box: AABB = mesh.get_aabb()
	assert_float(box.position.y).is_between(-0.05, 0.05)
	assert_float(box.end.y).is_between(1.7, 2.1)
	# The head looks to +Z, where LlamaPen turns them to walk.
	assert_float(box.end.z).is_greater(-box.position.z)


func test_each_one_walks_on_its_own() -> void:
	var tuning := LlamaPenTuning.new()
	var one := auto_free(MeshInstance3D.new()) as MeshInstance3D
	var other := auto_free(MeshInstance3D.new()) as MeshInstance3D
	one.mesh = KitLlama.mesh(Color.WHITE, tuning, 0)
	other.mesh = KitLlama.mesh(Color.WHITE, tuning, 1)
	KitLlama.step(one, KitLlama.STEP_LENGTH * 2.25, 1.0)
	for i: int in 2:
		var mat := one.mesh.surface_get_material(i) as ShaderMaterial
		assert_float(mat.get_shader_parameter(&"phase")).is_equal_approx(0.25, TOLERANCE)
		assert_float(mat.get_shader_parameter(&"stride")).is_equal(1.0)
		var still := other.mesh.surface_get_material(i) as ShaderMaterial
		assert_that(still.get_shader_parameter(&"stride")).is_null()

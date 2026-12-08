extends GdUnitTestSuite
## Skinned clothes from Blender (F12 task 3): the Chanka's clothes name only colours of their
## GarmentLook, bind the UAL1 mannequin's own bones at its own rest pose (so its animations
## move them), stay within budget, and go on a mannequin as one coloured surface.

const UAL1: PackedScene = preload("res://assets/characters/stock/ual1_standard.glb")
const CLOTHES: PackedScene = preload("res://assets/characters/f12/chanca_ropa.glb")
const LOOK: GarmentLook = preload("res://resources/characters/garments/chanca_ropa.tres")
## Triangles allowed for the Chanka's clothes and hair.
const TRIANGLES: int = 2500


func test_every_material_has_a_colour_in_the_look() -> void:
	assert_array(Array(CharacterGarments.unknown_materials(CLOTHES, LOOK))).is_empty()


func test_the_clothes_bind_the_mannequins_bones_at_its_rest() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var skin := Skin.new()
	CharacterGarments.clothes_mesh(CLOTHES, LOOK, skin)
	assert_int(skin.get_bind_count()).is_greater(0)
	for i: int in skin.get_bind_count():
		var bone: int = skeleton.find_bone(skin.get_bind_name(i))
		assert_int(bone).is_greater_equal(0)
		var rest_inverse: Transform3D = skeleton.get_bone_global_rest(bone).affine_inverse()
		var pose: Transform3D = skin.get_bind_pose(i)
		assert_float(pose.origin.distance_to(rest_inverse.origin)).is_less(0.01)
		assert_bool(pose.basis.is_equal_approx(rest_inverse.basis)).is_true()


func test_the_clothes_stay_within_budget_in_one_surface() -> void:
	var mesh: ArrayMesh = CharacterGarments.clothes_mesh(CLOTHES, LOOK, Skin.new())
	assert_int(mesh.get_surface_count()).is_equal(1)
	var triangles: int = (
		(mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	)
	assert_int(triangles).is_less_equal(TRIANGLES)


func test_dressing_a_mannequin_hangs_the_clothes_from_its_skeleton_once() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	add_child(model)
	var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var first: MeshInstance3D = CharacterGarments.apply(model, CLOTHES, LOOK)
	var second: MeshInstance3D = CharacterGarments.apply(model, CLOTHES, LOOK)
	await await_idle_frame()
	assert_object(second.get_parent()).is_same(skeleton)
	assert_object(second.get_node(second.skeleton)).is_same(skeleton)
	assert_bool(is_instance_valid(first) and first.is_inside_tree()).is_false()
	var other: Node3D = auto_free(UAL1.instantiate())
	add_child(other)
	var shared: MeshInstance3D = CharacterGarments.apply(other, CLOTHES, LOOK)
	assert_object(shared.mesh).is_same(second.mesh)


func test_the_body_takes_the_looks_skin() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	add_child(model)
	CharacterGarments.apply(model, CLOTHES, LOOK)
	var body := model.find_child("Mannequin", true, false) as MeshInstance3D
	var tint := body.get_surface_override_material(0) as StandardMaterial3D
	assert_that(tint.albedo_color).is_equal(LOOK.skin)

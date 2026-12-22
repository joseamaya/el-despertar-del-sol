extends GdUnitTestSuite
## Skinned clothes from Blender (F12 task 3): the Chanka's clothes name only colours of their
## GarmentLook, bind the UAL1 mannequin's own bones at its own rest pose (so its animations
## move them), stay within budget, and go on a mannequin as one coloured surface. The face
## (style guide §5) takes the look's skin, so it matches the body. The heads of Cusi and
## Vicaquirao (task 5), Apo Mayta and the curacas (F13 tasks 7 and 8) and the
## common people (F14) follow the same rules.

const UAL1: PackedScene = preload("res://assets/characters/stock/ual1_standard.glb")
const CLOTHES: PackedScene = preload("res://assets/characters/f12/chanca_ropa.glb")
const LOOK: GarmentLook = preload("res://resources/characters/garments/chanca_ropa.tres")
const APO: PackedScene = preload("res://assets/characters/f12/apo_mayta_ropa.glb")
const APO_LOOK: GarmentLook = preload("res://resources/characters/garments/apo_mayta_ropa.tres")
## Triangles allowed for the Chanka's clothes, hair and face (style guide §6: 2500 + 600).
const TRIANGLES: int = 3100
## Triangles allowed for the face alone.
const FACE_TRIANGLES: int = 600
## Every skinned piece from Blender and its look.
const PIECES: Array[Array] = [
	[CLOTHES, LOOK],
	[
		preload("res://assets/characters/f12/cusi_ropa.glb"),
		preload("res://resources/characters/garments/cusi_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/vicaquirao_ropa.glb"),
		preload("res://resources/characters/garments/vicaquirao_ropa.tres"),
	],
	[APO, APO_LOOK],
	[
		preload("res://assets/characters/f12/curaca_valle_ropa.glb"),
		preload("res://resources/characters/garments/curaca_valle_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/curaca_quilescachis_ropa.glb"),
		preload("res://resources/characters/garments/curaca_quilescachis_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/curaca_camino_ropa.glb"),
		preload("res://resources/characters/garments/curaca_camino_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/comunero_ropa.glb"),
		preload("res://resources/characters/garments/comunero_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/armado_ropa.glb"),
		preload("res://resources/characters/garments/armado_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/leal_ropa.glb"),
		preload("res://resources/characters/garments/leal_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/anciano_ropa.glb"),
		preload("res://resources/characters/garments/anciano_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/refugiado_ropa.glb"),
		preload("res://resources/characters/garments/refugiado_ropa.tres"),
	],
	[
		preload("res://assets/characters/f12/refugiada_ropa.glb"),
		preload("res://resources/characters/garments/refugiada_ropa.tres"),
	],
]


func test_every_material_has_a_colour_in_the_look() -> void:
	for piece: Array in PIECES:
		var clothes: PackedScene = piece[0]
		var unknown: PackedStringArray = CharacterGarments.unknown_materials(clothes, piece[1])
		assert_array(Array(unknown)).override_failure_message(clothes.resource_path).is_empty()


func test_the_clothes_bind_the_mannequins_bones_at_its_rest() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	for piece: Array in PIECES:
		var skin := Skin.new()
		CharacterGarments.clothes_mesh(piece[0], piece[1], skin)
		assert_int(skin.get_bind_count()).is_greater(0)
		for i: int in skin.get_bind_count():
			var bone: int = skeleton.find_bone(skin.get_bind_name(i))
			assert_int(bone).is_greater_equal(0)
			var rest_inverse: Transform3D = skeleton.get_bone_global_rest(bone).affine_inverse()
			var pose: Transform3D = skin.get_bind_pose(i)
			assert_float(pose.origin.distance_to(rest_inverse.origin)).is_less(0.01)
			assert_bool(pose.basis.is_equal_approx(rest_inverse.basis)).is_true()


func test_the_clothes_stay_within_budget_in_one_surface() -> void:
	for piece: Array in PIECES:
		var mesh: ArrayMesh = CharacterGarments.clothes_mesh(piece[0], piece[1], Skin.new())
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


func test_each_face_takes_the_looks_skin_and_stays_within_budget() -> void:
	for piece: Array in PIECES:
		var look: GarmentLook = piece[1]
		var root: Node = auto_free((piece[0] as PackedScene).instantiate())
		var face := root.find_child("Face", true, false) as MeshInstance3D
		assert_object(face).is_not_null()
		var triangles: int = 0
		var skin_surfaces: int = 0
		for s: int in face.mesh.get_surface_count():
			var arrays: Array = face.mesh.surface_get_arrays(s)
			triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			var material: Material = face.mesh.surface_get_material(s)
			if material.resource_name == CharacterGarments.SKIN:
				skin_surfaces += 1
				assert_that(CharacterGarments.color_for(material, look)).is_equal(look.skin)
		assert_int(skin_surfaces).is_equal(1)
		assert_int(triangles).is_less_equal(FACE_TRIANGLES)


## Sleeveless clothes that follow the upper arm spring up in spikes when it comes down.
func test_the_hubs_clothes_do_not_follow_the_arms() -> void:
	for piece: Array in PIECES.slice(PIECES.find([APO, APO_LOOK])):
		_assert_off_the_arms(piece[0], piece[1])


func _assert_off_the_arms(clothes: PackedScene, look: GarmentLook) -> void:
	var skin := Skin.new()
	var data: Array = CharacterGarments.clothes_mesh(clothes, look, skin).surface_get_arrays(0)
	var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
	var on_arms: float = 0.0
	for i: int in bones.size():
		if String(skin.get_bind_name(bones[i])).ends_with("Arm"):
			on_arms = maxf(on_arms, weights[i])
	assert_float(on_arms).is_less(0.01)

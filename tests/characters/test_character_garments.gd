extends GdUnitTestSuite
## People made in Blender (docs/fases/F15-personajes.md): each one's .glb has a body, clothes
## and hair of one surface each, that bind the UAL1 mannequin's own bones at its own rest pose
## (so its animations move them) and stay within budget; its GarmentLook has a colour for
## every dye; and on a mannequin they take the place of its mesh.

const UAL1: PackedScene = preload("res://assets/characters/stock/ual1_standard.glb")
const LOOKS: String = "res://resources/characters"
const CLOTHES: PackedScene = preload("res://assets/characters/people/chanca.glb")
const LOOK: GarmentLook = preload("res://resources/characters/garments/chanca_ropa.tres")
## Triangles of a whole person, skin, clothes and hair: the UAL1 mannequin with the F12
## clothes had 16 800; the hero and the best dressed may have a few more.
const TRIANGLES: int = 18500
## How far the sleeves may follow the upper arm: any more and they spring up when it falls.
const ON_ARMS: float = 0.85


func test_every_person_has_its_three_meshes_within_budget() -> void:
	for look: CharacterLook in _people():
		var triangles: int = 0
		for source: MeshInstance3D in _meshes(look.clothes):
			assert_int(source.mesh.get_surface_count()).is_equal(1)
			var arrays: Array = source.mesh.surface_get_arrays(0)
			triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		assert_int(triangles).override_failure_message(look.resource_path).is_less_equal(TRIANGLES)


func test_every_dye_has_a_colour_in_the_look() -> void:
	for look: CharacterLook in _people():
		for source: MeshInstance3D in _meshes(look.clothes):
			if source.name == &"Body":
				continue
			var dyes: PackedStringArray = CharacterGarments.dyes_of(source)
			assert_int(dyes.size()).is_greater(0)
			for dye: String in dyes:
				(
					assert_bool(look.garments.colors.has(StringName(dye)))
					. override_failure_message("%s: %s" % [look.resource_path, dye])
					. is_true()
				)


func test_a_missing_dye_shows() -> void:
	var bare := GarmentLook.new()
	var colours: PackedColorArray = CharacterGarments.colours_for(["unku"], bare, 3)
	assert_int(colours.size()).is_equal(3)
	assert_that(colours[0]).is_equal(CharacterGarments.MISSING)


func test_the_meshes_bind_the_mannequins_bones_at_its_rest() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	for look: CharacterLook in _people():
		for source: MeshInstance3D in _meshes(look.clothes):
			var skin: Skin = source.skin
			assert_int(skin.get_bind_count()).is_greater(0)
			for i: int in skin.get_bind_count():
				var bone: int = skeleton.find_bone(skin.get_bind_name(i))
				assert_int(bone).is_greater_equal(0)
				var rest_inverse: Transform3D = skeleton.get_bone_global_rest(bone).affine_inverse()
				var pose: Transform3D = skin.get_bind_pose(i)
				assert_float(pose.origin.distance_to(rest_inverse.origin)).is_less(0.01)
				assert_bool(pose.basis.is_equal_approx(rest_inverse.basis)).is_true()


func test_dressing_a_mannequin_replaces_its_mesh_once() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	add_child(model)
	var skeleton := model.find_child("GeneralSkeleton", true, false) as Skeleton3D
	var body := skeleton.find_child("Mannequin", false, false) as MeshInstance3D
	var first: MeshInstance3D = CharacterGarments.apply(model, CLOTHES, LOOK)
	var second: MeshInstance3D = CharacterGarments.apply(model, CLOTHES, LOOK)
	await await_idle_frame()
	assert_bool(is_instance_valid(first) and first.is_inside_tree()).is_false()
	assert_bool(body.visible).is_false()
	for node: String in CharacterGarments.MESHES.values():
		var worn := skeleton.get_node_or_null(node) as MeshInstance3D
		assert_object(worn).override_failure_message(node).is_not_null()
		assert_object(worn.get_node(worn.skeleton)).is_same(skeleton)
	var other: Node3D = auto_free(UAL1.instantiate())
	add_child(other)
	var shared: MeshInstance3D = CharacterGarments.apply(other, CLOTHES, LOOK)
	assert_object(shared.mesh).is_same(second.mesh)
	assert_object(shared.material_override).is_same(second.material_override)
	CharacterGarments.undress(skeleton)
	assert_bool(body.visible).is_true()
	assert_object(skeleton.get_node_or_null(CharacterGarments.SKIN_NODE)).is_null()


## Cusi and Vicaquirao wear their hair in tufts over a coat that follows the skull; the coat
## stays in the part of the texture with locks: past it, it had holes (DECISIONS/0030).
func test_the_hair_in_tufts_has_a_whole_coat_under_it() -> void:
	for person: String in ["cusi", "vicaquirao"]:
		var clothes := load("res://assets/characters/people/%s.glb" % person) as PackedScene
		var data: Array = _meshes(clothes)[2].mesh.surface_get_arrays(0)
		var colours: PackedColorArray = data[Mesh.ARRAY_COLOR]
		var uvs: PackedVector2Array = data[Mesh.ARRAY_TEX_UV]
		var tufts: int = 0
		var coat: int = 0
		for i: int in colours.size():
			if colours[i].b > 0.75:
				tufts += 1
			elif colours[i].b > 0.25:
				coat += 1
				assert_float(uvs[i].x).is_between(0.0, 0.751)
		assert_int(tufts).override_failure_message(person).is_greater(1000)
		assert_int(coat).override_failure_message(person).is_greater(100)


func test_the_skin_and_the_paint_come_from_the_look() -> void:
	var model: Node3D = auto_free(UAL1.instantiate())
	add_child(model)
	CharacterGarments.apply(model, CLOTHES, LOOK)
	var skin := model.find_child(CharacterGarments.SKIN_NODE, true, false) as MeshInstance3D
	var material := skin.material_override as ShaderMaterial
	assert_that(material.get_shader_parameter(&"tone")).is_equal(LOOK.skin)
	assert_that(material.get_shader_parameter(&"paint")).is_equal(LOOK.colors[&"paint_band"])
	assert_object(material.get_shader_parameter(&"detail")).is_same(LOOK.skin_texture)


func test_the_sleeves_do_not_go_all_the_way_with_the_arms() -> void:
	for look: CharacterLook in _people():
		var source: MeshInstance3D = _meshes(look.clothes)[1]
		var data: Array = source.mesh.surface_get_arrays(0)
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		var on_arms: float = 0.0
		for i: int in bones.size():
			var bone: String = String(source.skin.get_bind_name(bones[i]))
			if weights[i] > 0.0 and (bone.ends_with("UpperArm") or bone.ends_with("LowerArm")):
				on_arms = maxf(on_arms, weights[i])
		assert_float(on_arms).override_failure_message(look.resource_path).is_less(ON_ARMS)


## Every character of the game that wears clothes from Blender.
func _people() -> Array[CharacterLook]:
	var out: Array[CharacterLook] = []
	for file: String in DirAccess.get_files_at(LOOKS):
		if file.ends_with(".tres"):
			var look := load(LOOKS.path_join(file)) as CharacterLook
			if look != null and look.clothes != null:
				out.append(look)
	assert_int(out.size()).is_greater_equal(15)
	return out


## The three meshes of a person's .glb: body, clothes and hair.
func _meshes(clothes: PackedScene) -> Array[MeshInstance3D]:
	var root: Node = auto_free(clothes.instantiate())
	var out: Array[MeshInstance3D] = []
	for part: String in CharacterGarments.MESHES:
		var node := root.find_child(part, true, false) as MeshInstance3D
		assert_object(node).is_not_null()
		out.append(node)
	return out


## The open air shows on people only while a level asks for it (DECISIONS/0030).
func test_wear_reaches_the_dressed_and_those_dressed_later() -> void:
	CharacterGarments.wear(1.0)
	var model := auto_free(UAL1.instantiate()) as Node3D
	var clothes: MeshInstance3D = CharacterGarments.apply(model, CLOTHES, LOOK)
	var cloth := clothes.get_surface_override_material(0) as ShaderMaterial
	if cloth == null:
		cloth = clothes.material_override as ShaderMaterial
	assert_float(cloth.get_shader_parameter(&"wear") as float).is_equal(1.0)
	CharacterGarments.wear(0.0)
	assert_float(cloth.get_shader_parameter(&"wear") as float).is_equal(0.0)

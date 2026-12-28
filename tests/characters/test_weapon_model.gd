extends GdUnitTestSuite
## The weapons from Blender (F13 task 10): one coloured surface each, the sizes approved in
## F13-canon-armas.md, and the hitboxes where they were before the new models.

const LOOKS: String = "res://resources/equipment/%s.tres"
const WEAPONS: Array[String] = ["champi", "porra", "lanza", "huallcanca"]
const TRIANGLES: int = 800
## Those rounded and with their relief, seen close (DECISIONS/0030).
const TRIANGLES_CLOSE: int = 2400
const SOCKET: String = "Visual/Model/Armature/GeneralSkeleton/RightHandSocket/"


func _bounds(weapon: String) -> AABB:
	return WeaponModel.mesh_for(load(LOOKS % weapon) as WeaponLook).get_aabb()


func test_each_weapon_is_one_surface_with_every_colour_and_within_budget() -> void:
	for weapon: String in WEAPONS:
		var look := load(LOOKS % weapon) as WeaponLook
		var mesh: ArrayMesh = WeaponModel.mesh_for(look)
		assert_int(mesh.get_surface_count()).is_equal(1)
		var most: int = TRIANGLES_CLOSE if look.relief else TRIANGLES
		assert_int(mesh.surface_get_array_index_len(0) / 3).is_less_equal(most)
		var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
		assert_bool(colors.has(KitGlb.MISSING)).override_failure_message(weapon).is_false()


## The shader reads in the colour's alpha what each part is made of.
func test_the_rounded_weapons_say_what_they_are_made_of() -> void:
	for weapon: String in ["champi", "porra", "lanza", "huallcanca"]:
		var look := load(LOOKS % weapon) as WeaponLook
		var mesh: ArrayMesh = WeaponModel.mesh_for(look)
		assert_object(mesh.surface_get_material(0)).is_instanceof(ShaderMaterial)
		var seen: Dictionary[int, bool] = {}
		for c: Color in mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray:
			seen[roundi((1.0 - c.a) / SurfaceKind.STEP)] = true
		var parts: Dictionary[int, bool] = {}
		for part: StringName in look.colors:
			parts[WeaponModel.MADE_OF[part]] = true
		assert_array(seen.keys()).contains_exactly_in_any_order(parts.keys())


func test_the_mesh_is_shared() -> void:
	var look := load(LOOKS % "porra") as WeaponLook
	assert_object(WeaponModel.mesh_for(look)).is_same(WeaponModel.mesh_for(look))


func test_the_heads_have_the_approved_sizes() -> void:
	assert_float(_bounds("champi").size.y).is_equal_approx(0.24, 0.02)
	assert_float(_bounds("porra").size.y).is_equal_approx(0.18, 0.02)
	assert_float(_bounds("huallcanca").size.x).is_equal_approx(0.5, 0.01)


func test_the_lance_ends_at_its_tip() -> void:
	var lance := (
		auto_free((load("res://scenes/props/lanza.tscn") as PackedScene).instantiate()) as Node3D
	)
	var tip := lance.get_node(^"Tip") as Marker3D
	assert_float(_bounds("lanza").end.x).is_equal_approx(tip.position.x, 0.005)
	assert_float(_bounds("lanza").size.x).is_equal_approx(2.56, 0.01)


func test_the_hitboxes_did_not_move() -> void:
	_assert_hitbox("res://scenes/player/player.tscn", "Champi", 0.57)
	_assert_hitbox("res://scenes/enemies/chanca_warrior.tscn", "Mace", 0.58)


func _assert_hitbox(scene: String, weapon: String, reach: float) -> void:
	var root := auto_free((load(scene) as PackedScene).instantiate()) as Node
	var hitbox := root.get_node(NodePath(SOCKET + weapon + "/Hitbox")) as Hitbox
	assert_vector(hitbox.position).is_equal_approx(Vector3(reach, 0, 0), Vector3.ONE * 0.001)
	assert_float((hitbox.shape as SphereShape3D).radius).is_equal_approx(0.2, 0.001)

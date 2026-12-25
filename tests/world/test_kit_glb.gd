extends GdUnitTestSuite
## Kit pieces from Blender (F12 task 2): a .glb becomes one vertex-coloured surface whose
## colours come from the palette by material name, with the node transforms applied; and
## the test piece built by tools/blender/pieces/pirca_tramo.py keeps its size and budget.

const PALETTE: PaletteTuning = preload("res://resources/style/palette_amanecer_calido.tres")
const PIRCA: String = "res://assets/environment/kit/pirca_tramo.glb"
## Triangles allowed for the 2 m pirca test piece (the code kit's pirca is in this range).
const PIRCA_TRIANGLES: int = 400
const HOUSE: String = "res://assets/environment/kit/casa_ichu.glb"
## The ichu house of F12 task 3 (the code kit's house has about 1 100).
const HOUSE_TRIANGLES: int = 3000


func test_colours_come_from_the_palette_by_material_name() -> void:
	var scene: PackedScene = _box_scene("adobe", Vector3(3.0, 0.0, 0.0))
	var mesh: ArrayMesh = KitGlb.mesh_from(scene, PALETTE)
	assert_int(mesh.get_surface_count()).is_equal(1)
	var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	assert_int(colors.size()).is_greater(0)
	for c: Color in colors:
		assert_bool(_near(c, PALETTE.adobe)).is_true()
	assert_object(mesh.surface_get_material(0)).is_same(SurfaceKind.material())


func test_node_transforms_are_applied() -> void:
	var mesh: ArrayMesh = KitGlb.mesh_from(_box_scene("ichu", Vector3(3.0, 0.0, 0.0)), PALETTE)
	assert_float(mesh.get_aabb().get_center().x).is_equal_approx(3.0, 0.001)


func test_a_material_that_is_not_a_palette_colour_is_reported_and_painted_missing() -> void:
	var scene: PackedScene = _box_scene("gold_leaf", Vector3.ZERO)
	assert_array(Array(KitGlb.unknown_materials(scene, PALETTE))).contains_exactly(["gold_leaf"])
	var colors: PackedColorArray = KitGlb.mesh_from(scene, PALETTE).surface_get_arrays(0)[
		Mesh.ARRAY_COLOR
	]
	assert_bool(_near(colors[0], KitGlb.MISSING)).is_true()


func test_the_pirca_test_piece_uses_only_palette_colours() -> void:
	var scene: PackedScene = load(PIRCA) as PackedScene
	assert_object(scene).is_not_null()
	assert_array(Array(KitGlb.unknown_materials(scene, PALETTE))).is_empty()


func test_the_pirca_test_piece_keeps_its_size_and_budget() -> void:
	var mesh: ArrayMesh = KitGlb.mesh_from(load(PIRCA) as PackedScene, PALETTE)
	var box: AABB = mesh.get_aabb()
	assert_float(box.size.x).is_between(1.9, 2.05)
	assert_float(box.size.y).is_between(0.9, 1.05)
	assert_float(box.size.z).is_between(0.45, 0.56)
	assert_float(box.position.y).is_equal_approx(0.0, 0.01)
	assert_float(box.position.x).is_greater_equal(-0.01)
	var triangles: int = (
		(mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	)
	assert_int(triangles).is_less_equal(PIRCA_TRIANGLES)
	var colors: PackedColorArray = mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	var light: bool = false
	var dark: bool = false
	for c: Color in colors:
		light = light or _near(c, PALETTE.stone_light)
		dark = dark or _near(c, PALETTE.stone_dark)
	assert_bool(light and dark).is_true()


func test_the_ichu_house_fits_the_code_kits_lot_and_budget() -> void:
	var scene: PackedScene = load(HOUSE) as PackedScene
	assert_array(Array(KitGlb.unknown_materials(scene, PALETTE))).is_empty()
	var mesh: ArrayMesh = KitGlb.mesh_from(scene, PALETTE)
	var box: AABB = mesh.get_aabb()
	# Walls of 4.5 x 3.6 m (KitBuildings.house) plus the thick roof and its overhang.
	assert_float(box.size.x).is_between(5.3, 5.9)
	assert_float(box.size.z).is_between(5.0, 5.6)
	assert_float(box.size.y).is_between(4.0, 4.8)
	assert_float(box.position.y).is_equal_approx(0.0, 0.01)
	assert_float(box.get_center().x).is_equal_approx(0.0, 0.1)
	var triangles: int = (
		(mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	)
	assert_int(triangles).is_less_equal(HOUSE_TRIANGLES)


## Vertex colours are stored with 8 bits per channel.
func _near(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) < 0.005 and absf(a.g - b.g) < 0.005 and absf(a.b - b.b) < 0.005


## A scene like an imported .glb: a root with one box whose material is named `field`.
func _box_scene(field: String, offset: Vector3) -> PackedScene:
	var root := Node3D.new()
	var box := MeshInstance3D.new()
	box.name = "Box"
	var mesh := BoxMesh.new()
	var mat := StandardMaterial3D.new()
	mat.resource_name = field
	mesh.material = mat
	box.mesh = mesh
	box.position = offset
	root.add_child(box)
	box.owner = root
	var scene := PackedScene.new()
	scene.pack(root)
	root.free()
	return scene

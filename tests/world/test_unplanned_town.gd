extends GdUnitTestSuite
## The pieces of the town before Pachacútec: houses of any size, round ones and wet ground.

const PALETTE: String = "res://resources/style/palette_amanecer_calido.tres"


func test_each_house_has_its_size_and_collider() -> void:
	var layout := SectorLayout.new()
	layout.size = Vector2(40, 40)
	layout.houses = PackedVector3Array([Vector3(-8, 0, 0), Vector3(0, 0, 20), Vector3(8, 0, 0)])
	layout.house_sizes = {1: Vector3(3.6, 1.9, 3.2), 2: Vector3(4, 1.8, 4)}
	layout.round_houses = PackedInt32Array([2])
	assert_vector(layout.house_size_at(0)).is_equal(layout.house_size)
	assert_vector(layout.house_size_at(1)).is_equal(Vector3(3.6, 1.9, 3.2))
	var sector: Node3D = auto_free(SectorBuilder.build(layout, load(PALETTE) as PaletteTuning))
	var box := _shape(sector.get_node(^"House1")) as BoxShape3D
	assert_vector(box.size).is_equal(Vector3(3.6, 1.9, 3.2))
	var drum := _shape(sector.get_node(^"House2")) as CylinderShape3D
	assert_float(drum.radius).is_equal_approx(2.0, 0.001)
	assert_object(sector.get_node_or_null(^"Wetland")).is_null()


func test_the_round_house_is_round_and_cheap() -> void:
	var p := load(PALETTE) as PaletteTuning
	var size := Vector3(4, 1.8, 4)
	var near: ArrayMesh = KitRoundHouse.house(size, 3, p)
	var far: ArrayMesh = KitRoundHouse.far_house(size, 3, p)
	var box: AABB = near.get_aabb()
	assert_float(box.size.x).is_between(4.0, 5.2)
	assert_float(box.size.x).is_equal_approx(box.size.z, 0.3)
	assert_float(box.end.y).is_between(3.0, 4.6)
	assert_int(near.surface_get_array_len(0) / 3).is_less(500)
	assert_int(far.surface_get_array_len(0) / 3).is_less(60)


func test_the_wet_ground_blocks_nothing() -> void:
	var layout := SectorLayout.new()
	layout.size = Vector2(40, 40)
	layout.wetlands = PackedVector3Array([Vector3(4, 4, 3)])
	var root: Node3D = auto_free(Node3D.new())
	SectorWetland.build(root, layout, load(PALETTE) as PaletteTuning)
	var mesh := root.get_node(^"Wetland") as MeshInstance3D
	assert_float(mesh.mesh.get_aabb().size.x).is_between(4.0, 6.8)
	var reeds := root.get_node(^"Reeds") as MultiMeshInstance3D
	assert_int(reeds.multimesh.instance_count).is_greater(5)
	assert_array(root.find_children("*", "CollisionObject3D", true, false)).is_empty()


func _shape(house: Node) -> Shape3D:
	return (house.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D).shape

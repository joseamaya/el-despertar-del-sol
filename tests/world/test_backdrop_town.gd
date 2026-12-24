extends GdUnitTestSuite
## The town seen from Carmenca is the one of the prologue: its houses, way and water, the
## way up to the sector, and the rest scattered round it without a plan.

const BACKDROP: String = "res://resources/levels/carmenca_backdrop.tres"
const LAYOUT: String = "res://resources/levels/carmenca_layout.tres"
const PROLOGUE: String = "res://resources/levels/prologo_layout.tres"
const PALETTE: String = "res://resources/style/palette_amanecer_calido.tres"

var _b: BackdropLayout
var _l: SectorLayout


func before() -> void:
	_b = load(BACKDROP) as BackdropLayout
	_l = load(LAYOUT) as SectorLayout


func test_it_is_the_town_of_the_prologue() -> void:
	assert_str(_b.town_layout.resource_path).is_equal(PROLOGUE)
	var root: Node3D = auto_free(
		BackdropBuilder.build(_b, _l, load(PALETTE) as PaletteTuning, Vector3.ZERO)
	)
	var core := (root.get_node(^"CoreHouses") as MeshInstance3D).get_aabb()
	var middle := Vector3(_b.town_centre.x, core.get_center().y, _b.town_centre.y)
	assert_bool(core.has_point(middle)).is_true()
	assert_object(root.get_node_or_null(^"CoreGround")).is_not_null()
	# Cheap: the whole town in the triangles of a few near houses.
	var triangles: int = 0
	for node: Node in root.get_children():
		if String(node.name).begins_with("Town") or String(node.name).begins_with("Core"):
			var mesh := (node as MeshInstance3D).mesh as ArrayMesh
			triangles += mesh.surface_get_array_len(0) / 3
	assert_int(triangles).is_between(10000, 45000)


func test_the_way_goes_from_the_town_to_the_sector() -> void:
	var first: Vector2 = _b.way_up[0]
	var last: Vector2 = _b.way_up[-1]
	var road_end: Vector2 = _b.town_layout.path[-1] + _b.town_centre
	assert_float(first.distance_to(road_end)).is_less(5.0)
	assert_float(last.y - _l.size.y * 0.5).is_between(0.0, 10.0)
	assert_float(absf(last.x - _l.start.x)).is_less(6.0)


func test_the_rest_is_scattered_clear_of_the_way() -> void:
	var spots: PackedVector3Array = BackdropTown.scatter(_b, _b.houses)
	assert_int(spots.size()).is_greater(_b.houses * 9 / 10)
	assert_array(spots).is_equal(BackdropTown.scatter(_b, _b.houses))
	var core: Vector2 = _b.town_layout.size * 0.5
	for spot: Vector3 in spots:
		var xz := Vector2(spot.x, spot.y)
		assert_float(xz.distance_to(_b.town_centre)).is_less_equal(_b.town_radius)
		assert_float(xz.y).is_greater(_b.slope_end_z)
		var off: Vector2 = (xz - _b.town_centre).abs()
		assert_bool(off.x < core.x and off.y < core.y).is_false()


## The houses rest on the ground as it is drawn, not on the exact height between its corners.
func test_the_ground_is_the_one_drawn() -> void:
	var st := LowPolyMesh.begin()
	LowPolyMesh.add_tri(
		st, Vector3(0, 0, 0), Vector3(100, 10, 0), Vector3(0, 0, 100), Color.WHITE, Vector3.UP
	)
	var ground := BackdropTown.Ground.new(LowPolyMesh.end(st), Rect2(0, 0, 100, 100))
	assert_float(ground.at(Vector2(50, 10), -1.0)).is_equal_approx(5.0, 0.01)
	assert_float(ground.at(Vector2(90, 90), -1.0)).is_equal(-1.0)

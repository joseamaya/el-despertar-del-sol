extends GdUnitTestSuite
## Carmenca is the slope of the Cusco of the prologue (F15): the same sector lies right below
## it, whole, and one goes on where the other ends.

const PALETTE: PaletteTuning = preload("res://resources/style/palette_amanecer_calido.tres")
const PROLOGUE: String = "res://resources/levels/prologo_layout.tres"

var _b: BackdropLayout
var _l: SectorLayout


func before() -> void:
	_b = load("res://resources/levels/carmenca_backdrop.tres") as BackdropLayout
	_l = load("res://resources/levels/carmenca_layout.tres") as SectorLayout


func _below(x: float, z: float) -> float:
	return _b.below.height_at(x - _b.below_at.x, z - _b.below_at.z) + _b.below_at.y


func test_it_is_the_very_cusco_of_the_prologue() -> void:
	assert_str(_b.below.resource_path).is_equal(PROLOGUE)
	var town: Node3D = auto_free(LowerSector.build(_b, PALETTE, null))
	assert_vector(town.position).is_equal(_b.below_at)
	for piece: String in ["Houses", "Outskirts", "Streams", "Path"]:
		assert_object(town.get_node_or_null(piece)).override_failure_message(piece).is_not_null()


## Only seen: nothing to bump into, no second set of markers, no shadows to pay for.
func test_it_is_only_seen() -> void:
	var town: Node3D = auto_free(LowerSector.build(_b, PALETTE, null))
	assert_array(town.find_children("*", "StaticBody3D", true, false)).is_empty()
	assert_array(town.find_children("*", "Marker3D", true, false)).is_empty()
	for node: Node in town.find_children("*", "GeometryInstance3D", true, false):
		var shadow: int = (node as GeometryInstance3D).cast_shadow
		assert_int(shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)


## From high up the hill only the land and simple houses are drawn (F15: the fight at the pass).
func test_from_afar_it_costs_little() -> void:
	var town: Node3D = auto_free(LowerSector.build(_b, PALETTE, null))
	var near := town.get_node(^"Houses") as MeshInstance3D
	var far := town.get_node(^"HousesFar") as MeshInstance3D
	assert_float(far.visibility_range_begin).is_equal(near.visibility_range_end)
	assert_vector(far.custom_aabb.get_center()).is_equal(near.get_aabb().get_center())
	assert_int(far.mesh.get_faces().size() * 4).is_less(near.mesh.get_faces().size())
	for node: Node in town.get_children():
		var piece := node as GeometryInstance3D
		if piece == null or LowerSector.FROM_AFAR.any(String(node.name).begins_with):
			continue
		assert_float(piece.visibility_range_end).override_failure_message(node.name).is_greater(0.0)


func test_the_way_goes_on_where_the_prologue_ends() -> void:
	var top: Vector2 = _b.below.roads[0][-1] + Vector2(_b.below_at.x, _b.below_at.z)
	assert_float(top.distance_to(_l.start)).is_less(6.0)
	# The two grounds meet at the edge, and Carmenca's hides under the other past it.
	assert_float(_l.height_at(8.0, 156.0) - _below(8.0, 156.0)).is_between(0.0, 0.5)
	for z: int in range(158, 171, 2):
		assert_float(_l.height_at(8.0, z)).is_less(_below(8.0, z))
	for z: int in range(151, 156):
		assert_float(_below(8.0, z)).is_less(_l.height_at(8.0, z) + 0.01)


## From the start and from the summit nothing stands between the eye and the houses below.
func test_the_town_is_seen_from_the_start_and_from_the_summit() -> void:
	for view: Array in [[_l.start, 270.0], [_l.ending, 350.0]]:
		var from: Vector2 = view[0]
		var eye := Vector3(from.x, _l.height_at(from.x, from.y) + 2.6, from.y)
		var roof := Vector3(16.0, _below(16.0, view[1]) + 3.0, view[1])
		for i: int in range(1, 200):
			var at: Vector3 = eye.lerp(roof, i / 200.0)
			var ground: float = _l.height_at(at.x, at.z) if at.z < 156.3 else _below(at.x, at.z)
			var where: String = "%s: z %.0f" % [from, at.z]
			assert_float(at.y).override_failure_message(where).is_greater(ground)


## No wall across the start: only an invisible limit closes the edge.
func test_no_wall_closes_the_start() -> void:
	assert_int(_l.boundary_walls.size()).is_equal(0)
	assert_int(_l.limits.size()).is_equal(1)


func test_the_terraces_are_not_a_rampart() -> void:
	for step: Vector3 in _l.terrace_steps():
		var stairs: float = _l.path_x_at(step.x)
		var built: float = 0.0
		var by_stairs: bool = is_nan(stairs)
		for run: Vector2 in SectorTerraces.runs(_l, step.x, -46.0, 46.0):
			built += run.y - run.x
			by_stairs = by_stairs or (run.x < stairs - 1.0 and run.y > stairs + 1.0)
		assert_float(built / 92.0).is_between(0.2, 0.6)
		assert_bool(by_stairs).override_failure_message("stairs at %.0f" % step.x).is_true()

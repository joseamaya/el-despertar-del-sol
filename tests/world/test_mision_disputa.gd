extends GdUnitTestSuite
## Mission C's zone (F10 task 7a, `docs/fases/F10-diseno-misiones.md` §5): a village of
## the road to Xaquixaguana, with a small square, a kancha, the road leaving uphill and
## bundles tied for the journey beside it. The chapter loads it for the mission; nothing
## stands on the path, and Cusi can walk from the arrival to every point of the mission.

const LAYOUT: String = "res://resources/levels/disputa_layout.tres"
const SCENE: String = "res://scenes/levels/mision_disputa.tscn"
const CATALOG: String = "res://resources/levels/level_catalog.tres"
const POINTS: Array[StringName] = [&"Plazuela", &"Anciano", &"Mujer", &"Camino"]
## How close the navmesh path has to end to a point to count as reaching it.
const REACHED: float = 1.0

var _layout: SectorLayout


func before_test() -> void:
	_layout = load(LAYOUT) as SectorLayout


func _distance_to_path(at: Vector2) -> float:
	var best: float = INF
	for p: int in _layout.path.size() - 1:
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(
			at, _layout.path[p], _layout.path[p + 1]
		)
		best = minf(best, at.distance_to(near))
	return best


func test_the_chapter_plays_the_mission_here() -> void:
	var catalog := load(CATALOG) as LevelCatalog
	assert_str(catalog.path_of(&"mision_disputa")).is_equal(SCENE)


func test_the_mission_points_and_no_huaca() -> void:
	for point: StringName in POINTS:
		assert_bool(_layout.points.has(point)).override_failure_message(point).is_true()
	assert_bool(_layout.has_huaca).is_false()


## F11 task 9 (F10 debt 4): the village's corral holds its llamas. They are scenery: the
## mission has no marker to free them, so they stay inside.
func test_the_corral_holds_llamas_that_stay_inside() -> void:
	assert_bool(_layout.has_llamas).is_true()
	assert_bool(_layout.points.has(&"Llamas")).is_false()
	var corral: Vector3 = _layout.corrals[0]
	assert_vector(_layout.llamas).is_equal(Vector2(corral.x, corral.y))
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var level := runner.find_child("SectorLevel") as SectorLevel
	var pen := runner.find_child("LlamaPen") as LlamaPen
	assert_int(pen.llamas().size()).is_greater(0)
	for llama: MeshInstance3D in pen.llamas():
		var local: Vector3 = level.sector.to_local(llama.global_position)
		var at := Vector2(local.x, local.z)
		assert_float(at.distance_to(_layout.llamas)).is_less(corral.z)
	assert_bool(pen.is_free()).is_false()


func test_no_house_or_prop_stands_on_the_path() -> void:
	var half_path: float = _layout.path_width * 0.5
	for i: int in _layout.houses.size():
		var h: Vector3 = _layout.houses[i]
		var size: Vector3 = (
			_layout.big_house_size if _layout.big_houses.has(i) else _layout.house_size
		)
		var reach: float = Vector2(size.x, size.z).length() * 0.5 + half_path
		(
			assert_float(_distance_to_path(Vector2(h.x, h.y)))
			. override_failure_message("house %d on the path" % i)
			. is_greater(reach)
		)
	for prop: Vector4 in _layout.props:
		(
			assert_float(_distance_to_path(Vector2(prop.x, prop.y)))
			. override_failure_message("prop at (%s, %s) on the path" % [prop.x, prop.y])
			. is_greater(half_path + 0.8)
		)


func test_the_road_leaves_uphill_towards_xaquixaguana() -> void:
	var last: Vector2 = _layout.path[_layout.path.size() - 1]
	var camino: Vector2 = _layout.points[&"Camino"]
	assert_float(last.y).is_less(_layout.points[&"Plazuela"].y - 50.0)
	assert_float(_distance_to_path(camino)).is_less(2.0)
	# Over a rise: from the square the road climbs out of sight.
	assert_float(_layout.height_at(last.x, last.y)).is_greater(
		_layout.height_at(camino.x, camino.y)
	)


func test_every_point_can_be_walked_to_from_the_arrival() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	# The navmesh is baked in _ready; the map takes a few physics frames to sync, more
	# when the machine is busy.
	var map: RID = level.get_world_3d().navigation_map
	var from: Vector3 = level.to_global_point(_layout.start)
	for i: int in 240:
		await get_tree().physics_frame
		# Its first iteration can still be empty: wait until there is ground under Cusi.
		if NavigationServer3D.map_get_iteration_id(map) > 0:
			if NavigationServer3D.map_get_closest_point(map, from).distance_to(from) < REACHED:
				break
	for key: StringName in _layout.points:
		var goal: Vector3 = level.to_global_point(_layout.points[key])
		var path: PackedVector3Array = NavigationServer3D.map_get_path(map, from, goal, true)
		assert_int(path.size()).override_failure_message(String(key)).is_greater(1)
		if path.size() < 2:
			continue
		var end: Vector3 = path[path.size() - 1]
		(
			assert_float(Vector2(end.x - goal.x, end.z - goal.z).length())
			. override_failure_message(
				"%s: the path ends %s from it" % [key, end.distance_to(goal)]
			)
			. is_less(REACHED)
		)

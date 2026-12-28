extends GdUnitTestSuite
## The zone of «Ante los curacas» (F10 task 9a): an open slope near the Cusco where Cusi
## comes up from below, the scouts come down to fight him, and the curacas watch from a
## ledge above. The chapter loads it for the mission; nothing stands on the path, the
## fights are below the ledge, and Cusi can walk to every point and every spawn.

const LAYOUT: String = "res://resources/levels/combate_layout.tres"
const SCENE: String = "res://scenes/levels/mision_combate.tscn"
const CATALOG: String = "res://resources/levels/level_catalog.tres"
const POINTS: Array[StringName] = [&"Ladera", &"Curaca_1", &"Curaca_2", &"Curaca_3", &"Rellano"]
const CURACAS: Array[StringName] = [&"Curaca_1", &"Curaca_2", &"Curaca_3"]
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
	assert_str(catalog.path_of(&"combate_visible")).is_equal(SCENE)


func test_the_mission_points_and_no_huaca_or_llamas() -> void:
	for point: StringName in POINTS:
		assert_bool(_layout.points.has(point)).override_failure_message(point).is_true()
	assert_bool(_layout.has_huaca).is_false()
	assert_bool(_layout.has_llamas).is_false()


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


func test_the_curacas_watch_the_fights_from_above() -> void:
	for curaca: StringName in CURACAS:
		var at: Vector2 = _layout.points[curaca]
		var height: float = _layout.height_at(at.x, at.y)
		for zone: Vector3 in _layout.encounters:
			# Above every fight, and beyond its reach: the scouts come out below the ledge.
			assert_float(height).is_greater(_layout.height_at(zone.x, zone.y) + 4.0)
			assert_float(at.distance_to(Vector2(zone.x, zone.y))).is_greater(zone.z + 20.0)
		assert_float(at.y).is_less(_layout.points[&"Rellano"].y)
	# The scouts come down: the second fight is higher up the slope than the first.
	assert_float(_layout.encounters[1].y).is_less(_layout.encounters[0].y)
	assert_float(_layout.start.y).is_greater(_layout.encounters[0].y)


func test_every_point_and_spawn_can_be_walked_to_from_the_arrival() -> void:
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
	var goals: Dictionary[String, Vector3] = {}
	for key: StringName in _layout.points:
		goals[String(key)] = level.to_global_point(_layout.points[key])
	for marker: Node in level.find_children("Spawn*", "Marker3D", true, false):
		goals[marker.name] = (marker as Marker3D).global_position
	for marker: Node in level.find_children("Wave*", "Marker3D", true, false):
		goals[marker.name] = (marker as Marker3D).global_position
	assert_int(goals.size()).is_greater(POINTS.size() + 6)
	for key: String in goals:
		var goal: Vector3 = goals[key]
		var path: PackedVector3Array = NavigationServer3D.map_get_path(map, from, goal, true)
		assert_int(path.size()).override_failure_message(key).is_greater(1)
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

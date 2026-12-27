extends GdUnitTestSuite
## The zone of Susurpuquio (F11 task 3a, docs/fases/F11-diseno-susurpuquio.md §2): at night,
## a path that winds up through the ichu to a spring under a crag. From the spring the few
## lights of Cusco show below, behind, and the Chanca fires on the hills ahead. No fight.

const LAYOUT: String = "res://resources/levels/susurpuquio_layout.tres"
const BACKDROP: String = "res://resources/levels/susurpuquio_backdrop.tres"
const SCENE: String = "res://scenes/levels/susurpuquio.tscn"
const NIGHT: String = "res://resources/style/palette_susurpuquio_luna_de_frente.tres"
const POINTS: Array[StringName] = [&"Fuente", &"Rezo", &"Mirador"]
## Eye height above the ground.
const EYE: float = 1.6
## How close the navmesh path has to end to a point to count as reaching it.
const REACHED: float = 1.0

var _layout: SectorLayout
var _backdrop: BackdropLayout


func before_test() -> void:
	_layout = load(LAYOUT) as SectorLayout
	_backdrop = load(BACKDROP) as BackdropLayout


func _eye(at: Vector2) -> Vector3:
	return Vector3(at.x, _layout.height_at(at.x, at.y) + EYE, at.y)


## Whether the line from `eye` to `target` clears the sector's ground (by `margin`) and
## passes by every crag, while it crosses the sector.
func _clear(eye: Vector3, target: Vector3, margin: float) -> bool:
	var half: Vector2 = _layout.size * 0.5
	for i: int in range(1, 2000):
		var t: float = float(i) / 2000.0
		var p: Vector3 = eye.lerp(target, t)
		if absf(p.x) > half.x or absf(p.z) > half.y:
			break
		if p.y < _layout.height_at(p.x, p.z) + margin:
			return false
		for c: Vector3 in _layout.crags:
			var top: float = _layout.height_at(c.x, c.y) + c.z * 0.7
			if Vector2(p.x - c.x, p.z - c.y).length() < c.z / 2.7 * 1.1 and p.y < top:
				return false
	return true


func _path_length() -> float:
	var total: float = 0.0
	for i: int in _layout.path.size() - 1:
		total += _layout.path[i].distance_to(_layout.path[i + 1])
	return total


func test_the_points_and_no_huaca_or_llamas() -> void:
	for point: StringName in POINTS:
		assert_bool(_layout.points.has(point)).override_failure_message(point).is_true()
	assert_bool(_layout.has_huaca).is_false()
	assert_bool(_layout.has_llamas).is_false()
	assert_int(_layout.encounters.size()).is_equal(0)


func test_the_path_winds_up_to_the_spring_in_about_a_minute() -> void:
	# ~150 m: about a minute walking, half that running (developer, 2026-12-01).
	assert_float(_path_length()).is_between(140.0, 180.0)
	var end: Vector2 = _layout.path[_layout.path.size() - 1]
	assert_float(end.distance_to(_layout.points[&"Rezo"])).is_less(5.0)
	var spring: Vector2 = _layout.points[&"Fuente"]
	assert_float(_layout.height_at(spring.x, spring.y)).is_greater(
		_layout.height_at(_layout.start.x, _layout.start.y) + 15.0
	)


func test_the_spring_lies_under_a_crag() -> void:
	var spring: Vector2 = _layout.points[&"Fuente"]
	var nearest: float = INF
	for c: Vector3 in _layout.crags:
		if c.z >= 8.0:
			nearest = minf(nearest, spring.distance_to(Vector2(c.x, c.y)))
	assert_float(nearest).is_less(8.0)
	# The ground at the spring is level: the pool's rim sits flat.
	var drop: float = absf(
		_layout.height_at(spring.x, spring.y - 2.0) - _layout.height_at(spring.x, spring.y + 2.0)
	)
	assert_float(drop).is_less(0.3)


func test_cusco_shows_below_from_the_spring() -> void:
	var town := Vector2(_backdrop.town_centre)
	var target := Vector3(town.x, _backdrop.floor_height + 3.0, town.y)
	for point: StringName in [&"Rezo", &"Mirador"]:
		(
			assert_bool(_clear(_eye(_layout.points[point]), target, 0.6))
			. override_failure_message("Cusco hidden from %s" % point)
			. is_true()
		)


func test_the_fires_show_ahead_from_the_lookout() -> void:
	var seen: int = 0
	for f: Vector3 in _backdrop.fires:
		var y: float = BackdropBuilder.height_at(_backdrop, _layout, f.x, f.y) + f.z * 0.5
		if _clear(_eye(_layout.points[&"Mirador"]), Vector3(f.x, y, f.y), 0.6):
			seen += 1
		# Ahead: uphill, the other way from Cusco.
		assert_float(f.y).is_less(-1000.0)
	assert_int(seen).is_greater_equal(3)


func test_a_night_without_smoke_and_with_a_few_lights() -> void:
	assert_int(_backdrop.smoke.size()).is_equal(0)
	assert_int(_backdrop.lit_houses).is_between(1, _backdrop.houses / 10)
	var level := (load(SCENE) as PackedScene).instantiate().find_child("SectorLevel") as SectorLevel
	assert_str(level.palette.resource_path).is_equal(NIGHT)
	assert_str(level.backdrop.resource_path).is_equal(BACKDROP)
	level.get_parent().free()


func test_the_level_builds_the_spring_and_no_fight() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var level := runner.find_child("SectorLevel") as SectorLevel
	var pool := runner.find_child("SpringPool") as SpringPool
	var spring: Vector3 = level.marker_position(&"Fuente")
	(
		assert_float(
			Vector2(pool.water_position().x, pool.water_position().z).distance_to(
				Vector2(spring.x, spring.z)
			)
		)
		. is_less(0.01)
	)
	assert_float(pool.water_position().y).is_greater(spring.y)
	# The vision's light waits for the vision (task 3b).
	assert_bool(pool.light.visible).is_false()
	var arena := runner.find_child("ArenaController") as ArenaController
	assert_int(arena.zone_sizes.size()).is_equal(0)
	var backdrop: Node = level.sector.get_node(^"Backdrop")
	assert_object(backdrop.get_node_or_null(^"TownLights")).is_not_null()
	assert_object(backdrop.get_node_or_null(^"Fires")).is_not_null()
	assert_object(backdrop.get_node_or_null(^"Smoke0")).is_null()


func test_the_spring_can_be_walked_to_from_the_arrival() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	# The navmesh is baked in _ready; the map takes a few physics frames to sync.
	var map: RID = level.get_world_3d().navigation_map
	var from: Vector3 = level.to_global_point(_layout.start)
	for i: int in 240:
		await get_tree().physics_frame
		# Its first iteration can still be empty: wait until there is ground under Cusi.
		if NavigationServer3D.map_get_iteration_id(map) > 0:
			if NavigationServer3D.map_get_closest_point(map, from).distance_to(from) < REACHED:
				break
	for key: StringName in [&"Rezo", &"Mirador"]:
		var goal: Vector3 = level.to_global_point(_layout.points[key])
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


func test_the_backdrop_lights_a_few_houses_and_the_fires() -> void:
	var palette := load(NIGHT) as PaletteTuning
	var root: Node3D = BackdropBuilder.build(_backdrop, _layout, palette, Vector3.ZERO)
	var lights := root.get_node(^"TownLights") as MeshInstance3D
	# One box (12 triangles) per lit house, all in one mesh: one draw call.
	assert_int(lights.mesh.get_faces().size() / 3).is_equal(_backdrop.lit_houses * 12)
	var mat := lights.material_override as StandardMaterial3D
	assert_bool(mat.emission_enabled).is_true()
	assert_bool(mat.disable_fog).is_true()
	assert_object(root.get_node_or_null(^"Fires")).is_not_null()
	root.free()


func test_by_day_the_backdrop_has_no_lights_or_fires() -> void:
	var day := BackdropLayout.new()
	var palette := PaletteTuning.new()
	var root: Node3D = BackdropBuilder.build(day, _layout, palette, Vector3.ZERO)
	assert_object(root.get_node_or_null(^"TownLights")).is_null()
	assert_object(root.get_node_or_null(^"Fires")).is_null()
	root.free()

extends GdUnitTestSuite
## Mission B's zone (F10 task 6a, `docs/fases/F10-diseno-misiones.md` §4): a narrow
## ravine with a stream, a lookout and the scouts' camp in a hollow at the far end. The
## chapter loads it for the mission; the stream keeps off the path, and Cusi can walk from
## the mouth to every point of the mission, to where its warriors wait and to its
## checkpoints.

const LAYOUT: String = "res://resources/levels/presos_layout.tres"
const SCENE: String = "res://scenes/levels/mision_presos.tscn"
const CATALOG: String = "res://resources/levels/level_catalog.tres"
const POINTS: Array[StringName] = [
	&"Boca", &"Emboscada", &"Mirador", &"Campamento", &"Preso_1", &"Preso_2", &"Preso_3"
]
## How close the navmesh path has to end to a point to count as reaching it.
const REACHED: float = 1.0

var _layout: SectorLayout


func before_test() -> void:
	_layout = load(LAYOUT) as SectorLayout


func test_the_chapter_plays_the_mission_here() -> void:
	var catalog := load(CATALOG) as LevelCatalog
	assert_str(catalog.path_of(&"mision_presos")).is_equal(SCENE)


func test_the_mission_points_and_no_huaca_or_llamas() -> void:
	for point: StringName in POINTS:
		assert_bool(_layout.points.has(point)).override_failure_message(point).is_true()
	assert_bool(_layout.has_huaca).is_false()
	assert_bool(_layout.has_llamas).is_false()


func test_the_stream_keeps_off_the_path() -> void:
	var clear: float = (
		_layout.stream_width * 0.5 * (1.0 + _layout.stream_vary) + 0.6 + _layout.path_width * 0.5
	)
	for line: PackedVector2Array in _layout.streams:
		for s: int in line.size() - 1:
			for p: int in _layout.path.size() - 1:
				for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
					var at: Vector2 = line[s].lerp(line[s + 1], t)
					var near: Vector2 = Geometry2D.get_closest_point_to_segment(
						at, _layout.path[p], _layout.path[p + 1]
					)
					(
						assert_float(at.distance_to(near))
						. override_failure_message("stream at %s on the path" % at)
						. is_greater(clear)
					)


func test_every_point_can_be_walked_to_from_the_mouth() -> void:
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
	# The mission's points, and where its warriors wait and its checkpoints are (F10 6b).
	var goals: Dictionary[String, Vector3] = {}
	for key: StringName in _layout.points:
		goals[String(key)] = level.to_global_point(_layout.points[key])
	for node: Node in level.sector.get_children():
		for prefix: String in ["Spawn", "Wave", "Checkpoint"]:
			if String(node.name).begins_with(prefix):
				goals[String(node.name)] = (node as Node3D).global_position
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


## The path ends in front of the prisoners, not among them: walking it to its end must not
## run into one of them sitting tied (the playthrough bot did).
func test_the_path_keeps_clear_of_the_prisoners() -> void:
	for marker: StringName in [&"Preso_1", &"Preso_2", &"Preso_3"]:
		var at: Vector2 = _layout.points[marker]
		for p: int in _layout.path.size() - 1:
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(
				at, _layout.path[p], _layout.path[p + 1]
			)
			(
				assert_float(at.distance_to(near))
				. override_failure_message("the path runs into %s" % marker)
				. is_greater(2.5)
			)


## Cusi and a Chanca fought inside a crag, out of sight (the film of the chapter): from any
## side, whoever walks into one is stopped at its surface.
func test_nobody_walks_into_a_crag() -> void:
	var level := scene_runner(SCENE).find_child("SectorLevel") as SectorLevel
	await get_tree().physics_frame
	await get_tree().physics_frame
	var space: PhysicsDirectSpaceState3D = level.get_world_3d().direct_space_state
	for node: Node in level.find_children("Crag*", "MeshInstance3D", true, false):
		var crag := node as MeshInstance3D
		var number: String = crag.name.trim_prefix("Crag")
		var body := level.find_child("CragBody" + number, true, false) as StaticBody3D
		var faces: PackedVector3Array = crag.mesh.get_faces()
		var to_body: Transform3D = body.global_transform.affine_inverse() * crag.global_transform
		var hull := (body.get_child(0) as CollisionShape3D).shape as ConvexPolygonShape3D
		assert_object(hull).is_not_null()
		var solid: AABB = AABB(hull.points[0], Vector3.ZERO)
		for point: Vector3 in hull.points:
			solid = solid.expand(point)
		for point: Vector3 in faces:
			assert_bool(solid.grow(0.05).has_point(to_body * point)).is_true()
	assert_int(_layout.crags.size()).is_greater(0)
	# The crags by the stream, where it happened.
	var down := PhysicsRayQueryParameters3D.create(
		level.to_global_point(Vector2(-18.68, 43)) + Vector3.UP * 12.0,
		level.to_global_point(Vector2(-18.68, 43)) + Vector3.DOWN * 2.0
	)
	assert_str((space.intersect_ray(down)["collider"] as Node).name).starts_with("CragBody")

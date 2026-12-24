extends GdUnitTestSuite
## The prologue's Cusco (sample of 2026-12-24), the town before Pachacútec: small houses round
## patios along a way that winds, a wet open ground, and the people who leave with the Inca.

const SCENE: String = "res://scenes/levels/prologo.tscn"
const LAYOUT: String = "res://resources/levels/prologo_layout.tres"
## The search over the walkable ground: metres between cells, and Cusi's girth.
const CELL: float = 0.5
const GIRTH: float = 0.35


## F11 task 3c: the walk to Vicaquirao tells the story. Three of the people leaving with the
## court speak as they pass, an old man stays at his door and a warrior points the way.
func test_the_people_on_the_way_speak() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(3)
	var crowd := runner.find_child("Crowd") as SectorCrowd
	var lines: Array[StringName] = []
	for person: SectorPerson in crowd.people.people:
		if person.line != &"":
			lines.append(person.line)
			assert_str(tr(person.line)).is_not_equal(String(person.line))
	(
		assert_array(lines)
		. contains_exactly_in_any_order(
			[
				&"PROLOGUE_PEOPLE_COURT",
				&"PROLOGUE_PEOPLE_CAQUIA",
				&"PROLOGUE_PEOPLE_COMING",
				&"PROLOGUE_PEOPLE_ELDER",
				&"PROLOGUE_PEOPLE_WARRIOR",
			]
		)
	)
	# Those who stay say it when Cusi comes near.
	var level := runner.find_child("SectorLevel") as SectorLevel
	var heard: Array[StringName] = []
	crowd.person_spoke.connect(func(_s: StringName, line: StringName) -> void: heard.append(line))
	for i: int in crowd.count():
		var person: SectorPerson = crowd.people.people[i]
		if person.route.is_empty() and person.line != &"":
			level.player.global_position = crowd.body(i).global_position + Vector3(1.5, 0.5, 0.0)
			# The crowd looks every CULL_INTERVAL of physics time: wait physics frames, not
			# wall time (on a slow CI runner a timer ran out first).
			for frame: int in 120:
				if heard.has(person.line):
					break
				await get_tree().physics_frame
	assert_array(heard).contains([&"PROLOGUE_PEOPLE_ELDER", &"PROLOGUE_PEOPLE_WARRIOR"])


## Everywhere Cusi can walk to from the start: houses, rough walls at their backs and the
## limits across the two roads leave no gap, and nobody stands or walks inside anything.
func test_the_town_is_closed_and_the_way_is_open() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	await runner.simulate_frames(3)
	var layout: SectorLayout = level.layout
	var seen: Dictionary[Vector2i, bool] = {}
	var queue: Array[Vector2i] = [Vector2i((layout.start / CELL).round())]
	var query := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = GIRTH
	query.shape = ball
	query.collision_mask = SectorBuilder.WORLD_LAYER
	var space: PhysicsDirectSpaceState3D = level.get_world_3d().direct_space_state
	while not queue.is_empty():
		var at: Vector2i = queue.pop_back()
		if seen.has(at):
			continue
		var xz: Vector2 = Vector2(at) * CELL
		var spot: Vector3 = level.to_global_point(xz) + Vector3.UP * (GIRTH + 0.3)
		query.transform = Transform3D(Basis(), spot)
		if not space.intersect_shape(query, 1).is_empty():
			continue
		seen[at] = true
		if absf(xz.x) > 45.0 or absf(xz.y) > 64.5:
			assert_str("he gets out at %s" % xz).is_empty()
			return
		for next: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			queue.append(at + next)
	# Room to walk: more than a street, less than the whole sector.
	assert_float(seen.size() * CELL * CELL).is_between(1500.0, 4500.0)
	for goal: Vector2 in [layout.points[&"Viracocha"], layout.mentor, layout.ending]:
		assert_bool(seen.has(Vector2i((goal / CELL).round()))).is_true()
	for node: String in ["Crowd", "Corte"]:
		for person: SectorPerson in (runner.find_child(node) as SectorCrowd).people.people:
			var points := (
				PackedVector2Array([person.at]) if person.route.is_empty() else person.route
			)
			for xz: Vector2 in points:
				# Past the limits, down the valley, only they go on. The old man sits on a stone.
				if absf(xz.y) > 61.0 or person.clip == &"Sitting_Idle":
					continue
				var label: String = "%s: someone inside something at %s" % [node, xz]
				var free: bool = seen.has(Vector2i((xz / CELL).round()))
				assert_bool(free).override_failure_message(label).is_true()


## The real player pushed against the walls at the back does not climb over them.
func test_cusi_cannot_climb_the_walls() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	await runner.simulate_frames(3)
	var player: PlayerController = level.player
	player.set_physics_process(false)
	for w: Vector4 in level.layout.boundary_walls:
		var a := Vector2(w.x, w.y)
		var b := Vector2(w.z, w.w)
		if a.distance_to(b) < 1.2:
			continue
		var mid: Vector2 = (a + b) * 0.5
		var out: Vector2 = (b - a).normalized().orthogonal()
		if out.x * (mid.x - level.layout.path_x_at(clampf(mid.y, -51.0, 49.0))) < 0.0:
			out = -out
		player.global_position = level.to_global_point(mid - out * 1.2) + Vector3.UP * 0.2
		player.velocity = Vector3.ZERO
		var push: Vector3 = level.sector.global_basis * Vector3(out.x, 0, out.y)
		for step: int in 40:
			player.velocity = push * 8.0 + Vector3.UP * (player.velocity.y - 0.16)
			player.move_and_slide()
		var at: Vector3 = level.sector.to_local(player.global_position)
		var past: float = (Vector2(at.x, at.z) - mid).dot(out)
		var label: String = "over the wall at %s: %.1f m past" % [mid, past]
		assert_float(past).override_failure_message(label).is_less(0.5)


## A town without a plan (Betanzos, chap. XI): no two houses alike in line, some round, wet
## ground, and room to walk between them, with roofs all round.
func test_it_is_a_town_without_streets() -> void:
	var layout := load(LAYOUT) as SectorLayout
	assert_int(layout.houses.size()).is_greater_equal(40)
	assert_int(layout.outskirts.size()).is_greater_equal(180)
	assert_int(layout.round_houses.size()).is_greater_equal(5)
	assert_int(layout.wetlands.size()).is_greater_equal(2)
	var sizes: Dictionary[Vector3, bool] = {}
	for i: int in layout.houses.size():
		sizes[layout.house_size_at(i)] = true
		var at := Vector2(layout.houses[i].x, layout.houses[i].y)
		var gap: float = layout.distance_to_path(at) - layout.house_size_at(i).z * 0.5
		var label: String = "house %d stands on the way" % i
		if absf(at.y) < 50.0:
			assert_float(gap).override_failure_message(label).is_greater(2.8)
	assert_int(sizes.size()).is_greater(20)
	for h: Vector3 in layout.outskirts:
		var gap: float = layout.distance_to_path(Vector2(h.x, h.y))
		assert_float(gap).is_greater(5.0)

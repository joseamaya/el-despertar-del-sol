extends GdUnitTestSuite
## The prologue's Cusco (sample of 2026-12-24), the town before Pachacútec: small houses round
## patios along a way that winds, a wet open ground, and the people who leave with the Inca.

const SCENE: String = "res://scenes/levels/prologo.tscn"
const LAYOUT: String = "res://resources/levels/prologo_layout.tres"
## The search over the walkable ground: metres between cells, Cusi's girth and the rise he
## takes from one cell to the next (the stairs of the terraces).
const CELL: float = 0.5
const GIRTH: float = 0.35
const RISE: float = 0.75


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
	var first := Vector2i((layout.start / CELL).round())
	var queue: Array[Vector3] = [
		Vector3(first.x, level.to_global_point(layout.start).y + 0.2, first.y)
	]
	var query := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = GIRTH
	query.shape = ball
	query.collision_mask = SectorBuilder.WORLD_LAYER | SectorBuilder.LIMIT_LAYER
	var space: PhysicsDirectSpaceState3D = level.get_world_3d().direct_space_state
	while not queue.is_empty():
		var from: Vector3 = queue.pop_back()
		var at := Vector2i(int(from.x), int(from.z))
		if seen.has(at):
			continue
		var xz: Vector2 = Vector2(at) * CELL
		var spot: Vector3 = level.to_global_point(xz)
		var ray := PhysicsRayQueryParameters3D.create(
			Vector3(spot.x, from.y + RISE, spot.z),
			spot + Vector3.DOWN * 4.0,
			SectorBuilder.WORLD_LAYER
		)
		var hit: Dictionary = space.intersect_ray(ray)
		# Stairs count as ground. A ray on a seam between two faces of the ground can miss it.
		if not hit.is_empty():
			spot.y = maxf(spot.y, (hit[&"position"] as Vector3).y)
		# Higher than a step: a terrace wall.
		if spot.y > from.y + RISE:
			continue
		query.transform = Transform3D(Basis(), spot + Vector3.UP * (GIRTH + 0.45))
		if not space.intersect_shape(query, 1).is_empty():
			continue
		seen[at] = true
		if absf(xz.x) > 45.0 or xz.y > 64.5 or xz.y < -111.5:
			assert_str("he gets out at %s" % xz).is_empty()
			return
		for next: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			queue.append(Vector3(at.x + next.x, spot.y, at.y + next.y))
	# Room to walk: more than a street, less than the whole sector.
	assert_float(seen.size() * CELL * CELL).is_between(1800.0, 5200.0)
	for goal: Vector2 in [layout.points[&"Viracocha"], layout.mentor, layout.ending]:
		assert_bool(seen.has(Vector2i((goal / CELL).round()))).is_true()
	for node: String in ["Crowd", "Corte", "Guia"]:
		for person: SectorPerson in (runner.find_child(node) as SectorCrowd).people.people:
			var points := (
				PackedVector2Array([person.at]) if person.route.is_empty() else person.route
			)
			for xz: Vector2 in points:
				# Past the limits, down the valley, only they go on. The old man sits on a stone.
				if xz.y > 61.0 or person.clip == &"Sitting_Idle":
					continue
				var label: String = "%s: someone inside something at %s" % [node, xz]
				var free: bool = seen.has(Vector2i((xz / CELL).round()))
				assert_bool(free).override_failure_message(label).is_true()


## The real player walks the way up, stairs and all, from Vicaquirao to the look at the town.
func test_cusi_climbs_the_terraces_on_foot() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	await runner.simulate_frames(3)
	var player: PlayerController = level.player
	player.set_physics_process(false)
	level.place_player_at(&"Mentor", Vector3.ZERO)
	var z: float = level.layout.mentor.y
	for step: int in 2400:
		var at: Vector3 = level.sector.to_local(player.global_position)
		if at.z < z + 0.5:
			z -= 0.5
		if z < level.layout.ending.y:
			break
		var to := Vector3(level.layout.path_x_at(z) - at.x, 0.0, z - at.z)
		var push: Vector3 = level.sector.global_basis * to.normalized() * 4.0
		player.velocity = push + Vector3.UP * (player.velocity.y - 0.16)
		player.move_and_slide()
	assert_float(z).override_failure_message("stuck at z %.1f" % z).is_less(level.layout.ending.y)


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
		if out.x * (mid.x - level.layout.path_x_at(clampf(mid.y, -106.0, 49.0))) < 0.0:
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

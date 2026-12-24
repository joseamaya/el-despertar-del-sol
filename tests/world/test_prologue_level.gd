extends GdUnitTestSuite
## The prologue's streets and square, in the Cusco of the hub (sample of 2026-12-24): house
## fronts and walls all along, and the people who leave with the Inca.

const SCENE: String = "res://scenes/levels/prologo.tscn"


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


## House fronts and walls close both sides of the streets and the square, and limits their two
## ends: the real player, pushed outwards from all along the way, never gets out.
func test_cusi_cannot_leave_the_streets() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	await runner.simulate_frames(3)
	var player: PlayerController = level.player
	player.set_physics_process(false)
	var path: PackedVector2Array = level.layout.path
	for i: int in path.size() - 1:
		var steps: int = maxi(1, int(path[i].distance_to(path[i + 1]) / 2.0))
		for k: int in steps:
			var from: Vector2 = path[i].lerp(path[i + 1], float(k) / steps)
			for turn: int in 8:
				var way: Vector2 = Vector2.from_angle(turn * TAU / 8.0 + 0.2)
				player.global_position = level.to_global_point(from) + Vector3.UP * 0.2
				player.velocity = Vector3.ZERO
				var push: Vector3 = level.sector.global_basis * Vector3(way.x, 0, way.y)
				for step: int in 60:
					player.velocity = push * 12.0 + Vector3.UP * (player.velocity.y - 0.16)
					player.move_and_slide()
				var at: Vector3 = level.sector.to_local(player.global_position)
				var label: String = "from %s towards %s he got to %s" % [from, way, at]
				var square: bool = absf(at.x) < 18.6 and absf(at.z) < 14.6
				var off: float = level.layout.distance_to_path(Vector2(at.x, at.z))
				assert_bool(square or off < 3.4).override_failure_message(label).is_true()
				assert_float(absf(at.z)).override_failure_message(label).is_less(64.5)


## It is a city: full houses along the way and roofs all round, off the way.
func test_it_is_a_city() -> void:
	var layout := load("res://resources/levels/prologo_layout.tres") as SectorLayout
	assert_int(layout.houses.size()).is_greater_equal(35)
	assert_int(layout.outskirts.size()).is_greater_equal(200)
	for h: Vector3 in layout.outskirts:
		var label: String = "far house at (%.0f, %.0f)" % [h.x, h.y]
		var gap: float = layout.distance_to_path(Vector2(h.x, h.y))
		assert_float(gap).override_failure_message(label).is_greater(4.0)

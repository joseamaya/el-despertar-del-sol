extends GdUnitTestSuite
## The prologue's street (F8 task 8): walking the wrong way from the start, or past
## Vicaquirao, Cusi met the end of the ground and fell for ever (F11, the developer's
## review). A wall closes each end, as in the other levels.

const SCENE: String = "res://scenes/levels/prologo.tscn"
## How far from the start, along the street, the ground ends (half the layout's length).
const RAY_LENGTH: float = 20.0


func _blocked(level: SectorLevel, from: Vector2, toward_z: float) -> bool:
	var layout: SectorLayout = level.layout
	var y: float = layout.height_at(from.x, from.y) + 0.8
	var a: Vector3 = level.sector.to_global(Vector3(from.x, y, from.y))
	var b: Vector3 = level.sector.to_global(
		Vector3(from.x, y, from.y + signf(toward_z) * RAY_LENGTH)
	)
	var query := PhysicsRayQueryParameters3D.create(a, b)
	query.exclude = [level.player.get_rid()]
	return not level.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func test_both_ends_of_the_street_are_closed() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(3)
	var level := runner.find_child("SectorLevel") as SectorLevel
	var layout: SectorLayout = level.layout
	for x: float in [-18.0, -8.0, 0.0, 8.0, 18.0]:
		# Behind the start.
		assert_bool(_blocked(level, Vector2(x, layout.start.y), 1.0)).is_true()
		# Past Vicaquirao and the end of the street.
		assert_bool(_blocked(level, Vector2(x, layout.ending.y + 1.0), -1.0)).is_true()
	# Nothing in the way between the start and Vicaquirao.
	var to_mentor: float = layout.mentor.y - layout.start.y
	assert_float(to_mentor).is_less(0.0)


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


## The street is in the Cusco (F15): houses all round it, clear of the roads that go on past
## the walls, and no other city down in the valley, as the one seen from Carmenca.
func test_the_street_is_inside_the_city() -> void:
	var layout := load("res://resources/levels/prologo_layout.tres") as SectorLayout
	var quarters: Dictionary[Vector2i, int] = {}
	for h: Vector3 in layout.outskirts:
		var at := Vector2(h.x, h.y)
		quarters[Vector2i(signi(int(h.x)), signi(int(h.y)))] = 1
		var label: String = "far house at (%.0f, %.0f)" % [h.x, h.y]
		assert_float(layout.distance_to_path(at)).override_failure_message(label).is_greater(4.0)
		var in_street: bool = absf(h.x) < 23.0 and h.y > -79.0 and h.y < 77.0
		assert_bool(in_street).override_failure_message(label).is_false()
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			assert_bool(quarters.has(Vector2i(x, z))).is_true()
	var far := load("res://resources/levels/prologo_backdrop.tres") as BackdropLayout
	var hub := load("res://resources/levels/centro_backdrop.tres") as BackdropLayout
	assert_int(far.houses).is_less_equal(hub.houses)
	assert_float(far.floor_height).is_equal(hub.floor_height)

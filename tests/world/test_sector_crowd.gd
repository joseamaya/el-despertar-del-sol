extends GdUnitTestSuite
## Integration: the people of Carmenca (F4 task 12c). Everyone is placed on the ground
## with their look and clip, with a body on the characters' layer (F8 task 11), nobody
## casts shadows or can be locked on; the
## family is not there until the first skirmish (after the training), then walks its route
## down past the lookout and leaves once out of sight, while the
## ones who stayed are still there; only those near the camera are drawn and animated.

const SCENE: String = "res://scenes/levels/carmenca.tscn"

var _runner: GdUnitSceneRunner
var _level: SectorLevel
var _crowd: SectorCrowd


func before_test() -> void:
	_runner = scene_runner(SCENE)
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_crowd = _runner.find_child("Crowd") as SectorCrowd
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await _frames(5)


func after_test() -> void:
	Engine.time_scale = 1.0


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _walkers() -> Array[int]:
	var out: Array[int] = []
	for i: int in _crowd.people.people.size():
		if _crowd.people.people[i].route.size() >= 2:
			out.append(i)
	return out


func test_everyone_is_there_on_the_ground_and_cheap() -> void:
	var people: Array[SectorPerson] = _crowd.people.people
	assert_int(_crowd.count()).is_equal(people.size())
	assert_int(_walkers().size()).is_greater_equal(3)
	for i: int in people.size():
		var body: Node3D = _crowd.body(i)
		var start: Vector2 = people[i].route[0] if i in _walkers() else people[i].at
		var ground: Vector3 = _level.to_global_point(start)
		var off: float = absf(body.global_position.y - ground.y)
		assert_float(off).override_failure_message("person %d: %.2f m" % [i, off]).is_less(0.6)
		var solids: Array[Node] = body.find_children("*", "CollisionObject3D", true, false)
		assert_int(solids.size()).is_equal(1)
		assert_int((solids[0] as CollisionObject3D).collision_layer).is_equal(
			SectorCrowd.CHARACTER_LAYER
		)
		for node: Node in body.find_children("*", "GeometryInstance3D", true, false):
			var g := node as GeometryInstance3D
			assert_int(g.cast_shadow).is_equal(GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
			assert_float(g.visibility_range_end).is_greater(0.0)
		# Clothes from Blender (F14), or pieces while a look has none.
		var worn: String = (
			CharacterGarments.NODE if people[i].look.clothes != null else CharacterOutfit.PIECES
		)
		var outfit: Node = body.find_child(worn, true, false)
		assert_object(outfit).override_failure_message("person %d look" % i).is_not_null()
		var anim := body.find_child("AnimationPlayer", true, false) as AnimationPlayer
		var playing: StringName = anim.current_animation
		assert_bool(playing in [people[i].clip, _crowd.people.walk_clip]).is_true()


func test_the_family_walks_down_and_leaves_once_out_of_sight() -> void:
	var walkers: Array[int] = _walkers()
	var first: int = walkers[0]
	var route: PackedVector2Array = _crowd.people.people[first].route
	var start: Vector3 = _crowd.body(first).global_position
	var left: Array[int] = []
	_crowd.person_left.connect(func(i: int) -> void: left.append(i))
	_crowd.set_off()
	Engine.time_scale = 8.0
	await _frames(int(4.0 * 60.0 / 8.0))
	# Under way: moved, and walking.
	var anim := _crowd.body(first).find_child("AnimationPlayer", true, false) as AnimationPlayer
	assert_str(String(anim.current_animation)).is_equal(String(_crowd.people.walk_clip))
	assert_float(_crowd.body(first).global_position.distance_to(start)).is_greater(2.0)
	# Look away from the end of the route, then give them time to get there.
	var away := Camera3D.new()
	_runner.scene().add_child(away)
	var end: Vector3 = _level.to_global_point(route[route.size() - 1])
	away.look_at_from_position(end + Vector3(0, 2, 0), end + (end - start).normalized() * 50.0)
	away.make_current()
	var length: float = 0.0
	for k: int in range(1, route.size()):
		length += route[k].distance_to(route[k - 1])
	var seconds: float = length / _crowd.people.walk_speed + 12.0
	for f: int in int(seconds * 60.0 / 8.0):
		if left.size() == walkers.size():
			break
		await _frames(1)
	left.sort()
	assert_array(left).is_equal(walkers)
	for i: int in _crowd.people.people.size():
		if not i in walkers:
			assert_object(_crowd.body(i)).override_failure_message("stayed %d" % i).is_not_null()


func test_people_cannot_be_locked_on() -> void:
	for i: int in _crowd.count():
		var areas: Array[Node] = _crowd.body(i).find_children("*", "Area3D", true, false)
		assert_array(areas).is_empty()


func test_only_the_people_near_the_camera_are_drawn_and_animated() -> void:
	await _frames(int(SectorCrowd.CULL_INTERVAL * 60.0) + 5)
	var eye: Vector3 = get_viewport().get_camera_3d().global_position
	var near: int = 0
	var far: int = 0
	for i: int in _crowd.count():
		var body: Node3D = _crowd.body(i)
		var close: bool = body.global_position.distance_to(eye) <= _crowd.people.draw_distance
		# The family is not there yet.
		close = close and not (_crowd.is_held() and i in _walkers())
		assert_bool(_crowd.is_active(i)).override_failure_message("person %d" % i).is_equal(close)
		var anim := body.find_child("AnimationPlayer", true, false) as AnimationPlayer
		assert_bool(anim.active).is_equal(close)
		near += 1 if close else 0
		far += 0 if close else 1
	# At the lookout: the loyal warriors are close, the elders down in the houses are not.
	assert_int(near).is_greater(0)
	assert_int(far).is_greater(0)


func test_the_family_comes_only_when_the_first_skirmish_starts() -> void:
	var slice := _runner.find_child("SliceDirector") as SliceDirector
	var talk := _runner.find_child("DialoguePlayer") as DialoguePlayer
	Engine.time_scale = 8.0
	await _frames(int(20.0 * 60.0 / 8.0))
	# Opening (and training): nobody walks, nobody is seen.
	assert_bool(_crowd.is_held()).is_true()
	for i: int in _walkers():
		assert_bool(_crowd.is_active(i)).is_false()
		var start: Vector3 = _level.to_global_point(_crowd.people.people[i].route[0])
		assert_float(_crowd.body(i).global_position.distance_to(start)).is_less(1.0)
	slice.flow.set_flag(&"skip_training")
	slice.skip_intro()
	while talk.is_playing():
		talk.advance()
	await _frames(2)
	assert_int(slice.flow.current().kind).is_equal(SliceStep.Kind.ENCOUNTER)
	assert_int(slice.flow.current().zone).is_equal(_crowd.people.start_zone)
	assert_bool(_crowd.is_held()).is_false()
	var first: int = _walkers()[0]
	var start: Vector3 = _crowd.body(first).global_position
	await _frames(int(3.0 * 60.0 / 8.0))
	assert_float(_crowd.body(first).global_position.distance_to(start)).is_greater(1.0)


## F8 task 11: Cusi cannot walk through them, and a walker waits while he is in the way.
func test_a_walker_waits_for_cusi_and_goes_on() -> void:
	var first: int = _walkers()[0]
	_crowd.set_off()
	Engine.time_scale = 8.0
	await _frames(int(3.0 * 60.0 / 8.0))
	var body: Node3D = _crowd.body(first)
	var player := _runner.find_child("Player") as PlayerController
	var ahead: Vector3 = body.global_position + body.global_basis.z * 1.0
	player.global_position = ahead + Vector3.UP * 0.1
	Engine.time_scale = 1.0
	await _frames(3)
	var held: Vector3 = body.global_position
	# Less than its patience: it waits.
	await _frames(30)
	assert_float(body.global_position.distance_to(held)).is_less(0.05)
	player.global_position = ahead + body.global_basis.x * 6.0 + Vector3.UP * 0.5
	await _frames(30)
	assert_float(body.global_position.distance_to(held)).is_greater(0.5)


## F10 task 11 (F9 debt 7): if Cusi stays in the way, the walker goes round him, without
## walking through him, and carries on along its route.
func test_a_walker_goes_round_cusi_if_he_stays_in_the_way() -> void:
	var first: int = _walkers()[0]
	_crowd.set_off()
	Engine.time_scale = 8.0
	# On the last stretch, straight to the end of the route: the family's route zigzags down
	# the terraces before it (F11 task 3c), and there "nearer the end" means nothing.
	await _frames(int(25.0 * 60.0 / 8.0))
	Engine.time_scale = 1.0
	var body: Node3D = _crowd.body(first)
	var player := _runner.find_child("Player") as PlayerController
	var ahead: Vector3 = body.global_position + body.global_basis.z * 1.0
	player.global_position = ahead + Vector3.UP * 0.1
	await _frames(3)
	var start: Vector3 = body.global_position
	var route: PackedVector2Array = _crowd.people.people[first].route
	var goal: Vector3 = _level.to_global_point(route[route.size() - 1])
	var nearest: float = INF
	for i: int in int((_crowd.people.yield_patience + 3.0) * 60.0):
		await get_tree().physics_frame
		var to: Vector3 = player.global_position - body.global_position
		nearest = minf(nearest, Vector2(to.x, to.z).length())
	# Past Cusi and nearer the end of its route, never through him.
	assert_float(body.global_position.distance_to(start)).is_greater(1.5)
	var start_left: float = Vector2(goal.x - start.x, goal.z - start.z).length()
	var left := Vector2(goal.x - body.global_position.x, goal.z - body.global_position.z)
	assert_float(left.length()).is_less(start_left - 1.0)
	assert_float(nearest).is_greater(0.5)


## With no detour width the walker waits for Cusi as long as he stays (as before F10).
func test_with_no_detour_the_walker_waits() -> void:
	var first: int = _walkers()[0]
	# A copy: the people resource is shared with the other tests.
	_crowd.people = _crowd.people.duplicate() as SectorPeople
	_crowd.people.detour_width = 0.0
	_crowd.set_off()
	Engine.time_scale = 8.0
	await _frames(int(3.0 * 60.0 / 8.0))
	var body: Node3D = _crowd.body(first)
	var player := _runner.find_child("Player") as PlayerController
	player.global_position = body.global_position + body.global_basis.z * 1.0 + Vector3.UP * 0.1
	await _frames(3)
	var held: Vector3 = body.global_position
	await _frames(60)
	assert_float(body.global_position.distance_to(held)).is_less(0.05)


## A wall on Cusi's side (layout world layer), parallel to the walker's way.
func _wall_beside(cusi: Vector3, side: Vector3, ahead: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = SectorBuilder.WORLD_LAYER
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.3, 2.0, 5.0)
	shape.shape = box
	body.add_child(shape)
	_level.add_child(body)
	body.global_position = cusi + side * _crowd.people.detour_width + Vector3.UP * 0.8
	body.look_at(body.global_position + ahead, Vector3.UP)


## Stops the first walker on the last stretch with Cusi dead ahead. Returns [body, side].
func _blocked_walker() -> Array:
	var first: int = _walkers()[0]
	_crowd.set_off()
	Engine.time_scale = 8.0
	await _frames(int(25.0 * 60.0 / 8.0))
	Engine.time_scale = 1.0
	var body: Node3D = _crowd.body(first)
	var ahead: Vector3 = body.global_basis.z
	ahead.y = 0.0
	ahead = ahead.normalized()
	var player := _runner.find_child("Player") as PlayerController
	player.global_position = body.global_position + ahead * 1.0 + Vector3.UP * 0.1
	await _frames(3)
	return [body, ahead]


## F11 task 9 (F10 debt 5): with a wall on each side of Cusi, the walker does not go
## through it: it waits.
func test_a_walker_walled_in_waits_instead_of_going_through() -> void:
	var got: Array = await _blocked_walker()
	var body: Node3D = got[0]
	var ahead: Vector3 = got[1]
	var player := _runner.find_child("Player") as PlayerController
	var side: Vector3 = ahead.cross(Vector3.UP)
	_wall_beside(player.global_position, side, ahead)
	_wall_beside(player.global_position, -side, ahead)
	await _frames(3)
	var held: Vector3 = body.global_position
	await _frames(int((_crowd.people.yield_patience + 2.0) * 60.0))
	assert_float(body.global_position.distance_to(held)).is_less(0.05)


## With a wall on one side, it goes round on the other.
func test_a_walker_goes_round_on_the_open_side() -> void:
	var got: Array = await _blocked_walker()
	var body: Node3D = got[0]
	var ahead: Vector3 = got[1]
	var player := _runner.find_child("Player") as PlayerController
	var side: Vector3 = ahead.cross(Vector3.UP)
	# The side it would take first: away from Cusi, or its right if he is dead ahead.
	if (player.global_position - body.global_position).dot(side) > 0.0:
		side = -side
	_wall_beside(player.global_position, side, ahead)
	await _frames(3)
	var start: Vector3 = body.global_position
	var furthest: float = -INF
	for i: int in int((_crowd.people.yield_patience + 3.0) * 60.0):
		await get_tree().physics_frame
		furthest = maxf(furthest, (body.global_position - start).dot(-side))
	assert_float(body.global_position.distance_to(start)).is_greater(1.5)
	assert_float(furthest).is_greater(0.5)


## F11 task 3c (the developer's review): climbing the terraces, Cusi never met the family,
## who came in from the side, far below him. Now they come down the path he climbs.
func test_the_family_comes_down_the_path_cusi_climbs() -> void:
	var layout: SectorLayout = _level.layout
	for i: int in _walkers():
		var route: PackedVector2Array = _crowd.people.people[i].route
		var on_path: int = 0
		for point: Vector2 in route:
			if layout.distance_to_path(point) < 1.0:
				on_path += 1
		assert_int(on_path).override_failure_message("walker %d" % i).is_greater_equal(4)
		# They start above the lookout, up the terraces, not beside it.
		assert_float(route[0].y).is_less(layout.start.y - 25.0)


## Vicaquirao at the top of the way up (sample of the prologue): out of sight, he stays.
func test_who_stays_does_not_leave_at_the_end() -> void:
	var walker: int = _walkers()[0]
	var person := _crowd.people.people[walker].duplicate() as SectorPerson
	person.stays = true
	_crowd.people = _crowd.people.duplicate() as SectorPeople
	_crowd.people.people = _crowd.people.people.duplicate()
	_crowd.people.people[walker] = person
	_crowd._next[walker] = person.route.size()
	_crowd.body(walker).global_position += Vector3.UP * 500.0
	for frame: int in 20:
		await get_tree().physics_frame
	assert_object(_crowd.body(walker)).is_not_null()


## The solids near `at` that belong to person `index`, as the physics server sees them.
func _solid_at(index: int, at: Vector3) -> bool:
	var query := PhysicsPointQueryParameters3D.new()
	query.position = at + Vector3.UP * 0.9
	query.collision_mask = SectorCrowd.CHARACTER_LAYER
	for hit: Dictionary in _level.get_world_3d().direct_space_state.intersect_point(query):
		if _crowd.body(index).is_ancestor_of(hit.collider as Node):
			return true
	return false


func test_the_body_of_a_walker_goes_with_them() -> void:
	# Left behind, the family's bodies were invisible walls on the stairs Cusi climbs.
	var walker: int = _walkers()[0]
	_crowd.set_off()
	await _frames(3)
	var start: Vector3 = _crowd.body(walker).global_position
	assert_bool(_solid_at(walker, start)).is_true()
	await _frames(150)
	var now: Vector3 = _crowd.body(walker).global_position
	assert_float(now.distance_to(start)).is_greater(1.5)
	assert_bool(_solid_at(walker, now)).is_true()
	assert_bool(_solid_at(walker, start)).is_false()

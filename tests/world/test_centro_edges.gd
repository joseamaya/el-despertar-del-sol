extends GdUnitTestSuite
## The edges of the hub (F14): the Cusco lies on a slope that opens to the valley, not in a pit
## between cliffs with houses on top. Low terraces to the north, the ground falling away to
## the south, low banks past the streams; and Cusi still cannot leave.

const LAYOUT: String = "res://resources/levels/centro_layout.tres"
const SCENE: String = "res://scenes/levels/centro.tscn"
## A terrace wall no taller than a person, and the bank of a stream.
const MAX_STEP: float = 1.7
const MAX_BANK: float = 3.0
## Where Cusi can be: past the streams' far edge and past each end there is no way.
const INSIDE: Rect2 = Rect2(-54.0, -65.5, 108.0, 129.0)

var _layout: SectorLayout


func before_test() -> void:
	_layout = load(LAYOUT) as SectorLayout


## The ground never jumps more than a low terrace within two metres, along the slope.
func test_no_cliff_above_or_below_the_town() -> void:
	for x: int in range(-100, 101, 10):
		for z: int in range(-118, 118):
			var step: float = absf(_layout.height_at(x, z + 2.0) - _layout.height_at(x, z))
			(
				assert_float(step)
				. override_failure_message("a cliff of %.1f m at (%d, %d)" % [step, x, z])
				. is_less(MAX_STEP + 0.3)
			)


func test_the_banks_past_the_streams_are_low() -> void:
	assert_float(_layout.side_max_rise).is_less(MAX_BANK)
	for step: Vector3 in _layout.terrace_steps():
		assert_float(step.z - step.y).is_less(MAX_STEP)


func test_it_climbs_to_carmenca_and_falls_to_the_valley() -> void:
	assert_float(_layout.height_at(0, -115)).is_greater(_layout.height_at(0, -60) + 6.0)
	assert_float(_layout.height_at(0, 115)).is_less(_layout.height_at(0, 60) - 3.0)


## The far houses do not hang over a terrace's edge nor stand on the roads.
func test_the_far_houses_stand_clear_of_steps_and_roads() -> void:
	for h: Vector3 in _layout.outskirts:
		var label: String = "far house at (%.0f, %.0f)" % [h.x, h.y]
		(
			assert_float(_layout.distance_to_path(Vector2(h.x, h.y)))
			. override_failure_message(label)
			. is_greater(4.0)
		)
		for step: Vector3 in _layout.terrace_steps():
			var gap: float = absf(h.y - (step.x - 0.5))
			assert_float(gap).override_failure_message(label).is_greater(2.8)


## By the navmesh: from the arrival, no path leads to any far house.
func test_no_way_out_by_the_navmesh() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	for i: int in 10:
		await get_tree().physics_frame
	var map: RID = level.get_world_3d().navigation_map
	var from: Vector3 = level.to_global_point(_layout.start)
	var goals: PackedVector2Array = [Vector2(-12, -110), Vector2(25, 110)]
	for h: Vector3 in _layout.outskirts:
		goals.append(Vector2(h.x, h.y))
	for goal: Vector2 in goals:
		var path: PackedVector3Array = NavigationServer3D.map_get_path(
			map, from, level.to_global_point(goal), true
		)
		for p: Vector3 in path:
			var at: Vector3 = level.sector.to_local(p)
			(
				assert_bool(INSIDE.has_point(Vector2(at.x, at.z)))
				. override_failure_message("a way out at (%.1f, %.1f)" % [at.x, at.z])
				. is_true()
			)


## And by touch: from every metre near the edge something solid as wide as Cusi stops a body
## going outwards, at any angle, before it leaves. Roads and stream beds included.
func test_something_solid_stops_cusi_all_round() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	var level := runner.find_child("SectorLevel") as SectorLevel
	for i: int in 3:
		await get_tree().physics_frame
	var body := PhysicsShapeQueryParameters3D.new()
	var ball := SphereShape3D.new()
	ball.radius = 0.35
	body.shape = ball
	body.collision_mask = SectorBuilder.WORLD_LAYER | SectorBuilder.LIMIT_LAYER
	var space: PhysicsDirectSpaceState3D = level.get_world_3d().direct_space_state
	for t: Vector4 in _tries():
		for turn: float in [-0.7, 0.0, 0.7]:
			var from: Vector3 = level.to_global_point(Vector2(t.x, t.y)) + Vector3.UP * 0.6
			var way: Vector2 = Vector2(t.z, t.w).rotated(turn)
			var motion: Vector3 = level.sector.global_basis * Vector3(way.x, 0, way.y) * 10.0
			body.transform = Transform3D(Basis(), from)
			body.motion = motion
			var reach: float = space.cast_motion(body)[0]
			var at: Vector3 = level.sector.to_local(from + motion * reach)
			(
				assert_bool(reach < 1.0 and INSIDE.has_point(Vector2(at.x, at.z)))
				. override_failure_message(
					"from (%.0f, %.0f) out to (%.1f, %.1f)" % [t.x, t.y, at.x, at.z]
				)
				. is_true()
			)


## Points by the edge and the way out of each: (x, z, direction x, direction z).
func _tries() -> Array[Vector4]:
	var out: Array[Vector4] = []
	for x: int in range(-51, 52):
		out.append(Vector4(x, -61, 0, -1))
		out.append(Vector4(x, 60, 0, 1))
	for z: int in range(-60, 60, 2):
		out.append(Vector4(-50, z, -1, 0))
		out.append(Vector4(50, z, 1, 0))
	return out

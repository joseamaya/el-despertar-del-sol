extends GdUnitTestSuite
## The hills on the sides of the missions and Carmenca (F15): the corridor keeps its
## shape, the bank at their foot always stops Cusi, and he cannot walk off any end of a level.

const MISSIONS: Array[String] = ["provisiones", "presos", "disputa", "combate", "carmenca"]
## Rise over run Cusi cannot climb (45°), with some margin.
const STEEP: float = 1.3
## Metres between one push against the edges and the next.
const STRIDE: int = 9


func _layout(mission: String) -> SectorLayout:
	return load("res://resources/levels/%s_layout.tres" % mission) as SectorLayout


func test_every_mission_has_its_own_hills() -> void:
	var seeds: Array[int] = []
	for mission: String in MISSIONS:
		var hills: HillTuning = _layout(mission).hills
		assert_object(hills).override_failure_message(mission).is_not_null()
		assert_array(seeds).not_contains([hills.seed])
		seeds.append(hills.seed)


func test_the_ground_where_cusi_walks_is_untouched() -> void:
	for mission: String in MISSIONS:
		var layout: SectorLayout = _layout(mission)
		var end: int = int(layout.size.y * 0.5)
		for z: int in range(-end, end + 1, 5):
			var half: float = layout.corridor_half_width(z)
			if half <= 0.0:
				continue  # The town's far end: the hills close it.
			for share: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
				assert_float(layout.side_height(half * share, z, half)).is_equal(0.0)


## Going out from any point of the edge there is a bank too steep and too tall to climb.
func test_the_bank_holds_all_along_both_sides() -> void:
	for mission: String in MISSIONS:
		var hills: HillTuning = _layout(mission).hills
		for side: float in [-1.0, 1.0]:
			for z: int in range(-140, 141):
				var climbed: float = 0.0
				var out: float = 0.0
				while out < hills.wander + 4.0:
					var step: float = hills.height(out + 0.1, side, z) - hills.height(out, side, z)
					if step / 0.1 > STEEP:
						climbed += step
					out += 0.1
				(
					assert_float(climbed)
					. override_failure_message("%s: low bank at %d, %d" % [mission, side, z])
					. is_greater(HillTuning.MIN_BANK - 0.45)
				)


## The crest goes up and down: that is what the straight cuts lacked.
func test_the_crest_is_not_a_ruled_line() -> void:
	for mission: String in MISSIONS:
		var hills: HillTuning = _layout(mission).hills
		var low: float = INF
		var high: float = 0.0
		for z: int in range(-60, 61, 5):
			var crest: float = hills.height(35.0, 1.0, z)
			low = minf(low, crest)
			high = maxf(high, crest)
		assert_float(high - low).override_failure_message(mission).is_greater(2.0)


func test_cusi_cannot_leave_the_valley() -> void:
	await _push_all_round("mision_provisiones")


func test_cusi_cannot_leave_the_gorge() -> void:
	await _push_all_round("mision_presos")


func test_cusi_cannot_leave_the_town() -> void:
	await _push_all_round("mision_disputa")


func test_cusi_cannot_leave_the_slope() -> void:
	await _push_all_round("mision_combate")


## The prologue's street has no hills: low walls and, across its roads, limits.
func test_cusi_cannot_leave_the_street_of_the_prologue() -> void:
	await _push_all_round("prologo", -76.0, 80.0)


## Carmenca ends in a bank across the way, before the edge of the ground.
func test_cusi_cannot_leave_carmenca() -> void:
	await _push_all_round("carmenca", -152.0)


## Where a side stands farther out, the terrace wall reaches it: no gap to slip through.
func test_the_terrace_walls_reach_the_hills() -> void:
	var layout: SectorLayout = _layout("carmenca")
	assert_int(layout.terrace_steps().size()).is_greater(3)
	for step: Vector3 in layout.terrace_steps():
		for side: float in [-1.0, 1.0]:
			var reach: float = layout.side_reach(side, step.x, step.z - step.y)
			assert_float(layout.height_at(side * (reach + 0.2), step.x)).is_greater_equal(
				step.z - 0.1
			)


## Up on the hills the ground does not jump at each terrace.
func test_the_terrace_steps_fade_out_up_the_hills() -> void:
	var layout: SectorLayout = _layout("carmenca")
	for step: Vector3 in layout.terrace_steps():
		var x: float = layout.corridor_half_width(step.x) + layout.hills.wander + 12.0
		var jump: float = layout.height_at(x, step.x - 1.0) - layout.height_at(x, step.x)
		assert_float(absf(jump)).is_less((step.z - step.y) * 0.6)


func test_cusi_cannot_leave_the_spring() -> void:
	await _push_all_round("susurpuquio")


## Runs the real player outwards from near every edge: he must stay on the sector, and no
## farther out than the foot of the hills.
## `top`: from where to push uphill, if not from the upper edge.
## `edge`: how far along the sector he may get, if less than its end.
func _push_all_round(scene: String, top: float = INF, edge: float = INF) -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/levels/%s.tscn" % scene)
	var level := runner.find_child("SectorLevel") as SectorLevel
	for i: int in 3:
		await get_tree().physics_frame
	var player := (
		runner.scene().find_children("*", "PlayerController", true, false)[0] as PlayerController
	)
	player.set_physics_process(false)
	var layout: SectorLayout = level.layout
	var end: float = minf(layout.size.y * 0.5, edge)
	var wander: float = layout.hills.wander if layout.hills != null else 0.0
	for t: Vector4 in _tries(layout, top):
		player.global_position = level.to_global_point(Vector2(t.x, t.y)) + Vector3.UP * 0.2
		player.velocity = Vector3.ZERO
		var way: Vector3 = level.sector.global_basis * Vector3(t.z, 0, t.w)
		for i: int in 150:
			player.velocity = way * 6.0 + Vector3.UP * (player.velocity.y - 0.16)
			player.move_and_slide()
		var at: Vector3 = level.sector.to_local(player.global_position)
		var label: String = "%s: from %s he got to %s" % [scene, t, at]
		assert_float(absf(at.z)).override_failure_message(label).is_less(end - 0.5)
		(
			assert_float(absf(at.x) - layout.corridor_half_width(at.z))
			. override_failure_message(label)
			. is_less(wander + 3.0)
		)
		assert_float(at.y).override_failure_message(label).is_greater(layout.profile_at(at.z) - 2.0)


## Where to push from and which way: (x, z, way x, way z), along both sides and both ends.
func _tries(layout: SectorLayout, highest: float) -> Array[Vector4]:
	var tries: Array[Vector4] = []
	var top: float = -layout.size.y * 0.5 + 12.0 if is_inf(highest) else highest
	var low: float = layout.boundary_walls[0].y - 2.0
	for z: int in range(int(top), int(low), STRIDE):
		var half: float = layout.corridor_half_width(z) - 1.0
		if half < 2.0:
			continue
		for side: float in [-1.0, 1.0]:
			for turn: float in [-0.5, 0.5]:
				var way: Vector2 = Vector2(side, 0).rotated(turn)
				tries.append(Vector4(side * half, z, way.x, way.y))
	# Slanting into the lower corners from farther back, where a short wall leaves a gap.
	for back: float in [3.0, 5.0, 7.0]:
		var edge: float = layout.corridor_half_width(low - back) - 0.8
		for side: float in [-1.0, 1.0]:
			var way: Vector2 = Vector2(0, 1).rotated(-0.6 * side)
			tries.append(Vector4(side * edge, low - back, way.x, way.y))
	for z: float in [top, low]:
		var half: float = layout.corridor_half_width(z) - 1.0
		var x: float = -half
		while x <= half:
			for turn: float in [-0.6, 0.0, 0.6]:
				var way: Vector2 = Vector2(0, signf(z)).rotated(turn)
				tries.append(Vector4(x, z, way.x, way.y))
			x += 6.0
	return tries

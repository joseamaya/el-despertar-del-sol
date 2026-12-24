extends GdUnitTestSuite
## Cusi cannot walk off any end of the missions nor of Susurpuquio (0.4).

## Metres between one push against the edges and the next.
const STRIDE: int = 9


func test_cusi_cannot_leave_the_valley() -> void:
	await _push_all_round("mision_provisiones")


func test_cusi_cannot_leave_the_gorge() -> void:
	await _push_all_round("mision_presos")


func test_cusi_cannot_leave_the_town() -> void:
	await _push_all_round("mision_disputa")


func test_cusi_cannot_leave_the_slope() -> void:
	await _push_all_round("mision_combate")


func test_cusi_cannot_leave_the_spring() -> void:
	await _push_all_round("susurpuquio")


## Runs the real player outwards from near every edge: he must stay on the sector, and no
## farther out than the foot of the sides.
func _push_all_round(scene: String) -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/levels/%s.tscn" % scene)
	var level := runner.find_child("SectorLevel") as SectorLevel
	for i: int in 3:
		await get_tree().physics_frame
	var player := (
		runner.scene().find_children("*", "PlayerController", true, false)[0] as PlayerController
	)
	player.set_physics_process(false)
	var layout: SectorLayout = level.layout
	var end: float = layout.size.y * 0.5
	for t: Vector4 in _tries(layout):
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
			. is_less(3.0)
		)
		assert_float(at.y).override_failure_message(label).is_greater(layout.profile_at(at.z) - 2.0)


## Where to push from and which way: (x, z, way x, way z), along both sides and both ends.
func _tries(layout: SectorLayout) -> Array[Vector4]:
	var tries: Array[Vector4] = []
	var top: float = -layout.size.y * 0.5 + 12.0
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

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

extends GdUnitTestSuite
## People walked into the foot of the crags (F15): in every level with a body for its crags,
## it is as wide as the stone, and no place where someone stands is inside one.

const LEVELS: PackedStringArray = [
	"prologo", "carmenca", "mision_provisiones", "mision_disputa", "mision_combate", "susurpuquio"
]
## Looked at from afar: nobody goes there.
const ONLY_SEEN: Array[StringName] = [&"Fuegos"]


func test_the_body_is_as_wide_as_the_stone() -> void:
	for level: String in LEVELS:
		await _check(level)


func _check(level_name: String) -> void:
	var path: String = "res://scenes/levels/%s.tscn" % level_name
	var level := scene_runner(path).find_child("SectorLevel") as SectorLevel
	await get_tree().physics_frame
	var checked: int = 0
	for node: Node in level.find_children("CragBody*", "StaticBody3D", true, false):
		var body := node as StaticBody3D
		var number: String = body.name.trim_prefix("CragBody")
		var crag := level.find_child("Crag" + number, true, false) as MeshInstance3D
		var hull := (body.get_child(0) as CollisionShape3D).shape as ConvexPolygonShape3D
		assert_object(hull).is_not_null()
		var solid := AABB(hull.points[0], Vector3.ZERO)
		for point: Vector3 in hull.points:
			solid = solid.expand(point)
		var stone: AABB = crag.mesh.get_aabb()
		assert_bool(solid.grow(0.05).encloses(stone)).is_true()
		checked += 1
	assert_int(checked).is_greater(0)
	var space: PhysicsDirectSpaceState3D = level.get_world_3d().direct_space_state
	for marker: Node in level.find_children("*", "Marker3D", true, false):
		if marker.name in ONLY_SEEN:
			continue
		var query := PhysicsPointQueryParameters3D.new()
		query.position = (marker as Marker3D).global_position + Vector3.UP
		for hit: Dictionary in space.intersect_point(query):
			(
				assert_str((hit["collider"] as Node).name)
				. override_failure_message(
					(
						"%s: %s is inside %s"
						% [level_name, marker.name, (hit["collider"] as Node).name]
					)
				)
				. not_contains("CragBody")
			)

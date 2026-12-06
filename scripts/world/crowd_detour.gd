class_name CrowdDetour
extends RefCounted
## Whether a walker can go round Cusi along a few points without passing through a wall
## (F11 task 9, F10 debt 5). The walkers have no physics of their own: before a detour,
## a ray at knee height checks each stretch against the world (terrain, houses, pirca).

## Height of the ray above the ground: under the top of the lowest pirca (0.75 m).
const KNEE: float = 0.5
## The biggest rise or drop between two points of a detour. A slope over a metre or two
## rises far less; more is a wall top or a terrace edge, found by the ground ray.
const MAX_STEP: float = 0.35


## Whether every stretch of `points` (ground positions, in order) is free of the world's
## collision at knee height, with no step up or down onto a wall or off a terrace.
static func is_clear(space: PhysicsDirectSpaceState3D, points: PackedVector3Array) -> bool:
	for i: int in points.size() - 1:
		if absf(points[i + 1].y - points[i].y) > MAX_STEP:
			return false
		var query := PhysicsRayQueryParameters3D.create(
			points[i] + Vector3.UP * KNEE,
			points[i + 1] + Vector3.UP * KNEE,
			SectorBuilder.WORLD_LAYER
		)
		if not space.intersect_ray(query).is_empty():
			return false
	return true

class_name SectorLines
extends RefCounted
## Broken lines of a layout (split from SectorLayout, F15): paths and streams, and values given
## by points along the sector.


## Distance from `xz` to `line` if it is under `best`, or `best`.
static func distance(xz: Vector2, line: PackedVector2Array, best: float) -> float:
	for i: int in line.size() - 1:
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		# Most pieces of a long line are too far up or down to matter.
		if xz.y < minf(a.y, b.y) - best or xz.y > maxf(a.y, b.y) + best:
			continue
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(xz, a, b)
		best = minf(best, xz.distance_to(near))
	return best


## X where `line` crosses `z`, or NAN if it does not.
static func x_at(line: PackedVector2Array, z: float) -> float:
	for i: int in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		if (a.y - z) * (b.y - z) <= 0.0 and not is_equal_approx(a.y, b.y):
			return lerpf(a.x, b.x, (z - a.y) / (b.y - a.y))
	return NAN


static func length(line: PackedVector2Array) -> float:
	var total: float = 0.0
	for i: int in range(line.size() - 1):
		total += line[i].distance_to(line[i + 1])
	return total


## Piecewise-linear interpolation over points already sorted by X (here: z); `eased`, in
## smooth curves from one to the next.
static func interpolate(pts: PackedVector2Array, at: float, eased: bool = false) -> float:
	if pts.is_empty():
		return 0.0
	if at <= pts[0].x:
		return pts[0].y
	for i: int in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		if at <= b.x:
			var t: float = 0.0 if is_equal_approx(a.x, b.x) else (at - a.x) / (b.x - a.x)
			return lerpf(a.y, b.y, smoothstep(0.0, 1.0, t) if eased else t)
	return pts[pts.size() - 1].y


static func sorted(points: PackedVector2Array) -> PackedVector2Array:
	var arr: Array[Vector2] = []
	for p: Vector2 in points:
		arr.append(p)
	arr.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	return PackedVector2Array(arr)

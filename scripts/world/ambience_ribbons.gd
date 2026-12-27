class_name AmbienceRibbons
extends RefCounted
## The strips SectorAmbience lays over the ground of a sector (F15): the trodden path and the
## running water. Meshes only; their shaders draw the edges and the flow.

const PATH_LIFT: float = 0.045
## How full of water the bed of a wild stream is (share of its depth).
const WILD_FILL: float = 0.25
## Metres to a free end where a line runs into another one: far enough not to round it.
const JOINED: float = 100.0


## The path and the roads as strips `half` m to each side, 1 m long pieces, UV.x across.
## Mitred at the bends, so no wedge opens on the outside. UV.y: metres to the nearest free
## end of the line, where the shader rounds the path off.
static func path(layout: SectorLayout, half: float, colour: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line: PackedVector2Array in layout.road_lines():
		var points := PackedVector2Array()
		for i: int in line.size() - 1:
			var pieces: int = maxi(1, int(line[i].distance_to(line[i + 1])))
			for k: int in pieces:
				points.append(line[i].lerp(line[i + 1], float(k) / pieces))
		points.append(line[line.size() - 1])
		var left := PackedVector3Array()
		var right := PackedVector3Array()
		var edges := PackedVector2Array()
		var ends := PackedFloat32Array()
		var piece: float = _piece_length(points)
		var start: float = 0.0 if is_free_end(layout, line, 0, half) else JOINED
		var end: float = 0.0 if is_free_end(layout, line, line.size() - 1, half) else JOINED
		for i: int in points.size():
			var dir: Vector2 = points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
			var side: Vector2 = Vector2(-dir.y, dir.x).normalized() * half
			var reach := Vector2(_reach(layout, points[i], -side), _reach(layout, points[i], side))
			left.append(_on_ground(layout, points[i] - side * reach.x))
			right.append(_on_ground(layout, points[i] + side * reach.y))
			ends.append(minf(start + i * piece, end + (points.size() - 1 - i) * piece))
			edges.append(Vector2(0.5 - reach.x * 0.5, 0.5 + reach.y * 0.5))
		for i: int in points.size() - 1:
			# Pieces that fold over a terrace wall: the stairs cover them.
			if absf(left[i].y - left[i + 1].y) > 0.5 or absf(right[i].y - right[i + 1].y) > 0.5:
				continue
			# The slope's own normal: a low sun lights the path like the ground beside it.
			var normal: Vector3 = (left[i + 1] - left[i]).cross(right[i] - left[i]).normalized()
			if normal.y < 0.0:
				normal = -normal
			for corner: Array in [
				[left[i], edges[i].x, ends[i]],
				[left[i + 1], edges[i + 1].x, ends[i + 1]],
				[right[i + 1], edges[i + 1].y, ends[i + 1]],
				[left[i], edges[i].x, ends[i]],
				[right[i + 1], edges[i + 1].y, ends[i + 1]],
				[right[i], edges[i].y, ends[i]],
			]:
				st.set_color(colour)
				st.set_normal(normal)
				st.set_uv(Vector2(corner[1] as float, corner[2] as float))
				st.add_vertex(corner[0] as Vector3)
	return st.commit()


## Whether point `index` of `line`, one of its ends, touches no other path or road.
static func is_free_end(
	layout: SectorLayout, line: PackedVector2Array, index: int, reach: float
) -> bool:
	for other: PackedVector2Array in layout.road_lines():
		if other == line:
			continue
		for i: int in other.size() - 1:
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(
				line[index], other[i], other[i + 1]
			)
			if line[index].distance_to(near) < reach:
				return false
	return true


## Mean length of the pieces of a line already cut in pieces of about 1 m.
static func _piece_length(points: PackedVector2Array) -> float:
	var total: float = 0.0
	for i: int in points.size() - 1:
		total += points[i].distance_to(points[i + 1])
	return total / maxi(1, points.size() - 1)


## Share of `side` the ribbon may take before the ground jumps: along a terrace it stops
## short of the wall instead of climbing it.
static func _reach(layout: SectorLayout, at: Vector2, side: Vector2) -> float:
	var level: float = layout.height_at(at.x, at.y)
	for share: float in [1.0, 0.8, 0.6, 0.4, 0.2]:
		var to: Vector2 = at + side * share
		if absf(layout.height_at(to.x, to.y) - level) < 0.35:
			return share
	return 0.0


static func _on_ground(layout: SectorLayout, xz: Vector2) -> Vector3:
	return Vector3(xz.x, layout.height_at(xz.x, xz.y) + PATH_LIFT, xz.y)


## Across the line at its point `i`, halfway between the stretches that meet there, so that
## their ribbons share an edge (each with its own left a notch on the outside of the bend).
static func _across(line: PackedVector2Array, i: int) -> Vector2:
	var before: Vector2 = line[maxi(i - 1, 0)].direction_to(line[maxi(i, 1)])
	var last: int = line.size() - 1
	var after: Vector2 = line[mini(i, last - 1)].direction_to(line[mini(i + 1, last)])
	return (before + after).normalized().orthogonal()


## The streams as ribbons `half` m to each side: UV.x across, UV.y metres along.
static func water(layout: SectorLayout, half: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line: PackedVector2Array in layout.streams:
		var along: float = 0.0
		for i: int in line.size() - 1:
			var length: float = line[i].distance_to(line[i + 1])
			var pieces: int = maxi(1, ceili(length / 2.0))
			var ends: Array[Vector2] = [_across(line, i), _across(line, i + 1)]
			for k: int in pieces:
				var strip: Array[Vector3] = []
				for e: int in 2:
					var share: float = float(k + e) / pieces
					var at: Vector2 = line[i].lerp(line[i + 1], share)
					var across: Vector2 = ends[0].lerp(ends[1], share)
					var y: float = layout.profile_at(at.y) - layout.stream_depth + 0.14
					var side: Vector2 = across * half
					if layout.wild:
						# Wider than the bed and higher: the ground itself draws the shore.
						y += layout.stream_depth * WILD_FILL
						side = across * (layout.stream_half_at(at.y) + layout.stream_bank * 0.6)
					strip.append(Vector3(at.x - side.x, y, at.y - side.y))
					strip.append(Vector3(at.x + side.x, y, at.y + side.y))
				var v0: float = along + length * k / pieces
				var v1: float = along + length * (k + 1) / pieces
				for corner: int in [0, 1, 3, 0, 3, 2]:
					st.set_normal(Vector3.UP)
					st.set_uv(Vector2(float(corner % 2), v0 if corner < 2 else v1))
					st.add_vertex(strip[corner])
			along += length
	return st.commit()

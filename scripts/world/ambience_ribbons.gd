class_name AmbienceRibbons
extends RefCounted
## The strips SectorAmbience lays over the ground of a sector (F15): the trodden path and the
## running water. Meshes only; their shaders draw the edges and the flow.

const PATH_LIFT: float = 0.045


## The path and the roads as strips `half` m to each side, 1 m long pieces, UV.x across.
## Mitred at the bends, so no wedge opens on the outside.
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
		for i: int in points.size():
			var dir: Vector2 = points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
			var side: Vector2 = Vector2(-dir.y, dir.x).normalized() * half
			var reach := Vector2(_reach(layout, points[i], -side), _reach(layout, points[i], side))
			left.append(_on_ground(layout, points[i] - side * reach.x))
			right.append(_on_ground(layout, points[i] + side * reach.y))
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
				[left[i], edges[i].x],
				[left[i + 1], edges[i + 1].x],
				[right[i + 1], edges[i + 1].y],
				[left[i], edges[i].x],
				[right[i + 1], edges[i + 1].y],
				[right[i], edges[i].y],
			]:
				st.set_color(colour)
				st.set_normal(normal)
				st.set_uv(Vector2(corner[1] as float, 0.0))
				st.add_vertex(corner[0] as Vector3)
	return st.commit()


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


## The streams as ribbons `half` m to each side: UV.x across, UV.y metres along.
static func water(layout: SectorLayout, half: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line: PackedVector2Array in layout.streams:
		var along: float = 0.0
		for i: int in line.size() - 1:
			var length: float = line[i].distance_to(line[i + 1])
			var pieces: int = maxi(1, ceili(length / 2.0))
			var side: Vector2 = (line[i + 1] - line[i]).normalized().orthogonal() * half
			for k: int in pieces:
				var strip: Array[Vector3] = []
				for e: int in 2:
					var at: Vector2 = line[i].lerp(line[i + 1], float(k + e) / pieces)
					var y: float = layout.profile_at(at.y) - layout.stream_depth + 0.14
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

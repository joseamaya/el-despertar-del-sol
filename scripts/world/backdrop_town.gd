class_name BackdropTown
extends RefCounted
## The town of the prologue seen from the hill (docs/fases/muestra-prologo.md): the very
## houses, way, water and streams of `BackdropLayout.town_layout`, round `town_centre`, and
## the way that climbs from it to the sector, with the last houses along it. The rest of the
## town is scattered round it without a plan (`scatter`).

## The way is drawn wider than it is: from far a real one would be a thread.
const WAY_WIDTH: float = 5.0
const RISE: float = 0.35
## No house of the town nearer than this to the way up, nor to another house.
const CLEAR_WAY: float = 7.0
const CLEAR_HOUSE: float = 7.5


## The ground as it is drawn: the far mesh has cells of tens of metres, so on the slope its
## faces pass well over or under `BackdropBuilder.height_at`.
class Ground:
	const BIN: float = 60.0

	var _faces: PackedVector3Array
	var _bins: Dictionary[Vector2i, PackedInt32Array] = {}

	func _init(mesh: ArrayMesh, area: Rect2) -> void:
		_faces = mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i: int in range(0, _faces.size(), 3):
			var box := Rect2(_flat(i), Vector2.ZERO).expand(_flat(i + 1)).expand(_flat(i + 2))
			if not box.intersects(area):
				continue
			var low := Vector2i((box.position / BIN).floor())
			var high := Vector2i((box.end / BIN).floor())
			for x: int in range(low.x, high.x + 1):
				for y: int in range(low.y, high.y + 1):
					var bin := Vector2i(x, y)
					var there: PackedInt32Array = _bins.get(bin, PackedInt32Array())
					there.append(i)
					_bins[bin] = there

	## Height at (x, z), or `otherwise` out of the area.
	func at(xz: Vector2, otherwise: float) -> float:
		for i: int in _bins.get(Vector2i((xz / BIN).floor()), PackedInt32Array()):
			var w: Vector3 = Geometry3D.get_triangle_barycentric_coords(
				Vector3(xz.x, 0, xz.y), _low(i), _low(i + 1), _low(i + 2)
			)
			if w.x >= -0.001 and w.y >= -0.001 and w.z >= -0.001:
				return _faces[i].y * w.x + _faces[i + 1].y * w.y + _faces[i + 2].y * w.z
		return otherwise

	func _flat(i: int) -> Vector2:
		return Vector2(_faces[i].x, _faces[i].z)

	func _low(i: int) -> Vector3:
		return Vector3(_faces[i].x, 0, _faces[i].z)


## The town of `town_layout` and the way up, before the haze: two meshes, houses and ground.
static func core(b: BackdropLayout, ground: Ground, house: ArrayMesh, p: PaletteTuning) -> Array:
	var town: SectorLayout = b.town_layout
	var houses := SurfaceTool.new()
	houses.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in town.houses.size():
		var h: Vector3 = town.houses[i]
		var size: Vector3 = town.house_size_at(i) / BackdropBuilder.HOUSE_SIZE
		_put(houses, house, b, ground, Vector2(h.x, h.y) + b.town_centre, h.z, size)
	for h: Vector3 in town.outskirts:
		_put(houses, house, b, ground, Vector2(h.x, h.y) + b.town_centre, h.z, Vector3.ONE * 0.95)
	for h: Vector3 in b.way_houses:
		_put(houses, house, b, ground, Vector2(h.x, h.y), h.z, Vector3.ONE)
	var flat := LowPolyMesh.begin()
	var earth: Color = p.earth.darkened(0.12)
	var way := PackedVector2Array()
	for at: Vector2 in town.path:
		way.append(at + b.town_centre)
	way.append_array(b.way_up)
	_ribbon(flat, b, ground, way, WAY_WIDTH, earth)
	for road: PackedVector2Array in town.roads:
		# Uphill the way up takes over from the road.
		if road[0].y > 0.0:
			_ribbon(flat, b, ground, _moved(road, b.town_centre), WAY_WIDTH, earth)
	for stream: PackedVector2Array in town.streams:
		var line: PackedVector2Array = _moved(stream, b.town_centre)
		_ribbon(flat, b, ground, line, town.stream_width, p.water)
	for w: Vector3 in town.wetlands:
		_pond(flat, b, ground, Vector2(w.x, w.y) + b.town_centre, w.z, p.water)
	return [houses.commit(), LowPolyMesh.end(flat)]


## Where the rest of the town stands: `count` houses thinning out from the core to the
## radius, none on the slope, on the way or on another house. (x, z, yaw in degrees.)
static func scatter(b: BackdropLayout, count: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = b.seed
	var taken: Dictionary[Vector2i, bool] = {}
	var core: Vector2 = b.town_layout.size * 0.5
	for i: int in count * 12:
		if out.size() == count:
			break
		var off: Vector2 = (
			Vector2.from_angle(rng.randf() * TAU) * b.town_radius * pow(rng.randf(), 0.75)
		)
		var yaw: float = rng.randf_range(0.0, 360.0)
		var xz: Vector2 = b.town_centre + off
		if absf(off.x) < core.x and absf(off.y) < core.y:
			continue
		var cell := Vector2i((xz / CLEAR_HOUSE).floor())
		if xz.y < b.slope_end_z + 5.0 or taken.has(cell) or _on_way(b, xz):
			continue
		taken[cell] = true
		out.append(Vector3(xz.x, xz.y, yaw))
	return out


static func _on_way(b: BackdropLayout, xz: Vector2) -> bool:
	for i: int in b.way_up.size() - 1:
		var near: Vector2 = Geometry2D.get_closest_point_to_segment(
			xz, b.way_up[i], b.way_up[i + 1]
		)
		if near.distance_to(xz) < CLEAR_WAY:
			return true
	return false


static func _put(
	st: SurfaceTool,
	house: ArrayMesh,
	b: BackdropLayout,
	ground: Ground,
	xz: Vector2,
	yaw_deg: float,
	size: Vector3
) -> void:
	var at := Vector3(xz.x, ground.at(xz, b.floor_height) - 0.1, xz.y)
	var basis := Basis(Vector3.UP, deg_to_rad(yaw_deg)).scaled_local(size)
	st.append_from(house, 0, Transform3D(basis, at))


static func _moved(line: PackedVector2Array, by: Vector2) -> PackedVector2Array:
	var out := PackedVector2Array()
	for at: Vector2 in line:
		out.append(at + by)
	return out


static func _ribbon(
	st: SurfaceTool,
	b: BackdropLayout,
	ground: Ground,
	line: PackedVector2Array,
	width: float,
	colour: Color
) -> void:
	for i: int in line.size() - 1:
		var pieces: int = maxi(1, ceili(line[i].distance_to(line[i + 1]) / 6.0))
		var side: Vector2 = (line[i + 1] - line[i]).normalized().orthogonal() * width * 0.5
		for k: int in pieces:
			var p0: Vector2 = line[i].lerp(line[i + 1], float(k) / pieces)
			var p1: Vector2 = line[i].lerp(line[i + 1], float(k + 1) / pieces)
			var q := PackedVector3Array()
			for c: Vector2 in [p0 - side, p1 - side, p1 + side, p0 + side]:
				q.append(Vector3(c.x, ground.at(c, b.floor_height) + RISE, c.y))
			LowPolyMesh.add_quad(st, q[0], q[1], q[2], q[3], colour, Vector3.UP)


static func _pond(
	st: SurfaceTool, b: BackdropLayout, ground: Ground, at: Vector2, radius: float, colour: Color
) -> void:
	var centre := Vector3(at.x, ground.at(at, b.floor_height) + RISE * 1.3, at.y)
	for i: int in 8:
		var a := Vector3(sin(TAU * i / 8.0), 0, cos(TAU * i / 8.0)) * radius
		var c := Vector3(sin(TAU * (i + 1) / 8.0), 0, cos(TAU * (i + 1) / 8.0)) * radius
		LowPolyMesh.add_tri(st, centre, centre + a, centre + c, colour, Vector3.UP)

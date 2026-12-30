class_name SectorBuilder
extends RefCounted
## Builds a hillside sector from a SectorLayout and a PaletteTuning (F3 task 4): faceted
## ground with heightmap collision, pirca terrace walls, stone stairs with ramp collision,
## the path, houses, the huaca, boundary walls and markers for the points of interest.
## Blockout quality: the detailed kit replaces the pieces in task 5.

const WORLD_LAYER: int = 1
## The invisible walls (project.godot): they stop the characters, not the camera nor the eyes.
const LIMIT_LAYER: int = 1 << 2
## Ground mesh cell (x, z) in metres. Collision always samples every metre.
const MESH_CELL: Vector2 = Vector2(2.0, 1.0)
const STEP_RISE: float = 0.2
const STEP_RUN: float = 0.3
const STAIR_WIDTH: float = 1.8
const RAMP_THICKNESS: float = 0.3
## Gap between reinforcements arriving side by side (F4 task 12b).
const WAVE_SPREAD: float = 1.8
## The invisible walls that close a road (F14).
const LIMIT_HEIGHT: float = 6.0


## Builds the sector under a new Node3D named "Sector" (local frame; caller rotates it).
static func build(layout: SectorLayout, plain: PaletteTuning) -> Node3D:
	var palette: PaletteTuning = SurfaceKind.tagged(plain)
	var root := Node3D.new()
	root.name = "Sector"
	var heights := HeightGrid.new(layout)
	SectorGround.build(root, layout, palette, heights)
	for step: Vector3 in layout.terrace_steps():
		_build_terrace_wall(root, layout, palette, step)
	_build_stairs(root, layout, palette)
	_build_path(root, layout, palette, heights)
	var walls: Array[MeshInstance3D] = []
	for w: Vector4 in layout.boundary_walls:
		walls.append(_build_boundary(root, layout, palette, w))
	if layout.boundary_chunk > 0.0:
		SectorTown.join_walls(root, walls, layout.boundary_chunk, palette)
	for w: Vector4 in layout.limits:
		_build_limit(root, layout, w)
	_build_houses(root, layout, palette)
	if layout.has_huaca:
		_build_huaca(root, layout, palette)
	StandingStones.build(root, layout, palette)
	SectorTown.build(root, layout, palette)
	SectorDressing.dress(root, layout, palette)
	SectorFields.build(root, layout, palette)
	SectorWetland.build(root, layout, palette)
	SectorVegetation.plant(root, layout, palette)
	_build_markers(root, layout)
	return root


## Heights of the layout sampled every metre, row by row (fast: one profile lookup per row).
class HeightGrid:
	var width: int
	var depth: int
	var origin: Vector2
	var data: PackedFloat32Array

	func _init(layout: SectorLayout) -> void:
		width = int(layout.size.x) + 1
		depth = int(layout.size.y) + 1
		origin = -layout.size * 0.5
		data.resize(width * depth)
		for iz: int in depth:
			var z: float = origin.y + iz
			var base: float = layout.profile_at(z)
			var half: float = layout.corridor_half_width(z)
			for ix: int in width:
				if not layout.streams.is_empty():
					# Slower, but the stream beds are cut into the ground (F9).
					data[iz * width + ix] = layout.height_at(origin.x + ix, z)
					continue
				data[iz * width + ix] = base + layout.side_height(origin.x + ix, z, half)

	func at(x: float, z: float) -> float:
		var fx: float = clampf(x - origin.x, 0.0, width - 1.0)
		var fz: float = clampf(z - origin.y, 0.0, depth - 1.0)
		var ix: int = mini(int(fx), width - 2)
		var iz: int = mini(int(fz), depth - 2)
		var tx: float = fx - ix
		var tz: float = fz - iz
		var a: float = lerpf(data[iz * width + ix], data[iz * width + ix + 1], tx)
		var b: float = lerpf(data[(iz + 1) * width + ix], data[(iz + 1) * width + ix + 1], tx)
		return lerpf(a, b, tz)


static func _build_terrace_wall(
	root: Node3D, layout: SectorLayout, palette: PaletteTuning, step: Vector3
) -> void:
	var z_low: float = step.x
	var drop: float = step.z - step.y
	# Each end goes 1 m into the hill on its side, wherever its foot stands.
	var left: float = layout.side_reach(-1.0, z_low, drop) + 1.0
	var right: float = layout.side_reach(1.0, z_low, drop) + 1.0
	var length: float = left + right
	var t: float = layout.wall_thickness
	var seed: int = int(z_low * 10.0)
	var parts: Array[Array] = []
	for run: Vector2 in SectorTerraces.runs(layout, step.x, -left, right):
		var span: float = run.y - run.x
		var mesh: ArrayMesh = (
			BlenderKit.terrace_wall(span, drop, t, seed, palette)
			if layout.target_art
			else KitWalls.terrace_wall(span, drop, t, seed, palette)
		)
		parts.append([mesh, Transform3D(Basis.IDENTITY, Vector3(run.x + left, 0, 0))])
		seed += 1
	var at := Vector3(-left, step.y, z_low - t * 0.5)
	var walls: ArrayMesh = parts[0][0] if parts.size() == 1 else KitWalls.merge(parts)
	add_mesh(root, "Terrace_%d" % int(z_low), walls, palette, at)
	# The bank of earth in the gaps is as hard to climb as the wall.
	var centre := Vector3((right - left) * 0.5, step.y, z_low - t * 0.5)
	add_box_collider(root, centre + Vector3(0, drop * 0.5, 0), Vector3(length, drop, t))


## Stone stairs wherever the path crosses a terrace step, on its downhill side, with a
## ramp collider: the player glides up and down instead of dropping step by step.
static func _build_stairs(root: Node3D, layout: SectorLayout, palette: PaletteTuning) -> void:
	for step: Vector3 in layout.terrace_steps():
		var x: float = layout.path_x_at(step.x)
		if is_nan(x):
			continue
		var drop: float = step.z - step.y
		var run: float = ceili(drop / STEP_RISE) * STEP_RUN
		var seed: int = int(step.x) + 77
		var stairs: ArrayMesh = (
			BlenderKit.stairs(drop, STAIR_WIDTH, STEP_RISE, STEP_RUN, seed, palette)
			if layout.target_art
			else KitWalls.stairs(drop, STAIR_WIDTH, STEP_RISE, STEP_RUN, seed, palette)
		)
		add_mesh(root, "Stairs_%d" % int(step.x), stairs, palette, Vector3(x, step.y, step.x))
		var bottom := Vector3(x, step.y, step.x + run)
		var top_edge := Vector3(x, step.z, step.x)
		var along: Vector3 = top_edge - bottom
		var ramp := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(STAIR_WIDTH, RAMP_THICKNESS, along.length())
		ramp.shape = box
		var body := static_body(root, "Ramp_%d" % int(step.x))
		body.add_child(ramp)
		var forward: Vector3 = along.normalized()
		var up: Vector3 = forward.cross(Vector3.RIGHT).normalized()
		if up.y < 0.0:
			up = -up
		body.transform = Transform3D(
			Basis(Vector3.RIGHT, up, -forward),
			(bottom + top_edge) * 0.5 - up * RAMP_THICKNESS * 0.5
		)


static func _build_path(
	root: Node3D, layout: SectorLayout, palette: PaletteTuning, heights: HeightGrid
) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var colour: Color = palette.earth.darkened(0.12)
	var half: float = layout.path_width * 0.5
	for line: PackedVector2Array in layout.road_lines():
		for i: int in range(line.size() - 1):
			var a: Vector2 = line[i]
			var b: Vector2 = line[i + 1]
			var dir: Vector2 = (b - a).normalized()
			var side := Vector2(-dir.y, dir.x) * half
			var pieces: int = maxi(1, int(a.distance_to(b)))
			for k: int in pieces:
				var p0: Vector2 = a.lerp(b, float(k) / pieces)
				var p1: Vector2 = a.lerp(b, float(k + 1) / pieces)
				var q := PackedVector3Array()
				for c: Vector2 in [p0 - side, p1 - side, p1 + side, p0 + side]:
					q.append(Vector3(c.x, heights.at(c.x, c.y) + 0.04, c.y))
				# Skip pieces that fold over a terrace wall: the stairs cover them.
				if absf(q[0].y - q[1].y) > 0.5 or absf(q[3].y - q[2].y) > 0.5:
					continue
				LowPolyMesh.add_quad(st, q[0], q[1], q[2], q[3], colour, Vector3.UP)
	add_mesh(root, "Path", st.commit(), palette, Vector3.ZERO)


static func _build_boundary(
	root: Node3D, layout: SectorLayout, palette: PaletteTuning, w: Vector4
) -> MeshInstance3D:
	var a := Vector2(w.x, w.y)
	var b := Vector2(w.z, w.w)
	var length: float = a.distance_to(b)
	var base: float = minf(layout.height_at(a.x, a.y), layout.height_at(b.x, b.y)) - 0.3
	var top: float = maxf(layout.height_at(a.x, a.y), layout.height_at(b.x, b.y))
	var h: float = top - base + layout.boundary_height
	var seed: int = int(w.x * 7.0 + w.y)
	var mesh: ArrayMesh = (
		BlenderKit.boundary_wall(length, h, seed, palette)
		if layout.target_art
		else KitWalls.boundary_wall(length, h, seed, palette)
	)
	var node := add_mesh(root, "Boundary", mesh, palette, Vector3(a.x, base, a.y))
	var angle: float = atan2(-(b.y - a.y), b.x - a.x)
	node.rotation.y = angle
	var mid := Vector3((a.x + b.x) * 0.5, base + h * 0.5, (a.y + b.y) * 0.5)
	var col := add_box_collider(root, mid, Vector3(length, h, 0.6))
	col.rotation.y = angle
	return node


## An invisible wall across a road, from its lowest ground to well over its highest: its ends
## may stand on the hills, metres above the road.
static func _build_limit(root: Node3D, layout: SectorLayout, w: Vector4) -> void:
	var a := Vector2(w.x, w.y)
	var b := Vector2(w.z, w.w)
	var low: float = INF
	var high: float = -INF
	var pieces: int = maxi(1, ceili(a.distance_to(b) / 4.0))
	for i: int in pieces + 1:
		var at: Vector2 = a.lerp(b, float(i) / pieces)
		var ground: float = layout.height_at(at.x, at.y)
		low = minf(low, ground)
		high = maxf(high, ground)
	var height: float = high - low + LIMIT_HEIGHT
	var mid := Vector3((a.x + b.x) * 0.5, low - 1.0 + height * 0.5, (a.y + b.y) * 0.5)
	var col := add_box_collider(root, mid, Vector3(a.distance_to(b), height, 0.3))
	col.rotation.y = atan2(-(b.y - a.y), b.x - a.x)
	col.collision_layer = LIMIT_LAYER


## Every house in one mesh (one draw call for the neighbourhood, F4 task 12c), each with
## its own collider and its size (F9 task 4: big houses; shut ones have the door walled up).
static func _build_houses(root: Node3D, layout: SectorLayout, palette: PaletteTuning) -> void:
	if layout.houses.is_empty():
		return
	var parts: Array[Array] = []
	for index: int in layout.houses.size():
		var h: Vector3 = layout.houses[index]
		var size: Vector3 = layout.house_size_at(index)
		var closed: bool = layout.closed_houses.has(index)
		var stone: bool = layout.stone_houses.has(index)
		var house := Node3D.new()
		house.name = "House%d" % index
		house.position = Vector3(h.x, layout.height_at(h.x, h.y), h.y)
		house.rotation.y = deg_to_rad(h.z)
		root.add_child(house)
		if layout.round_houses.has(index):
			_add_drum_collider(house, size)
			parts.append([KitRoundHouse.house(size, 30 + index, palette), house.transform])
			continue
		add_box_collider(house, Vector3(0, size.y * 0.5, 0), size)
		var mesh: ArrayMesh = (
			BlenderKit.house(size, 30 + index, palette, closed, stone)
			if layout.target_art
			else KitBuildings.house(size, 30 + index, palette, closed, stone)
		)
		parts.append([mesh, house.transform])
	add_mesh(root, "Houses", KitWalls.merge(parts), palette, Vector3.ZERO)


static func _add_drum_collider(house: Node3D, size: Vector3) -> void:
	var body := static_body(house, "Body")
	body.position.y = size.y * 0.5
	var drum := CylinderShape3D.new()
	drum.radius = size.x * 0.5
	drum.height = size.y
	var col := CollisionShape3D.new()
	col.shape = drum
	body.add_child(col)


static func _build_huaca(root: Node3D, layout: SectorLayout, palette: PaletteTuning) -> void:
	var at := Vector3(
		layout.huaca.x, layout.height_at(layout.huaca.x, layout.huaca.y), layout.huaca.y
	)
	var mesh: ArrayMesh = (
		BlenderKit.rock_huaca(palette) if layout.target_art else KitBuildings.huaca(40, palette)
	)
	add_mesh(root, "HuacaMesh", mesh, palette, at)
	# Low ring of pirca around it: colliders per segment, the opening stays walkable.
	for seg: Array in KitWalls.corral_segments(2.6, 50.0):
		var xf: Transform3D = seg[0]
		var length: float = seg[1]
		var mid: Vector3 = at + xf.origin + xf.basis.x * length * 0.5 + Vector3.UP * 0.3
		var ring := add_box_collider(root, mid, Vector3(length, 0.6, 0.5))
		ring.basis = xf.basis
	var body := static_body(root, "HuacaBody")
	body.position = at + Vector3(0, 1.4, 0)
	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 1.0
	cyl.height = 2.8
	col.shape = cyl
	body.add_child(col)
	if layout.huaca_smoke_height > 0.0:
		var h: float = layout.huaca_smoke_height
		var smoke := BackdropBuilder.smoke_column(h, palette.smoke, 1.3, 0.12, 0.65)
		smoke.name = "HuacaSmoke"
		SmokeColumn.light(smoke, palette)
		var base: Vector2 = layout.huaca + layout.huaca_smoke_offset
		smoke.position = Vector3(base.x, layout.height_at(base.x, base.y) + h * 0.5, base.y)
		root.add_child(smoke)


static func _build_markers(root: Node3D, layout: SectorLayout) -> void:
	# Markers face downhill (+Z): that is where the player and the view come from.
	_marker(root, "Start", layout, layout.start, 0.0)
	_marker(root, "Huaca", layout, layout.huaca, 0.0)
	_marker(root, "Family", layout, layout.family, 0.0)
	_marker(root, "Llamas", layout, layout.llamas, 0.0)
	_marker(root, "Mentor", layout, layout.mentor, 0.0)
	_marker(root, "Ending", layout, layout.ending, 0.0)
	_marker(root, "CuscoView", layout, layout.cusco_view, 0.0)
	for point: StringName in layout.points:
		_marker(root, String(point), layout, layout.points[point], 0.0)
	for c: int in layout.checkpoints.size():
		# Facing uphill: the way on after respawning.
		_marker(root, "Checkpoint%d" % (c + 1), layout, layout.checkpoints[c], 0.0, 0.0)
	var i: int = 1
	for e: Vector3 in layout.encounters:
		_marker(root, "Encounter%d" % i, layout, Vector2(e.x, e.y), e.z)
		var count: int = (
			layout.encounter_enemies[i - 1] if i - 1 < layout.encounter_enemies.size() else 0
		)
		var k: int = 0
		for xz: Vector2 in spawn_points(e, count):
			_marker(root, "Spawn%d_%d" % [i, k], layout, xz, 0.0)
			k += 1
		if i - 1 < layout.encounter_reinforcements.size():
			var wave: Vector3 = layout.encounter_reinforcements[i - 1]
			for w: int in int(wave.z):
				var side: float = (w - (wave.z - 1.0) * 0.5) * WAVE_SPREAD
				_marker(root, "Wave%d_%d" % [i, w], layout, Vector2(wave.x + side, wave.y), 0.0)
		i += 1


## Where the enemies of a zone wait: a shallow arc across the uphill half of the zone,
## so the player meets them face on.
static func spawn_points(zone: Vector3, count: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k: int in count:
		var t: float = 0.0 if count == 1 else float(k) / (count - 1) * 2.0 - 1.0
		var angle: float = t * deg_to_rad(50.0)
		out.append(Vector2(zone.x, zone.y) + Vector2(sin(angle), -cos(angle)) * zone.z * 0.55)
	return out


static func _marker(
	root: Node3D,
	marker_name: String,
	layout: SectorLayout,
	at: Vector2,
	radius: float,
	yaw: float = PI
) -> void:
	var m := Marker3D.new()
	m.name = marker_name
	m.position = Vector3(at.x, layout.height_at(at.x, at.y), at.y)
	m.rotation.y = yaw
	m.set_meta(&"radius", radius)
	root.add_child(m)


static func add_mesh(
	parent: Node3D, node_name: String, mesh: ArrayMesh, palette: PaletteTuning, at: Vector3
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = PaletteMaterials.material_for(palette, PaletteMaterials.Role.VERTEX)
	node.position = at
	parent.add_child(node)
	return node


static func static_body(parent: Node3D, body_name: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = body_name
	body.collision_layer = WORLD_LAYER
	body.collision_mask = 0
	parent.add_child(body)
	return body


static func add_box_collider(parent: Node3D, centre: Vector3, size: Vector3) -> StaticBody3D:
	var body := static_body(parent, "Collider")
	body.position = centre
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	body.add_child(col)
	return body

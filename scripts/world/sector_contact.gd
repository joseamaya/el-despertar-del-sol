class_name SectorContact
extends RefCounted
## Settles a sector's buildings in the ground (DECISIONS/0030), for places with
## AmbienceTuning.contact: a map of how close each spot is to a wall, a house or a rock darkens
## and bares the earth there, and the heights of the ground tell the walls where their foot is,
## so that damp and dust climb it. Also the grass that grows at the foot of the walls and the
## loose straw of the eaves, both on cards (GrassCards).

## Pixels of the map per metre, and how far the shade of a wall reaches (m).
const DETAIL: float = 2.0
const REACH: float = 1.3
## One clump of grass every so many metres of wall, and the share of them that grow.
const FOOT_STEP: float = 0.45
const FOOT_SHARE: float = 0.55
const HALF_DOOR: float = 0.9
## Half the thickness of the boundary walls and the pens, and the longest piece of one (m).
const FENCE_HALF: float = 0.25
const FENCE_PIECE: float = 6.0
## The roof of the kit's houses (tools/blender/house.py): rise, overhang, thickness, courses.
const ROOF_RISE: float = 1.7
const OVERHANG: float = 0.4
const THATCH: float = 0.34
const COURSES: int = 3
const FRINGE_STEP: float = 0.3


## Tells the scenery where the ground of the level is. Its material is shared by every level, so
## the one being built always sets it, also when it asks for no grime (`amount` 0).
static func settle(layout: SectorLayout, amount: float) -> void:
	var scenery: ShaderMaterial = SurfaceKind.material()
	scenery.set_shader_parameter(&"grime", amount)
	if amount <= 0.0:
		return
	var heights := SectorBuilder.HeightGrid.new(layout)
	var image := Image.create_from_data(
		heights.width, heights.depth, false, Image.FORMAT_RF, heights.data.to_byte_array()
	)
	_frame(scenery, layout)
	scenery.set_shader_parameter(&"ground_height", ImageTexture.create_from_image(image))


## Darkens and bares `ground` around what stands on it.
static func shade(ground: ShaderMaterial, layout: SectorLayout, amount: float) -> void:
	_frame(ground, layout)
	ground.set_shader_parameter(&"contact", ImageTexture.create_from_image(contact_map(layout)))
	ground.set_shader_parameter(&"contact_amount", amount)


static func _frame(mat: ShaderMaterial, layout: SectorLayout) -> void:
	mat.set_shader_parameter(&"sector_size", layout.size)
	mat.set_shader_parameter(&"sector_turn", Vector2.from_angle(deg_to_rad(layout.facing_deg)))


## How close each spot is to something standing on it: 1 at its foot, 0 from REACH on.
static func contact_map(layout: SectorLayout) -> Image:
	var side := Vector2i((layout.size * DETAIL).ceil())
	var image := Image.create_empty(side.x, side.y, false, Image.FORMAT_R8)
	for i: int in layout.houses.size():
		var h: Vector3 = layout.houses[i]
		var size: Vector3 = layout.house_size_at(i)
		_stamp(image, layout, Vector2(h.x, h.y), Vector2(size.x, size.z) * 0.5, deg_to_rad(h.z))
	for step: Vector3 in layout.terrace_steps():
		var left: float = layout.side_reach(-1.0, step.x, step.z - step.y)
		var right: float = layout.side_reach(1.0, step.x, step.z - step.y)
		for run: Vector2 in SectorTerraces.runs(layout, step.x, -left - 1.0, right + 1.0):
			var half := Vector2((run.y - run.x) * 0.5, layout.wall_thickness * 0.5)
			_stamp(image, layout, Vector2((run.x + run.y) * 0.5, step.x), half, 0.0)
	for piece: Array in _fences(layout):
		_stamp(image, layout, piece[0], Vector2(piece[1] * 0.5, FENCE_HALF), piece[2])
	for c: Vector3 in layout.crags:
		_stamp(image, layout, Vector2(c.x, c.y), Vector2.ONE * c.z * 0.35, 0.0)
	if not layout.wild:
		var by_size: Array[Array] = SectorDressing.rock_placements(layout)
		for size: int in 3:
			for xf: Transform3D in by_size[size]:
				var half: Vector2 = Vector2.ONE * BlenderKit.ROCK_RADII[size] * 0.6
				_stamp(image, layout, Vector2(xf.origin.x, xf.origin.z), half, 0.0, 0.7)
	return image


## The boundary walls and the pens in short pieces: [middle, length, turn around +Y].
static func _fences(layout: SectorLayout) -> Array[Array]:
	var out: Array[Array] = []
	for w: Vector4 in layout.boundary_walls:
		var from := Vector2(w.x, w.y)
		var along: Vector2 = Vector2(w.z, w.w) - from
		var count: int = maxi(1, ceili(along.length() / FENCE_PIECE))
		for i: int in count:
			var at: Vector2 = from + along * (i + 0.5) / count
			out.append([at, along.length() / count, -along.angle()])
	for c: Vector3 in layout.corrals:
		for seg: Array in KitWalls.corral_segments(c.z, SectorDressing.CORRAL_GAP_DEG):
			var xf: Transform3D = seg[0]
			var length: float = seg[1]
			var at: Vector3 = xf.origin + xf.basis.x * length * 0.5
			out.append([Vector2(c.x + at.x, c.y + at.z), length, xf.basis.get_euler().y])
	return out


## Marks a box of half-extents `half` turned by `yaw` around the vertical, and its surroundings.
static func _stamp(
	image: Image, layout: SectorLayout, at: Vector2, half: Vector2, yaw: float, most: float = 1.0
) -> void:
	var around: float = half.length() + REACH
	var origin: Vector2 = -layout.size * 0.5
	var from := Vector2i(((at - Vector2.ONE * around - origin) * DETAIL).floor())
	var to := Vector2i(((at + Vector2.ONE * around - origin) * DETAIL).ceil())
	for y: int in range(maxi(from.y, 0), mini(to.y, image.get_height())):
		for x: int in range(maxi(from.x, 0), mini(to.x, image.get_width())):
			# A turn of `yaw` around +Y takes x to -z: the other way round on this plane.
			var local: Vector2 = (Vector2(x, y) + Vector2.ONE * 0.5) / DETAIL + origin - at
			local = local.rotated(yaw)
			var gap: float = (local.abs() - half).max(Vector2.ZERO).length()
			var close: float = most * (1.0 - smoothstep(0.0, REACH, gap))
			if close > image.get_pixel(x, y).r:
				image.set_pixel(x, y, Color(close, 0.0, 0.0))


## Where the grass grows at the foot of the houses, the walls and the pens. Pure data.
static func foot_placements(layout: SectorLayout) -> Array[Transform3D]:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.plant_seed + 11
	var out: Array[Transform3D] = []
	for i: int in layout.houses.size():
		var h: Vector3 = layout.houses[i]
		var size: Vector3 = layout.house_size_at(i)
		var half := Vector2(size.x, size.z) * 0.5 + Vector2.ONE * 0.12
		var turn: float = -deg_to_rad(h.z)
		for edge: int in 4:
			var along: float = half.x if edge < 2 else half.y
			for k: int in int(along * 2.0 / FOOT_STEP):
				var t: float = -along + (k + rng.randf()) * FOOT_STEP
				var facing: float = 1.0 if edge % 2 == 0 else -1.0
				var spot := Vector2(t, half.y * facing) if edge < 2 else Vector2(half.x * facing, t)
				# The door is in the middle of the front.
				if edge == 0 and absf(t) < HALF_DOOR:
					continue
				_grow(out, layout, rng, Vector2(h.x, h.y) + spot.rotated(turn))
	for step: Vector3 in layout.terrace_steps():
		var left: float = layout.side_reach(-1.0, step.x, step.z - step.y)
		var right: float = layout.side_reach(1.0, step.x, step.z - step.y)
		var stairs: float = layout.path_x_at(step.x)
		for run: Vector2 in SectorTerraces.runs(layout, step.x, -left, right):
			for k: int in int((run.y - run.x) / FOOT_STEP):
				var x: float = run.x + (k + rng.randf()) * FOOT_STEP
				if not is_nan(stairs) and absf(x - stairs) < 1.6:
					continue
				_grow(out, layout, rng, Vector2(x, step.x + 0.2 + rng.randf() * 0.25))
	for piece: Array in _fences(layout):
		var length: float = piece[1]
		for k: int in int(length / FOOT_STEP) * 2:
			var side: float = 1.0 if k % 2 == 0 else -1.0
			var spot := Vector2(
				(rng.randf() - 0.5) * length, side * (FENCE_HALF + 0.1 + rng.randf() * 0.2)
			)
			_grow(out, layout, rng, (piece[0] as Vector2) + spot.rotated(-(piece[2] as float)))
	return out


static func _grow(
	out: Array[Transform3D], layout: SectorLayout, rng: RandomNumberGenerator, xz: Vector2
) -> void:
	var turn: float = rng.randf() * TAU
	var size: float = rng.randf_range(0.6, 1.5)
	if rng.randf() > FOOT_SHARE or layout.distance_to_path(xz) < layout.path_width * 0.5:
		return
	var at := Vector3(xz.x, layout.height_at(xz.x, xz.y) - 0.03, xz.y)
	out.append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), at))


## The loose straw over the hem of each course of the roofs, as cards lying down the slope:
## the root of the card up, its tips past the hem. Round houses keep theirs. Pure data.
static func fringe_placements(layout: SectorLayout) -> Array[Transform3D]:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.plant_seed + 23
	var out: Array[Transform3D] = []
	for i: int in layout.houses.size():
		if layout.round_houses.has(i):
			continue
		var h: Vector3 = layout.houses[i]
		var size: Vector3 = layout.house_size_at(i)
		var lot: Vector3 = (
			BlenderKit.BIG_HOUSE_LOT if size.x >= BlenderKit.BIG_FROM else BlenderKit.HOUSE_LOT
		)
		var at := Vector3(h.x, layout.height_at(h.x, h.y), h.y)
		var house := Transform3D(Basis(Vector3.UP, deg_to_rad(h.z)), at)
		var fit := Transform3D(Basis.from_scale(size / lot))
		var slope: float = ROOF_RISE / (lot.z * 0.5)
		var span: float = lot.z * 0.5 + OVERHANG
		var ridge: float = lot.y + ROOF_RISE
		var length: float = lot.x + OVERHANG * 2.0
		for side: float in [-1.0, 1.0]:
			var normal := Vector3(0.0, 1.0, side * slope).normalized()
			var down := Vector3(0.0, -slope, side).normalized()
			for course: int in COURSES:
				var u: float = (course + 1.0) / COURSES
				var lift: float = THATCH + 0.05 * (COURSES - course) - 0.03
				for k: int in int(length / FRINGE_STEP):
					var x: float = -length * 0.5 + (k + 0.2 + rng.randf() * 0.6) * FRINGE_STEP
					var hem := Vector3(x, ridge - slope * u * span, side * u * span)
					var from: Vector3 = hem + normal * lift - down * rng.randf_range(0.12, 0.2)
					var tilt: float = rng.randf_range(-0.16, 0.16)
					var hang: Vector3 = (down - normal * rng.randf_range(0.02, 0.3)).normalized()
					if course == COURSES - 1 and k % 2 == 0:
						# Over the edge of the eaves, that ends in a cut as thick as the thatch.
						from = hem + normal * lift + down * 0.05
						hang = (down * 0.35 + Vector3.DOWN).normalized()
					hang = hang.rotated(normal, tilt)
					var across: Vector3 = hang.cross(normal).normalized()
					var basis := Basis(across, hang, across.cross(hang))
					basis = basis.scaled(Vector3.ONE * rng.randf_range(0.9, 1.35))
					out.append(house * (fit * Transform3D(basis, from)))
	return out


## Adds the grass and the straw to the sector, one draw call each.
static func plant(sector: Node3D, layout: SectorLayout, grass: Material, straw: Material) -> void:
	_cards(
		sector,
		"FootGrass",
		GrassCards.mesh(GrassCards.Kind.TURF, 0),
		foot_placements(layout),
		grass
	)
	_cards(sector, "EavesStraw", GrassCards.fringe(), fringe_placements(layout), straw)


static func _cards(
	sector: Node3D, node_name: String, mesh: ArrayMesh, spots: Array[Transform3D], mat: Material
) -> void:
	if spots.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = spots.size()
	for i: int in spots.size():
		mm.set_instance_transform(i, spots[i])
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = mm
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sector.add_child(node)

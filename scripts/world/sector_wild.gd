class_name SectorWild
extends RefCounted
## Ground that nobody tends (F15, the sample of the gorge): weathered boulders in groups at the
## foot of the hills and by the water, groves of trees and plants that grow in drifts. Only
## layouts with `wild`. Placements are pure data, the same for the same layout.

## The trees of the high valleys. Which ones stand in each place is the developer's to approve
## (docs/HISTORICAL_REFERENCES.md).
enum Species { ALISO, QUENUA }

const TREES: String = "arboles"
const TREE_PREFIX: Dictionary[Species, String] = {Species.ALISO: "a", Species.QUENUA: "q"}
## Tree variants of each kind; the far ones end in "l".
const TREE_VARIANTS: int = 3
## Height the wind takes for the top of a crown (m).
const TREE_HEIGHT: float = 8.0
const TREE_SHADER: String = "res://resources/shaders/tree_wind.gdshader"
## From here a grove is drawn with its simple trees, measured from its middle (m).
const TREE_NEAR: float = 48.0
const TREE_GAP: float = 2.4
## Trees keep this far from the path: the camera travels beside it.
const TREE_CLEAR_PATH: float = 3.8
const TRUNK_RADIUS: float = 0.28
## Length of valley whose outcrops are drawn together (m).
const STRETCH: float = 60.0
## Boulder variants: small ones and big ones, with their radius in metres.
const SMALL: PackedStringArray = ["s0", "s1"]
const BIG: PackedStringArray = ["b0", "b1", "b2"]
const ROCK_TRIES: int = 30
## Radius from which a boulder blocks the way.
const SOLID_FROM: float = 0.55
## Width of the drifts of grass (m).
const DRIFT: float = 15.0

## Outcrops: metres beyond the corridor's edge, and height.
const OUTCROP_OUT := Vector2(4.0, 34.0)
const OUTCROP_HEIGHT := Vector2(2.0, 6.5)
## Normal (its y) of the steepest slope that holds a plant, and an outcrop.
const STEEPEST_ROOT: float = 0.5
const STEEPEST_OUTCROP: float = 0.45
const OUTCROPS: PackedStringArray = ["c0", "c1", "c2"]


static func build(root: Node3D, layout: SectorLayout, p: PaletteTuning) -> void:
	_rocks(root, layout, p)
	_groves(root, layout, p)
	var beds: Dictionary[String, Array] = outcrop_placements(layout)
	for variant: String in beds:
		# By stretches of the valley, so that what lies behind the camera is not drawn.
		var stretches: Dictionary[int, Array] = {}
		for xf: Transform3D in beds[variant]:
			stretches.get_or_add(floori(xf.origin.z / STRETCH), []).append(xf)
		for i: int in stretches:
			var node_name: String = "Outcrops_%s_%d" % [variant, i]
			var node := _multimesh(root, node_name, "canto", variant, stretches[i], p)
			# Their shadows would fall on the hill that already shades the valley.
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A small worn stone for the edge of the path.
static func pebble(p: PaletteTuning) -> ArrayMesh:
	var one: ArrayMesh = BlenderKit.piece("canto", "s1", p)
	return KitWalls.merge([[one, Transform3D(Basis().scaled(Vector3.ONE * 0.13), Vector3.ZERO)]])


## The crags of the hillsides by variant (OUTCROPS): [Transform3D]. Out of reach of the path,
## all with their beds running up the valley.
static func outcrop_placements(layout: SectorLayout) -> Dictionary[String, Array]:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.rock_seed + 7
	var out: Dictionary[String, Array] = {}
	for v: String in OUTCROPS:
		out[v] = []
	for i: int in layout.outcrops:
		var z: float = rng.randf_range(-0.5, 0.5) * (layout.size.y - 8.0)
		var side: float = -1.0 if i % 2 == 0 else 1.0
		var beyond: float = rng.randf_range(OUTCROP_OUT.x, OUTCROP_OUT.y)
		var x: float = layout.centre_at(z) + side * (layout.corridor_half_width(z) + beyond)
		var tall: float = lerpf(OUTCROP_HEIGHT.x, OUTCROP_HEIGHT.y, pow(rng.randf(), 1.6))
		if absf(x) > layout.size.x * 0.5 - 2.0:
			continue
		var turn := Basis(Vector3.UP, PI * 0.5 + rng.randf_range(-0.5, 0.5))
		var size := Vector3(tall, tall * rng.randf_range(0.8, 1.1), tall)
		# It leans out with the slope: upright, the hill would swallow it.
		var up: Vector3 = slope_normal(layout, Vector2(x, z), tall * 0.4)
		if up.y < STEEPEST_OUTCROP:
			continue
		up = Vector3.UP.lerp(up, 0.75).normalized()
		var lean := Basis(Quaternion(Vector3.UP, up))
		var basis: Basis = lean * turn * Basis.from_scale(size)
		# On a gentle slope most of it is underground, or it would lie there like a ball.
		var sink: float = 0.16
		if layout.gentle:
			sink = lerpf(0.16, 0.42, smoothstep(0.78, 0.95, up.y))
		var spot := Vector3(x, layout.height_at(x, z), z) - up * tall * sink
		out[OUTCROPS[rng.randi() % OUTCROPS.size()]].append(Transform3D(basis, spot))
	return out


## Whether a plant takes at `xz`: thick in some places and thin in others. The hills are fuller.
static func in_drift(xz: Vector2, on_side: bool) -> bool:
	var noise: Image = TilingNoise.image()
	var at: Vector2 = xz / DRIFT / 4.0
	var side: int = noise.get_width()
	var here: float = (
		noise.get_pixel(posmod(int(at.x * side), side), posmod(int(at.y * side), side)).r
	)
	# A fixed roll of the spot itself, so the edges of a drift fray.
	var roll: float = absf(sin(xz.x * 12.9898 + xz.y * 78.233) * 43758.5453)
	roll -= floorf(roll)
	var share: float = smoothstep(0.4, 0.62, here)
	return roll < lerpf(0.22 if on_side else 0.1, 1.0, share)


## Whether the hillside at `xz` is too steep for anything to take root.
static func is_bare(layout: SectorLayout, xz: Vector2) -> bool:
	return slope_normal(layout, xz, 1.0).y < STEEPEST_ROOT


## The normal of the ground around `xz`, from its heights `reach` metres away.
static func slope_normal(layout: SectorLayout, xz: Vector2, reach: float) -> Vector3:
	var height := func(at: Vector2) -> float: return layout.height_at(at.x, at.y)
	return LowPolyTerrain.normal_at(height, xz, reach)


## Boulders by variant (SMALL and BIG): [Transform3D]. Each group has a big one and smaller ones
## around it; `rock_count` is the number of stones in all.
static func rock_placements(layout: SectorLayout) -> Dictionary[String, Array]:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.rock_seed
	var out: Dictionary[String, Array] = {}
	for v: String in SMALL + BIG:
		out[v] = []
	var steps: PackedVector3Array = layout.terrace_steps()
	var placed: int = 0
	var tries: int = 0
	while placed < layout.rock_count and tries < layout.rock_count * ROCK_TRIES:
		tries += 1
		var at: Vector2 = _group_spot(layout, rng)
		var radius: float = lerpf(0.35, 1.5, pow(rng.randf(), 1.8))
		var count: int = rng.randi_range(2, 7)
		for k: int in count:
			var far: float = 0.0 if k == 0 else radius * rng.randf_range(1.0, 2.8)
			var xz: Vector2 = at + Vector2.from_angle(rng.randf() * TAU) * far
			var r: float = radius if k == 0 else radius * rng.randf_range(0.16, 0.5)
			var turn := Basis(Vector3.UP, rng.randf() * TAU)
			var lean := Basis(Vector3.RIGHT, rng.randf_range(-0.2, 0.2))
			var names: PackedStringArray = BIG if r > 0.4 else SMALL
			var variant: String = names[rng.randi() % names.size()]
			if not _rock_fits(layout, steps, xz, r):
				continue
			# Half buried, and deeper on a slope, so its lower edge does not hang.
			var low: float = _lowest_round(layout, xz, r * 0.7)
			var spot := Vector3(xz.x, low - r * 0.22, xz.y)
			out[variant].append(Transform3D((turn * lean).scaled(Vector3.ONE * r), spot))
			placed += 1
	return out


## Trees by grove: [Transform3D] each, metres high as they were modelled.
static func grove_placements(layout: SectorLayout) -> Array[Array]:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.plant_seed + 91
	var out: Array[Array] = []
	var standing := PackedVector2Array()
	for g: Vector4 in layout.groves:
		var trees: Array = []
		for i: int in int(g.w) * 12:
			var turn: float = rng.randf() * TAU
			var far: float = sqrt(rng.randf()) * g.z
			var size: float = rng.randf_range(0.72, 1.2)
			var xz := Vector2(g.x, g.y) + Vector2.from_angle(rng.randf() * TAU) * far
			if trees.size() >= int(g.w) or not _tree_fits(layout, xz, standing):
				continue
			standing.append(xz)
			var basis := Basis(Vector3.UP, turn).scaled(Vector3(size, size * 1.05, size))
			var ground: float = _lowest_round(layout, xz, 0.3)
			trees.append(Transform3D(basis, Vector3(xz.x, ground - 0.12, xz.y)))
		out.append(trees)
	return out


## Gives the trees of a built sector the wind and the light of its ambience.
static func dress_trees(sector: Node3D, plants: ShaderMaterial, sun: Vector3) -> void:
	var groves: Array[Node] = sector.find_children("Grove*", "MultiMeshInstance3D", false, false)
	if groves.is_empty():
		return
	var mat := plants.duplicate() as ShaderMaterial
	mat.shader = load(TREE_SHADER) as Shader
	mat.set_shader_parameter(&"to_sun", sun)
	for node: Node in groves:
		(node as MultiMeshInstance3D).material_override = mat


static func _rocks(root: Node3D, layout: SectorLayout, p: PaletteTuning) -> void:
	var placed: Dictionary[String, Array] = rock_placements(layout)
	for variant: String in placed:
		_multimesh(root, "Boulders_%s" % variant, "canto", variant, placed[variant], p)
		for xf: Transform3D in placed[variant]:
			var r: float = xf.basis.get_scale().x
			if r < SOLID_FROM or layout.outside_at(xf.origin.x, xf.origin.z) > 1.0:
				continue
			var body := SectorBuilder.static_body(root, "RockBody")
			body.position = xf.origin + Vector3.UP * r * 0.35
			var sphere := SphereShape3D.new()
			sphere.radius = r * 0.92
			var col := CollisionShape3D.new()
			col.shape = sphere
			body.add_child(col)


static func _groves(root: Node3D, layout: SectorLayout, p: PaletteTuning) -> void:
	var placed: Array[Array] = grove_placements(layout)
	for i: int in placed.size():
		var kind := layout.grove_kinds[i] as Species
		var variant: String = "%s%d" % [TREE_PREFIX[kind], i % TREE_VARIANTS]
		var near := _multimesh(root, "Grove%d" % i, TREES, variant, placed[i], p)
		var far := _multimesh(root, "Grove%dFar" % i, TREES, variant + "l", placed[i], p)
		if near == null:
			continue
		near.visibility_range_end = TREE_NEAR
		far.visibility_range_begin = TREE_NEAR
		far.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for xf: Transform3D in placed[i]:
			var body := SectorBuilder.static_body(root, "TreeBody")
			body.position = xf.origin + Vector3.UP * 1.5
			var trunk := CylinderShape3D.new()
			trunk.radius = TRUNK_RADIUS
			trunk.height = 3.0
			var col := CollisionShape3D.new()
			col.shape = trunk
			body.add_child(col)


static func _multimesh(
	root: Node3D,
	node_name: String,
	file: String,
	variant: String,
	transforms: Array,
	p: PaletteTuning
) -> MultiMeshInstance3D:
	if transforms.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = BlenderKit.piece(file, variant, p)
	mm.instance_count = transforms.size()
	for i: int in transforms.size():
		mm.set_instance_transform(i, transforms[i] as Transform3D)
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = mm
	node.material_override = PaletteMaterials.material_for(p, PaletteMaterials.Role.VERTEX)
	root.add_child(node)
	return node


## Where a group of boulders gathers: fallen at the foot of the hills, washed by the stream, or
## anywhere.
static func _group_spot(layout: SectorLayout, rng: RandomNumberGenerator) -> Vector2:
	var z: float = rng.randf_range(-0.5, 0.5) * (layout.size.y - 10.0)
	var roll: float = rng.randf()
	if roll < 0.3 and not layout.streams.is_empty():
		var line: PackedVector2Array = layout.streams[rng.randi() % layout.streams.size()]
		var i: int = rng.randi() % (line.size() - 1)
		var on: Vector2 = line[i].lerp(line[i + 1], rng.randf())
		var off: float = layout.stream_half_at(on.y) + rng.randf_range(-0.4, 1.6)
		return on + Vector2(off if rng.randf() < 0.5 else -off, 0.0)
	var half: float = layout.corridor_half_width(z)
	var side: float = -1.0 if rng.randf() < 0.5 else 1.0
	if roll < 0.8:
		return Vector2(layout.centre_at(z) + side * (half + rng.randf_range(-2.0, 4.0)), z)
	return Vector2(layout.centre_at(z) + side * rng.randf() * (half + 20.0), z)


static func _rock_fits(
	layout: SectorLayout, steps: PackedVector3Array, xz: Vector2, r: float
) -> bool:
	if absf(xz.x) > layout.size.x * 0.5 - 3.0 or absf(xz.y) > layout.size.y * 0.5 - 3.0:
		return false
	if layout.distance_to_stream(xz) < layout.stream_half_at(xz.y) + 1.5:
		# In the water too, but never on the path nor in a fight.
		if layout.distance_to_path(xz) < SectorDressing.CLEAR_PATH + r:
			return false
		for e: Vector3 in layout.encounters:
			if r > 0.3 and xz.distance_to(Vector2(e.x, e.y)) < e.z + 1.0:
				return false
		return true
	return SectorDressing.is_clear_for_rock(layout, steps, xz, 0 if r < 0.3 else 1)


static func _tree_fits(layout: SectorLayout, xz: Vector2, standing: PackedVector2Array) -> bool:
	if absf(xz.x) > layout.size.x * 0.5 - 4.0 or absf(xz.y) > layout.size.y * 0.5 - 4.0:
		return false
	if layout.distance_to_path(xz) < layout.path_width * 0.5 + TREE_CLEAR_PATH:
		return false
	if layout.distance_to_stream(xz) < layout.stream_half_at(xz.y) + 0.4:
		return false
	for e: Vector3 in layout.encounters:
		if xz.distance_to(Vector2(e.x, e.y)) < e.z + 1.5:
			return false
	for c: Vector3 in layout.crags:
		if xz.distance_to(Vector2(c.x, c.y)) < c.z * 0.5 + 0.5:
			return false
	for point: Vector2 in layout.points.values():
		if xz.distance_to(point) < 4.0:
			return false
	for other: Vector2 in standing:
		if xz.distance_to(other) < TREE_GAP:
			return false
	return true


static func _lowest_round(layout: SectorLayout, xz: Vector2, reach: float) -> float:
	var low: float = layout.height_at(xz.x, xz.y)
	for k: int in 4:
		var at: Vector2 = xz + Vector2.from_angle(TAU * k / 4.0) * reach
		low = minf(low, layout.height_at(at.x, at.y))
	return low

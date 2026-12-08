class_name BlenderKit
extends RefCounted
## The scenery kit modelled in Blender (F12 task 6), for layouts with `target_art`: the
## same pieces, signatures and frames as KitWalls, KitBuildings and LowPolyTerrain, so the
## builders swap one for the other. Modules of tools/blender/pieces/ tile and stretch to
## each length and height, and come back as one merged mesh, as the code pieces do.
## Closed and stone houses have no Blender piece yet: they stay in code.

const PATH: String = "res://assets/environment/kit/%s.glb"
## Length of a wall module, and the size each piece was modelled at.
const MODULE: float = 2.0
const TERRACE_HEIGHT: float = 1.6
const TERRACE_THICKNESS: float = 1.0
const BOUNDARY_ROW: float = 1.0
## Height of the cap stones on a boundary wall (KitWalls.boundary_wall leaves 0.18).
const BOUNDARY_CAP: float = 0.18
const STEP_WIDTH: float = 1.8
const STEP_RUN: float = 0.3
## Lot of casa_ichu.glb: the code kit's house size.
const HOUSE_LOT: Vector3 = Vector3(4.5, 2.2, 3.6)
const ROCK_RADII: Array[float] = [0.25, 0.55, 1.1]
const PEBBLE_RADIUS: float = 0.16

## Converted pieces, by palette, file and variant: KitGlb.mesh_from is not free.
static var _cache: Dictionary = {}
## Variant names, by file and prefix: listing them instantiates the scene.
static var _names: Dictionary = {}


## Retaining wall like KitWalls.terrace_wall: along +X from x = 0, base at y = 0, front
## on +Z at `thickness` / 2 with the coping jutting out.
static func terrace_wall(
	length: float, height: float, thickness: float, seed: int, p: PaletteTuning
) -> ArrayMesh:
	var count: int = maxi(1, roundi(length / MODULE))
	var scale := Vector3(
		length / (count * MODULE), height / TERRACE_HEIGHT, thickness / TERRACE_THICKNESS
	)
	var rng := _rng(seed)
	var parts: Array[Array] = []
	for i: int in count:
		var at := Vector3(i * MODULE * scale.x, 0, 0)
		parts.append(
			[_pick("pirca_terraza", "v", rng, p), Transform3D(Basis.from_scale(scale), at)]
		)
	return KitWalls.merge(parts)


## Free-standing wall like KitWalls.boundary_wall: 0.5 m thick, centred on z = 0, rows of
## 1 m modules up to `height` less the cap stones, which are not stretched.
static func boundary_wall(length: float, height: float, seed: int, p: PaletteTuning) -> ArrayMesh:
	var body_h: float = maxf(height - BOUNDARY_CAP, 0.2)
	var count: int = maxi(1, roundi(length / MODULE))
	var rows: int = maxi(1, roundi(body_h / BOUNDARY_ROW))
	var sx: float = length / (count * MODULE)
	var sy: float = body_h / (rows * BOUNDARY_ROW)
	var rng := _rng(seed)
	var parts: Array[Array] = []
	for i: int in count:
		var x: float = i * MODULE * sx
		for row: int in rows:
			var body := Transform3D(
				Basis.from_scale(Vector3(sx, sy, 1)), Vector3(x, row * BOUNDARY_ROW * sy, 0)
			)
			parts.append([_pick("pirca_linde", "v", rng, p), body])
		var cap := Transform3D(Basis.from_scale(Vector3(sx, 1, 1)), Vector3(x, body_h - 0.04, 0))
		parts.append([_pick("pirca_linde", "c", rng, p), cap])
	return KitWalls.merge(parts)


## Stone stairs like KitWalls.stairs: climbing `drop` towards -Z, bottom edge at
## z = steps * run, top edge at z = 0, centred on x = 0.
static func stairs(
	drop: float, width: float, rise: float, run: float, seed: int, p: PaletteTuning
) -> ArrayMesh:
	var count: int = maxi(1, ceili(drop / rise))
	var step_rise: float = drop / count
	var scale := Vector3(width / STEP_WIDTH, 1, run / STEP_RUN)
	var rng := _rng(seed)
	var parts: Array[Array] = []
	for k: int in count:
		var at := Vector3(0, step_rise * (k + 1), (count - k - 1) * run)
		parts.append([_pick("escalon", "s", rng, p), Transform3D(Basis.from_scale(scale), at)])
	return KitWalls.merge(parts)


## A house like KitBuildings.house: the ichu house of F12 task 3, fitted to `size`.
static func house(
	size: Vector3, seed: int, p: PaletteTuning, closed: bool = false, stone: bool = false
) -> ArrayMesh:
	if closed or stone:
		return KitBuildings.house(size, seed, p, closed, stone)
	var scale: Vector3 = size / HOUSE_LOT
	return KitWalls.merge([[piece("casa_ichu", "", p), Transform3D(Basis.from_scale(scale))]])


## A loose rock like KitBuildings.loose_rock (size 0, 1 or 2).
static func loose_rock(size: int, _seed: int, p: PaletteTuning) -> ArrayMesh:
	var i: int = clampi(size, 0, 2)
	return _scaled(piece("rocas", "r%d" % i, p), ROCK_RADII[i])


## The pebble that edges the path, like KitWalls.pebble.
static func pebble(_seed: int, p: PaletteTuning) -> ArrayMesh:
	return _scaled(piece("rocas", "g0", p), PEBBLE_RADIUS)


## A crag about `height` m tall, like KitBuildings.crag.
static func crag(height: float, _seed: int, p: PaletteTuning) -> ArrayMesh:
	return _scaled(piece("penon", "", p), height)


## An apu like LowPolyTerrain.mountain: radius 1, summit at y = 1, painted with the
## palette's mountain colour. A new mesh each time: BackdropBuilder bakes the sun into it.
static func mountain(seed: int, p: PaletteTuning) -> ArrayMesh:
	var names: PackedStringArray = _variants("apu", "a")
	return KitGlb.mesh_from(load(PATH % "apu") as PackedScene, p, names[absi(seed) % names.size()])


## One converted piece (all of it if `variant` is empty), shared: do not modify it.
static func piece(file: String, variant: String, p: PaletteTuning) -> ArrayMesh:
	var key: String = "%d/%s/%s" % [p.get_instance_id(), file, variant]
	if not _cache.has(key):
		_cache[key] = KitGlb.mesh_from(load(PATH % file) as PackedScene, p, variant)
	return _cache[key]


static func _pick(
	file: String, prefix: String, rng: RandomNumberGenerator, p: PaletteTuning
) -> ArrayMesh:
	var names: PackedStringArray = _variants(file, prefix)
	return piece(file, names[rng.randi_range(0, names.size() - 1)], p)


static func _variants(file: String, prefix: String) -> PackedStringArray:
	var key: String = file + "/" + prefix
	if not _names.has(key):
		var out := PackedStringArray()
		for name: String in KitGlb.variants(load(PATH % file) as PackedScene):
			if name.begins_with(prefix):
				out.append(name)
		_names[key] = out
	return _names[key]


static func _scaled(mesh: ArrayMesh, factor: float) -> ArrayMesh:
	return KitWalls.merge([[mesh, Transform3D(Basis.from_scale(Vector3.ONE * factor))]])


static func _rng(seed: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	return rng

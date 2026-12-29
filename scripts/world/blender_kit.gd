class_name BlenderKit
extends RefCounted
## The scenery kit modelled in Blender (F12 task 6), for layouts with `target_art`: the
## same pieces, signatures and frames as KitWalls, KitBuildings and LowPolyTerrain, so the
## builders swap one for the other. Modules of tools/blender/pieces/ tile and stretch to
## each length and height, and come back as one merged mesh, as the code pieces do.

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
## Lots of the houses (SectorLayout's `house_size` and `big_house_size`), and the width from
## which a house is the big one.
const HOUSE_LOT: Vector3 = Vector3(4.5, 2.2, 3.6)
const BIG_HOUSE_LOT: Vector3 = Vector3(7.0, 2.6, 4.2)
const BIG_FROM: float = 5.75
## How far the stones of a walled-up door sit behind the wall's face.
const WALLED_DOOR_INSET: float = 0.08
const POST_HEIGHT: float = 1.7
const POST_THICKNESS: float = 0.85
## Variant prefixes in objetos.glb.
const PROPS: Dictionary[KitProps.Kind, String] = {
	KitProps.Kind.HEARTH: "fogon",
	KitProps.Kind.POT: "olla",
	KitProps.Kind.BUNDLE: "fardo",
	KitProps.Kind.BASKET: "cesto",
	KitProps.Kind.SEAT: "asiento",
}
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


## A round pen like KitWalls.corral, in the same segments, with a post at each side of its
## opening.
static func corral(
	radius: float, height: float, gap_deg: float, seed: int, p: PaletteTuning
) -> ArrayMesh:
	var parts: Array[Array] = []
	for seg: Array in KitWalls.corral_segments(radius, gap_deg):
		# A little longer: the corners of the ring close.
		var xf: Transform3D = (seg[0] as Transform3D).translated_local(Vector3(-0.12, 0, 0))
		parts.append([boundary_wall((seg[1] as float) + 0.24, height, seed + parts.size(), p), xf])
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


## A house like KitBuildings.house, fitted to `size`: adobe or `stone`, normal or big, and
## `closed` with the stones that wall up its door.
static func house(
	size: Vector3, seed: int, p: PaletteTuning, closed: bool = false, stone: bool = false
) -> ArrayMesh:
	var big: bool = size.x >= BIG_FROM
	var body: ArrayMesh
	if stone:
		body = piece("casa_piedra", "grande" if big else "normal", p)
	elif big:
		body = _pick("casa_grande", "g", _rng(seed), p)
	else:
		body = piece("casa_ichu", "", p)
	var basis := Basis.from_scale(size / (BIG_HOUSE_LOT if big else HOUSE_LOT))
	var parts: Array[Array] = [[body, Transform3D(basis)]]
	if closed:
		var at := Vector3(0, 0, size.z * 0.5 - WALLED_DOOR_INSET)
		parts.append([_pick("puerta_tapiada", "p", _rng(seed), p), Transform3D(basis, at)])
	return KitWalls.merge(parts)


## The house seen from afar, like KitBuildings.far_house.
static func far_house(size: Vector3, seed: int, p: PaletteTuning) -> ArrayMesh:
	var basis := Basis.from_scale(size / HOUSE_LOT)
	return KitWalls.merge([[_pick("casa_lejana", "l", _rng(seed), p), Transform3D(basis)]])


## A gate post like KitWalls.wall_end.
static func wall_end(height: float, thickness: float, seed: int, p: PaletteTuning) -> ArrayMesh:
	# KitWalls.wall_end also stands a little proud of the wall it ends.
	var scale := Vector3(1, height / POST_HEIGHT, thickness * 1.15 / POST_THICKNESS)
	return KitWalls.merge(
		[[_pick("jamba", "j", _rng(seed), p), Transform3D(Basis.from_scale(scale))]]
	)


## Loose stones for a stream's bank, about 0.8 m long.
static func bank_stones(seed: int, p: PaletteTuning) -> ArrayMesh:
	return _pick("orilla", "o", _rng(seed), p)


## Something left behind by those who fled, like KitProps.piece.
static func prop(kind: KitProps.Kind, seed: int, p: PaletteTuning) -> ArrayMesh:
	return _pick("objetos", PROPS[kind], _rng(seed), p)


## The hub's shrine like KitBuildings.standing_huaca: the war stone, its ring of pirca and
## the offerings. There is one in the chapter, so it has no variants.
static func standing_huaca(p: PaletteTuning) -> ArrayMesh:
	return piece("adoratorio", "", p)


## A loose rock like KitBuildings.loose_rock (size 0, 1 or 2).
static func loose_rock(size: int, _seed: int, p: PaletteTuning) -> ArrayMesh:
	var i: int = clampi(size, 0, 2)
	return _scaled(piece("rocas", "r%d" % i, p), ROCK_RADII[i])


## The same rock, weathered: rolled stones and, the largest, a boulder of the wild ground.
static func worn_rock(size: int, p: PaletteTuning) -> ArrayMesh:
	var i: int = clampi(size, 0, 2)
	var rock: ArrayMesh = piece("canto", "b0", p) if i == 2 else piece("canto_rodado", "p%d" % i, p)
	return _scaled(rock, ROCK_RADII[i])


## A rolled stone that edges the path.
static func worn_pebble(p: PaletteTuning) -> ArrayMesh:
	return _scaled(piece("canto_rodado", "p2", p), PEBBLE_RADIUS)


## The pebble that edges the path, like KitWalls.pebble.
static func pebble(_seed: int, p: PaletteTuning) -> ArrayMesh:
	return _scaled(piece("rocas", "g0", p), PEBBLE_RADIUS)


## The huaca of Carmenca, like KitBuildings.huaca: its split rock, in the same ring of pirca
## and with the same offerings as the war stone.
static func rock_huaca(p: PaletteTuning) -> ArrayMesh:
	var parts: Array[Array] = [[piece("piedras_huaca", "huaca", p), Transform3D.IDENTITY]]
	for part: String in ["cerco", "ofrendas"]:
		parts.append([piece("adoratorio", part, p), Transform3D.IDENTITY])
	return KitWalls.merge(parts)


## A crag about `height` m tall, like KitBuildings.crag.
static func crag(height: float, _seed: int, p: PaletteTuning) -> ArrayMesh:
	return _scaled(piece("penon", "", p), height)


## A crag of tilted beds of rock about `height` m tall, for wild ground.
static func outcrop(height: float, seed: int, p: PaletteTuning) -> ArrayMesh:
	return _scaled(_pick("canto", "c", _rng(seed), p), height)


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

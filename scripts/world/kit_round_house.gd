class_name KitRoundHouse
extends RefCounted
## A round house of fieldstone under a cone of ichu, like the ones of the villages around
## Cusco before the empire (docs/fases/muestra-prologo.md). Same frame as the other houses:
## origin at the centre of the floor, the door on +Z. `size.x` is its diameter.

const SIDES: int = 12
const FAR_SIDES: int = 7
const COURSES: int = 6
const DOOR_COURSES: int = 4
const ROOF_LAYERS: int = 4
const OVERHANG: float = 0.4


static func house(size: Vector3, seed: int, p: PaletteTuning) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := LowPolyMesh.begin()
	var radius: float = size.x * 0.5
	var course: float = size.y / COURSES
	for i: int in SIDES:
		for k: int in COURSES:
			var door: bool = i == 0 and k < DOOR_COURSES
			# Each stone stands a little in or out of the ring; the door is a dark recess.
			var r: float = radius - 0.3 if door else radius + rng.randf_range(-0.05, 0.05)
			var tint: Color = p.stone_light.lerp(p.stone_dark, rng.randf_range(0.1, 0.9))
			# Mud between and over the stones.
			tint = Color(tint.lerp(p.adobe, rng.randf_range(0.15, 0.5)), p.stone_light.a)
			_panel(st, i, SIDES, r, r, k * course, (k + 1) * course, _dark(p) if door else tint)
	_roof(st, size, SIDES, ROOF_LAYERS, rng, p)
	return LowPolyMesh.end(st)


## The same house seen from afar: about 50 triangles.
static func far_house(size: Vector3, seed: int, p: PaletteTuning) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var st := LowPolyMesh.begin()
	var wall: Color = p.stone_light.lerp(p.adobe, 0.4)
	for i: int in FAR_SIDES:
		var r: float = size.x * 0.5
		_panel(st, i, FAR_SIDES, r, r, 0.0, size.y, wall.darkened(rng.randf_range(0.0, 0.2)))
	_roof(st, size, FAR_SIDES, 1, rng, p)
	return LowPolyMesh.end(st)


## Layers of thatch, each one a skirt that hangs a little over the one below.
static func _roof(
	st: SurfaceTool,
	size: Vector3,
	sides: int,
	layers: int,
	rng: RandomNumberGenerator,
	p: PaletteTuning
) -> void:
	var eave: float = size.x * 0.5 + OVERHANG
	var rise: float = size.x * 0.52
	var base: float = size.y - 0.2
	for layer: int in layers:
		var low: float = float(layer) / layers
		var high: float = float(layer + 1) / layers
		var r0: float = eave * (1.0 - low) + (0.12 if layer > 0 else 0.0)
		var r1: float = eave * (1.0 - high)
		for i: int in sides:
			var tint: Color = p.ichu.lerp(p.ichu.darkened(0.3), rng.randf())
			var hang: float = rng.randf_range(0.0, 0.12)
			_panel(st, i, sides, r0, r1, base + rise * low - hang, base + rise * high, tint)


## One side of a ring from radius `r0` at height `y0` to `r1` at `y1`; side 0 faces +Z.
static func _panel(
	st: SurfaceTool, i: int, sides: int, r0: float, r1: float, y0: float, y1: float, colour: Color
) -> void:
	var a: float = TAU * (i - 0.5) / sides
	var b: float = TAU * (i + 0.5) / sides
	var da := Vector3(sin(a), 0, cos(a))
	var db := Vector3(sin(b), 0, cos(b))
	var up := Vector3.UP
	LowPolyMesh.add_quad(
		st,
		da * r0 + up * y0,
		db * r0 + up * y0,
		db * r1 + up * y1,
		da * r1 + up * y1,
		colour,
		(da + db) * (y1 - y0) + up * (r0 - r1)
	)


static func _dark(p: PaletteTuning) -> Color:
	return p.stone_dark.darkened(0.6)

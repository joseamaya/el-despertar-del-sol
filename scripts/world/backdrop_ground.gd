class_name BackdropGround
extends RefCounted
## The far ground of a backdrop (F3 task 6, redone in F15): the valley floor with its plots
## and the dry hills around. Its corners are shifted and its colours change little by little:
## a square grid with a random tint per cell read as a tiled wall.

## How far a corner moves from its place in the grid (share of a cell).
const SHIFT: float = 0.36
## Width of the soft patches of the hills (m).
const PATCH: float = 420.0
## Distance over which the plots thin out into the hills (m).
const PLOTS_FADE: float = 450.0
## How much the faces near the sector differ from one another.
const NEAR_GRAIN: float = 0.7


## The ground in the sector's local frame.
static func mesh(
	b: BackdropLayout, layout: SectorLayout, p: PaletteTuning, eye: Vector3
) -> ArrayMesh:
	var rows_behind: int = ceili(b.behind / b.cell)
	var columns: int = int(b.size.x / b.cell)
	var rows: int = int(b.size.y / b.cell) + rows_behind
	# Align a row of vertices with the sector's lower edge so the two grounds meet there.
	var start: float = BackdropBuilder.slope_start(b, layout)
	var rows_up: float = ceilf((start + layout.size.y * 0.5) / b.cell) + rows_behind
	var origin := Vector2(-columns * b.cell * 0.5, start - rows_up * b.cell)
	var grid := PackedVector3Array()
	for iz: int in rows + 1:
		for ix: int in columns + 1:
			var xz: Vector2 = origin + Vector2(ix, iz) * b.cell
			if ix > 0 and iz > 0 and ix < columns and iz < rows and not _near(b, layout, xz):
				xz += _shift(ix, iz, b.seed) * b.cell * SHIFT
			grid.append(Vector3(xz.x, BackdropBuilder.height_at(b, layout, xz.x, xz.y), xz.y))
	var st := LowPolyMesh.begin()
	var row: int = columns + 1
	for iz: int in rows:
		for ix: int in columns:
			var a: Vector3 = grid[iz * row + ix]
			var c: Vector3 = grid[iz * row + ix + 1]
			var d: Vector3 = grid[(iz + 1) * row + ix + 1]
			var e: Vector3 = grid[(iz + 1) * row + ix]
			if (ix + iz) % 2 == 0:
				_add(st, b, p, eye, [a, c, d])
				_add(st, b, p, eye, [a, d, e])
			else:
				_add(st, b, p, eye, [a, c, e])
				_add(st, b, p, eye, [c, d, e])
	return LowPolyMesh.end(st)


## Colour of the ground before the haze: plots by the town, dry hills with soft patches.
static func colour_at(b: BackdropLayout, p: PaletteTuning, at: Vector2) -> Color:
	var hill: Color = p.earth.lerp(p.dry_grass, 0.5 + 0.4 * _patches(at, b.seed))
	var r: float = at.distance_to(b.town_centre)
	if at.y < b.slope_end_z or r > b.hills_start + PLOTS_FADE:
		return hill
	if r < b.town_radius * 0.9:
		return p.earth.lerp(p.dry_grass, 0.3)
	var pick: float = _plot_value(b, at)
	var plot: Color = p.field_green.lerp(p.field_ochre, pick)
	# Further out there are fewer plots, and they stand out less.
	var out: float = smoothstep(b.hills_start * 0.7, b.hills_start + PLOTS_FADE, r)
	return plot.lerp(hill, out)


static func _add(
	st: SurfaceTool, b: BackdropLayout, p: PaletteTuning, eye: Vector3, tri: Array[Vector3]
) -> void:
	var at: Vector3 = (tri[0] + tri[1] + tri[2]) / 3.0
	var colour: Color = colour_at(b, p, Vector2(at.x, at.z))
	# Close by, each face a little lighter or darker: one flat colour read as a slab.
	var grain: float = _hash(int(at.x), int(at.z), b.seed + 13) - 0.5
	grain *= NEAR_GRAIN * (1.0 - smoothstep(200.0, 700.0, Vector2(at.x, at.z).length()))
	colour = colour.lerp(p.dry_grass if grain > 0.0 else p.earth, absf(grain))
	colour = BackdropBuilder.hazed(b, p, colour, eye, at)
	LowPolyMesh.add_tri(st, tri[0], tri[1], tri[2], colour, Vector3.UP)


## By the sector the corners stay put: there the two grounds have to meet.
static func _near(b: BackdropLayout, layout: SectorLayout, xz: Vector2) -> bool:
	var beside: bool = absf(xz.x) < layout.size.x * 0.5 + b.cell * 2.0
	return (
		beside
		and xz.y > -layout.size.y * 0.5 - b.cell * 2.0
		and xz.y < BackdropBuilder.slope_start(b, layout) + b.cell
	)


static func _shift(ix: int, iz: int, seed: int) -> Vector2:
	return Vector2(_hash(ix, iz, seed), _hash(ix, iz, seed + 31)) * 2.0 - Vector2.ONE


## Plots of uneven shape: each point belongs to the nearest of some scattered centres.
static func _plot_value(b: BackdropLayout, at: Vector2) -> float:
	var cell := Vector2i(floori(at.x / b.plot), floori(at.y / b.plot))
	var best: float = INF
	var value: float = 0.0
	for dz: int in range(-1, 2):
		for dx: int in range(-1, 2):
			var c: Vector2i = cell + Vector2i(dx, dz)
			var centre: Vector2 = (
				(Vector2(c) + Vector2(_hash(c.x, c.y, b.seed), _hash(c.y, c.x, b.seed + 5)))
				* b.plot
			)
			var d: float = centre.distance_squared_to(at)
			if d < best:
				best = d
				value = _hash(c.x, c.y, b.seed + 9)
	return value


## Broad patches, from -1 to 1.
static func _patches(at: Vector2, seed: int) -> float:
	var k: float = TAU / PATCH
	var broad: float = sin(at.x * k * 0.6 + sin(at.y * k * 0.4) * 1.5 + seed)
	return broad * 0.6 + sin(at.y * k + at.x * k * 0.3 + seed * 1.7) * 0.4


static func _hash(x: int, y: int, seed: int) -> float:
	var h: float = absf(sin(x * 12.9898 + y * 78.233 + seed) * 43758.5453)
	return h - floorf(h)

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


## The ground in the sector's local frame.
static func mesh(
	b: BackdropLayout, layout: SectorLayout, p: PaletteTuning, eye: Vector3
) -> ArrayMesh:
	var rows_behind: int = ceili(b.behind / b.cell)
	var columns: int = int(b.size.x / b.cell)
	var rows: int = int(b.size.y / b.cell) + rows_behind
	# Align a row of vertices with the sector's lower edge so the two grounds meet there.
	var start: float = BackdropBuilder.slope_start(b, layout)
	var rows_up: float = ceilf((start - BackdropBuilder.top_edge(b, layout)) / b.cell) + rows_behind
	var origin := Vector2(-columns * b.cell * 0.5, start - rows_up * b.cell)
	var grid := PackedVector3Array()
	for iz: int in rows + 1:
		for ix: int in columns + 1:
			var xz: Vector2 = origin + Vector2(ix, iz) * b.cell
			if ix > 0 and iz > 0 and ix < columns and iz < rows and not _near(b, layout, xz):
				xz += _shift(ix, iz, b.seed) * b.cell * SHIFT
			grid.append(Vector3(xz.x, BackdropBuilder.height_at(b, layout, xz.x, xz.y), xz.y))
	var height := func(at: Vector2) -> float:
		return BackdropBuilder.height_at(b, layout, at.x, at.y)
	var normals := PackedVector3Array()
	var colours := PackedColorArray()
	for at: Vector3 in grid:
		var xz := Vector2(at.x, at.z)
		normals.append(LowPolyTerrain.normal_at(height, xz, b.cell * 0.5))
		var colour: Color = BackdropBuilder.hazed(b, p, colour_at(b, p, xz), eye, at)
		colours.append(Color(colour, farmed_at(b, xz)))
	return LowPolyTerrain.grid_mesh(grid, columns + 1, normals, colours)


## The green of the plots: half dry, for the season of the game is the dry one.
static func field_green(p: PaletteTuning) -> Color:
	return p.field_green.lerp(p.field_ochre, 0.6)


## How much of the ground is farmed, from the hills (0) to round the town (1).
static func farmed_at(b: BackdropLayout, at: Vector2) -> float:
	var r: float = at.distance_to(b.town_centre)
	var out: float = 1.0 - smoothstep(b.hills_start * 0.7, b.hills_start + PLOTS_FADE, r)
	var town: float = smoothstep(b.town_radius * 0.6, b.town_radius, r)
	var slope: float = smoothstep(b.slope_end_z - 60.0, b.slope_end_z + 60.0, at.y)
	return out * town * slope * (1.0 - _round_below(b, at))


## Colour of the ground before the haze: plots by the town, dry hills with soft patches.
static func colour_at(b: BackdropLayout, p: PaletteTuning, at: Vector2) -> Color:
	var hill: Color = p.earth.lerp(p.dry_grass, 0.5 + 0.4 * _patches(at, b.seed))
	var r: float = at.distance_to(b.town_centre)
	# The plots themselves are drawn by the shader over the mean of their two colours.
	var plots: Color = field_green(p).lerp(p.field_ochre, 0.5)
	var town: Color = p.earth.lerp(p.dry_grass, 0.3)
	var near: float = smoothstep(b.town_radius * 1.1, b.town_radius * 0.6, r)
	near = maxf(near, _round_below(b, at))
	return hill.lerp(plots, farmed_at(b, at)).lerp(town, near)


## 1 by the sector below this one, 0 far from it: its bare ground goes on past its edge.
static func _round_below(b: BackdropLayout, at: Vector2) -> float:
	if b.below == null:
		return 0.0
	var off: Vector2 = (at - Vector2(b.below_at.x, b.below_at.z)).abs() - b.below.size * 0.5
	return smoothstep(200.0, 20.0, off.max(Vector2.ZERO).length())


## By the sector the corners stay put: there the two grounds have to meet.
static func _near(b: BackdropLayout, layout: SectorLayout, xz: Vector2) -> bool:
	var beside: bool = absf(xz.x) < layout.size.x * 0.5 + b.cell * 2.0
	return (
		beside
		and xz.y > BackdropBuilder.top_edge(b, layout) - b.cell * 2.0
		and xz.y < BackdropBuilder.slope_start(b, layout) + b.cell
	)


static func _shift(ix: int, iz: int, seed: int) -> Vector2:
	return Vector2(_hash(ix, iz, seed), _hash(ix, iz, seed + 31)) * 2.0 - Vector2.ONE


## Broad patches, from -1 to 1.
static func _patches(at: Vector2, seed: int) -> float:
	var k: float = TAU / PATCH
	var broad: float = sin(at.x * k * 0.6 + sin(at.y * k * 0.4) * 1.5 + seed)
	return broad * 0.6 + sin(at.y * k + at.x * k * 0.3 + seed * 1.7) * 0.4


static func _hash(x: int, y: int, seed: int) -> float:
	var h: float = absf(sin(x * 12.9898 + y * 78.233 + seed) * 43758.5453)
	return h - floorf(h)

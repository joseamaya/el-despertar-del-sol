class_name SectorTerraces
extends RefCounted
## Where the retaining walls of a sector stand (F15): in runs with banks of earth between
## them, and always by the stairs.

## Metres of wall that always stay to each side of the stairs.
const BY_STAIRS: float = 2.5
const PIECE: float = 1.5
## Runs shorter than this are not worth building (m).
const SHORTEST: float = 3.0
## Size of the runs and gaps (m).
const RUN: float = 11.0


## The runs of wall of the step at `z`, from `left` to `right`: (x0, x1) each.
static func runs(layout: SectorLayout, z: float, left: float, right: float) -> PackedVector2Array:
	if layout.terrace_gaps <= 0.0:
		return PackedVector2Array([Vector2(left, right)])
	var count: int = maxi(1, roundi((right - left) / PIECE))
	var piece: float = (right - left) / count
	var noise := FastNoiseLite.new()
	noise.seed = int(z)
	noise.frequency = 0.5 / RUN
	noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	var heights := PackedFloat32Array()
	for i: int in count:
		heights.append(noise.get_noise_1d(i * piece))
	var sorted: PackedFloat32Array = heights.duplicate()
	sorted.sort()
	var level: float = sorted[mini(int(count * layout.terrace_gaps), count - 1)]
	var stairs: float = layout.path_x_at(z)
	var out := PackedVector2Array()
	var from: float = NAN
	for i: int in count + 1:
		var x: float = left + i * piece
		var by_stairs: bool = not is_nan(stairs) and absf(x + piece * 0.5 - stairs) < BY_STAIRS
		var built: bool = i < count and (heights[i] >= level or by_stairs)
		if built and is_nan(from):
			from = x
		elif not built and not is_nan(from):
			if x - from >= SHORTEST:
				out.append(Vector2(from, x))
			from = NAN
	return out

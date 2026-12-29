class_name SectorLayout
extends Resource
## The layout of a hillside sector as data (F3 task 4): a height profile along the slope,
## a walkable corridor with steep sides, the path and points of interest. Local frame:
## -Z is uphill. The level rotates the whole sector to face the real slope (Carmenca
## rises to the north-west of Cusco, HISTORICAL_REFERENCES).
##
## Terraces are steps in the profile: two points 1 m apart in Z with a jump in height.
## Retaining walls go wherever the profile climbs faster than WALL_GRADE.

## Grade (rise / run) above which a profile segment is a terrace step, not a slope.
const WALL_GRADE: float = 1.0
## A terrace step is short (1 m in the layouts). Longer steep segments are cliffs: no wall.
const STEP_MAX_RUN: float = 1.5
## Metres to each side over which the terrace steps even out up on the hills.
const EASING_REACH: float = 10.0

## Size of the sector (x across, y along the slope), metres.
@export var size: Vector2 = Vector2(240, 340)
## Height of the ground along the slope: points (z, height), any order (sorted on use).
@export var profile: PackedVector2Array = PackedVector2Array()
## Half width of the walkable corridor along the slope: points (z, half_width).
@export var corridor: PackedVector2Array = PackedVector2Array()
## The corridor's centre line, if it winds (F15): points (z, x), joined in smooth curves.
## Empty: x = 0 all along. Everything else in the layout is where it says, not relative to it.
## Only for sectors without terraces, whose walls run straight across.
@export var bends: PackedVector2Array = PackedVector2Array()
## Grade of the sides outside the corridor. Above 1.0 (45°) the player cannot climb them.
@export_range(0.5, 4.0, 0.05) var side_grade: float = 1.4
## The steep sides rise only this high (enough to block the player) and then roll on as
## gentle hills at `side_far_grade`, instead of walls up to the sector edge (F3 task 11:
## the sides read as cliffs). 0 = no cap.
@export_range(0.0, 100.0, 0.5, "suffix:m") var side_max_rise: float = 0.0
@export_range(0.0, 1.0, 0.01) var side_far_grade: float = 0.15
## Hills on the sides instead of straight cuts (F15 task 7). Optional; with them
## `side_grade`, `side_max_rise` and `side_far_grade` are not used.
@export var hills: HillTuning
## Main path: points (x, z) from the start to the end of the sector.
@export var path: PackedVector2Array = PackedVector2Array()
@export_range(1.0, 6.0, 0.1, "suffix:m") var path_width: float = 2.6
## Roads that go on past where Cusi can walk (F14: up the slope and down the valley from the
## hub): drawn like `path`, (x, z) each. `limits` closes them.
@export var roads: Array[PackedVector2Array] = []
## Invisible walls (x0, z0, x1, z1), only where nothing else can stop Cusi: across a road or a
## stream.
@export var limits: PackedVector4Array = PackedVector4Array()
## Retaining walls: thickness (covers the 1 m step cell) and how far into the sides.
@export_range(0.4, 1.5, 0.05, "suffix:m") var wall_thickness: float = 1.0
## Share of each terrace whose wall has fallen or was never built: a bank of earth there (F15).
## Whole ones from side to side read as the walls of a fortress. 0: whole.
@export_range(0.0, 0.9, 0.05) var terrace_gaps: float = 0.0
## Boundary walls where the ground falls away: (x0, z0, x1, z1) each.
@export var boundary_walls: PackedVector4Array = PackedVector4Array()
@export_range(0.5, 2.0, 0.05, "suffix:m") var boundary_height: float = 1.1
## Joins the boundary walls of each square of this side in one mesh: a town with a hundred short
## ones cost a draw call each, and another for its shadow. 0: one mesh each.
@export_range(0.0, 100.0, 5.0, "suffix:m") var boundary_chunk: float = 0.0
## Points of interest, all (x, z).
@export var start: Vector2 = Vector2.ZERO
## Whether the sector has the huaca and the family's llamas (F8 task 11: the prologue and
## the hub have neither; before, both were built at the origin, on the path).
@export var has_huaca: bool = true
@export var has_llamas: bool = true
@export var huaca: Vector2 = Vector2.ZERO
## A thread of smoke from the offering at the huaca, so it can be found from the path
## (F4 task 6): where it rises from (offset from the huaca) and how high. 0: none.
@export var huaca_smoke_offset: Vector2 = Vector2(0.6, 1.8)
@export_range(0.0, 30.0, 0.5, "suffix:m") var huaca_smoke_height: float = 0.0
## Boulders on end that the huaca's vision wakes (F15, StandingStones): (x, z, height).
@export var standing_stones: PackedVector3Array = PackedVector3Array()
## Slice story points (F4 task 2): where the family asks for help (Apoyo) and where the
## slice ends.
@export var family: Vector2 = Vector2.ZERO
## The family's llamas, in a corral past the houses (F4 task 6): the corral's centre
## (its corral is the one in `corrals` at this point).
@export var llamas: Vector2 = Vector2.ZERO
## Where Vicaquirao waits at the opening (F4 task 3); he faces the valley.
@export var mentor: Vector2 = Vector2.ZERO
@export var ending: Vector2 = Vector2.ZERO
## Where Cusi looks at the end of the slice: Cusco down in the valley (F4 task 7). Far
## outside the sector; only its marker is built.
@export var cusco_view: Vector2 = Vector2.ZERO
## More named markers (F8 task 8): in the hub, where Apo Mayta and the curacas stand. (x, z).
@export var points: Dictionary[StringName, Vector2] = {}
## Respawn points after a defeat, in the order they are reached; they face uphill.
@export var checkpoints: PackedVector2Array = PackedVector2Array()
## Encounter zones: (x, z, radius). Order: skirmish 1, skirmish 2, the pass.
@export var encounters: PackedVector3Array = PackedVector3Array()
## Enemies waiting in each encounter zone (same order as `encounters`).
@export var encounter_enemies: PackedInt32Array = PackedInt32Array()
## Reinforcements of each encounter zone (same order): (x, z, count). They come from
## (x, z), uphill, once the zone's first warriors have fallen (F4 task 12b).
@export var encounter_reinforcements: PackedVector3Array = PackedVector3Array()
## Scouts that walk a route instead of waiting (F9 task 12): by spawn index (the waiting
## warriors of every zone, counted in order), the route's points (x, z). The warrior starts
## at its spawn point and walks the route in a loop.
@export var patrols: Dictionary[int, PackedVector2Array] = {}
## Houses: (x, z, yaw in degrees).
@export var houses: PackedVector3Array = PackedVector3Array()
## House sizes (x width, y wall height, z depth): the common one and the bigger one of the
## houses listed in `big_houses` (F9 task 4: the hub's main houses), by index in `houses`.
@export var house_size: Vector3 = Vector3(4.5, 2.2, 3.6)
@export var big_house_size: Vector3 = Vector3(7.0, 2.6, 4.2)
@export var big_houses: PackedInt32Array = PackedInt32Array()
## Houses of any other size, by index in `houses`: a town grown without a plan.
@export var house_sizes: Dictionary[int, Vector3] = {}
## Round houses (KitRoundHouse), by index in `houses`; their size's x is the diameter.
@export var round_houses: PackedInt32Array = PackedInt32Array()
## Houses of stone under ichu instead of adobe (F9: the old house of the Sun, Inticancha,
## «una pequeña casa de piedra cubierta de paja», Cieza), by index in `houses`.
@export var stone_houses: PackedInt32Array = PackedInt32Array()
## Houses left shut by the families who fled (the door walled up with stones), by index.
@export var closed_houses: PackedInt32Array = PackedInt32Array()
## Stone posts at the sides of an opening in a wall, such as a kancha's gate: (x, z, yaw in
## degrees; yaw 0 runs the post along X).
@export var gate_posts: PackedVector3Array = PackedVector3Array()
@export_range(0.5, 3.0, 0.05, "suffix:m") var gate_post_height: float = 1.7
## Houses beyond the walkable ground (F9: the city goes on past the hub): (x, z, yaw in
## degrees). Drawn only, without collider or shadow; they stand where Cusi cannot go.
@export var outskirts: PackedVector3Array = PackedVector3Array()
## How much the size of those houses varies (0.2: 20 % either way), and one in how many is
## round (0: none).
@export_range(0.0, 0.4, 0.05) var outskirts_spread: float = 0.0
@export_range(0, 20, 1) var outskirts_round_every: int = 0
## Springs that soak the ground (SectorWetland): (x, z, radius).
@export var wetlands: PackedVector3Array = PackedVector3Array()
## Streams that cross the sector (F9: the city between two streams, their banks eaten by
## the floods, Betanzos cap. XIII): each a line of points (x, z), downstream last. The
## ground is cut into a shallow bed along them.
@export var streams: Array[PackedVector2Array] = []
@export_range(0.5, 6.0, 0.1, "suffix:m") var stream_width: float = 2.4
@export_range(0.0, 2.0, 0.05, "suffix:m") var stream_depth: float = 0.6
## How much the width of a stream changes along it (share of it), and how far its banks slope.
@export_range(0.0, 0.8, 0.05) var stream_vary: float = 0.0
@export_range(0.5, 5.0, 0.1, "suffix:m") var stream_bank: float = 1.0
## Wild ground (F15, SectorWild): weathered boulders in groups instead of loose rocks spread
## evenly, water up to its shore, plants in drifts and trees.
@export var wild: bool = false
## Crags of tilted beds breaking out of the hillsides (wild ground).
@export_range(0, 200, 1) var outcrops: int = 0
## Wild ground on gentle hills: outcrops sink deeper and plants take the light of their slope.
@export var gentle: bool = false
## Weathered stones and crags, as on wild ground, on tended land.
@export var worn_stones: bool = false
## Groves: (x, z, radius, number of trees), and the kind of each (SectorWild.Species).
@export var groves: PackedVector4Array = PackedVector4Array()
@export var grove_kinds: PackedInt32Array = PackedInt32Array()
## Huacas that only stand there, without the slice's offering (F9 task 4: the one in the
## hub's square): (x, z, yaw in degrees; the opening of the ring faces +Z at yaw 0).
@export var shrines: PackedVector3Array = PackedVector3Array()
## Corrals: (x, z, radius); opening downhill (+Z).
@export var corrals: PackedVector3Array = PackedVector3Array()
## Maize fields (F11, the ayllu of the valley): x, z of the centre, width (x) and depth
## (z) in metres. Ploughed soil and maize, nothing that blocks.
@export var fields: PackedVector4Array = PackedVector4Array()
## Crags framing the pass: (x, z, height).
@export var crags: PackedVector3Array = PackedVector3Array()
## Traces of the people who fled (F4 task 12c): (x, z, yaw in degrees, KitProps.Kind).
@export var props: PackedVector4Array = PackedVector4Array()
## Height of the thin smoke still rising from each hearth (0: none).
@export_range(0.0, 10.0, 0.5, "suffix:m") var hearth_smoke_height: float = 0.0
@export_range(0.0, 1.0, 0.05) var hearth_smoke_opacity: float = 0.4
## Irrigation channel: points (x, z) along a terrace.
@export var channel: PackedVector2Array = PackedVector2Array()
## Loose rocks scattered over the sector (deterministic).
@export_range(0, 2000, 1) var rock_count: int = 160
@export var rock_seed: int = 3
## Performance (F3 task 10): whether the ground casts sun shadows (walls, houses and rocks
## always do), and the ground cell across X on the inaccessible sides (2 = same as the
## corridor).
@export var ground_shadow: bool = true
## Target art (F12 task 6): walls, stairs, houses, rocks, crags and apus from the Blender
## kit (BlenderKit) instead of the code kit. Only Carmenca has it for now.
@export var target_art: bool = false
@export_range(2.0, 16.0, 1.0, "suffix:m") var side_cell: float = 2.0
## Vegetation (F3 task 8): plants per square metre on the steep sides and inside the
## corridor, how far up the sides they grow, and how far away they stop being drawn.
@export_range(0.0, 2.0, 0.005) var ichu_side_density: float = 0.6
@export_range(0.0, 2.0, 0.005) var ichu_corridor_density: float = 0.14
@export_range(0.0, 0.5, 0.001) var shrub_density: float = 0.012
@export_range(0.0, 80.0, 1.0, "suffix:m") var plant_side_band: float = 25.0
@export_range(10.0, 300.0, 1.0, "suffix:m") var plant_range: float = 65.0
@export_range(10.0, 100.0, 1.0, "suffix:m") var plant_chunk: float = 40.0
@export var plant_seed: int = 21
## Rotation of the whole sector around Y (degrees) so that local -Z faces the real uphill.
@export_range(-180.0, 180.0, 1.0, "suffix:°") var facing_deg: float = 45.0

# Sorted copies of profile and corridor, rebuilt when the source arrays change.
var _easing_src: PackedVector2Array
var _easing: Dictionary[float, float] = {}
var _profile_src: PackedVector2Array
var _profile_sorted: PackedVector2Array
var _corridor_src: PackedVector2Array
var _corridor_sorted: PackedVector2Array
var _bends_src: PackedVector2Array
var _bends_sorted: PackedVector2Array


## Size of house `index` in `houses`.
func house_size_at(index: int) -> Vector3:
	var common: Vector3 = big_house_size if big_houses.has(index) else house_size
	return house_sizes.get(index, common)


## Whether `xz` lies in a maize field, or within `margin` of one.
func in_field(xz: Vector2, margin: float = 0.0) -> bool:
	for f: Vector4 in fields:
		if absf(xz.x - f.x) < f.z * 0.5 + margin and absf(xz.y - f.y) < f.w * 0.5 + margin:
			return true
	return false


## True if `xz` is within `reach` of one of the `shrines` (to keep scatter out of them).
func near_shrine(xz: Vector2, reach: float) -> bool:
	for s: Vector3 in shrines:
		if xz.distance_to(Vector2(s.x, s.y)) < reach:
			return true
	return false


## Ground height at a local point: profile along Z plus the steep sides, cut down along
## the streams.
func height_at(x: float, z: float) -> float:
	var h: float = profile_at(z)
	var ground: float = h + side_height(x, z, corridor_half_width(z))
	if streams.is_empty():
		return ground
	var to_stream: float = distance_to_stream(Vector2(x, z))
	var half: float = stream_half_at(z)
	if to_stream >= half + stream_bank:
		return ground
	# The bed follows the profile, below it; the bank slopes up to the ground.
	var bed: float = h - stream_depth
	var t: float = clampf((to_stream - half) / stream_bank, 0.0, 1.0)
	return minf(ground, lerpf(bed, maxf(ground, h), t))


## Half the width of the streams' bed where they cross `z`.
func stream_half_at(z: float) -> float:
	var wave: float = sin(z * 0.23 + 1.3) * 0.6 + sin(z * 0.091 + 4.0) * 0.4
	return stream_width * 0.5 * (1.0 + stream_vary * wave)


## Distance from `xz` to the nearest stream's line (INF without streams).
func distance_to_stream(xz: Vector2) -> float:
	var best: float = INF
	for line: PackedVector2Array in streams:
		best = SectorLines.distance(xz, line, best)
	return best


## Where the centre of the corridor is (x) at `z`.
func centre_at(z: float) -> float:
	if bends.is_empty():
		return 0.0
	if _bends_src != bends:
		_bends_src = bends.duplicate()
		_bends_sorted = SectorLines.sorted(bends)
	return SectorLines.interpolate(_bends_sorted, z, true)


## How far (x, z) lies beyond the edge of the corridor; negative inside it.
func outside_at(x: float, z: float) -> float:
	return absf(x - centre_at(z)) - corridor_half_width(z)


## The farthest from x = 0 that the corridor gets; from its centre line, if not `with_bends`.
func corridor_reach(with_bends: bool = true) -> float:
	var widest: float = 0.0
	for p: Vector2 in corridor:
		widest = maxf(widest, p.y)
	var turn: float = 0.0
	for p: Vector2 in bends:
		turn = maxf(turn, absf(p.y))
	return widest + (turn if with_bends else 0.0)


## Height over the profile at (x, z), where the corridor is `half` wide to each side.
func side_height(x: float, z: float, half: float) -> float:
	x -= centre_at(z)
	var outside: float = absf(x) - half
	if hills == null:
		return side_rise(outside)
	var to_end: float = size.y * 0.5 - absf(z)
	var rise: float = hills.height(outside, signf(x), z, to_end)
	# The terraces are Cusi's side of the hill: up the slope their steps fade out.
	var fade: float = smoothstep(hills.wander + 1.5, hills.wander + 7.0, outside)
	return rise if fade <= 0.0 else rise + _step_easing(z) * fade


## How far from the centre line the side `sgn` (-1 or 1) has risen `rise` metres at `z`.
func side_reach(sgn: float, z: float, rise: float) -> float:
	var half: float = corridor_half_width(z)
	if hills == null:
		return half + rise / side_grade
	var out: float = 0.0
	while out < hills.wander + 10.0 and hills.height(out, sgn, z) < rise:
		out += 0.1
	return half + out


## From the profile with its terrace steps to the slope they average to, at `z`. 0 far from
## any step.
func _step_easing(z: float) -> float:
	if _easing_src != profile:
		_easing_src = profile.duplicate()
		_easing.clear()
	if not _easing.has(z):
		var near: bool = false
		for step: Vector3 in terrace_steps():
			near = near or absf(step.x - z) < EASING_REACH * 2.0
		var mean: float = 0.0
		if near:
			for k: int in range(-4, 5):
				mean += profile_at(z + k * EASING_REACH * 0.25) / 9.0
		_easing[z] = mean - profile_at(z) if near else 0.0
	return _easing[z]


## Height of the side above the profile, `outside` metres beyond the corridor edge.
func side_rise(outside: float) -> float:
	if outside <= 0.0:
		return 0.0
	if side_max_rise <= 0.0:
		return outside * side_grade
	var steep_run: float = side_max_rise / side_grade
	if outside <= steep_run:
		return outside * side_grade
	return side_max_rise + (outside - steep_run) * side_far_grade


## Height of the profile alone (corridor centre).
func profile_at(z: float) -> float:
	if _profile_src != profile:
		_profile_src = profile.duplicate()
		_profile_sorted = SectorLines.sorted(profile)
	return SectorLines.interpolate(_profile_sorted, z)


func corridor_half_width(z: float) -> float:
	if _corridor_src != corridor:
		_corridor_src = corridor.duplicate()
		_corridor_sorted = SectorLines.sorted(corridor)
	return SectorLines.interpolate(_corridor_sorted, z)


## Terrace steps found in the profile: Vector3(z_low, height_low, height_high) for each
## segment steeper than WALL_GRADE and no longer than STEP_MAX_RUN, where z_low is the
## downhill edge of the step.
func terrace_steps() -> PackedVector3Array:
	var steps := PackedVector3Array()
	var pts: PackedVector2Array = SectorLines.sorted(profile)
	for i: int in range(pts.size() - 1):
		var a: Vector2 = pts[i]
		var b: Vector2 = pts[i + 1]
		var run: float = absf(b.x - a.x)
		var rise: float = b.y - a.y
		if run > 0.0 and run <= STEP_MAX_RUN and absf(rise) / run > WALL_GRADE:
			var low: Vector2 = a if a.y < b.y else b
			var high: Vector2 = b if a.y < b.y else a
			steps.append(Vector3(low.x, low.y, high.y))
	return steps


## Path points in 3D on the ground (local frame).
func path_points() -> PackedVector3Array:
	var pts := PackedVector3Array()
	for p: Vector2 in path:
		pts.append(Vector3(p.x, height_at(p.x, p.y), p.y))
	return pts


## The path and the roads that go on past it.
func road_lines() -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = [path]
	out.append_array(roads)
	return out


## X where the path or a road crosses `z`, or NAN if none does.
func path_x_at(z: float) -> float:
	for line: PackedVector2Array in road_lines():
		var x: float = SectorLines.x_at(line, z)
		if not is_nan(x):
			return x
	return NAN


## Horizontal distance from a point (x, z) to the path or the roads.
func distance_to_path(xz: Vector2) -> float:
	var best: float = INF
	for line: PackedVector2Array in road_lines():
		best = SectorLines.distance(xz, line, best)
	return best


## Total length of the path in metres (horizontal).
func path_length() -> float:
	return SectorLines.length(path)

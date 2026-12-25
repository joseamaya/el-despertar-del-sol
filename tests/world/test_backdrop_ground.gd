extends GdUnitTestSuite
## The far ground (F15): from the prologue it read as a tiled wall, with a straight top edge
## and a random tint per square cell.

const PALETTE: PaletteTuning = preload("res://resources/style/palette_amanecer_calido.tres")
const LEVELS: Array[String] = [
	"prologo", "carmenca", "centro", "campo", "provisiones", "susurpuquio"
]


func _backdrop(level: String) -> BackdropLayout:
	return load("res://resources/levels/%s_backdrop.tres" % level) as BackdropLayout


## Seen from the town, the top of the hills rises and falls instead of being one height.
func test_the_hills_are_not_a_wall() -> void:
	for level: String in LEVELS:
		var b: BackdropLayout = _backdrop(level)
		var low: float = INF
		var high: float = -INF
		for k: int in 72:
			var dir := Vector2.from_angle(TAU * k / 72.0)
			var steepest: float = -INF
			for r: int in range(1200, 3400, 40):
				var at: Vector2 = b.town_centre + dir * r
				steepest = maxf(steepest, (b.valley_at(at.x, at.y) - b.floor_height) / r)
			low = minf(low, steepest)
			high = maxf(high, steepest)
		assert_float(high - low).override_failure_message(level).is_greater(0.03)


## Neighbouring spots of a hill are nearly the same colour.
func test_the_hills_change_colour_little_by_little() -> void:
	var b: BackdropLayout = _backdrop("prologo")
	for k: int in 60:
		var at: Vector2 = b.town_centre + Vector2.from_angle(k * 0.1) * 2200.0
		var here: Color = BackdropGround.colour_at(b, PALETTE, at)
		var beside: Color = BackdropGround.colour_at(b, PALETTE, at + Vector2(b.cell, 0.0))
		assert_float(absf(here.get_luminance() - beside.get_luminance())).is_less(0.08)


## The corners by the sector stay on the grid, so its lower edge still meets the backdrop.
func test_the_ground_meets_the_lower_edge_of_the_sector() -> void:
	var b: BackdropLayout = _backdrop("provisiones")
	_check_the_edge(b, load("res://resources/levels/provisiones_layout.tres") as SectorLayout)


## Under Carmenca it is the edge of the prologue's Cusco, which lies right below.
func test_the_ground_meets_the_lower_edge_of_the_sector_below() -> void:
	_check_the_edge(
		_backdrop("carmenca"), load("res://resources/levels/carmenca_layout.tres") as SectorLayout
	)


func _check_the_edge(b: BackdropLayout, l: SectorLayout) -> void:
	var low: SectorLayout = l if b.below == null else b.below
	var at: Vector3 = Vector3.ZERO if b.below == null else b.below_at
	var edge: float = BackdropBuilder.slope_start(b, l)
	var on_edge: int = 0
	for v: Vector3 in BackdropGround.mesh(b, l, PALETTE, Vector3.ZERO).get_faces():
		if absf(v.z - edge) < 0.01 and absf(v.x - at.x) <= low.size.x * 0.5:
			on_edge += 1
			var ground: float = low.height_at(v.x - at.x, v.z - at.z) + at.y
			assert_float(v.y).is_equal_approx(ground, 0.5)
	assert_int(on_edge).is_greater(0)


## Right past the lower edge the ground only goes down: no bank behind the last wall.
func test_there_is_no_bank_past_the_lower_edge() -> void:
	for level: String in LEVELS:
		var b: BackdropLayout = _backdrop(level)
		var layouts: Array[String] = [level]
		if level == "campo":
			layouts = ["presos", "disputa", "combate"]
		for name: String in layouts:
			var l := load("res://resources/levels/%s_layout.tres" % name) as SectorLayout
			var last: float = l.height_at(0.0, l.size.y * 0.5) + 0.5
			for z: int in range(int(l.size.y * 0.5) + 1, int(b.slope_end_z), 10):
				var here: float = BackdropBuilder.height_at(b, l, 0.0, z)
				if z >= BackdropBuilder.slope_start(b, l):
					(
						assert_float(here)
						. override_failure_message("%s: z %d" % [name, z])
						. is_less_equal(last)
					)
					last = here + 0.5

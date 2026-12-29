extends GdUnitTestSuite
## Natural slopes and meadows (F15: Provisiones, and then Combate and Disputa): what is planted
## there leaves the way, the fields and the houses clear, and no other level has changed.

const VALLEY: SectorLayout = preload("res://resources/levels/provisiones_layout.tres")
const NATURAL: PackedStringArray = ["provisiones", "combate", "disputa"]
const LEVELS: String = "res://resources/levels/"
const AMBIENCES: String = "res://resources/ambience/"
## Where the cinematic look was first tried (DECISIONS/0030).
const SAMPLE: String = "carmenca"


func test_only_the_approved_levels_are_gentle() -> void:
	for file: String in ResourceLoader.list_directory(LEVELS):
		var layout := load(LEVELS + file) as SectorLayout
		if layout != null:
			var natural: bool = NATURAL.has(file.trim_suffix("_layout.tres"))
			natural = natural or file == SAMPLE + "_layout.tres"
			assert_bool(layout.gentle).override_failure_message(file).is_equal(natural)


## The distant ground is painted in every level (DECISIONS/0030); the tall golden turf is not.
func test_only_the_approved_levels_have_a_meadow() -> void:
	for file: String in ResourceLoader.list_directory(AMBIENCES):
		var tuning := load(AMBIENCES + file) as AmbienceTuning
		if tuning == null or file == SAMPLE + ".tres" or NATURAL.has(file.trim_suffix(".tres")):
			continue
		assert_float(tuning.turf_gold + tuning.turf_tall).override_failure_message(file).is_equal(
			0.0
		)


func test_the_boulders_leave_the_path_the_fields_and_the_houses_free() -> void:
	for level: String in NATURAL:
		var layout := load(LEVELS + level + "_layout.tres") as SectorLayout
		var placed: Dictionary[String, Array] = SectorWild.rock_placements(layout)
		for variant: String in placed:
			for xf: Transform3D in placed[variant]:
				var xz := Vector2(xf.origin.x, xf.origin.z)
				var note: String = "%s %s" % [level, xz]
				var clear: float = layout.distance_to_path(xz) - xf.basis.get_scale().x
				assert_float(clear).override_failure_message(note).is_greater(
					layout.path_width * 0.5 - 0.3
				)
				assert_bool(layout.in_field(xz)).override_failure_message(note).is_false()
				for h: Vector3 in layout.houses:
					assert_float(xz.distance_to(Vector2(h.x, h.y))).is_greater(4.0)


func test_the_stream_keeps_off_the_path_the_fields_and_the_houses() -> void:
	for line: PackedVector2Array in VALLEY.streams:
		for at: Vector2 in line:
			var half: float = VALLEY.stream_half_at(at.y) + VALLEY.stream_bank
			assert_float(VALLEY.distance_to_path(at)).is_greater(half + VALLEY.path_width * 0.5)
			assert_bool(VALLEY.in_field(at, half)).override_failure_message(str(at)).is_false()
			for h: Vector3 in VALLEY.houses:
				assert_float(at.distance_to(Vector2(h.x, h.y))).is_greater(half + 3.0)

extends GdUnitTestSuite
## Natural slopes and meadows (F15, the sample of Provisiones): what is planted there leaves the
## way, the fields and the houses clear, and no other level has changed.

const VALLEY: SectorLayout = preload("res://resources/levels/provisiones_layout.tres")
const MEADOW: AmbienceTuning = preload("res://resources/ambience/provisiones.tres")
const LEVELS: String = "res://resources/levels/"
const AMBIENCES: String = "res://resources/ambience/"


func test_only_the_sample_is_gentle() -> void:
	for file: String in ResourceLoader.list_directory(LEVELS):
		var layout := load(LEVELS + file) as SectorLayout
		if layout != null and layout != VALLEY:
			assert_bool(layout.gentle).override_failure_message(file).is_false()


func test_only_the_sample_has_a_meadow() -> void:
	for file: String in ResourceLoader.list_directory(AMBIENCES):
		var tuning := load(AMBIENCES + file) as AmbienceTuning
		if tuning == null or tuning == MEADOW:
			continue
		var sum: float = tuning.far_blend + tuning.soil_banks + tuning.far_tussocks
		sum += tuning.turf_gold + tuning.turf_tall
		assert_float(sum).override_failure_message(file).is_equal(0.0)


func test_the_boulders_leave_the_path_the_fields_and_the_houses_free() -> void:
	var placed: Dictionary[String, Array] = SectorWild.rock_placements(VALLEY)
	for variant: String in placed:
		for xf: Transform3D in placed[variant]:
			var xz := Vector2(xf.origin.x, xf.origin.z)
			var r: float = xf.basis.get_scale().x
			var note: String = str(xz)
			assert_float(VALLEY.distance_to_path(xz) - r).override_failure_message(note).is_greater(
				VALLEY.path_width * 0.5 - 0.3
			)
			assert_bool(VALLEY.in_field(xz)).override_failure_message(note).is_false()
			for h: Vector3 in VALLEY.houses:
				assert_float(xz.distance_to(Vector2(h.x, h.y))).is_greater(4.0)


func test_the_stream_keeps_off_the_path_the_fields_and_the_houses() -> void:
	for line: PackedVector2Array in VALLEY.streams:
		for at: Vector2 in line:
			var half: float = VALLEY.stream_half_at(at.y) + VALLEY.stream_bank
			assert_float(VALLEY.distance_to_path(at)).is_greater(half + VALLEY.path_width * 0.5)
			assert_bool(VALLEY.in_field(at, half)).override_failure_message(str(at)).is_false()
			for h: Vector3 in VALLEY.houses:
				assert_float(at.distance_to(Vector2(h.x, h.y))).is_greater(half + 3.0)

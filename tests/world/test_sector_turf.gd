extends GdUnitTestSuite
## Short grass near the way (F15): never on the path, and few enough to draw.

const LAYOUT: SectorLayout = preload("res://resources/levels/carmenca_layout.tres")
const AMBIENCE: AmbienceTuning = preload("res://resources/ambience/carmenca.tres")


func test_it_grows_off_the_path_and_on_the_ground() -> void:
	var chunks: Dictionary[Vector2i, Array] = SectorTurf.placements(LAYOUT, AMBIENCE)
	assert_int(chunks.size()).is_greater(10)
	var on_path: int = 0
	var floating: int = 0
	var most: int = 0
	for at: Vector2i in chunks:
		most = maxi(most, chunks[at].size())
		for xf: Transform3D in chunks[at]:
			var xz := Vector2(xf.origin.x, xf.origin.z)
			on_path += 1 if LAYOUT.distance_to_path(xz) < LAYOUT.path_width * 0.5 else 0
			var off: float = absf(LAYOUT.height_at(xz.x, xz.y) - xf.origin.y)
			floating += 1 if off > 0.05 else 0
	assert_int(on_path).is_equal(0)
	assert_int(floating).is_equal(0)
	assert_int(most).is_less_equal(int(SectorTurf.CHUNK * SectorTurf.CHUNK * AMBIENCE.turf * 1.2))

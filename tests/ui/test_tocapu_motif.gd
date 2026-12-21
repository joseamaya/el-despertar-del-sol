extends GdUnitTestSuite
## F12 task 8: the drawings of a tocapu band are flat squares that stay inside their own
## cell, whatever the motif; the checks run through three colours, as the belt of Cusi's
## unku, and every other stair is turned over.

const MOTIFS: Array[UiStyle.Motif] = [
	UiStyle.Motif.CHECKS, UiStyle.Motif.NESTED, UiStyle.Motif.STEPS
]


func test_every_motif_stays_inside_its_cell() -> void:
	var cell := Rect2(0.0, 0.0, 1.0, 1.0)
	for motif: UiStyle.Motif in MOTIFS:
		for index: int in 4:
			var tiles: Array[Array] = TocapuMotif.tiles(motif, index)
			assert_bool(tiles.is_empty()).is_false()
			for tile: Array in tiles:
				var rect: Rect2 = tile[0]
				assert_bool(cell.encloses(rect)).is_true()
				assert_bool(rect.has_area()).is_true()


func test_the_checks_run_through_three_colours() -> void:
	var seen: Dictionary = {}
	for index: int in 3:
		for tile: Array in TocapuMotif.tiles(UiStyle.Motif.CHECKS, index):
			seen[tile[1]] = true
	assert_int(seen.size()).is_equal(3)
	assert_bool(seen.has(TocapuMotif.Slot.GROUND)).is_false()
	# The run moves on from one drawing to the next: no two the same side by side.
	var first: Array[Array] = TocapuMotif.tiles(UiStyle.Motif.CHECKS, 0)
	var second: Array[Array] = TocapuMotif.tiles(UiStyle.Motif.CHECKS, 1)
	assert_bool(first[1][1] == second[0][1]).is_false()


func test_every_other_stair_is_turned_over() -> void:
	var up: Array[Array] = TocapuMotif.tiles(UiStyle.Motif.STEPS, 0)
	var down: Array[Array] = TocapuMotif.tiles(UiStyle.Motif.STEPS, 1)
	assert_int(up.size()).is_equal(TocapuMotif.STAIRS)
	assert_bool(up[0][1] == down[0][1]).is_false()
	# Going up, the stairs stand on the bottom; turned over, they hang from the top.
	assert_float((up[0][0] as Rect2).end.y).is_equal_approx(1.0 - TocapuMotif.INSET, 0.001)
	assert_float((down[0][0] as Rect2).position.y).is_equal_approx(TocapuMotif.INSET, 0.001)


func test_as_many_drawings_as_fit_and_at_least_one() -> void:
	assert_int(TocapuMotif.count(520.0, 20.0)).is_equal(26)
	assert_int(TocapuMotif.count(10.0, 20.0)).is_equal(1)
	assert_int(TocapuMotif.count(100.0, 0.0)).is_equal(1)

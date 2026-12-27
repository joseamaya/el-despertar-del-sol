extends GdUnitTestSuite
## The filmed bot's pace: a short line stays the shortest time, a long one as long as it
## takes to read.


func test_a_line_stays_as_long_as_it_takes_to_read() -> void:
	assert_float(FilmPlaythroughDriver.reading_time("Sí.")).is_equal(FilmPlaythroughDriver.SHORTEST)
	var long: float = FilmPlaythroughDriver.reading_time("a".repeat(170))
	assert_float(long).is_equal_approx(FilmPlaythroughDriver.PAUSE + 10.0, 0.01)

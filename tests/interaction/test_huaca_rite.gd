extends GdUnitTestSuite
## Unit: where the stone figures of the huaca vision stand (pure, no scene).

const LAYOUT: String = "res://resources/levels/carmenca_layout.tres"
const TUNING: String = "res://resources/tuning/huaca_rite.tres"


func test_figures_stand_in_an_arc_downhill_of_the_huaca() -> void:
	var layout := load(LAYOUT) as SectorLayout
	var t := load(TUNING) as HuacaRiteTuning
	var places: PackedVector2Array = HuacaRite.figure_places(layout, t)
	assert_int(places.size()).is_equal(t.figures)
	for p: Vector2 in places:
		var d: float = p.distance_to(layout.huaca)
		assert_float(d).is_between(t.distance_min - 0.01, t.distance_max + 0.01)
		# Downhill (+Z), over the terraces, and inside the walkable corridor.
		assert_float(p.y).is_greater(layout.huaca.y)
		assert_float(absf(p.x)).is_less(layout.corridor_half_width(p.y))


func test_figure_places_are_deterministic() -> void:
	var layout := load(LAYOUT) as SectorLayout
	var t := load(TUNING) as HuacaRiteTuning
	assert_array(HuacaRite.figure_places(layout, t)).is_equal(HuacaRite.figure_places(layout, t))


## F11 task 4: the war stone's vision is rows of spearmen, one behind the other, in front of
## the stone, in the tuning's direction.
func test_the_war_stone_vision_stands_in_rows() -> void:
	var t := load("res://resources/tuning/huaca_piedra_guerra.tres") as HuacaRiteTuning
	assert_int(t.shape).is_equal(HuacaRiteTuning.Shape.LANCER)
	var origin := Vector2(-7.0, 2.0)
	var places: PackedVector2Array = HuacaRite.places_around(origin, t)
	assert_int(places.size()).is_equal(t.rows * t.per_row)
	var dir := Vector2(sin(deg_to_rad(t.direction_deg)), cos(deg_to_rad(t.direction_deg)))
	for p: Vector2 in places:
		var along: float = (p - origin).dot(dir)
		assert_float(along).is_greater(t.distance_min - 0.5)
		assert_float(along).is_less(t.distance_min + t.rows * t.row_gap)

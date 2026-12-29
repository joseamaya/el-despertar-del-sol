extends GdUnitTestSuite
## Unit: the visions of the huacas (pure, no scene): the stones of Carmenca and the
## spearmen of the war stone.

const LAYOUT: String = "res://resources/levels/carmenca_layout.tres"
const STONES: String = "res://resources/tuning/huaca_piedras.tres"


## F15: the stones wake one after another inside the fog, all stand at once, and all are
## stones again before it clears.
func test_the_stones_are_warriors_only_inside_the_fog() -> void:
	var t := load(STONES) as StoneVisionTuning
	var last: int = (load(LAYOUT) as SectorLayout).standing_stones.size() - 1
	var all_awake: float = t.wake_at + last * t.stagger + t.wake_time
	assert_float(all_awake).is_less(t.sleep_at)
	assert_float(t.sleep_at + t.sleep_time).is_less(t.duration)
	for i: int in [0, last]:
		assert_float(StoneVision.warrior_at(0.0, i, t)).is_equal(0.0)
		assert_float(StoneVision.warrior_at(all_awake, i, t)).is_equal(1.0)
		assert_float(StoneVision.warrior_at(t.duration, i, t)).is_equal(0.0)
	var time: float = 0.0
	while time < t.duration:
		if StoneVision.warrior_at(time, 0, t) > 0.02:
			assert_float(StoneVision.fog_at(time, t)).is_greater(0.6)
		time += 0.05
	assert_float(StoneVision.fog_at(0.0, t)).is_equal(0.0)
	assert_float(StoneVision.fog_at(t.duration, t)).is_equal(0.0)


## The view leaves Cusi once the fog is up and before the first stone wakes, and he has it
## back when they sleep.
func test_the_shot_shows_them_first_and_last_as_stones() -> void:
	var t := load(STONES) as StoneVisionTuning
	assert_float(t.shot_from).is_less(t.wake_at)
	assert_float(StoneVision.fog_at(t.shot_from, t)).is_greater(0.8)
	assert_float(t.shot_until).is_greater_equal(t.sleep_at + t.sleep_time)


## F11 task 4: the war stone's vision is rows of spearmen, one behind the other, in front of
## the stone, in the tuning's direction.
func test_the_war_stone_vision_stands_in_rows() -> void:
	var t := load("res://resources/tuning/huaca_piedra_guerra.tres") as HuacaRiteTuning
	assert_object(t.stones).is_null()
	var origin := Vector2(-7.0, 2.0)
	var places: PackedVector2Array = HuacaRite.places_around(origin, t)
	assert_int(places.size()).is_equal(t.rows * t.per_row)
	var dir := Vector2(sin(deg_to_rad(t.direction_deg)), cos(deg_to_rad(t.direction_deg)))
	for p: Vector2 in places:
		var along: float = (p - origin).dot(dir)
		assert_float(along).is_greater(t.distance_min - 0.5)
		assert_float(along).is_less(t.distance_min + t.rows * t.row_gap)

extends GdUnitTestSuite
## Who is there with what Apoyo (F10 task 8): `SectorPerson.is_present()` reads the level
## of every ayllu listed, the flag it needs and the flag it must not have. Without the
## chapter (tests, benchmark, 0.2-slice) every ayllu is Neutral and no flag is set.

const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"

var _support: SupportLedger
var _progress: ChapterProgress


func before_test() -> void:
	var chapter := load(CHAPTER) as ChapterData
	_support = SupportLedger.new(chapter.support)
	_progress = ChapterProgress.new(chapter)


func _person(ayllus: Array[StringName], min_level: int, max_level: int = 2) -> SectorPerson:
	var p := SectorPerson.new()
	p.ayllus = ayllus
	p.min_level = min_level as SupportLedger.Level
	p.max_level = max_level as SupportLedger.Level
	return p


func test_without_conditions_always_there() -> void:
	var p := SectorPerson.new()
	assert_bool(p.is_present(null, null)).is_true()
	assert_bool(p.is_present(_support, _progress)).is_true()


func test_comes_with_the_apoyo_of_their_ayllu() -> void:
	var p := _person([&"ayllu_valle"], SupportLedger.Level.SYMPATHIZER)
	assert_bool(p.is_present(null, null)).is_false()
	assert_bool(p.is_present(_support, _progress)).is_false()
	_support.gain(&"quilescachis")
	assert_bool(p.is_present(_support, _progress)).is_false()
	_support.gain(&"ayllu_valle")
	assert_bool(p.is_present(_support, _progress)).is_true()
	_support.gain(&"ayllu_valle")
	assert_bool(p.is_present(_support, _progress)).is_true()


func test_armed_men_only_with_an_ally() -> void:
	var p := _person([&"ayllu_valle"], SupportLedger.Level.ALLY)
	_support.gain(&"ayllu_valle")
	assert_bool(p.is_present(_support, _progress)).is_false()
	_support.gain(&"ayllu_valle")
	assert_bool(p.is_present(_support, _progress)).is_true()


func test_gone_once_any_listed_ayllu_is_won() -> void:
	var p := _person(
		[&"ayllu_valle", &"quilescachis", &"pueblo_camino"],
		SupportLedger.Level.NEUTRAL,
		SupportLedger.Level.NEUTRAL
	)
	assert_bool(p.is_present(null, null)).is_true()
	_support.gain(&"ayllu_carmenca")
	assert_bool(p.is_present(_support, _progress)).is_true()
	_support.gain(&"pueblo_camino")
	assert_bool(p.is_present(_support, _progress)).is_false()


func test_flags() -> void:
	var needs := SectorPerson.new()
	needs.flag = &"disputa_irse"
	var shuns := SectorPerson.new()
	shuns.without_flag = &"disputa_irse"
	assert_bool(needs.is_present(null, null)).is_false()
	assert_bool(shuns.is_present(null, null)).is_true()
	_progress.set_flag(&"disputa_irse")
	assert_bool(needs.is_present(_support, _progress)).is_true()
	assert_bool(shuns.is_present(_support, _progress)).is_false()

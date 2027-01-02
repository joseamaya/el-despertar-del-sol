extends GdUnitTestSuite
## Who fights at Cusi's side (F10 task 9): a group comes with its level flag (Carmenca's
## llamas) or with its ayllu's Apoyo and the chapter flags it asks. Two men of Carmenca walk
## with him in every mission of the curacas, or one loyal warrior if he did not help them
## (F15, DECISIONS/0033); the prologue, the hub and Susurpuquio bring nobody.

const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"
const WITH_ALLIES: Dictionary[String, String] = {
	"res://scenes/levels/carmenca.tscn": "res://resources/tuning/support_allies.tres",
	"res://scenes/levels/mision_combate.tscn": "res://resources/tuning/support_allies_curacas.tres",
}
const ESCORT: String = "res://resources/tuning/support_allies_escolta.tres"
const WITH_ESCORT: Array[String] = [
	"res://scenes/levels/mision_provisiones.tscn",
	"res://scenes/levels/mision_presos.tscn",
	"res://scenes/levels/mision_disputa.tscn",
]
const WITHOUT: Array[String] = [
	"res://scenes/levels/prologo.tscn",
	"res://scenes/levels/centro.tscn",
	"res://scenes/levels/mision_esbozo.tscn",
	"res://scenes/levels/susurpuquio.tscn",
]

var _support: SupportLedger
var _progress: ChapterProgress


func before_test() -> void:
	var chapter := load(CHAPTER) as ChapterData
	_support = SupportLedger.new(chapter.support)
	_progress = ChapterProgress.new(chapter)


func _group(
	ayllu: StringName, flag: StringName = &"", without: StringName = &""
) -> SupportAllyGroup:
	var g := SupportAllyGroup.new()
	g.ayllu = ayllu
	g.flag = flag
	g.without_flag = without
	return g


func test_with_the_apoyo_of_their_ayllu() -> void:
	var g := _group(&"ayllu_valle")
	assert_bool(g.comes(null, null, null)).is_false()
	assert_bool(g.comes(null, _support, _progress)).is_false()
	_support.gain(&"ayllu_valle")
	assert_bool(g.comes(null, _support, _progress)).is_true()


func test_chapter_flags() -> void:
	var stay := _group(&"pueblo_camino", &"", &"disputa_irse")
	var leave := _group(&"pueblo_camino", &"disputa_irse")
	_support.gain(&"pueblo_camino")
	assert_bool(stay.comes(null, _support, _progress)).is_true()
	assert_bool(leave.comes(null, _support, _progress)).is_false()
	_progress.set_flag(&"disputa_irse")
	assert_bool(stay.comes(null, _support, _progress)).is_false()
	assert_bool(leave.comes(null, _support, _progress)).is_true()


func test_the_curacas_send_two_of_the_road_if_they_stayed_one_if_some_left() -> void:
	var tuning := load(WITH_ALLIES.values()[1]) as SupportAlliesTuning
	_support.gain(&"pueblo_camino")
	var men: Callable = func() -> int:
		var n: int = 0
		for g: SupportAllyGroup in tuning.groups:
			n += g.count if not g.walks_along and g.comes(null, _support, _progress) else 0
		return n
	assert_int(men.call()).is_equal(2)
	_progress.set_flag(&"disputa_irse")
	assert_int(men.call()).is_equal(1)
	assert_array(tuning.zones).contains_exactly([1, 2])


## Who walks with Cusi, by what he did at Carmenca: never nobody inside the chapter.
func test_two_of_carmenca_walk_with_him_or_one_loyal_warrior() -> void:
	for path: String in [ESCORT, WITH_ALLIES.values()[1]]:
		var tuning := load(path) as SupportAlliesTuning
		assert_object(tuning.follow).is_not_null()
		var support := SupportLedger.new((load(CHAPTER) as ChapterData).support)
		var walking: Callable = func() -> Array[SupportAllyGroup]:
			return tuning.groups.filter(
				func(g: SupportAllyGroup) -> bool:
					return g.walks_along and g.comes(null, support, _progress)
			)
		var alone: Array[SupportAllyGroup] = walking.call()
		assert_int(alone.size()).is_equal(1)
		assert_int(alone[0].count).is_equal(1)
		assert_str(alone[0].look.resource_path).ends_with("loyal_warrior.tres")
		support.gain(&"ayllu_carmenca")
		var helped: Array[SupportAllyGroup] = walking.call()
		assert_int(helped.size()).is_equal(1)
		assert_int(helped[0].count).is_equal(2)
		for g: SupportAllyGroup in tuning.groups:
			if g.walks_along:
				assert_bool(g.comes(null, null, null)).is_false()


func test_each_level_brings_its_own_men() -> void:
	for path: String in WITH_ALLIES:
		var level: Node = (load(path) as PackedScene).instantiate()
		var allies := level.find_child("SupportAllies") as SupportAllies
		assert_str(allies.tuning.resource_path).is_equal(WITH_ALLIES[path])
		level.free()
	for path: String in WITH_ESCORT:
		var level: Node = (load(path) as PackedScene).instantiate()
		var allies := level.find_child("SupportAllies") as SupportAllies
		assert_str(allies.tuning.resource_path).is_equal(ESCORT)
		level.free()
	for path: String in WITHOUT:
		var level: Node = (load(path) as PackedScene).instantiate()
		var allies := level.find_child("SupportAllies") as SupportAllies
		assert_array(allies.tuning.zones).override_failure_message(path).is_empty()
		assert_array(allies.tuning.groups).override_failure_message(path).is_empty()
		level.free()

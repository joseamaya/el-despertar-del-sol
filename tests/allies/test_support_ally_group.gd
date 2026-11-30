extends GdUnitTestSuite
## Who fights at Cusi's side (F10 task 9): a group comes with its level flag (Carmenca's
## llamas) or with its ayllu's Apoyo and the chapter flags it asks. Only Carmenca and «Ante
## los curacas» bring men: the other levels built on Carmenca bring nobody, even with the
## pass's ayllu won (before, its comuneros would have joined the third fight of missions A
## and B).

const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"
const WITH_ALLIES: Dictionary[String, String] = {
	"res://scenes/levels/carmenca.tscn": "res://resources/tuning/support_allies.tres",
	"res://scenes/levels/mision_combate.tscn": "res://resources/tuning/support_allies_curacas.tres",
}
const WITHOUT: Array[String] = [
	"res://scenes/levels/prologo.tscn",
	"res://scenes/levels/centro.tscn",
	"res://scenes/levels/mision_esbozo.tscn",
	"res://scenes/levels/mision_provisiones.tscn",
	"res://scenes/levels/mision_presos.tscn",
	"res://scenes/levels/mision_disputa.tscn",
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
			n += g.count if g.comes(null, _support, _progress) else 0
		return n
	assert_int(men.call()).is_equal(2)
	_progress.set_flag(&"disputa_irse")
	assert_int(men.call()).is_equal(1)
	assert_array(tuning.zones).contains_exactly([1, 2])


func test_only_carmenca_and_the_slope_bring_men() -> void:
	for path: String in WITH_ALLIES:
		var level: Node = (load(path) as PackedScene).instantiate()
		var allies := level.find_child("SupportAllies") as SupportAllies
		assert_str(allies.tuning.resource_path).is_equal(WITH_ALLIES[path])
		level.free()
	for path: String in WITHOUT:
		var level: Node = (load(path) as PackedScene).instantiate()
		var allies := level.find_child("SupportAllies") as SupportAllies
		assert_array(allies.tuning.zones).override_failure_message(path).is_empty()
		assert_array(allies.tuning.groups).override_failure_message(path).is_empty()
		level.free()

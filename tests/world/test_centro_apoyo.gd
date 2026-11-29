extends GdUnitTestSuite
## The Apoyo seen in the hub (F10 task 8): with Simpatizante, people come back to their
## ayllu's kancha; with Aliado, armed men stand by their curaca. The road village shows
## Cusi's choice: «Quedaos» brings its men armed at once; «Que se vaya quien quiera» leaves
## fewer people, and the ones who left come back with Aliado. The men of the Carmenca pass
## come if the llamas were freed. The old woman stops saying the curacas will not come once
## one of them supports Cusi.

const SCENE: String = "res://scenes/levels/centro.tscn"
const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"
## The three curacas of the hub, and Carmenca's ayllu.
const HUB_AYLLUS: Array[StringName] = [&"ayllu_valle", &"quilescachis", &"pueblo_camino"]
## In `centro_people.tres`: «Los curacas no vendrán hasta ver quién gana».
const CURACAS_LINE: int = 3

var _support: SupportLedger
var _progress: ChapterProgress
var _crowd: SectorCrowd
var _people: SectorCrowd


func before_test() -> void:
	var chapter := load(CHAPTER) as ChapterData
	_support = SupportLedger.new(chapter.support)
	_progress = ChapterProgress.new(chapter)


## Loads the hub as the game shell would, with this Apoyo and these flags.
func _hub() -> void:
	var level: Node = auto_free((load(SCENE) as PackedScene).instantiate())
	(level.find_child("LevelEntry") as LevelEntry).prepare(
		{"support": _support, "progress": _progress}
	)
	var runner: GdUnitSceneRunner = scene_runner(level)
	(runner.find_child("CameraRig") as CameraController).capture_mouse = false
	_crowd = runner.find_child("SupportCrowd") as SectorCrowd
	_people = runner.find_child("Crowd") as SectorCrowd
	await runner.simulate_frames(5)


## How many of the Apoyo's people are there, of this ayllu (any, if empty).
func _present(ayllu: StringName = &"") -> int:
	var n: int = 0
	for i: int in _crowd.count():
		if _crowd.body(i) == null:
			continue
		if ayllu == &"" or _crowd.people.people[i].ayllus.has(ayllu):
			n += 1
	return n


func _armed(ayllu: StringName) -> int:
	var n: int = 0
	for i: int in _crowd.count():
		var p: SectorPerson = _crowd.people.people[i]
		if (
			_crowd.body(i) != null
			and p.ayllus.has(ayllu)
			and p.look.resource_path.ends_with("armed_comunero.tres")
		):
			n += 1
	return n


func _raise(ayllus: Array[StringName], times: int) -> void:
	for id: StringName in ayllus:
		_support.gain(id, times)


func test_neutral_hub_is_as_before() -> void:
	await _hub()
	assert_int(_present()).is_equal(0)
	assert_object(_people.body(CURACAS_LINE)).is_not_null()


func test_sympathizer_brings_people_home_without_arms() -> void:
	_raise([&"ayllu_valle"], 1)
	await _hub()
	assert_int(_present(&"ayllu_valle")).is_equal(4)
	assert_int(_armed(&"ayllu_valle")).is_equal(0)
	assert_int(_present(&"quilescachis")).is_equal(0)
	assert_object(_people.body(CURACAS_LINE)).is_null()


func test_ally_brings_armed_men() -> void:
	_raise([&"ayllu_valle", &"quilescachis"], 2)
	await _hub()
	for id: StringName in [&"ayllu_valle", &"quilescachis"]:
		assert_int(_present(id)).is_equal(7)
		assert_int(_armed(id)).is_equal(3)


func test_stay_brings_the_village_men_armed_at_once() -> void:
	_raise([&"pueblo_camino"], 1)
	_progress.set_flag(&"disputa_quedarse")
	await _hub()
	assert_int(_present(&"pueblo_camino")).is_equal(7)
	assert_int(_armed(&"pueblo_camino")).is_equal(3)


func test_leave_brings_fewer_and_the_ones_who_left_come_back_as_allies() -> void:
	_raise([&"pueblo_camino"], 1)
	_progress.set_flag(&"disputa_irse")
	await _hub()
	assert_int(_present(&"pueblo_camino")).is_equal(2)
	assert_int(_armed(&"pueblo_camino")).is_equal(0)


func test_the_ones_who_left_come_back_with_ally() -> void:
	_raise([&"pueblo_camino"], 2)
	_progress.set_flag(&"disputa_irse")
	await _hub()
	assert_int(_present(&"pueblo_camino")).is_equal(6)
	assert_int(_armed(&"pueblo_camino")).is_equal(1)
	var elder: bool = false
	for i: int in _crowd.count():
		if _crowd.body(i) != null and _crowd.people.people[i].line == &"HUB_SUPPORT_CAMINO_BACK":
			elder = true
	assert_bool(elder).is_true()


func test_the_men_of_the_pass() -> void:
	_raise([&"ayllu_carmenca"], 1)
	await _hub()
	assert_int(_present(&"ayllu_carmenca")).is_equal(2)
	assert_object(_people.body(CURACAS_LINE)).is_not_null()


func test_worst_case_everyone() -> void:
	_raise(HUB_AYLLUS, 2)
	_raise([&"ayllu_carmenca"], 2)
	_progress.set_flag(&"disputa_quedarse")
	await _hub()
	assert_int(_present()).is_equal(23)


func test_their_lines_reach_the_subtitle() -> void:
	_raise([&"ayllu_valle"], 1)
	await _hub()
	var said: Array[StringName] = []
	_crowd.person_spoke.connect(func(_s: StringName, line: StringName) -> void: said.append(line))
	var level := _crowd.level
	level.player.global_position = level.to_global_point(Vector2(-27, -20))
	for i: int in 30:
		await get_tree().physics_frame
	assert_array(said).contains([&"HUB_SUPPORT_VALLE"])
	var passing := _crowd.get_parent().find_child("PassingLine") as PassingLine
	assert_bool(passing.is_showing()).is_true()

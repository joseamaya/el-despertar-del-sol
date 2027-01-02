extends GdUnitTestSuite
## The first visit to the hub (F15): who speaks to Cusi is in front of him, and then goes to
## their own place.

const SCENE: String = "res://scenes/levels/centro.tscn"
const CHAPTER: String = "res://resources/chapters/capitulo_1.tres"
const SUPPORT: String = "res://resources/support/capitulo_1_apoyo.tres"

var _runner: GdUnitSceneRunner
var _talks: HubTalks
var _level: SectorLevel
var _player: PlayerController
var _dialogue: DialoguePlayer


func before_test() -> void:
	_runner = scene_runner(SCENE)
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	_talks = _runner.find_child("HubTalks") as HubTalks
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_player = _runner.find_child("Player") as PlayerController
	_dialogue = _runner.find_child("DialoguePlayer") as DialoguePlayer
	_talks.progress = ChapterProgress.new(load(CHAPTER) as ChapterData)
	_talks.progress.complete(&"prologo")
	_talks.progress.complete(&"carmenca")
	await _runner.simulate_frames(5)


func after_test() -> void:
	Engine.time_scale = 1.0
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## F15: their voices came with nobody in sight. They wait where Cusi arrives, and then walk
## to their own places, where they can be talked to.
func test_who_speaks_on_arrival_is_there_and_goes_home() -> void:
	_talks.arrival_delay = 0.0
	(_runner.find_child("HubArrival") as HubArrival).walk_speed = 4.0
	var vicaquirao := _runner.scene().get_node(^"Vicaquirao") as SectorNpc
	var apo := _runner.scene().get_node(^"ApoMayta") as SectorNpc
	_talks.start()
	await _runner.simulate_frames(3)
	for npc: SectorNpc in [vicaquirao, apo]:
		assert_float(npc.global_position.distance_to(_player.global_position)).is_less(8.0)
	for i: int in 30:
		if _dialogue.is_playing():
			_dialogue.advance()
		await get_tree().process_frame
	assert_bool(vicaquirao.is_walking()).is_true()
	_player.global_position = _level.marker_position(&"Mentor") + Vector3.UP * 0.1
	assert_object(_talks.nearest_talk()).is_null()
	Engine.time_scale = 8.0
	for i: int in 1200:
		if not vicaquirao.is_walking() and not apo.is_walking():
			break
		await get_tree().physics_frame
	Engine.time_scale = 1.0
	for npc: SectorNpc in [vicaquirao, apo]:
		assert_bool(npc.is_walking()).is_false()
		assert_vector(npc.global_position).is_equal(_level.marker_position(npc.marker))


## F15: "I will help you" did not answer "go tonight to the spring".
func test_the_night_talk_has_its_own_answer() -> void:
	var night: HubTalk = load("res://resources/dialogue/centro/charla_susurpuquio.tres")
	assert_object(night.question).is_not_null()
	assert_object(night.question).is_not_same(_talks.question)


## F15: the lines in passing stayed on screen over the talks.
func test_no_line_in_passing_while_cusi_is_held() -> void:
	var passing := _runner.find_child("PassingLine") as PassingLine
	passing.crowd.person_spoke.emit(&"NAME_COMUNERA", &"PROLOGUE_PEOPLE_COMING")
	assert_bool(passing.is_showing()).is_true()
	PlayerHold.set_held(_player, [], true)
	await _runner.simulate_frames(3)
	assert_bool(passing.is_showing()).is_false()
	PlayerHold.set_held(_player, [], false)


## F15: "talk to…" was written over what people say in passing.
func test_the_prompt_is_clear_of_the_lines_in_passing() -> void:
	var passing := _runner.find_child("PassingLine") as PassingLine
	var prompt := _runner.find_child("InteractionPrompt") as InteractionPrompt
	_player.global_position = _level.marker_position(&"Curaca_valle") + Vector3(1.5, 0.1, 1.5)
	passing.crowd.person_spoke.emit(&"NAME_COMUNERA", &"PROLOGUE_PEOPLE_COMING")
	await _runner.simulate_frames(5)
	var line := passing.find_child("Line", true, false) as Label
	var label := prompt.find_children("*", "Label", true, false)[0] as Label
	assert_bool(line.is_visible_in_tree() and label.is_visible_in_tree()).is_true()
	assert_bool(line.get_global_rect().intersects(label.get_global_rect())).is_false()


## Plays the arrival with Carmenca's ayllu on Cusi's side or not; the last line heard.
func _last_line(carmenca: bool) -> DialogueLine:
	var ledger := SupportLedger.new(load(SUPPORT) as SupportTuning)
	if carmenca:
		ledger.gain(&"ayllu_carmenca")
	(_runner.find_child("SupportAllies") as SupportAllies).support = ledger
	_talks.arrival_delay = 0.0
	var heard: Array[DialogueLine] = [null]
	_dialogue.line_shown.connect(func(_i: int) -> void: heard[0] = _dialogue.current_line())
	_talks.start()
	for i: int in 60:
		if _dialogue.is_playing():
			_dialogue.advance()
		await get_tree().process_frame
	return heard[0]


## DECISIONS/0033: who goes with Cusi on the missions says so, and is there to be seen.
func test_a_man_of_carmenca_says_they_go_with_him() -> void:
	var line: DialogueLine = await _last_line(true)
	assert_str(String(line.text)).is_equal("HUB_ESCORT_CARMENCA")
	_assert_companion_is(line.speaker)


func test_without_carmenca_the_loyal_warrior_speaks() -> void:
	var line: DialogueLine = await _last_line(false)
	assert_str(String(line.text)).is_equal("HUB_ESCORT_LOYAL")
	_assert_companion_is(line.speaker)


func test_the_companion_is_hidden_after_the_first_visit() -> void:
	_talks.progress.set_flag(HubTalks.ARRIVAL_FLAG)
	assert_object(await _last_line(true)).is_null()
	assert_bool((_runner.scene().get_node(^"Acompanante") as Node3D).visible).is_false()


func _assert_companion_is(speaker: StringName) -> void:
	var man := _runner.scene().get_node(^"Acompanante") as SectorNpc
	assert_bool(man.visible and man.is_walking()).is_true()
	var framing := _runner.find_child("DialogueFraming") as DialogueFraming
	assert_object(framing.body_of(speaker)).is_same(man)

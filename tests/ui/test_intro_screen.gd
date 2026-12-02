extends GdUnitTestSuite
## The chapter's intro (F11, decision P0 of docs/fases/F11-hilo-narrativo.md, moved before
## the game at the developer's request): "New game" shows the prologue's three lines on
## black while the prologue loads behind, still; when they end, or are skipped, the level
## starts. "Continue" does not show it.

const SCENE: String = "res://scenes/game.tscn"
const INTRO: String = "res://resources/ui/intro_capitulo_1.tres"
const TEST_PATH: String = "user://test_intro_partida.json"

var _save: SaveGame
var _saved_path: String


func before_test() -> void:
	_save = get_node(^"/root/Save") as SaveGame
	_saved_path = _save.path
	_save.path = TEST_PATH
	_save.erase()


func after_test() -> void:
	get_tree().paused = false
	_save.erase()
	_save.path = _saved_path


func _wait_loaded(host: LevelHost) -> void:
	for i: int in 600:
		if not host.is_loading():
			break
		await get_tree().process_frame
	for i: int in 5:
		await get_tree().process_frame


## A copy of the intro's timing, short, so the test does not wait seconds.
func _quick(screen: IntroScreen) -> void:
	var quick := screen.intro.duplicate() as IntroData
	quick.seconds_per_line = 0.3
	quick.fade = 0.1
	quick.fade_out = 0.1
	quick.skip_after = 0.0
	screen.intro = quick


func test_the_lines_are_the_prologue_s() -> void:
	var data := load(INTRO) as IntroData
	assert_array(data.lines).is_equal(
		[&"CTX_PROLOGUE_1", &"CTX_PROLOGUE_2", &"CTX_PROLOGUE_3"] as Array[StringName]
	)


func test_new_game_plays_it_over_the_prologue_held_still() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	var screen := runner.find_child("IntroScreen") as IntroScreen
	_quick(screen)
	shell.new_game()
	assert_bool(screen.is_playing()).is_true()
	assert_str(screen.shown_text()).is_equal(tr(&"CTX_PROLOGUE_1"))
	# Over the loading screen: the load does not show.
	assert_int(screen.layer).is_greater((runner.find_child("LoadingScreen") as CanvasLayer).layer)
	await _wait_loaded(host)
	assert_str(String(host.current_id())).is_equal("prologo")
	if screen.is_playing():
		assert_int(host.current_level().process_mode).is_equal(Node.PROCESS_MODE_DISABLED)
	var shown: Array[String] = []
	for i: int in 300:
		if not screen.is_playing():
			break
		if not shown.has(screen.shown_text()):
			shown.append(screen.shown_text())
		await get_tree().process_frame
	assert_bool(screen.is_playing()).is_false()
	assert_bool(shown.has(tr(&"CTX_PROLOGUE_3"))).is_true()
	assert_int(host.current_level().process_mode).is_equal(Node.PROCESS_MODE_INHERIT)
	# The black opens on Cusi.
	for i: int in 60:
		await get_tree().process_frame
	assert_bool(screen.is_covering()).is_false()


func test_it_can_be_skipped() -> void:
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var host := runner.find_child("LevelHost") as LevelHost
	var screen := runner.find_child("IntroScreen") as IntroScreen
	shell.new_game()
	await _wait_loaded(host)
	assert_bool(screen.is_playing()).is_true()
	# Past the moment the press that chose "New game" might still be held.
	await get_tree().create_timer(screen.intro.skip_after + 0.1).timeout
	assert_bool(screen.is_playing()).is_true()
	# The prologue is there, held still behind the black.
	assert_int(host.current_level().process_mode).is_equal(Node.PROCESS_MODE_DISABLED)
	var press := InputEventAction.new()
	press.action = &"ui_cancel"
	press.pressed = true
	screen._unhandled_input(press)
	assert_bool(screen.is_playing()).is_false()
	assert_int(host.current_level().process_mode).is_equal(Node.PROCESS_MODE_INHERIT)


func test_continue_does_not_play_it() -> void:
	_save.write(
		{"chapter": {"missions": {"prologo": "active"}}, "level": "prologo", "level_state": {}}
	)
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var screen := runner.find_child("IntroScreen") as IntroScreen
	assert_bool(shell.continue_game()).is_true()
	assert_bool(screen.is_playing()).is_false()
	assert_bool(screen.is_covering()).is_false()

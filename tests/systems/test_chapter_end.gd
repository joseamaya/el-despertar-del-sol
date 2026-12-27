extends GdUnitTestSuite
## The end of Chapter I (F11 task 3b, docs/fases/F11-diseno-susurpuquio.md §5): when the
## night at Susurpuquio ends, the chapter is done in the saved game, the credits roll instead
## of the "mission done" panel, and the game goes back to the title. "Continue" then opens
## the hub, where Susurpuquio is no longer offered.

const SCENE: String = "res://scenes/game.tscn"
const TEST_PATH: String = "user://test_chapter_end_partida.json"
const BEFORE_THE_NIGHT: Dictionary = {
	"prologo": "done",
	"carmenca": "done",
	"provisiones": "done",
	"presos": "done",
	"combate_visible": "done",
	"susurpuquio": "active",
}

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


func test_the_night_ends_the_chapter_and_the_credits_lead_to_the_title() -> void:
	_save.write({"chapter": {"missions": BEFORE_THE_NIGHT}, "level": "susurpuquio"})
	var runner := scene_runner(SCENE)
	var shell := runner.scene() as GameShell
	var title := runner.find_child("TitleMenu") as TitleMenu
	assert_bool(shell.continue_game()).is_true()
	var host := runner.find_child("LevelHost") as LevelHost
	await _wait_loaded(host)
	assert_str(String(host.current_id())).is_equal("susurpuquio")
	var level: Node = host.current_level()
	var slice := level.get_node(^"SliceDirector") as SliceDirector
	var credits := level.get_node(^"CreditsRoll") as CreditsRoll
	var hud := level.get_node(^"Hud") as Hud
	slice.slice_finished.emit()
	# Done and saved as the night ends.
	assert_bool(shell.progress.is_done(&"susurpuquio")).is_true()
	var data: Dictionary = _save.read()
	var missions := (data["chapter"] as Dictionary)["missions"] as Dictionary
	assert_str(str(missions["susurpuquio"])).is_equal("done")
	# The credits, not the panel.
	assert_bool(credits.is_rolling()).is_true()
	assert_bool(hud.message_panel.visible).is_false()
	assert_array(Array(credits.shown_lines())).contains(
		[tr(&"CREDITS_CONCH"), tr(&"CREDITS_BODIES")]
	)
	credits.end()
	await get_tree().process_frame
	assert_object(host.current_level()).is_null()
	assert_bool(title.is_showing()).is_true()
	assert_bool(title.can_continue()).is_true()
	# "Continue": the hub, with the night no longer on offer.
	assert_bool(shell.continue_game()).is_true()
	await _wait_loaded(host)
	assert_str(String(host.current_id())).is_equal("centro")
	assert_bool(shell.progress.available().has(&"susurpuquio")).is_false()

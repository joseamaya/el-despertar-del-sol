extends GdUnitTestSuite
## The war stone in the hub's square (F11 task 4): near it Cusi can leave an offering, once;
## the rite plays its vision of spearmen and unlocks the codex entry.

const SCENE: String = "res://scenes/levels/centro.tscn"

var _runner: GdUnitSceneRunner
var _offering: HubOffering
var _rite: HuacaRite
var _level: SectorLevel
var _player: PlayerController


func before_test() -> void:
	_runner = scene_runner(SCENE)
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	_offering = _runner.find_child("HubOffering") as HubOffering
	_rite = _runner.find_child("HuacaRite") as HuacaRite
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_player = _runner.find_child("Player") as PlayerController
	await _runner.simulate_frames(5)


func after_test() -> void:
	Engine.time_scale = 1.0


func test_near_the_stone_the_prompt_offers_it() -> void:
	_player.global_position = _level.marker_position(_offering.marker) + Vector3(0.5, 0.2, 0.0)
	await _runner.simulate_frames(5)
	var prompt := _runner.find_child("InteractionPrompt") as InteractionPrompt
	assert_str(prompt.shown_text()).is_equal(tr(&"PROMPT_WAR_STONE"))


func test_the_offering_plays_once_and_unlocks_the_entry() -> void:
	var codex := _runner.find_child("Codex") as Codex
	_player.global_position = _level.marker_position(_offering.marker) + Vector3(0.0, 0.2, 0.0)
	await _runner.simulate_frames(3)
	assert_bool(_offering.offer()).is_true()
	assert_bool(_rite.is_playing()).is_true()
	assert_bool(_offering.can_offer()).is_false()
	Engine.time_scale = 8.0
	await _rite.rite_finished
	Engine.time_scale = 1.0
	assert_bool(codex.is_unlocked(&"piedra_guerra")).is_true()
	assert_bool(_rite.offered(_offering.marker)).is_true()
	assert_bool(_offering.offer()).is_false()


func test_an_offering_from_a_saved_game_is_not_made_again() -> void:
	_rite.restore_offerings([_offering.marker])
	assert_bool(_offering.can_offer()).is_false()

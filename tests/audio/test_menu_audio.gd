extends GdUnitTestSuite
## The title menu and the intro have music (F15), which leaves when a level takes over.

const SCENE: String = "res://scenes/game.tscn"


func test_the_music_plays_with_the_title_and_leaves_with_it() -> void:
	var shell := auto_free((load(SCENE) as PackedScene).instantiate()) as GameShell
	add_child(shell)
	await _frames(3)
	var audio := shell.get_node(^"MenuAudio") as MenuAudio
	assert_bool(audio.is_music_on()).is_true()
	shell.title.hide_menu()
	await _frames(3)
	assert_bool(audio.is_music_on()).is_false()


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().process_frame

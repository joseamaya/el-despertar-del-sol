extends GdUnitTestSuite
## F12 task 8: the dialogue box, the choice box, the menus and the title wear a band of
## tocapus from the same UiStyle; the speaker goes on a plate, hidden when nobody speaks;
## the bars of the HUD get a stone frame and the player's, one tocapu beside them.


func test_the_band_takes_its_height_and_its_drawings_from_the_style() -> void:
	var band: TocapuBand = auto_free(TocapuParts.band())
	add_child(band)
	assert_object(band.style).is_same(TocapuParts.STYLE)
	assert_float(band.custom_minimum_size.y).is_equal(TocapuParts.STYLE.band_height)
	band.size = Vector2(240.0, 20.0 + TocapuParts.STYLE.band_edge * 2.0)
	assert_int(band.drawings()).is_equal(12)


func test_the_dialogue_box_wears_a_band_and_plates_the_speaker() -> void:
	var box: DialogueBox = auto_free(DialogueBox.new())
	add_child(box)
	box.show_line(&"NAME_VICAQUIRAO", &"DLG_OPENING_1")
	assert_int(_bands(box)).is_equal(1)
	var plate := box.find_child("Plate", true, false) as Control
	assert_bool(plate.visible).is_true()
	assert_str(box.shown_text()).is_equal(tr(&"DLG_OPENING_1"))
	# A line nobody says (the vision of Susurpuquio) shows no empty plate.
	box.show_line(&"", &"DLG_OPENING_1")
	assert_bool(plate.visible).is_false()


func test_the_title_wears_two_bands_and_the_pause_panel_one() -> void:
	var title: TitleMenu = auto_free(TitleMenu.new())
	add_child(title)
	assert_int(_bands(title)).is_equal(2)
	var layer: CanvasLayer = auto_free(CanvasLayer.new())
	add_child(layer)
	PauseMenuBuilder.build(layer)
	assert_int(_bands(layer)).is_equal(1)
	assert_object(layer.find_child("Resume", true, false)).is_not_null()
	assert_object(layer.find_child("Main", true, false)).is_not_null()


func test_the_bars_of_the_hud_are_framed_and_the_players_have_a_tocapu() -> void:
	var runner := scene_runner("res://scenes/tests/combat_arena.tscn")
	var hud := runner.find_child("Hud") as Hud
	await get_tree().process_frame
	for bar: Control in [
		hud.health_bar, hud.stamina_bar, hud.target_posture_bar, hud.target_health_bar
	]:
		assert_object(bar.get_node_or_null(^"Frame")).is_not_null()
	var cap := hud.health_bar.get_node(^"Cap") as TocapuBand
	assert_int(cap.drawings()).is_equal(1)
	# The tocapu ends where the stamina bar does, and stays on screen.
	assert_float(cap.get_global_rect().end.y).is_equal_approx(
		hud.stamina_bar.get_global_rect().end.y, 1.0
	)
	assert_float(cap.get_global_rect().position.x).is_greater_equal(0.0)
	assert_float(cap.get_global_rect().end.x).is_less(hud.health_bar.global_position.x)


func _bands(node: Node) -> int:
	return node.find_children("*", "TocapuBand", true, false).size()

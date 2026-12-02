extends GdUnitTestSuite
## SliceCaption's three looks (F11): the band of Carmenca's opening, the film bars of the
## prologue (decision P0, docs/fases/F11-hilo-narrativo.md) and the black screen of the
## start of the prologue and the end of the chapter.

const PROLOGUE: String = "res://scenes/levels/prologo.tscn"
const PROLOGUE_SEQUENCE: String = "res://resources/slice/prologo_slice.tres"
const NIGHT_SEQUENCE: String = "res://resources/slice/susurpuquio.tres"


func _caption() -> SliceCaption:
	var runner: GdUnitSceneRunner = scene_runner(PROLOGUE)
	await runner.simulate_frames(2)
	return runner.find_child("SliceCaption") as SliceCaption


func test_the_prologue_opens_on_black_then_like_a_film() -> void:
	var steps: Array[SliceStep] = (load(PROLOGUE_SEQUENCE) as SliceSequence).steps
	assert_int(steps[0].caption_style).is_equal(SliceStep.CaptionStyle.BLACK)
	assert_int(steps[1].caption_style).is_equal(SliceStep.CaptionStyle.CINEMA)
	assert_int(steps[2].caption_style).is_equal(SliceStep.CaptionStyle.CINEMA)
	# The texts do not change (P0): the same three lines.
	assert_str(String(steps[0].caption)).is_equal("CTX_PROLOGUE_1")


func test_the_chapter_ends_on_black() -> void:
	var steps: Array[SliceStep] = (load(NIGHT_SEQUENCE) as SliceSequence).steps
	var last: SliceStep = steps[steps.size() - 1]
	assert_str(String(last.caption)).is_equal("CHAPTER_1_END")
	assert_int(last.caption_style).is_equal(SliceStep.CaptionStyle.BLACK)
	assert_str(String(steps[steps.size() - 2].caption)).is_equal("CTX_CHAPTER_DAWN")


func test_black_and_film_put_the_line_in_the_middle() -> void:
	var caption: SliceCaption = await _caption()
	caption.show_caption(&"CTX_PROLOGUE_1", SliceStep.CaptionStyle.BLACK, true)
	assert_bool(caption.is_showing()).is_true()
	assert_bool(caption.is_black()).is_true()
	assert_str(caption.shown_text()).is_equal(tr(&"CTX_PROLOGUE_1"))
	# It covers the screen (it once measured 0 × 0 and the level showed through).
	var black := caption.find_child("Black", true, false) as ColorRect
	var screen: Vector2 = black.get_viewport_rect().size
	assert_vector(black.get_global_rect().size).is_equal(screen)
	assert_float(screen.x).is_greater(0.0)
	caption.show_caption(&"CTX_PROLOGUE_2", SliceStep.CaptionStyle.CINEMA, true)
	assert_bool(caption.is_black()).is_false()
	assert_str(caption.shown_text()).is_equal(tr(&"CTX_PROLOGUE_2"))
	assert_bool((caption.find_child("BarTop", true, false) as ColorRect).visible).is_true()
	caption.hide_caption()
	assert_bool(caption.is_showing()).is_false()
	# The line goes at once, not with the bars: the act banner comes in the middle next.
	for label: Node in caption.find_children("*", "Label", true, false):
		if (label as Label).text == tr(&"CTX_PROLOGUE_2"):
			assert_float((label as Label).modulate.a).is_equal(0.0)


func test_only_the_opening_shots_say_they_can_be_skipped() -> void:
	var caption: SliceCaption = await _caption()
	var hint := func() -> String:
		for label: Node in caption.find_children("*", "Label", true, false):
			if (label as Label).text == tr(&"INTRO_SKIP") and (label as Label).is_visible_in_tree():
				return (label as Label).text
		return ""
	caption.show_caption(&"CHAPTER_1_END", SliceStep.CaptionStyle.BLACK, false)
	assert_str(hint.call() as String).is_empty()
	caption.show_caption(&"CTX_PROLOGUE_1", SliceStep.CaptionStyle.BAND, true)
	assert_str(hint.call() as String).is_equal(tr(&"INTRO_SKIP"))

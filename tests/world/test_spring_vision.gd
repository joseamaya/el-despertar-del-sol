extends GdUnitTestSuite
## SpringVision (F11 task 3b, docs/fases/F11-diseno-susurpuquio.md §3): the night at the
## spring of Susurpuquio played to its end. Cusi prays, the crystal falls and the figure of
## light speaks its three lines without saying who it is; it fades, Cusi takes the crystal
## and looks at the Chanca fires.

const SCENE: String = "res://scenes/levels/susurpuquio.tscn"
const SEQUENCE: String = "res://resources/slice/susurpuquio.tres"
const CATALOG: String = "res://resources/levels/level_catalog.tres"
## Frame length for the timed steps.
const FRAME_MS: int = 50


## A copy of the vision's tuning with short fades, so a test does not wait seconds.
func _quick(vision: SpringVision) -> void:
	var quick := vision.tuning.duplicate() as VisionTuning
	quick.fall_time = 0.2
	quick.figure_delay = 0.1
	quick.fade_in = 0.2
	quick.fade_out = 0.2
	vision.tuning = quick


func _until_kind(
	runner: GdUnitSceneRunner, slice: SliceDirector, kind: SliceStep.Kind, frames: int = 200
) -> bool:
	for i: int in frames:
		var step: SliceStep = slice.flow.current()
		if step != null and step.kind == kind:
			return true
		await runner.simulate_frames(1, FRAME_MS)
	return false


func test_the_sequence_follows_the_design() -> void:
	var sequence := load(SEQUENCE) as SliceSequence
	var kinds: Array[SliceStep.Kind] = []
	for step: SliceStep in sequence.steps:
		kinds.append(step.kind)
	(
		assert_array(kinds)
		. is_equal(
			[
				SliceStep.Kind.WAIT,
				SliceStep.Kind.INTERACT,
				SliceStep.Kind.VISION,
				SliceStep.Kind.DIALOGUE,
				SliceStep.Kind.VISION,
				SliceStep.Kind.INTERACT,
				SliceStep.Kind.REACH,
				SliceStep.Kind.WAIT,
				SliceStep.Kind.WAIT,
				SliceStep.Kind.WAIT,
			]
		)
	)
	# The figure's three lines, and no name for it (GDD §3.3: who it is is never said).
	var words: DialogueScript = sequence.steps[3].dialogue
	assert_int(words.lines.size()).is_equal(3)
	for line: DialogueLine in words.lines:
		assert_str(String(line.speaker)).is_empty()
	# Cusi stays still and watches while the vision lasts.
	for i: int in [2, 3, 4]:
		assert_str(String(sequence.steps[i].look_at)).is_equal("Fuente")
	assert_str(String(sequence.steps[5].flag)).is_equal("crystal_taken")


func test_the_chapter_can_reach_it() -> void:
	var catalog := load(CATALOG) as LevelCatalog
	assert_bool(catalog.has_level(&"susurpuquio")).is_true()


func test_appear_and_vanish() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var vision := runner.find_child("SpringVision") as SpringVision
	var pool := runner.find_child("SpringPool") as SpringPool
	_quick(vision)
	assert_bool(vision.figure.visible).is_false()
	assert_bool(vision.crystal.visible).is_false()
	vision.appear()
	await runner.simulate_frames(40, FRAME_MS)
	assert_bool(vision.is_shown()).is_true()
	assert_bool(vision.figure.visible).is_true()
	assert_bool(pool.light.visible).is_true()
	assert_float(pool.inner_light).is_equal_approx(vision.tuning.inner_peak, 0.01)
	# The crystal lies under the water.
	assert_float(vision.crystal.position.y).is_less(pool.water_position().y)
	# No shadows from the figure: it is light.
	for node: Node in vision.figure.find_children("*", "MeshInstance3D", true, false):
		assert_int((node as MeshInstance3D).cast_shadow).is_equal(
			GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		)
	vision.vanish()
	await runner.simulate_frames(40, FRAME_MS)
	assert_bool(vision.figure.visible).is_false()
	assert_bool(pool.light.visible).is_false()
	assert_bool(vision.crystal.visible).is_true()
	assert_float(pool.inner_light).is_equal_approx(vision.tuning.inner_rest, 0.01)


func test_the_night_plays_to_its_end() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var slice := runner.find_child("SliceDirector") as SliceDirector
	var level := runner.find_child("SectorLevel") as SectorLevel
	var vision := runner.find_child("SpringVision") as SpringVision
	var interaction := runner.find_child("InteractionPoint") as InteractionPoint
	var dialogue := runner.find_child("DialoguePlayer") as DialoguePlayer
	_quick(vision)
	var finished: Array[bool] = [false]
	slice.slice_finished.connect(func() -> void: finished[0] = true)
	# Past the title, at the spring: pray.
	assert_bool(await _until_kind(runner, slice, SliceStep.Kind.INTERACT)).is_true()
	level.place_player_at(&"Rezo", Vector3(0.0, 0.0, -1.0))
	await runner.simulate_frames(2)
	assert_bool(interaction.try_interact()).is_true()
	# The vision, then the words.
	assert_bool(await _until_kind(runner, slice, SliceStep.Kind.DIALOGUE)).is_true()
	assert_bool(vision.is_shown()).is_true()
	for i: int in 3:
		dialogue.advance()
	# The figure fades; the crystal waits in the water.
	assert_bool(await _until_kind(runner, slice, SliceStep.Kind.INTERACT)).is_true()
	assert_bool(vision.is_shown()).is_false()
	assert_bool(vision.crystal.visible).is_true()
	await runner.simulate_frames(2)
	assert_bool(interaction.try_interact()).is_true()
	await runner.simulate_frames(2)
	assert_bool(slice.has_flag(&"crystal_taken")).is_true()
	assert_bool(vision.crystal.visible).is_false()
	# To the edge, to look at the fires.
	level.place_player_at(&"Mirador", Vector3(0.0, 0.0, -1.0))
	# The fires, dawn and the end of the chapter: 6 + 6 + 5 s.
	await runner.simulate_frames(400, FRAME_MS)
	assert_bool(finished[0]).is_true()

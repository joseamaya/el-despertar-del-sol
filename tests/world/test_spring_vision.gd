extends GdUnitTestSuite
## SpringVision (F11 task 3b, docs/fases/F11-diseno-susurpuquio.md §3): the night at the
## spring of Susurpuquio played to its end. Cusi prays, the crystal falls and the figure of
## light speaks its three lines without saying who it is; it fades, Cusi takes the crystal
## and looks at the Chanca fires.

const SCENE: String = "res://scenes/levels/susurpuquio.tscn"
const SEQUENCE: String = "res://resources/slice/susurpuquio.tres"
const CATALOG: String = "res://resources/levels/level_catalog.tres"
const FIGURE: String = "res://assets/characters/people/figura.glb"
## Frame length for the timed steps.
const FRAME_MS: int = 50


## A copy of the vision's tuning with short fades, so a test does not wait seconds.
func _quick(vision: SpringVision) -> void:
	var quick := vision.tuning.duplicate() as VisionTuning
	quick.fall_time = 0.2
	quick.figure_delay = 0.1
	quick.fade_in = 0.2
	quick.fade_out = 0.2
	quick.eyes_time = 0.05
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


## Nothing on the figure says who it is (GDD §3.3): a tunic, a mantle and hair. No
## headdress, ear spools, sash, staff nor anything of metal.
func test_the_figure_wears_no_emblem() -> void:
	var person := auto_free((load(FIGURE) as PackedScene).instantiate()) as Node
	var clothes := person.find_child("Garments", true, false) as MeshInstance3D
	assert_array(Array(CharacterGarments.dyes_of(clothes))).contains_exactly_in_any_order(
		["unku", "unku_band", "lliclla", "lliclla_band"]
	)
	var hair := person.find_child("Hair", true, false) as MeshInstance3D
	assert_array(Array(CharacterGarments.dyes_of(hair))).contains_exactly_in_any_order(
		["hair", "brow"]
	)


func test_it_is_filmed_and_everything_goes_back() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var vision := runner.find_child("SpringVision") as SpringVision
	var level := runner.find_child("SectorLevel") as SectorLevel
	var rig := runner.find_child("CameraRig") as CameraController
	var mace := level.player.find_child("Champi", true, false) as Node3D
	var moon := level.get_node(^"Sun") as DirectionalLight3D
	var moonlight: float = moon.light_energy
	var sky: float = level.environment.ambient_light_energy
	_quick(vision)
	rig.camera.make_current()
	vision.appear()
	assert_object(vision.camera.shot()).is_same(vision.tuning.fall_shot)
	# He lays his weapons down to pray.
	assert_bool(mace.visible).is_false()
	await runner.simulate_frames(40, FRAME_MS)
	assert_object(vision.camera.shot()).is_same(vision.tuning.gather_shot)
	assert_float(vision.figure.amount()).is_equal_approx(1.0, 0.001)
	assert_float(moon.light_energy).is_less(moonlight)
	assert_float(level.environment.ambient_light_energy).is_less(sky)
	# A shot for each line.
	assert_int(vision.tuning.line_shots.size()).is_equal(3)
	vision.film_line(1)
	assert_object(vision.camera.shot()).is_same(vision.tuning.line_shots[1])
	vision.vanish()
	await runner.simulate_frames(40, FRAME_MS)
	assert_bool(rig.camera.current).is_true()
	assert_bool(mace.visible).is_true()
	assert_float(moon.light_energy).is_equal_approx(moonlight, 0.001)
	assert_float(level.environment.ambient_light_energy).is_equal_approx(sky, 0.001)
	# Its words over, a line of somebody else's cuts nowhere.
	vision.film_line(0)
	assert_bool(rig.camera.current).is_true()


func test_a_tool_can_film_it_with_its_own_camera() -> void:
	var runner: GdUnitSceneRunner = scene_runner(SCENE)
	await runner.simulate_frames(2)
	var vision := runner.find_child("SpringVision") as SpringVision
	_quick(vision)
	vision.films = false
	vision.appear()
	await runner.simulate_frames(40, FRAME_MS)
	assert_bool(vision.camera.current).is_false()
	assert_bool(vision.figure.visible).is_true()


func test_a_shot_travels_and_stays() -> void:
	var shot := VisionShot.new()
	shot.place = Vector3(1.0, 2.0, 3.0)
	shot.travel = Vector3(0.0, 1.0, -1.0)
	shot.seconds = 4.0
	assert_vector(shot.place_at(0.0)).is_equal(Vector3(1.0, 2.0, 3.0))
	assert_vector(shot.place_at(2.0)).is_equal_approx(Vector3(1.0, 2.5, 2.5), Vector3.ONE * 0.001)
	assert_vector(shot.place_at(9.0)).is_equal(Vector3(1.0, 3.0, 2.0))


func test_the_crystal_is_a_plate_that_lands_flat() -> void:
	var size := Vector3(0.28, 0.03, 0.2)
	var box: AABB = VisionCrystal.plate(size).get_aabb()
	assert_vector(box.size).is_equal_approx(size, Vector3.ONE * 0.02)
	assert_float(VisionCrystal.turn_at(1.0).y.dot(Vector3.UP)).is_greater(0.97)
	assert_float(VisionCrystal.turn_at(0.3).y.dot(Vector3.UP)).is_less(0.9)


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

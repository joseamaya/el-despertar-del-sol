extends GdUnitTestSuite
## Integration: the huaca in Carmenca (F4 task 4). The offering prompt shows only near
## the huaca; the offering raises stamina for good; the vision thickens the fog, turns
## the stones of the slope into warriors and puts everything back; then the codex entry unlocks, Cusi speaks
## and the slice goes on.

const SCENE: String = "res://scenes/levels/carmenca.tscn"
## The rite lasts ~11 s of game time: run it faster.
const TIME_SCALE: float = 4.0

var _runner: GdUnitSceneRunner
var _level: SectorLevel
var _slice: SliceDirector
var _point: InteractionPoint
var _prompt: InteractionPrompt
var _rite: HuacaRite
var _player: PlayerController


func before_test() -> void:
	_runner = scene_runner(SCENE)
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_slice = _runner.find_child("SliceDirector") as SliceDirector
	_point = _runner.find_child("InteractionPoint") as InteractionPoint
	_prompt = _runner.find_child("InteractionPrompt") as InteractionPrompt
	_rite = _runner.find_child("HuacaRite") as HuacaRite
	_player = _runner.find_child("Player") as PlayerController
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await _frames(5)
	await _to_offering()


func after_test() -> void:
	Engine.time_scale = 1.0


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


## Plays the slice up to the offering: opening talk, first skirmish.
func _to_offering() -> void:
	var talk := _runner.find_child("DialoguePlayer") as DialoguePlayer
	# Past the opening, without Vicaquirao's training (F4 task 12a).
	(_runner.find_child("SliceDirector") as SliceDirector).flow.set_flag(&"skip_training")
	(_runner.find_child("SliceDirector") as SliceDirector).skip_intro()
	while talk.is_playing():
		talk.advance()
	await _frames(2)
	var arena := _runner.find_child("ArenaController") as ArenaController
	for enemy: EnemyController in arena.alive_enemies():
		enemy.health.apply_damage(enemy.health.get_maximum())
	await _frames(3)


func _stand(offset: Vector2) -> void:
	var at: Vector3 = _level.to_global_point(_level.layout.huaca + offset)
	_player.respawn(at + Vector3.UP * 0.1, 0.0)
	await _frames(3)


func test_prompt_shows_only_near_the_huaca() -> void:
	assert_int(_slice.flow.current().kind).is_equal(SliceStep.Kind.INTERACT)
	await _stand(Vector2(0.0, 15.0))
	assert_bool(_prompt.is_showing()).is_false()
	assert_bool(_point.try_interact()).is_false()
	await _stand(Vector2(0.0, 3.2))
	assert_bool(_prompt.is_showing()).is_true()
	assert_str(_prompt.shown_text()).is_equal(tr(&"PROMPT_OFFERING"))


func test_offering_and_vision_then_cusi_speaks() -> void:
	var stamina := _player.get_node(^"Stamina") as StaminaComponent
	var env: Environment = _level.environment
	var rest_density: float = env.fog_density
	var rest_scatter: float = env.fog_sun_scatter
	var offered: Array[StringName] = []
	_rite.offering_made.connect(func(m: StringName) -> void: offered.append(m))
	await _stand(Vector2(0.0, 3.2))
	assert_bool(_point.try_interact()).is_true()
	await _frames(2)
	assert_bool(_prompt.is_showing()).is_false()
	assert_array(offered).is_equal([&"Huaca"])
	assert_float(stamina.get_maximum()).is_equal(110.0)
	assert_bool(_rite.is_playing()).is_true()
	var codex := _runner.find_child("Codex") as Codex
	assert_bool(codex.is_unlocked(_rite.tuning.codex_entry)).is_false()
	Engine.time_scale = TIME_SCALE
	# Peak of the vision: thick fog, short view, figures standing.
	var t: HuacaRiteTuning = _rite.tuning
	var v: StoneVisionTuning = t.stones
	var sun := _level.get_node(^"Sun") as DirectionalLight3D
	var sun_energy: float = sun.light_energy
	var stones: Array[MeshInstance3D] = StandingStones.of(_level.sector)
	assert_int(stones.size()).is_equal(_level.layout.standing_stones.size())
	await get_tree().create_timer(t.offering_time + v.sleep_at - 0.7).timeout
	assert_float(env.fog_density).is_greater(rest_density * 5.0)
	# The far hills, the clouds and the smoke are as deep in it as the ground (F15).
	var far: Array[ShaderMaterial] = MistVeil.new(env, _level.sector).materials()
	assert_int(far.size()).is_greater(3)
	for mat: ShaderMaterial in far:
		var veiled: float = mat.get_shader_parameter(&"mist")
		assert_float(veiled).is_equal_approx(env.fog_density - rest_density, 0.0005)
		assert_float(mat.get_shader_parameter(&"mist_sky") as float).is_greater(0.98)
	for stone: MeshInstance3D in stones:
		assert_float(StandingStones.shown(stone)).is_equal_approx(1.0, 0.001)
	assert_float(sun.light_energy).is_less(sun_energy * 0.5)
	assert_bool(sun.shadow_enabled).is_false()
	var rig := _runner.find_child("CameraRig") as CameraController
	assert_bool(rig.camera.current).is_false()
	assert_bool(_player.get_node(^"Combat").is_physics_processing()).is_false()
	# After: everything as before, and Cusi speaks.
	while _rite.is_playing():
		await _frames(5)
	await _frames(5)
	Engine.time_scale = 1.0
	assert_float(env.fog_density).is_equal_approx(rest_density, 0.0001)
	assert_float(env.fog_sun_scatter).is_equal_approx(rest_scatter, 0.0001)
	for mat: ShaderMaterial in far:
		assert_float(mat.get_shader_parameter(&"mist") as float).is_equal_approx(0.0, 0.00001)
		assert_float(mat.get_shader_parameter(&"mist_sky") as float).is_equal(0.0)
	for stone: MeshInstance3D in stones:
		assert_float(StandingStones.shown(stone)).is_equal(0.0)
	assert_float(sun.light_energy).is_equal_approx(sun_energy, 0.0001)
	assert_bool(sun.shadow_enabled).is_true()
	assert_object(_rite.get_node_or_null(^"StoneVision")).is_null()
	assert_int(_slice.flow.current().kind).is_equal(SliceStep.Kind.DIALOGUE)
	var box := _runner.find_child("DialogueBox") as DialogueBox
	assert_str(box.shown_text()).is_equal(tr(&"DLG_HUACA_1"))
	assert_bool(codex.is_unlocked(t.codex_entry)).is_true()
	assert_bool((_runner.find_child("CodexNotice") as CodexNotice).is_showing()).is_true()

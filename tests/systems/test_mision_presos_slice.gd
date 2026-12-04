extends GdUnitTestSuite
## Integration: mission B, «Los presos de Conchacalla» (F10 task 6b, `F10-diseno-misiones.md`
## §4). A lancer watches the ravine; from the lookout Cusi sees the camp; two lancers and a
## club hold it, and one more comes when they fall; the three prisoners are untied and led
## down the ravine; a lancer and a club come out of hiding on the way (most Chancas carry
## the long spear since F11); the eldest speaks at the mouth.
## If a prisoner falls, the fight goes back to the checkpoint where they were freed. The
## player is teleported and warriors are killed outright: this checks the flow.

const SCENE: String = "res://scenes/levels/mision_presos.tscn"
const LANCER: String = "res://scenes/enemies/chanca_lancer.tscn"
const PRISONERS: Array[StringName] = [&"Preso_1", &"Preso_2", &"Preso_3"]

var _runner: GdUnitSceneRunner
var _level: SectorLevel
var _arena: ArenaController
var _slice: SliceDirector
var _player: PlayerController
var _party: EscortParty


func before_test() -> void:
	_runner = scene_runner(SCENE)
	_level = _runner.find_child("SectorLevel") as SectorLevel
	_arena = _runner.find_child("ArenaController") as ArenaController
	_slice = _runner.find_child("SliceDirector") as SliceDirector
	_player = _runner.find_child("Player") as PlayerController
	_party = _runner.find_child("EscortParty") as EscortParty
	(_runner.find_child("CameraRig") as CameraController).capture_mouse = false
	await _frames(5)


func after_test() -> void:
	Engine.time_scale = 1.0


func _frames(count: int) -> void:
	for i: int in count:
		await get_tree().physics_frame


func _kill_zone() -> void:
	for enemy: EnemyController in _arena.alive_enemies():
		enemy.health.apply_damage(enemy.health.get_maximum())
	await _frames(3)


func _go_to(at: Vector3) -> void:
	_player.respawn(at + Vector3.UP * 0.1, 0.0)
	await _frames(3)


## Moves Cusi to the step's marker and lets the party catch up (sped up).
func _lead() -> void:
	var step: SliceStep = _slice.flow.current()
	await _go_to(_level.marker_position(step.marker))
	Engine.time_scale = 4.0
	for i: int in 900:
		await _frames(1)
		if _slice.flow.current() != step:
			break
	Engine.time_scale = 1.0


func _finish_step() -> void:
	var step: SliceStep = _slice.flow.current()
	match step.kind:
		SliceStep.Kind.REACH:
			await _go_to(_level.marker_position(step.marker))
		SliceStep.Kind.ENCOUNTER:
			await _kill_zone()
			if _arena.is_wave_pending():
				await get_tree().create_timer(_arena.wave_delay + 0.3, false).timeout
				await _kill_zone()
		SliceStep.Kind.DIALOGUE:
			var talk := _runner.find_child("DialoguePlayer") as DialoguePlayer
			while talk.is_playing():
				talk.advance()
			await _frames(2)
		SliceStep.Kind.INTERACT:
			await _go_to(_level.marker_position(step.marker) + Vector3(0, 0, 1.0))
			(_runner.find_child("InteractionPoint") as InteractionPoint).try_interact()
			await _frames(2)
		SliceStep.Kind.ESCORT:
			await _lead()
		_:
			assert_bool(false).override_failure_message("unexpected step %s" % step.kind).is_true()


func _play_until(kind: SliceStep.Kind, zone: int = 0) -> void:
	for i: int in 30:
		var step: SliceStep = _slice.flow.current()
		if step.kind == kind and (zone == 0 or step.zone == zone):
			return
		await _finish_step()


func _lancers() -> int:
	var count: int = 0
	for enemy: EnemyController in _arena.alive_enemies():
		count += 1 if enemy.scene_file_path == LANCER else 0
	return count


func test_every_marker_and_zone_of_the_sequence_exists() -> void:
	for step: SliceStep in _slice.sequence.steps:
		for marker: StringName in [step.marker, step.checkpoint, step.look_at]:
			if marker != &"":
				(
					assert_object(_level.marker_node(marker))
					. override_failure_message(marker)
					. is_not_null()
				)
		if step.kind == SliceStep.Kind.ENCOUNTER:
			assert_int(step.zone).is_between(1, _level.layout.encounters.size())


func test_a_lancer_walks_the_ravine() -> void:
	await _play_until(SliceStep.Kind.ENCOUNTER, 1)
	var alive: Array[EnemyController] = _arena.alive_enemies()
	assert_int(alive.size()).is_equal(1)
	assert_int(_lancers()).is_equal(1)
	assert_int(alive[0].patrol_points.size()).is_equal(2)


func test_from_the_lookout_cusi_sees_the_camp() -> void:
	await _play_until(SliceStep.Kind.DIALOGUE)
	var box := _runner.find_child("DialogueBox") as DialogueBox
	assert_str(box.shown_text()).is_equal(tr(&"DLG_PRES_LOOKOUT_1"))
	assert_str(String(_slice.flow.current().look_at)).is_equal("Campamento")
	assert_object(_arena.player_spawn).is_same(_level.marker_node(&"Checkpoint1"))


func test_the_camp_is_two_lancers_and_a_club_and_one_more_comes() -> void:
	await _play_until(SliceStep.Kind.ENCOUNTER, 2)
	assert_int(_arena.alive_enemies().size()).is_equal(3)
	assert_int(_lancers()).is_equal(2)
	assert_int(_arena.wave_size(2)).is_equal(1)
	await _kill_zone()
	assert_bool(_arena.is_wave_pending()).is_true()
	assert_int(_slice.flow.current().zone).is_equal(2)
	await get_tree().create_timer(_arena.wave_delay + 0.3, false).timeout
	assert_int(_arena.alive_enemies().size()).is_equal(1)
	await _kill_zone()
	assert_bool(_arena.is_zone_won(2)).is_true()
	assert_str(String(_slice.flow.current().marker)).is_equal("Preso_1")


func test_the_prisoners_sit_tied_until_untied_and_then_one_speaks() -> void:
	for p: Prisoner in _party.members():
		assert_bool(p.tied).is_true()
	await _play_until(SliceStep.Kind.INTERACT)
	assert_object(_arena.player_spawn).is_same(_level.marker_node(&"Checkpoint2"))
	for marker: StringName in PRISONERS:
		assert_str(String(_slice.flow.current().marker)).is_equal(String(marker))
		await _finish_step()
		assert_bool(_party.member_at(marker).tied).is_false()
	var box := _runner.find_child("DialogueBox") as DialogueBox
	assert_str(box.shown_text()).is_equal(tr(&"DLG_PRES_FREED_1"))


func test_the_ambush_comes_out_for_cusi_on_the_way_down() -> void:
	await _play_until(SliceStep.Kind.ESCORT)
	assert_str(String(_slice.flow.current().marker)).is_equal("Emboscada")
	await _finish_step()
	assert_int(_slice.flow.current().zone).is_equal(3)
	assert_int(_arena.alive_enemies().size()).is_equal(2)
	assert_int(_lancers()).is_equal(1)
	for enemy: EnemyController in _arena.alive_enemies():
		assert_bool(enemy.perception.has_target()).is_true()
	# Downstream of the party, where it is heading.
	var ahead: Vector2 = _level.layout.points[&"Emboscada"]
	assert_float(_level.layout.encounters[2].y).is_greater(ahead.y)


func test_a_fallen_prisoner_sends_them_back_to_the_camp_checkpoint() -> void:
	await _play_until(SliceStep.Kind.ENCOUNTER, 3)
	var p: Prisoner = _party.member_at(&"Preso_2")
	p.health.apply_damage(p.health.get_maximum())
	await _frames(10)
	assert_int(_arena.state).is_equal(ArenaController.EncounterState.DEFEATED)
	_arena.reset_encounter()
	await _frames(3)
	var checkpoint: Vector3 = _level.marker_position(&"Checkpoint2")
	assert_float(_player.global_position.distance_to(checkpoint)).is_less(1.0)
	for member: Prisoner in _party.members():
		assert_bool(member.health.is_dead()).is_false()
		assert_float(member.global_position.distance_to(checkpoint)).is_less(8.0)
	assert_int(_arena.alive_enemies().size()).is_equal(2)
	assert_int(_slice.flow.current().zone).is_equal(3)
	# A retry: they wait where they hid instead of running to the camp.
	for enemy: EnemyController in _arena.alive_enemies():
		assert_bool(enemy.perception.has_target()).is_false()


func test_the_whole_mission_ends_at_the_mouth_with_everyone() -> void:
	var finished: Array[bool] = [false]
	_slice.slice_finished.connect(func() -> void: finished[0] = true)
	for i: int in 20:
		if _slice.is_finished():
			break
		await _finish_step()
	assert_bool(finished[0]).is_true()
	for zone: int in [1, 2, 3]:
		assert_bool(_arena.is_zone_won(zone)).is_true()
	var mouth: Vector3 = _level.marker_position(&"Boca")
	for member: Prisoner in _party.members():
		assert_bool(member.tied).is_false()
		assert_float(member.global_position.distance_to(mouth)).is_less(8.0)

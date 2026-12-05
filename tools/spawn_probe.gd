extends SceneTree
## Measures the hitch as a fight starts (F11 task 8): loads a level, starts encounter zone 1
## the way the slice does, then brings the support allies, timing each call and the frames
## after it, with the render time on CPU and GPU. Not part of the game.
##
##   godot --path . -s res://tools/spawn_probe.gd -- \
##       --scene=res://scenes/levels/mision_combate.tscn --support=1
## --zone=N starts that zone instead of the first.

const SETTLE_FRAMES: int = 120
const AFTER_FRAMES: int = 6

var _scene_path: String = "res://scenes/levels/mision_combate.tscn"
var _zone: int = 1
## --mode=spawn_only: only creates the zone's warriors (no signals); frozen: creates them with
## processing disabled for 10 frames, then lets them run.
var _mode: String = "zone"
var _level: Node


func _initialize() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--scene="):
			_scene_path = arg.trim_prefix("--scene=")
		elif arg.begins_with("--mode="):
			_mode = arg.trim_prefix("--mode=")
		elif arg.begins_with("--zone="):
			_zone = arg.trim_prefix("--zone=").to_int()
	_level = (load(_scene_path) as PackedScene).instantiate()
	ChapterPreset.apply(_level, OS.get_cmdline_user_args())
	var slice := _level.find_child("SliceDirector", true, false) as SliceDirector
	if slice != null:
		slice.autostart = false
	root.add_child(_level)
	_run.call_deferred()


func _run() -> void:
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	if OS.get_cmdline_user_args().has("--warm"):
		var arena0 := _level.find_child("ArenaController", true, false) as ArenaController
		for scene: PackedScene in [arena0.enemy_scene, arena0.lancer_scene]:
			scene.instantiate().free()
	for i: int in SETTLE_FRAMES:
		await process_frame
	await _frames("calm", 4)
	var arena := _level.find_child("ArenaController", true, false) as ArenaController
	var t0: int = Time.get_ticks_usec()
	if _mode == "spawn_only":
		arena.call(&"_spawn_zone", _zone)
	else:
		arena.start_zone(_zone)
	print("PROBE %s(%d): %.1f ms" % [_mode, _zone, (Time.get_ticks_usec() - t0) / 1000.0])
	if _mode == "frozen":
		for enemy: EnemyController in arena.alive_enemies():
			enemy.process_mode = Node.PROCESS_MODE_DISABLED
		await _frames("frozen", 3)
		for enemy: EnemyController in arena.alive_enemies():
			enemy.process_mode = Node.PROCESS_MODE_INHERIT
	await _frames("after zone", AFTER_FRAMES)
	var allies := _level.find_child("SupportAllies", true, false) as SupportAllies
	if allies != null and not allies.coming().is_empty():
		t0 = Time.get_ticks_usec()
		allies.call(&"_arrive")
		print("PROBE allies arrive: %.1f ms" % [(Time.get_ticks_usec() - t0) / 1000.0])
		await _frames("after allies", AFTER_FRAMES)
	quit()


func _frames(label: String, count: int) -> void:
	var vp: RID = root.get_viewport_rid()
	for i: int in count:
		var t0: int = Time.get_ticks_usec()
		await process_frame
		print(
			(
				"PROBE %s frame %d: %.1f ms (render cpu %.1f, gpu %.1f; physics %.1f, process %.1f, nav %.1f)"
				% [
					label,
					i,
					(Time.get_ticks_usec() - t0) / 1000.0,
					RenderingServer.viewport_get_measured_render_time_cpu(vp),
					RenderingServer.viewport_get_measured_render_time_gpu(vp),
					Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
					Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
					Performance.get_monitor(Performance.TIME_NAVIGATION_PROCESS) * 1000.0,
				]
			)
		)

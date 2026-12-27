extends SceneTree
## Plays the whole chapter in one go, as a player would: the title menu, a new game, the
## intro, every level, the hub between missions, the credits and back to the title. Bots
## play the levels (FilmPlaythroughDriver) and the hub (HubPlaythroughDriver); they cannot
## die. Prints "CHAPTER m:ss what" with the time of the film. Its saved game would replace
## the player's: run it through tools/trailer/film_chapter.sh, which keeps it apart.
## --until=SECONDS stops there, for a trial.

## Seconds on the title at both ends, and on each end screen before going on.
const TITLE_TIME: float = 3.0
const SUMMARY_TIME: float = 6.0
const LEVEL_TIMEOUT: float = 1200.0

var _shell: GameShell
var _time: float = 0.0
var _phase_time: float = 0.0
var _slice: SliceDirector
var _started: bool = false
var _first_hub: bool = true
var _failed: String = ""
var _until: float = INF


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--until="):
			_until = arg.trim_prefix("--until=").to_float()
	node_added.connect(_on_node_added)
	# The real mouse and keyboard stay out of the film.
	root.set_flag(Window.FLAG_NO_FOCUS, true)
	root.set_flag(Window.FLAG_MOUSE_PASSTHROUGH, true)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	root.content_scale_size = Vector2i(1920, 1080)
	var game: Node = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	_shell = game as GameShell
	root.add_child(game)
	_shell.host.level_loaded.connect(_on_level_loaded)
	_log("título")


func _process(delta: float) -> bool:
	_time += delta
	_phase_time += delta
	if _failed == "" and _phase_time > LEVEL_TIMEOUT:
		_failed = "nothing new in %d s" % LEVEL_TIMEOUT
	if _failed != "":
		push_error("CHAPTER stuck: " + _failed)
		_log("ATASCADO: " + _failed)
		quit(1)
		return true
	if _time > _until:
		quit(0)
		return true
	if _shell.title.is_showing():
		return _on_title()
	if _slice != null and _slice.is_finished() and not _is_last():
		if _phase_time > SUMMARY_TIME:
			_phase_time = 0.0
			HubPlaythroughDriver.press(&"interact")
	return false


func _on_title() -> bool:
	if _phase_time < TITLE_TIME:
		return false
	if not _started:
		_started = true
		_phase_time = 0.0
		_log("nueva partida")
		HubPlaythroughDriver.press(&"ui_accept")
		return false
	_log("fin")
	quit(0)
	return true


func _is_last() -> bool:
	return _shell.host.current_id() == &"susurpuquio"


func _on_node_added(node: Node) -> void:
	if node is CameraController:
		(node as CameraController).capture_mouse = false
	elif node is TitleMenu:
		(node as TitleMenu).visibility_changed.connect(func() -> void: _phase_time = 0.0)


func _on_level_loaded(id: StringName) -> void:
	_phase_time = 0.0
	_slice = null
	_log(String(id))
	var scene: Node = _shell.host.current_level()
	if id == _shell.chapter.hub_level:
		_play_hub(scene)
	else:
		_play_slice(scene)


func _play_slice(scene: Node) -> void:
	_slice = scene.find_child("SliceDirector", true, false) as SliceDirector
	_slice.slice_finished.connect(
		func() -> void:
			_phase_time = 0.0
			_log("  terminado, %d s de juego" % roundi(_slice.play_time))
	)
	var bot := FilmPlaythroughDriver.new()
	bot.slice = _slice
	bot.level = scene.find_child("SectorLevel", true, false) as SectorLevel
	bot.arena = scene.find_child("Arena*", true, false) as ArenaController
	if bot.arena == null:
		bot.arena = _slice.arena
	bot.dialogue = _slice.dialogue
	bot.choice = _slice.choice
	bot.interaction = _slice.interaction
	bot.drill = _slice.drill
	bot.escort = _slice.escort
	bot.stuck.connect(func(reason: String) -> void: _failed = reason)
	scene.add_child(bot)


func _play_hub(scene: Node) -> void:
	var bot := HubPlaythroughDriver.new()
	bot.level = scene.find_child("SectorLevel", true, false) as SectorLevel
	bot.talks = scene.find_child("HubTalks", true, false) as HubTalks
	bot.offering = scene.find_child("HubOffering", true, false) as HubOffering
	if _first_hub:
		_first_hub = false
		bot.visits = [bot.offering.marker, &"ApoMayta"]
	else:
		# Back next to whoever gave the mission: they thank him first.
		var at: Vector3 = bot.level.player.global_position
		bot.visits = [bot.talks.nearest_marker(at)]
		_visit_who_is_near.call_deferred(bot)
	bot.stuck.connect(func(reason: String) -> void: _failed = reason)
	scene.add_child(bot)


## The level puts the player at its entry a moment after loading.
func _visit_who_is_near(bot: HubPlaythroughDriver) -> void:
	await physics_frame
	await physics_frame
	bot.visits = [bot.talks.nearest_marker(bot.level.player.global_position)]


func _log(what: String) -> void:
	print("CHAPTER %d:%02d %s" % [int(_time / 60.0), int(_time) % 60, what])

extends SceneTree
## Films one shot of a level with its own moving camera, without the interface, for the
## promotional video (make_promo.sh). Needs a window and Godot's --write-movie:
##
##   godot --path . --fixed-fps 60 --write-movie <dir>/plaza.png \
##       -s res://tools/trailer/film_shot.gd -- \
##       --scene=res://scenes/levels/centro.tscn --size=1920x1080 --start=2 --length=5 \
##       --from=0,30,6:0,0,1.5 --to=0,22,3:0,0,1.5
##
## --from and --to are x,z,height:target_x,target_z,target_height, in the layout frame (-Z
## uphill), heights above the ground. The camera holds --from for --start seconds and
## then eases to --to during --length seconds (cut the first ones out). With --follow
## they are offsets from Cusi and the camera goes with him.
## --fov=…            the lens (degrees, vertical)
## --place=x,z,tx,tz  puts Cusi at x,z looking at tx,tz
## --walk=x,z         walks him there (straight) from second --go
## --fight=ZONE       FilmFightDriver fights encounter ZONE; Cusi starts at --place
## --duel             in that fight, Cusi parries, dodges and executes
## --play-camera      films with the game's camera and interface (no --from needed)
## --press=ACTION@S,… presses those actions at those seconds (interact@2,codex@5)
## --codex            every entry of the codex is unlocked
## --done=ID,…        missions already done, for the curacas of the hub to talk
## --vision=S         the vision at the spring starts at second S
## --rite=S           the offering at the huaca and its vision, which has its own camera (use
##                    it with --play-camera): the interface is hidden
## --leave=S          whoever has a route sets off at second S (the court in the prologue)
## --slice-flag=…, and those of ChapterPreset and LookPreset, as in scene_benchmark.gd.
## --still=PATH       saves the last frame as a PNG and needs no --write-movie

## 3D resolution of the footage, times the size of the frame (the engine allows up to 2).
const SUPERSAMPLING: float = 2.0

var _args: Dictionary[String, String] = {}
var _scene: Node
var _level: SectorLevel
var _camera: Camera3D
var _from: PackedFloat64Array
var _to: PackedFloat64Array
var _follow: bool = false
var _anchor: Vector3
var _time: float = -1.0
var _start: float = 0.0
var _length: float = 4.0
var _vision_at: float = -1.0
var _leave_at: float = -1.0
var _rite_at: float = -1.0
var _walk_to: PackedFloat64Array
var _play_camera: bool = false
## When each press of --press happens, and which: [[seconds, action], …].
var _presses: Array[Array] = []


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		_args[arg.get_slice("=", 0)] = arg.substr(arg.find("=") + 1) if "=" in arg else ""
	_play_camera = _args.has("--play-camera")
	_from = _pose("--from") if _args.has("--from") else PackedFloat64Array([0, 0, 0, 0, 0, 0])
	_to = _pose("--to") if _args.has("--to") else _from
	_follow = _args.has("--follow")
	_start = _number("--start", 1.0)
	_length = _number("--length", 4.0)
	_vision_at = _number("--vision", -1.0)
	_leave_at = _number("--leave", -1.0)
	_rite_at = _number("--rite", -1.0)
	_walk_to = _args.get("--walk", "").split_floats(",", false)
	for press: String in _args.get("--press", "").split(",", false):
		_presses.append([press.get_slice("@", 1).to_float(), press.get_slice("@", 0)])
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var size: PackedStringArray = _args.get("--size", "1920x1080").split("x")
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(size[0].to_int(), size[1].to_int())
	# Supersampling, for clean edges: MSAA lets the sky show through the seams of the hills.
	root.msaa_3d = Viewport.MSAA_DISABLED
	_scene = (load(_args["--scene"]) as PackedScene).instantiate()
	for rig: Node in _scene.find_children("*", "CameraController", true, false):
		(rig as CameraController).capture_mouse = false
	ChapterPreset.apply(_scene, OS.get_cmdline_user_args())
	LookPreset.apply(_scene, OS.get_cmdline_user_args())
	_level = _scene.find_child("SectorLevel", true, false) as SectorLevel
	_hold_story()
	if _args.has("--fight"):
		var driver := FilmFightDriver.new()
		driver.arena = _scene.find_child("ArenaController", true, false) as ArenaController
		driver.level = _level
		driver.zone = _args["--fight"].to_int()
		driver.duel = _args.has("--duel")
		_scene.add_child(driver)
	root.add_child(_scene)
	_set_up.call_deferred()


## The story would open with dialogue and captions: the shot drives the level instead.
func _hold_story() -> void:
	var slice := _scene.find_child("SliceDirector", true, false) as SliceDirector
	if slice == null:
		return
	slice.autostart = false
	if _args.has("--slice-flag"):
		slice.flow = SliceFlow.new(slice.sequence)
		slice.flow.set_flag(StringName(_args["--slice-flag"]))


func _set_up() -> void:
	# The Settings autoload applies the player's 3D scale once it is ready.
	root.scaling_3d_scale = SUPERSAMPLING
	# The level places Cusi at its start, deferred: wait for it.
	await process_frame
	await process_frame
	if _args.has("--place"):
		var p: PackedFloat64Array = _args["--place"].split_floats(",")
		var at: Vector3 = _level.to_global_point(Vector2(p[0], p[1]))
		var to: Vector3 = _level.to_global_point(Vector2(p[2], p[3])) - at
		_level.player.respawn(at + Vector3.UP * 0.1, atan2(-to.x, -to.z))
	if _args.has("--codex"):
		var codex := _scene.find_child("Codex", true, false) as Codex
		for entry: CodexEntry in codex.book.entries:
			codex.unlock(entry.id)
	if _play_camera:
		_level.camera_rig.yaw = _level.player.rotation.y
		var entry := _scene.find_child("LevelEntry", true, false) as LevelEntry
		for id: String in _args.get("--done", "").split(",", false):
			entry.hub_talks.progress.complete(StringName(id))
		entry.host()
		_time = 0.0
		return
	_camera = Camera3D.new()
	_camera.fov = _number("--fov", 45.0)
	_camera.far = _level.backdrop.view_distance if _level.backdrop != null else 2000.0
	root.add_child(_camera)
	_camera.make_current()
	_anchor = _level.player.global_position
	_time = 0.0
	_aim(0.0)


func _process(delta: float) -> bool:
	if _time < 0.0:
		return false
	if not _play_camera or _rite_at >= 0.0:
		_hide_interface()
	var before: float = _time
	_time += delta
	if _vision_at >= before and _vision_at < _time:
		var spring := _scene.find_child("SpringVision", true, false) as SpringVision
		# This tool has its own camera, unless it films what the player sees.
		spring.films = _play_camera
		spring.appear()
	if _rite_at >= before and _rite_at < _time:
		(_scene.find_child("HuacaRite", true, false) as HuacaRite).perform(&"Huaca")
	if _leave_at >= before and _leave_at < _time:
		for crowd: Node in _scene.find_children("*", "SectorCrowd", true, false):
			(crowd as SectorCrowd).set_off()
	for press: Array in _presses:
		if before <= float(press[0]) and float(press[0]) < _time:
			_press(StringName(press[1]))
	if not _walk_to.is_empty() and _time >= _number("--go", 0.0):
		_walk()
	if _play_camera:
		return _time >= _start + _length
	var cusi: Vector3 = _level.player.get_global_transform_interpolated().origin
	_anchor = _anchor.lerp(cusi, 1.0 - exp(-delta * 5.0))
	_aim(smoothstep(0.0, 1.0, clampf((_time - _start) / _length, 0.0, 1.0)))
	if _time < _start + _length:
		return false
	if _args.has("--still"):
		root.get_texture().get_image().save_png(_args["--still"])
	return true


func _press(action: StringName) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)


func _walk() -> void:
	var to: Vector3 = (
		_level.to_global_point(Vector2(_walk_to[0], _walk_to[1])) - _level.player.global_position
	)
	to.y = 0.0
	if to.length() < 0.5:
		Input.action_release(&"move_forward")
		_walk_to = []
		return
	_level.camera_rig.yaw = atan2(-to.x, -to.z)
	Input.action_press(&"move_forward")


## Some layers show themselves again as things happen: hide them on every frame.
func _hide_interface() -> void:
	for node: Node in _scene.find_children("*", "CanvasLayer", true, false):
		(node as CanvasLayer).visible = false


func _aim(t: float) -> void:
	var eye: Vector3 = _point(_from, 0).lerp(_point(_to, 0), t)
	var target: Vector3 = _point(_from, 3).lerp(_point(_to, 3), t)
	_camera.look_at_from_position(eye, target)


func _point(pose: PackedFloat64Array, i: int) -> Vector3:
	if _follow:
		var offset := Vector3(pose[i], pose[i + 2], pose[i + 1])
		return _anchor + _level.sector.global_basis * offset
	return _level.to_global_point(Vector2(pose[i], pose[i + 1])) + Vector3.UP * pose[i + 2]


func _pose(flag: String) -> PackedFloat64Array:
	return _args[flag].replace(":", ",").split_floats(",")


func _number(flag: String, fallback: float) -> float:
	return _args[flag].to_float() if _args.has(flag) else fallback

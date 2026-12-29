extends SceneTree
## Saves shots of a sector level from cameras placed in layout coordinates (F9 task 3: the
## hub's blockout, for the developer to judge). Needs a window: the dummy renderer draws
## nothing. Each --shot is name:x,z,height:target_x,target_z (layout frame, -Z uphill).
##
##   godot --path . --resolution 1920x1080 -s res://tools/level_capture.gd -- \
##       --scene=res://scenes/levels/centro.tscn --out=<dir> \
##       --shot=plaza:0,30,6:0,0 --shot=alto:0,70,45:0,0
## --support=… and --chapter-flag=… show it with a chapter's Apoyo (ChapterPreset).
## --palette=…, --no-glow and --no-local-light change its look (LookPreset, F11 task 2).
## --rite=MARKER makes the offering at that marker first; with --at, the shots count from
## it (F11 task 4).
## --vision plays the vision at the spring first (SpringVision, F11 task 3b): the shots
## show the figure over the water.
## --at=S1,S2,… takes a shot with the game's own camera (its captions and HUD) S seconds after
## the level starts, one per value: the opening and the ending as the player sees them.

## Frames to let the level build, bake and settle before the first shot.
const SETTLE_FRAMES: int = 60

var _scene_path: String = "res://scenes/levels/centro.tscn"
var _out: String = "user://capturas"
var _shots: PackedStringArray = PackedStringArray()
var _vision: bool = false
var _rite: StringName = &""
var _at: PackedFloat64Array = PackedFloat64Array()
var _level: Node


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--scene="):
			_scene_path = arg.trim_prefix("--scene=")
		elif arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
		elif arg.begins_with("--shot="):
			_shots.append(arg.trim_prefix("--shot="))
		elif arg == "--vision":
			_vision = true
		elif arg.begins_with("--rite="):
			_rite = StringName(arg.trim_prefix("--rite="))
		elif arg.begins_with("--at="):
			_at = arg.trim_prefix("--at=").split_floats(",")
	DirAccess.make_dir_recursive_absolute(_out)
	_level = (load(_scene_path) as PackedScene).instantiate()
	ChapterPreset.apply(_level, OS.get_cmdline_user_args())
	LookPreset.apply(_level, OS.get_cmdline_user_args())
	root.add_child(_level)
	_run.call_deferred()


func _run() -> void:
	var sector := _level.find_children("*", "SectorLevel", true, false)[0] as SectorLevel
	# The game's own shots keep the HUD: they show what the player sees (F11 task 3c, the
	# act banner over a caption did not show in them).
	if not _at.is_empty():
		if _rite != &"":
			await _start_rite(sector)
		await _game_shots()
		quit()
		return
	# No HUD and no objective arrow in the shots (F11 task 3a: the arrow showed in task 2's).
	for ui: NodePath in [^"Hud", ^"ObjectiveMarker"]:
		var layer := _level.get_node_or_null(ui) as CanvasLayer
		if layer != null:
			layer.visible = false
	var camera := Camera3D.new()
	# As far as the level's backdrop reaches (the fires on the hills, F11 task 3a).
	camera.far = sector.backdrop.view_distance if sector.backdrop != null else 2000.0
	root.add_child(camera)
	await _frames(SETTLE_FRAMES)
	var vision := _level.find_child("SpringVision", true, false) as SpringVision
	if _vision and vision != null:
		vision.films = false
		vision.appear()
		await vision.vision_done
	for shot: String in _shots:
		var parts: PackedStringArray = shot.split(":")
		var at: PackedFloat64Array = parts[1].split_floats(",")
		var to: PackedFloat64Array = parts[2].split_floats(",")
		var eye: Vector3 = sector.to_global_point(Vector2(at[0], at[1])) + Vector3.UP * at[2]
		var target: Vector3 = sector.to_global_point(Vector2(to[0], to[1])) + Vector3.UP * 1.5
		camera.look_at_from_position(eye, target)
		camera.make_current()
		await _frames(10)
		var path: String = "%s/%s.jpg" % [_out, parts[0]]
		var err: Error = root.get_texture().get_image().save_jpg(path, 0.88)
		print("CAPTURE ", path, " ", error_string(err))
	quit()


## --rite=MARKER: Cusi stands at the marker and makes the offering there; the --at times
## count from then (F11 task 4: the war stone's vision).
func _start_rite(sector: SectorLevel) -> void:
	await _frames(SETTLE_FRAMES)
	sector.place_player_at(_rite, Vector3(0.0, 0.0, 1.0))
	await _frames(2)
	var rite := _level.find_child("HuacaRite", true, false) as HuacaRite
	rite.perform(_rite)


## Shots with the game's camera at the --at times, counted from the start.
func _game_shots() -> void:
	var start: int = Time.get_ticks_msec()
	for at: float in _at:
		while Time.get_ticks_msec() - start < at * 1000.0:
			await process_frame
		var path: String = "%s/t%04.1f.jpg" % [_out, at]
		var err: Error = root.get_texture().get_image().save_jpg(path, 0.88)
		print("CAPTURE ", path, " ", error_string(err))


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame

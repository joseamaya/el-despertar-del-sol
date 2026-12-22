extends SceneTree
## Saves a shot of the title, of a fight with a line of dialogue and the HUD, and of the
## pause panel, once with each tocapu motif (F12 task 8), for the developer to pick one.
## Needs a window (no --headless): the dummy renderer draws nothing.
##
##   godot --path . --resolution 1920x1080 -s res://tools/ui_capture.gd -- --out=<dir>

const ARENA: String = "res://scenes/tests/combat_arena.tscn"
const PICTURE: String = "res://assets/ui/title_background.jpg"
const MOTIFS: Dictionary = {
	"cuadros": UiStyle.Motif.CHECKS,
	"anidado": UiStyle.Motif.NESTED,
	"escalonado": UiStyle.Motif.STEPS,
}
const SETTLE_FRAMES: int = 30

var _out: String = "user://interfaz"


func _initialize() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out = arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	for motif_name: String in MOTIFS:
		var style: UiStyle = TocapuParts.STYLE
		style.motif = MOTIFS[motif_name] as UiStyle.Motif
		await _title(motif_name)
		await _fight(motif_name)
	quit()


func _title(motif_name: String) -> void:
	var title := TitleMenu.new()
	title.background_image = load(PICTURE) as Texture2D
	root.add_child(title)
	title.set_can_continue(true)
	title.show_menu()
	await _capture("interfaz-%s-titulo" % motif_name)
	title.free()


func _fight(motif_name: String) -> void:
	var arena: Node = (load(ARENA) as PackedScene).instantiate()
	root.add_child(arena)
	var player := arena.find_child("Player") as PlayerController
	var health := player.get_node(^"Health") as HealthComponent
	# A hurt player keeps the HUD on screen; wait for the level to be ready to hurt him.
	for i: int in SETTLE_FRAMES:
		await process_frame
	health.apply_damage(health.get_maximum() * 0.35)
	print("UI_HEALTH %.0f / %.0f" % [health.current, health.get_maximum()])
	var box := DialogueBox.new()
	arena.add_child(box)
	box.show_line(&"NAME_VICAQUIRAO", &"DLG_OPENING_1")
	await _capture("interfaz-%s-dialogo" % motif_name)
	var dressed: int = _draw_calls()
	_show_dress(arena, false)
	await _capture("")
	print("UI_DRAW_CALLS %s vestida=%d sin_vestir=%d" % [motif_name, dressed, _draw_calls()])
	_show_dress(arena, true)
	box.hide_line()
	await _capture("interfaz-%s-hud" % motif_name)
	var layer := CanvasLayer.new()
	layer.layer = 20
	arena.add_child(layer)
	var pause: Control = PauseMenuBuilder.build(layer)
	(pause.find_child("Options", true, false) as Control).visible = false
	await _capture("interfaz-%s-pausa" % motif_name)
	arena.free()


## Shows or hides what F12 task 8 added, to count what it costs.
func _show_dress(from: Node, on: bool) -> void:
	for band: Node in from.find_children("*", "TocapuBand", true, false):
		(band as Control).visible = on
	for frame: Node in from.find_children("Frame", "Panel", true, false):
		(frame as Control).visible = on


func _draw_calls() -> int:
	return RenderingServer.get_rendering_info(
		RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
	)


## Lets the screen settle and saves it; with no name, it only waits.
func _capture(shot: String) -> void:
	for i: int in SETTLE_FRAMES:
		await process_frame
	await RenderingServer.frame_post_draw
	if shot == "":
		return
	var path: String = "%s/%s.jpg" % [_out, shot]
	var err: Error = root.get_texture().get_image().save_jpg(path, 0.88)
	print("CAPTURE ", path, " ", error_string(err))

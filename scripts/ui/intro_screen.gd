class_name IntroScreen
extends CanvasLayer
## The chapter's opening (F11, decision P0 of docs/fases/F11-hilo-narrativo.md): before the
## prologue shows, a black screen with the IntroData lines one after another, centred.
## "New game" plays it while the prologue loads behind it, and the game shell keeps that
## level still until `finished`; then the black opens on Cusi. Interact, accept or cancel
## skips it. Over the loading screen (40), so the load does not show while it plays.

signal finished

const ACTIONS: Array[StringName] = [&"interact", &"ui_accept", &"ui_cancel"]

@export var intro: IntroData

var _screen: ColorRect
var _line: Label
var _hint: Label
var _index: int = -1
var _left: float = 0.0
var _elapsed: float = 0.0
var _playing: bool = false
var _tween: Tween


func _ready() -> void:
	assert(intro != null, "IntroScreen: intro.")
	layer = 45
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_screen.visible = false


func _process(delta: float) -> void:
	if not _playing:
		return
	_elapsed += delta
	_left -= delta
	if _left <= 0.0:
		_next()


func _unhandled_input(event: InputEvent) -> void:
	if not _playing or _elapsed < intro.skip_after:
		return
	for action: StringName in ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			end()
			return


## Plays the lines from the first, on black.
func play() -> void:
	_kill_tween()
	_playing = true
	_elapsed = 0.0
	_index = -1
	_screen.visible = true
	_screen.modulate.a = 1.0
	_hint.text = tr(&"INTRO_SKIP")
	_next()


## The lines are over, or skipped: `finished`, and the black fades out on what is behind.
func end() -> void:
	if not _playing:
		return
	_playing = false
	_kill_tween()
	_line.modulate.a = 0.0
	_hint.text = ""
	_tween = create_tween()
	_tween.tween_property(_screen, ^"modulate:a", 0.0, intro.fade_out)
	_tween.tween_callback(func() -> void: _screen.visible = false)
	finished.emit()


func is_playing() -> bool:
	return _playing


## The line on screen, translated; empty when it is not playing.
func shown_text() -> String:
	return _line.text if _playing else ""


## Whether any of the black is still on screen (it fades out after `finished`).
func is_covering() -> bool:
	return _screen.visible


func _next() -> void:
	_index += 1
	if _index >= intro.lines.size():
		end()
		return
	_left = intro.seconds_per_line
	_line.text = tr(intro.lines[_index])
	_line.modulate.a = 0.0
	_kill_tween()
	_tween = create_tween()
	_tween.tween_property(_line, ^"modulate:a", 1.0, intro.fade)
	_tween.tween_interval(maxf(intro.seconds_per_line - 2.0 * intro.fade, 0.0))
	_tween.tween_property(_line, ^"modulate:a", 0.0, intro.fade)


func _kill_tween() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null


func _build() -> void:
	_screen = ColorRect.new()
	_screen.name = "Screen"
	_screen.color = Color.BLACK
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 160.0
	column.offset_right = -160.0
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(column)
	_line = Label.new()
	_line.name = "Line"
	_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.add_theme_font_size_override(&"font_size", 48)
	_line.add_theme_color_override(&"font_color", Color(0.96, 0.92, 0.84))
	_line.add_theme_constant_override(&"line_spacing", 8)
	column.add_child(_line)
	# The hint stays at the foot of the screen, not under the line.
	_hint = Label.new()
	_hint.name = "Hint"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -70.0
	_hint.offset_bottom = -40.0
	_hint.add_theme_font_size_override(&"font_size", 18)
	_hint.add_theme_color_override(&"font_color", Color(0.6, 0.58, 0.54))
	_screen.add_child(_hint)

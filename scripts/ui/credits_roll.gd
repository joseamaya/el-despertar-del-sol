class_name CreditsRoll
extends CanvasLayer
## The credits at the end of the chapter (F11 task 3b): when the slice ends, a black screen
## with the CreditsData lines, over everything else. They go after `hold` seconds, or when
## the player presses interact or cancel; then `finished` (the level asks for the title).

signal finished

const ACTIONS: Array[StringName] = [&"interact", &"ui_cancel", &"ui_accept"]
const FADE_TIME: float = 1.0

@export var slice: SliceDirector
@export var credits: CreditsData

var _screen: Control
var _column: VBoxContainer
var _left: float = 0.0
var _rolling: bool = false
var _tween: Tween


func _ready() -> void:
	assert(slice != null and credits != null, "CreditsRoll: parts.")
	# Over the captions (9): the chapter's last black screen turns into the credits.
	layer = 10
	_build()
	_screen.visible = false
	slice.slice_finished.connect(roll)


func _process(delta: float) -> void:
	if not _rolling:
		return
	_left -= delta
	if _left <= 0.0:
		end()


func _unhandled_input(event: InputEvent) -> void:
	if not _rolling or credits.hold - _left < credits.skip_after:
		return
	for action: StringName in ACTIONS:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			end()
			return


## Shows the credits.
func roll() -> void:
	_rolling = true
	_left = credits.hold
	_screen.visible = true
	_column.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(_column, ^"modulate:a", 1.0, FADE_TIME)


## The credits are over: `finished`. The screen stays black for what comes next.
func end() -> void:
	if not _rolling:
		return
	_rolling = false
	if _tween != null:
		_tween.kill()
	finished.emit()


func is_rolling() -> bool:
	return _rolling


## The lines as shown, translated.
func shown_lines() -> PackedStringArray:
	var out := PackedStringArray()
	for child: Node in _column.get_children():
		out.append((child as Label).text)
	return out


func _build() -> void:
	_screen = ColorRect.new()
	_screen.name = "Screen"
	(_screen as ColorRect).color = Color.BLACK
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_screen)
	_column = VBoxContainer.new()
	_column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_column.offset_left = 120.0
	_column.offset_right = -120.0
	_column.alignment = BoxContainer.ALIGNMENT_CENTER
	_column.add_theme_constant_override(&"separation", 14)
	_screen.add_child(_column)
	for key: StringName in credits.lines:
		var heading: bool = credits.headings.has(key)
		var label := Label.new()
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		label.text = tr(key)
		label.add_theme_font_size_override(&"font_size", 40 if heading else 24)
		var colour := Color(0.96, 0.85, 0.55) if heading else Color(0.9, 0.87, 0.8)
		label.add_theme_color_override(&"font_color", colour)
		_column.add_child(label)

class_name SliceCaption
extends CanvasLayer
## Large caption over the opening shots (SliceStep.caption; F5, build 0.1.1). Hidden on
## steps without a caption. Three looks (SliceStep.caption_style):
## - BAND: one short line in the lower third, fading in (Carmenca's opening).
## - CINEMA: black bars above and below and the line in the middle, like a film; the bars
##   go when the shots end (F11, decision P0 of docs/fases/F11-hilo-narrativo.md).
## - BLACK: the whole screen black and the line in the middle (the start of the prologue,
##   the end of the chapter).
## The hint to skip shows only on the opening shots that can be skipped.

const FADE_TIME: float = 0.6
## CINEMA and BLACK fade in and out more slowly.
const SCREEN_FADE_TIME: float = 1.2
const BAND_HEIGHT: float = 150.0
## Each CINEMA bar, as a share of the screen's height.
const BAR_SHARE: float = 0.12

@export var slice: SliceDirector

var _band: PanelContainer
var _text: Label
var _hint: Label
## CINEMA and BLACK.
var _screen: Control
var _black: ColorRect
var _bars: Array[ColorRect] = []
var _centre: Label
var _centre_hint: Label
var _shown: bool = false
var _tween: Tween


func _ready() -> void:
	assert(slice != null, "SliceCaption: slice.")
	layer = 9
	_build()
	_band.visible = false
	_screen.visible = false
	slice.step_started.connect(_on_step_started)
	slice.slice_finished.connect(hide_caption)


## Shows `key` in `style`; with `skippable`, the hint to skip under it.
func show_caption(
	key: StringName,
	style: SliceStep.CaptionStyle = SliceStep.CaptionStyle.BAND,
	skippable: bool = true
) -> void:
	var hint: String = tr(&"INTRO_SKIP") if skippable else ""
	_kill_tween()
	_shown = true
	if style == SliceStep.CaptionStyle.BAND:
		_screen.visible = false
		_text.text = tr(key)
		_hint.text = hint
		_band.visible = true
		_band.modulate.a = 0.0
		_tween = create_tween()
		_tween.tween_property(_band, ^"modulate:a", 1.0, FADE_TIME)
		return
	_band.visible = false
	_centre.text = tr(key)
	_centre_hint.text = hint
	_black.visible = style == SliceStep.CaptionStyle.BLACK
	for bar: ColorRect in _bars:
		bar.visible = style == SliceStep.CaptionStyle.CINEMA
	if _screen.visible and _screen.modulate.a > 0.99:
		# From one shot to the next: the line changes, the screen stays.
		_centre.modulate.a = 0.0
		_tween = create_tween()
		_tween.tween_property(_centre, ^"modulate:a", 1.0, FADE_TIME)
		return
	_screen.visible = true
	_screen.modulate.a = 0.0
	_centre.modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_property(_screen, ^"modulate:a", 1.0, SCREEN_FADE_TIME)


## Hides the caption: the band and the line at once, the black or the bars fading out.
## The line goes at once because what comes next (the act banner, the objective) shows in
## the middle too: fading, they overlapped (F11, the developer's review of the prologue).
func hide_caption() -> void:
	_kill_tween()
	_shown = false
	_band.visible = false
	_centre.modulate.a = 0.0
	_centre_hint.text = ""
	if not _screen.visible:
		return
	_tween = create_tween()
	_tween.tween_property(_screen, ^"modulate:a", 0.0, SCREEN_FADE_TIME)
	_tween.tween_callback(func() -> void: _screen.visible = false)


func is_showing() -> bool:
	return _shown


func shown_text() -> String:
	return _text.text if _band.visible else _centre.text


## Whether the whole screen is black (BLACK), or fading out of it.
func is_black() -> bool:
	return _screen.visible and _black.visible


func _kill_tween() -> void:
	if _tween != null:
		_tween.kill()
		_tween = null


func _on_step_started(step: SliceStep) -> void:
	if step.caption != &"":
		show_caption(step.caption, step.caption_style, step.unless == SliceDirector.SKIP_INTRO)
	else:
		hide_caption()


func _build() -> void:
	_band = PanelContainer.new()
	_band.name = "Band"
	_band.anchor_right = 1.0
	_band.anchor_top = 1.0
	_band.anchor_bottom = 1.0
	_band.offset_top = -BAND_HEIGHT * 1.6
	_band.offset_bottom = -BAND_HEIGHT * 0.6
	_band.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.55)
	style.set_content_margin_all(16)
	_band.add_theme_stylebox_override(&"panel", style)
	add_child(_band)
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	_band.add_child(column)
	_text = _label(40, Color(0.98, 0.95, 0.88))
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hint = _label(18, Color(0.8, 0.76, 0.7))
	column.add_child(_text)
	column.add_child(_hint)
	_build_screen()


func _build_screen() -> void:
	_screen = Control.new()
	_screen.name = "Screen"
	_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_screen)
	_black = _rect("Black")
	_black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for top: bool in [true, false]:
		var bar: ColorRect = _rect("BarTop" if top else "BarBottom")
		bar.anchor_right = 1.0
		bar.anchor_top = 0.0 if top else 1.0 - BAR_SHARE
		bar.anchor_bottom = BAR_SHARE if top else 1.0
		_bars.append(bar)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 160.0
	column.offset_right = -160.0
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(column)
	_centre = _label(52, Color(0.96, 0.92, 0.84))
	_centre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_centre.add_theme_constant_override(&"line_spacing", 8)
	_centre_hint = _label(18, Color(0.75, 0.72, 0.66))
	column.add_child(_centre)
	column.add_child(_centre_hint)


func _rect(node_name: String) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = node_name
	rect.color = Color.BLACK
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_screen.add_child(rect)
	return rect


func _label(size: int, colour: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_color", colour)
	label.add_theme_constant_override(&"outline_size", 6)
	label.add_theme_color_override(&"font_outline_color", Color(0, 0, 0, 0.9))
	return label

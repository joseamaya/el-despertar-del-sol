class_name TocapuParts
extends RefCounted
## The pieces that dress the interface with tocapus (F12 task 8): the band, the panel
## with a band on top, the speaker's plate, the frame and cap of a bar and the look of
## the buttons. Everything reads the same UiStyle.

const STYLE: UiStyle = preload("res://resources/ui/ui_style.tres")


static func band(height: float = 0.0) -> TocapuBand:
	var out := TocapuBand.new()
	out.name = "Tocapu"
	out.style = STYLE
	out.custom_minimum_size.y = height if height > 0.0 else STYLE.band_height
	return out


## Dresses `panel` (dark, framed in stone, a band on top) and returns the column where
## its contents go. `margin` under 0: the style's.
static func banded(panel: PanelContainer, separation: int = 8, margin: int = -1) -> VBoxContainer:
	var box := _flat(STYLE.panel, STYLE.frame)
	panel.add_theme_stylebox_override(&"panel", box)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override(&"separation", 0)
	panel.add_child(stack)
	stack.add_child(band())
	var inside := MarginContainer.new()
	inside.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var space: int = margin if margin >= 0 else STYLE.panel_margin
	for side: StringName in [&"margin_left", &"margin_right", &"margin_top", &"margin_bottom"]:
		inside.add_theme_constant_override(side, space)
	stack.add_child(inside)
	var column := VBoxContainer.new()
	column.add_theme_constant_override(&"separation", separation)
	inside.add_child(column)
	return column


## Puts `label` on the speaker's plate and returns the plate.
static func plate(label: Label) -> PanelContainer:
	var out := PanelContainer.new()
	out.name = "Plate"
	out.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var box := _flat(STYLE.plate, STYLE.bright)
	box.set_border_width_all(0)
	box.border_width_left = 4
	box.content_margin_left = 14.0
	box.content_margin_right = 14.0
	box.content_margin_top = 2.0
	box.content_margin_bottom = 2.0
	out.add_theme_stylebox_override(&"panel", box)
	label.add_theme_color_override(&"font_color", STYLE.speaker)
	out.add_child(label)
	return out


## A stone frame around `bar`, drawn behind it.
static func frame(bar: Control) -> Panel:
	var out := Panel.new()
	out.name = "Frame"
	out.show_behind_parent = true
	out.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := _flat(Color.TRANSPARENT, STYLE.frame)
	box.draw_center = false
	out.add_theme_stylebox_override(&"panel", box)
	bar.add_child(out)
	out.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var width: float = STYLE.frame_width
	out.offset_left = -width
	out.offset_top = -width
	out.offset_right = width
	out.offset_bottom = width
	return out


## One tocapu, `side` wide, to the left of `bar` and starting at its top.
static func cap(bar: Control, side: float, gap: float) -> TocapuBand:
	var out: TocapuBand = band(side)
	out.name = "Cap"
	bar.add_child(out)
	out.position = Vector2(-side - gap, 0.0)
	out.size = Vector2(side, side)
	return out


## Square buttons of the menus: dark, framed in stone; gold frame with the focus.
static func dress_button(button: Button) -> void:
	button.add_theme_stylebox_override(&"normal", _flat(STYLE.button, STYLE.frame))
	button.add_theme_stylebox_override(&"hover", _flat(STYLE.button_hover, STYLE.bright))
	button.add_theme_stylebox_override(&"focus", _flat(STYLE.button_hover, STYLE.bright))
	button.add_theme_stylebox_override(&"pressed", _flat(STYLE.button_pressed, STYLE.bright))
	button.add_theme_stylebox_override(&"disabled", _flat(STYLE.button, STYLE.dark))
	button.add_theme_color_override(&"font_focus_color", STYLE.speaker)
	button.add_theme_color_override(&"font_hover_color", STYLE.speaker)


static func _flat(fill: Color, border: Color) -> StyleBoxFlat:
	var out := StyleBoxFlat.new()
	out.bg_color = fill
	out.border_color = border
	out.set_border_width_all(STYLE.frame_width)
	return out

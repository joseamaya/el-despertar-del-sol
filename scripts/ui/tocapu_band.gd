class_name TocapuBand
extends Control
## A band of tocapus (F12 task 8, GDD §12): the textile motif that replaces the frames of
## a medieval fantasy interface. Drawn with flat squares, no textures; as wide as it is
## given, with as many square drawings as fit.

@export var style: UiStyle:
	set(value):
		style = value
		queue_redraw()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if style != null and custom_minimum_size.y <= 0.0:
		custom_minimum_size.y = style.band_height


func _draw() -> void:
	if style == null or size.x <= 0.0 or size.y <= 0.0:
		return
	draw_rect(Rect2(Vector2.ZERO, size), style.dark)
	var cloth := Rect2(0.0, style.band_edge, size.x, size.y - style.band_edge * 2.0)
	if cloth.size.y <= 0.0:
		return
	draw_rect(cloth, style.ground)
	var cells: int = drawings()
	var cell := Vector2(size.x / cells, cloth.size.y)
	for index: int in cells:
		var origin := Vector2(cell.x * index, cloth.position.y)
		for tile: Array in TocapuMotif.tiles(style.motif, index):
			var unit: Rect2 = tile[0]
			var rect := Rect2(origin + unit.position * cell, unit.size * cell)
			draw_rect(rect, _colour(tile[1] as TocapuMotif.Slot))


## How many drawings the band shows at its size.
func drawings() -> int:
	var edge: float = style.band_edge if style != null else 0.0
	return TocapuMotif.count(size.x, size.y - edge * 2.0)


func _colour(slot: TocapuMotif.Slot) -> Color:
	match slot:
		TocapuMotif.Slot.BRIGHT:
			return style.bright
		TocapuMotif.Slot.DARK:
			return style.dark
		TocapuMotif.Slot.PALE:
			return style.pale
	return style.ground

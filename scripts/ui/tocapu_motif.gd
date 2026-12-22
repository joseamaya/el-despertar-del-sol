class_name TocapuMotif
extends RefCounted
## The drawings of a tocapu band (F12 task 8), as flat squares: no textures, like the
## belt of Cusi's unku (style guide, 9.2). Pure geometry, in the unit square; TocapuBand
## scales and paints it.

## Which colour of the UiStyle a tile takes.
enum Slot { GROUND, BRIGHT, DARK, PALE }

const RUN: Array[Slot] = [Slot.BRIGHT, Slot.DARK, Slot.PALE]
## Empty cloth left around each drawing, as a share of its side.
const INSET: float = 0.08
const STAIRS: int = 4


## The tiles of the drawing number `index` of a band, as [Rect2, Slot] pairs, in the
## order they are painted.
static func tiles(motif: UiStyle.Motif, index: int) -> Array[Array]:
	match motif:
		UiStyle.Motif.NESTED:
			return _nested(index)
		UiStyle.Motif.STEPS:
			return _steps(index)
	return _checks(index)


## How many square drawings fit in a band of this size: at least one.
static func count(width: float, height: float) -> int:
	if height <= 0.0:
		return 1
	return maxi(1, floori(width / height))


static func _checks(index: int) -> Array[Array]:
	var out: Array[Array] = []
	var side: float = 0.5 - INSET * 1.5
	for row: int in 2:
		for column: int in 2:
			var at := Vector2(INSET + column * (side + INSET), INSET + row * (side + INSET))
			var slot: Slot = RUN[(index * 2 + column + row) % RUN.size()]
			out.append([Rect2(at, Vector2(side, side)), slot])
	return out


static func _nested(index: int) -> Array[Array]:
	var outer: Slot = Slot.BRIGHT if index % 2 == 0 else Slot.PALE
	return [
		[_centred(1.0 - INSET * 2.0), outer],
		[_centred(0.56), Slot.GROUND],
		[_centred(0.26), Slot.DARK],
	]


## Stairs going up; every other drawing is turned over, so they lock.
static func _steps(index: int) -> Array[Array]:
	var out: Array[Array] = []
	var turned: bool = index % 2 == 1
	var slot: Slot = Slot.PALE if turned else Slot.BRIGHT
	var span: float = 1.0 - INSET * 2.0
	var step: float = span / STAIRS
	for i: int in STAIRS:
		var height: float = step * (i + 1)
		var top: float = INSET if turned else 1.0 - INSET - height
		var left: float = INSET + step * (STAIRS - 1 - i if turned else i)
		out.append([Rect2(left, top, step, height), slot])
	return out


static func _centred(side: float) -> Rect2:
	var at: float = (1.0 - side) * 0.5
	return Rect2(at, at, side, side)

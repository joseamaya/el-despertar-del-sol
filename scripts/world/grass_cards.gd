class_name GrassCards
extends RefCounted
## Clumps of grass on crossed cards, for the ichu and the short grass of the sectors that ask
## for them (AmbienceTuning.grass_cards): thin blades with a fraction of the triangles of the
## modelled tufts (DECISIONS/0030).

enum Kind { ICHU, TURF }

const SHEET: String = "res://assets/environment/materials/grass.png"
const COLUMNS: int = 4
## Height and width of a clump in metres, by kind. The ichu is as tall as the modelled one.
const SIZE: Dictionary[Kind, Vector2] = {
	Kind.ICHU: Vector2(1.05, 0.95),
	Kind.TURF: Vector2(0.62, 0.3),
}
## Upright cards through the middle, and cards leaning out around them.
const UPRIGHT: Dictionary[Kind, int] = {Kind.ICHU: 3, Kind.TURF: 2}
const LEANING: Dictionary[Kind, int] = {Kind.ICHU: 3, Kind.TURF: 1}
const LEAN: float = 0.55


## One clump. `variant` turns it and picks which drawings it takes.
static func mesh(kind: Kind, variant: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var size: Vector2 = SIZE[kind]
	for i: int in UPRIGHT[kind]:
		var turn: float = PI * (i + 0.17 * variant) / UPRIGHT[kind]
		_card(st, turn, 0.0, 0.0, size, _cell(kind, variant + i))
	for i: int in LEANING[kind]:
		var turn: float = TAU * (i + 0.31 * variant) / LEANING[kind] + 0.4
		_card(st, turn, size.x * 0.1, LEAN, size * 0.88, _cell(kind, variant + i + 1))
	st.index()
	return st.commit()


## One card of loose straw for the hem of a roof: its root at the origin and its tips on +Y.
static func fringe() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_card(st, -PI * 0.5, 0.0, 0.0, Vector2(0.72, 0.36), _cell(Kind.TURF, 1))
	st.index()
	return st.commit()


## The drawing of a card: its cell of the sheet, a hair inside so that none bleeds into another.
static func _cell(kind: Kind, index: int) -> Rect2:
	var cell := Vector2(1.0 / COLUMNS, 0.5)
	var at := Vector2(posmod(index, COLUMNS) * cell.x, 0.5 if kind == Kind.TURF else 0.0)
	return Rect2(at, cell).grow_individual(-0.002, -0.004, -0.002, -0.004)


## A card standing at `out` metres from the middle towards `turn`, leaning that way.
static func _card(
	st: SurfaceTool, turn: float, out: float, lean: float, size: Vector2, uv: Rect2
) -> void:
	var ahead := Vector3(cos(turn), 0.0, sin(turn))
	var side := Vector3(-ahead.z, 0.0, ahead.x) * size.x * 0.5
	var up: Vector3 = (Vector3.UP * cos(lean) + ahead * sin(lean)) * size.y
	var root: Vector3 = ahead * out
	st.set_normal(ahead)
	var corners: Array[Array] = [
		[root - side, Vector2(uv.position.x, uv.end.y)],
		[root + side, Vector2(uv.end.x, uv.end.y)],
		[root + side + up, Vector2(uv.end.x, uv.position.y)],
		[root - side + up, uv.position],
	]
	for i: int in [0, 1, 2, 0, 2, 3]:
		st.set_uv(corners[i][1] as Vector2)
		st.add_vertex(corners[i][0] as Vector3)

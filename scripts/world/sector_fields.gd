class_name SectorFields
extends RefCounted
## Maize fields (F11, `docs/fases/F11-identidad-lugares.md`: the ayllu of the valley is not
## Carmenca's terraces). Each field is a patch of ploughed soil in furrows with rows of
## maize: one mesh for the soil and one MultiMesh for the plants. Nothing blocks: Cusi and
## the Chancas walk through the maize. Plants fade out beyond `VIEW` metres.

## Between rows (along x) and between plants in a row (along z), in metres.
const ROW: float = 0.9
const PLANT: float = 0.75
## Soil cells, in metres: the patch follows the ground this finely.
const CELL: float = 2.0
## Above the ground, so the soil does not flicker with it.
const LIFT: float = 0.05
const VIEW: float = 90.0
## Height of a plant before its random scale (0.85–1.1).
const HEIGHT: float = 1.8


static func build(root: Node3D, layout: SectorLayout, p: PaletteTuning) -> void:
	for i: int in layout.fields.size():
		var f: Vector4 = layout.fields[i]
		SectorBuilder.add_mesh(root, "FieldSoil%d" % i, _soil(layout, f, p), p, Vector3.ZERO)
		var transforms: Array = []
		for xz: Vector2 in plants(f):
			var rng := RandomNumberGenerator.new()
			rng.seed = int(xz.x * 131.0 + xz.y * 17.0)
			var basis := Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(
				Vector3.ONE * rng.randf_range(0.85, 1.1)
			)
			var at := Vector3(xz.x, layout.height_at(xz.x, xz.y), xz.y)
			transforms.append(Transform3D(basis, at))
		var node := _multimesh(
			root, "Maize%d" % i, KitPlants.maize(HEIGHT, 40 + i, p), transforms, p
		)
		node.visibility_range_end = VIEW


## Where the plants of field `f` stand (x, z), in rows, with a little jitter.
static func plants(f: Vector4) -> PackedVector2Array:
	var out := PackedVector2Array()
	var rows: int = maxi(1, int(f.z / ROW))
	var per_row: int = maxi(1, int(f.w / PLANT))
	for r: int in rows:
		for k: int in per_row:
			var x: float = f.x - f.z * 0.5 + (r + 0.5) * f.z / rows
			var z: float = f.y - f.w * 0.5 + (k + 0.5) * f.w / per_row
			var jitter: float = sin(x * 12.9898 + z * 78.233) * 0.12
			out.append(Vector2(x + jitter, z - jitter))
	return out


## The soil: furrows along z, light and dark, following the ground.
static func _soil(layout: SectorLayout, f: Vector4, p: PaletteTuning) -> ArrayMesh:
	var st := LowPolyMesh.begin()
	var x0: float = f.x - f.z * 0.5
	var z0: float = f.y - f.w * 0.5
	var nx: int = maxi(1, int(f.z / ROW))
	var nz: int = maxi(1, ceili(f.w / CELL))
	for i: int in nx:
		var colour: Color = (
			p.earth.darkened(0.08) if i % 2 == 0 else p.earth.lerp(p.field_ochre, 0.3)
		)
		for j: int in nz:
			var xa: float = x0 + i * f.z / nx
			var xb: float = x0 + (i + 1) * f.z / nx
			var za: float = z0 + j * f.w / nz
			var zb: float = z0 + (j + 1) * f.w / nz
			LowPolyMesh.add_quad(
				st,
				_at(layout, xa, za),
				_at(layout, xb, za),
				_at(layout, xb, zb),
				_at(layout, xa, zb),
				colour,
				Vector3.UP
			)
	return LowPolyMesh.end(st)


static func _at(layout: SectorLayout, x: float, z: float) -> Vector3:
	return Vector3(x, layout.height_at(x, z) + LIFT, z)


static func _multimesh(
	root: Node3D, node_name: String, mesh: ArrayMesh, transforms: Array, p: PaletteTuning
) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = transforms.size()
	for i: int in transforms.size():
		mm.set_instance_transform(i, transforms[i] as Transform3D)
	var node := MultiMeshInstance3D.new()
	node.name = node_name
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.material_override = PaletteMaterials.material_for(p, PaletteMaterials.Role.VERTEX)
	root.add_child(node)
	return node

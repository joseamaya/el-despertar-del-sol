class_name SectorWetland
extends RefCounted
## Springs that soak the ground: mud, shallow water and totora reeds. The site of Cusco was
## «ciénagas y manantiales» before Pachacútec drained it (Betanzos, chap. XI and XVI). Cusi
## can walk over it: nothing here blocks.

const SIDES: int = 18
## Heights over the ground: the path is drawn at 0.04.
const MUD_RISE: float = 0.05
const WATER_RISE: float = 0.07
## The water, as a share of the wet ground.
const WATER_SHARE: float = 0.62
const REED_HEIGHT: float = 1.25
const REEDS_PER_METRE: float = 1.7


static func build(root: Node3D, layout: SectorLayout, p: PaletteTuning) -> void:
	if layout.wetlands.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 91
	var st := LowPolyMesh.begin()
	var reeds: Array[Transform3D] = []
	for w: Vector3 in layout.wetlands:
		var rim := PackedFloat32Array()
		for i: int in SIDES:
			rim.append(w.z * rng.randf_range(0.72, 1.1))
		_disc(st, layout, w, rim, 1.0, MUD_RISE, p.earth.darkened(0.45))
		_disc(st, layout, w, rim, WATER_SHARE, WATER_RISE, p.water)
		for i: int in int(TAU * w.z * REEDS_PER_METRE):
			# Reeds in clumps: whole stretches of the bank stay open.
			var a: float = rng.randf() * TAU
			if sin(a * 3.0 + w.x) < -0.15:
				continue
			var r: float = rim[int(a / TAU * SIDES) % SIDES] * rng.randf_range(0.5, 0.95)
			var at := Vector2(w.x + sin(a) * r, w.y + cos(a) * r)
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(
				Vector3.ONE * rng.randf_range(0.7, 1.25)
			)
			reeds.append(Transform3D(basis, Vector3(at.x, layout.height_at(at.x, at.y), at.y)))
	var ground: MeshInstance3D = SectorBuilder.add_mesh(
		root, "Wetland", LowPolyMesh.end(st), p, Vector3.ZERO
	)
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_plant(root, reeds, p)


static func _disc(
	st: SurfaceTool,
	layout: SectorLayout,
	w: Vector3,
	rim: PackedFloat32Array,
	share: float,
	rise: float,
	colour: Color
) -> void:
	# Two rings, so the disc follows the slope of the ground.
	for i: int in SIDES:
		var j: int = (i + 1) % SIDES
		var a0: Vector3 = _at(layout, w, i, rim[i] * share * 0.5, rise)
		var b0: Vector3 = _at(layout, w, j, rim[j] * share * 0.5, rise)
		var a1: Vector3 = _at(layout, w, i, rim[i] * share, rise)
		var b1: Vector3 = _at(layout, w, j, rim[j] * share, rise)
		LowPolyMesh.add_tri(st, _at(layout, w, 0, 0.0, rise), a0, b0, colour, Vector3.UP)
		LowPolyMesh.add_quad(st, a0, a1, b1, b0, colour, Vector3.UP)


static func _at(layout: SectorLayout, w: Vector3, side: int, r: float, rise: float) -> Vector3:
	var a: float = TAU * side / SIDES
	var xz := Vector2(w.x + sin(a) * r, w.y + cos(a) * r)
	return Vector3(xz.x, layout.height_at(xz.x, xz.y) + rise, xz.y)


static func _plant(root: Node3D, reeds: Array[Transform3D], p: PaletteTuning) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = KitPlants.reeds(REED_HEIGHT, 230, p)
	mm.instance_count = reeds.size()
	for i: int in reeds.size():
		mm.set_instance_transform(i, reeds[i])
	var node := MultiMeshInstance3D.new()
	node.name = "Reeds"
	node.multimesh = mm
	node.material_override = PaletteMaterials.material_for(p, PaletteMaterials.Role.PLANT)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)

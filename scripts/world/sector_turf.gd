class_name SectorTurf
extends RefCounted
## Short grass between the ichu (F15): it grows where the ground shader paints grass, near
## enough to walk by, and is only drawn close to the camera.

const HEIGHT: float = 0.3
const CHUNK: float = 16.0
## Drawn up to here from the edge of its chunk (m).
const RANGE: float = 26.0
## How far from the corridor it still grows: beyond, nobody sees blades this short.
const BAND: float = 10.0
## The same patches as ground_natural.gdshader: from which mix of noise there is grass.
const GRASS_FROM: float = 0.47


static func plant(
	sector: Node3D,
	layout: SectorLayout,
	p: PaletteTuning,
	tuning: AmbienceTuning,
	material: ShaderMaterial
) -> void:
	var root := Node3D.new()
	root.name = "Turf"
	sector.add_child(root)
	var scene := load(SectorAmbience.PLANTS) as PackedScene
	var chunks: Dictionary[Vector2i, Array] = placements(layout, tuning)
	var meshes: Array[ArrayMesh] = []
	for v: int in SectorVegetation.VARIANTS:
		meshes.append(
			(
				GrassCards.mesh(GrassCards.Kind.TURF, v)
				if tuning.grass_cards
				else KitGlb.mesh_from(scene, p, "t%d" % v)
			)
		)
	for at: Vector2i in chunks:
		var spots: Array = chunks[at]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[posmod(at.x + at.y, SectorVegetation.VARIANTS)]
		mm.instance_count = spots.size()
		for i: int in spots.size():
			mm.set_instance_transform(i, spots[i] as Transform3D)
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = material
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end = RANGE + CHUNK * 0.5
		root.add_child(node)


## Where each tuft stands, by chunk. Pure data, the same for the same layout.
static func placements(layout: SectorLayout, tuning: AmbienceTuning) -> Dictionary[Vector2i, Array]:
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.plant_seed + 5
	var noise: Image = TilingNoise.image()
	var facing := Basis(Vector3.UP, deg_to_rad(layout.facing_deg))
	var steps: PackedVector3Array = layout.terrace_steps()
	var half: Vector2 = layout.size * 0.5
	var step: float = 1.0 / sqrt(tuning.turf)
	var out: Dictionary[Vector2i, Array] = {}
	for iz: int in int(layout.size.y / step):
		var z: float = -half.y + iz * step
		var centre: float = layout.centre_at(z)
		var reach: float = minf(layout.corridor_half_width(z) + BAND, half.x - 1.0 - absf(centre))
		for ix: int in int(reach * 2.0 / step):
			var xz := Vector2(centre - reach + ix * step, z)
			xz += Vector2(rng.randf(), rng.randf()) * step
			var turn: float = rng.randf() * TAU
			var size: float = rng.randf_range(0.6, 1.5)
			var world: Vector3 = facing * Vector3(xz.x, 0.0, xz.y)
			var at := Vector2(world.x, world.z)
			var wide: float = _noise_at(noise, at / tuning.patch_size)
			var grassy: float = wide * 0.6 + _noise_at(noise, at / 7.3) * 0.4
			if grassy < GRASS_FROM or not SectorVegetation.is_clear(layout, steps, xz):
				continue
			# Short at the edge of a patch, taller towards its middle.
			size *= 1.0 + tuning.turf_tall * smoothstep(GRASS_FROM, GRASS_FROM + 0.14, grassy)
			var spot := Vector3(xz.x, layout.height_at(xz.x, xz.y) - 0.02, xz.y)
			var chunk := Vector2i((xz / CHUNK).floor())
			if not out.has(chunk):
				out[chunk] = []
			out[chunk].append(Transform3D(Basis(Vector3.UP, turn).scaled(Vector3.ONE * size), spot))
	return out


static func _noise_at(noise: Image, uv: Vector2) -> float:
	var side: int = noise.get_width()
	return noise.get_pixel(posmod(int(uv.x * side), side), posmod(int(uv.y * side), side)).r

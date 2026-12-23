class_name SectorAmbience
extends RefCounted
## Brings a built sector to life from its AmbienceTuning (F15): swaps the materials of the
## ground, the path and the plants for the ones with wind and cloud shadows, and adds the
## clouds, the blades in the air and the dust. Runs after SectorBuilder and touches nothing
## it collides with, so walking and fighting stay the same.

const SHADERS: String = "res://resources/shaders/%s.gdshader"
const PLANTS: String = "res://assets/environment/kit/plantas.glb"
const LLAMA: String = "res://assets/environment/kit/llama.glb"
const NOISE_SIZE: int = 256
## The trodden strip is drawn on a ribbon this much wider than the path, on each side.
const PATH_MARGIN: float = 0.9
const PATH_LIFT: float = 0.045
## Share of the stones along the path that stay, and how far they stray from its edge.
const EDGE_KEEP: float = 0.55
const EDGE_STRAY: float = 0.8

static var _noise: ImageTexture


static func apply(
	sector: Node3D, layout: SectorLayout, p: PaletteTuning, tuning: AmbienceTuning
) -> void:
	_ground(sector, p, tuning)
	_path(sector, layout, p, tuning)
	_plants(sector, p, tuning)
	_water(sector, layout, p, tuning)
	_smoke(sector, tuning)
	sector.add_child(_clouds(p, tuning))
	if tuning.motes > 0:
		sector.add_child(WindMotes.create(p, tuning))


## Tiling noise shared by every shader: made once, the same in every run.
static func noise() -> ImageTexture:
	if _noise == null:
		var source := FastNoiseLite.new()
		source.seed = 1438
		source.frequency = 4.0 / NOISE_SIZE
		source.fractal_octaves = 3
		var image: Image = source.get_seamless_image(NOISE_SIZE, NOISE_SIZE)
		image.generate_mipmaps()
		_noise = ImageTexture.create_from_image(image)
	return _noise


static func _shader(shader_name: String, tuning: AmbienceTuning) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADERS % shader_name) as Shader
	mat.set_shader_parameter(&"noise_map", noise())
	mat.set_shader_parameter(&"wind_dir", tuning.wind())
	return mat


static func _lit(shader_name: String, tuning: AmbienceTuning) -> ShaderMaterial:
	var mat: ShaderMaterial = _shader(shader_name, tuning)
	mat.set_shader_parameter(&"cloud_shade", tuning.cloud_shade)
	mat.set_shader_parameter(&"cloud_shadow_size", tuning.cloud_shadow_size)
	mat.set_shader_parameter(&"cloud_drift", tuning.cloud_shadow_speed)
	return mat


static func _ground(sector: Node3D, p: PaletteTuning, tuning: AmbienceTuning) -> void:
	var mat: ShaderMaterial = _lit("ground_natural", tuning)
	mat.set_shader_parameter(&"earth", p.earth)
	mat.set_shader_parameter(&"grass", p.dry_grass.lerp(p.ichu_grass, tuning.golden))
	mat.set_shader_parameter(&"patch_size", tuning.patch_size)
	mat.set_shader_parameter(&"facet", tuning.facet)
	mat.set_shader_parameter(&"grain", tuning.grain)
	for node: Node in sector.get_children():
		if node is MeshInstance3D and String(node.name).begins_with("Ground"):
			(node as MeshInstance3D).material_override = mat


## Trades the strip of the path for a wider ribbon whose edge the shader eats away, and
## scatters the stones that lined it like a kerb.
static func _path(
	sector: Node3D, layout: SectorLayout, p: PaletteTuning, tuning: AmbienceTuning
) -> void:
	var path := sector.get_node(^"Path") as MeshInstance3D
	var half: float = layout.path_width * 0.5
	path.mesh = ribbon(layout, half + PATH_MARGIN, p.earth.darkened(0.12))
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat: ShaderMaterial = _lit("ground_natural", tuning)
	mat.set_shader_parameter(&"is_path", true)
	mat.set_shader_parameter(&"grain", tuning.grain)
	mat.set_shader_parameter(&"ribbon_half", half + PATH_MARGIN)
	mat.set_shader_parameter(&"path_half", half)
	mat.set_shader_parameter(&"edge_wander", tuning.path_wander)
	path.material_override = mat
	var edge := sector.get_node_or_null(^"PathEdge") as MultiMeshInstance3D
	if edge != null:
		_scatter_edge(edge.multimesh, layout)


## The path and the roads as strips `half` m to each side, 1 m long pieces, UV.x across.
## Mitred at the bends, so no wedge opens on the outside.
static func ribbon(layout: SectorLayout, half: float, colour: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line: PackedVector2Array in layout.road_lines():
		var points := PackedVector2Array()
		for i: int in line.size() - 1:
			var pieces: int = maxi(1, int(line[i].distance_to(line[i + 1])))
			for k: int in pieces:
				points.append(line[i].lerp(line[i + 1], float(k) / pieces))
		points.append(line[line.size() - 1])
		var left := PackedVector3Array()
		var right := PackedVector3Array()
		for i: int in points.size():
			var dir: Vector2 = points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
			var side: Vector2 = Vector2(-dir.y, dir.x).normalized() * half
			left.append(_on_ground(layout, points[i] - side))
			right.append(_on_ground(layout, points[i] + side))
		for i: int in points.size() - 1:
			# Pieces that fold over a terrace wall: the stairs cover them.
			if absf(left[i].y - left[i + 1].y) > 0.5 or absf(right[i].y - right[i + 1].y) > 0.5:
				continue
			for corner: Array in [
				[left[i], 0.0],
				[left[i + 1], 0.0],
				[right[i + 1], 1.0],
				[left[i], 0.0],
				[right[i + 1], 1.0],
				[right[i], 1.0],
			]:
				st.set_color(colour)
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(corner[1] as float, 0.0))
				st.add_vertex(corner[0] as Vector3)
	return st.commit()


static func _on_ground(layout: SectorLayout, xz: Vector2) -> Vector3:
	return Vector3(xz.x, layout.height_at(xz.x, xz.y) + PATH_LIFT, xz.y)


static func _scatter_edge(stones: MultiMesh, layout: SectorLayout) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 151
	var kept: Array[Transform3D] = []
	for i: int in stones.instance_count:
		if rng.randf() > EDGE_KEEP:
			continue
		var at: Transform3D = stones.get_instance_transform(i)
		var xz := Vector2(at.origin.x, at.origin.z)
		xz += Vector2.from_angle(rng.randf() * TAU) * rng.randf() * EDGE_STRAY
		at.origin = _on_ground(layout, xz) - Vector3.UP * (PATH_LIFT + 0.05)
		at.basis = at.basis.scaled(Vector3.ONE * rng.randf_range(0.45, 1.5))
		kept.append(at)
	stones.instance_count = kept.size()
	for i: int in kept.size():
		stones.set_instance_transform(i, kept[i])


static func _plants(sector: Node3D, p: PaletteTuning, tuning: AmbienceTuning) -> void:
	var ichu: ShaderMaterial = _plant_material(tuning, SectorVegetation.ICHU_HEIGHT, 1.0)
	var shrub: ShaderMaterial = _plant_material(tuning, SectorVegetation.SHRUB_RADIUS, 0.35)
	# Stiffer than the grass.
	shrub.set_shader_parameter(&"sway", tuning.sway * 0.35)
	var maize: ShaderMaterial = _plant_material(tuning, SectorFields.HEIGHT, 0.6)
	maize.set_shader_parameter(&"sway", tuning.sway * 1.2)
	var meshes: Dictionary[String, ArrayMesh] = {}
	if tuning.blender_plants:
		var scene := load(PLANTS) as PackedScene
		for variant: String in KitGlb.variants(scene):
			meshes[variant] = KitGlb.mesh_from(scene, p, variant)
	for node: Node in sector.get_node(^"Vegetation").get_children():
		var is_ichu: bool = String(node.name).begins_with("Ichu")
		# "Ichu_3_4": the same three variants, alternating by chunk.
		var chunk: PackedStringArray = String(node.name).split("_")
		var v: int = (int(chunk[1]) + int(chunk[2])) % SectorVegetation.VARIANTS
		var mesh: ArrayMesh = meshes.get(("i%d" if is_ichu else "s%d") % v)
		_dress_plants(node as MultiMeshInstance3D, ichu if is_ichu else shrub, mesh)
	for node: Node in sector.find_children("Maize*", "MultiMeshInstance3D", false, false):
		var v: int = int(String(node.name)) % SectorVegetation.VARIANTS
		_dress_plants(node as MultiMeshInstance3D, maize, meshes.get("m%d" % v))


static func _dress_plants(
	plants: MultiMeshInstance3D, material: ShaderMaterial, mesh: ArrayMesh
) -> void:
	plants.material_override = material
	if mesh != null:
		plants.multimesh.mesh = mesh


## Running water over the flat ribbon of each stream: it flows from the first point of the
## stream, uphill, to the last.
static func _water(
	sector: Node3D, layout: SectorLayout, p: PaletteTuning, tuning: AmbienceTuning
) -> void:
	if layout.streams.is_empty():
		return
	var half: float = layout.stream_width * 0.35
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line: PackedVector2Array in layout.streams:
		var along: float = 0.0
		for i: int in line.size() - 1:
			var length: float = line[i].distance_to(line[i + 1])
			var pieces: int = maxi(1, ceili(length / 2.0))
			var side: Vector2 = (line[i + 1] - line[i]).normalized().orthogonal() * half
			for k: int in pieces:
				var strip: Array[Vector3] = []
				for e: int in 2:
					var at: Vector2 = line[i].lerp(line[i + 1], float(k + e) / pieces)
					var y: float = layout.profile_at(at.y) - layout.stream_depth + 0.14
					strip.append(Vector3(at.x - side.x, y, at.y - side.y))
					strip.append(Vector3(at.x + side.x, y, at.y + side.y))
				var v0: float = along + length * k / pieces
				var v1: float = along + length * (k + 1) / pieces
				for corner: int in [0, 1, 3, 0, 3, 2]:
					st.set_normal(Vector3.UP)
					st.set_uv(Vector2(float(corner % 2), v0 if corner < 2 else v1))
					st.add_vertex(strip[corner])
			along += length
	var mat: ShaderMaterial = _shader("water_stream", tuning)
	mat.set_shader_parameter(&"water", p.water)
	mat.set_shader_parameter(&"foam", p.fog_color.lerp(Color.WHITE, 0.4))
	mat.set_shader_parameter(&"width", half * 2.0)
	mat.set_shader_parameter(&"flow", tuning.stream_speed)
	var node := MeshInstance3D.new()
	node.name = "StreamWater"
	node.mesh = st.commit()
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sector.add_child(node)


## A llama of the kit with its own coat (LlamaPen asks for it in levels with ambience).
static func llama(wool: Color, dark: Color, p: PaletteTuning) -> ArrayMesh:
	var paint := func(material: Material) -> Color:
		return dark if material.resource_name == "dark" else wool
	var mesh: ArrayMesh = KitGlb.merged(load(LLAMA) as PackedScene, paint)
	mesh.surface_set_material(0, PaletteMaterials.material_for(p, PaletteMaterials.Role.VERTEX))
	return mesh


static func _plant_material(tuning: AmbienceTuning, height: float, up: float) -> ShaderMaterial:
	var mat: ShaderMaterial = _lit("plant_wind", tuning)
	mat.set_shader_parameter(&"plant_height", height)
	mat.set_shader_parameter(&"up_normal", up)
	mat.set_shader_parameter(&"sway", tuning.sway)
	mat.set_shader_parameter(&"flutter", tuning.flutter)
	mat.set_shader_parameter(&"gust_size", tuning.gust_size)
	mat.set_shader_parameter(&"gust_speed", tuning.gust_speed)
	return mat


## The hearths' smoke leans with the wind.
static func _smoke(sector: Node3D, tuning: AmbienceTuning) -> void:
	for node: Node in sector.find_children("HearthSmoke*", "MeshInstance3D", false, false):
		var smoke := node as MeshInstance3D
		var mat := smoke.material_override as ShaderMaterial
		if mat == null and smoke.mesh != null:
			mat = smoke.mesh.surface_get_material(0) as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter(&"lean", tuning.wind() * tuning.smoke_lean)


static func _clouds(p: PaletteTuning, tuning: AmbienceTuning) -> MeshInstance3D:
	var dome := SphereMesh.new()
	dome.is_hemisphere = true
	dome.radius = 1.0
	dome.height = 1.0
	dome.radial_segments = 24
	dome.rings = 8
	var mat: ShaderMaterial = _shader("cloud_dome", tuning)
	mat.render_priority = Material.RENDER_PRIORITY_MIN
	mat.set_shader_parameter(&"lit", tuning.cloud_lit)
	mat.set_shader_parameter(&"shade", tuning.cloud_shaded)
	mat.set_shader_parameter(&"cover", tuning.cloud_cover)
	mat.set_shader_parameter(&"opacity", tuning.cloud_opacity)
	mat.set_shader_parameter(&"drift", tuning.cloud_drift)
	mat.set_shader_parameter(&"offset", tuning.cloud_offset)
	var sun: Vector3 = PaletteMaterials.sun_direction(p)
	mat.set_shader_parameter(&"sun_dir", Vector2(sun.x, sun.z).normalized())
	var node := MeshInstance3D.new()
	node.name = "Clouds"
	node.mesh = dome
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Drawn around the camera wherever it is: never culled by its place in the sector.
	node.custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
	return node

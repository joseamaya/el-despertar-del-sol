class_name SectorAmbience
extends RefCounted
## Brings a built sector to life from its AmbienceTuning (F15): swaps the materials of the
## ground, the path and the plants for the ones with wind and cloud shadows, and adds the
## clouds, the blades in the air and the dust. Runs after SectorBuilder and touches nothing
## it collides with, so walking and fighting stay the same.

const SHADERS: String = "res://resources/shaders/%s.gdshader"
const PLANTS: String = "res://assets/environment/kit/plantas.glb"
const LLAMA: String = "res://assets/environment/kit/llama.glb"
## The trodden strip is drawn on a ribbon this much wider than the path, on each side.
const PATH_MARGIN: float = 0.9
## Share of the stones along the path that stay, and how far they stray from its edge.
const EDGE_KEEP: float = 0.55
const EDGE_STRAY: float = 0.8
const SUN_LEAN: float = 0.35


static func apply(
	sector: Node3D, layout: SectorLayout, p: PaletteTuning, tuning: AmbienceTuning
) -> void:
	var ground: ShaderMaterial = _ground(sector, layout.wild, p, tuning)
	_path(sector, layout, p, tuning)
	_plants(sector, p, tuning)
	if tuning.turf > 0.0:
		var blades: ShaderMaterial = _plant_material(tuning, SectorTurf.HEIGHT, 1.0)
		blades.set_shader_parameter(&"dye", tuning.turf_gold)
		blades.set_shader_parameter(&"dye_color", grass_color(p, tuning).lerp(p.ichu_grass, 0.7))
		if tuning.grass_cards:
			blades = _card_material(p, tuning, GrassCards.Kind.TURF)
		SectorTurf.plant(sector, layout, p, tuning, blades)
	if tuning.contact > 0.0:
		SectorContact.shade(ground, layout, tuning.contact)
		var straw: ShaderMaterial = _card_material(p, tuning, GrassCards.Kind.TURF)
		straw.set_shader_parameter(&"green", p.ichu.darkened(0.25))
		straw.set_shader_parameter(&"straw", p.ichu.lightened(0.05))
		straw.set_shader_parameter(&"sway", tuning.sway * 0.08)
		straw.set_shader_parameter(&"far_blend", 0.0)
		straw.set_shader_parameter(&"on_roof", 1.0)
		SectorContact.plant(sector, layout, _card_material(p, tuning, GrassCards.Kind.TURF), straw)
	_water(sector, layout, p, tuning)
	_smoke(sector, p, tuning)
	sector.add_child(_clouds(p, tuning))
	if tuning.motes > 0:
		sector.add_child(WindMotes.create(p, tuning))


static func _shader(shader_name: String, tuning: AmbienceTuning) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(SHADERS % shader_name) as Shader
	mat.set_shader_parameter(&"noise_map", TilingNoise.texture())
	mat.set_shader_parameter(&"wind_dir", tuning.wind())
	return mat


static func _lit(shader_name: String, tuning: AmbienceTuning) -> ShaderMaterial:
	var mat: ShaderMaterial = _shader(shader_name, tuning)
	mat.set_shader_parameter(&"cloud_shade", tuning.cloud_shade)
	mat.set_shader_parameter(&"cloud_shadow_size", tuning.cloud_shadow_size)
	mat.set_shader_parameter(&"cloud_drift", tuning.cloud_shadow_speed)
	return mat


static func _ground(
	sector: Node3D, wild: bool, p: PaletteTuning, tuning: AmbienceTuning
) -> ShaderMaterial:
	var mat: ShaderMaterial = _lit("ground_natural", tuning)
	mat.set_shader_parameter(&"earth", p.earth)
	mat.set_shader_parameter(&"grass", grass_color(p, tuning))
	mat.set_shader_parameter(&"soil_banks", tuning.soil_banks)
	mat.set_shader_parameter(&"far_tussocks", tuning.far_tussocks)
	mat.set_shader_parameter(&"tussock", p.ichu_grass)
	mat.set_shader_parameter(&"patch_size", tuning.patch_size)
	mat.set_shader_parameter(&"edge_on_face", 1.0 if wild else 0.0)
	mat.set_shader_parameter(&"stone", p.stone_light.lerp(p.stone_dark, 0.45))
	mat.set_shader_parameter(&"surfaces", SurfaceKind.surfaces(tuning.photo_surfaces))
	for node: Node in sector.get_children():
		if node is MeshInstance3D and String(node.name).begins_with("Ground"):
			(node as MeshInstance3D).material_override = mat
	return mat


## The dry grass of the ground.
static func grass_color(p: PaletteTuning, tuning: AmbienceTuning) -> Color:
	return p.dry_grass.lerp(p.ichu_grass, tuning.golden)


## Trades the strip of the path for a wider ribbon whose edge the shader eats away, and
## scatters the stones that lined it like a kerb.
static func _path(
	sector: Node3D, layout: SectorLayout, p: PaletteTuning, tuning: AmbienceTuning
) -> void:
	var path := sector.get_node(^"Path") as MeshInstance3D
	var half: float = layout.path_width * 0.5
	path.mesh = AmbienceRibbons.path(
		layout, half + PATH_MARGIN, p.earth.lerp(p.dry_grass, 0.25).darkened(0.12)
	)
	path.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat: ShaderMaterial = _lit("path_natural", tuning)
	mat.set_shader_parameter(&"surfaces", SurfaceKind.surfaces(tuning.photo_surfaces))
	mat.set_shader_parameter(&"ribbon_half", half + PATH_MARGIN)
	mat.set_shader_parameter(&"path_half", half)
	mat.set_shader_parameter(&"edge_wander", tuning.path_wander)
	path.material_override = mat
	var edge := sector.get_node_or_null(^"PathEdge") as MultiMeshInstance3D
	if edge != null:
		_scatter_edge(edge.multimesh, layout)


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
		at.origin = Vector3(xz.x, layout.height_at(xz.x, xz.y) - 0.05, xz.y)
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
	var ground: Color = grass_color(p, tuning)
	for mat: ShaderMaterial in [ichu, shrub]:
		mat.set_shader_parameter(&"far_blend", tuning.far_blend)
		mat.set_shader_parameter(&"ground_tint", ground)
	# A blade lets a low sun through: lit a little from its side, not only from above.
	var sun: Vector3 = PaletteMaterials.sun_direction(p)
	ichu.set_shader_parameter(&"sun_lean", Vector3(sun.x, 0.0, sun.z).normalized() * SUN_LEAN)
	if tuning.grass_cards:
		ichu = _card_material(p, tuning, GrassCards.Kind.ICHU)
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
		if is_ichu and tuning.grass_cards:
			mesh = GrassCards.mesh(GrassCards.Kind.ICHU, v)
		_dress_plants(node as MultiMeshInstance3D, ichu if is_ichu else shrub, mesh)
	SectorWild.dress_trees(sector, _plant_material(tuning, SectorWild.TREE_HEIGHT, 1.0), sun)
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
	var mat: ShaderMaterial = _shader("water_stream", tuning)
	mat.set_shader_parameter(&"water", p.water)
	if layout.wild:
		mat.set_shader_parameter(&"streaks", 0.25)
		mat.set_shader_parameter(&"grain", 1.4)
	mat.set_shader_parameter(&"foam", p.fog_color.lerp(Color.WHITE, 0.4))
	mat.set_shader_parameter(&"width", half * 2.0)
	mat.set_shader_parameter(&"flow", tuning.stream_speed)
	var node := MeshInstance3D.new()
	node.name = "StreamWater"
	node.mesh = AmbienceRibbons.water(layout, half)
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


## The grass on cards: between the green of the shrubs and the straw of the ichu.
static func _card_material(
	p: PaletteTuning, tuning: AmbienceTuning, kind: GrassCards.Kind
) -> ShaderMaterial:
	var mat: ShaderMaterial = _lit("grass_cards", tuning)
	var turf: bool = kind == GrassCards.Kind.TURF
	mat.set_shader_parameter(&"clumps", load(GrassCards.SHEET))
	mat.set_shader_parameter(&"green", p.dry_grass.lerp(p.shrub, 0.6))
	mat.set_shader_parameter(&"straw", p.ichu_grass)
	mat.set_shader_parameter(&"plant_height", GrassCards.SIZE[kind].y)
	mat.set_shader_parameter(&"sway", tuning.sway * (0.4 if turf else 1.0))
	mat.set_shader_parameter(&"flutter", tuning.flutter * (0.5 if turf else 1.0))
	mat.set_shader_parameter(&"gust_size", tuning.gust_size)
	mat.set_shader_parameter(&"gust_speed", tuning.gust_speed)
	mat.set_shader_parameter(&"far_blend", 1.0 if turf else tuning.far_blend)
	mat.set_shader_parameter(&"ground_tint", grass_color(p, tuning))
	var sun: Vector3 = PaletteMaterials.sun_direction(p)
	mat.set_shader_parameter(&"sun_dir", sun)
	mat.set_shader_parameter(&"sun_lean", Vector3(sun.x, 0.0, sun.z).normalized() * SUN_LEAN)
	mat.set_shader_parameter(&"glow", p.sun_color)
	return mat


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
static func _smoke(sector: Node3D, p: PaletteTuning, tuning: AmbienceTuning) -> void:
	for node: Node in sector.find_children("HearthSmoke*", "MeshInstance3D", false, false):
		var smoke := node as MeshInstance3D
		SmokeColumn.light(smoke, p)
		(smoke.material_override as ShaderMaterial).set_shader_parameter(
			&"lean", tuning.wind() * tuning.smoke_lean
		)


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

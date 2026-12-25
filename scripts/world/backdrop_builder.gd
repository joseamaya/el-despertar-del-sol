class_name BackdropBuilder
extends RefCounted
## Builds what lies beyond a sector (F3 task 6) from a BackdropLayout: the valley with
## field plots, the town as a few merged meshes, the apus and the smoke columns. All far
## geometry skips fog and shadows; the haze is baked into its colours, so it stays cheap
## and readable on the Mobile renderer.

const GROUND_SHADER: String = "res://resources/shaders/far_ground.gdshader"
const HOUSE_SIZE: Vector3 = Vector3(5.0, 2.4, 3.8)
## How far below the sector's ground the backdrop hides under it (m).
const SINK: float = 25.0
## The apus' colour already carries the air: their relief fades less than the ground's.
const APU_HAZE: float = 0.3
## Share of the air's colour at the foot of an apu and at its summit.
const APU_AIR: Vector2 = Vector2(0.72, 0.18)
## The highest apus keep snow, from this share of their height up.
const SNOW_FROM: float = 900.0
const SNOW_LINE: float = 0.62
## The smoke thins out towards its top: how much taller it is drawn than it reads.
const FAR_SMOKE: float = 1.5


## Builds the backdrop under a new Node3D named "Backdrop", in the sector's local frame.
## `eye` is the point the haze is measured from (the lookout).
static func build(
	b: BackdropLayout, layout: SectorLayout, p: PaletteTuning, eye: Vector3
) -> Node3D:
	var root := Node3D.new()
	root.name = "Backdrop"
	var relief: Array[MeshInstance3D] = [_build_valley(root, b, layout, p, eye)]
	var houses: PackedVector3Array = _build_town(root, b, layout, p, eye)
	relief.append_array(_build_apus(root, b, layout, p))
	_build_smoke(root, b, layout, p)
	# The sun in the sector's local frame, for the shading baked into far colours.
	var facing := Basis(Vector3.UP, deg_to_rad(layout.facing_deg))
	var to_sun: Vector3 = facing.inverse() * PaletteMaterials.sun_direction(p)
	for node: Node in root.get_children():
		var mi := node as MeshInstance3D
		if mi != null and mi.mesh is ArrayMesh and not String(node.name).begins_with("Smoke"):
			bake_sun(
				mi.mesh as ArrayMesh,
				mi.basis.inverse() * to_sun,
				b.sun_shading,
				b.far_brightness * p.far_light
			)
	for node: MeshInstance3D in relief:
		(node.material_override as ShaderMaterial).set_shader_parameter(
			&"to_sun", (node.basis.inverse() * to_sun).normalized()
		)
	# After the baking: lights and fires keep their own colour.
	_build_lights(root, b, houses)
	_build_fires(root, b, layout)
	return root


## Bakes a simple sun shading into the vertex colours of a far mesh (drawn unshaded):
## faces towards the sun keep their colour, faces away darken by up to `strength`.
static func bake_sun(
	mesh: ArrayMesh, to_sun: Vector3, strength: float, brightness: float = 1.0
) -> void:
	var arrays: Array = mesh.surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var light: Vector3 = to_sun.normalized()
	for i: int in colours.size():
		var lit: float = clampf(normals[i].normalized().dot(light) * 0.5 + 0.5, 0.0, 1.0)
		var c: Color = colours[i].darkened(strength * (1.0 - lit))
		colours[i] = Color(c.r * brightness, c.g * brightness, c.b * brightness, c.a)
	arrays[Mesh.ARRAY_COLOR] = colours
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


## Where the way down to the valley starts: the layout's own place, or the sector's lower
## edge if that comes first. Past the edge of a short sector the ground sank 25 m and rose
## again: a bank as smooth as a wall (F15).
static func slope_start(b: BackdropLayout, layout: SectorLayout) -> float:
	return minf(b.slope_start_z, layout.size.y * 0.5)


## Ground height of the backdrop: under the sector it hides below the sector's ground;
## below the sector it slides from the sector's edge down to the valley.
static func height_at(b: BackdropLayout, layout: SectorLayout, x: float, z: float) -> float:
	var half: Vector2 = layout.size * 0.5
	# Under the sector: well below its ground, so the coarse cells never poke through.
	var start: float = slope_start(b, layout)
	if absf(x) <= half.x and z < start and z > -half.y:
		return layout.height_at(x, z) - SINK
	# To the sides both grounds slide into the valley, so no step is left along the slope's
	# foot, far out: it cut a notch in the horizon.
	var valley: float = b.valley_at(x, z)
	var aside: float = smoothstep(half.x, half.x + b.slope_end_z - b.slope_start_z, absf(x))
	if z >= start:
		var t: float = maxf(smoothstep(start, b.slope_end_z, z), aside)
		var edge: float = layout.height_at(clampf(x, -half.x, half.x), start)
		return lerpf(edge, valley, t)
	var beside: float = layout.height_at(clampf(x, -half.x, half.x), clampf(z, -half.y, half.y))
	return maxf(valley, lerpf(beside - SINK, valley, aside))


## Colour after the haze between `eye` and `at`.
static func hazed(
	b: BackdropLayout, p: PaletteTuning, colour: Color, eye: Vector3, at: Vector3
) -> Color:
	var t: float = 1.0 - exp(-eye.distance_to(at) * b.haze)
	return colour.lerp(p.fog_color, t)


static func _build_valley(
	root: Node3D, b: BackdropLayout, layout: SectorLayout, p: PaletteTuning, eye: Vector3
) -> MeshInstance3D:
	var node := _far_mesh(root, "Valley", BackdropGround.mesh(b, layout, p, eye), p)
	node.material_override = _relief_material(b, p)
	return node


## The ground and the apus: gullies, plots and snow over their baked colours.
static func _relief_material(b: BackdropLayout, p: PaletteTuning) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = load(GROUND_SHADER) as Shader
	mat.set_shader_parameter(&"surfaces", SurfaceKind.surfaces())
	mat.set_shader_parameter(&"noise_map", TilingNoise.texture())
	mat.set_shader_parameter(&"field_a", BackdropGround.field_green(p))
	mat.set_shader_parameter(&"field_b", p.field_ochre)
	mat.set_shader_parameter(&"haze", b.haze)
	mat.set_shader_parameter(&"hills_span", BackdropLayout.RELIEF_SPAN)
	return mat


## The town: houses grouped in neighbourhoods, one merged mesh per neighbourhood.
## Returns where each house stands.
static func _build_town(
	root: Node3D, b: BackdropLayout, layout: SectorLayout, p: PaletteTuning, eye: Vector3
) -> PackedVector3Array:
	var placed := PackedVector3Array()
	var rng := RandomNumberGenerator.new()
	rng.seed = b.seed
	var per: int = maxi(1, b.houses / b.neighbourhoods)
	var house: ArrayMesh = _house_impostor(p, b.roof_light)
	if b.town_layout != null:
		return _build_walked_town(root, b, p, eye, house)
	for n: int in b.neighbourhoods:
		var angle: float = TAU * n / b.neighbourhoods + rng.randf_range(-0.3, 0.3)
		var dist: float = rng.randf_range(0.15, 0.75) * b.town_radius if n > 0 else 0.0
		var centre: Vector2 = b.town_centre + Vector2(cos(angle), sin(angle)) * dist
		var street: float = rng.randf() * PI
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i: int in per:
			# Houses in rows along a street direction, with gaps: a modest town, not a grid.
			var row: int = i % 8
			var col: int = i / 8
			var local := (
				Vector2(row * 9.0 - 32.0, col * 12.0 - 24.0)
				+ Vector2(rng.randf_range(-2, 2), rng.randf_range(-2, 2))
			)
			var xz: Vector2 = centre + local.rotated(street)
			var at := Vector3(xz.x, height_at(b, layout, xz.x, xz.y), xz.y)
			var basis := Basis(Vector3.UP, -street + (PI * 0.5 if rng.randf() < 0.3 else 0.0))
			st.append_from(house, 0, Transform3D(basis, at))
			placed.append(at)
		var mesh: ArrayMesh = st.commit()
		_tint_by_distance(mesh, b, p, eye)
		_far_mesh(root, "Town%d" % n, mesh, p)
	return placed


## The town of the prologue and what lies round it, each neighbourhood a slice of it.
static func _build_walked_town(
	root: Node3D, b: BackdropLayout, p: PaletteTuning, eye: Vector3, house: ArrayMesh
) -> PackedVector3Array:
	var reach := Vector2.ONE * b.town_radius
	var area := Rect2(b.town_centre - reach, reach * 2.0)
	for at: Vector2 in b.way_up:
		area = area.expand(at)
	var valley := root.get_node(^"Valley") as MeshInstance3D
	var ground := BackdropTown.Ground.new(valley.mesh as ArrayMesh, area.grow(40.0))
	var core: Array = BackdropTown.core(b, ground, house, p)
	for i: int in 2:
		_tint_by_distance(core[i] as ArrayMesh, b, p, eye)
		_far_mesh(root, ["CoreHouses", "CoreGround"][i], core[i] as ArrayMesh, p)
	var placed := PackedVector3Array()
	var spots: PackedVector3Array = BackdropTown.scatter(b, b.houses)
	var tools: Array[SurfaceTool] = []
	for n: int in b.neighbourhoods:
		tools.append(LowPolyMesh.begin())
	for spot: Vector3 in spots:
		var xz := Vector2(spot.x, spot.y)
		var at := Vector3(xz.x, ground.at(xz, b.floor_height) - 0.1, xz.y)
		var turn: float = fposmod((xz - b.town_centre).angle(), TAU) / TAU
		var n: int = mini(int(turn * b.neighbourhoods), b.neighbourhoods - 1)
		tools[n].append_from(house, 0, Transform3D(Basis(Vector3.UP, deg_to_rad(spot.z)), at))
		placed.append(at)
	for n: int in b.neighbourhoods:
		var mesh: ArrayMesh = LowPolyMesh.end(tools[n])
		_tint_by_distance(mesh, b, p, eye)
		_far_mesh(root, "Town%d" % n, mesh, p)
	return placed


## The lights of the town at night: one glowing box at `lit_houses` of the houses, all in
## one mesh. No light sources: the glow does it.
static func _build_lights(root: Node3D, b: BackdropLayout, houses: PackedVector3Array) -> void:
	if b.lit_houses <= 0 or houses.is_empty():
		return
	var order: Array[int] = []
	for i: int in houses.size():
		order.append(i)
	var rng := RandomNumberGenerator.new()
	rng.seed = b.seed + 7
	for i: int in range(order.size() - 1, 0, -1):
		var j: int = rng.randi_range(0, i)
		var swap: int = order[i]
		order[i] = order[j]
		order[j] = swap
	var cube := BoxMesh.new()
	cube.size = Vector3.ONE * b.light_size
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k: int in mini(b.lit_houses, order.size()):
		var at: Vector3 = houses[order[k]] + Vector3.UP * b.light_size * 0.5
		st.append_from(cube, 0, Transform3D(Basis.IDENTITY, at))
	_glow_mesh(root, "TownLights", st.commit(), b.light_color, b.light_energy)


## Camp fires on the hills: glowing balls on the backdrop's ground.
static func _build_fires(root: Node3D, b: BackdropLayout, layout: SectorLayout) -> void:
	if b.fires.is_empty():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f: Vector3 in b.fires:
		var ball := SphereMesh.new()
		ball.radius = f.z * 0.5
		ball.height = f.z
		ball.radial_segments = 8
		ball.rings = 4
		var at := Vector3(f.x, height_at(b, layout, f.x, f.y) + f.z * 0.5, f.y)
		st.append_from(ball, 0, Transform3D(Basis.IDENTITY, at))
	_glow_mesh(root, "Fires", st.commit(), b.fire_color, b.fire_energy)


static func _glow_mesh(
	root: Node3D, node_name: String, mesh: ArrayMesh, colour: Color, energy: float
) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	mat.emission_enabled = true
	mat.emission = colour
	mat.emission_energy_multiplier = energy
	mat.disable_fog = true
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)


## A tiny house seen from afar: adobe box and an ichu roof, about 20 triangles.
static func _house_impostor(p: PaletteTuning, roof_light: float) -> ArrayMesh:
	var st := LowPolyMesh.begin()
	var rng := RandomNumberGenerator.new()
	LowPolyMesh.add_box(st, Vector3(0, HOUSE_SIZE.y * 0.5, 0), HOUSE_SIZE, p.adobe, rng, 0.0)
	var hx: float = HOUSE_SIZE.x * 0.5 + 0.3
	var hz: float = HOUSE_SIZE.z * 0.5 + 0.3
	var y: float = HOUSE_SIZE.y
	var ridge: float = y + 1.6
	for sgn: float in [-1.0, 1.0]:
		LowPolyMesh.add_quad(
			st,
			Vector3(-hx, y, sgn * hz),
			Vector3(hx, y, sgn * hz),
			Vector3(hx, ridge, 0),
			Vector3(-hx, ridge, 0),
			p.ichu.lightened(roof_light),
			Vector3(0, 0.6, sgn)
		)
		LowPolyMesh.add_tri(
			st,
			Vector3(sgn * hx, y, -hz),
			Vector3(sgn * hx, y, hz),
			Vector3(sgn * hx, ridge, 0),
			p.adobe,
			Vector3(sgn, 0, 0)
		)
	return LowPolyMesh.end(st)


## Rewrites the vertex colours of a merged mesh with the haze for its distance.
static func _tint_by_distance(
	mesh: ArrayMesh, b: BackdropLayout, p: PaletteTuning, eye: Vector3
) -> void:
	var arrays: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colours: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	for i: int in verts.size():
		colours[i] = hazed(b, p, colours[i], eye, verts[i])
	arrays[Mesh.ARRAY_COLOR] = colours
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)


static func _build_apus(
	root: Node3D, b: BackdropLayout, layout: SectorLayout, p: PaletteTuning
) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	var i: int = 0
	for a: Vector4 in b.apus:
		var dir := Vector3(sin(deg_to_rad(a.x)), 0, -cos(deg_to_rad(a.x)))
		var at: Vector3 = dir * a.y + Vector3(0, b.floor_height + b.hills_max * 0.5, 0)
		# The palette's mountain colour already carries the atmosphere: no extra haze.
		var colour: Color = p.mountain
		var mesh: ArrayMesh = (
			BlenderKit.mountain(b.seed + i, p)
			if layout.target_art
			else LowPolyTerrain.mountain(b.seed + i, colour)
		)
		var node := _far_mesh(root, "Apu%d" % i, mesh, p)
		node.position = at
		# Turned each its own way: three pieces make ten different silhouettes.
		node.basis = Basis(Vector3.UP, i * 2.4).scaled_local(Vector3(a.z, a.w, a.z))
		var mat: ShaderMaterial = _relief_material(b, p)
		mat.set_shader_parameter(&"hills_span", 1.4)
		mat.set_shader_parameter(&"scrub_span", 0.45)
		mat.set_shader_parameter(&"haze", b.haze * APU_HAZE)
		mat.set_shader_parameter(&"snow_line", SNOW_LINE if a.w >= SNOW_FROM else 2.0)
		mat.set_shader_parameter(
			&"snow", p.mountain.lerp(p.fog_color.lightened(0.5), 0.75) * p.far_light
		)
		mat.set_shader_parameter(&"air", p.sky_horizon.lerp(p.fog_color, 0.5) * p.far_light)
		mat.set_shader_parameter(&"air_share", APU_AIR)
		node.material_override = mat
		out.append(node)
		i += 1
	return out


static func _build_smoke(
	root: Node3D, b: BackdropLayout, layout: SectorLayout, p: PaletteTuning
) -> void:
	var i: int = 0
	for s: Vector3 in b.smoke:
		# Dark and thick: it has to be read against the hills from the town.
		var height: float = s.z * FAR_SMOKE
		var node := smoke_column(height, p.smoke.darkened(0.35), float(i) * 3.7, 0.02, 1.0)
		node.name = "Smoke%d" % i
		SmokeColumn.light(node, p, 0.3)
		node.position = Vector3(s.x, height_at(b, layout, s.x, s.y) + height * 0.5, s.y)
		root.add_child(node)
		i += 1


## A smoke column `height` metres tall, centred on its origin (place it at base + half
## the height). Also used small for the offering at the huaca (F4 task 6).
static func smoke_column(
	height: float, colour: Color, seed: float, rise_speed: float = 0.03, opacity: float = 0.6
) -> MeshInstance3D:
	return SmokeColumn.create(height, colour, seed, rise_speed, opacity)


static func _far_mesh(
	root: Node3D, node_name: String, mesh: ArrayMesh, p: PaletteTuning
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = node_name
	node.mesh = mesh
	node.material_override = PaletteMaterials.material_for(p, PaletteMaterials.Role.FAR)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(node)
	return node

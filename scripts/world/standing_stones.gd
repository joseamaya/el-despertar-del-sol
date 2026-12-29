class_name StandingStones
extends RefCounted
## The boulders on end above the huaca of Carmenca (F15). They are part of the slope, there
## before and after the vision; and each carries a second shape, a warrior of the same stone,
## that only the fog of StoneVision brings out (`manifest`).

const PIECE: String = "res://assets/environment/kit/piedras_huaca.glb"
const VARIANTS: int = 3
## The height the stones were modelled at.
const HEIGHT: float = 2.1
const SHAPE: StringName = &"guerrero"
const PROPERTY: NodePath = ^"blend_shapes/guerrero"

static var _cache: Dictionary[String, ArrayMesh] = {}


## Stands every stone of the layout, facing its huaca, each with its collider.
static func build(root: Node3D, layout: SectorLayout, palette: PaletteTuning) -> void:
	for i: int in layout.standing_stones.size():
		var s: Vector3 = layout.standing_stones[i]
		var node := MeshInstance3D.new()
		node.name = "StandingStone%d" % i
		node.mesh = mesh(i % VARIANTS, palette)
		node.material_override = PaletteMaterials.material_for(
			palette, PaletteMaterials.Role.VERTEX
		)
		node.position = Vector3(s.x, layout.height_at(s.x, s.y), s.y)
		var to: Vector2 = layout.huaca - Vector2(s.x, s.y)
		node.rotation.y = atan2(to.x, to.y)
		node.scale = Vector3.ONE * s.z / HEIGHT
		root.add_child(node)
		var body := SectorBuilder.static_body(root, "StandingStoneBody%d" % i)
		body.position = node.position + Vector3.UP * s.z * 0.5
		var cylinder := CylinderShape3D.new()
		cylinder.radius = 0.6 * s.z / HEIGHT
		cylinder.height = s.z
		var col := CollisionShape3D.new()
		col.shape = cylinder
		body.add_child(col)


## The stones standing in `sector`, in the layout's order.
static func of(sector: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	for node: Node in sector.find_children("StandingStone*", "MeshInstance3D", false, false):
		out.append(node as MeshInstance3D)
	return out


## How much of the warrior shows in a stone: 0, a boulder; 1, all of him.
static func manifest(stone: MeshInstance3D, share: float) -> void:
	stone.set_indexed(PROPERTY, share)


static func shown(stone: MeshInstance3D) -> float:
	return stone.get_indexed(PROPERTY) as float


## A stone with its two shapes, painted from the palette. Shared: do not modify it.
static func mesh(variant: int, palette: PaletteTuning) -> ArrayMesh:
	var key: String = "%d/%d" % [palette.get_instance_id(), variant]
	if _cache.has(key):
		return _cache[key]
	var scene: Node = (load(PIECE) as PackedScene).instantiate()
	var source := (scene.get_node("g%d" % variant) as MeshInstance3D).mesh as ArrayMesh
	var arrays: Array = source.surface_get_arrays(0)
	var painted: Array = []
	painted.resize(Mesh.ARRAY_MAX)
	for kind: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_INDEX]:
		painted[kind] = arrays[kind]
	var colours := PackedColorArray()
	colours.resize((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size())
	colours.fill(KitGlb.color_for(source.surface_get_material(0), palette))
	painted[Mesh.ARRAY_COLOR] = colours
	var out := ArrayMesh.new()
	out.blend_shape_mode = source.blend_shape_mode
	out.add_blend_shape(SHAPE)
	var warrior: Array = []
	warrior.resize(Mesh.ARRAY_MAX)
	var shaped: Array = source.surface_get_blend_shape_arrays(0)[0]
	for kind: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL]:
		warrior[kind] = shaped[kind]
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, painted, [warrior])
	scene.free()
	_cache[key] = out
	return out

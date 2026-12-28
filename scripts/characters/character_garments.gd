class_name CharacterGarments
extends RefCounted
## Turns a UAL mannequin into a person made in Blender (docs/fases/F15-personajes.md): their
## own skin, clothes and hair hang from its skeleton and the mannequin's mesh is hidden. The
## person's .glb carries the UAL1 armature (imported with the same bone map), so its skin
## binds name the mannequin's bones and all the animations move them. Three meshes, each of
## one surface: skin, clothes and hair; the GarmentLook gives them their colours.

const SKELETON: String = "GeneralSkeleton"
const BODY: String = "Mannequin"
## The clothes' node; those of the skin and the hair.
const NODE: String = "Garments"
const SKIN_NODE: String = "Skin"
const HAIR_NODE: String = "Hair"
const SHAPER: String = "TrunkShaper"
const BLINKER: String = "Blinker"
## The meshes in a person's .glb, and the node each one becomes.
const MESHES: Dictionary[String, String] = {
	"Body": SKIN_NODE,
	"Garments": NODE,
	"Hair": HAIR_NODE,
}
## The dye of the band painted across the eyes, for those who wear it.
const PAINT: StringName = &"paint_band"
## And that of the lines on their cheeks.
const CHEEKS: StringName = &"paint_cheek"
## Colour of a part whose dye is not in the look: impossible to miss.
const MISSING: Color = Color.MAGENTA
## The simpler meshes made on import merge the woven figures: they wait until those are small.
const LOD_BIAS: float = 2.0
## How many dyes each shader takes.
const DYES: Dictionary[String, int] = {NODE: 24, HAIR_NODE: 2}

const WOOL: Shader = preload("res://resources/shaders/person_wool.gdshader")
const SKIN: Shader = preload("res://resources/shaders/person_skin.gdshader")
const HAIR: Shader = preload("res://resources/shaders/person_hair.gdshader")
const WEAVE: Texture2D = preload("res://assets/characters/people/weave.png")
const LOCKS: Texture2D = preload("res://assets/characters/people/hair.png")
const TUFTS: Texture2D = preload("res://assets/characters/people/tufts.png")

## Built once per look (saved ones: their paths name them) and shared by all who wear it.
static var _materials: Dictionary[String, ShaderMaterial] = {}
## How much the open air shows on everyone in the level (AmbienceTuning.people_wear).
static var _wear: float = 0.0


## Wears the clothes, the skin and the hair of everyone, dressed already or later. The
## materials outlive the level, so every level sets it.
static func wear(amount: float) -> void:
	_wear = amount
	for mat: ShaderMaterial in _materials.values():
		mat.set_shader_parameter(&"wear", amount)


## Dresses `model` as the person in `clothes`; dressing again replaces them. If the look has a
## body, shapes the trunk. Returns the clothes' MeshInstance3D.
static func apply(model: Node3D, clothes: PackedScene, look: GarmentLook) -> MeshInstance3D:
	var skeleton := model.find_child(SKELETON, true, false) as Skeleton3D
	assert(skeleton != null, "CharacterGarments: no skeleton in %s." % model.name)
	undress(skeleton)
	if look.body != null:
		var shaper := TrunkShaper.new()
		shaper.name = SHAPER
		shaper.shape = look.body
		skeleton.add_child(shaper)
	var body := skeleton.find_child(BODY, false, false) as MeshInstance3D
	if body != null:
		body.visible = false
	var root: Node = clothes.instantiate()
	var garments: MeshInstance3D
	for part: String in MESHES:
		var source := root.find_child(part, true, false) as MeshInstance3D
		assert(source != null, "%s has no %s." % [clothes.resource_path, part])
		var node := MeshInstance3D.new()
		node.name = MESHES[part]
		node.mesh = source.mesh
		node.material_override = _material(source, node.name, clothes, look)
		if part == NODE:
			node.lod_bias = LOD_BIAS
		skeleton.add_child(node)
		node.skin = source.skin
		node.skeleton = node.get_path_to(skeleton)
		if part == NODE:
			garments = node
		elif node.name == SKIN_NODE:
			var blinker: Blinker = Blinker.create(node)
			if blinker != null:
				blinker.name = BLINKER
				skeleton.add_child(blinker)
	root.free()
	return garments


## Takes off what `apply` put on, if anything, and shows the mannequin again.
static func undress(skeleton: Skeleton3D) -> void:
	for old_name: String in MESHES.values() + [SHAPER, BLINKER]:
		var old: Node = skeleton.get_node_or_null(old_name)
		if old != null:
			skeleton.remove_child(old)
			old.queue_free()
	var body := skeleton.find_child(BODY, false, false) as MeshInstance3D
	if body != null:
		body.visible = true


## The names of the dyes of a mesh of a person's .glb, in the order its vertices count them.
static func dyes_of(source: MeshInstance3D) -> PackedStringArray:
	var extras: Dictionary = source.get_meta(&"extras", {})
	return String(extras.get("dyes", "")).split(",", false)


## The look's colours for `names`, MISSING where it has none, filled up to `count`.
static func colours_for(
	names: PackedStringArray, look: GarmentLook, count: int
) -> PackedColorArray:
	assert(names.size() <= count, "More dyes than the shader takes.")
	var out := PackedColorArray()
	for dye: String in names:
		out.append(look.colors.get(StringName(dye), MISSING) as Color)
	while out.size() < count:
		out.append(MISSING)
	return out


static func _material(
	source: MeshInstance3D, node: String, clothes: PackedScene, look: GarmentLook
) -> ShaderMaterial:
	var key: String = "%s|%s|%s" % [clothes.resource_path, look.resource_path, node]
	var saved: bool = not clothes.resource_path.is_empty() and not look.resource_path.is_empty()
	if saved and _materials.has(key):
		return _materials[key]
	var out := ShaderMaterial.new()
	match node:
		SKIN_NODE:
			out.shader = SKIN
			out.set_shader_parameter(&"detail", look.skin_texture)
			out.set_shader_parameter(&"grain", TilingNoise.texture())
			out.set_shader_parameter(&"tone", look.skin)
			out.set_shader_parameter(&"paint", look.colors.get(PAINT, Color.TRANSPARENT))
			out.set_shader_parameter(&"cheeks", look.colors.get(CHEEKS, Color.TRANSPARENT))
		HAIR_NODE:
			out.shader = HAIR
			out.set_shader_parameter(&"locks", LOCKS)
			out.set_shader_parameter(&"tufts", TUFTS)
		_:
			out.shader = WOOL
			out.set_shader_parameter(&"weave", WEAVE)
	out.set_shader_parameter(&"wear", _wear)
	if DYES.has(node):
		out.set_shader_parameter(&"dyes", colours_for(dyes_of(source), look, DYES[node]))
	if saved:
		_materials[key] = out
	return out

class_name SurfaceKind
extends RefCounted
## What each part of the scenery is made of (docs/fases/F15-realismo.md). The pieces are
## merged in meshes of one material, so the vertex colour says it: its alpha, which nothing
## else uses, names the layer of the surface array that gives the relief and the tone. The
## colour is still the palette's.

enum Kind { PLAIN, STONE, THATCH, ADOBE, EARTH, GRASS, ROCK, PATH, HILLS, FIELDS, CLOTH }

const ARRAY: String = "res://assets/environment/materials/surfaces.png"
## The same layers with the ground and the rock photographed (DECISIONS/0030).
const PHOTO_ARRAY: String = "res://assets/environment/materials/surfaces_photo.png"
## CLOTH is not in the array: it is the weave of people's clothes.
const WEAVE: String = "res://assets/characters/people/weave.png"
const SHADER: String = "res://resources/shaders/scenery.gdshader"
## Between the alpha of a kind and the next.
const STEP: float = 0.1
## What each colour of the palette paints.
const OF_FIELD: Dictionary[String, Kind] = {
	"stone_light": Kind.STONE,
	"stone_dark": Kind.STONE,
	"huaca_stone": Kind.STONE,
	"ichu": Kind.THATCH,
	"adobe": Kind.ADOBE,
	"earth": Kind.EARTH,
	"dry_grass": Kind.GRASS,
}

static var _material: ShaderMaterial
static var _tagged: Dictionary[int, PaletteTuning] = {}


## `colour` marked as made of `kind`.
static func tag(colour: Color, kind: Kind) -> Color:
	return Color(colour, 1.0 - STEP * kind)


static func of(colour: Color) -> Kind:
	return clampi(roundi((1.0 - colour.a) / STEP), 0, Kind.size() - 1) as Kind


## `palette` with the colours of OF_FIELD tagged: every wall, house and rock painted from it
## knows what it is made of, for the tag outlives mixing and darkening a colour. The same copy
## comes back while the palette does not change, so the pieces made from it can be shared.
static func tagged(palette: PaletteTuning) -> PaletteTuning:
	var copy: PaletteTuning = _tagged.get(palette.get_instance_id())
	if copy == null or not _same(palette, copy):
		copy = palette.duplicate() as PaletteTuning
		for field: String in OF_FIELD:
			copy.set(field, tag(palette.get(field) as Color, OF_FIELD[field]))
		_tagged[palette.get_instance_id()] = copy
	return copy


static func _same(palette: PaletteTuning, copy: PaletteTuning) -> bool:
	for info: Dictionary in palette.get_property_list():
		if not info["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			continue
		var field: String = info["name"]
		var value: Variant = palette.get(field)
		if field in OF_FIELD:
			value = tag(value as Color, OF_FIELD[field])
		if value != copy.get(field):
			return false
	return true


static func surfaces(photo: bool = false) -> TextureLayered:
	return load(PHOTO_ARRAY if photo else ARRAY) as TextureLayered


## Which surfaces the scenery shows. Its material is shared by every level, so the one being
## built always says it.
static func lay(photo: bool) -> void:
	material().set_shader_parameter(&"surfaces", surfaces(photo))


## The material of everything built from vertex colours: walls, houses, rocks.
static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load(SHADER) as Shader
		_material.set_shader_parameter(&"surfaces", surfaces())
		_material.set_shader_parameter(&"weave", load(WEAVE) as Texture2D)
	return _material

extends GdUnitTestSuite
## What the scenery is made of (docs/fases/F15-realismo.md): the alpha of its vertex colours
## names a layer of the surface array.

const PALETTE: PaletteTuning = preload("res://resources/style/palette_amanecer_calido.tres")


func test_every_kind_survives_eight_bits() -> void:
	for kind: int in SurfaceKind.Kind.size():
		var tagged: Color = SurfaceKind.tag(Color.RED, kind as SurfaceKind.Kind)
		var stored := Color8(tagged.r8, tagged.g8, tagged.b8, tagged.a8)
		assert_int(SurfaceKind.of(stored)).is_equal(kind)


## Cloth is the last, and has its own texture: the weave.
func test_the_array_has_a_layer_for_every_kind_but_plain_and_cloth() -> void:
	assert_int(SurfaceKind.surfaces().get_layers()).is_equal(SurfaceKind.Kind.CLOTH - 1)
	assert_int(SurfaceKind.Kind.CLOTH).is_equal(SurfaceKind.Kind.size() - 1)
	assert_object(SurfaceKind.material().get_shader_parameter(&"weave") as Object).is_not_null()


func test_the_photographed_array_has_the_same_layers() -> void:
	var drawn: TextureLayered = SurfaceKind.surfaces()
	var photo: TextureLayered = SurfaceKind.surfaces(true)
	assert_object(photo).is_not_same(drawn)
	assert_int(photo.get_layers()).is_equal(drawn.get_layers())
	assert_int(photo.get_width()).is_equal(drawn.get_width())


func test_the_next_level_gets_the_drawn_surfaces_back() -> void:
	SurfaceKind.lay(true)
	var shown: Variant = SurfaceKind.material().get_shader_parameter(&"surfaces")
	assert_object(shown as Object).is_same(SurfaceKind.surfaces(true))
	SurfaceKind.lay(false)
	shown = SurfaceKind.material().get_shader_parameter(&"surfaces")
	assert_object(shown as Object).is_same(SurfaceKind.surfaces())


func test_the_tag_outlives_mixing_and_darkening() -> void:
	var p: PaletteTuning = SurfaceKind.tagged(PALETTE)
	var stone: Color = p.stone_light.lerp(p.stone_dark, 0.4).darkened(0.3)
	assert_int(SurfaceKind.of(stone)).is_equal(SurfaceKind.Kind.STONE)
	assert_int(SurfaceKind.of(p.ichu.darkened(0.2))).is_equal(SurfaceKind.Kind.THATCH)
	assert_int(SurfaceKind.of(p.inca_red)).is_equal(SurfaceKind.Kind.PLAIN)


func test_the_palette_itself_is_not_touched_and_its_copy_is_shared() -> void:
	var p := PALETTE.duplicate() as PaletteTuning
	var first: PaletteTuning = SurfaceKind.tagged(p)
	assert_float(p.adobe.a).is_equal(1.0)
	assert_object(SurfaceKind.tagged(p)).is_same(first)
	p.adobe = Color.BLUE
	assert_object(SurfaceKind.tagged(p)).is_not_same(first)


## Walls of stone, thatch over adobe: each part of a house keeps its own.
func test_a_house_is_made_of_stone_adobe_and_thatch() -> void:
	var p: PaletteTuning = SurfaceKind.tagged(PALETTE)
	for house: ArrayMesh in [
		BlenderKit.house(Vector3(4.5, 2.2, 3.6), 1, p),
		KitRoundHouse.house(Vector3(4.0, 2.0, 4.0), 1, p),
	]:
		var seen: Array[int] = []
		for c: Color in house.surface_get_arrays(0)[Mesh.ARRAY_COLOR] as PackedColorArray:
			var kind: int = SurfaceKind.of(c)
			if not seen.has(kind):
				seen.append(kind)
		assert_array(seen).contains([SurfaceKind.Kind.STONE, SurfaceKind.Kind.THATCH])


## Their manta is woven, though its red and yellow paint other things elsewhere, and it is
## shaded as one soft thing: neighbours share their normals (DECISIONS/0030).
func test_the_bundles_are_cloth_and_have_no_facets() -> void:
	for name: String in ["fardo0", "fardo1"]:
		var data: Array = BlenderKit.piece("objetos", name, PALETTE).surface_get_arrays(0)
		var colours: PackedColorArray = data[Mesh.ARRAY_COLOR]
		for c: Color in colours:
			assert_int(SurfaceKind.of(c)).is_equal(SurfaceKind.Kind.CLOTH)
		# Flat faces would need nearly three vertices for each triangle.
		var triangles: int = (data[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		assert_int(colours.size()).is_less(triangles)

extends GdUnitTestSuite
## Faces of the Blender kit that must look outwards: a face turned inwards is culled and the
## piece looks hollow (F15).

const PALETTE: PaletteTuning = preload("res://resources/style/palette_amanecer_calido.tres")


func test_the_boundary_wall_is_closed_at_both_ends() -> void:
	# Its core had the two end faces turned inwards, so the wall looked hollow (F15).
	var mesh: ArrayMesh = BlenderKit.piece("pirca_linde", "v0", PALETTE)
	var data: Array = mesh.surface_get_arrays(0)
	var verts: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	var box: AABB = mesh.get_aabb()
	var axis: int = Vector3.AXIS_X if box.size.x > box.size.z else Vector3.AXIS_Z
	var middle: float = box.get_center()[axis]
	var ends: Dictionary[bool, int] = {}
	for i: int in verts.size():
		if absf(normals[i][axis]) > 0.99 and verts[i].y < 0.01:
			var beyond: bool = verts[i][axis] > middle
			if (normals[i][axis] > 0.0) == beyond:
				ends[beyond] = 1 + (ends[beyond] if ends.has(beyond) else 0)
	assert_int(ends.size()).is_equal(2)


## A fin under the ridge roll closes the roof: without it the sun drew a bright line across
## the house's shadow (F15 task 8).
func test_the_ridge_of_every_house_lets_no_light_in() -> void:
	for piece: String in ["casa_ichu", "casa_grande", "casa_piedra"]:
		var scene := load("res://assets/environment/kit/%s.glb" % piece) as PackedScene
		for variant: String in KitGlb.variants(scene):
			var mesh: ArrayMesh = BlenderKit.piece(piece, variant, PALETTE)
			var faces: PackedVector3Array = mesh.get_faces()
			var length: float = 0.0
			for i: int in range(0, faces.size(), 3):
				var tri: Array[Vector3] = [faces[i], faces[i + 1], faces[i + 2]]
				if tri.all(func(v: Vector3) -> bool: return absf(v.z) < 0.001):
					var from: float = minf(tri[0].x, minf(tri[1].x, tri[2].x))
					var to: float = maxf(tri[0].x, maxf(tri[1].x, tri[2].x))
					length = maxf(length, to - from)
			var label: String = "%s/%s" % [piece, variant]
			var house_length: float = mesh.get_aabb().size.x
			assert_float(length).override_failure_message(label).is_greater(house_length * 0.85)

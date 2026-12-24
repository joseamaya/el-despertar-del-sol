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

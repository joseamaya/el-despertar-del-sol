class_name HitFlash
extends Node
## Flashes a mesh for an instant whenever its Hurtbox takes a hit (damage feedback,
## GDD §14.4 criterion 5), then restores whatever override it had. The skinned meshes that
## hang beside it from the same skeleton (the clothes, F12 task 5) flash with it.

@export var hurtbox: Hurtbox
@export var mesh: GeometryInstance3D
@export var color: Color = Color(0.95, 0.95, 0.95)
@export_range(0.01, 1.0, 0.01, "suffix:s") var duration: float = 0.08

var _material: StandardMaterial3D
## Each mesh flashing → the override it had.
var _restore: Dictionary[GeometryInstance3D, Material] = {}
var _flashing: bool = false


func _ready() -> void:
	assert(hurtbox != null and mesh != null, "HitFlash needs hurtbox and mesh.")
	_material = StandardMaterial3D.new()
	_material.albedo_color = color
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hurtbox.hit_received.connect(_on_hit)


func is_flashing() -> bool:
	return _flashing


## The mesh and the skinned meshes beside it: what flashes.
func targets() -> Array[GeometryInstance3D]:
	var out: Array[GeometryInstance3D] = [mesh]
	var parent: Node = mesh.get_parent()
	if parent is Skeleton3D:
		for child: Node in parent.get_children():
			var other := child as MeshInstance3D
			if other != null and other != mesh and other.skin != null:
				if not other.is_queued_for_deletion():
					out.append(other)
	return out


func _on_hit(_info: HitInfo) -> void:
	if not _flashing:
		_restore.clear()
		for target: GeometryInstance3D in targets():
			_restore[target] = target.material_override
	_flashing = true
	for target: GeometryInstance3D in _restore:
		target.material_override = _material
	await get_tree().create_timer(duration, false).timeout
	for target: GeometryInstance3D in _restore:
		if is_instance_valid(target):
			target.material_override = _restore[target]
	_restore.clear()
	_flashing = false

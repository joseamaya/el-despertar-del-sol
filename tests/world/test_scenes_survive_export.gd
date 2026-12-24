extends GdUnitTestSuite
## The export drops a node hung inside an instanced scene when that instance is not marked
## editable, while the editor keeps it: the lancers of the exported game had no spear hitbox
## nor warning, so they did no damage (F15). Saving the scene as binary does not reproduce it,
## so this checks the scene files for the cause.

const SCENES_DIR: String = "res://scenes"


func test_nodes_inside_an_instance_have_it_editable() -> void:
	var checked: int = 0
	for path: String in _scenes_in(SCENES_DIR):
		assert_array(_lost_on_export(path)).override_failure_message(path).is_empty()
		checked += 1
	assert_int(checked).is_greater(0)


## The nodes of the scene file whose parent belongs to an instance that is not editable.
func _lost_on_export(path: String) -> PackedStringArray:
	var text: String = FileAccess.get_file_as_string(path)
	var state: SceneState = (load(path) as PackedScene).get_state()
	var instances: PackedStringArray = []
	var out: PackedStringArray = []
	for i: int in range(1, state.get_node_count()):
		var node: String = str(state.get_node_path(i)).trim_prefix("./")
		var parent: String = str(state.get_node_path(i, true)).trim_prefix("./")
		for instance: String in instances:
			var editable: bool = text.contains('[editable path="%s"]' % instance)
			if parent.begins_with(instance + "/") and not editable:
				out.append(node)
		if state.get_node_instance(i) != null:
			instances.append(node)
	return out


func _scenes_in(dir: String) -> PackedStringArray:
	var out: PackedStringArray = []
	for file: String in DirAccess.get_files_at(dir):
		if file.get_extension() == "tscn":
			out.append(dir.path_join(file))
	for sub: String in DirAccess.get_directories_at(dir):
		out.append_array(_scenes_in(dir.path_join(sub)))
	return out

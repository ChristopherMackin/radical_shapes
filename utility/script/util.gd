extends Object

class_name Util
	
static func sort_children(node : Node2D, sort_func : Callable):
	var children := node.get_children()
	var sorted_nodes := children

	sorted_nodes.sort_custom(
		# For descending order use > 0
		sort_func
	)

	for child in children:
		node.remove_child(child)

	for child in sorted_nodes:
		node.add_child(child)

static func set_parent(node : Node, parent: Node):
	if node.get_parent() != null:
		node.reparent(parent)
	else:
		parent.add_child(node)

static func await_all(functions : Array[Callable], timeout: int = 100) -> bool:
	await AwaitAll.new(functions).all_finished
	return true

static func await_any(functions : Array[Callable], timeout: int = 100) -> bool:
	await AwaitAny.new(functions).any_finished
	return true

static func build_query(queryables : Array) -> Dictionary:
	var query : Dictionary = {}
	
	for q : Object in queryables:
		if q.has_method("build_query"):
			query.merge(q.build_query())
	
	return query

static func get_all_children(node) -> Array:
	if !node: return []
	
	var nodes : Array = []
	
	for N in node.get_children():
		if N.get_child_count() > 0:
			nodes.append(N)
			nodes.append_array(get_all_children(N))
		else:
			nodes.append(N)
	
	return nodes

static func find_children_by_meta(parent_node: Node, meta_key: String) -> Array[Node]:
	var matching_nodes: Array[Node] = []
	
	var all_descendants = parent_node.find_children("*", "", true, false)
	
	for child in all_descendants:
		if child.has_meta(meta_key):
			matching_nodes.append(child)
			
	return matching_nodes


static func array_difference(arr1, arr2) -> Array:
	var only_in_arr1 = []
	for v in arr1:
		if not (v in arr2):
			only_in_arr1.append(v)
	return only_in_arr1

static func deep_copy_resource_array(resource_array : Array):
	var deep_copy = []
	for resource in resource_array:
		deep_copy.append(resource.duplicate())
	
	return deep_copy

static func get_resource_name(resource: Resource) -> String:
	if !resource: return "invalid path"
	var path = resource.get_path()
	return get_file_name(path)

static func get_file_name(path: String) -> String:
	var name = path.right(-path.rfind("/") - 1).left(-5)
	return name if name else path

static func auto_populate_resource_array(old_array: Array, new_array: Array, resource_type, resource_name: String = "New Resource") -> Array:
	old_array.resize(new_array.size())
	old_array = new_array
	for i in old_array.size():
		if not old_array[i]:
			old_array[i] = resource_type.new()
			old_array[i].resource_name = resource_name
	
	return old_array

static func optional_connect(to, signal_name: String, callable: Callable, flags: int = 0):
	if !to: return
	if to.has_signal(signal_name) && !to.is_connected(signal_name, callable):
		to.connect(signal_name, callable, flags)

static func optional_disconnect(from, signal_name: String, callable: Callable):
	if !from: return
	if from.has_signal(signal_name) && from.is_connected(signal_name, callable):
		from.disconnect(signal_name, callable)

static func get_unique_elements(arr: Array) -> Array:
	var dict := {}
	for item in arr:
		dict[item] = true # Keys automatically overwrite duplicates
	return dict.keys()

static func qfree(node: Node):
	node.reparent(null)
	node.queue_free()

static func await_predicate(predicate: Callable):
	var timeout = 2000
	
	if Global.get_tree().paused == true:
		await Global.create_timer(0)
	
	while predicate.call() != true:
		await Global.process_frame()
		timeout -= 1
		if timeout <= 0: return

static func get_animation_library_path_from_name(animation_player: AnimationPlayer, animation: String) -> String:
	for library_name in animation_player.get_animation_library_list():
			var library:= animation_player.get_animation_library(library_name)
			for anim_name in library.get_animation_list():
				if anim_name == animation:
					if library_name == "": return anim_name
					return "%s/%s" %[library_name, anim_name]
	
	return ""

static func get_animation_library_path_from_animation(animation_player: AnimationPlayer, animation: Animation) -> String:
	for library_name in animation_player.get_animation_library_list():
			var library:= animation_player.get_animation_library(library_name)
			for anim_name in library.get_animation_list():
				if library.get_animation(anim_name) == animation:
					if library_name == "": return anim_name
					return "%s/%s" %[library_name, anim_name]
	
	return ""

static func get_all_resources_of_type(path: String, type: Variant) -> Array:
	var results: Array = []
	
	# list_directory returns original filenames even in exported builds
	for item in ResourceLoader.list_directory(path):
		var full_path := path.path_join(item)
		
		# Subdirectories returned by list_directory end with a trailing slash "/"
		if item.ends_with("/"):
			results.append_array(get_all_resources_of_type(full_path, type))
		elif item.get_extension() in ["tres", "res"]:
			var res := ResourceLoader.load(full_path)
			if res and res.get_script() == type:
				results.append(res)
				
	return results

static func can_grab_focus(node: Node) -> bool:
	if not node is Control:
		return false
	if not node.is_visible_in_tree():
		return false
	if node.focus_mode == Control.FOCUS_NONE:
		return false
	# Optional: Exclude disabled interactive controls (like Button, LineEdit, etc.)
	if "disabled" in node and node.disabled:
		return false
	return true

static func get_exported_properties(res: Resource) -> Dictionary:
	var result := {}
	var script: Script = res.get_script()
	if not script:
		return result

	for prop in script.get_script_property_list():
		# Checks that it is both a script variable and exposed to the inspector
		if (prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE) and (prop.usage & PROPERTY_USAGE_EDITOR):
			var prop_name: String = prop.name
			result[prop_name] = res.get(prop_name)
			
	return result

static func get_save_root() -> String:
	if !OS.has_feature("editor_runtime"):
		return "user://save"
	else:
		return "res://_save"

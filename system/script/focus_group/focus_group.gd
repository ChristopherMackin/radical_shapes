extends Resource

class_name FocusGroup

signal on_select(data : Variant, what: String, type : String)
signal on_node_collection_changed(removed_nodes: Array, added_nodes: Array)

var priority_node: Node:
	get:
		if priority_node: return priority_node
		return _node_collection[0] if _node_collection.size() > 0 else null
	set(val):
		priority_node = val
		if !_node_collection.has(priority_node):
			_node_collection.append(priority_node)
var cancel_node: Node
var submit_node: Node

var _node_collection: Array[Node] = []

func append_items_to_node_collection(items: Array):
	var old_list = _node_collection.duplicate()
	_node_collection += items
	_node_collection = Util.get_unique_elements(_node_collection)
	on_node_collection_changed.emit([], Util.array_difference(_node_collection, old_list))

func replace_node_collection(items: Array):
	var old_list = _node_collection.duplicate()
	_node_collection.assign(items)
	on_node_collection_changed.emit(Util.array_difference(old_list, _node_collection), Util.array_difference(_node_collection, old_list))

func select(node: Node, what: String = "play"):
	if !_node_collection.has(node): return
	
	var property = null
	var focus_type = "default"
	
	if node.has_meta("focus_property"):
		var property_name = node.get_meta("focus_property")
		if property_name && property_name in node:
			property = node.get(property_name)
		elif property_name == "self":
			property = node
	
	if node.has_meta("focus_type"):
		focus_type = node.get_meta("focus_type")
	
	on_select.emit(property, what, focus_type)

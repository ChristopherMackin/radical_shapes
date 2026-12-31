extends Resource

class_name FocusGroup

signal on_select(caller: Node, data : Variant, what: String, type : String)
signal on_group_entered()
signal on_group_exited()
signal on_node_collection_changed(caller: FocusGroup, removed_nodes: Array, added_nodes: Array)

var priority_node: Node:
	set(val):
		priority_node = val
		if !_node_collection.has(priority_node):
			_node_collection.append(priority_node)
		on_node_collection_changed.emit(self, [], [])

var cancel_node: Node:
	set(val):
		cancel_node = val
		if !_node_collection.has(cancel_node):
			_node_collection.append(cancel_node)
		on_node_collection_changed.emit(self, [], [])

var submit_node: Node:
	set(val):
		submit_node = val
		if !_node_collection.has(submit_node):
			_node_collection.append(submit_node)
		on_node_collection_changed.emit(self, [], [])

var _node_collection: Array[Node] = []

func append_items_to_node_collection(items: Array):
	var old_list = _node_collection.duplicate()
	_node_collection.append_array(items)
	_node_collection.assign(Util.get_unique_elements(_node_collection))
	on_node_collection_changed.emit(self, [], Util.array_difference(_node_collection, old_list))

func replace_node_collection(items: Array):
	var old_list = _node_collection.duplicate()
	_node_collection.assign(items)
	on_node_collection_changed.emit(self, Util.array_difference(old_list, _node_collection), Util.array_difference(_node_collection, old_list))

func select(node: Node, what: String = "play"):
	if !_node_collection.has(node): return
	
	var property = null
	var focus_type = "default"
	
	if node.has_meta("focus_property"):
		var property_name = node.get_meta("focus_property")
		if property_name && property_name in node:
			property = node.get(property_name)
	
	if node.has_meta("focus_type"):
		focus_type = node.get_meta("focus_type")
	
	on_select.emit(node, property, what, focus_type)

func group_entered():
	on_group_entered.emit()

func group_exited():
	on_group_exited.emit()

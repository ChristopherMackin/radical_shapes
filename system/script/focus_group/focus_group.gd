extends Resource

class_name FocusGroup

signal on_select(data : Variant, what: String, type : String)

var priority_node: Node:
	get:
		if priority_node: return priority_node
		return node_collection[0] if node_collection.size() > 0 else null
	set(val):
		priority_node = val
		if !node_collection.has(priority_node):
			node_collection.append(priority_node)

var node_collection: Array[Node] = []:
	set(val):
		node_collection = val
		print(val)
		if !node_collection.has(priority_node):
			priority_node = null

func select(node: Node, what: String = "play"):
	if !node_collection.has(node): return
	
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

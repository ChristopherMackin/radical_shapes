class_name SelectionInputHandler
extends InputHandler

signal on_group_added
signal on_group_removed
signal on_focus_changed(focused_node : Node)

enum InputDirection{
	LEFT,
	RIGHT,
	UP,
	DOWN
}

var focused_node: Node:
	set(val):
		var old_focus = focused_node
		focused_node = val
		
		if !focused_node:
			focused_node = get_new_focus()
		
		if old_focus and focused_node:
			signal_focus_changed(old_focus, focused_node)
		elif old_focus:
			signal_focus_exited(focused_node)
		elif focused_node:
			signal_focus_entered(focused_node)

var focus_node_list: Array[Node] = []

@export var active_focus_groups: Array[FocusGroup]:
	set(val):
		var new_groups = Util.array_difference(val, active_focus_groups)
		var removed_groups = Util.array_difference(active_focus_groups, val)
		for group in removed_groups: remove_group(group)
		for group in new_groups: add_group(group)
		
		#This ensures if you are going back to the same group, it will grab focus if the node in question has been removed
		if !focused_node || !focused_node in focus_node_list: 
			focused_node = get_new_focus()

func get_new_focus(previous_focus: Node = null) -> Node:
	if !previous_focus:
		var new_node = get_priority_node()
		if new_node: return new_node
		var array: Array = focus_node_list
		return array.front() if array.size() > 0 else null
	
	for i in InputDirection.values():
		var new_focus = get_nearest_neighbor(previous_focus, i)
		if new_focus: return new_focus
	
	return null

func refresh_focus_list():
	focus_node_list.assign(Util.get_unique_elements(
		active_focus_groups.reduce(func(accum, item: FocusGroup): return accum + item._node_collection if item!=null else accum, [])
	))

func node_collection_changed(caller: FocusGroup, removed_nodes: Array, added_nodes: Array):
	if focused_node in removed_nodes:
		focused_node = get_new_focus(focused_node)
	refresh_focus_list()
	
	if !is_priority_node(focused_node):
		if focused_node in caller._node_collection && caller.priority_node:
			focused_node = caller.priority_node
	
	if !focused_node || !focused_node in focus_node_list: 
			focused_node = get_new_focus()

func select_handler():
	signal_focus_entered(focused_node)
	super.select_handler()

func deselect_handler():
	signal_focus_exited(focused_node)
	super.deselect_handler()

func get_nearest_neighbor(node, direction: InputDirection):
	if !node: return
	var others = Util.array_difference(focus_node_list, [node])
	others.sort_custom(func (a, b): return node.global_position.distance_to(a.global_position) < node.global_position.distance_to(b.global_position)) 
	
	match direction:
		InputDirection.UP:
			if "focus_neighbor_top" in node and node.focus_neighbor_top != NodePath():
				return node.get_node(node.focus_neighbor_top)
			for other in others:
				var direction_vector = (other.global_position - node.global_position).normalized()
				if(abs(direction_vector.x) <= abs(direction_vector.y)) and (sign(direction_vector.y) <= 0):
					return other
		InputDirection.RIGHT:
			if "focus_neighbor_right" in node and node.focus_neighbor_right != NodePath():
				return node.get_node(node.focus_neighbor_right)
			for other in others:
				var direction_vector = (other.global_position - node.global_position).normalized()
				if(abs(direction_vector.x) > abs(direction_vector.y)) and (sign(direction_vector.x) >= 0):
					return other
		InputDirection.DOWN:
			if "focus_neighbor_bottom" in node and node.focus_neighbor_bottom != NodePath():
				return node.get_node(node.focus_neighbor_bottom)
			for other in others:
				var direction_vector = (other.global_position - node.global_position).normalized()
				if(abs(direction_vector.x) <= abs(direction_vector.y)) and (sign(direction_vector.y) > 0):
					return other
		InputDirection.LEFT:
			if "focus_neighbor_left" in node and node.focus_neighbor_left != NodePath():
				return node.get_node(node.focus_neighbor_left)
			for other in others:
				var direction_vector = (other.global_position - node.global_position).normalized()
				if(abs(direction_vector.x) > abs(direction_vector.y)) and (sign(direction_vector.x) < 0):
					return other

func handle_input(delta):
	var input = Input
	
	if input.is_action_just_pressed("up"):
		var node = get_nearest_neighbor(focused_node, InputDirection.UP)
		if node: focus(node)
	elif input.is_action_just_pressed("down"):
		var node = get_nearest_neighbor(focused_node, InputDirection.DOWN)
		if node: focus(node)
	elif input.is_action_just_pressed("left"):
		var node = get_nearest_neighbor(focused_node, InputDirection.LEFT)
		if node: focus(node) 
	elif input.is_action_just_pressed("right"):
		var node = get_nearest_neighbor(focused_node, InputDirection.RIGHT)
		if node: focus(node)
	
	if input.is_action_just_pressed("action_1"):
		for group in active_focus_groups: group.select(focused_node)
	if input.is_action_just_pressed("action_2"):
		for group in active_focus_groups: group.select(focused_node, "hold")
	if input.is_action_just_pressed("cancel"):
		for group in find_groups(focused_node):
			if group.cancel_node:
				if focused_node != group.cancel_node:
					focused_node = group.cancel_node
				else:
					for g in active_focus_groups: g.select(focused_node)
				break

	on_handle_input.emit(delta, input)

func add_group(focus_group: FocusGroup):
	active_focus_groups.append(focus_group)
	Util.optional_connect(focus_group, "on_node_collection_changed", node_collection_changed)
	
	if !focused_node: 
		focused_node = focus_group.priority_node
		if !focused_node: focused_node = get_new_focus()
	
	refresh_focus_list()
	on_group_added.emit()

func remove_group(focus_group: FocusGroup):
	Util.optional_disconnect(focus_group, "on_node_collection_changed", node_collection_changed)
	active_focus_groups.remove_at(active_focus_groups.find(focus_group))
	if focused_node in focus_group._node_collection:
		focused_node = null
	
	refresh_focus_list()
	on_group_removed.emit()

func get_priority_node()-> Node:
	for group in active_focus_groups:
			if group.priority_node:
				return group.priority_node
	return null

func focus(node : Control):
	if focused_node == node: return
	
	focused_node = node
	
	on_focus_changed.emit(focused_node)

func signal_focus_exited(node: Control):
	if !node: return
	
	var signal_node = node.find_child("FocusGroupSignalNode")
	if signal_node: signal_node.on_focus_exited.emit()
	for group in find_groups(node):
		group.group_exited()

func signal_focus_entered(node: Control):
	if !node: return
	
	var signal_node = node.find_child("FocusGroupSignalNode")
	if signal_node: signal_node.on_focus_entered.emit()
	if Util.can_grab_focus(node): node.grab_focus.call_deferred()

	for group in find_groups(node):
		group.group_entered()

func signal_focus_changed(old_node: Control, new_node: Control):
	var old_groups := find_groups(old_node)
	var new_groups := find_groups(new_node)
	var groups_entered:= Util.array_difference(new_groups, old_groups)
	var groups_exited:= Util.array_difference(old_groups, new_groups)
	
	var signal_node = old_node.find_child("FocusGroupSignalNode")
	if signal_node: signal_node.on_focus_exited.emit()
	
	signal_node = new_node.find_child("FocusGroupSignalNode")
	if signal_node: signal_node.on_focus_entered.emit()
	if Util.can_grab_focus(new_node): new_node.grab_focus.call_deferred()
	
	for gen in groups_entered: gen.group_entered()
	for gex in groups_exited: gex.group_exited()
	

func find_groups(node) -> Array[FocusGroup]:
	var groups: Array[FocusGroup] = []
	for group in active_focus_groups:
		if node in group._node_collection: groups.append(group)
	return groups

func is_priority_node(node) -> bool:
	var groups = find_groups(node)
	for group in groups:
		if group.priority_node == node: return true
	
	return false

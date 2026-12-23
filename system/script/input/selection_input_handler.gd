class_name SelectionInputHandler
extends InputHandler

signal on_group_added
signal on_group_removed
signal on_focus_changed(focused_node : Node)

var focused_node: Node:
	set(val):
		focused_node = val
		focused_node.grab_focus()
var focus_node_list: Array[Node] = []

enum InputDirection{
	UP,
	RIGHT,
	DOWN,
	LEFT
}

@export var active_focus_groups: Array[FocusGroup]:
	set(val):
		var new_groups = Util.array_difference(val, active_focus_groups)
		var removed_groups = Util.array_difference(active_focus_groups, val)
		active_focus_groups = val
		focus_node_list.assign(Util.get_unique_elements(
			active_focus_groups.reduce(func(accum, item: FocusGroup): return accum + item.node_collection, [])
		))
		for group in new_groups: add_group.call_deferred(group)
		for group in removed_groups: remove_group.call_deferred(group)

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
			for other in others:
				var direction_vector = (other.global_position - node.global_position).normalized()
				if(abs(direction_vector.x) <= abs(direction_vector.y)) and (sign(direction_vector.y) <= 0):
					return other
		InputDirection.RIGHT:
			for other in others:
				var direction_vector = (other.global_position - node.global_position).normalized()
				if(abs(direction_vector.x) > abs(direction_vector.y)) and (sign(direction_vector.x) >= 0):
					return other
		InputDirection.DOWN:
			for other in others:
				var direction_vector = (other.global_position - node.global_position).normalized()
				if(abs(direction_vector.x) <= abs(direction_vector.y)) and (sign(direction_vector.y) > 0):
					return other
		InputDirection.LEFT:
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
	
	on_handle_input.emit(delta, input)

func add_group(focus_group: FocusGroup):
	on_group_added.emit()
	
	if !focused_node: 
		focused_node = focus_group.priority_node
		signal_focus_entered(focused_node)

func remove_group(focus_group: FocusGroup):
	on_group_removed.emit()
	
	if !focus_node_list.has(focused_node):
		var node = focused_node
		focused_node = null
		signal_focus_exited(node)
	
		for group in active_focus_groups:
			if group.priority_node:
				focused_node = group.priority_node
				signal_focus_entered(focused_node)
				return

func focus(node : Control):
	if focused_node == node: return
	
	signal_focus_exited(focused_node)
	focused_node = node
	signal_focus_entered(focused_node)
	
	on_focus_changed.emit(focused_node)

func signal_focus_exited(node: Control):
	if !node: return
	
	var signal_node = node.find_child("FocusGroupSignalNode")
	if signal_node: signal_node.on_focus_exited.emit()

func signal_focus_entered(node: Control):
	if !node: return
	
	var signal_node = node.find_child("FocusGroupSignalNode")
	if signal_node: signal_node.on_focus_entered.emit()

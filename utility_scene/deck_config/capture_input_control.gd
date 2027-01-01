class_name CaptureInputControll
extends Node

signal on_select
signal on_up
signal on_down
signal on_left
signal on_right
signal on_action1
signal on_action2
signal on_cancel

@export var focus_group: FocusGroup
var input_handler: InputHandler

func _ready() -> void:
	focus_group.append_items_to_node_collection([self])
	focus_group.on_select.connect(_on_select)

func _on_select(caller: Node, data : Variant, what: String, type : String):
	if caller != self: return
	
	if !input_handler: 
		input_handler = InputHandler.new()
		input_handler.on_handle_input.connect(_handle_input)
	InputManager.push_handler(input_handler)
	on_select.emit()

func _handle_input(delta, input):
	if input.is_action_just_pressed("up"):
		on_up.emit()
	elif input.is_action_just_pressed("down"):
		on_down.emit()
	elif input.is_action_just_pressed("left"):
		on_left.emit()
	elif input.is_action_just_pressed("right"):
		on_right.emit()
	if input.is_action_just_pressed("action_1"):
		on_action1.emit()
	if input.is_action_just_pressed("action_2"):
		on_action2.emit()
	if input.is_action_just_pressed("cancel"):
		on_cancel.emit()

func release_input():
	InputManager.pop_handler()

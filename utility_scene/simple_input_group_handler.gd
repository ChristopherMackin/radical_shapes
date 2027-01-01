class_name SimpleInputGroupHandler

extends Control

@export var focus_group: FocusGroup
@export var is_priority:= false
@export var is_cancel:= false
@export var is_submit:= false

signal on_selected()

func _ready() -> void:
	focus_group.on_select.connect(_on_select)
	focus_group.append_items_to_node_collection([self])
	if is_priority: focus_group.priority_node = self
	if is_cancel: focus_group.cancel_node = self
	if is_submit: focus_group.submit_node = self

func _on_select(caller: Node, data : Variant, what: String, type : String):
	if caller == self:
		on_selected.emit()

func _on_exit():
	for handler in focus_group.input_handlers:
		handler.captured = false

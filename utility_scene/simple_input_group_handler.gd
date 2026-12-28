class_name SimpleInputGroupHandler

extends Control

@export var focus_group: FocusGroup

signal on_selected()

func _ready() -> void:
	focus_group.on_select.connect(_on_select)
	focus_group.append_items_to_node_collection([self])

func _on_select(caller: Node, data : Variant, what: String, type : String):
	if caller == self:
		print(self.name)
		on_selected.emit()

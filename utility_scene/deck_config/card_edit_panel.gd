class_name CardEditPanel
extends Panel

@export var selection_manager: SelectionManager
@export var content_card_size: Vector2 = Vector2(350, 450)
@export var selection_focus_group: FocusGroup
@export var edit_focus_group: FocusGroup

@export_category("PackedScene")
@export var card_base_content_card: PackedScene

@export_category("Dependency")
@export var system_cards_parent: Control
@export var created_cards_parent: Control
@export var new_item_control: Control
@export var back_control: Control
@export var card_selector: Control
@export var card_editor: CardBaseEditor

var system_card_array: Array[Control]
var created_card_array: Array[Control]

func _ready() -> void:
	_instantiate_card_group(created_card_array, created_cards_parent, "%s/deck_config/card" %Util.get_save_root(), "Edit")
	_instantiate_card_group(system_card_array, system_cards_parent, "res://system/card", "View")
	refresh_focus_group()
	selection_focus_group.on_select.connect(_on_selection_select)
	
	edit_focus_group.cancel_node = back_control
	edit_focus_group.on_select.connect(_on_edit_select)
	
	selection_manager.on_group_added.connect(_on_group_added)

func _instantiate_card_group(controls: Array[Control], group_parent: Control, card_path: String, button_label = "Action") -> void:
	var card_base_array : Array[CardBase]
	card_base_array.assign(Util.get_all_resources_of_type(card_path, CardBase))
	for card_base in card_base_array:
		var instance: CardBaseContentCard = card_base_content_card.instantiate()
		instance.card_base = card_base
		group_parent.add_child(instance)
		controls.append(instance)

func refresh_focus_group():
	var nodes = created_cards_parent.get_children() + system_cards_parent.get_children()
	selection_focus_group.replace_node_collection(nodes)
	selection_focus_group.priority_node = new_item_control

func _on_selection_select(caller: Node, data : Variant, what: String, type : String):
	if caller == new_item_control:
		_create_new_card()
	elif caller in system_card_array:
		_open_card_editor(caller.card_base)
	elif caller in created_card_array:
		_open_card_editor(caller.card_base, CardBaseEditor.EditorAction)

func _on_edit_select(caller: Node, data : Variant, what: String, type : String):
	if caller == back_control:
		_close_card_editor()

func _create_new_card():
	_open_card_editor(CardBase.new(), CardBaseEditor.EditorAction.EDIT)

func _open_card_editor(card_base: CardBase, action: CardBaseEditor.EditorAction = CardBaseEditor.EditorAction.EDIT):
	selection_manager.remove_group(selection_focus_group)
	selection_manager.add_group(edit_focus_group)
	card_editor.open_editor(card_base, action)

func _close_card_editor():
	selection_manager.remove_group(edit_focus_group)
	selection_manager.add_group(selection_focus_group)

func _on_group_added(group):
	if group == edit_focus_group:
		card_selector.visible = false
	if group == selection_focus_group:
		card_selector.visible = true
		card_editor.visible = false

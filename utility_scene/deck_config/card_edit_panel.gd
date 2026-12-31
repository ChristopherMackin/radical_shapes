class_name CardEditPanel
extends Panel

enum EditorAction {
	VIEW,
	EDIT
}

@export var input_handler: SelectionInputHandler
@export var content_card_size: Vector2 = Vector2(350, 450)
@export var card_base_ui: PackedScene
@export var selection_focus_group: FocusGroup
@export var edit_focus_group: FocusGroup

@export_category("Dependency")
@export var system_cards_parent: Control
@export var created_cards_parent: Control
@export var new_item_control: Control
@export var back_control: Control
@export var card_selector: Control
@export var card_editor: Control

var system_card_array: Array[Control]
var created_card_array: Array[Control]

func _ready() -> void:
	_instantiate_card_group(created_card_array, created_cards_parent, "%s/deck_config/card" %Util.get_save_root(), "Edit")
	_instantiate_card_group(system_card_array, system_cards_parent, "res://system/card", "View")
	refresh_focus_group()
	selection_focus_group.on_select.connect(_on_selection_select)
	
	edit_focus_group.cancel_node = back_control
	edit_focus_group.on_select.connect(_on_edit_select)

func _instantiate_card_group(controls: Array[Control], group_parent: Control, card_path: String, button_label = "Action") -> void:
	var card_base_array : Array[CardBase]
	card_base_array.assign(Util.get_all_resources_of_type(card_path, CardBase))
	for card_base in card_base_array:
		var content_card = ContentCard.new()
		
		var margin_container = MarginContainer.new()
		margin_container.set_anchors_preset(Control.PRESET_FULL_RECT)
		
		var vbox = VBoxContainer.new()
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		
		content_card.custom_minimum_size = content_card_size
		
		var text: RichTextLabel = RichTextLabel.new()
		text.text = button_label
		text.fit_content = true
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		
		var card_base_instance: CardBaseUi = card_base_ui.instantiate()
		card_base_instance.set_card_data(card_base)
		
		vbox.add_child(card_base_instance)
		vbox.add_child(text)
		margin_container.add_child(vbox)
		content_card.add_child(margin_container)
		group_parent.add_child(content_card)
		
		controls.append(content_card)

func refresh_focus_group():
	var nodes = created_cards_parent.get_children() + system_cards_parent.get_children()
	selection_focus_group.replace_node_collection(nodes)
	selection_focus_group.priority_node = new_item_control

func _on_selection_select(caller: Node, data : Variant, what: String, type : String):
	if caller == new_item_control:
		_create_new_card()
	elif caller in system_card_array:
		_open_card_editor(null, EditorAction.VIEW)
	elif caller in created_card_array:
		_open_card_editor(null, EditorAction.EDIT)

func _on_edit_select(caller: Node, data : Variant, what: String, type : String):
	if caller == back_control:
		_close_card_editor()

func _create_new_card():
	print("CREATE NEW CARD")
	_open_card_editor(null, EditorAction.EDIT)

func _open_card_editor(card: Card, action: EditorAction = EditorAction.EDIT):
	print(EditorAction.keys()[action])
	card_selector.visible = false
	card_editor.visible = true
	input_handler.add_group(edit_focus_group)
	input_handler.remove_group(selection_focus_group)

func _close_card_editor():
	card_selector.visible = true
	card_editor.visible = false
	input_handler.add_group(selection_focus_group)
	input_handler.remove_group(edit_focus_group)

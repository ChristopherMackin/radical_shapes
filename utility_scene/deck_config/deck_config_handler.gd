class_name DeckConfigMenu
extends Panel

@export_group("Depenencies")
@export var card_edit_focus_group: FocusGroup
@export var deck_edit_focus_group: FocusGroup
@export var debate_test_focus_group: FocusGroup
@export var vertical_tab_menu_focus_group: FocusGroup
@export var vertical_tab_menu: VerticalTabMenu

@export var selection_manager: SelectionManager

func _ready() -> void:
	vertical_tab_menu_focus_group.append_items_to_node_collection(vertical_tab_menu.tabs)
	vertical_tab_menu_focus_group.priority_node = vertical_tab_menu.tabs[0]
	selection_manager.active_focus_groups = [vertical_tab_menu_focus_group, card_edit_focus_group]
	vertical_tab_menu_focus_group.on_select.connect(on_select)

func on_tab_changed(tab_index):
	match tab_index:
		0: selection_manager.active_focus_groups = [vertical_tab_menu_focus_group, card_edit_focus_group]
		1: selection_manager.active_focus_groups = [vertical_tab_menu_focus_group, deck_edit_focus_group]
		2: selection_manager.active_focus_groups = [vertical_tab_menu_focus_group, debate_test_focus_group]

func on_select(caller: Node, property, what, focus_type):
	vertical_tab_menu.select_tab(caller)

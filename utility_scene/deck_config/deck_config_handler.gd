class_name DeckConfigMenu
extends Panel

@export_group("Depenencies")
@export var card_edit_focus_group: FocusGroup
@export var deck_edit_focus_group: FocusGroup
@export var debate_test_focus_group: FocusGroup
@export var vertical_tab_menu: VerticalTabMenu

var active_focus_group: FocusGroup:
	set(val):
		if active_focus_group: active_focus_group.deselect_group()
		
		active_focus_group = val
		
		if active_focus_group: active_focus_group.select_group()

@export var input_handler: InputHandler

func _ready() -> void:
	card_edit_focus_group.on_select.connect(on_select)
	deck_edit_focus_group.on_select.connect(on_select)
	debate_test_focus_group.on_select.connect(on_select)
	
	active_focus_group = card_edit_focus_group
	
	input_handler.on_handle_input.connect(_handle_input)
	input_handler.on_handler_selected.connect(_on_handler_selected)
	input_handler.on_handler_deselected.connect(_on_handler_deselected)

func on_tab_changed(tab_index):
	match tab_index:
		0: active_focus_group = card_edit_focus_group
		1: active_focus_group = deck_edit_focus_group
		2: active_focus_group = debate_test_focus_group

func _on_handler_selected():
	if active_focus_group:
		active_focus_group.select_group()

func _on_handler_deselected():
	if active_focus_group:
		active_focus_group.deselect_group()

func _handle_input(_delta, input):
	if !active_focus_group: return
	
	if input.is_action_just_pressed("up"):
		active_focus_group.focus_top()
	elif input.is_action_just_pressed("down"):
		active_focus_group.focus_bottom()
	elif input.is_action_just_pressed("left"):
		active_focus_group.focus_left()
	elif input.is_action_just_pressed("right"):
		active_focus_group.focus_right()
	elif input.is_action_just_pressed("cancel"):
		active_focus_group.focus_previous()
	
	if input.is_action_just_pressed("action_1"):
		active_focus_group.select()

func on_select(property, what, focus_type):
	vertical_tab_menu.select_tab(property)

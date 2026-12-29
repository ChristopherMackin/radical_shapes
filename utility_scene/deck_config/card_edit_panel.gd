class_name CardEditPanel

extends Panel

@export var focus_group: FocusGroup
@export var vertical_tab_menu: VerticalTabMenu
@export var content_card_size: Vector2 = Vector2(350, 450)
@export var content_card_parent: Control

@export var card_base_ui: PackedScene

func _ready() -> void:
	_set_up_focus_group()
	
func _set_up_focus_group() -> void:
	var card_base_array : Array[CardBase]
	card_base_array.assign(Util.get_all_resources_of_type("res://system/card", CardBase))
	for card_base in card_base_array:
		var content_card = ContentCard.new()
		
		var vbox = VBoxContainer.new()
		vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		
		content_card.custom_minimum_size = content_card_size
		
		var card_base_instance: CardBaseUi = card_base_ui.instantiate()
		card_base_instance.set_card_data(card_base)
		
		vbox.add_child(card_base_instance)
		content_card.add_child(vbox)
		content_card_parent.add_child(content_card)
	
	card_base_array.reverse()
	

class_name CardEditPanel

extends Panel

@export var focus_group: FocusGroup
@export var vertical_tab_menu: VerticalTabMenu
@export var card_base_card: PackedScene
@export var card_parent: Control
var card_base_card_array: Array[CardBaseCard]

func _ready() -> void:
	_set_up_focus_group.call_deferred()
	
func _set_up_focus_group() -> void:
	var card_base_array : Array[CardBase]
	card_base_array.assign(Util.get_all_resources_of_type("res://system/card", CardBase))
	for card_base in card_base_array:
		var instance: CardBaseCard = card_base_card.instantiate()
		card_parent.add_child(instance)
		instance.set_card_base(card_base)
		card_base_card_array.append(instance)
	
	card_base_array.reverse()
	var nodes = card_base_card_array + vertical_tab_menu.tabs
	Util.set_up_focus_connections(nodes)
	focus_group.focus(card_base_card_array[0])

class_name DeckEditPanel

extends Panel

@export var new_deck_button: Node

@export var focus_group: FocusGroup

@export var deck_card: PackedScene
var deck_cards: Array[DeckCard]
@export var card_parent: Control

var saved_deck_path: String:
	get(): return "%s/deck_config/deck" %Util.get_save_root()

func _ready() -> void:
	if not DirAccess.dir_exists_absolute(saved_deck_path):
		var error := DirAccess.make_dir_recursive_absolute(saved_deck_path)
		if error != OK:
			push_error("Could not create directory: %s" % error)
		else:
			print("Created deck config save root")
	
	var deck_array : Array[Deck]
	
	deck_array.assign(Util.get_all_resources_of_type(saved_deck_path, Deck))
	for deck in deck_array:
		_instantiate_deck_card(deck)
	
	focus_group.append_items_to_node_collection([new_deck_button])
	focus_group.priority_node = new_deck_button
	focus_group.on_select.connect(_on_select)

func _on_select(caller: Node, data : Variant, what: String, type : String):
	if caller == new_deck_button:
		_create_new_deck()
	if caller in deck_cards:
		_open_deck_editor(caller)

func _create_new_deck():
	var count = DirAccess.get_files_at(saved_deck_path).size() + 1
	var deck_name = "deck_%03d" %count
	var deck = Deck.new(deck_name.capitalize(), Color.from_hsv(randf(), randf_range(0.35, 0.6), randf_range(0.75, 0.9)))
	
	ResourceSaver.save(deck, "%s/deck_%03d.tres" %[saved_deck_path, count])
	_instantiate_deck_card(deck)

func _instantiate_deck_card(deck: Deck):
	var instance: DeckCard = deck_card.instantiate()
	instance.init(deck)
	card_parent.add_child(instance)
	deck_cards.insert(0, instance)
	focus_group.append_items_to_node_collection([instance])

func _open_deck_editor(deck):
	pass

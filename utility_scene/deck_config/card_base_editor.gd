class_name CardBaseEditor
extends Control

enum EditorAction {
	VIEW,
	EDIT
}

var card_base: CardBase
var editor_action :EditorAction
@export var card_base_title_label: RichTextLabel
@export var card_edit_focus_group: FocusGroup

@export var suit_selector: OptionButton
var suits: Array[Suit]

@export var base_cost: SpinBox

@export var token_data_selector: OptionButton
var token_data_array: Array[TokenData]

func _ready():
	_set_up_suit_selector()
	_set_up_token_data_selector()

func _set_up_suit_selector():
	suits.assign(Util.get_all_resources_of_type("res://system/suit/", Suit))
	for suit: Suit in suits:
		suit_selector.add_item(suit.name)

func _set_up_token_data_selector():
	token_data_array.assign(Util.get_all_resources_of_type("res://system/token/", TokenData))
	for token: TokenData in token_data_array:
		token_data_selector.add_item(token.title)

func open_editor(card_base: CardBase, editor_action: EditorAction = EditorAction.VIEW):
	self.card_base = card_base
	self.editor_action = editor_action
	load_card()
	visible = true

func load_card():
	card_base_title_label.text = card_base.title
	var index = suits.find(card_base.suit)
	suit_selector.selected = index if index != -1 else 0

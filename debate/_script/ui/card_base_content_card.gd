class_name CardBaseContentCard
extends ContentCard

@export var card_base: CardBase:
	set(val):
		card_base = val
		if card_base_ui: card_base_ui.set_card_data(val)

@export var card_base_ui: CardBaseUi

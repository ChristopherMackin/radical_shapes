class_name CardBaseCard

extends Panel

@export var card_base_ui: CardBaseUi

func set_card_base(card_base: CardBase):
	card_base_ui.card_base = card_base

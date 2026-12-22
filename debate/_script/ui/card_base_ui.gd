class_name CardBaseUi

extends Node

@export_group("Dependencies")
@export var card_bg : Node
@export var title : Node
@export var artwork: Node
@export var token_artwork: Node
@export var token_counter: RichTextLableUpdateEmitter
@export var description : Node
@export var cost : RichTextLableUpdateEmitter
@export var icon : Node

var card_base : CardBase:
	set(val):
		card_base = val
		set_card_data(card_base)

func set_card_data(card_base: CardBase):
		if !card_base:
			return
		
		if card_bg : card_bg.self_modulate = card_base.suit.color;
		if cost: cost.update_label(str(card_base.base_cost))
		if icon: icon.texture = card_base.suit.icon
		if title: title.text = card_base.title
		if description: description.text = card_base.description
		if artwork: pass
		if card_base.token_data and token_artwork: 
			token_artwork.visible = true
			token_artwork.texture = card_base.token_data.artwork
		else:
			token_artwork.visible = false
		if token_counter: token_counter.update_label(str(card_base.starting_token_counter))

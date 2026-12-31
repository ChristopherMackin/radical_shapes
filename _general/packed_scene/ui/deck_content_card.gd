class_name DeckCard

extends ContentCard

@export_group("Dependencies")
@export var deck_color: TextureRect
@export var deck_title: RichTextLabel
var deck: Deck

func init(deck: Deck):
	self.deck = deck
	deck_color.self_modulate = deck.color
	deck_title.text = deck.title

class_name DeckCard

extends Control

@export_group("Dependencies")
@export var deck_color: TextureRect
@export var deck_title: RichTextLabel

func init(deck: Deck):
	deck_color.self_modulate = deck.color
	deck_title.text = deck.title

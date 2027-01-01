class_name ResourcePropertyDisplay
extends RichTextLabel

@export var resource: Resource:
	set(val):
		resource = val
		refresh()
@export var property: String:
	set(val):
		property = val
		refresh()
@export var format: String = "%s":
	set(val):
		format = val
		refresh()

func _ready() -> void:
	refresh()
	

func refresh() -> void:
	var split_string:= property.split(".")
	var item = resource
	var i = 0
	
	for string in split_string:
		if !item || !split_string[i] in item:
			return
		item = item.get(split_string[i])
		i += 1
	
	text = format %item

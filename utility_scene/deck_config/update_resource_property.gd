class_name UpdateResourceProperty
extends Node

@export var resource: Resource
@export var property: String

func update_property(val = null):
	var split_string:= property.split(".")
	var item = resource
	var i = 0
	
	for string in split_string:
		if !item || !split_string[i] in item:
			return
		if split_string.size() <= i + 1:
			item.set(split_string[i], val)
			return
		item = item.get(split_string[i])
		i += 1
	
	

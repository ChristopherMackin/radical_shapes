class_name UpdateResourceNumberProperty
extends UpdateResourceProperty

@export var op: EnumMath.Operation
@export var amount = 1

func update_property(val = amount):
	var split_string:= property.split(".")
	var item = resource
	var i = 0
	
	for string in split_string:
		if !item || !split_string[i] in item:
			return
		if split_string.size() <= i + 1:
			var current = item.get(split_string[i])
			item.set(split_string[i], EnumMath.evaluate(current, val, op))
			return
		item = item.get(split_string[i])
		i += 1
	
	

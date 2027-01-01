class_name VariableResourcePropertyDisplay
extends ResourcePropertyDisplay

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	resource.value_updated.connect(refresh.unbind(1))
	super._ready()

func refresh() -> void:
	var split_string:= property.split(".")
	var item = resource.value
	var i = 0
	
	for string in split_string:
		if !item || !split_string[i] in item:
			return
		item = item.get(split_string[i])
		i += 1
	
	text = format %item

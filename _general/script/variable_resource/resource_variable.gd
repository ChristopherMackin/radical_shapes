class_name ResourceVariable
extends VariableResource

@export var value : Resource:
	get():
		return _value
	set(val):
		_value = val

@abstract
class_name VariableResource
extends Resource

signal value_updated(val)

var _value:
	set(val):
		Util.optional_disconnect(_value, "changed", _signal_resource_changed)
		_value = val
		Util.optional_connect(_value, "changed", _signal_resource_changed)
		
		value_updated.emit(val)

func _signal_resource_changed():
	value_updated.emit(_value)

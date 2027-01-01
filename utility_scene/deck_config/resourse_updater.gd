class_name ResourceUpdater
extends Node

@export var resource: Resource
@export var property: String

func update_value(variant):
	if !resource || !property in resource: return
	var prop = resource.get(property)
	if typeof(prop) != typeof(variant): return
	
	resource.set(property, variant)

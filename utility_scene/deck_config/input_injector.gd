class_name InputInjector
extends Node

@export var input_handler: InputHandler

func _enter_tree() -> void:
	InputManager.push_handler(input_handler)

func _exit_tree() -> void:
	InputManager.pop_handler()

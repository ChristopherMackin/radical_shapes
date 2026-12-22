class_name StyleUtility
extends Node

@export var control: Control
@export var default_style := "normal"

func set_style_override(style: String):
	# Apply the "focus" style to the "normal" state without grabbing focus
	var stylebox = control.get_theme_stylebox(style)
	control.add_theme_stylebox_override(default_style, stylebox)

func clear_style_override():
	control.remove_theme_stylebox_override(default_style)

extends Node

const BLOCKED_FOCUS_ACTIONS := [
	&"ui_up",
	&"ui_down",
	&"ui_left",
	&"ui_right",
	&"ui_focus_next",
	&"ui_focus_prev",
	&"ui_accept",
]

func _input(event: InputEvent) -> void:
	for action in BLOCKED_FOCUS_ACTIONS:
		if event.is_action(action):
			# Stops Viewport built-in focus travel & _unhandled_input(),
			# while still allowing other nodes' _input() to run!
			get_viewport().set_input_as_handled()
			return

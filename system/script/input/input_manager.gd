extends Node

var _handler_stack: Array[InputHandler] = []

func push_handler(handler: InputHandler):
	if _handler_stack.size() > 0:
		_handler_stack.back().deselect_handler()
	_handler_stack.push_back(handler)
	active_handler.select_handler()

func pop_handler():
	if _handler_stack.size() > 0:
		var handler = _handler_stack.pop_back()
		handler.deselect_handler()
	if active_handler:
		active_handler.select_handler()

var active_handler: InputHandler:
	get: return _handler_stack.back() if _handler_stack.size() > 0 else null

func _process(delta):
	if active_handler:
		active_handler.handle_input(delta)

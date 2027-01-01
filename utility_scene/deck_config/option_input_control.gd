class_name OptionInputControl
extends CaptureInputControll

var starting_option: int
var option_button: OptionButton:
	get: return type_convert(self, typeof(OptionButton))

func _ready() -> void:
	option_button.get_popup().window_input.connect(func(x): option_button.get_popup().set_input_as_handled())
	super._ready()

func _on_select(caller: Node, data : Variant, what: String, type : String):
	if caller != self: return
	starting_option = option_button.selected
	option_button.show_popup()
	super._on_select(caller, data, what, type)

func _handle_input(delta, input):
	if input.is_action_just_pressed("up"):
		option_button.selected = (option_button.selected + option_button.item_count - 1) % option_button.item_count
	elif input.is_action_just_pressed("down"):
		option_button.selected = (option_button.selected + 1) % option_button.item_count
	if input.is_action_just_pressed("action_1"):
		option_button.get_popup().hide()
		release_input()
	if input.is_action_just_pressed("cancel"):
		option_button.select(starting_option)
		option_button.get_popup().hide()
		release_input()
	
	super._handle_input(delta, input)

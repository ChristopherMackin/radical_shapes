extends ScrollContainer

## Optional padding from the bottom edge of the ScrollContainer
@export var bottom_margin: float = 16.0
## Set to true for smooth gliding, false for instant snapping
@export var smooth_scroll: bool = true
@export var scroll_speed: float = 15.0

var current_focus: Control
var _target_scroll_v: float = 0.0

func _ready() -> void:
	follow_focus = false
	_target_scroll_v = scroll_vertical
	get_viewport().gui_focus_changed.connect(_on_gui_focus_changed)

func _on_gui_focus_changed(control: Control) -> void:
	if not is_ancestor_of(control):
		return
	
	current_focus = control
	scroll_to_focus()

func scroll_to_focus():
	if !current_focus: return
	
	# Calculate the bottom edge of the card relative to the inner content container
	var content_top: float = get_child(0).global_position.y
	var control_bottom_y: float = (current_focus.global_position.y - content_top) + current_focus.size.y
	
	# Position the scroll so the card's bottom sits right above the bottom edge
	var desired_scroll: float = (control_bottom_y + bottom_margin) - size.y
	
	# Clamp between 0 (all the way at the top) and the maximum scrollable height
	var max_scroll: float = get_v_scroll_bar().max_value - size.y
	_target_scroll_v = clampf(desired_scroll, 0.0, maxf(0.0, max_scroll))
	
	if not smooth_scroll:
		scroll_vertical = int(round(_target_scroll_v))
	

func _process(delta: float) -> void:
	if not smooth_scroll:
		return
	
	if not is_equal_approx(float(scroll_vertical), _target_scroll_v):
		scroll_vertical = int(round(lerpf(float(scroll_vertical), _target_scroll_v, scroll_speed * delta)))

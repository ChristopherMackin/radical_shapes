class_name ContentCard
extends Panel

func _ready() -> void:
	if focus_mode == FOCUS_NONE:
		focus_mode = FOCUS_ALL
		
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _draw() -> void:
	if has_focus() and has_theme_stylebox("focus", "ContentCard"):
		var focus_sb: StyleBox = get_theme_stylebox("focus", "ContentCard")
		draw_style_box(focus_sb, Rect2(Vector2.ZERO, size))

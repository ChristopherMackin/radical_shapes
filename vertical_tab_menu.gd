class_name VerticalTabMenu

extends VBoxContainer

@export var controls: Array[Control]
var tabs: Array[Button]

signal tab_changed(index)

func _ready() -> void:
	tabs.assign(find_children("*", "Button", false, false))
	select_tab(tabs[0])

func select_tab(tab, what = "", type = "") -> void:
	if !tabs.has(tab): return
	
	var new_tab_index = 0
	
	for i in tabs.size():
		var is_tab = tabs[i] == tab
		
		tabs[i].button_pressed = is_tab
		controls[i].visible = is_tab
		controls[i].process_mode = Node.PROCESS_MODE_INHERIT if is_tab else Node.PROCESS_MODE_DISABLED
		
		if is_tab: new_tab_index = i
	
	tab_changed.emit(new_tab_index)

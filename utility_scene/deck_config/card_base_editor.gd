class_name CardBaseEditor
extends Control

enum EditorAction {
	VIEW,
	EDIT
}

@export var card_base_variable: ResourceVariable
@export var card_edit_focus_group: FocusGroup
var editor_action :EditorAction

func open_editor(card_base: CardBase, editor_action: EditorAction = EditorAction.VIEW):
	self.card_base_variable.value = card_base
	self.editor_action = editor_action
	visible = true

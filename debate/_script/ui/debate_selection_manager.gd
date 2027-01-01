extends NodeBasedDebateSubscriber

class_name DebateSelectionManager

@export_group("Input")
@export var input_handler: SelectionInputHandler

@export_group("Player")
@export var player_brain : PlayerBrain

@export_group("Focus Groups")
@export var hand_ui_focus_group : FocusGroup
@export var play_area_selector_focus_group : FocusGroup
@export var card_selector_focus_group : FocusGroup
@export var suit_selector_focus_group : FocusGroup

@export_group("Selectors")
@export var play_area_selector : PlayAreaSelector
@export var card_selector : CardSelector
@export var suit_selector : SuitSelector

func _ready():
	super._ready()
	player_brain.on_selection_requested.connect(on_selection_requested)

func on_selection_requested(request : SelectionRequest):
	if request.type == Const.SelectionType.SUIT:
		focus_suit_selector(request)
	else:
		focus_card_selector(request)

func focus_suit_selector(request : SelectionRequest):
	suit_selector.open_selector(request.options)
	set_focus_group(suit_selector_focus_group)

func focus_card_selector(request : SelectionRequest):
	if request.action == Const.SelectionAction.PLAY:
		set_focus_group(hand_ui_focus_group)
	elif request.type == Const.SelectionType.TOKEN:
		await play_area_selector.open_selector(request.options)
		set_focus_group(play_area_selector_focus_group)
	elif request.type == Const.SelectionType.SUIT:
		await suit_selector.open_selector(request.options, request.visible_to_player)
		set_focus_group(suit_selector_focus_group)
	else:
		await card_selector.open_selector(request.options, request.visible_to_player, request.action, request.amount, request.min_amount)
		set_focus_group(card_selector_focus_group)

func set_focus_group(focus_group : FocusGroup):
	if !focus_group: input_handler.active_focus_groups = []
	else: input_handler.active_focus_groups = [focus_group]

func on_turn_end(_contestant: Contestant):
	set_focus_group(null)

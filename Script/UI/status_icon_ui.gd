class_name StatusIconUI
extends Control

@onready var icon_rect: TextureRect = $IconRect
@onready var stacks_label: Label = $StacksLabel

var _pending_data: StatusData
var _pending_stacks: int = 0

func _ready() -> void:
	if _pending_data != null:
		_apply_visuals(_pending_data, _pending_stacks)

func setup(data: StatusData, stacks: int) -> void:
	_pending_data = data
	_pending_stacks = stacks
	if is_node_ready():
		_apply_visuals(data, stacks)

func _apply_visuals(data: StatusData, stacks: int) -> void:
	if data == null:
		return

	if icon_rect:
		icon_rect.texture = data.icon

	if stacks_label:
		stacks_label.text = str(stacks)

	var label_name: String = data.display_name if not data.display_name.is_empty() else String(data.id).capitalize()
	tooltip_text = "%s (%d)" % [label_name, stacks]

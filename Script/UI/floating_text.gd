class_name FloatingText
extends Node2D

@export_group("Animation")
@export var float_distance: float = 55.0
@export var duration: float = 0.7
@export var pop_scale: float = 1.3

@export_group("Colors")
@export var normal_color: Color = Color(1.0, 0.96, 0.82, 1.0)
@export var bleeding_color: Color = Color(1.0, 0.28, 0.28, 1.0)
@export var blocked_color: Color = Color(0.45, 0.85, 1.0, 1.0)

@onready var label: RichTextLabel = $Label


func setup(text: String, color: Color = Color.WHITE, is_bonus: bool = false) -> void:
	if not label:
		return

	label.bbcode_enabled = true
	label.text = "[center]%s[/center]" % text
	label.add_theme_color_override("default_color", color)

	if is_bonus:
		scale = Vector2.ONE * 0.9

	_play_animation()


func setup_damage(total: int, bleeding_bonus: int = 0, blocked_amount: int = 0) -> void:
	if not label:
		return

	var base_hex := normal_color.to_html(false)
	var bleed_hex := bleeding_color.to_html(false)
	var block_hex := blocked_color.to_html(false)

	var bbcode := ""
	if total <= 0:
		bbcode = "[color=#%s]0[/color]" % block_hex
	elif blocked_amount >= total:
		if bleeding_bonus > 0:
			bbcode = "[color=#%s]BLOCK %d[/color] [color=#%s](+%d)[/color]" % [block_hex, blocked_amount, bleed_hex, bleeding_bonus]
		else:
			bbcode = "[color=#%s]BLOCK %d[/color]" % [block_hex, blocked_amount]
	else:
		var base_part := maxi(0, total - bleeding_bonus)
		if bleeding_bonus > 0:
			bbcode = "[color=#%s]%d[/color] [color=#%s](+%d)[/color]" % [base_hex, base_part, bleed_hex, bleeding_bonus]
		else:
			bbcode = "[color=#%s]%d[/color]" % [base_hex, total]

		if blocked_amount > 0:
			bbcode += " [color=#%s](-%d blk)[/color]" % [block_hex, blocked_amount]

	label.bbcode_enabled = true
	label.text = "[center]%s[/center]" % bbcode
	_play_animation()


func _play_animation() -> void:
	var target_scale := scale * pop_scale
	var rest_scale := scale

	var tween := create_tween()
	tween.set_parallel(true)

	# Quick scale pop: 1.0 -> 1.3 -> 1.0
	var pop_tween := create_tween()
	pop_tween.tween_property(self, "scale", target_scale, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	pop_tween.tween_property(self, "scale", rest_scale, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# Float upward smoothly
	tween.tween_property(self, "position:y", position.y - float_distance, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# Fade out over the second half of the animation
	tween.tween_property(self, "modulate:a", 0.0, duration * 0.5).set_delay(duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	tween.finished.connect(queue_free)

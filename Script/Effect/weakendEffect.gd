# apply_weakened_effect.gd
class_name WeakenedEffect
extends Effect

@export var stacks_to_add: int = 1
@export var target_self: bool = false

func execute(targets: Array[Node], player: Node) -> void:
	if stacks_to_add <= 0:
		return

	if target_self:
		if player and "character_stats" in player and player.character_stats != null:
			player.character_stats.apply_status(Stats.WEAKENED_STATUS_RES, stacks_to_add)
	else:
		for target in targets:
			if not is_instance_valid(target):
				continue
			if "stats" in target and target.stats != null:
				target.stats.apply_status(Stats.WEAKENED_STATUS_RES, stacks_to_add)
			elif "character_stats" in target and target.character_stats != null:
				target.character_stats.apply_status(Stats.WEAKENED_STATUS_RES, stacks_to_add)

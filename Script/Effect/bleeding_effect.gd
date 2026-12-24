# bleeding_effect.gd
class_name BleedingEffect
extends Effect

@export var amount: int = 1

func execute(targets: Array[Node], _player: Node = null) -> void:
	if amount <= 0:
		return

	for target in targets:
		if not is_instance_valid(target):
			continue
		var target_stats: Resource = null
		if "character_stats" in target and target.character_stats:
			target_stats = target.character_stats
		elif "stats" in target and target.stats:
			target_stats = target.stats

		if target_stats and "bleeding_stacks" in target_stats:
			target_stats.bleeding_stacks += amount

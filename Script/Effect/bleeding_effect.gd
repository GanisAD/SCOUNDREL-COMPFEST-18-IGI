# Legacy wrapper: prefer ApplyStatusEffect with res://Data/Status/bleeding_status.tres
class_name BleedingEffect
extends Effect

const BLEEDING_STATUS_RES: StatusData = preload("res://Data/Status/bleeding_status.tres")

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

		if target_stats and target_stats.has_method("apply_status"):
			target_stats.apply_status(BLEEDING_STATUS_RES, amount)

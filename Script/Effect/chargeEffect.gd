# Legacy wrapper: prefer ApplyStatusEffect with res://Data/Status/charge_status.tres
class_name ChargeEffect
extends Effect

const CHARGE_STATUS_RES: StatusData = preload("res://Data/Status/charge_status.tres")

@export var amount: int = 4

func execute(targets: Array[Node], player: Node = null) -> void:
	if amount <= 0:
		return

	var exec_targets = targets if not targets.is_empty() else ([player] if player else [])
	for target in exec_targets:
		if not is_instance_valid(target):
			continue
		var target_stats: Resource = null
		if "character_stats" in target and target.character_stats:
			target_stats = target.character_stats
		elif "stats" in target and target.stats:
			target_stats = target.stats

		if target_stats and target_stats.has_method("apply_status"):
			target_stats.apply_status(CHARGE_STATUS_RES, amount)
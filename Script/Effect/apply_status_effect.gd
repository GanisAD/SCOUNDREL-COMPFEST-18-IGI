class_name ApplyStatusEffect
extends Effect

@export var status: StatusData
@export var amount: int = 1

func execute(targets: Array[Node], player: Node = null) -> void:
	if status == null or amount <= 0:
		return

	var exec_targets: Array[Node] = targets if not targets.is_empty() else ([player] if player else [])
	for target in exec_targets:
		if not is_instance_valid(target):
			continue

		var target_stats = null
		if "character_stats" in target and target.character_stats != null:
			target_stats = target.character_stats
		elif "stats" in target and target.stats != null:
			target_stats = target.stats

		if target_stats != null and target_stats.has_method("apply_status"):
			target_stats.apply_status(status, amount)

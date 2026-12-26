# enemy_apply_status_action.gd
## Aksi generik musuh untuk menerapkan StatusData (misal: Weakened) ke pemain.
class_name EnemyApplyStatusAction
extends EnemyAction

@export var status_data: StatusData
@export var stacks: int = 2

func get_intent_value(_enemy: Enemy = null) -> String:
	return str(stacks) if stacks > 0 else ""

func perform_action(p_enemy: Enemy, player: Node) -> void:
	if not player or not is_instance_valid(player) or not status_data:
		enemy_action_completed.emit()
		return

	if p_enemy and p_enemy.has_method("play_buff_animation"):
		await p_enemy.play_buff_animation()

	if not is_instance_valid(player):
		enemy_action_completed.emit()
		return

	var target_stats = player.character_stats if "character_stats" in player else (player.stats if "stats" in player else null)
	if target_stats:
		if target_stats.has_method("apply_status"):
			target_stats.apply_status(status_data, stacks)
		elif status_data.id == &"weakened" and "weakened_stacks" in target_stats:
			target_stats.weakened_stacks += stacks

	enemy_action_completed.emit()

# enemy_split_action.gd
## Aksi kondisional musuh (Slime) untuk membelah diri saat HP <= hp_threshold_percent.
## Memunculkan 2 anak sebelum menghapus induk agar active_enemies tidak pernah kosong.
class_name EnemySplitAction
extends EnemyAction

@export var spawn_stats: EnemyStats
@export_range(1.0, 100.0) var hp_threshold_percent: float = 50.0
@export var spawn_offset_x: float = 65.0

var already_used: bool = false

func is_conditional() -> bool:
	return true

func is_performable() -> bool:
	var active_enemy: Enemy = enemy if enemy else _get_enemy()
	if already_used or not spawn_stats or not active_enemy or not active_enemy.stats:
		return false
	if active_enemy.stats.health <= 0:
		return false

	var threshold: float = active_enemy.stats.max_health * (hp_threshold_percent / 100.0)
	return active_enemy.stats.health <= threshold

func get_intent_value(_enemy: Enemy = null) -> String:
	return ""

func _get_enemy() -> Enemy:
	if owner is Enemy:
		return owner as Enemy
	var p: Node = get_parent()
	while p:
		if p is Enemy:
			return p as Enemy
		p = p.get_parent()
	return null

func perform_action(p_enemy: Enemy, _player: Node) -> void:
	if already_used or not p_enemy or not p_enemy.stats or not spawn_stats:
		enemy_action_completed.emit()
		return

	already_used = true

	var handler: EnemyHandler = get_enemy_handler()
	if not handler and p_enemy.is_inside_tree():
		var handlers: Array[Node] = p_enemy.get_tree().get_nodes_in_group("enemy_handler")
		if not handlers.is_empty():
			handler = handlers[0] as EnemyHandler

	if not handler:
		push_error("EnemySplitAction: EnemyHandler tidak ditemukan di group 'enemy_handler'!")
		enemy_action_completed.emit()
		return

	var current_hp: int = p_enemy.stats.health
	var base_pos: Vector2 = p_enemy.position

	if p_enemy.has_method("play_buff_animation"):
		await p_enemy.play_buff_animation()

	if not is_instance_valid(p_enemy) or not is_instance_valid(handler):
		enemy_action_completed.emit()
		return

	# URUTAN KRITIS: Spawn 2 anak dulu sebelum menghapus induk agar active_enemies tidak kosong (mencegah false victory).
	var offsets: Array[float] = [-spawn_offset_x, spawn_offset_x]
	for offset_x in offsets:
		var child_pos: Vector2 = base_pos + Vector2(offset_x, 0.0)
		var child_enemy: Enemy = handler.spawn_enemy(spawn_stats, child_pos)
		if child_enemy and child_enemy.stats:
			child_enemy.stats.max_health = current_hp
			child_enemy.stats.health = current_hp
			child_enemy.update_intent()

	handler.active_enemies.erase(p_enemy)
	p_enemy.queue_free()

	enemy_action_completed.emit()

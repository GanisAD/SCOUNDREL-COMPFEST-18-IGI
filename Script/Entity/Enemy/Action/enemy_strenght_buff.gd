# enemy_strength_buff.gd
class_name EnemyStrengthBuff
extends EnemyAction

@export var strength_amount: int = 2
# Gunakan range 1 - 100 agar mudah disetel di Inspector
@export_range(1.0, 100.0) var min_hp_percentage: float = 50.0

var already_used: bool = false

func is_conditional() -> bool:
	return true

# 1. Pengecekan Kondisi: Aktif jika HP <= persentase batas dan belum pernah digunakan
func is_performable() -> bool:
	var active_enemy = enemy if enemy else _get_enemy()
	if not active_enemy or not active_enemy.stats or already_used:
		return false
		
	# Menangani format desimal (0.5) maupun persen (50.0)
	var pct = min_hp_percentage
	if pct <= 1.0 and pct > 0.0:
		pct = pct * 100.0
	var health_threshold = active_enemy.stats.max_health * (pct / 100.0)
	return active_enemy.stats.health <= health_threshold

func _get_enemy() -> Enemy:
	if owner is Enemy:
		return owner as Enemy
	var p = get_parent()
	while p:
		if p is Enemy:
			return p as Enemy
		p = p.get_parent()
	return null

# 2. Orkestrasi Buff
func perform_action(p_enemy: Enemy, _player: Node) -> void:
	Events.enemy_buff_used.emit()
	# Aturan Gameplay: Tambahkan buff strength melalui sistem status
	p_enemy.stats.apply_status(Stats.STRENGTH_STATUS_RES, strength_amount)
	already_used = true
	
	# Delegasi Visual: Minta musuh memutar visual buff dan tunggu sampai animasi tuntas
	await p_enemy.play_buff_animation()
	
	# Lapor ke Turn Manager bahwa giliran selesai
	enemy_action_completed.emit()

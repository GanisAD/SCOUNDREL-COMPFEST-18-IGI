class_name DamageContext
extends RefCounted

enum DamageType {
	NORMAL,
	BLUNT
}

var base_damage: int = 0
var attacker_stats: Resource
var receiver_stats: Resource
var damage_type: DamageType = DamageType.NORMAL
var block_pierce_ratio: float = 0.0 # 0.0 = normal, 0.8 = 80% pierce, 1.0 = full bypass

# Bucket 1: Bonus datar yang ikut dikali Strength / Weakened / Vulnerable (contoh: Charge)
var pre_mult_bonus: float = 0.0

# Bucket 2: Kumpulan pengali fase penyerang & penerima
var attacker_multipliers: Array[float] = []
var receiver_multipliers: Array[float] = []

# Bucket 3: Bonus damage independen (terpisah dari base damage, Strength, Weakened, Vulnerable)
var independent_bonus: float = 0.0

func _init(p_base: int, p_attacker: Resource, p_receiver: Resource) -> void:
	base_damage = p_base
	attacker_stats = p_attacker
	receiver_stats = p_receiver

func get_final_damage() -> int:
	var dmg: float = float(base_damage) + pre_mult_bonus

	for mult in attacker_multipliers:
		dmg *= mult
	for mult in receiver_multipliers:
		dmg *= mult

	dmg += independent_bonus
	return max(0, roundi(dmg))

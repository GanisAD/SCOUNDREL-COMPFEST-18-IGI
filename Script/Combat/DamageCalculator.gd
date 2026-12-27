## Utility orkestrator kalkulasi damage berbasis pipeline kontainer (DamageContext).
class_name DamageCalculator
extends RefCounted

## Wrapper kompatibilitas agar pemanggil lama (DamageEffect, EnemyAttack, IntentUI) tetap berjalan.
static func calculate_damage(base_damage: int, attacker_stats: Resource, receiver_stats: Resource) -> int:
	var ctx := DamageContext.new(base_damage, attacker_stats, receiver_stats)
	return calculate(ctx)

## Entry point utama berbasis pipeline kontainer.
static func calculate(ctx: DamageContext) -> int:
	if ctx == null:
		return 0

	# === FASE DAMAGE TYPE ===
	if ctx.damage_type != null:
		ctx.damage_type.apply_modifier(ctx)

	# === FASE PENYERANG (ATTACKER) ===
	if ctx.attacker_stats and ctx.attacker_stats.has_method("apply_outgoing_damage_modifiers"):
		ctx.attacker_stats.apply_outgoing_damage_modifiers(ctx)

	# === FASE PENERIMA (RECEIVER) ===
	if ctx.receiver_stats and ctx.receiver_stats.has_method("apply_incoming_damage_modifiers"):
		ctx.receiver_stats.apply_incoming_damage_modifiers(ctx)

	return ctx.get_final_damage()

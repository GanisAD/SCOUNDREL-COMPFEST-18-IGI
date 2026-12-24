class_name VulnerableStatusData
extends StatusData

const VULNERABLE_MULTIPLIER: float = 1.5

func modify_incoming_damage(ctx: DamageContext, stacks: int) -> void:
	if stacks > 0:
		ctx.receiver_multipliers.append(VULNERABLE_MULTIPLIER)

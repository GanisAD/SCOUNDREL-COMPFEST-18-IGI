class_name WeakenedStatusData
extends StatusData

const WEAKENED_MODIFIER_PER_STACK: float = 0.10

func modify_outgoing_damage(ctx: DamageContext, stacks: int) -> void:
	if stacks > 0:
		ctx.attacker_multipliers.append(max(0.1, 1.0 - (stacks * WEAKENED_MODIFIER_PER_STACK)))

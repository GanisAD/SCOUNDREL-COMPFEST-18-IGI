class_name StrengthStatusData
extends StatusData

const STRENGTH_MODIFIER_PER_STACK: float = 0.25

func modify_outgoing_damage(ctx: DamageContext, stacks: int) -> void:
	if stacks > 0:
		ctx.attacker_multipliers.append(1.0 + (stacks * STRENGTH_MODIFIER_PER_STACK))

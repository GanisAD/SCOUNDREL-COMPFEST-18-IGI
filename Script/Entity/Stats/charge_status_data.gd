class_name ChargeStatusData
extends StatusData

const CHARGE_BONUS_PER_STACK: float = 1.0

func modify_outgoing_damage(ctx: DamageContext, stacks: int) -> void:
	if stacks > 0:
		ctx.pre_mult_bonus += float(stacks) * CHARGE_BONUS_PER_STACK

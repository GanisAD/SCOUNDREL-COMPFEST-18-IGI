class_name BleedingStatusData
extends StatusData

func modify_incoming_damage(ctx: DamageContext, stacks: int) -> void:
	if stacks > 0:
		ctx.independent_bonus += float(stacks)

class_name BleedingStatusData
extends StatusData

static func get_alive_enemy_count(tree: SceneTree = null) -> int:
	if not tree:
		tree = Engine.get_main_loop() as SceneTree
	if not tree:
		return 0
	var count: int = 0
	for node in tree.get_nodes_in_group("enemies"):
		if is_instance_valid(node) and "stats" in node and node.stats and node.stats.health > 0:
			count += 1
	return count

static func calculate_bonus(stacks: int, tree: SceneTree = null) -> int:
	if stacks <= 0:
		return 0
	var extra_enemies: int = maxi(0, get_alive_enemy_count(tree) - 1)
	return stacks + extra_enemies

func modify_incoming_damage(ctx: DamageContext, stacks: int) -> void:
	if stacks > 0:
		ctx.independent_bonus += float(calculate_bonus(stacks))

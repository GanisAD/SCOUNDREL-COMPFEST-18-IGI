class_name DamageEffect
extends Effect

@export var amount: int = 0
@export var repeats: int = 1
@export var delay_between_hits: float = 0.18

func execute(targets: Array[Node], player: Node) -> void:
	var attacker_stats = null
	if player:
		if "character_stats" in player:
			attacker_stats = player.character_stats
		elif "stats" in player:
			attacker_stats = player.stats

	var tree: SceneTree = null
	if is_instance_valid(player) and player.is_inside_tree():
		tree = player.get_tree()
	else:
		tree = Engine.get_main_loop() as SceneTree

	for i in range(repeats):
		for target in targets:
			if not is_instance_valid(target) or not target.has_method("take_damage"):
				continue

			var receiver_stats = null
			if "character_stats" in target:
				receiver_stats = target.character_stats
			elif "stats" in target:
				receiver_stats = target.stats

			if receiver_stats and receiver_stats.health <= 0:
				continue

			var bleeding_bonus: int = 0
			if receiver_stats and receiver_stats.has_method("get_status_stacks"):
				bleeding_bonus = receiver_stats.get_status_stacks(&"bleeding")

			var final_damage: int = DamageCalculator.calculate_damage(amount, attacker_stats, receiver_stats)
			target.take_damage(final_damage, bleeding_bonus)

		if i < repeats - 1 and delay_between_hits > 0.0 and tree:
			await tree.create_timer(delay_between_hits).timeout

	if attacker_stats and attacker_stats.has_method("remove_status"):
		attacker_stats.remove_status(&"charge")

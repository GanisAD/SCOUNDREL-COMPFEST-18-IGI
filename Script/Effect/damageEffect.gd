class_name DamageEffect
extends Effect

@export var amount: int = 0
@export var repeats: int = 1
@export var delay_between_hits: float = 0.18
@export var damage_type: DamageTypeData
@export_range(0.0, 1.0, 0.05) var block_pierce_ratio: float = 0.0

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

	var ph: Node = Engine.get_main_loop().root.get_node_or_null("PlayerHandler") if Engine.get_main_loop() else null
	var is_player_attack: bool = player != null and (player.is_in_group("player") or player == ph)

	for i in range(repeats):
		var hit_any := false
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

			hit_any = true
			var bleeding_bonus: int = 0
			if receiver_stats and receiver_stats.has_method("get_status_stacks"):
				bleeding_bonus = BleedingStatusData.calculate_bonus(receiver_stats.get_status_stacks(&"bleeding"), tree)

			var ctx := DamageContext.new(amount, attacker_stats, receiver_stats)
			ctx.damage_type = damage_type
			ctx.block_pierce_ratio = maxf(block_pierce_ratio, damage_type.default_block_pierce_ratio) if damage_type else block_pierce_ratio
			var final_damage: int = DamageCalculator.calculate(ctx)
			target.take_damage(final_damage, bleeding_bonus, ctx.block_pierce_ratio)

		if i > 0 and hit_any and is_player_attack and ph:
			Events.weapon_used.emit(ph.get_equipped_weapon())

		if i < repeats - 1 and delay_between_hits > 0.0 and tree:
			await tree.create_timer(delay_between_hits).timeout

	if attacker_stats and attacker_stats.has_method("remove_status"):
		attacker_stats.remove_status(&"charge")

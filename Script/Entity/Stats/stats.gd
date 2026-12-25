extends Resource
class_name Stats 

# Sinyal global internal untuk memberi tahu UI agar mendesain ulang teks HP/Block secara realtime 
signal stats_changed 

enum BlockResetType {
	RESET_ALL,    # Default: Block kembali ke 0 setiap giliran
	RETAIN_ALL,   # Golem: Block tidak pernah di-reset (terus menumpuk)
	DECAY_HALF    # Opsi masa depan: Block berkurang 50% per giliran
}


@export_group("Visual & Base Config")
@export var max_health: int = 35 
@export var art: Texture2D # Sprite visual karakter

@export_group("Defense Rules")
@export var block_reset_type: BlockResetType = BlockResetType.RESET_ALL

# Menggunakan pola Setter bawaan Godot 4 agar setiap perubahan angka langsung memicu pembaruan UI 
var health: int : set = set_health 
var block: int : set = set_block 
# { &"status_id": { "data": StatusData, "stacks": int } }
var active_statuses: Dictionary = {}

# Referensi resource status umum untuk kompatibilitas aksi musuh & debuff
const STRENGTH_STATUS_RES := preload("res://Data/Status/strength_status.tres")
const WEAKENED_STATUS_RES := preload("res://Data/Status/weakened_status.tres")

func set_health(value: int) -> void:
	health = clamp(value, 0, max_health) 
	stats_changed.emit() # UI akan langsung mendeteksi sinyal ini 

func set_block(value: int) -> void:
	block = max(0, value) 
	stats_changed.emit() 
	
# Fungsi terenkapsulasi untuk dipanggil oleh Turn Manager / Handler
func reset_block() -> void:
	match block_reset_type:
		BlockResetType.RESET_ALL:
			self.block = 0
		BlockResetType.RETAIN_ALL:
			pass # Biarkan nilai block tetap utuh dan menumpuk
		BlockResetType.DECAY_HALF:
			self.block = floori(block / 2.0) 


# Fungsi matematika generik untuk kalkulasi pengurangan HP saat terkena serangan kartu/musuh 
func take_damage(amount: int, pierce_ratio: float = 0.0) -> void:
	if amount <= 0:
		return

	var clamped_pierce := clampf(pierce_ratio, 0.0, 1.0)
	var pierced_damage := roundi(amount * clamped_pierce)
	var blockable_damage := amount - pierced_damage

	var remaining_after_block := clampi(blockable_damage - block, 0, blockable_damage)
	self.block = clampi(block - blockable_damage, 0, block)

	var total_hp_damage := pierced_damage + remaining_after_block
	self.health = clampi(health - total_hp_damage, 0, max_health)

func apply_status(status_data: StatusData, stacks: int) -> void:
	if status_data == null or stacks <= 0:
		return

	var status_id := status_data.id
	if active_statuses.has(status_id):
		active_statuses[status_id]["stacks"] += stacks
	else:
		active_statuses[status_id] = {
			"data": status_data,
			"stacks": stacks
		}

	stats_changed.emit()

func get_status_stacks(status_id: StringName) -> int:
	if active_statuses.has(status_id):
		return int(active_statuses[status_id]["stacks"])
	return 0

func remove_status(status_id: StringName) -> void:
	if active_statuses.has(status_id):
		active_statuses.erase(status_id)
		stats_changed.emit()

func tick_statuses(timing: StatusData.TriggerTiming) -> int:
	var total_dot_damage := 0
	var changed := false

	for status_id in active_statuses.keys():
		var entry: Dictionary = active_statuses[status_id]
		var data: StatusData = entry.get("data") as StatusData
		if data == null or data.trigger_timing != timing:
			continue

		var current_stacks: int = int(entry.get("stacks", 0))
		data.on_tick(self, current_stacks)

		if data.deals_damage_on_trigger and current_stacks > 0:
			if data.bypasses_block:
				self.health -= current_stacks
			else:
				take_damage(current_stacks)
			total_dot_damage += current_stacks
			changed = true

		match data.decay_mode:
			StatusData.DecayMode.DECAY_BY_ONE:
				entry["stacks"] = int(entry.get("stacks", 0)) - 1
				if entry["stacks"] <= 0:
					active_statuses.erase(status_id)
				changed = true
			StatusData.DecayMode.CLEAR_ON_TRIGGER:
				active_statuses.erase(status_id)
				changed = true
			StatusData.DecayMode.NONE:
				pass

	if changed:
		stats_changed.emit()

	return total_dot_damage

func apply_outgoing_damage_modifiers(ctx: DamageContext) -> void:
	for entry in active_statuses.values():
		var data: StatusData = entry.get("data") as StatusData
		if data != null:
			data.modify_outgoing_damage(ctx, int(entry.get("stacks", 0)))

func apply_incoming_damage_modifiers(ctx: DamageContext) -> void:
	for entry in active_statuses.values():
		var data: StatusData = entry.get("data") as StatusData
		if data != null:
			data.modify_incoming_damage(ctx, int(entry.get("stacks", 0)))

func create_instance() -> Resource:
	var instance: Stats = self.duplicate()
	instance.health = max_health
	instance.block = 0
	instance.active_statuses = {}
	return instance

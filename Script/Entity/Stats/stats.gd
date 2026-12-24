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
var charge_stacks: int = 0 : set = _set_charge_stacks
var bleeding_stacks: int = 0 : set = _set_bleeding_stacks
var active_statuses: Dictionary = {}

const STRENGTH_STATUS_RES := preload("res://Data/Status/strength_status.tres")
const WEAKENED_STATUS_RES := preload("res://Data/Status/weakened_status.tres")

var strength_stacks: int :
	get:
		return get_status_stacks(&"strength")
	set(value):
		set_strength_stacks(value)

var weakened_stacks: int :
	get:
		return get_status_stacks(&"weakened")
	set(value):
		set_weakened_stacks(value)

func set_strength_stacks(value: int) -> void:
	_set_status_stacks(STRENGTH_STATUS_RES, value)

func set_weakened_stacks(value: int) -> void:
	_set_status_stacks(WEAKENED_STATUS_RES, value)

func _set_status_stacks(status_data: StatusData, value: int) -> void:
	if status_data == null:
		return
	var clamped := maxi(0, value)
	if clamped == 0:
		remove_status(status_data.id)
	else:
		active_statuses[status_data.id] = {
			"data": status_data,
			"stacks": clamped
		}
		stats_changed.emit()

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
func take_damage(amount: int) -> void:
	if amount <= 0:
		return
		
	# Aturan dasar roguelike card game: kurangi Armor/Block terlebih dahulu 
	if block > 0:
		var damage_mitigated = min(block, amount)
		block -= damage_mitigated
		amount -= damage_mitigated
		
	# Sisa damage yang lolos dari Block baru memotong HP asli 
	if amount > 0:
		health -= amount

func _set_charge_stacks(value: int) -> void:
	charge_stacks = maxi(0, value) # Pastikan tidak pernah minus
	stats_changed.emit()

func consume_charge() -> void:
	if charge_stacks > 0:
		self.charge_stacks = 0

func _set_bleeding_stacks(value: int) -> void:
	bleeding_stacks = maxi(0, value)
	stats_changed.emit()

func decay_bleeding(amount: int = 1) -> void:
	if bleeding_stacks > 0:
		self.bleeding_stacks -= amount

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

		if data.deals_damage_on_trigger:
			var dmg: int = int(entry.get("stacks", 0))
			if dmg > 0:
				if data.bypasses_block:
					self.health -= dmg
				else:
					take_damage(dmg)
				total_dot_damage += dmg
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
	# 1. Iterasi seluruh status aktif berbasis StatusData (jika sudah tersedia)
	if "active_statuses" in self:
		for entry in active_statuses.values():
			if entry.has("data") and entry.data and entry.data.has_method("modify_outgoing_damage"):
				entry.data.modify_outgoing_damage(ctx, entry.stacks)

	# 2. Fallback transisi legacy (hapus setelah migrasi penuh ke StatusData)
	if "charge_stacks" in self and charge_stacks > 0:
		ctx.pre_mult_bonus += float(charge_stacks) * 1.0
	if not ("active_statuses" in self and active_statuses.has(&"strength")):
		if "strength_stacks" in self and strength_stacks > 0:
			ctx.attacker_multipliers.append(1.0 + (strength_stacks * 0.25))
	if not ("active_statuses" in self and active_statuses.has(&"weakened")):
		if "weakened_stacks" in self and weakened_stacks > 0:
			ctx.attacker_multipliers.append(max(0.1, 1.0 - (weakened_stacks * 0.10)))

func apply_incoming_damage_modifiers(ctx: DamageContext) -> void:
	# 1. Iterasi seluruh status aktif berbasis StatusData (jika sudah tersedia)
	if "active_statuses" in self:
		for entry in active_statuses.values():
			if entry.has("data") and entry.data and entry.data.has_method("modify_incoming_damage"):
				entry.data.modify_incoming_damage(ctx, entry.stacks)

	# Bonus damage konstan dari Bleeding (tetap tertahan oleh Block)
	if "bleeding_stacks" in self and bleeding_stacks > 0:
		ctx.independent_bonus += float(bleeding_stacks)

	# 2. Fallback transisi legacy (hapus setelah migrasi penuh ke StatusData)
	if not ("active_statuses" in self and active_statuses.has(&"vulnerable")):
		if "vulnerable_stacks" in self:
			var vul_stacks: int = int(get("vulnerable_stacks"))
			if vul_stacks > 0:
				ctx.receiver_multipliers.append(1.5)

func create_instance() -> Resource:
	var instance: Stats = self.duplicate()
	instance.health = max_health
	instance.block = 0
	instance.bleeding_stacks = 0
	instance.active_statuses = {}
	return instance

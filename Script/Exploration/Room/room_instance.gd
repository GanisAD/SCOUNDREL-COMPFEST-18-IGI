# room_instance.gd
class_name RoomInstance
extends RefCounted

var base_data: RoomData
var resolved_item: ItemData = null
var resolved_encounter: EncounterData = null
var is_altar_used: bool = false

func _init(data: RoomData) -> void:
	base_data = data
	_roll_content()

func _roll_content() -> void:
	match base_data.room_type:
		RoomType.Type.DIAMOND, RoomType.Type.HEART, RoomType.Type.SPADE:
			if not base_data.possible_item_pool.is_empty():
				# Bisa pakai GameManager.rng kalau sudah pakai sistem seed
				resolved_item = base_data.possible_item_pool.pick_random()
		RoomType.Type.CLUB:
			if not base_data.possible_monster_encounters.is_empty():
				resolved_encounter = base_data.possible_monster_encounters.pick_random()

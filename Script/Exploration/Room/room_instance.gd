# room_instance.gd
class_name RoomInstance
extends RefCounted

var base_data: RoomData
var resolved_item: ItemData = null
var resolved_encounter: EncounterData = null
var is_altar_used: bool = false

func _init(data: RoomData, override_encounter: EncounterData = null, override_item: ItemData = null) -> void:
	base_data = data
	if override_encounter != null:
		resolved_encounter = override_encounter
	if override_item != null:
		resolved_item = override_item
	_roll_content()

func _roll_content() -> void:
	match base_data.room_type:
		RoomType.Type.DIAMOND, RoomType.Type.HEART, RoomType.Type.SPADE:
			if resolved_item == null and not base_data.possible_item_pool.is_empty():
				# Legacy / Fallback pool (dipakai jika override_item tidak diberikan)
				resolved_item = base_data.possible_item_pool.pick_random()
		RoomType.Type.CLUB:
			if resolved_encounter == null and not base_data.possible_monster_encounters.is_empty():
				# Legacy / Fallback pool (dipakai jika override_encounter tidak diberikan)
				resolved_encounter = base_data.possible_monster_encounters.pick_random()

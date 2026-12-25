# floor_segment.gd
class_name FloorSegment
extends Node

@export_category("Segment Settings")
@export var segment_name: String = "Early Floors"
@export var min_floor: int = 1
@export var max_floor: int = 4

var entries: Array[SegmentRoomEntry] = []
var total_weight: float = 0.0


func _ready() -> void:
	setup()


func setup() -> void:
	entries.clear()
	total_weight = 0.0

	if min_floor > max_floor:
		push_warning("FloorSegment '%s': min_floor (%d) lebih besar dari max_floor (%d)!" % [segment_name, min_floor, max_floor])

	for child in get_children():
		if child is SegmentRoomEntry:
			if child.room_data == null:
				push_warning("FloorSegment '%s': SegmentRoomEntry '%s' tidak memiliki room_data!" % [segment_name, child.name])
				continue
			if child.weight <= 0.0:
				continue
			total_weight += child.weight
			child.accumulated_weight = total_weight
			entries.append(child)

	if entries.is_empty() or total_weight <= 0.0:
		push_warning("FloorSegment '%s' (Lt.%d-%d): Tidak ada entry valid dengan weight > 0.0!" % [segment_name, min_floor, max_floor])


func is_floor_in_segment(floor_num: int) -> bool:
	return floor_num >= min_floor and floor_num <= max_floor


func pick_random_room(rng: RandomNumberGenerator = null) -> RoomData:
	if entries.is_empty() or total_weight <= 0.0:
		return null

	var roll: float
	if rng != null:
		roll = rng.randf_range(0.0, total_weight)
	else:
		roll = randf_range(0.0, total_weight)

	for entry in entries:
		if roll <= entry.accumulated_weight:
			return entry.room_data

	return entries.back().room_data # Fallback aman jika terjadi pembulatan float

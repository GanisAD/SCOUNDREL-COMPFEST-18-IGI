# room_segment_manager.gd
class_name RoomSegmentManager
extends Node

var segments: Array[FloorSegment] = []


func _ready() -> void:
	setup_segments()


func setup_segments() -> void:
	segments.clear()

	for child in get_children():
		if child is FloorSegment:
			child.setup()
			segments.append(child)

	if segments.is_empty():
		push_warning("RoomSegmentManager: Tidak ada child FloorSegment yang ditemukan!")
		return

	# Cek tumpang tindih (overlap) rentang lantai antar segmen
	for i in range(segments.size()):
		var seg_a: FloorSegment = segments[i]
		for j in range(i + 1, segments.size()):
			var seg_b: FloorSegment = segments[j]
			if seg_a.min_floor <= seg_b.max_floor and seg_b.min_floor <= seg_a.max_floor:
				push_warning(
					"RoomSegmentManager: Rentang lantai overlap antara '%s' (Lt.%d-%d) dan '%s' (Lt.%d-%d)!" % [
						seg_a.segment_name, seg_a.min_floor, seg_a.max_floor,
						seg_b.segment_name, seg_b.min_floor, seg_b.max_floor
					]
				)


func get_segment_for_floor(floor_num: int) -> FloorSegment:
	for seg in segments:
		if seg.is_floor_in_segment(floor_num):
			return seg
	return null


func roll_room_for_floor(floor_num: int, rng: RandomNumberGenerator = null) -> RoomData:
	var seg: FloorSegment = get_segment_for_floor(floor_num)
	if seg == null:
		push_warning("RoomSegmentManager: Tidak ada FloorSegment yang mencakup lantai %d!" % floor_num)
		return null
	return seg.pick_random_room(rng)


func roll_encounter_for_floor(floor_num: int, rng: RandomNumberGenerator = null) -> EncounterData:
	var seg: FloorSegment = get_segment_for_floor(floor_num)
	if seg == null:
		push_warning("RoomSegmentManager: Tidak ada FloorSegment yang mencakup lantai %d untuk encounter!" % floor_num)
		return null
	return seg.pick_random_encounter(rng)


func roll_item_for_floor(floor_num: int, room_type: RoomType.Type, rng: RandomNumberGenerator = null) -> ItemData:
	var seg: FloorSegment = get_segment_for_floor(floor_num)
	if seg == null:
		push_warning("RoomSegmentManager: Tidak ada FloorSegment yang mencakup lantai %d untuk item!" % floor_num)
		return null
	return seg.pick_random_item(room_type, rng)

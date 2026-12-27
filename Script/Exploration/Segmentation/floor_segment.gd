# floor_segment.gd
class_name FloorSegment
extends Node

@export_category("Segment Settings")
@export var segment_name: String = "Early Floors"
@export var min_floor: int = 1
@export var max_floor: int = 4

@export_category("Weight Containers (Optional)")
## Jika dikosongkan, FloorSegment akan memindai child langsungnya sendiri.
@export var room_weights_node: Node
## Jika dikosongkan, FloorSegment akan memindai child langsungnya sendiri.
@export var encounter_weights_node: Node
## Jika dikosongkan, FloorSegment akan memindai child langsungnya sendiri.
@export var item_weights_node: Node

var entries: Array[SegmentRoomEntry] = []
var total_weight: float = 0.0

var encounter_entries: Array[SegmentEncounterEntry] = []
var total_encounter_weight: float = 0.0

## Key: RoomType.Type, Value: Array[SegmentItemEntry]
var item_entries: Dictionary = {}
## Key: RoomType.Type, Value: float
var total_item_weights: Dictionary = {}


func _ready() -> void:
	setup()


func setup() -> void:
	entries.clear()
	total_weight = 0.0
	encounter_entries.clear()
	total_encounter_weight = 0.0
	item_entries.clear()
	total_item_weights.clear()

	if min_floor > max_floor:
		push_warning("FloorSegment '%s': min_floor (%d) lebih besar dari max_floor (%d)!" % [segment_name, min_floor, max_floor])

	var room_source: Node = room_weights_node if room_weights_node != null else self
	for child in room_source.get_children():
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
		push_warning("FloorSegment '%s' (Lt.%d-%d): Tidak ada SegmentRoomEntry valid dengan weight > 0.0!" % [segment_name, min_floor, max_floor])

	var encounter_source: Node = encounter_weights_node if encounter_weights_node != null else self
	for child in encounter_source.get_children():
		if child is SegmentEncounterEntry:
			if child.encounter_data == null:
				push_warning("FloorSegment '%s': SegmentEncounterEntry '%s' tidak memiliki encounter_data!" % [segment_name, child.name])
				continue
			if child.weight <= 0.0:
				continue
			total_encounter_weight += child.weight
			child.accumulated_weight = total_encounter_weight
			encounter_entries.append(child)

	if encounter_entries.is_empty() or total_encounter_weight <= 0.0:
		push_warning("FloorSegment '%s' (Lt.%d-%d): Tidak ada SegmentEncounterEntry valid dengan weight > 0.0! (Akan fallback ke RoomData.possible_monster_encounters)" % [segment_name, min_floor, max_floor])

	var item_source: Node = item_weights_node if item_weights_node != null else self
	for child in item_source.get_children():
		if child is SegmentItemEntry:
			if child.item_data == null:
				push_warning("FloorSegment '%s': SegmentItemEntry '%s' tidak memiliki item_data!" % [segment_name, child.name])
				continue
			if child.weight <= 0.0:
				continue
			var r_type: RoomType.Type = child.room_type
			if not item_entries.has(r_type):
				item_entries[r_type] = []
				total_item_weights[r_type] = 0.0
			var new_total: float = total_item_weights[r_type] + child.weight
			total_item_weights[r_type] = new_total
			child.accumulated_weight = new_total
			item_entries[r_type].append(child)


func is_floor_in_segment(floor_num: int) -> bool:
	return floor_num >= min_floor and floor_num <= max_floor


func pick_random_room(rng: RandomNumberGenerator = null) -> RoomData:
	if entries.is_empty() or total_weight <= 0.0:
		return null

	var roll: float = rng.randf_range(0.0, total_weight) if rng != null else randf_range(0.0, total_weight)
	for entry in entries:
		if roll <= entry.accumulated_weight:
			return entry.room_data

	return entries.back().room_data # Fallback aman jika terjadi pembulatan float


func pick_random_encounter(rng: RandomNumberGenerator = null) -> EncounterData:
	if encounter_entries.is_empty() or total_encounter_weight <= 0.0:
		return null

	var roll: float = rng.randf_range(0.0, total_encounter_weight) if rng != null else randf_range(0.0, total_encounter_weight)
	for entry in encounter_entries:
		if roll <= entry.accumulated_weight:
			return entry.encounter_data

	return encounter_entries.back().encounter_data # Fallback aman jika terjadi pembulatan float


func pick_random_item(room_type: RoomType.Type, rng: RandomNumberGenerator = null) -> ItemData:
	if not item_entries.has(room_type):
		return null
	var type_entries: Array = item_entries[room_type]
	var type_total: float = total_item_weights.get(room_type, 0.0)
	if type_entries.is_empty() or type_total <= 0.0:
		return null

	var roll: float = rng.randf_range(0.0, type_total) if rng != null else randf_range(0.0, type_total)
	for entry in type_entries:
		if roll <= entry.accumulated_weight:
			return entry.item_data

	return type_entries.back().item_data # Fallback aman jika terjadi pembulatan float

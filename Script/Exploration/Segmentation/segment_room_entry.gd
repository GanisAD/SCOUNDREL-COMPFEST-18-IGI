# segment_room_entry.gd
class_name SegmentRoomEntry
extends Node

@export_category("Room Settings")
@export var room_data: RoomData

@export_category("Spawn Weight Settings")
@export_range(0.0, 100.0, 0.1) var weight: float = 1.0

# Akumulasi bobot yang dihitung oleh FloorSegment.setup() secara dinamis
var accumulated_weight: float = 0.0

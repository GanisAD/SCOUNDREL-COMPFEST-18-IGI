# segment_item_entry.gd
class_name SegmentItemEntry
extends Node

@export_category("Item Settings")
@export var item_data: ItemData
## Tipe ruangan tempat item ini boleh muncul (DIAMOND, HEART, SPADE)
@export var room_type: RoomType.Type = RoomType.Type.DIAMOND

@export_category("Spawn Weight Settings")
@export_range(0.0, 100.0, 0.1) var weight: float = 1.0

# Akumulasi bobot yang dihitung oleh FloorSegment.setup() secara dinamis
var accumulated_weight: float = 0.0

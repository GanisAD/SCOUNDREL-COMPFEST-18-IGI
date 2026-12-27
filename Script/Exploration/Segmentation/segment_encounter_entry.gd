# segment_encounter_entry.gd
class_name SegmentEncounterEntry
extends Node

@export_category("Encounter Settings")
@export var encounter_data: EncounterData

@export_category("Spawn Weight Settings")
@export_range(0.0, 100.0, 0.1) var weight: float = 1.0

# Akumulasi bobot yang dihitung oleh FloorSegment.setup() secara dinamis
var accumulated_weight: float = 0.0

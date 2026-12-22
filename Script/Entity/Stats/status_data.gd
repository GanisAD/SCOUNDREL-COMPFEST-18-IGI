class_name StatusData
extends Resource

enum Type { BUFF, DEBUFF }
enum TriggerTiming { NONE, TURN_START, TURN_END }
enum DecayMode { NONE, DECAY_BY_ONE, CLEAR_ON_TRIGGER }

@export var id: StringName
@export var display_name: String
@export var icon: Texture2D
@export var type: Type = Type.DEBUFF
@export var trigger_timing: TriggerTiming = TriggerTiming.TURN_START
@export var decay_mode: DecayMode = DecayMode.DECAY_BY_ONE
@export var deals_damage_on_trigger: bool = false
@export var bypasses_block: bool = true

class_name DamageTypeData
extends Resource

@export var id: StringName = &"normal"
@export var display_name: String = "Normal"
@export var icon: Texture2D
@export var color: Color = Color.WHITE
@export_range(0.0, 1.0, 0.05) var default_block_pierce_ratio: float = 0.0

## Hook untuk memodifikasi konteks damage (bisa di-override oleh subclass DamageTypeData baru).
func apply_modifier(_ctx: DamageContext) -> void:
	pass

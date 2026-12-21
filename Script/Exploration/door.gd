## Komponen interaktif pintu dungeon pada fase eksplorasi (Explore Scene).
## Mengelola status pintu (LOCKED, AVAILABLE, DISABLED) dan memancarkan sinyal saat dipilih pemain.
class_name Door
extends Control

## Dipancarkan saat pintu diklik oleh pemain untuk memasuki ruangan.
signal door_selected(room_data: RoomInstance, index: int)

enum State { LOCKED, AVAILABLE, DISABLED }

@export var possible_rooms: Array[RoomData] = []
@onready var icon_frame : TextureRect = $IconFrame

var current_state: State = State.AVAILABLE
var assigned_room_data: RoomInstance
var door_index: int = 0

func _ready() -> void:
	# Hubungkan sinyal mouse bawaan Control
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	gui_input.connect(_on_gui_input)
	
	# generate_random_room()

func set_room_data(data: RoomInstance) -> void:
	assigned_room_data = data
	update_visual()

func generate_random_room() -> RoomInstance:
	if possible_rooms.is_empty():
		return null
	
	assigned_room_data = RoomInstance.new(possible_rooms.pick_random())
	update_visual()
	return assigned_room_data

func set_door_state(new_state: State) -> void:
	current_state = new_state
	match current_state:
		State.LOCKED:
			mouse_filter = Control.MOUSE_FILTER_STOP
			modulate = Color(0.4, 0.4, 0.4)
		State.AVAILABLE:
			modulate = Color.WHITE
			mouse_filter = Control.MOUSE_FILTER_STOP
		State.DISABLED:
			modulate = Color(0.3, 0.3, 0.3)
			mouse_filter = Control.MOUSE_FILTER_IGNORE
			scale = Vector2.ONE

func _on_mouse_entered() -> void:
	if current_state == State.AVAILABLE:
		# Animasi Hover Sederhana (Tweening scale)
		create_tween().tween_property(self, "scale", Vector2(1.05, 1.05), 0.1)

func _on_mouse_exited() -> void:
	if current_state == State.AVAILABLE:
		create_tween().tween_property(self, "scale", Vector2.ONE, 0.1)


func update_visual() -> void:
	if icon_frame and assigned_room_data and assigned_room_data.base_data:
		icon_frame.texture = assigned_room_data.base_data.room_icon

func _on_gui_input(event: InputEvent) -> void:
	if current_state != State.AVAILABLE:
		return
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		set_door_state(State.DISABLED)
		door_selected.emit(assigned_room_data, door_index)

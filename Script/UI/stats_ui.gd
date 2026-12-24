## Komponen UI generik (reusable) untuk menampilkan Health Bar, Armor/Block, dan Status aktif.
## Digunakan bersama oleh Player HUD di BattleUI maupun melekat pada setiap instance musuh (Enemy).
## Bekerja secara reaktif dengan mendengarkan sinyal stats_changed dari resource Stats.
class_name StatsUI
extends Control

## Resource Stats (CharacterStats atau EnemyStats) yang diikatkan ke HUD ini.
var stats: Stats : set = set_stats

@export var hide_block_when_zero: bool = true
@export var status_icon_scene: PackedScene = preload("res://Scene/Components/UI/status_icon_ui.tscn")

@onready var hp_bar: Range = $HPBar
@onready var hp_label: Label = get_node_or_null("HPLabel") if has_node("HPLabel") else (get_node_or_null("HPBar/HPLabel") if has_node("HPBar/HPLabel") else null)
@onready var block_container: Control = get_node_or_null("BlockContainer")
@onready var block_label: Label = get_node_or_null("BlockContainer/BlockLabel") if has_node("BlockContainer/BlockLabel") else get_node_or_null("BlockLabel")
@onready var status_container: HBoxContainer = get_node_or_null("%StatusContainer") as HBoxContainer

var _status_icons: Dictionary = {}

func _ready() -> void:
	# Memastikan UI diperbarui begitu node siap di Scene Tree
	update_hud()

func set_stats(value: Stats) -> void:
	if stats and stats.stats_changed.is_connected(update_hud):
		stats.stats_changed.disconnect(update_hud)

	if stats != value:
		_clear_status_icons()

	stats = value

	if stats:
		if not stats.stats_changed.is_connected(update_hud):
			stats.stats_changed.connect(update_hud)
		update_hud()

func update_hud() -> void:
	# Jika node belum _ready atau stats kosong, hentikan fungsi agar tidak crash
	if not stats or not is_node_ready(): 
		return
	
	if hp_bar:
		hp_bar.max_value = stats.max_health
		hp_bar.value = stats.health
		
	if hp_label:
		hp_label.text = "%d / %d" % [stats.health, stats.max_health]
	
	var has_block: bool = stats.block > 0
	var should_show_block: bool = has_block or not hide_block_when_zero
	
	if block_label:
		if block_container and has_node("BlockContainer/Icon"):
			block_label.text = "%d" % stats.block
		else:
			block_label.text = "Block: %d" % stats.block
			
	if block_container:
		block_container.visible = should_show_block
	elif block_label:
		block_label.visible = should_show_block
		
	if has_node("ManaLabel") and "mana" in stats:
		var mana_label = get_node("ManaLabel") as Label
		if mana_label:
			var max_mana_val = stats.max_mana if "max_mana" in stats else 3
			mana_label.text = "Mana: %d / %d" % [stats.mana, max_mana_val]

	_update_status_icons()

func _update_status_icons() -> void:
	if not status_container or not status_icon_scene:
		return

	var active_ids: Dictionary = {}
	for status_id in stats.active_statuses.keys():
		var entry: Dictionary = stats.active_statuses[status_id]
		var data: StatusData = entry.get("data") as StatusData
		var stacks: int = int(entry.get("stacks", 0))
		if data == null or stacks <= 0:
			continue

		active_ids[status_id] = true
		var icon_ui: StatusIconUI = _status_icons.get(status_id) as StatusIconUI
		if icon_ui == null or not is_instance_valid(icon_ui):
			icon_ui = status_icon_scene.instantiate() as StatusIconUI
			if icon_ui == null:
				continue
			status_container.add_child(icon_ui)
			_status_icons[status_id] = icon_ui
		icon_ui.setup(data, stacks)

	for cached_id in _status_icons.keys():
		if not active_ids.has(cached_id):
			var stale_icon: Node = _status_icons[cached_id]
			if is_instance_valid(stale_icon):
				stale_icon.queue_free()
			_status_icons.erase(cached_id)

func _clear_status_icons() -> void:
	for cached_id in _status_icons.keys():
		var stale_icon: Node = _status_icons[cached_id]
		if is_instance_valid(stale_icon):
			stale_icon.queue_free()
	_status_icons.clear()

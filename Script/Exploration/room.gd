# room.gd
class_name Room
extends Control

## Referensi RoomInstance aktif yang sedang dimuat di ruangan ini
var current_room_data: RoomInstance
@onready var forfeit : Forfeit = $ForfeitButton
@onready var altar : Altar = $AltarSprite
@onready var promptPanel : PromptPanel = $PromptPanel

func _ready() -> void:
	# Ambil data ruangan yang disimpan di GameManager
	var active_room = GameManager.current_room_data

	if forfeit:
		forfeit.forfeit_used.connect(_on_forfeit_used)
		update_forfeit_button_state()
	
	if promptPanel:
		promptPanel.yes_confirmation.connect(_on_prompt_yes_confirmed)

	if active_room:
		setup_room(active_room)

		
	

## Dipanggil saat pemain berpindah ke ruangan baru
func setup_room(room_instance: RoomInstance) -> void:
	current_room_data = room_instance
	
	if altar and current_room_data.base_data:
		altar.texture = current_room_data.base_data.room_altar

	# Memicu logika isi ruangan berdasarkan tipe ruangan
	if not altar:
		return

	if current_room_data.is_altar_used:
		altar.set_altar_state(Altar.State.DISABLED)
		return
	
	match current_room_data.base_data.room_type:
		RoomType.Type.DIAMOND:
			altar.altar_used.connect(handle_weapon_room)
		RoomType.Type.HEART:
			altar.altar_used.connect(handle_potion_room)
		RoomType.Type.CLUB:
			altar.altar_used.connect(handle_monster_room)
		RoomType.Type.SPADE:
			altar.altar_used.connect(handle_tradeoff_room)

## Menampilkan senjata yang sudah dikunci pada RoomInstance
func handle_weapon_room() -> void:
	if current_room_data == null or current_room_data.is_altar_used:
		return

	var chosen_weapon: ItemData = current_room_data.resolved_item
	if chosen_weapon == null:
		return

	if PlayerHandler.is_item_duplicate(chosen_weapon):
		print("Item duplikat: ", chosen_weapon.name)
		# Tampilkan pesan info tanpa payload (payload = null)
		promptPanel.show_prompt("Altar ini menawarkan " + chosen_weapon.name + ",tetapi kamu sudah memilikinya!", null)
		return

	var prompt = "Apakah anda ingin mengganti senjata menjadi : " + chosen_weapon.name 
	promptPanel.show_prompt(prompt, chosen_weapon)

## Menampilkan potion yang sudah dikunci pada RoomInstance
func handle_potion_room() -> void:
	if current_room_data == null or current_room_data.is_altar_used:
		return

	var chosen_potion: ItemData = current_room_data.resolved_item
	if chosen_potion == null:
		promptPanel.show_prompt("Room tidak memiliki item, kembali?")
		return

	# Jika potion juga dibatasi dari duplikasi
	if PlayerHandler.is_item_duplicate(chosen_potion):
		print("Potion duplikat: ", chosen_potion.name)
		promptPanel.show_prompt("Altar ini berisi " + chosen_potion.name + ",tetapi kamu sudah membawanya!", null)
		return

	# Langsung ambil atau tampilkan konfirmasi sesuai alur game
	var prompt = "Apakah anda ingin menambah potion : " + chosen_potion.name 
	promptPanel.show_prompt(prompt, chosen_potion)

## Menampilkan musuh yang sudah dikunci pada RoomInstance
func handle_monster_room() -> void:
	if current_room_data == null or current_room_data.is_altar_used:
		return

	var chosen_encounter: EncounterData = current_room_data.resolved_encounter
	if chosen_encounter != null:
		print("Player akan bertarung dengan : ", chosen_encounter)
		promptPanel.show_prompt("Apakah anda yakin akan bertarung melawan monster ini ?", chosen_encounter)

func handle_tradeoff_room() -> void:
	if current_room_data == null or current_room_data.is_altar_used:
		return

	var chosen_item: ItemData = current_room_data.resolved_item
	if chosen_item == null:
		promptPanel.show_prompt("Room tidak memiliki trade-off, kembali?", null)
		return
	
	if PlayerHandler.is_item_duplicate(chosen_item):
		print("Debuff duplikat: ", chosen_item.name)
		promptPanel.show_prompt("Altar ini menawarkan kutukan " + chosen_item.name + ", tetapi kamu sudah memilikinya!", null)
		return

	var prompt = "Altar Pengorbanan: Menerima " + chosen_item.name + " ?\n" + chosen_item.description
	promptPanel.show_prompt(prompt, chosen_item)


func update_forfeit_button_state() -> void:
	if forfeit:
		var can_forfeit: bool = GameManager.can_forfeit()
		forfeit.disabled = not can_forfeit
		if not can_forfeit:
			forfeit.modulate = Color(0.5, 0.5, 0.5, 0.6)
		else:
			forfeit.modulate = Color.WHITE

func _on_forfeit_used() -> void:
	if GameManager.can_forfeit():
		GameManager.forfeit_current_room()
	else:
		push_warning("Room: Tombol forfeit ditekan tapi jatah forfeit sudah habis!")


func _on_battle_confirmed(_data = null) -> void:
	# SceneManager.change_scene(SceneManager.SceneID.COMBAT)
	GameManager.enter_battle_scene(_data)

func _on_prompt_yes_confirmed(payload = null) -> void:
	# Jika payload kosong, berarti dialog hanya notifikasi penolakan duplikat (tidak ada aksi)
	if payload == null:
		SceneManager.change_scene(SceneManager.SceneID.EXPLORE)
		return

	match current_room_data.base_data.room_type:
		RoomType.Type.CLUB:
			_on_battle_confirmed(payload)
			return
		RoomType.Type.DIAMOND, RoomType.Type.HEART, RoomType.Type.SPADE:
			if payload is ItemData:
				_on_loot_button_pressed(payload)
				return

func _on_loot_button_pressed(item: ItemData) -> void:
	# Memanggil sinyal atau langsung ke PlayerHandler
	if PlayerHandler.add_item_to_inventory(item):
		if item is DebuffData:
			Events.altar_debuff_received.emit()
		elif item is WeaponData or item is PotionData:
			Events.altar_reward_received.emit()
	
	if current_room_data:
		current_room_data.is_altar_used = true
	
	if altar:
		altar.set_altar_state(Altar.State.DISABLED)
		
	GameManager.return_to_dungeon_overworld()

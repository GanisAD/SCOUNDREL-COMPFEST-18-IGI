## AudioManager (Autoload / Singleton Pengelola Audio)
##
## Bertanggung jawab mengelola pemutaran Background Music (BGM), Sound Effect (SFX),
## dan feedback audio UI secara terpusat untuk proyek ALTAR-52.
##
## Sistem ini secara otomatis mendengarkan sinyal dari EventBus (Events), sehingga Sound Designer
## dapat mengaitkan file audio (.wav/.ogg) langsung melalui Inspector tanpa harus memodifikasi
## logika gameplay di script tempur atau kartu.
class_name AudioManager
extends Node  

# ==========================================
# KONFIGURASI AUDIO STREAM DI INSPECTOR
# ==========================================

@export_group("Card Audio Cues")
## Suara saat mouse hover di atas kartu.
##@export var sfx_card_hover: AudioStream
## Suara saat kartu mulai ditarik (drag).
@export var sfx_card_drag_start: AudioStream
## Suara saat kartu ditarik dari deck ke tangan.
@export var sfx_card_draw: AudioStream
## Suara saat kartu dibuang ke discard pile.
@export var sfx_card_discard: AudioStream

@export_group("Combat Audio Cues")
## Suara saat giliran pemain dimulai.
@export var sfx_turn_player_start: AudioStream = preload("res://Resources/Audio/SFX/combat/player turn.ogg")
## Suara saat giliran musuh dimulai.
@export var sfx_turn_enemy_start: AudioStream
## Suara saat seluruh musuh dikalahkan (Kemenangan).
@export var sfx_victory: AudioStream
## Suara saat karakter pemain tewas (Kekalahan).
@export var sfx_defeat: AudioStream

@export_group("UI Audio Cues")
## Suara klik tombol standar antarmuka.
@export var sfx_button_click: AudioStream

@export_group("Exploration Audio Cues")
## Suara SFX ketika berpindah lantai.
@export var sfx_elevator: AudioStream
## Suara SFX ketika membuka pintu ruangan.
@export var sfx_door: AudioStream = preload("res://Resources/Audio/SFX/environment/door.ogg")
## Suara SFX ketika mendapat potion atau weapon dari altar.
@export var sfx_angelic_sound: AudioStream = preload("res://Resources/Audio/SFX/environment/agelic sound.ogg")
## Suara SFX ketika mendapat debuff dari altar.
@export var sfx_void_sound: AudioStream = preload("res://Resources/Audio/SFX/environment/void sound.ogg")

@export_group("Exploration Fight Cues")
## Suara SFX ketika menggunakan kartu senjata.
@export var sfx_weapon: AudioStream

## Suara SFX serangan bare hand.
@export var sfx_bare_hand: AudioStream = preload("res://Resources/Audio/SFX/weapons/punch.ogg")

## Suara SFX ketika menggunakan kartu potion.
@export var sfx_potion: AudioStream

## Suara SFX ketika menggunakan kartu shiled.
@export var sfx_shield: AudioStream

## Suara SFX ketika menerima damage/memberikan damage.
@export var sfx_hit: AudioStream
## Suara SFX ketika entitas dengan shield terkena hit tanpa pecah.
@export var sfx_shield_hit: AudioStream = preload("res://Resources/Audio/SFX/combat/shield get hit.ogg")
## Suara SFX ketika shield entitas pecah.
@export var sfx_armor_crack: AudioStream = preload("res://Resources/Audio/SFX/combat/armor crack.ogg")


@export_group("Golem Enemy SFX")
## Suara serangan Golem variasi 1.
@export var sfx_golem_atk_1: AudioStream
## Suara serangan Golem variasi 2.
@export var sfx_golem_atk_2: AudioStream
## Suara Golem saat dikalahkan.
@export var sfx_golem_defeat: AudioStream

## Suara Golem saat menggunakan aksi shield.
@export var sfx_golem_shield: AudioStream

@export_subgroup("Golem Pitch")
@export_range(0.5, 2.0, 0.01) var golem_attack_pitch_min: float = 0.88
@export_range(0.5, 2.0, 0.01) var golem_attack_pitch_max: float = 0.98
@export_range(0.5, 2.0, 0.01) var golem_hurt_pitch_min: float = 0.82
@export_range(0.5, 2.0, 0.01) var golem_hurt_pitch_max: float = 0.92
@export_range(0.5, 2.0, 0.01) var golem_defeat_pitch: float = 0.78

@export_subgroup("Golem Shield Pitch")
@export_range(0.5, 2.0, 0.01) var golem_shield_pitch_min: float = 0.75
@export_range(0.5, 2.0, 0.01) var golem_shield_pitch_max: float = 0.85

@export_group("Weapon Attack SFX")
## Suara serangan Wooden Club.
@export var sfx_club_attack: AudioStream = preload("res://Resources/Audio/SFX/weapons/HeavySwing1.ogg")
## Suara serangan Scythe.
@export var sfx_scythe_attack: AudioStream = preload("res://Resources/Audio/SFX/weapons/scythe.ogg")


# ==========================================
# NODE PEMUTAR AUDIO INTERNAL
# ==========================================
var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
const SFX_POOL_SIZE: int = 8

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_audio_players()
	_connect_event_bus()

## Menginisialisasi player untuk BGM dan pool player untuk SFX
func _setup_audio_players() -> void:
	# 1. Setup BGM Player
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.bus = "BGM" if AudioServer.get_bus_index("BGM") != -1 else "Master"
	add_child(_bgm_player)
	
	# 2. Setup SFX Player Pool (Mencegah suara terpotong saat banyak aksi bersamaan)
	for i in range(SFX_POOL_SIZE):
		var player = AudioStreamPlayer.new()
		player.name = "SFXPlayer_%d" % i
		player.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
		add_child(player)
		_sfx_players.append(player)

## Menghubungkan AudioManager ke EventBus global
func _connect_event_bus() -> void:
	if not Engine.has_singleton("Events") and not is_instance_valid(Events):
		return
		
	##Events.card_hovered.connect(func(_card_ui): play_sfx(sfx_card_hover, randf_range(0.95, 1.05)))
	Events.card_drag_started.connect(func(_card_ui): play_sfx(sfx_card_drag_start))
	Events.card_played.connect(_on_card_played)
	Events.card_drawn.connect(func(): play_sfx(sfx_card_draw, randf_range(0.95, 1.05)))
	Events.card_discarded.connect(func(): play_sfx(sfx_card_discard, randf_range(0.95, 1.05)))
	
	Events.player_turn_started.connect(func(): play_sfx(sfx_turn_player_start))
	Events.enemy_turn_started.connect(func(): play_sfx(sfx_turn_enemy_start))
	
	Events.player_died.connect(func():
		_on_player_died()
		play_sfx(sfx_defeat)
	)
	Events.combat_victory.connect(func(): play_sfx(sfx_victory))
	#Events.ui_button_clicked.connect(func(): play_sfx(sfx_button_click))

	Events.floor_changed.connect(func(_current_floor: int, _max_floor: int): play_persistent_sfx(sfx_elevator))
	Events.door_opened.connect(func(): play_persistent_sfx(sfx_door))
	Events.altar_reward_received.connect(func(): play_persistent_sfx(sfx_angelic_sound))
	Events.altar_debuff_received.connect(func(): play_persistent_sfx(sfx_void_sound))
	
	Events.weapon_used.connect(func(weapon: WeaponData):
		var stream: AudioStream = sfx_bare_hand if sfx_bare_hand else sfx_weapon
		if weapon:
			if weapon.attack_sfx:
				stream = weapon.attack_sfx
			elif weapon.weapon_type == "Club":
				stream = sfx_club_attack
			elif weapon.weapon_type == "Scythe":
				stream = sfx_scythe_attack
			else:
				stream = sfx_weapon
		play_sfx(stream, randf_range(0.95, 1.05))
	)
	Events.potion_used.connect(func(): play_sfx(sfx_potion, randf_range(0.95, 1.05)))
	Events.shield_used.connect(func(): play_sfx(sfx_shield, randf_range(0.95, 1.05)))
	Events.hit_taken.connect(func(): play_sfx(sfx_hit))
	Events.shield_hit.connect(func(_target: Node): play_sfx(sfx_shield_hit, randf_range(0.95, 1.05)))
	Events.shield_broken.connect(func(_target: Node): play_sfx(sfx_armor_crack, randf_range(0.95, 1.05)))
	
	# Audio cues musuh (Skeleton) menggunakan audio yang sama dengan player namun dengan pitch lebih rendah (suara lebih dalam)
	Events.enemy_attack_used.connect(func():
		var stream: AudioStream = sfx_weapon if sfx_weapon else sfx_bare_hand
		play_sfx(stream, randf_range(0.65, 0.75))
	)
	Events.enemy_buff_used.connect(func():
		play_sfx(sfx_potion, randf_range(0.65, 0.75))
	)
	Events.enemy_shield_used.connect(func():
		play_sfx(sfx_shield, randf_range(0.65, 0.75))
	)
	
	Events.golem_attack_used.connect(func(_golem: Enemy):
		var attack_stream: AudioStream = sfx_golem_atk_1 if randi() % 2 == 0 else sfx_golem_atk_2
		play_sfx(attack_stream, randf_range(golem_attack_pitch_min, golem_attack_pitch_max))
	)
	
	Events.golem_defeated.connect(func(_golem: Enemy):
		play_sfx(sfx_golem_defeat, golem_defeat_pitch)
	)
	Events.golem_shield_used.connect(func(_golem: Enemy):
		var shield_stream: AudioStream = sfx_golem_shield if sfx_golem_shield else sfx_shield
		play_sfx(shield_stream, randf_range(golem_shield_pitch_min, golem_shield_pitch_max))
	)
	
		
# ==========================================
# FUNGSI PUBLIK (API AUDIO)
# ==========================================

## Memutar sound effect 2D non-spatial menggunakan pool audio.
## [param stream]: Resource file suara yang ingin diputar (.wav atau .ogg).
## [param pitch_scale]: Modulasi nada suara (gunakan variasi pitch kecil misal 0.9 - 1.1 agar suara tidak monoton).
## [param volume_db]: Penyesuaian desibel suara.
func play_sfx(stream: AudioStream, pitch_scale: float = 1.0, volume_db: float = 0.0) -> void:
	if not stream:
		return

	# Cari player di dalam pool yang sedang menganggur
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.pitch_scale = pitch_scale
			player.volume_db = volume_db
			player.play()
			return

	# Jika semua player sedang sibuk, pinjam player pertama
	var fallback_player = _sfx_players[0]
	fallback_player.stream = stream
	fallback_player.pitch_scale = pitch_scale
	fallback_player.volume_db = volume_db
	fallback_player.play()

## Memutar SFX yang tetap hidup melewati perpindahan scene (mis. door, altar, elevator).
func play_persistent_sfx(stream: AudioStream, pitch_scale: float = 1.0, volume_db: float = 0.0) -> void:
	if not stream or not is_inside_tree():
		return
	var root := get_tree().root
	if not root:
		play_sfx(stream, pitch_scale, volume_db)
		return
	var player := AudioStreamPlayer.new()
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.bus = "SFX" if AudioServer.get_bus_index("SFX") != -1 else "Master"
	player.stream = stream
	player.pitch_scale = pitch_scale
	player.volume_db = volume_db
	root.add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

## Memutar musik latar belakang (BGM).
## [param stream]: Resource file musik.
## [param crossfade_time]: Durasi transisi perpindahan musik (dalam detik).
func play_bgm(stream: AudioStream, crossfade_time: float = 0.8) -> void:
	if not stream or _bgm_player.stream == stream:
		return
		
	if crossfade_time > 0 and _bgm_player.playing:
		var tween = create_tween()
		tween.tween_property(_bgm_player, "volume_db", -40.0, crossfade_time)
		tween.tween_callback(func():
			_bgm_player.stream = stream
			_bgm_player.volume_db = 0.0
			_bgm_player.play()
		)
	else:
		_bgm_player.stream = stream
		_bgm_player.volume_db = 0.0
		_bgm_player.play()

## Menghentikan BGM yang sedang berjalan secara halus (fade out).
func stop_bgm(fade_time: float = 1.0) -> void:
	if not _bgm_player.playing:
		return
	var tween = create_tween()
	tween.tween_property(_bgm_player, "volume_db", -40.0, fade_time)
	tween.tween_callback(_bgm_player.stop)

func _on_card_played(card: Card) -> void:
	if not card:
		return

	# 1. Prioritas Utama: Suara khusus per kartu jika disetel di Resource Card
	if "sound_override" in card and card.sound_override:
		play_sfx(card.sound_override, randf_range(0.95, 1.05))
		return

	# 2. Suara berdasarkan Jenis & Tipe Kartu
	var card_name_lower = card.name.to_lower()
	
	# Cek apakah kartu bertipe pertahanan / Shield
	if "shield" in card_name_lower or "block" in card_name_lower or "defend" in card_name_lower:
		play_sfx(sfx_shield, randf_range(0.95, 1.05))
		return

	match card.type:
		Card.Type.ATTACK:
			var stream: AudioStream = null
			if Engine.has_singleton("PlayerHandler") or is_instance_valid(get_node_or_null("/root/PlayerHandler")):
				var ph = get_node_or_null("/root/PlayerHandler")
				if ph and "equipped_weapon" in ph and ph.equipped_weapon:
					var equipped_weapon: WeaponData = ph.equipped_weapon
					if equipped_weapon.attack_sfx:
						stream = equipped_weapon.attack_sfx
					elif equipped_weapon.weapon_type == "Club":
						stream = sfx_club_attack
					elif equipped_weapon.weapon_type == "Scythe":
						stream = sfx_scythe_attack
`
			if not stream:
				stream = sfx_weapon if sfx_weapon else sfx_bare_hand
			play_sfx(stream, randf_range(0.95, 1.05))

		Card.Type.SKILL, Card.Type.POWER:
			if sfx_potion:
				play_sfx(sfx_potion, randf_range(0.95, 1.05))

func _on_player_died() -> void:
	# 1. Hentikan BGM internal AudioManager
	if _bgm_player and _bgm_player.playing:
		_bgm_player.stop()
		
	# 2. Hentikan AudioStreamPlayer child langsung (seperti AudioStreamPlayer di scene combat)
	for child in get_children():
		if child is AudioStreamPlayer and child != _bgm_player:
			child.stop()
			
	# 3. Hentikan Autoload BGMManager jika ada
	if Engine.has_singleton("BGMManager") or is_instance_valid(get_node_or_null("/root/BGMManager")):
		var bgm_mgr = get_node_or_null("/root/BGMManager")
		if bgm_mgr and bgm_mgr.has_method("stop_bgm"):
			bgm_mgr.stop_bgm()

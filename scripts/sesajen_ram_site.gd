extends Node2D
## sesajen_ram_site — Level 3: pemain memegang sesajen lalu menabrakkannya ke
## penjaga hutan (permintaan user 2026-12-08; menggantikan ritual altar).
##
## Situs ini mengawasi pemain: bila pemain memegang item `sesajen` dan menyentuh
## hantu (`enemy_guardian`) dalam radius `ram_radius`, satu sesajen dikonsumsi dan
## `SignalBus.ritual_completed` dipancarkan. `scripts/boss_ghost_effects.gd`
## menanggapinya dengan memunculkan hantu yang menguras keberanian makelar.
##
## `armed` diaktifkan `scripts/boss_encounter_director.gd` setelah semua objektif
## selesai (makelar muncul), sehingga tabrakan tidak "membuang" sesajen sebelum
## finale. Radius dibaca dari `data/balance.json` bagian `boss.sesajen_ram_radius`
## (data-driven, AGENTS.md §2).

const BALANCE_PATH: String = "res://data/balance.json"
const ITEM_SESAJEN: String = "sesajen"
const DEFAULT_RAM_RADIUS: float = 90.0

## Grup node hantu (diisi `enemy_guardian.gd`).
@export var guardian_group: StringName = &"enemy_guardian"
## Radius tabrakan (px); nilai default ditimpa dari balance.json.
@export var ram_radius: float = DEFAULT_RAM_RADIUS
## Hanya aktif setelah di-arm oleh director (makelar sudah muncul).
@export var armed: bool = false

var _used: bool = false
var _player: Node2D = null


func _ready() -> void:
	_load_balance()
	# Jaring pengaman: pastikan pemain selalu punya sesajen (pengganti altar).
	GameState.ensure_ritual_supply()
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	if bool(state.get("completed", false)):
		_used = true


func _process(_delta: float) -> void:
	if _used or not armed:
		return
	var player: Node2D = _get_player()
	if player == null:
		return
	if GameState.get_item_count(ITEM_SESAJEN) <= 0:
		return
	var guardian: Node2D = _nearest_guardian(player.global_position)
	if guardian == null:
		return
	if player.global_position.distance_to(guardian.global_position) <= ram_radius:
		_ram()


## Mengonsumsi satu sesajen dan memicu gangguan hantu ke makelar.
func _ram() -> void:
	if not GameState.remove_item(ITEM_SESAJEN, 1):
		return
	_used = true
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "sesajen_site",
		"completed": true,
	})
	print("[SesajenRam] sesajen ditabrakkan ke penjaga hutan -> ritual_completed")
	SignalBus.item_feedback.emit("Sesajen ditabrakkan ke penjaga hutan")
	SignalBus.ritual_completed.emit()


func _get_player() -> Node2D:
	if is_instance_valid(_player):
		return _player
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	_player = scene.find_child("Player", true, false) as Node2D
	return _player


## Hantu terdekat dari suatu titik (null bila tidak ada).
func _nearest_guardian(from: Vector2) -> Node2D:
	var best: Node2D = null
	var best_distance: float = INF
	for node: Node in get_tree().get_nodes_in_group(guardian_group):
		var guardian: Node2D = node as Node2D
		if guardian == null:
			continue
		var distance: float = from.distance_to(guardian.global_position)
		if distance < best_distance:
			best_distance = distance
			best = guardian
	return best


func _load_balance() -> void:
	ram_radius = DEFAULT_RAM_RADIUS
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[SesajenRam] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("boss"):
		push_warning("[SesajenRam] bagian 'boss' tidak ada di %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed["boss"]
	if data.has("sesajen_ram_radius"):
		ram_radius = maxf(1.0, float(data["sesajen_ram_radius"]))

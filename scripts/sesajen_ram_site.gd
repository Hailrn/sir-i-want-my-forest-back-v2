extends Interactable
## sesajen_ram_site — altar sesajen Level 3 (permintaan user 2026-12-10;
## menggantikan aksi "tabrakkan sesajen ke hantu").
##
## Pemain mendekat lalu **menekan E** sambil membawa item `sesajen_ultra_pro_max`:
## satu item dikonsumsi (ditaruh di altar) dan `SignalBus.ritual_completed`
## dipancarkan. `scripts/boss_ghost_effects.gd` menanggapinya dengan memunculkan
## hantu yang menguras keberanian makelar — jadi hantu **hanya** menyerang boss
## setelah sesajen ultra pro max ditaruh di altar ini.
##
## `armed` diaktifkan `scripts/boss_encounter_director.gd` setelah semua objektif
## selesai (makelar muncul), sehingga altar tidak "membuang" sesajen sebelum
## finale. Radius interaksi dibaca dari `data/balance.json` bagian
## `boss.sesajen_ram_radius` (data-driven, AGENTS.md §2).
##
## Mewarisi `Interactable` (Area2D): `InteractionArea` milik pemain mendeteksi
## area ini dan menampilkan prompt "[E] <prompt_text>".

const BALANCE_PATH: String = "res://data/balance.json"
const ITEM_SESAJEN_PRO_MAX: String = "sesajen_ultra_pro_max"
const DEFAULT_RAM_RADIUS: float = 60.0
const DEFAULT_PROMPT: String = "Taruh Sesajen Ultra Pro Max"

## Radius interaksi (px); nilai default ditimpa dari balance.json.
@export var ram_radius: float = DEFAULT_RAM_RADIUS
## Hanya aktif setelah di-arm oleh director (makelar sudah muncul).
@export var armed: bool = false

var _used: bool = false

@onready var _shape: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D


func _ready() -> void:
	_load_balance()
	if prompt_text.strip_edges().is_empty():
		prompt_text = DEFAULT_PROMPT
	_apply_radius()
	# Jaring pengaman: pastikan pemain selalu punya sesajen ultra pro max agar
	# stage tidak pernah buntu (permintaan user tetap terjaga).
	GameState.ensure_ritual_supply()
	var state: Dictionary = GameState.get_world_state(
		GameState.current_scene_path(), GameState.persist_id(self)
	)
	if bool(state.get("completed", false)):
		_used = true
		enabled = false


## Menaruh sesajen ultra pro max di altar (satu tekan E).
func interact(player: Node) -> void:
	if not enabled or _used:
		return
	if not armed:
		SignalBus.item_feedback.emit("Makelar belum muncul; selesaikan objektif dulu.")
		return
	if GameState.get_item_count(ITEM_SESAJEN_PRO_MAX) <= 0:
		SignalBus.item_feedback.emit("Butuh Sesajen Ultra Pro Max untuk ritual ini.")
		return
	_place()


## Mengonsumsi satu sesajen ultra pro max dan memicu gangguan hantu ke makelar.
func _place() -> void:
	if not GameState.remove_item(ITEM_SESAJEN_PRO_MAX, 1):
		return
	_used = true
	enabled = false
	GameState.set_world_state(GameState.current_scene_path(), GameState.persist_id(self), {
		"type": "sesajen_site",
		"completed": true,
	})
	print("[SesajenAltar] sesajen ultra pro max ditaruh di altar -> ritual_completed")
	SignalBus.item_feedback.emit("Sesajen Ultra Pro Max ditaruh di altar")
	SignalBus.ritual_completed.emit()


## Menyamakan radius CollisionShape2D altar dengan `ram_radius` dari balance.
func _apply_radius() -> void:
	if _shape == null or not (_shape.shape is CircleShape2D):
		return
	(_shape.shape as CircleShape2D).radius = maxf(1.0, ram_radius)


func _load_balance() -> void:
	ram_radius = DEFAULT_RAM_RADIUS
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[SesajenAltar] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("boss"):
		push_warning("[SesajenAltar] bagian 'boss' tidak ada di %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed["boss"]
	if data.has("sesajen_ram_radius"):
		ram_radius = maxf(1.0, float(data["sesajen_ram_radius"]))

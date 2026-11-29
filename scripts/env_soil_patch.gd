extends Interactable
## env_soil_patch — petak tanah bekas sawit (Sprint 2, Prompt 06; GDD §4.2).
##
## Menanam pohon asli di sini:
##   1. memakai satu bibit (`GameState.consume_seed()` — stub sementara,
##      digantikan inventory pada Prompt 07),
##   2. menaikkan `GameState.forest_health` sebesar nilai dari
##      `data/balance.json` bagian `harvest.plant_forest_health`,
##   3. mengganti diri dengan bibit/pohon muda (env_tree_sapling.tscn).
## Bila tidak ada bibit, interaksi ditolak dan sebuah pesan ditampilkan di atas
## petak (teks placeholder; isi final menyusul dari Game Research).

const BALANCE_PATH: String = "res://data/balance.json"

## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_FOREST_HEALTH_GAIN: int = 10
## Lama pesan penolakan tampil (detik).
const MESSAGE_DURATION: float = 1.5

## Scene bibit/pohon muda yang muncul setelah menanam (scenes/env_tree_sapling.tscn).
@export var sapling_scene: PackedScene

## Tambahan Forest Health per pohon; dibaca dari `data/balance.json`.
var forest_health_gain: int = DEFAULT_FOREST_HEALTH_GAIN

var _message_label: Label = null


func _ready() -> void:
	_load_balance()
	_message_label = get_node_or_null("MessageLabel") as Label
	if _message_label != null:
		_message_label.visible = false


func interact(player: Node) -> void:
	if not enabled:
		return
	if not GameState.consume_seed():
		_show_message("[PLACEHOLDER — Game Research] Tidak ada bibit")
		return
	enabled = false
	interacted.emit(player)
	GameState.add_forest_health(forest_health_gain)
	print("[SoilPatch] tanam pohon di %s (+%d Forest Health)" % [global_position, forest_health_gain])
	_spawn_sapling()
	queue_free()


func _show_message(text: String) -> void:
	print("[SoilPatch] tolak tanam: %s" % text)
	if _message_label == null:
		return
	_message_label.text = text
	_message_label.visible = true
	await get_tree().create_timer(MESSAGE_DURATION).timeout
	if is_instance_valid(_message_label):
		_message_label.visible = false


func _spawn_sapling() -> void:
	if sapling_scene == null:
		push_warning("[SoilPatch] sapling_scene belum diisi pada %s" % name)
		return
	var sapling: Node2D = sapling_scene.instantiate() as Node2D
	if sapling == null:
		return
	get_parent().add_child(sapling)
	sapling.global_position = global_position


func _load_balance() -> void:
	forest_health_gain = DEFAULT_FOREST_HEALTH_GAIN
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[SoilPatch] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("harvest"):
		push_warning("[SoilPatch] bagian 'harvest' tidak ada di %s" % BALANCE_PATH)
		return
	var harvest: Dictionary = parsed["harvest"]
	if harvest.has("plant_forest_health"):
		forest_health_gain = int(harvest["plant_forest_health"])

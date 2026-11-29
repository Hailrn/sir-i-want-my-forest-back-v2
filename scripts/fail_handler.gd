extends Node
class_name FailHandler
## fail_handler — alur gagal & ulang stage setelah gagal (Sprint 2, Prompt 08;
## GDD §4.2 "Gagal", §4.4).
##
## Dipasang sebagai node di dalam HUD level (`scenes/ui_hud.tscn`) dan di desa
## (`scenes/lvl_village.tscn`). Tanggung jawab:
##   - Di level: saat `SignalBus.stats_changed` menunjukkan sanity atau HP
##     mencapai 0, mulai alur gagal -> `GameState.restore_snapshot()` (D-012:
##     currency & item terakhir dibeli aman), `reset_level_progress()` (Forest
##     Health), fase kembali SIANG, lalu pindah ke desa.
##   - Di desa: setelah pemain bicara dengan NPC (`data/dialog/fail.dialogue`),
##     memuat ulang stage yang tadi gagal ("ulang stage").
##
## Tidak menambah autoload baru (D-010); memakai autoload yang sudah ada
## (`GameState`, `SignalBus`, `SceneManager`, `DialogueManager`).

const VILLAGE_SCENE_PATH: String = "res://scenes/lvl_village.tscn"
const FAIL_DIALOGUE_PATH: String = "res://data/dialog/fail.dialogue"

## True selama transisi gagal/ulang agar alur tidak terpicu ganda.
var _busy: bool = false


func _ready() -> void:
	SignalBus.stats_changed.connect(_on_stats_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)


## Memicu alur gagal hanya di dalam level (bukan di desa) saat sanity/HP habis.
func _on_stats_changed(sanity: int, hp: int) -> void:
	if _busy or _is_village():
		return
	if sanity <= 0 or hp <= 0:
		_begin_fail()


## Alur gagal: simpan stage untuk diulang, pulihkan snapshot aman, reset
## progres, fase SIANG, lalu kembali ke desa.
func _begin_fail() -> void:
	_busy = true
	var path: String = _current_scene_path()
	if path != "" and path != VILLAGE_SCENE_PATH:
		GameState.set_retry_level_path(path)
	GameState.restore_snapshot()
	GameState.reset_level_progress()
	GameState.set_phase(GameState.Phase.SIANG)
	GameState.restore_stats_full()
	print("[FailHandler] gagal -> desa; stage diulang: %s" % GameState.get_retry_level_path())
	SceneManager.change_scene(VILLAGE_SCENE_PATH)


## Setelah dialog gagal selesai di desa, muat ulang stage yang tadi gagal.
func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _busy or not _is_village():
		return
	if resource != load(FAIL_DIALOGUE_PATH):
		return
	var retry_path: String = GameState.get_retry_level_path()
	if retry_path == "":
		push_warning("[FailHandler] tidak ada stage untuk diulang")
		return
	_busy = true
	print("[FailHandler] ulang stage: %s" % retry_path)
	SceneManager.change_scene(retry_path)


func _is_village() -> bool:
	return _current_scene_path() == VILLAGE_SCENE_PATH


func _current_scene_path() -> String:
	var scene: Node = get_tree().current_scene
	return scene.scene_file_path if scene != null else ""

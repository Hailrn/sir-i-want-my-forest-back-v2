extends Node
class_name FailHandler
## fail_handler — alur gagal & ulang stage setelah gagal (Sprint 2, Prompt 08;
## GDD §4.2 "Gagal", §4.4).
##
## Dipasang sebagai node di dalam HUD level (`scenes/hud/ui_hud.tscn`) dan di desa
## (`scenes/levels/lvl_village.tscn`). Tanggung jawab:
##   - Di level: saat `SignalBus.stats_changed` menunjukkan HP mencapai 0 (atau
##     sanity mencapai 0 bila `data/balance.json` §`hallucination.sanity_zero_fails`
##     true), mulai alur gagal -> `GameState.restore_snapshot()` (D-012:
##     currency & item terakhir dibeli aman), `reset_level_progress()` (Forest
##     Health), fase kembali SIANG, lalu **kembali ke desa**.
##   - Di desa: setelah pemain sampai dari level, tampilkan toast singkat
##     (`ui_fail_toast`), lalu picu dialog Ibu otomatis. Dialog Ibu menawarkan
##     dua pilihan: **lanjut sekarang** (muat ulang stage yang tadi gagal) atau
##     **istirahat dulu** (tetap di desa; pemain kembali ke level lewat gate
##     kapan pun ia mau).
##
## Tidak menambah autoload baru (D-010); memakai autoload yang sudah ada
## (`GameState`, `SignalBus`, `SceneManager`, `DialogueManager`).

const VILLAGE_SCENE_PATH: String = "res://scenes/levels/lvl_village.tscn"
const IBU_AFTER_FAIL_PATH: String = "res://data/dialog/village_ibu_after_fail.dialogue"
const FAIL_TOAST_SCENE_PATH: String = "res://scenes/hud/ui_fail_toast.tscn"
## Meta hasil pilihan dalam dialog Ibu pasca-gagal (lihat
## `data/dialog/village_ibu_after_fail.dialogue`): true = lanjut ke stage,
## false/tidak ada = istirahat dulu di desa.
const CHOICE_CONTINUE_META: StringName = &"ibu_after_fail_continue"
const LAST_FAIL_META: StringName = &"last_fail_pending"
const IBU_GROUP: StringName = &"npc_ibu"
## Cabang boss (Prompt 14 bag. B): arena Level 3, epilog, scene kalah boss.
const BOSS_SCENE_PATH: String = "res://scenes/levels/lvl_3.tscn"
const EPILOG_LEVEL_ID: StringName = &"epilog"
const EPILOG_FALLBACK_PATH: String = "res://scenes/levels/lvl_epilog.tscn"
const BOSS_DEFEAT_SCENE_PATH: String = "res://scenes/levels/lvl_boss_defeat.tscn"
const BALANCE_PATH: String = "res://data/balance.json"
## Dialog Ibu otomatis pasca-gagal hanya tiap kelipatan ini (Prompt 21).
const DEFAULT_DIALOG_EVERY_N: int = 3

## True selama transisi gagal/ulang agar alur tidak terpicu ganda.
var _busy: bool = false
## True saat toast + dialog Ibu otomatis sedang berjalan di desa.
var _fail_intro_started: bool = false
## Throttle dialog Ibu otomatis (dari `data/balance.json` bagian `fail`).
var dialog_every_n: int = DEFAULT_DIALOG_EVERY_N


func _ready() -> void:
	_load_balance()
	SignalBus.stats_changed.connect(_on_stats_changed)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	# Cabang boss (Prompt 14): menang -> epilog; mati di arena -> scene kalah.
	SignalBus.boss_defeated.connect(_on_boss_defeated)
	SignalBus.boss_player_defeated.connect(_on_boss_player_defeated)
	# Setelah ganti scene ke desa, lanjutkan alur gagal (toast + dialog Ibu).
	if GameState.get_meta(LAST_FAIL_META, false):
		_maybe_run_fail_intro.call_deferred()


## Memicu alur gagal hanya di dalam level (bukan di desa) saat sanity/HP habis.
## Sanity 0 hanya memicu gagal bila `data/balance.json`
## §`hallucination.sanity_zero_fails` true (default false = mode brutal);
## HP 0 selalu memicu gagal.
func _on_stats_changed(sanity: int, hp: int) -> void:
	if _busy or _is_village():
		return
	var sanity_failed: bool = sanity <= 0 and GameState.hallucination_sanity_zero_fails
	var hp_failed: bool = hp <= 0
	if not sanity_failed and not hp_failed:
		return
	# Di arena boss, kematian (HP/sanity habis) memakai scene kalah khusus.
	if _is_boss_level():
		_begin_boss_fail()
		return
	_begin_fail()


## Alur gagal: simpan stage untuk diulang, pulihkan snapshot aman, reset
## progres, fase SIANG, lalu kembali ke desa (dialog Ibu menawarkan lanjut /
## istirahat).
func _begin_fail() -> void:
	_busy = true
	GameState.add_run_stat("fails", 1)
	var path: String = _current_scene_path()
	if path != "" and path != VILLAGE_SCENE_PATH:
		GameState.set_retry_level_path(path)
	_prepare_recovery()
	print("[FailHandler] gagal -> desa (Ibu menawarkan lanjut / istirahat)")
	_go_to_village_after_fail()


## Pemulihan umum sebelum alur lanjut: snapshot aman (D-012), progres level,
## fase SIANG, dan stats penuh.
func _prepare_recovery() -> void:
	GameState.restore_snapshot()
	GameState.reset_level_progress()
	GameState.set_phase(GameState.Phase.SIANG)
	GameState.restore_stats_full()


## Kembali ke desa pasca-gagal; desa menampilkan toast + dialog Ibu (16c).
func _go_to_village_after_fail() -> void:
	GameState.set_meta(LAST_FAIL_META, true)
	print("[FailHandler] gagal -> desa; stage diulang: %s" % GameState.get_retry_level_path())
	SceneManager.change_scene(VILLAGE_SCENE_PATH)


# ---------------------------------------------------------------------------
# Cabang boss (Prompt 14 bag. B; GDD §2.5)
# ---------------------------------------------------------------------------

## Boss tumbang -> buka epilog (dialog epilog + kartu fakta + layar akhir).
func _on_boss_defeated() -> void:
	if _busy:
		return
	_busy = true
	var path: String = SceneManager.get_level_path(EPILOG_LEVEL_ID)
	if path.is_empty():
		path = EPILOG_FALLBACK_PATH
	print("[FailHandler] boss tumbang -> epilog: %s" % path)
	SceneManager.change_scene(path)


## Disa tumbang di arena boss -> scene kalah khusus "oknum menang".
func _on_boss_player_defeated() -> void:
	_begin_boss_fail()


## Alur kalah boss: simpan stage (lvl_3) untuk diulang, pulihkan snapshot &
## stats, lalu tampilkan scene kalah. Setelah scene kalah, pemain kembali ke
## desa lewat alur gagal biasa (toast + dialog Ibu, `_retry_level()`).
func _begin_boss_fail() -> void:
	if _busy:
		return
	_busy = true
	GameState.add_run_stat("fails", 1)
	GameState.set_retry_level_path(BOSS_SCENE_PATH)
	GameState.restore_snapshot()
	GameState.reset_level_progress()
	GameState.set_phase(GameState.Phase.SIANG)
	GameState.restore_stats_full()
	print("[FailHandler] Disa kalah di boss -> scene kalah")
	SceneManager.change_scene(BOSS_DEFEAT_SCENE_PATH)


## Dipanggil deferred setelah ganti scene; pastikan scene sudah benar sebelum
## memulai. Bila pemain sudah masuk kembali ke level (lewat retry / gate),
## alur gagal dianggap selesai dan meta dibersihkan.
func _maybe_run_fail_intro() -> void:
	if _is_village():
		_run_fail_intro()
	else:
		GameState.set_meta(LAST_FAIL_META, false)


## Toast ~3 detik lalu auto-trigger dialog Ibu (`start_dialog()`), tanpa
## interaksi pemain. Toast temporary (queue_free setelah selesai).
func _run_fail_intro() -> void:
	if _fail_intro_started:
		return
	_fail_intro_started = true
	await get_tree().process_frame
	var toast_scene: PackedScene = load(FAIL_TOAST_SCENE_PATH) as PackedScene
	var toast: Node = null
	if toast_scene != null:
		toast = toast_scene.instantiate()
		var host: Node = get_tree().current_scene
		if host == null:
			host = get_parent()
		host.add_child(toast)
		if toast.has_method("play"):
			toast.play()
		if toast.has_signal("finished"):
			await toast.finished
	if is_instance_valid(toast) and not toast.is_queued_for_deletion():
		toast.queue_free()
	var fail_number: int = int(GameState.run_stats.get("fails", 0))
	if not _should_auto_dialog(fail_number):
		# Gagal ke-2, ke-4, ...: cukup toast; dialog Ibu tetap bisa dipicu manual
		# (interaksi Ibu -> village_ibu_after_fail.dialogue -> ulang stage).
		print("[FailHandler] gagal ke-%d: hanya toast (dialog Ibu manual)" % fail_number)
		return
	var ibu: Node = get_tree().get_first_node_in_group(IBU_GROUP)
	if ibu != null and ibu.has_method("start_dialog"):
		print("[FailHandler] auto-trigger dialog Ibu")
		ibu.start_dialog()
	else:
		push_warning("[FailHandler] NPC Ibu tidak ditemukan; lanjut ulang stage")
		GameState.set_meta(LAST_FAIL_META, false)
		_retry_level()


## Setelah dialog Ibu pasca-gagal selesai, baca pilihan pemain: lanjut sekarang
## -> muat ulang stage yang gagal; istirahat -> tetap di desa (meta
## `last_fail_pending` dipertahankan agar Ibu tetap menawarkan pilihan dan
## pemain bisa kembali lewat gate kapan pun).
func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _busy or not _is_village():
		return
	var path: String = resource.resource_path if resource != null else ""
	if path != IBU_AFTER_FAIL_PATH:
		return
	if not GameState.get_meta(LAST_FAIL_META, false):
		return
	var continue_now: bool = bool(GameState.get_meta(CHOICE_CONTINUE_META, false))
	GameState.set_meta(CHOICE_CONTINUE_META, false)
	if continue_now:
		print("[FailHandler] Ibu: lanjut sekarang -> ulang stage")
		_retry_level()
	else:
		print("[FailHandler] Ibu: istirahat dulu -> tetap di desa (kembali lewat gate)")


## Muat ulang stage yang tadi gagal (perilaku AS-030, jalur langsung).
func _retry_level() -> void:
	var retry_path: String = GameState.get_retry_level_path()
	if retry_path == "":
		push_warning("[FailHandler] tidak ada stage untuk diulang")
		return
	_busy = true
	print("[FailHandler] ulang stage: %s" % retry_path)
	SceneManager.change_scene(retry_path)


## True bila dialog Ibu otomatis dimainkan pada kegagalan ke-`fail_number`:
## gagal pertama dan tiap kelipatan `dialog_every_n` (Prompt 21).
func _should_auto_dialog(fail_number: int) -> bool:
	if fail_number <= 0:
		return false
	if fail_number == 1:
		return true
	return dialog_every_n > 0 and fail_number % dialog_every_n == 0


func _load_balance() -> void:
	dialog_every_n = DEFAULT_DIALOG_EVERY_N
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var fail_section: Variant = parsed.get("fail")
	if fail_section is Dictionary and fail_section.has("dialog_every_n"):
		dialog_every_n = maxi(1, int(fail_section["dialog_every_n"]))


func _is_village() -> bool:
	return _current_scene_path() == VILLAGE_SCENE_PATH


func _is_boss_level() -> bool:
	return _current_scene_path() == BOSS_SCENE_PATH


func _current_scene_path() -> String:
	var scene: Node = get_tree().current_scene
	return scene.scene_file_path if scene != null else ""
extends Node
## SceneManager — transisi scene dengan fade dan spawn point (Sprint 1, Prompt 04).
##
## `change_scene(path, spawn_id)` memudarkan layar keluar lewat `ColorRect`
## di dalam `CanvasLayer` milik autoload ini, memuat scene tujuan, memindahkan
## node `Player` ke `Marker2D` bergrup `spawn_points` yang `name == spawn_id`,
## lalu memudarkan layar masuk.
##
## Autoload ini (dan `GameState`) tetap hidup antar pergantian scene sehingga
## state permainan tidak ter-reset. Player sengaja di-instantiate ulang di tiap
## scene (lihat DECISIONS.md Asumsi Sementara AS-012).

const LEVELS_PATH: String = "res://data/levels.json"
const DEFAULT_SPAWN_ID: StringName = &"default"
const SPAWN_GROUP: StringName = &"spawn_points"
## Batas aman transisi (detik). Bila transisi tidak selesai (mis. korut tertinggal
## karena pergantian scene), state dipulihkan agar pemain tidak terjebak
## "gagal memuat" (perbaikan muat dari menu utama, permintaan user 2026-12-08).
const TRANSITION_WATCHDOG_SEC: float = 12.0

## Durasi tiap fase fade (detik). 0 = tanpa animasi.
@export_range(0.0, 3.0, 0.05) var fade_duration: float = 0.35
## Warna overlay fade; alpha awal selalu 0 (transparan).
@export var fade_color: Color = Color(0, 0, 0)

## Peta id level -> path scene (dari `data/levels.json`). Nilai boleh `null`
## untuk level yang belum dibuat.
var levels: Dictionary = {}

var _fade_rect: ColorRect = null
## Label "Memuat…" yang tampil di atas overlay hitam selama muat save yang
## ditahan (`change_scene(..., fade_in=false)` sampai `fade_in()` dipanggil).
var _loading_label: Label = null
var _is_transitioning: bool = false
## Pengawas transisi: memulihkan state bila transisi macet.
var _watchdog: Timer = null


func _ready() -> void:
	# Setelan pemain (Prompt 20): muat dari `user://settings.cfg` lalu terapkan
	# volume bus, fullscreen, skala UI, dan meta aksesibilitas. Berkas rusak
	# otomatis jatuh ke default (`Settings.load_from_disk`).
	Settings.apply_all()
	# F11 harus bekerja juga saat game di-pause (menu pause), jadi autoload ini
	# tetap memproses input saat tree di-pause.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_levels()
	_setup_fade_overlay()
	_setup_watchdog()


## Menyiapkan pengawas transisi (lihat TRANSITION_WATCHDOG_SEC).
func _setup_watchdog() -> void:
	_watchdog = Timer.new()
	_watchdog.name = "TransitionWatchdog"
	_watchdog.one_shot = true
	_watchdog.wait_time = TRANSITION_WATCHDOG_SEC
	_watchdog.process_mode = Node.PROCESS_MODE_ALWAYS
	_watchdog.timeout.connect(_on_watchdog_timeout)
	add_child(_watchdog)


## Aksi input global `fullscreen` (F11), tersedia di semua scene (Prompt 20).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fullscreen"):
		var enabled: bool = Settings.toggle_fullscreen()
		print("[SceneManager] fullscreen -> %s" % enabled)
		get_viewport().set_input_as_handled()


func _load_levels() -> void:
	if not FileAccess.file_exists(LEVELS_PATH):
		push_error("SceneManager: %s tidak ditemukan" % LEVELS_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LEVELS_PATH))
	if parsed is Dictionary:
		levels = parsed
	else:
		push_error("SceneManager: gagal mengurai %s" % LEVELS_PATH)


## Path scene untuk sebuah id level; "" bila id tidak dikenal atau bernilai null.
func get_level_path(level_id: StringName) -> String:
	var key: String = String(level_id)
	if levels.has(key) and levels[key] != null:
		return String(levels[key])
	return ""


## True saat transisi pergantian scene (fade/muat) sedang berjalan.
func is_transitioning() -> bool:
	return _is_transitioning


## Memuat scene `path` dengan fade, lalu menempatkan Player di spawn `spawn_id`.
## Aman dipanggil tanpa `await` (fire-and-forget); panggilan saat transisi
## berlangsung diabaikan.
##
## `fade_in=false` menahan layar tetap hitam setelah scene terpasang (transisi
## belum dianggap selesai) sehingga pemanggil dapat memulihkan state dulu
## (mis. posisi pemain) sebelum memanggil `fade_in()`.
func change_scene(path: String, spawn_id: StringName = DEFAULT_SPAWN_ID, fade_in: bool = true) -> void:
	if _is_transitioning:
		return
	if not ResourceLoader.exists(path):
		push_error("SceneManager: scene tidak ditemukan: %s" % path)
		return

	_is_transitioning = true
	_start_watchdog()
	await _fade_to(1.0)
	if not fade_in and _loading_label != null:
		_loading_label.visible = true

	var err: Error = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneManager: gagal memuat %s (error %d)" % [path, err])
		await _fade_to(0.0)
		if _loading_label != null:
			_loading_label.visible = false
		_end_transition()
		return

	# change_scene_to_file bersifat tertunda: tunggu scene baru terpasang
	# sebelum mencari Player dan spawn point di dalamnya.
	await get_tree().process_frame
	await get_tree().process_frame

	_place_player(spawn_id)

	if not fade_in:
		return

	await _fade_to(0.0)
	_end_transition()


## Memudarkan layar masuk setelah transisi yang ditahan (`change_scene` dengan
## `fade_in=false`). Menyembunyikan label "Memuat…" lalu menutup overlay.
func fade_in() -> void:
	if _loading_label != null:
		_loading_label.visible = false
	await _fade_to(0.0)
	_end_transition()


## Menyalakan pengawas transisi.
func _start_watchdog() -> void:
	if _watchdog != null:
		_watchdog.start()


## Mengakhiri transisi: hentikan pengawas & tandai selesai.
func _end_transition() -> void:
	if _watchdog != null:
		_watchdog.stop()
	_is_transitioning = false


## Pengawas: bila transisi tak kunjung selesai, pulihkan state agar muat
## berikutnya tidak diblokir selamanya.
func _on_watchdog_timeout() -> void:
	if not _is_transitioning:
		return
	push_warning("[SceneManager] transisi macet >%.0f dtk; memulihkan state" % TRANSITION_WATCHDOG_SEC)
	if _loading_label != null:
		_loading_label.visible = false
	if _fade_rect != null:
		_fade_rect.color.a = 0.0
	_is_transitioning = false


func _setup_fade_overlay() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "SceneManagerFade"
	layer.layer = 100
	add_child(layer)

	_fade_rect = ColorRect.new()
	_fade_rect.name = "FadeRect"
	_fade_rect.color = Color(fade_color.r, fade_color.g, fade_color.b, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_fade_rect)

	# Teks "Memuat…" di atas overlay hitam (hanya tampil selama muat save).
	_loading_label = Label.new()
	_loading_label.name = "LoadingLabel"
	_loading_label.text = "Memuat…"
	_loading_label.visible = false
	_loading_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_loading_label.add_theme_font_size_override("font_size", 28)
	_loading_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.9))
	layer.add_child(_loading_label)


func _fade_to(target_alpha: float) -> void:
	if _fade_rect == null:
		return
	if fade_duration <= 0.0:
		_fade_rect.color.a = target_alpha
		return
	var tween: Tween = create_tween()
	tween.tween_property(_fade_rect, "color:a", target_alpha, fade_duration)
	await tween.finished


func _place_player(spawn_id: StringName) -> void:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	var player: Node2D = _find_player(scene)
	if player == null:
		push_warning("SceneManager: Player tidak ditemukan di scene %s" % scene.name)
		return
	var marker: Node2D = _find_spawn_point(spawn_id)
	if marker == null:
		push_warning("SceneManager: spawn_point '%s' tidak ditemukan di scene %s" % [spawn_id, scene.name])
		return
	player.global_position = marker.global_position


func _find_player(scene: Node) -> Node2D:
	var node: Node = scene.find_child("Player", true, false)
	if node is Node2D:
		return node
	return null


func _find_spawn_point(spawn_id: StringName) -> Node2D:
	for node: Node in get_tree().get_nodes_in_group(SPAWN_GROUP):
		if node is Node2D and String(node.name) == String(spawn_id):
			return node
	return null

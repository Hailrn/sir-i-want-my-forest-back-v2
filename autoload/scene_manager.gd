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

## Durasi tiap fase fade (detik). 0 = tanpa animasi.
@export_range(0.0, 3.0, 0.05) var fade_duration: float = 0.35
## Warna overlay fade; alpha awal selalu 0 (transparan).
@export var fade_color: Color = Color(0, 0, 0)

## Peta id level -> path scene (dari `data/levels.json`). Nilai boleh `null`
## untuk level yang belum dibuat.
var levels: Dictionary = {}

var _fade_rect: ColorRect = null
var _is_transitioning: bool = false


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
func change_scene(path: String, spawn_id: StringName = DEFAULT_SPAWN_ID) -> void:
	if _is_transitioning:
		return
	if not ResourceLoader.exists(path):
		push_error("SceneManager: scene tidak ditemukan: %s" % path)
		return

	_is_transitioning = true
	await _fade_to(1.0)

	var err: Error = get_tree().change_scene_to_file(path)
	if err != OK:
		push_error("SceneManager: gagal memuat %s (error %d)" % [path, err])
		await _fade_to(0.0)
		_is_transitioning = false
		return

	# change_scene_to_file bersifat tertunda: tunggu scene baru terpasang
	# sebelum mencari Player dan spawn point di dalamnya.
	await get_tree().process_frame
	await get_tree().process_frame

	_place_player(spawn_id)

	await _fade_to(0.0)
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

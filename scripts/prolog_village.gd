@tool
extends Node2D
## prolog_village — Prolog 2: pertemuan pertama Disa dengan Ibu di desa.
##
## Dipasang sebagai scene mandiri `scenes/levels/lvl_prolog2.tscn` (node
## `PrologVillage`), yang memakai `scenes/maps/village_map.tscn` sebagai latar.
## Scene ini dimasuki dari Prolog 1 (`lvl_prolog.tscn`) setelah cutscene
## kedatangan selesai. Saat dimuat:
##   1. Disa ditempatkan di `PrologSpawn`, lalu berjalan sendiri melewati
##      `WalkPath` menuju `TalkPoint` di dekat Ibu.
##   2. Dialog `data/dialog/prolog.dialogue` dimulai otomatis (Disa bertanya
##      kenapa desa berkabut, Ibu menjelaskan hutan dibakar, pemain mengisi
##      nama lewat popup, lalu Ibu menyuruh Disa berjalan keliling desa).
##   3. Setelah dialog selesai, `prolog_village_done` diset true. Bila
##      `advance_to_village` true (default) scene berpindah ke desa sungguhan
##      (`village_scene_path`, default `lvl_village.tscn`); bila false pemain
##      tetap di `lvl_prolog2` dan bebas menjelajah desa.
##
## Jalur auto-walk mudah diubah: geser `Marker2D` di bawah `WalkPath` (urut dari
## atas ke bawah), `PrologSpawn`, dan `TalkPoint` langsung di viewport. Garis
## pratinjau jalur digambar di editor. Bila marker tidak ada, dipakai nilai
## `walk_points`/`talk_point` sebagai cadangan.
##
## Selama cutscene input pemain dibekukan (fisika & area interaksi mati), Ibu
## tidak bisa diinteraksi, dan gerbang level (bila ada di scene) dinonaktifkan
## sementara agar auto-walk tidak memicu perpindahan scene. Semua dikembalikan
## sebelum berpindah ke desa.

const DONE_META: StringName = &"prolog_village_done"
const BALLOON_SCENE_PATH: String = "res://scenes/ui/ui_dialogue_balloon.tscn"
const GATE_SCRIPT_PATH: String = "res://scripts/env_level_gate.gd"
## Urutan oktan (45°) untuk pemetaan arah -> nama animasi 8 arah.
const FACING_OCTANTS: Array[StringName] = [
	&"right", &"down_right", &"down", &"down_left",
	&"left", &"up_left", &"up", &"up_right",
]

@export_group("Actors")
@export var player_path: NodePath = ^"../Player"
@export var ibu_path: NodePath = ^"../Ibu"

@export_group("Movement")
## Kecepatan jalan Disa selama cutscene (px/dtk); lebih pelan dari jalan biasa.
@export var walk_speed: float = 70.0
## Marker2D titik muncul Disa saat cutscene dimulai.
@export var spawn_marker_path: NodePath = ^"PrologSpawn"
## Node2D yang **anak Marker2D**-nya menentukan jalur Disa, urut dari atas ke
## bawah. Geser marker langsung di viewport; jalur digambar di editor.
@export var path_root_path: NodePath = ^"WalkPath"
## Marker2D tempat Disa berhenti dan berbicara dengan Ibu.
@export var talk_marker_path: NodePath = ^"TalkPoint"
## Cadangan bila marker jalur kosong: titik jalan sebagai koordinat.
@export var walk_points: Array[Vector2] = []
## Cadangan bila `talk_marker_path` kosong: titik bicara sebagai koordinat.
@export var talk_point: Vector2 = Vector2(-266, 130)
## Arah hadap Disa saat muncul (sebelum mulai berjalan).
@export_enum("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right") var spawn_facing: String = "up_right"

@export_group("Dialogue")
## Berkas dialog pertemuan dengan Ibu (Prolog 2).
@export_file("*.dialogue") var dialogue_path: String = "res://data/dialog/prolog.dialogue"
## Arah hadap Ibu selama cutscene (nama sufiks animasi `idle_*`).
@export_enum("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right") var ibu_facing: String = "down"

@export_group("Scene")
## Scene desa tujuan setelah Prolog 2 selesai (pemain bebas berjalan keliling).
@export_file("*.tscn") var village_scene_path: String = "res://scenes/levels/lvl_village.tscn"
## Bila true (perilaku lama): setelah dialog Ibu, scene berpindah ke
## `village_scene_path`. Bila false: pemain tetap di `lvl_prolog2` dan bebas
## menjelajah desa (NPC + gerbang level ada di scene ini).
@export var advance_to_village: bool = true

@export_group("Pacing")
## Jumlah frame tunggu agar SceneManager selesai menempatkan Player + fade masuk.
@export var settle_frames: int = 4
## Batas tunggu (dtk) sampai transisi fade SceneManager selesai.
@export var max_transition_wait: float = 3.0
## Jeda (dtk) setelah dialog Prolog 2 selesai sebelum berpindah ke desa.
@export var post_dialogue_delay: float = 0.6

var _player: Node2D = null
var _ibu: Node2D = null
var _player_camera: Camera2D = null
var _player_camera_smoothing: bool = true
## Gerbang level yang dinonaktifkan sementara selama cutscene.
var _disabled_gates: Array[Node] = []
## True selama cutscene berjalan; mencegah penyelesaian ganda.
var _running: bool = false


func _ready() -> void:
	# Skrip ini `@tool`; di editor hanya menggambar jalur, jangan jalankan cutscene.
	if Engine.is_editor_hint():
		return
	_player = get_node_or_null(player_path) as Node2D
	_ibu = get_node_or_null(ibu_path) as Node2D
	_begin.call_deferred()


func _process(_delta: float) -> void:
	# Segarkan gambar jalur di editor agar ikut saat marker digeser.
	if Engine.is_editor_hint():
		queue_redraw()


# ---------------------------------------------------------------------------
# Titik jalur: ambil dari marker (bisa digeser di viewport) bila ada, jika tidak
# dari nilai `walk_points`/`talk_point`. Semua dalam koordinat global scene.
# ---------------------------------------------------------------------------

## Ambil posisi global semua anak Marker2D dari sebuah Node2D (urut dari atas).
func _marker_points(root_path: NodePath) -> Array[Vector2]:
	var result: Array[Vector2] = []
	var root_node: Node = get_node_or_null(root_path)
	if root_node != null:
		for child: Node in root_node.get_children():
			if child is Marker2D:
				result.append((child as Marker2D).global_position)
	return result


## Daftar titik jalan Disa berurutan dari anak Marker2D `path_root_path`.
func get_walk_points() -> Array[Vector2]:
	var result: Array[Vector2] = _marker_points(path_root_path)
	if result.is_empty():
		for point: Vector2 in walk_points:
			result.append(to_global(point))
	return result


## Titik muncul Disa.
func get_spawn_point() -> Vector2:
	var marker: Node = get_node_or_null(spawn_marker_path)
	if marker is Marker2D:
		return (marker as Marker2D).global_position
	if _player != null:
		return _player.global_position
	return to_global(Vector2.ZERO)


## Titik Disa berhenti dan berbicara dengan Ibu.
func get_talk_point() -> Vector2:
	var marker: Node = get_node_or_null(talk_marker_path)
	if marker is Marker2D:
		return (marker as Marker2D).global_position
	if _ibu != null:
		return _ibu.global_position + Vector2(34, 26)
	return to_global(talk_point)


## Gambar pratinjau jalur di editor 2D (hanya di editor).
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var font: Font = ThemeDB.fallback_font
	var spawn_pt: Vector2 = get_spawn_point()
	var talk_pt: Vector2 = get_talk_point()
	var points: Array[Vector2] = get_walk_points()
	var poly: PackedVector2Array = PackedVector2Array()
	poly.append(to_local(spawn_pt))
	for p: Vector2 in points:
		poly.append(to_local(p))
	poly.append(to_local(talk_pt))
	if poly.size() >= 2:
		draw_polyline(poly, Color(1.0, 0.85, 0.25, 0.85), 2.0, true)
	for i: int in points.size():
		var lp: Vector2 = to_local(points[i])
		draw_circle(lp, 6.0, Color(1.0, 0.85, 0.25, 0.9))
		draw_arc(lp, 6.0, 0.0, TAU, 20, Color(0.15, 0.12, 0.0, 0.9), 1.5, true)
		draw_string(font, lp + Vector2(9, -8), str(i + 1),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.95, 0.7, 1.0))
	_draw_marker(to_local(spawn_pt), Color(0.35, 0.9, 0.4, 0.95))
	_draw_marker(to_local(talk_pt), Color(0.95, 0.4, 0.35, 0.95))


func _draw_marker(local_pos: Vector2, color: Color) -> void:
	draw_circle(local_pos, 7.0, color)
	draw_arc(local_pos, 7.0, 0.0, TAU, 20, Color(1, 1, 1, 0.85), 1.5, true)
	draw_line(local_pos + Vector2(-10, 0), local_pos + Vector2(10, 0), color, 2.0)
	draw_line(local_pos + Vector2(0, -10), local_pos + Vector2(0, 10), color, 2.0)


# ---------------------------------------------------------------------------
# Alur cutscene
# ---------------------------------------------------------------------------

func _begin() -> void:
	# Beri SceneManager waktu menempatkan Player dan menyelesaikan fade masuk.
	for i: int in settle_frames:
		await get_tree().process_frame
	var waited: float = 0.0
	while SceneManager.is_transitioning() and waited < max_transition_wait:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if not is_inside_tree():
		return
	if GameState.get_meta(DONE_META, false):
		# Sudah pernah menyelesaikan Prolog 2 (mis. muat save) -> langsung desa.
		if advance_to_village:
			_go_to_village()
		return
	_running = true
	_prepare_cutscene()
	await _walk_to_ibu()
	if not _running or not is_inside_tree():
		return
	_start_dialogue()


## Membekukan input pemain, menonaktifkan interaksi Ibu & gerbang level, lalu
## menempatkan Disa di titik muncul.
func _prepare_cutscene() -> void:
	if _player != null:
		_player.global_position = get_spawn_point()
		_player.set("facing", StringName(spawn_facing))
		_player.set("_is_moving", false)
		_player.set("velocity", Vector2.ZERO)
		_player.set_physics_process(false)
		_player.call("_update_animation")
		var interaction: Node = _player.get_node_or_null("InteractionArea")
		if interaction != null:
			interaction.set_process(false)
		_player_camera = _player.get_node_or_null("Camera2D") as Camera2D
		if _player_camera != null:
			_player_camera_smoothing = _player_camera.position_smoothing_enabled
			_player_camera.position_smoothing_enabled = false
			_player_camera.reset_smoothing()
	if _ibu is Interactable:
		(_ibu as Interactable).enabled = false
	_set_ibu_facing(ibu_facing)
	_disable_gates()


## Nonaktifkan semua `env_level_gate` sementara agar auto-walk tidak memicu
## perpindahan scene bila jalur melewati zona gerbang.
func _disable_gates() -> void:
	_disabled_gates.clear()
	var gate_script: Script = load(GATE_SCRIPT_PATH) as Script
	if gate_script == null:
		return
	var root_node: Node = get_parent()
	if root_node == null:
		root_node = get_tree().current_scene
	if root_node == null:
		return
	for node: Node in root_node.find_children("*", "Area2D", true, false):
		if node.get_script() != gate_script:
			continue
		if bool(node.get("enabled")):
			node.set("enabled", false)
			_disabled_gates.append(node)


## Disa berjalan sendiri melewati `WalkPath` lalu berhenti di `TalkPoint`.
func _walk_to_ibu() -> void:
	var points: Array[Vector2] = get_walk_points()
	points.append(get_talk_point())
	await _walk_path(points)
	_face_toward_ibu()


## Gerakkan Disa pelan melewati titik-titik (tween per segmen).
func _walk_path(points: Array[Vector2], speed: float = -1.0) -> void:
	if _player == null:
		return
	var move_speed: float = speed if speed > 0.0 else walk_speed
	_player.set("_is_moving", true)
	var from: Vector2 = _player.global_position
	for target: Vector2 in points:
		var delta: Vector2 = target - from
		if delta.length_squared() > 0.0001:
			_player.set("facing", _facing_from(delta))
			_player.call("_update_animation")
		var duration: float = maxf(from.distance_to(target) / maxf(move_speed, 1.0), 0.05)
		var tween: Tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(_player, "global_position", target, duration)
		await tween.finished
		if not is_inside_tree():
			return
		from = target
	_player.set("_is_moving", false)
	_player.call("_update_animation")


func _face_toward_ibu() -> void:
	if _player == null or _ibu == null:
		return
	var delta: Vector2 = _ibu.global_position - _player.global_position
	_player.set("facing", _facing_from(delta) if delta != Vector2.ZERO else &"left")
	_player.set("_is_moving", false)
	_player.call("_update_animation")


func _facing_from(delta: Vector2) -> StringName:
	if delta == Vector2.ZERO:
		return &"down"
	var degrees: float = fposmod(rad_to_deg(delta.angle()), 360.0)
	var octant: int = int(round(degrees / 45.0)) % FACING_OCTANTS.size()
	return FACING_OCTANTS[octant]


func _set_ibu_facing(facing: String) -> void:
	var sprite: AnimatedSprite2D = _get_ibu_sprite()
	if sprite == null:
		return
	var anim: StringName = StringName("idle_%s" % facing)
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)


func _get_ibu_sprite() -> AnimatedSprite2D:
	if _ibu == null:
		return null
	return _ibu.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D


## Mulai dialog Prolog 2; selesai -> kendali dikembalikan ke pemain.
func _start_dialogue() -> void:
	var resource: DialogueResource = load(dialogue_path) as DialogueResource
	var balloon: PackedScene = load(BALLOON_SCENE_PATH) as PackedScene
	if resource == null:
		push_warning("[PrologVillage] dialogue tidak ditemukan: %s" % dialogue_path)
		_finish_cutscene()
		return
	if balloon == null:
		push_warning("[PrologVillage] balloon tidak ditemukan: %s" % BALLOON_SCENE_PATH)
		_finish_cutscene()
		return
	if not DialogueManager.dialogue_ended.is_connected(_on_dialogue_ended):
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	DialogueManager.show_dialogue_balloon_scene(balloon, resource, "start")


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if not _running or resource == null:
		return
	if resource.resource_path != dialogue_path:
		return
	_finish_cutscene()


## Tandai Prolog 2 selesai, kembalikan kendali pemain/Ibu/gerbang sebentar, lalu
## berpindah ke desa sungguhan tempat pemain bebas berjalan keliling kampung.
func _finish_cutscene() -> void:
	if not _running:
		return
	_running = false
	GameState.set_meta(DONE_META, true)
	if is_instance_valid(_player):
		_player.set_physics_process(true)
		var interaction: Node = _player.get_node_or_null("InteractionArea")
		if interaction != null:
			interaction.set_process(true)
		if is_instance_valid(_player_camera):
			_player_camera.position_smoothing_enabled = _player_camera_smoothing
			_player_camera.reset_smoothing()
	if _ibu is Interactable:
		(_ibu as Interactable).enabled = true
	for node: Node in _disabled_gates:
		if is_instance_valid(node):
			node.set("enabled", true)
	_disabled_gates.clear()
	if advance_to_village:
		print("[PrologVillage] Prolog 2 selesai; berpindah ke desa")
		_go_to_village()
	else:
		print("[PrologVillage] Prolog 2 selesai; pemain bebas menjelajah desa")


## Berpindah ke scene desa (`village_scene_path`) setelah jeda singkat, menunggu
## sampai transisi scene sebelumnya benar-benar selesai lebih dulu.
func _go_to_village() -> void:
	if village_scene_path.is_empty():
		push_warning("[PrologVillage] village_scene_path kosong; tetap di Prolog 2")
		return
	if post_dialogue_delay > 0.0:
		await _wait(post_dialogue_delay)
	if not is_inside_tree():
		return
	var waited: float = 0.0
	while SceneManager.is_transitioning() and waited < max_transition_wait:
		await get_tree().process_frame
		waited += get_process_delta_time()
	if not is_inside_tree():
		return
	SceneManager.change_scene(village_scene_path)


## Tunggu `seconds` detik memakai timer scene (aman bila node dihapus).
func _wait(seconds: float) -> void:
	await get_tree().create_timer(maxf(seconds, 0.0)).timeout
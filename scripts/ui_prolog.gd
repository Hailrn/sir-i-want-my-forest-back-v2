extends Node2D
## ui_prolog — cutscene pembuka isometrik: Disa turun dari bus di terminal desa,
## berjalan pelan menghampiri Ibu, lalu berbicara (Sprint 3 Prompt 14; revisi
## pasca-handover 23m).
##
## Alur:
##   1. Bus (placeholder kotak isometrik) datang dari luar layar lalu berhenti.
##   2. Disa turun dari bus, berjalan pelan menuju Ibu di depan rumah.
##   3. `data/dialog/prolog.dialogue` diputar lewat balon dialog.
##   4. Setelah dialog selesai, Disa berjalan pergi ke desa dan bus pergi,
##      lalu pindah ke `lvl_village`.
##
## Selama cutscene input pemain dibekukan (fisika & area interaksi mati, Ibu
## tidak bisa diajak bicara) dan kamera memakai `CutsceneCamera` (zoom 1) agar
## seluruh stasiun–desa terlihat. Visual isometrik memakai tileset rumput yang
## sudah ada; bus/rumah/stasiun masih placeholder Polygon2D (AGENTS.md §2, D-008).

const PROLOG_DIALOGUE_PATH: String = "res://data/dialog/prolog.dialogue"
const BALLOON_SCENE_PATH: String = "res://scenes/ui/ui_dialogue_balloon.tscn"
## Urutan oktan (45°) untuk pemetaan arah -> nama animasi 8 arah.
const FACING_OCTANTS: Array[StringName] = [
	&"right", &"down_right", &"down", &"down_left",
	&"left", &"up_left", &"up", &"up_right",
]

@export_group("Movement")
## Kecepatan jalan Disa di cutscene (px/dtk); lebih pelan dari jalan biasa.
@export var walk_speed: float = 90.0
## Titik-titik jalan dari terminal menuju Ibu (koordinat dunia).
@export var walk_points: Array[Vector2] = [
	Vector2(-60, -31), Vector2(90, 20), Vector2(230, 68), Vector2(455, 40),
]
## Titik Disa berjalan pergi ke desa setelah dialog selesai.
@export var exit_point: Vector2 = Vector2(650, 240)
## Arah hadap Disa saat muncul dari bus (sebelum mulai berjalan).
@export_enum("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right") var spawn_facing: String = "down"

@export_group("Bus")
## Kecepatan bus datang/pergi (px/dtk).
@export var bus_speed: float = 380.0
## Offset posisi awal bus dari titik parkir saat **datang** (mis. dari kiri
## `(-900, 0)`, dari kanan `(900, 0)`).
@export var bus_entry_offset: Vector2 = Vector2(-900, 0)
## Offset tujuan bus dari titik parkir saat **pergi/despawn** (boleh sama atau
## berbeda dari `bus_entry_offset`, mis. keluar ke kanan `(900, 0)`).
@export var bus_exit_offset: Vector2 = Vector2(-900, 0)

@export_group("Pacing")
## Jumlah frame tunggu agar SceneManager selesai menempatkan Player + fade masuk.
@export var settle_frames: int = 4
## Jeda (dtk) setelah bus berhenti sebelum Disa mulai berjalan.
@export var delay_before_walk: float = 0.35
## Jeda (dtk) setelah Disa sampai di depan Ibu sebelum dialog dimulai.
@export var delay_before_dialog: float = 0.25

@export_group("Actors & Scene")
## Arah hadap Ibu selama cutscene (nama sufiks animasi `idle_*`).
@export_enum("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right") var ibu_facing: String = "left"
## Scene tujuan setelah cutscene prolog selesai.
@export_file("*.tscn") var village_scene_path: String = "res://scenes/levels/lvl_village.tscn"
@export var player_path: NodePath = ^"Player"
@export var ibu_path: NodePath = ^"Ibu"
@export var bus_path: NodePath = ^"Bus"
@export var camera_path: NodePath = ^"CutsceneCamera"

## True setelah berpindah scene agar transisi tidak terpicu dua kali.
var _finished: bool = false
var _player: Node2D = null
var _ibu: Node2D = null
var _bus: Node2D = null
var _cutscene_camera: Camera2D = null
## Posisi parkir bus (diambil dari scene).
var _bus_home: Vector2 = Vector2.ZERO


func _ready() -> void:
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_player = get_node_or_null(player_path) as Node2D
	_ibu = get_node_or_null(ibu_path) as Node2D
	_bus = get_node_or_null(bus_path) as Node2D
	_cutscene_camera = get_node_or_null(camera_path) as Camera2D
	_prepare_cutscene()
	_begin.call_deferred()


## Membekukan input pemain, menonaktifkan interaksi Ibu, memakai kamera cutscene,
## dan menyembunyikan Disa sampai bus berhenti.
func _prepare_cutscene() -> void:
	if _player != null:
		_player.set_physics_process(false)
		_player.set("velocity", Vector2.ZERO)
		_player.visible = false
		var interaction: Node = _player.get_node_or_null("InteractionArea")
		if interaction != null:
			interaction.set_process(false)
		var player_cam: Camera2D = _player.get_node_or_null("Camera2D") as Camera2D
		if player_cam != null:
			player_cam.enabled = false
	if _cutscene_camera != null:
		_cutscene_camera.enabled = true
		_cutscene_camera.make_current()
	if _ibu is Interactable:
		(_ibu as Interactable).enabled = false
	var ibu_sprite: AnimatedSprite2D = _get_ibu_sprite()
	if ibu_sprite != null:
		ibu_sprite.play(StringName("idle_%s" % ibu_facing))
	if _bus != null:
		_bus_home = _bus.position
		_bus.position = _bus_home + bus_entry_offset


func _begin() -> void:
	# Beri SceneManager waktu menempatkan Player di spawn point & fade masuk.
	for i: int in settle_frames:
		await get_tree().process_frame
	if _bus != null:
		await _bus_arrive()
	if _player != null:
		_player.visible = true
		_player.set("facing", StringName(spawn_facing))
		_player.set("_is_moving", false)
		_player.call("_update_animation")
	await _wait(delay_before_walk)
	await _walk_path(walk_points, walk_speed)
	_face_toward_ibu()
	await _wait(delay_before_dialog)
	_start_prolog()


## Animasi bus datang dari luar layar lalu berhenti di terminal.
func _bus_arrive() -> void:
	var duration: float = maxf(bus_entry_offset.length() / maxf(bus_speed, 1.0), 0.1)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_bus, "position", _bus_home, duration)
	await tween.finished


## Disa berjalan pelan melewati serangkaian titik (tween per segmen).
func _walk_path(points: Array[Vector2], speed: float) -> void:
	if _player == null:
		return
	_player.set("_is_moving", true)
	var from: Vector2 = _player.global_position
	for target: Vector2 in points:
		var delta: Vector2 = target - from
		if delta.length_squared() > 0.0001:
			_player.set("facing", _facing_from(delta))
			_player.call("_update_animation")
		var duration: float = maxf(from.distance_to(target) / maxf(speed, 1.0), 0.05)
		var tween: Tween = create_tween()
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(_player, "global_position", target, duration)
		await tween.finished
		from = target
	_player.set("_is_moving", false)
	_player.call("_update_animation")


func _face_toward_ibu() -> void:
	if _player == null or _ibu == null:
		return
	var delta: Vector2 = _ibu.global_position - _player.global_position
	_player.set("facing", _facing_from(delta) if delta != Vector2.ZERO else &"right")
	_player.set("_is_moving", false)
	_player.call("_update_animation")


func _facing_from(delta: Vector2) -> StringName:
	if delta == Vector2.ZERO:
		return &"down"
	var degrees: float = fposmod(rad_to_deg(delta.angle()), 360.0)
	var octant: int = int(round(degrees / 45.0)) % FACING_OCTANTS.size()
	return FACING_OCTANTS[octant]


func _start_prolog() -> void:
	var resource: DialogueResource = load(PROLOG_DIALOGUE_PATH) as DialogueResource
	if resource == null:
		push_warning("[Prolog] dialogue tidak ditemukan: %s" % PROLOG_DIALOGUE_PATH)
		_finish_sequence()
		return
	var balloon: PackedScene = load(BALLOON_SCENE_PATH) as PackedScene
	print("[Prolog] memutar prolog.dialogue (cutscene isometrik)")
	DialogueManager.show_dialogue_balloon_scene(balloon, resource, "start")


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _finished:
		return
	if resource == null or resource.resource_path != PROLOG_DIALOGUE_PATH:
		return
	_finish_sequence()


## Setelah dialog: Disa berjalan pergi ke desa sambil bus berangkat, lalu
## pindah ke scene desa.
func _finish_sequence() -> void:
	if _finished:
		return
	_finished = true
	print("[Prolog] selesai -> desa")
	var bus_tween: Tween = null
	if _bus != null:
		var duration: float = maxf(bus_exit_offset.length() / maxf(bus_speed, 1.0), 0.1)
		bus_tween = create_tween()
		bus_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		bus_tween.tween_property(_bus, "position", _bus_home + bus_exit_offset, duration)
	await _walk_path([exit_point], walk_speed)
	if bus_tween != null and bus_tween.is_running():
		await bus_tween.finished
	SceneManager.change_scene(village_scene_path)


func _get_ibu_sprite() -> AnimatedSprite2D:
	if _ibu == null:
		return null
	return _ibu.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D


func _wait(seconds: float) -> void:
	await get_tree().create_timer(maxf(seconds, 0.0)).timeout
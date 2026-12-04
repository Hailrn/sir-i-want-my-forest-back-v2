@tool
extends Node2D
## ui_prolog — cutscene pembuka isometrik: Disa turun dari bus di terminal desa,
## berjalan pelan menghampiri Ibu, lalu berbicara (Sprint 3 Prompt 14; revisi
## pasca-handover 23m).
##
## Alur:
##   1. Bus (placeholder kotak isometrik) datang dari luar layar lalu berhenti.
##   2. Disa turun dari bus — belum berjalan ke mana-mana.
##   3. Bus pergi meninggalkan terminal.
##   4. Disa berbicara pada diri sendiri (`data/dialog/prolog_monolog.dialogue`).
##   5. Setelah dialog, Disa berjalan menyusuri jalur lalu layar memudar dan
##      pindah ke desa.
##
## Pertemuan pertama dengan Ibu TIDAK terjadi di scene ini; scene pertemuan itu
## dibuat terpisah nanti.
##
## Selama cutscene input pemain dibekukan (fisika & area interaksi mati) dan
## kamera memakai `CutsceneCamera` agar seluruh stasiun–desa terlihat. Visual
## isometrik memakai tileset rumput; bus/stasiun memakai placeholder
## (AGENTS.md §2, D-008).

const MONOLOGUE_DIALOGUE_PATH: String = "res://data/dialog/prolog_monolog.dialogue"
const BALLOON_SCENE_PATH: String = "res://scenes/ui/ui_dialogue_balloon.tscn"
## Urutan oktan (45°) untuk pemetaan arah -> nama animasi 8 arah.
const FACING_OCTANTS: Array[StringName] = [
	&"right", &"down_right", &"down", &"down_left",
	&"left", &"up_left", &"up", &"up_right",
]

@export_group("Movement")
## Kecepatan jalan Disa di cutscene (px/dtk); lebih pelan dari jalan biasa.
@export var walk_speed: float = 90.0
## Node2D yang **anak Marker2D**-nya menentukan jalur Disa, urut dari atas ke
## bawah. Geser marker langsung di viewport; jalur digambar di editor. Bila
## kosong, dipakai `walk_points`.
@export var path_root_path: NodePath = ^"WalkPath"
## Cadangan bila `path_root_path` kosong: titik jalan sebagai koordinat.
@export var walk_points: Array[Vector2] = [
	Vector2(-5, -70), Vector2(169, -94), Vector2(332, -119), Vector2(496, -143),
]
## Marker2D tujuan Disa pergi setelah dialog (digambar di editor). Bila kosong,
## dipakai `exit_point`.
@export var exit_marker_path: NodePath = ^"ExitPoint"
## Cadangan bila `exit_marker_path` kosong: tujuan pergi sebagai koordinat.
@export var exit_point: Vector2 = Vector2(906, -205)
## Marker2D titik muncul Disa (untuk tampilan editor saja). Kosongkan bila tak perlu.
@export var spawn_marker_path: NodePath = ^"default"
## Arah hadap Disa saat muncul dari bus (sebelum mulai berjalan).
@export_enum("right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right") var spawn_facing: String = "down"

@export_group("Bus")
## Kecepatan bus datang/pergi (px/dtk).
@export var bus_speed: float = 380.0
## Node2D berisi **anak Marker2D**: jalur bus saat DATANG (titik pertama =
## muncul dari luar; titik terakhir = posisi parkir). Geser marker di viewport.
## Bila kosong, dipakai `bus_entry_offset`.
@export var bus_entry_path: NodePath = ^"BusEntryPath"
## Node2D berisi **anak Marker2D**: jalur bus saat PERGI/despawn (mulai dari
## posisi parkir, keluar lewat titik-titik). Bila kosong, dipakai
## `bus_exit_offset`.
@export var bus_exit_path: NodePath = ^"BusExitPath"
## Cadangan bila `bus_entry_path` kosong: offset awal bus dari titik parkir.
@export var bus_entry_offset: Vector2 = Vector2(-900, 0)
## Cadangan bila `bus_exit_path` kosong: offset tujuan bus dari titik parkir.
@export var bus_exit_offset: Vector2 = Vector2(-900, 0)

@export_group("Pacing")
## Jumlah frame tunggu agar SceneManager selesai menempatkan Player + fade masuk.
@export var settle_frames: int = 4
## Jeda (dtk) setelah Disa turun dari bus sebelum bus pergi.
@export var delay_after_exit: float = 0.35
## Jeda (dtk) sebelum monolog Disa dimulai (setelah bus pergi).
@export var delay_before_monologue: float = 0.25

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
	# Skrip ini `@tool`; di editor hanya untuk menggambar jalur, jangan jalankan
	# cutscene (input/DIALOG/SceneManager hanya untuk runtime).
	if Engine.is_editor_hint():
		return
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_player = get_node_or_null(player_path) as Node2D
	_ibu = get_node_or_null(ibu_path) as Node2D
	_bus = get_node_or_null(bus_path) as Node2D
	_cutscene_camera = get_node_or_null(camera_path) as Camera2D
	_prepare_cutscene()
	_begin.call_deferred()


func _process(_delta: float) -> void:
	# Segarkan gambar jalur di editor agar ikut saat marker digeser.
	if Engine.is_editor_hint():
		queue_redraw()


# ---------------------------------------------------------------------------
# Titik jalur: ambil dari marker (bisa digeser di viewport) bila ada, jika tidak
# dari nilai `walk_points`/`exit_point`. Semua dalam koordinat global scene.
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


## Jalur bus saat datang (marker terakhir = posisi parkir).
func get_bus_entry_points() -> Array[Vector2]:
	return _marker_points(bus_entry_path)


## Jalur bus saat pergi.
func get_bus_exit_points() -> Array[Vector2]:
	return _marker_points(bus_exit_path)


## Titik tujuan Disa pergi setelah dialog.
func get_exit_point() -> Vector2:
	var marker: Node = get_node_or_null(exit_marker_path)
	if marker is Marker2D:
		return (marker as Marker2D).global_position
	return to_global(exit_point)


## Titik muncul Disa (untuk gambar editor).
func get_spawn_point() -> Vector2:
	var marker: Node = get_node_or_null(spawn_marker_path)
	if marker is Marker2D:
		return (marker as Marker2D).global_position
	return to_global(Vector2.ZERO)


## Gambar pratinjau jalur di editor 2D (hanya di editor).
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var font: Font = ThemeDB.fallback_font
	var points: Array[Vector2] = get_walk_points()
	var exit_pt: Vector2 = get_exit_point()
	var spawn_pt: Vector2 = get_spawn_point()
	var poly: PackedVector2Array = PackedVector2Array()
	if not points.is_empty():
		poly.append(to_local(spawn_pt))
		for p: Vector2 in points:
			poly.append(to_local(p))
		poly.append(to_local(exit_pt))
		# Garis jalur.
		draw_polyline(poly, Color(1.0, 0.85, 0.25, 0.85), 2.0, true)
	# Titik walik.
	for i: int in points.size():
		var lp: Vector2 = to_local(points[i])
		draw_circle(lp, 6.0, Color(1.0, 0.85, 0.25, 0.9))
		draw_arc(lp, 6.0, 0.0, TAU, 20, Color(0.15, 0.12, 0.0, 0.9), 1.5, true)
		draw_string(font, lp + Vector2(9, -8), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(1.0, 0.95, 0.7, 1.0))
	# Marker spawn (hijau) & exit (merah).
	_draw_marker(to_local(spawn_pt), Color(0.35, 0.9, 0.4, 0.95))
	_draw_marker(to_local(exit_pt), Color(0.95, 0.4, 0.35, 0.95))
	# Jalur bus: datang (oranye) & pergi (biru).
	_draw_path_markers(get_bus_entry_points(), Color(0.95, 0.6, 0.2, 0.9), "in", font)
	_draw_path_markers(get_bus_exit_points(), Color(0.45, 0.7, 0.95, 0.9), "out", font)


## Gambar garis + dot + label nomor untuk sekumpulan titik jalur.
func _draw_path_markers(points: Array[Vector2], color: Color, label_prefix: String, font: Font) -> void:
	if points.is_empty():
		return
	var poly: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in points:
		poly.append(to_local(p))
	if poly.size() >= 2:
		draw_polyline(poly, color, 2.0, true)
	for i: int in points.size():
		var lp: Vector2 = to_local(points[i])
		draw_circle(lp, 5.0, color)
		draw_arc(lp, 5.0, 0.0, TAU, 16, Color(0.05, 0.05, 0.05, 0.8), 1.2, true)
		draw_string(font, lp + Vector2(7, -6), "%s%d" % [label_prefix, i + 1], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, color)


func _draw_marker(local_pos: Vector2, color: Color) -> void:
	draw_circle(local_pos, 7.0, color)
	draw_arc(local_pos, 7.0, 0.0, TAU, 20, Color(1, 1, 1, 0.85), 1.5, true)
	draw_line(local_pos + Vector2(-10, 0), local_pos + Vector2(10, 0), color, 2.0)
	draw_line(local_pos + Vector2(0, -10), local_pos + Vector2(0, 10), color, 2.0)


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
		var entry_pts: Array[Vector2] = get_bus_entry_points()
		if not entry_pts.is_empty():
			_bus_home = entry_pts[entry_pts.size() - 1]
			_bus.global_position = entry_pts[0]
		else:
			_bus_home = _bus.global_position
			_bus.global_position = _bus_home + bus_entry_offset


func _begin() -> void:
	# Beri SceneManager waktu menempatkan Player di spawn point & fade masuk.
	for i: int in settle_frames:
		await get_tree().process_frame
	# 1. Bus datang.
	if _bus != null:
		await _bus_arrive()
	# 2. Disa turun dari bus — muncul saja, belum berjalan.
	if _player != null:
		_player.visible = true
		_player.set("facing", StringName(spawn_facing))
		_player.set("_is_moving", false)
		_player.call("_update_animation")
	await _wait(delay_after_exit)
	# 3. Bus pergi meninggalkan terminal.
	await _bus_leave()
	# 4. Disa berbicara pada diri sendiri.
	await _wait(delay_before_monologue)
	_start_monologue()


## Animasi bus datang dari luar layar lalu berhenti di terminal.
func _bus_arrive() -> void:
	if _bus == null:
		return
	var pts: Array[Vector2] = get_bus_entry_points()
	if not pts.is_empty():
		await _travel(_bus, pts, bus_speed, Tween.TRANS_SINE, Tween.EASE_OUT)
		return
	var duration: float = maxf(bus_entry_offset.length() / maxf(bus_speed, 1.0), 0.1)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_bus, "global_position", _bus_home, duration)
	await tween.finished


## Animasi bus pergi/despawn dari terminal.
func _bus_leave() -> void:
	if _bus == null:
		return
	var pts: Array[Vector2] = get_bus_exit_points()
	if not pts.is_empty():
		await _travel(_bus, pts, bus_speed, Tween.TRANS_SINE, Tween.EASE_IN)
		return
	var duration: float = maxf(bus_exit_offset.length() / maxf(bus_speed, 1.0), 0.1)
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_property(_bus, "global_position", _bus_home + bus_exit_offset, duration)
	await tween.finished


## Gerakkan node melewati titik-titik (tween per segmen); segmen nol dilewati.
func _travel(node: Node2D, points: Array[Vector2], speed: float, trans: Tween.TransitionType, ease_type: Tween.EaseType) -> void:
	var from: Vector2 = node.global_position
	for target: Vector2 in points:
		var dist: float = from.distance_to(target)
		if dist < 0.01:
			continue
		var duration: float = maxf(dist / maxf(speed, 1.0), 0.05)
		var tween: Tween = create_tween()
		tween.set_trans(trans).set_ease(ease_type)
		tween.tween_property(node, "global_position", target, duration)
		await tween.finished
		from = target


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


func _start_monologue() -> void:
	var resource: DialogueResource = load(MONOLOGUE_DIALOGUE_PATH) as DialogueResource
	if resource == null:
		push_warning("[Prolog] dialogue tidak ditemukan: %s" % MONOLOGUE_DIALOGUE_PATH)
		_finish_sequence()
		return
	var balloon: PackedScene = load(BALLOON_SCENE_PATH) as PackedScene
	print("[Prolog] memutar monolog (cutscene isometrik)")
	DialogueManager.show_dialogue_balloon_scene(balloon, resource, "start")


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _finished:
		return
	if resource == null or resource.resource_path != MONOLOGUE_DIALOGUE_PATH:
		return
	_finish_sequence()


## Setelah monolog: Disa berjalan menyusuri jalur, lalu layar memudar ke desa.
func _finish_sequence() -> void:
	if _finished:
		return
	_finished = true
	print("[Prolog] monolog selesai -> Disa berjalan -> desa")
	var path: Array[Vector2] = get_walk_points()
	path.append(get_exit_point())
	await _walk_path(path, walk_speed)
	if not is_inside_tree():
		return
	SceneManager.change_scene(village_scene_path)


func _get_ibu_sprite() -> AnimatedSprite2D:
	if _ibu == null:
		return null
	return _ibu.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D


func _wait(seconds: float) -> void:
	await get_tree().create_timer(maxf(seconds, 0.0)).timeout

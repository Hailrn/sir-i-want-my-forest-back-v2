extends Node
## hallucination_director — memunculkan musuh ekstra saat halusinasi memuncak.
##
## Dipasang sebagai node anak di tiap level hutan (lvl_1/2/3). Saat intensitas
## halusinasi (`GameState.get_hallucination_intensity()`, naik seiring sanity
## turun) melewati ambang, director menambah sejumlah musuh ekstra (dibatasi
## `hallucination_extra_enemies_max`) di sekitar musuh yang sudah ada. Saat
## intensitas turun (pemain memulihkan mental), musuh ekstra berlebih dihapus.
##
## Efek halusinasi lain (musuh lebih cepat & peka, area lebih gelap) diterapkan
## langsung oleh `enemy_patrol`/`enemy_guardian`/`env_darkness` lewat `GameState`,
## jadi director hanya mengurus spawn musuh tambahan.
##
## Angka dibaca dari `data/balance.json` §`hallucination` (lewat `GameState`,
## D-011). D-017: dialog aktif membekukan pemeriksaan spawn.

const ENEMY_SCENE_PATH: String = "res://scenes/enemies/enemy_patrol.tscn"

## Scene musuh tambahan. Bila kosong, `ENEMY_SCENE_PATH` dimuat otomatis.
@export var enemy_scene: PackedScene
## Jarak spawn dari player (px) bila tidak ada musuh sebagai jangkar. 0 = pakai
## nilai `data/balance.json` §`hallucination.extra_spawn_distance`.
@export var min_distance_from_player: float = 0.0

var _scaled_enemy_scene: PackedScene = null
var _extras: Array[Node] = []
var _check_timer: float = 0.0
var _dialog_active: bool = false


func _ready() -> void:
	add_to_group(&"hallucination_director")
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))
	_check_timer = GameState.hallucination_spawn_check_interval
	print("[Hallucination] director aktif (ekstra maks %d, ambang intensitas %.2f)" % [
		GameState.hallucination_extra_enemies_max, GameState.hallucination_extra_spawn_intensity])


func _process(delta: float) -> void:
	if _dialog_active:
		return
	_check_timer -= delta
	if _check_timer > 0.0:
		return
	_check_timer = GameState.hallucination_spawn_check_interval
	_sync_extras()


## Menyamakan jumlah musuh ekstra dengan yang diizinkan intensitas saat ini.
func _sync_extras() -> void:
	var allowed: int = _allowed_extra()
	# Buang ekstra berlebih bila intensitas turun.
	while _extras.size() > allowed:
		var extra: Node = _extras.pop_back()
		if is_instance_valid(extra):
			extra.queue_free()
	if _extras.size() < allowed:
		_spawn_extra()


## Jumlah musuh ekstra yang boleh ada sekarang, dari intensitas halusinasi.
## 0 di bawah `extra_spawn_intensity`; naik bertahap sampai `extra_enemies_max`.
func _allowed_extra() -> int:
	var max_extra: int = GameState.hallucination_extra_enemies_max
	if max_extra <= 0:
		return 0
	var intensity: float = GameState.get_hallucination_intensity()
	var threshold: float = GameState.hallucination_extra_spawn_intensity
	if intensity < threshold:
		return 0
	var span: float = maxf(1.0 - threshold, 0.0001)
	var t: float = clampf((intensity - threshold) / span, 0.0, 1.0)
	return clampi(int(round(t * float(max_extra))), 0, max_extra)


## Memunculkan satu musuh patroli ekstra. Ditambahkan sebagai saudara di root
## level agar ikut Y-sort (pola `guardian_spawner`).
func _spawn_extra() -> void:
	var scene: PackedScene = _enemy_scene()
	if scene == null:
		push_warning("[Hallucination] scene musuh tidak tersedia; spawn ekstra dibatalkan")
		return
	var spawn_position: Vector2 = _pick_spawn_position()
	var enemy: Node = scene.instantiate()
	var host: Node = get_parent()
	if host == null:
		host = get_tree().current_scene
	if host == null:
		enemy.free()
		return
	host.add_child(enemy)
	if enemy is Node2D:
		(enemy as Node2D).global_position = spawn_position
	_extras.append(enemy)
	print("[Hallucination] spawn musuh ekstra #%d di %s (intensitas %.2f)" % [
		_extras.size(), spawn_position, GameState.get_hallucination_intensity()])


## Titik spawn: dekat salah satu musuh yang sudah ada (posisinya dianggap valid),
## jika tidak di sekitar player pada jarak `extra_spawn_distance`.
func _pick_spawn_position() -> Vector2:
	var anchors: Array[Node] = []
	anchors.append_array(get_tree().get_nodes_in_group("enemy_patrol"))
	anchors.append_array(get_tree().get_nodes_in_group("enemy_guardian"))
	if not anchors.is_empty():
		var anchor: Node2D = anchors[randi() % anchors.size()] as Node2D
		if anchor != null and is_instance_valid(anchor):
			return anchor.global_position + Vector2.from_angle(randf() * TAU) * randf_range(24.0, 72.0)
	var player: Node2D = _get_player()
	if player != null:
		var distance: float = min_distance_from_player if min_distance_from_player > 0.0 \
			else GameState.hallucination_extra_spawn_distance
		return player.global_position + Vector2.from_angle(randf() * TAU) * distance
	var host: Node = get_parent()
	if host is Node2D:
		return (host as Node2D).global_position
	return Vector2.ZERO


func _enemy_scene() -> PackedScene:
	if enemy_scene != null:
		return enemy_scene
	if _scaled_enemy_scene == null and ResourceLoader.exists(ENEMY_SCENE_PATH):
		_scaled_enemy_scene = load(ENEMY_SCENE_PATH) as PackedScene
	return _scaled_enemy_scene


func _get_player() -> Node2D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("Player", true, false) as Node2D


## D-017: dialog aktif membekukan pemeriksaan spawn.
func _on_dialog_changed(active: bool) -> void:
	_dialog_active = active

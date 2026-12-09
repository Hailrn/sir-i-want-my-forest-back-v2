extends Node
## boss_encounter_director — Level 3: makelar baru muncul setelah semua objektif
## pendukung selesai, dan pintu ke epilog terbuka setelah makelar tumbang
## (permintaan user 2026-12-08).
##
## Alur:
##   1. Saat level dimuat, makelar dinonaktifkan (tidak terlihat, proses mati,
##      tabrakan dimatikan) dan pintu keluar dikunci.
##   2. `SignalBus.level_objectives_complete` -> makelar diaktifkan dan situs
##      sesajen di-arm.
##   3. `SignalBus.boss_defeated` -> pintu keluar dibuka.
##
## Node ini juga memulihkan alur saat memuat save: bila objektif sudah selesai,
## makelar langsung diaktifkan; bila makelar sudah tumbang, pintu langsung dibuka.
##
## Bila `deactivate_boss_on_start = false`, makelar **aktif sejak awal level**
## (tidak menunggu objektif) dan situs sesajen langsung di-arm
## (permintaan user 2026-12-09; Level 3 di setel demikian).

@export var boss_path: NodePath
@export var exit_door_path: NodePath
## Node `LevelObjectives` (dipakai memeriksa status saat memulihkan save).
@export var objectives_path: NodePath
## Node situs sesajen yang di-arm saat makelar muncul.
@export var ram_site_path: NodePath
## Bila true, makelar dinonaktifkan sampai objektif selesai. Bila false, makelar
## sudah aktif sejak awal level (situs sesajen ikut di-arm).
@export var deactivate_boss_on_start: bool = true
## Bila true, makelar muncul di dekat pemain (offset `boss_spawn_offset`) saat
## objektif selesai; bila false, memakai `boss_start_position`.
@export var spawn_near_player: bool = true
@export var boss_spawn_offset: Vector2 = Vector2(340, -260)
## Posisi awal makelar saat muncul (dipakai bila `spawn_near_player` false).
@export var boss_start_position: Vector2 = Vector2.ZERO
@export var use_boss_start_position: bool = false
## Pesan toast saat makelar muncul (placeholder; isi final oleh Game Research).
@export var announcement_text: String = "[PLACEHOLDER — Game Research] Makelar keluar dari persembunyian!"

var _boss: Node = null
var _door: Interactable = null
var _objectives: Node = null
var _ram_site: Node = null
var _activated: bool = false
var _boss_layer: int = 1
var _boss_mask: int = 1


func _ready() -> void:
	_boss = get_node_or_null(boss_path)
	_door = get_node_or_null(exit_door_path) as Interactable
	_objectives = get_node_or_null(objectives_path)
	_ram_site = get_node_or_null(ram_site_path)
	if _door != null:
		_door.set("enabled", false)
	if _boss is CollisionObject2D:
		_boss_layer = int((_boss as CollisionObject2D).collision_layer)
		_boss_mask = int((_boss as CollisionObject2D).collision_mask)
	SignalBus.level_objectives_complete.connect(_on_objectives_complete)
	SignalBus.boss_defeated.connect(_on_boss_defeated)
	if _boss_is_defeated():
		# Memuat save setelah makelar tumbang: pintu sudah terbuka.
		if _door != null:
			_door.set("enabled", true)
		return
	if deactivate_boss_on_start:
		_set_boss_active(false)
		if _objectives_complete():
			_activate_boss()
	else:
		# Makelar tampil sejak awal level (permintaan user 2026-12-09): tandai
		# sudah aktif agar tidak dipindah ulang saat objektif selesai, dan arm
		# situs sesajen supaya ritual bisa dilakukan kapan saja.
		_activated = true
		if _ram_site != null:
			_ram_site.set("armed", true)
		_set_boss_active(true)
		print("[BossEncounter] makelar aktif sejak awal level")


## True bila makelar sudah tumbang (save/load).
func _boss_is_defeated() -> bool:
	return _boss != null and _boss.has_method("is_defeated") and bool(_boss.call("is_defeated"))


## True bila seluruh objektif sudah mencapai target (memulihkan alur save/load).
func _objectives_complete() -> bool:
	if _objectives == null or not _objectives.has_method("get_objectives_state"):
		return false
	var state: Array = _objectives.call("get_objectives_state")
	if state.is_empty():
		return false
	for entry: Variant in state:
		if not (entry is Dictionary):
			return false
		if int((entry as Dictionary).get("count", 0)) < int((entry as Dictionary).get("required", 1)):
			return false
	return true


func _on_objectives_complete() -> void:
	# `level_objectives` membuka pintu saat selesai; kunci lagi sampai makelar tumbang.
	if _door != null:
		_door.set("enabled", false)
	_activate_boss()


func _activate_boss() -> void:
	if _boss == null or _activated:
		return
	_activated = true
	if _boss is Node2D:
		var boss_2d: Node2D = _boss as Node2D
		var player: Node2D = _find_player()
		if spawn_near_player and player != null:
			boss_2d.global_position = player.global_position + boss_spawn_offset
		elif use_boss_start_position:
			boss_2d.global_position = boss_start_position
	_set_boss_active(true)
	if _ram_site != null:
		_ram_site.set("armed", true)
	if announcement_text != "":
		SignalBus.item_feedback.emit(announcement_text)
	print("[BossEncounter] makelar muncul; pintu terbuka setelah makelar tumbang")


func _on_boss_defeated() -> void:
	if _door != null:
		_door.set("enabled", true)
	print("[BossEncounter] makelar tumbang -> pintu keluar terbuka")


func _find_player() -> Node2D:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	return scene.find_child("Player", true, false) as Node2D


func _set_boss_active(active: bool) -> void:
	if _boss == null:
		return
	if _boss is Node2D:
		(_boss as Node2D).visible = active
	var bar: Node = _boss.get_node_or_null("BossBar")
	if bar is CanvasLayer:
		(bar as CanvasLayer).visible = active
	_boss.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED
	if _boss is CollisionObject2D:
		(_boss as CollisionObject2D).set_deferred("collision_layer", _boss_layer if active else 0)
		(_boss as CollisionObject2D).set_deferred("collision_mask", _boss_mask if active else 0)

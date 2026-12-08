extends Node2D
## guardian_spawner — memunculkan satu penjaga hutan sesuai data (Prompt 11).
##
## Varian dipilih lewat `variant_id` (data-driven, D-014) dari
## `data/guardians.json`; skrip `enemy_guardian.gd` dipakai untuk semua varian.
## `guardian_attack_enabled` adalah flag per level: Level 1 = false (hanya fase
## tanda), Level 2+ = true (bisa menyerang). Node ini tidak punya visual.

const GUARDIANS_PATH: String = "res://data/guardians.json"
const GUARDIAN_SCENE_PATH: String = "res://scenes/enemies/enemy_guardian.tscn"

## Scene guardian. Bila kosong, `GUARDIAN_SCENE_PATH` dimuat otomatis.
@export var guardian_scene: PackedScene
## Id varian di `data/guardians.json` (kuntilanak/genderuwo/pocong/boss_placeholder).
@export var variant_id: String = "kuntilanak"
## Flag per level: aktifkan fase serang (Level 2+). Level 1 dibiarkan false.
@export var guardian_attack_enabled: bool = false
## Mode berkeliaran (Level 1): hantu tampil terus dan berjalan mengelilingi
## pemain tanpa menyerang (permintaan user 2026-12-08).
@export var roam_enabled: bool = false

var _variant_data: Dictionary = {}
var _guardian: Node = null


func _ready() -> void:
	_variant_data = _load_variant(variant_id)
	if _variant_data.is_empty():
		push_warning("[GuardianSpawner] varian '%s' tidak tersedia; spawn dibatalkan" % variant_id)
		return
	# Ditunda: `_ready` masih dalam proses setup anak scene, jadi `add_child`
	# sinkron ke parent akan gagal ("Parent node is busy setting up children").
	_spawn.call_deferred()


## Membaca satu varian dari `data/guardians.json`. Bila id tidak ditemukan,
## memakai varian pertama yang valid agar level tetap berjalan.
func _load_variant(id: String) -> Dictionary:
	if not FileAccess.file_exists(GUARDIANS_PATH):
		push_warning("[GuardianSpawner] %s tidak ditemukan" % GUARDIANS_PATH)
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(GUARDIANS_PATH))
	if not (parsed is Dictionary):
		push_warning("[GuardianSpawner] gagal mengurai %s" % GUARDIANS_PATH)
		return {}
	var data: Dictionary = parsed
	if data.has(id) and data[id] is Dictionary:
		return data[id]
	push_warning("[GuardianSpawner] varian '%s' tidak ada; memakai varian pertama" % id)
	for key: String in data.keys():
		if data[key] is Dictionary:
			variant_id = key
			return data[key]
	return {}


func _spawn() -> void:
	var scene: PackedScene = guardian_scene
	if scene == null and ResourceLoader.exists(GUARDIAN_SCENE_PATH):
		scene = load(GUARDIAN_SCENE_PATH) as PackedScene
	if scene == null:
		push_error("[GuardianSpawner] scene guardian tidak ditemukan: %s" % GUARDIAN_SCENE_PATH)
		return
	var guardian: Node = scene.instantiate()
	if guardian == null:
		push_error("[GuardianSpawner] gagal instansiasi scene guardian")
		return
	if guardian.has_method("configure"):
		guardian.configure(variant_id, _variant_data, guardian_attack_enabled, roam_enabled)
	# Ditempatkan sebagai saudara (bukan anak spawner) agar Y-sort mengikuti
	# posisi guardian yang bergerak, bukan posisi spawner.
	get_parent().add_child(guardian)
	if guardian is Node2D:
		(guardian as Node2D).global_position = global_position
	_guardian = guardian
	print("[GuardianSpawner] spawn '%s' (attack_enabled=%s, roam=%s) di %s" % [
		variant_id, guardian_attack_enabled, roam_enabled, global_position
	])
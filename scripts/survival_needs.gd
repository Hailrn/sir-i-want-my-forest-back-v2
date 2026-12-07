extends Node
## survival_needs — mekanik kelaparan & stamina di level hutan (lvl_1/2/3).
##
## Dipasang sebagai node anak di tiap level hutan. Tanggung jawab:
##   - mengaktifkan mekanik (`GameState.survival_enabled = true`),
##   - mereset nilai saat masuk level baru (kecuali sedang memuat save),
##   - menaikkan kelaparan tiap detik, menguras/mengisi stamina, dan
##     menerapkan efek kelaparan ke pemain (HP turun perlahan + gerak lambat),
##   - membekukan semuanya saat dialog aktif (D-017).
##
## Angka dibaca dari `data/balance.json` §`survival` lewat `GameState` (D-011).
## Node ini hanya ada di level hutan, jadi desa & scene uji tidak terpengaruh.
##
## Keaktifan mekanik berbasis grup `survival_needs` (bukan langsung mematikan
## saat `_exit_tree`): saat berpindah antar-level, level baru bisa saja sudah
## `_ready` lebih dulu dari `_exit_tree` level lama, sehingga urutannya tidak
## boleh diandalkan. `GameState.refresh_survival_active()` dijadwalkan deferred
## agar selalu mencerminkan scene yang benar-benar aktif.

const SURVIVAL_GROUP: StringName = &"survival_needs"

## Path pemain (default: sibling `Player` di root level hutan).
@export var player_path: NodePath = ^"../Player"

var _player: CharacterBody2D = null
var _dialog_active: bool = false


func _ready() -> void:
	if not GameState.loading_save:
		GameState.reset_survival()
	add_to_group(SURVIVAL_GROUP)
	GameState.survival_enabled = true
	_player = get_node_or_null(player_path) as CharacterBody2D
	if _player == null:
		var scene: Node = get_tree().current_scene
		if scene != null:
			_player = scene.find_child("Player", true, false) as CharacterBody2D
	SignalBus.dialog_started.connect(_on_dialog_changed.bind(true))
	SignalBus.dialog_ended.connect(_on_dialog_changed.bind(false))
	print("[SurvivalNeeds] aktif (kelaparan maks %.0f, stamina maks %.0f)" % [
		GameState.hunger_max, GameState.stamina_max
	])


func _exit_tree() -> void:
	# Jangan langsung mematikan mekanik (lihat catatan berkas): segarkan
	# berbasis grup secara deferred agar transisi antar-level tetap benar.
	GameState.call_deferred("refresh_survival_active")
	_apply_player_speed(1.0)


func _process(delta: float) -> void:
	if _dialog_active or not GameState.survival_enabled:
		return
	var sprinting: bool = (
		_player != null and is_instance_valid(_player)
		and bool(_player.get("is_sprinting"))
	)
	GameState.tick_survival(delta, sprinting)
	_apply_player_speed(GameState.hunger_speed_multiplier if GameState.is_starving() else 1.0)


## Mengatur pengali kecepatan pemain (1.0 = normal; < 1.0 saat kelaparan).
func _apply_player_speed(multiplier: float) -> void:
	if _player != null and is_instance_valid(_player):
		_player.set("speed_multiplier", multiplier)


## D-017: dialog aktif membekukan kelaparan/stamina & efeknya.
func _on_dialog_changed(active: bool) -> void:
	_dialog_active = active

extends Node2D
## pre_level1_forest — koridor hutan sekali jalan menuju Level 1.
##
## Scene `scenes/levels/lvl_pre_l1.tscn`. Dimasuki dari gerbang Level 1 di
## desa Prolog 2 (`lvl_prolog2.tscn`); **tidak** ada jalan kembali ke desa.
##
## Alur:
##   1. Pemain menemukan satu tunas sawit (`env_palm_oil`, tekstur
##      `assets/Plants/Tunas Sawit.png`) dan mencabutnya.
##   2. Setelah sawit tercabut, Rasman (`npc_shop`) muncul dan berjalan masuk,
##      lalu bisa diajak bicara: ia memperkenalkan diri, memperingatkan bahaya
##      hutan, menawarkan perlengkapan di kedainya, dan memberi senter
##      (ditangani `npc_shop.gd` lewat `rasman_first.dialogue`).
##   3. Gerbang ke Level 1 (`GateExit`) baru terbuka setelah sawit tercabut
##      **dan** Rasman sudah ditemui (meta `rasman_flashlight_given`).
##
## Meta `pre_l1_ready` di-set oleh skrip ini (dibersihkan `reset_new_game`).
## Skrip ini tidak mengubah sistem inti mana pun.

## Node sawit yang harus dicabut (env_palm_oil).
@export var palm_path: NodePath = ^"../TunasSawit"
## Node Rasman (npc_shop) yang muncul setelah sawit tercabut.
@export var rasman_path: NodePath = ^"../Rasman"
## Gerbang keluar ke Level 1 (env_level_gate) yang dikunci sampai siap.
@export var exit_gate_path: NodePath = ^"../GateExit"
## Posisi kemunculan Rasman (koordinat scene).
@export var rasman_start: Vector2 = Vector2(560, 40)
## Posisi Rasman berhenti setelah berjalan masuk.
@export var rasman_stop: Vector2 = Vector2(150, 40)
## Kecepatan jalan Rasman (px/detik).
@export var walk_speed: float = 130.0
## Meta yang menandai koridor siap (sawit tercabut + Rasman ditemui).
@export var ready_meta: StringName = &"pre_l1_ready"
## Meta pemberian senter oleh Rasman (diisi `npc_shop.gd`).
@export var flashlight_meta: StringName = &"rasman_flashlight_given"

var _palm: Node = null
var _rasman: Node2D = null
var _gate: Node = null
var _palm_cut: bool = false
var _arrived: bool = false


func _ready() -> void:
	_palm = get_node_or_null(palm_path)
	_rasman = get_node_or_null(rasman_path) as Node2D
	_gate = get_node_or_null(exit_gate_path)
	if _palm != null and _palm.has_signal("interacted"):
		_palm.interacted.connect(_on_palm_cut)
	if _rasman != null:
		_rasman.visible = false
		_rasman.set("enabled", false)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	# hitung ulang status gerbang saat scene dimuat (meta bisa tersisa dari run lama)
	_refresh_gate()


## Sawit tercabut -> Rasman muncul dan berjalan masuk.
func _on_palm_cut(_player: Node) -> void:
	if _arrived:
		return
	_arrived = true
	_palm_cut = true
	_reveal_rasman()


func _reveal_rasman() -> void:
	if _rasman == null or not is_instance_valid(_rasman):
		_refresh_gate()
		return
	_rasman.visible = true
	_rasman.global_position = rasman_start
	_set_rasman_anim(&"idle_left")
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var duration: float = maxf(_rasman.global_position.distance_to(rasman_stop) / maxf(walk_speed, 1.0), 0.2)
	tween.tween_property(_rasman, "global_position", rasman_stop, duration)
	await tween.finished
	if not is_instance_valid(_rasman):
		return
	_set_rasman_anim(&"idle_down")
	_rasman.set("enabled", true)


func _set_rasman_anim(anim: StringName) -> void:
	var sprite: AnimatedSprite2D = _rasman.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim):
		sprite.play(anim)


## Setelah dialog apa pun selesai, periksa apakah syarat gerbang sudah lengkap.
func _on_dialog_ended() -> void:
	_refresh_gate()


## Gerbang terbuka hanya bila sawit tercabut DAN Rasman sudah memberi senter.
func _refresh_gate() -> void:
	var met_rasman: bool = bool(GameState.get_meta(flashlight_meta, false))
	GameState.set_meta(ready_meta, _palm_cut and met_rasman)

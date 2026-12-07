extends Node2D
## pre_level1_forest — koridor hutan sekali jalan menuju Level 1.
##
## Scene `scenes/levels/lvl_pre_l1.tscn`. Dimasuki dari gerbang Level 1 di
## desa Prolog 2 (`lvl_prolog2.tscn`); **tidak** ada jalan kembali ke desa.
##
## Alur:
##   1. Saat masuk, Disa berjalan sendiri tak terlihat; setelah jeda singkat,
##      monolog pembuka diputar (`intro_dialogue`): kekesalannya melihat kebun
##      sawit + niatnya mencabutnya.
##   2. Pemain menemukan satu tunas sawit (`env_palm_oil`, tekstur
##      `assets/Plants/Tunas Sawit.png`) dan mencabutnya.
##   3. Begitu tercabut, dialog terkejut memanggil Disa langsung muncul
##      (`surprise_dialogue`), lalu Rasman (`npc_shop`) muncul dan berjalan masuk.
##   4. Setelah tiba, percakapan pertama Rasman berlanjut otomatis (perkenalan,
##      peringatan bahaya, tidak suka orang serakah, menawarkan barang kedai, dan
##      memberi senter — ditangani `npc_shop.gd` lewat `rasman_first.dialogue`).
##   5. Gerbang ke Level 1 (`GateExit`) baru terbuka setelah sawit tercabut
##      **dan** Rasman sudah memberi senter (meta `rasman_flashlight_given`).
##
## Meta `pre_l1_ready` di-set skrip ini (dibersihkan `reset_new_game`).
## Skrip ini tidak mengubah sistem inti mana pun.

## Node sawit yang harus dicabut (env_palm_oil).
@export var palm_path: NodePath = ^"../TunasSawit"
## Node Rasman (npc_shop) yang muncul setelah sawit tercabut.
@export var rasman_path: NodePath = ^"../Rasman"
## Gerbang keluar ke Level 1 (env_level_gate) yang dikunci sampai siap.
@export var exit_gate_path: NodePath = ^"../GateExit"
## Node pemain (dipakai untuk memicu percakapan Rasman otomatis).
@export var player_path: NodePath = ^"../Player"

@export_group("Dialogue")
## Monolog pembuka Disa (kekesalan + niat mencabut sawit).
@export var intro_dialogue: DialogueResource
## Dialog terkejut memanggil Disa tepat setelah sawit tercabut.
@export var surprise_dialogue: DialogueResource
## Scene balon dialog (scenes/ui/ui_dialogue_balloon.tscn).
@export var balloon_scene: PackedScene
## Jarak (px) pemain ke tunas sawit yang memicu monolog pembuka Disa — dipilih
## agar monolog muncul begitu sawit mulai terlihat di layar (kamera zoom 3×).
@export var intro_trigger_distance: float = 200.0

@export_group("Rasman")
## Posisi kemunculan Rasman (koordinat scene).
@export var rasman_start: Vector2 = Vector2(560, 40)
## Posisi Rasman berhenti setelah berjalan masuk.
@export var rasman_stop: Vector2 = Vector2(150, 40)
## Kecepatan jalan Rasman (px/detik).
@export var walk_speed: float = 130.0
## Bila true, percakapan pertama Rasman berlanjut otomatis setelah ia tiba.
@export var auto_first_meet: bool = true

@export_group("Progress")
## Meta yang menandai koridor siap (sawit tercabut + Rasman ditemui).
@export var ready_meta: StringName = &"pre_l1_ready"
## Meta pemberian senter oleh Rasman (diisi `npc_shop.gd`).
@export var flashlight_meta: StringName = &"rasman_flashlight_given"

var _palm: Node = null
var _rasman: Node2D = null
var _gate: Node = null
var _player: Node2D = null
var _palm_cut: bool = false
var _arrived: bool = false
var _intro_played: bool = false


func _ready() -> void:
	_palm = get_node_or_null(palm_path)
	_rasman = get_node_or_null(rasman_path) as Node2D
	_gate = get_node_or_null(exit_gate_path)
	_player = get_node_or_null(player_path) as Node2D
	if _palm != null and _palm.has_signal("interacted"):
		_palm.interacted.connect(_on_palm_cut)
	if _rasman != null:
		_rasman.visible = false
		_rasman.set("enabled", false)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	# hitung ulang status gerbang saat scene dimuat (meta bisa tersisa dari run lama)
	_refresh_gate()


func _process(_delta: float) -> void:
	_maybe_play_intro()


## Monolog pembuka dipicu saat pemain cukup dekat dengan tunas sawit (sawit
## mulai terlihat di layar), sekali saja.
func _maybe_play_intro() -> void:
	if _intro_played or _arrived or _palm_cut:
		return
	if GameState.get_meta(ready_meta, false):
		_intro_played = true
		return
	if _player == null or _palm == null or not is_instance_valid(_palm):
		return
	if _player.global_position.distance_to(_palm.global_position) <= intro_trigger_distance:
		_intro_played = true
		_play_intro()


## Monolog pembuka: Disa mengungkapkan kekesalan & niat mencabut sawit.
func _play_intro() -> void:
	if intro_dialogue != null and balloon_scene != null:
		await _play_dialogue(intro_dialogue)


## Sawit tercabut -> dialog terkejut -> Rasman muncul & berjalan -> percakapan.
func _on_palm_cut(_player_node: Node) -> void:
	if _arrived:
		return
	_arrived = true
	_palm_cut = true
	# 1. Dialog terkejut memanggil Disa (Rasman di luar layar).
	await _play_dialogue(surprise_dialogue)
	# 2. Rasman muncul & berjalan masuk, lalu percakapan pertama berlanjut.
	await _reveal_rasman()
	if auto_first_meet:
		_start_first_meet()


## Menampilkan dialog dan menunggu sampai resource itu selesai.
func _play_dialogue(resource: DialogueResource) -> void:
	if resource == null or balloon_scene == null:
		return
	DialogueManager.show_dialogue_balloon_scene(balloon_scene, resource, "start")
	while is_inside_tree():
		var ended: DialogueResource = await DialogueManager.dialogue_ended
		if ended == resource:
			return


## Memicu percakapan pertama Rasman tanpa perlu menekan tombol interaksi.
func _start_first_meet() -> void:
	if _rasman == null or not is_instance_valid(_rasman):
		return
	if _rasman.has_method("interact"):
		_rasman.call("interact", _player)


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

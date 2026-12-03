extends Node2D
## ui_prolog — cutscene pembuka saat Disa pulang dan berbicara dengan Ibu.
##
## Menggantikan layar ilustrasi statis (Prompt 14) dengan **scene sungguhan**:
## Disa berjalan masuk dari tepi hutan, Ibu menunggu di depan rumah, lalu
## `prolog.dialogue` diputar lewat balon dialog yang sama dengan NPC. Selama
## cutscene input pemain dibekukan (fisika player dimatikan & interaksi Ibu
## dinonaktifkan). Setelah dialog selesai, pindah ke desa (`lvl_village`).
##
## Visual masih placeholder (AGENTS.md §2, D-008).

const PROLOG_DIALOGUE_PATH: String = "res://data/dialog/prolog.dialogue"
const BALLOON_SCENE_PATH: String = "res://scenes/ui/ui_dialogue_balloon.tscn"
const VILLAGE_PATH: String = "res://scenes/levels/lvl_village.tscn"
## Jumlah frame tunggu agar SceneManager selesai menempatkan Player + fade masuk.
const SETTLE_FRAMES: int = 3

## Node pemain (Disa) dan Ibu di scene ini.
@export var player_path: NodePath = ^"Player"
@export var ibu_path: NodePath = ^"Ibu"
## Posisi berhenti Disa relatif terhadap Ibu (di sisi kiri Ibu).
@export var stand_offset: Vector2 = Vector2(-60, 0)
## Lama animasi berjalan masuk (detik).
@export var walk_duration: float = 1.8

## True setelah berpindah scene agar tidak memicu transisi dua kali.
var _finished: bool = false
var _player: Node2D = null
var _ibu: Node2D = null


func _ready() -> void:
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_player = get_node_or_null(player_path) as Node2D
	_ibu = get_node_or_null(ibu_path) as Node2D
	_prepare_cutscene()
	_begin.call_deferred()


## Membekukan input pemain, menonaktifkan interaksi Ibu, dan mengarahkan Ibu
## menghadap Disa selama cutscene.
func _prepare_cutscene() -> void:
	if _player != null:
		_player.set_physics_process(false)
		_player.set("velocity", Vector2.ZERO)
		var interaction: Node = _player.get_node_or_null("InteractionArea")
		if interaction != null:
			interaction.set_process(false)
	if _ibu is Interactable:
		(_ibu as Interactable).enabled = false
	if _ibu != null:
		var sprite: AnimatedSprite2D = _ibu.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation("idle_left"):
			sprite.play(&"idle_left")


func _begin() -> void:
	# Beri SceneManager waktu menempatkan Player di spawn point & menyelesaikan
	# fade masuk sebelum animasi berjalan dimulai.
	for i: int in SETTLE_FRAMES:
		await get_tree().process_frame
	_reset_camera()
	if _player != null and _ibu != null:
		await _walk_in()
	_start_prolog()


## Animasi Disa berjalan masuk lalu berhenti di samping Ibu.
func _walk_in() -> void:
	var start: Vector2 = _player.global_position
	var end: Vector2 = _ibu.global_position + stand_offset
	_player.set("_is_moving", true)
	_player.set("facing", &"right" if end.x >= start.x else &"left")
	_player.call("_update_animation")
	var tween: Tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_player, "global_position", end, maxf(walk_duration, 0.05))
	await tween.finished
	_player.set("_is_moving", false)
	_player.set("facing", &"right")
	_player.call("_update_animation")


## Kamera mengikuti Player; reset smoothing setelah penempatan spawn agar tidak
## ada pan awal dari titik (0,0).
func _reset_camera() -> void:
	if _player == null:
		return
	var cam: Camera2D = _player.get_node_or_null("Camera2D") as Camera2D
	if cam != null:
		cam.reset_smoothing()


func _start_prolog() -> void:
	var resource: DialogueResource = load(PROLOG_DIALOGUE_PATH) as DialogueResource
	if resource == null:
		push_warning("[Prolog] dialogue tidak ditemukan: %s" % PROLOG_DIALOGUE_PATH)
		_go_village()
		return
	var balloon: PackedScene = load(BALLOON_SCENE_PATH) as PackedScene
	print("[Prolog] memutar prolog.dialogue (cutscene)")
	DialogueManager.show_dialogue_balloon_scene(balloon, resource, "start")


func _on_dialogue_ended(resource: DialogueResource) -> void:
	if _finished:
		return
	if resource == null or resource.resource_path != PROLOG_DIALOGUE_PATH:
		return
	_go_village()


func _go_village() -> void:
	if _finished:
		return
	_finished = true
	print("[Prolog] selesai -> desa")
	SceneManager.change_scene(VILLAGE_PATH)
extends Area2D
## occluder_fade — memudarkan objek tinggi yang menghalangi Disa (Prompt 19).
##
## Dipasang sebagai anak objek tinggi (pohon, sawit, pilar) dan memakai urutan
## Y-sort: bila Y objek induk **lebih besar** dari Y pemain (objek digambar di
## depan pemain), objek memudar ke `fade_alpha` sehingga Disa tetap terlihat.
## Kembali normal saat pemain keluar area atau berpindah ke depan objek.
##
## Pemindaian hanya aktif selama pemain berada di dalam Area2D (sinyal
## `body_entered`/`body_exited`), bukan polling seluruh scene.

const BALANCE_PATH: String = "res://data/balance.json"
const DEFAULT_FADE_ALPHA: float = 0.45
const DEFAULT_FADE_SPEED: float = 6.0

## Alpha target saat pemain berada di belakang objek (0..1).
@export_range(0.0, 1.0, 0.05) var fade_alpha: float = DEFAULT_FADE_ALPHA
## Kecepatan transisi alpha per detik.
@export var fade_speed: float = DEFAULT_FADE_SPEED

var _visual: CanvasItem = null
var _player: Node2D = null
var _player_inside: bool = false


func _ready() -> void:
	_load_balance()
	_visual = get_parent() as CanvasItem
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if _visual == null or not _player_inside or not is_instance_valid(_player):
		return
	var target_alpha: float = fade_alpha if _player_is_behind() else 1.0
	_visual.modulate.a = move_toward(_visual.modulate.a, target_alpha, fade_speed * delta)


## True bila objek induk digambar di depan pemain menurut urutan Y-sort
## (Y objek lebih besar = digambar lebih akhir/lebih dekat kamera).
func _player_is_behind() -> bool:
	var owner_node: Node2D = get_parent() as Node2D
	if owner_node == null:
		return false
	return owner_node.global_position.y > _player.global_position.y


func _on_body_entered(body: Node2D) -> void:
	if body.name != "Player":
		return
	_player = body
	_player_inside = true


func _on_body_exited(body: Node2D) -> void:
	if body != _player:
		return
	_player_inside = false
	_player = null
	if _visual != null:
		_visual.modulate.a = 1.0


func _load_balance() -> void:
	if not FileAccess.file_exists(BALANCE_PATH):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		return
	var feedback: Variant = parsed.get("feedback", {})
	if feedback is Dictionary:
		if feedback.has("occluder_fade_alpha"):
			fade_alpha = float(feedback["occluder_fade_alpha"])
		if feedback.has("occluder_fade_speed"):
			fade_speed = float(feedback["occluder_fade_speed"])
extends Area2D
## InteractionArea — child Player (Sprint 1, Prompt 02).
##
## Melacak `Interactable` terdekat di dalam area deteksi, memunculkan prompt
## "[E] <prompt_text>" lewat `ui_interact_prompt.tscn`, dan memicu interaksi
## saat aksi `interact` ditekan (atau ditahan untuk `hold_duration > 0`).
## Saat tahanan berdurasi berlangsung, meminta animasi "working" ke player.
## Tidak mengubah gerak player dan tidak menyimpan state permainan.

## Scene prompt UI (ui_interact_prompt.tscn), diisi lewat Inspector player.tscn.
@export var prompt_ui_scene: PackedScene

## `Interactable` yang sedang menjadi target (terdekat dan `enabled`).
var current_target: Interactable = null

var _player: Node = null
var _prompt_ui: CanvasLayer = null
var _prompt_label: Label = null
var _hold_time: float = 0.0
var _hold_completed: bool = false
var _interact_pressed: bool = false


func _ready() -> void:
	_player = get_parent()
	if prompt_ui_scene != null:
		_prompt_ui = prompt_ui_scene.instantiate() as CanvasLayer
		add_child(_prompt_ui)
		_prompt_label = _prompt_ui.get_node_or_null("PromptLabel") as Label
	_update_prompt()


func _process(delta: float) -> void:
	_refresh_target()

	# Deteksi tepi naik dari aksi `interact` (lebih tahan terhadap urutan frame
	# dibanding is_action_just_pressed): satu tekan = satu interaksi.
	var pressed: bool = Input.is_action_pressed("interact")
	var just_pressed: bool = pressed and not _interact_pressed

	if current_target == null:
		_hold_time = 0.0
		_hold_completed = false
	elif current_target.hold_duration <= 0.0:
		# Interaksi sekali tekan.
		if just_pressed:
			current_target.interact(_player)
	else:
		# Interaksi berdurasi: hitung tahanan, reset saat tombol dilepas.
		if not pressed:
			_hold_time = 0.0
			_hold_completed = false
		elif not _hold_completed:
			_hold_time += delta
			if _hold_time >= current_target.hold_duration:
				_hold_time = current_target.hold_duration
				_hold_completed = true
				current_target.interact(_player)

	# Animasi "working" selama interaksi berdurasi (progress bar) ditahan.
	var working: bool = current_target != null and current_target.hold_duration > 0.0 and pressed
	if _player != null and _player.has_method("set_working"):
		_player.set_working(working)

	# Bekukan gerak selama interaksi: selama pemain menahan aksi `interact` di
	# depan target, Disa diam di tempat (permintaan user 2026-12-07).
	var interacting: bool = current_target != null and pressed
	if _player != null and _player.has_method("set_interacting"):
		_player.set_interacting(interacting)

	_interact_pressed = pressed
	_update_prompt()


## Menetapkan target = Interactable terdekat yang aktif.
func _refresh_target() -> void:
	var nearest: Interactable = null
	var nearest_distance: float = INF
	for area: Area2D in get_overlapping_areas():
		var candidate: Interactable = area as Interactable
		if candidate == null or not candidate.enabled:
			continue
		var distance: float = global_position.distance_squared_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = candidate
	if nearest != current_target:
		current_target = nearest
		_hold_time = 0.0
		_hold_completed = false


func _update_prompt() -> void:
	if _prompt_label == null:
		return
	if _prompt_ui != null:
		_prompt_ui.visible = current_target != null
	if current_target != null:
		_prompt_label.text = "[E] %s" % current_target.prompt_text

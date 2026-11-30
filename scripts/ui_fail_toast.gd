extends CanvasLayer
## ui_fail_toast — toast singkat setelah pemain gagal (Sprint 2, Prompt 16c).
##
## Di-instansiasi sementara oleh `fail_handler` di desa, diputar ~3 detik
## (fade in 0.3s, tahan 2.4s, fade out 0.3s), lalu memancarkan `finished` agar
## dialog Ibu dapat dipicu otomatis. Bukan autoload (D-010); `queue_free()`
## setelah selesai. Teks final ditulis tim Game Research (placeholder).

## Dipancarkan setelah animasi toast selesai.
signal finished

## Teks bawaan bila `play()` dipanggil tanpa pesan.
@export var default_message: String = "[PLACEHOLDER — Game Research] Kamu pingsan di hutan... Ibu menemukanmu."

@onready var panel: Panel = $Panel
@onready var label: Label = $Panel/Label
@onready var animation: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	visible = false
	if label.text.is_empty():
		label.text = default_message
	animation.animation_finished.connect(_on_animation_finished)


## Mulai animasi toast. `message` opsional untuk mengganti teks (mis. gating).
func play(message: String = "") -> void:
	if not message.is_empty():
		label.text = message
	panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	visible = true
	animation.play("toast")


func _on_animation_finished(_anim_name: StringName) -> void:
	visible = false
	finished.emit()
	queue_free()
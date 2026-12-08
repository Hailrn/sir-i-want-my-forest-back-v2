extends CanvasLayer
## ui_fact_card — satu kartu fakta karhutla (Sprint 3, Prompt 14 bag. B; GDD §12).
##
## Menampilkan judul, isi, dan sumber satu kartu fakta. Tombol "Lanjut"
## memancarkan sinyal `advanced`, yang dipakai `ui_epilog` untuk berpindah ke
## kartu berikutnya. Isi kartu dibaca dari `data/facts/karhutla.json` (masih
## teks sementara; agent tidak menulis data karhutla, AGENTS.md §4.7).
##
## Placeholder tampilan (AGENTS.md §2, D-008): Panel/Label/Button bawaan.

## Dipancarkan saat pemain menekan "Lanjut".
signal advanced

@onready var title_label: Label = $Center/Panel/VBox/Title
@onready var body_label: Label = $Center/Panel/VBox/Body
@onready var source_label: Label = $Center/Panel/VBox/Source
@onready var next_button: Button = $Center/Panel/VBox/NextButton


func _ready() -> void:
	next_button.pressed.connect(_on_next_pressed)
	next_button.grab_focus()


## Mengisi kartu dengan satu entri dari `data/facts/karhutla.json`.
## `next_text` opsional untuk mengganti label tombol (mis. "Tutup" saat kartu
## dipicu oleh pengambilan bukti; permintaan user 2026-12-08).
func show_fact(fact: Dictionary, next_text: String = "") -> void:
	title_label.text = String(fact.get("title", "Kartu fakta karhutla"))
	body_label.text = String(fact.get("body", ""))
	source_label.text = String(fact.get("source", ""))
	if not next_text.is_empty():
		next_button.text = next_text


## Esc/Pause menutup kartu (memancarkan `advanced` yang sama).
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_next_pressed()


func _on_next_pressed() -> void:
	advanced.emit()

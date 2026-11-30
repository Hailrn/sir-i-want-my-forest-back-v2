extends CanvasLayer
## ui_fact_card — satu kartu fakta karhutla (Sprint 3, Prompt 14 bag. B; GDD §12).
##
## Menampilkan judul, isi, dan sumber satu kartu fakta. Tombol "Lanjut"
## memancarkan sinyal `advanced`, yang dipakai `ui_epilog` untuk berpindah ke
## kartu berikutnya. Isi kartu dibaca dari `data/facts/karhutla.json` — masih
## placeholder `[PLACEHOLDER — Game Research, wajib verifikasi sumber KLHK/BNPB]`;
## agent tidak menulis data karhutla (AGENTS.md §4.7).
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
func show_fact(fact: Dictionary) -> void:
	title_label.text = String(fact.get("title", "[PLACEHOLDER — Game Research] Kartu fakta karhutla"))
	body_label.text = String(fact.get("body", "[PLACEHOLDER — Game Research, wajib verifikasi sumber KLHK/BNPB]"))
	source_label.text = String(fact.get("source", "[PLACEHOLDER — Game Research, wajib verifikasi sumber KLHK/BNPB]"))


func _on_next_pressed() -> void:
	advanced.emit()

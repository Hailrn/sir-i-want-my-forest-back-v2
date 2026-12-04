extends Control
## ui_end_summary — ringkasan run sebelum layar TAMAT (Prompt 21 bagian C).
##
## Menampilkan `GameState.run_stats` (sawit dicabut, bibit ditanam, berapa kali
## terlihat, gagal, bukti ditemukan, kamera, waktu bermain) + label peringkat
## placeholder. Tombol "Lanjut" menuju `ui_end_screen`.
##
## Semua teks/format masih placeholder (AGENTS.md §4.7); Game Research menulis
## label peringkat final.

const END_SCREEN_PATH: String = "res://scenes/ui/ui_end_screen.tscn"
const BALANCE_PATH: String = "res://data/balance.json"
const DEFAULT_RANK_B_THRESHOLD: int = 6
const DEFAULT_RANK_C_THRESHOLD: int = 10

@onready var stats_box: VBoxContainer = $Center/VBox/Stats
@onready var rank_label: Label = $Center/VBox/RankLabel
@onready var next_button: Button = $Center/VBox/NextButton


func _ready() -> void:
	get_tree().paused = false
	_populate()
	next_button.pressed.connect(_on_next_pressed)
	next_button.grab_focus()


func _populate() -> void:
	for child: Node in stats_box.get_children():
		child.queue_free()
	var stats: Dictionary = GameState.run_stats
	_add_row("Sawit dicabut: %d" % int(stats.get("palms_removed", 0)))
	_add_row("Bibit ditanam: %d" % int(stats.get("saplings_planted", 0)))
	_add_row("Kamera dipasang: %d" % int(stats.get("cameras_placed", 0)))
	_add_row("Bukti ditemukan: %d" % int(stats.get("evidence_found", 0)))
	_add_row("Terlihat patroli: %d kali" % int(stats.get("times_spotted", 0)))
	_add_row("Gagal: %d kali" % int(stats.get("fails", 0)))
	_add_row("Waktu bermain: %s" % _format_time(float(stats.get("play_seconds", 0.0))))
	rank_label.text = "[PLACEHOLDER — Game Research] Peringkat: %s" % _rank_letter(int(stats.get("saplings_planted", 0)))


func _add_row(text: String) -> void:
	var label: Label = Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	stats_box.add_child(label)


func _format_time(total_seconds: float) -> String:
	var whole: int = int(maxf(total_seconds, 0.0))
	return "%02d:%02d" % [whole / 60, whole % 60]


func _rank_letter(planted: int) -> String:
	var b_threshold: int = DEFAULT_RANK_B_THRESHOLD
	var c_threshold: int = DEFAULT_RANK_C_THRESHOLD
	if FileAccess.file_exists(BALANCE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
		if parsed is Dictionary and parsed.get("ending") is Dictionary:
			var ending: Dictionary = parsed["ending"]
			b_threshold = int(ending.get("epilog_b_threshold", b_threshold))
			c_threshold = int(ending.get("epilog_c_threshold", c_threshold))
	if planted >= c_threshold:
		return "C"
	if planted >= b_threshold:
		return "B"
	return "A"


func _on_next_pressed() -> void:
	print("[EndSummary] lanjut ke layar TAMAT")
	SceneManager.change_scene(END_SCREEN_PATH)
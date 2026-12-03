extends Control
## ui_boss_defeat — scene kalah boss "oknum menang" (Sprint 3, Prompt 14 bag. B;
## GDD §2.5, §3 poin 5).
##
## Ditampilkan lewat `SignalBus.boss_player_defeated` (ditangani `fail_handler`).
## Setelah pemain menekan tombol, stage diulang memakai **alur gagal Prompt 08**:
## meta `last_fail_pending` disetel lalu kembali ke desa, tempat `FailHandler`
## menampilkan toast + dialog Ibu lalu memuat ulang stage yang gagal
## (`GameState.retry_level_path` sudah diisi lvl_3 oleh fail_handler).
##
## Placeholder (AGENTS.md §2, D-008): kontrol bawaan + ColorRect; ilustrasi final
## menyusul di `assets/final/ui/`.

const VILLAGE_PATH: String = "res://scenes/levels/lvl_village.tscn"
## Meta yang dibaca `FailHandler` di desa (sama dengan LAST_FAIL_META-nya).
const LAST_FAIL_META: StringName = &"last_fail_pending"

@onready var title_label: Label = $Center/VBox/Title
@onready var body_label: Label = $Center/VBox/Body
@onready var retry_button: Button = $Center/VBox/RetryButton


func _ready() -> void:
	title_label.text = "[PLACEHOLDER — Game Research] Oknum menang"
	body_label.text = "[PLACEHOLDER — Game Research] Makelar lolos. Bukti hilang. Disa harus mencoba lagi."
	retry_button.pressed.connect(_on_retry_pressed)
	retry_button.grab_focus()
	# Scene kalah tidak pernah dalam keadaan pause.
	get_tree().paused = false


func _on_retry_pressed() -> void:
	# Teruskan ke alur gagal Prompt 08: desa menampilkan toast + dialog Ibu
	# lalu memuat ulang stage yang gagal (lvl_3).
	GameState.set_meta(LAST_FAIL_META, true)
	print("[BossDefeat] ulangi stage lewat alur gagal (desa)")
	SceneManager.change_scene(VILLAGE_PATH)
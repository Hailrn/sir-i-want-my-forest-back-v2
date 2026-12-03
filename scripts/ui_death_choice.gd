extends CanvasLayer
## ui_death_choice — pilihan saat Disa tumbang (penyesuaian pasca-handover).
##
## Di-instansiasi sementara oleh `fail_handler` di level saat sanity/HP habis.
## Menjeda game (`get_tree().paused = true`) dan menawarkan dua pilihan:
##   - "Ulangi sekarang"     -> langsung memuat ulang stage yang gagal,
##   - "Diam di desa dulu"   -> kembali ke desa (toast + dialog Ibu) seperti alur
##                              gagal lama.
## Memancarkan salah satu sinyal di bawah; `fail_handler` yang melanjutkan alur.
##
## Placeholder (AGENTS.md §2, D-008): Panel/Label/Button bawaan + ColorRect redup;
## judul bertanda `[PLACEHOLDER — Game Research]`.

## Dipancarkan saat pemain memilih mengulang stage sekarang.
signal retry_chosen
## Dipancarkan saat pemain memilih kembali ke desa dulu.
signal village_chosen

@onready var retry_button: Button = $Center/Panel/VBox/RetryButton
@onready var village_button: Button = $Center/Panel/VBox/VillageButton


func _ready() -> void:
	# Tetap memproses input saat tree di-pause (nilai juga ada di .tscn).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	retry_button.pressed.connect(_on_retry_pressed)
	village_button.pressed.connect(_on_village_pressed)


## Menampilkan pilihan dan memfokuskan tombol ulang.
func open() -> void:
	visible = true
	retry_button.grab_focus()


func _on_retry_pressed() -> void:
	_disable_buttons()
	retry_chosen.emit()


func _on_village_pressed() -> void:
	_disable_buttons()
	village_chosen.emit()


## Cegah pilihan ganda saat transisi berjalan.
func _disable_buttons() -> void:
	retry_button.disabled = true
	village_button.disabled = true

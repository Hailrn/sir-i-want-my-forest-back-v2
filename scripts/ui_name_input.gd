extends CanvasLayer
## ui_name_input — popup input nama pemain di awal prolog (Prompt 25).
##
## Muncul di tengah layar setelah Ibu mengucapkan "...". Pemain mengetik nama
## (prefill "Disa") lalu menekan "Lanjut". Nama dibersihkan lewat
## `GameState.sanitize_player_name()`; bila kosong / hanya simbol, pesan galat
## tampil dan popup tetap terbuka. Nama yang sah disimpan ke
## `GameState.player_name` lalu dipakai dialog lewat `{{GameState.player_name}}`.
##
## Modal: latar gelap menutup seluruh layar (`mouse_filter` STOP) sehingga klik
## tidak menembus ke balon dialog, dan ESC ditahan agar nama tidak bisa
## dilewati tanpa diisi.

## Dipancarkan setelah nama sah dipilih (sudah dibersihkan).
signal submitted(player_name: String)

@onready var name_edit: LineEdit = $Center/Panel/VBox/NameEdit
@onready var error_label: Label = $Center/Panel/VBox/Error
@onready var confirm_button: Button = $Center/Panel/VBox/Actions/ConfirmButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	error_label.text = ""
	name_edit.max_length = GameState.PLAYER_NAME_MAX_LENGTH
	name_edit.text = GameState.player_name
	name_edit.caret_column = name_edit.text.length()
	name_edit.grab_focus()
	confirm_button.pressed.connect(_on_confirm_pressed)
	name_edit.text_submitted.connect(_on_name_submitted)
	name_edit.text_changed.connect(_on_name_changed)
	print("[UINameInput] buka (prefill='%s')" % name_edit.text)


func _unhandled_input(event: InputEvent) -> void:
	# Tahan Escape agar popup tidak tertutup tanpa nama.
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()


func _on_name_changed(_text: String) -> void:
	error_label.text = ""


func _on_name_submitted(_text: String) -> void:
	_on_confirm_pressed()


func _on_confirm_pressed() -> void:
	var cleaned: String = GameState.sanitize_player_name(name_edit.text)
	if cleaned.is_empty():
		error_label.text = "Nama tidak valid. Gunakan huruf/angka, maks %d karakter." % GameState.PLAYER_NAME_MAX_LENGTH
		name_edit.grab_focus()
		return
	print("[UINameInput] nama diterima: '%s'" % cleaned)
	submitted.emit(cleaned)
	queue_free()
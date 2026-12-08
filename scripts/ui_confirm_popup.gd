extends Control
class_name UIConfirmPopup
## ui_confirm_popup — popup konfirmasi modal yang bisa dipakai ulang.
##
## Satu scene untuk semua konfirmasi bergaya "lanjutkan-popup"
## (`assets/HUD/lanjutkan-popup/`): menu utama ("Lanjutkan"), panel simpan/muat,
## dan pemanggil lain yang butuh konfirmasi Ya/Batal. Teks diisi oleh pemanggil
## lewat `open()` agar tidak ada teks game yang di-hardcode di skrip ini.
##
## Pemanggil menangani input ESC sendiri (lihat `ui_main_menu.gd` /
## `ui_save_menu.gd`) lalu memanggil `cancel()`, sehingga urutan penutupan popup
## vs panel induk tetap terkendali.
##
## Tombol konfirmasi memakai `TextureButton` dengan aspek asli aset
## (`stretch_mode = KEEP_ASPECT_CENTERED`); bila ruang kurang, aset diskalakan
## utuh, bukan ditarik melebar.

## Dipancarkan saat tombol konfirmasi ditekan (popup sudah tertutup).
signal confirmed
## Dipancarkan saat tombol batal / ESC menutup popup.
signal cancelled

@onready var title_label: Label = $Center/Frame/Content/Title
@onready var question_label: Label = $Center/Frame/Content/Question
@onready var confirm_button: TextureButton = $Center/Frame/Content/Buttons/ConfirmButton
@onready var confirm_label: Label = $Center/Frame/Content/Buttons/ConfirmButton/Label
@onready var cancel_button: Button = $Center/Frame/Content/Buttons/CancelButton


func _ready() -> void:
	visible = false
	confirm_button.pressed.connect(_on_confirm_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)


## Tampilkan popup dengan teks dari pemanggil.
func open(title_text: String, question_text: String,
		confirm_text: String = "Lanjut", cancel_text: String = "Batal") -> void:
	title_label.text = title_text
	question_label.text = question_text
	confirm_label.text = confirm_text
	cancel_button.text = cancel_text
	visible = true
	confirm_button.grab_focus()


## True bila popup sedang tampil.
func is_open() -> bool:
	return visible


## Sembunyikan popup tanpa memancarkan sinyal.
func close() -> void:
	visible = false


## Tutup popup seolah tombol batal ditekan (dipakai untuk ESC).
func cancel() -> void:
	if not visible:
		return
	close()
	cancelled.emit()


func _on_confirm_pressed() -> void:
	close()
	confirmed.emit()


func _on_cancel_pressed() -> void:
	cancel()
extends CanvasLayer
## ui_save_menu — panel simpan/muat berbasis daftar slot (Prompt 24).
##
## Satu panel dipakai untuk dua mode:
##   - **Simpan**: hanya slot manual (`slot1`..`slot3`); slot terisi dikonfirmasi
##     dulu sebelum ditimpa (folder `user://saves/`).
##   - **Muat**: semua slot (otomatis + manual); slot kosong tidak bisa dipilih.
##
## Panel ini **tidak** memanggil SaveManager sendiri untuk memuat — ia memancarkan
## `load_requested` agar menu pause/menu utama yang menutup dirinya dulu (melepas
## jeda) lalu memuat. Menyimpan dilakukan langsung di sini.
##
## Placeholder (AGENTS.md §2, D-008): Panel/Label/Button bawaan; teks bertanda
## `[PLACEHOLDER — Game Research]` bila berisi narasi. Teks UI fungsional
## (judul/status) berbahasa Indonesia.

## Mode panel.
enum Mode { SAVE, LOAD }

## Dipancarkan saat panel disembunyikan (kembali / setelah simpan).
signal closed
## Dipancarkan saat pemain memilih slot untuk dimuat. Pemilik panel harus
## menutup dirinya (agar jeda lepas) lalu memanggil `SaveManager.load_from_slot`.
signal load_requested(slot_id: String)

@onready var title_label: Label = $Center/Panel/VBox/Title
@onready var hint_label: Label = $Center/Panel/VBox/Hint
@onready var slots_box: VBoxContainer = $Center/Panel/VBox/Slots
@onready var status_label: Label = $Center/Panel/VBox/Status
@onready var back_button: Button = $Center/Panel/VBox/BackButton
@onready var overwrite_confirm: ConfirmationDialog = $OverwriteConfirm
## Popup konfirmasi muat kustom (latar `lanjutkan-popup-{outter,inner}-box.png`);
## mengikuti API ConfirmationDialog secara garis besar (`visible`), bukan subclass.
@onready var load_confirm: Control = $LoadConfirm
@onready var load_confirm_button: Button = $LoadConfirm/Center/Frame/Content/Buttons/ConfirmButton
@onready var load_confirm_cancel: Button = $LoadConfirm/Center/Frame/Content/Buttons/CancelButton

## Mode aktif saat panel terbuka.
var _mode: Mode = Mode.SAVE
## Slot yang menunggu konfirmasi timpa.
var _pending_slot: String = ""
## Slot yang menunggu konfirmasi muat.
var _pending_load_slot: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	back_button.pressed.connect(_on_back_pressed)
	overwrite_confirm.confirmed.connect(_on_overwrite_confirmed)
	load_confirm_button.pressed.connect(_on_load_confirmed)
	load_confirm_cancel.pressed.connect(_on_load_cancelled)
	SaveManager.slots_changed.connect(_on_slots_changed)


## True bila panel sedang tampil.
func is_open() -> bool:
	return visible


## Membuka panel dalam mode simpan (hanya slot manual).
func open_save() -> void:
	_mode = Mode.SAVE
	_open("Simpan Permainan", "[PLACEHOLDER — Game Research] Pilih slot untuk menyimpan kondisi sekarang.")


## Membuka panel dalam mode muat (otomatis + manual).
func open_load() -> void:
	_mode = Mode.LOAD
	_open("Muat Permainan", "[PLACEHOLDER — Game Research] Pilih simpanan yang ingin dimuat.")


## Menyembunyikan panel.
func close_menu() -> void:
	if not visible:
		return
	visible = false
	status_label.text = ""
	_pending_slot = ""
	_pending_load_slot = ""
	overwrite_confirm.hide()
	load_confirm.visible = false
	print("[UISaveMenu] tutup")
	closed.emit()


func _open(title: String, hint: String) -> void:
	title_label.text = title
	hint_label.text = hint
	status_label.text = ""
	load_confirm.visible = false
	_rebuild_slots()
	visible = true
	var first: Button = _first_focusable()
	if first != null:
		first.grab_focus()
	else:
		back_button.grab_focus()
	print("[UISaveMenu] buka mode=%s" % ("simpan" if _mode == Mode.SAVE else "muat"))


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if overwrite_confirm.visible:
		return
	# Popup konfirmasi muat terbuka: ESC membatalkannya, bukan menutup panel.
	if load_confirm.visible:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			_on_load_cancelled()
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close_menu()


func _on_back_pressed() -> void:
	close_menu()


# ---------------------------------------------------------------------------
# Daftar slot
# ---------------------------------------------------------------------------

func _rebuild_slots() -> void:
	for child: Node in slots_box.get_children():
		child.queue_free()
	var ids: Array[String] = SaveManager.MANUAL_SLOTS if _mode == Mode.SAVE else SaveManager.ALL_SLOTS
	for slot_id: String in ids:
		_add_slot_row(slot_id)


func _add_slot_row(slot_id: String) -> void:
	var info: Dictionary = SaveManager.get_slot_info(slot_id)
	var occupied: bool = not info.is_empty()
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	slots_box.add_child(row)

	var entry: Button = Button.new()
	entry.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entry.custom_minimum_size = Vector2(0, 44)
	entry.text = _slot_text(slot_id, info)
	entry.disabled = _mode == Mode.LOAD and not occupied
	if _mode == Mode.SAVE:
		entry.pressed.connect(_on_save_slot_pressed.bind(slot_id))
	else:
		entry.pressed.connect(_on_load_slot_pressed.bind(slot_id))
	row.add_child(entry)

	# Tombol hapus hanya untuk slot manual yang terisi (mode simpan).
	if _mode == Mode.SAVE and slot_id != SaveManager.AUTOSAVE_SLOT and occupied:
		var erase: Button = Button.new()
		erase.text = "Hapus"
		erase.custom_minimum_size = Vector2(90, 44)
		erase.pressed.connect(_on_delete_slot_pressed.bind(slot_id))
		row.add_child(erase)


func _slot_text(slot_id: String, info: Dictionary) -> String:
	var name: String = SaveManager.slot_display_name(slot_id)
	if info.is_empty():
		return "%s — Kosong" % name
	var label: String = String(info.get("scene_label", "?"))
	var stamp: String = String(info.get("datetime", ""))
	stamp = stamp.replace("T", " ")
	return "%s — %s — %s" % [name, label, stamp]


func _first_focusable() -> Button:
	for child: Node in slots_box.get_children():
		for sub: Node in child.get_children():
			if sub is Button and not (sub as Button).disabled:
				return sub as Button
	return null


# ---------------------------------------------------------------------------
# Aksi slot
# ---------------------------------------------------------------------------

func _on_save_slot_pressed(slot_id: String) -> void:
	if SaveManager.has_slot(slot_id):
		_pending_slot = slot_id
		overwrite_confirm.popup_centered()
		return
	_do_save(slot_id)


func _on_overwrite_confirmed() -> void:
	if _pending_slot == "":
		return
	var slot_id: String = _pending_slot
	_pending_slot = ""
	_do_save(slot_id)


func _do_save(slot_id: String) -> void:
	var ok: bool = SaveManager.save_to_slot(slot_id)
	status_label.text = "Tersimpan ke %s." % SaveManager.slot_display_name(slot_id) if ok else "Gagal menyimpan."


func _on_load_slot_pressed(slot_id: String) -> void:
	if not SaveManager.has_slot(slot_id):
		status_label.text = "%s kosong." % SaveManager.slot_display_name(slot_id)
		return
	# Konfirmasi dulu: memuat akan membuang progres run yang belum disimpan.
	_pending_load_slot = slot_id
	load_confirm.visible = true
	load_confirm_button.grab_focus()


func _on_load_confirmed() -> void:
	load_confirm.visible = false
	if _pending_load_slot == "":
		return
	var slot_id: String = _pending_load_slot
	_pending_load_slot = ""
	load_requested.emit(slot_id)
	close_menu()


## Membatalkan popup konfirmasi muat (tombol "Batal" / ESC).
func _on_load_cancelled() -> void:
	_pending_load_slot = ""
	load_confirm.visible = false


func _on_delete_slot_pressed(slot_id: String) -> void:
	SaveManager.delete_slot(slot_id)
	status_label.text = "%s dihapus." % SaveManager.slot_display_name(slot_id)


func _on_slots_changed() -> void:
	if visible:
		_rebuild_slots()

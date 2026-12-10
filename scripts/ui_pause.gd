extends CanvasLayer
## ui_pause — menu pause (Sprint 3, Prompt 14; GDD §6 Must; Prompt 20 Bagian B).
##
## Menjeda game (`get_tree().paused = true`) lewat aksi input `pause` (ESC).
## Root scene dan kontrol anak memakai `process_mode = ALWAYS` (dari .tscn) agar
## tetap menerima input saat tree di-pause. Tombol: "Lanjut", "Opsi", dan
## "Menu Utama" (meminta konfirmasi dulu karena progres run hilang).
##
## Aturan pause (ditetapkan Prompt 20, dicatat DECISIONS):
##   - dialog aktif (D-017)      -> pause diblokir,
##   - toko terbuka (`ShopUI`)   -> pause diblokir,
##   - fade/transisi SceneManager berjalan -> pause diblokir,
##   - menu opsi/konfirmasi terbuka -> ESC ditangani menu itu, bukan pause.
##
## Placeholder (AGENTS.md §2, D-008): Panel/Label/Button bawaan + ColorRect redup;
## teks konfirmasi masih teks sementara.

const MAIN_MENU_PATH: String = "res://scenes/ui/ui_main_menu.tscn"
const SHOP_NODE_NAME: String = "ShopUI"
const FADE_RECT_PATH: String = "SceneManagerFade/FadeRect"

@onready var resume_button: BaseButton = $Center/Panel/VBox/ResumeButton
@onready var options_button: BaseButton = $Center/Panel/VBox/OptionsButton
@onready var save_button: BaseButton = $Center/Panel/VBox/SaveButton
@onready var load_button: BaseButton = $Center/Panel/VBox/LoadButton
@onready var menu_button: TextureButton = $Center/Panel/VBox/MenuButton
@onready var options_menu: CanvasLayer = $UIOptions
@onready var save_menu: CanvasLayer = $SaveMenu
@onready var confirm_dialog: UIConfirmPopup = $MainMenuConfirm

## True selama dialog aktif; aksi `pause` diabaikan (D-017).
var _dialog_active: bool = false


func _ready() -> void:
	# Tetap memproses saat tree di-pause (defensif, selain nilai pada .tscn).
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(_on_resume_pressed)
	options_button.pressed.connect(_on_options_pressed)
	save_button.pressed.connect(_on_save_pressed)
	load_button.pressed.connect(_on_load_pressed)
	menu_button.pressed.connect(_on_menu_pressed)
	confirm_dialog.confirmed.connect(_on_menu_confirmed)
	confirm_dialog.cancelled.connect(_on_menu_cancelled)
	save_menu.closed.connect(_on_save_menu_closed)
	save_menu.load_requested.connect(_on_load_requested)
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)


func _unhandled_input(event: InputEvent) -> void:
	if _dialog_active:
		return
	# Popup konfirmasi "Kembali ke Menu Utama" terbuka: ESC membatalkannya.
	if confirm_dialog.is_open():
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause"):
			get_viewport().set_input_as_handled()
			confirm_dialog.cancel()
		return
	# Menu opsi / simpan-muat menangani ESC sendiri saat terbuka.
	if is_options_open() or is_save_menu_open():
		return
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		if is_open():
			close()
		elif can_pause():
			open()


## True bila menu pause sedang tampil (game terjeda).
func is_open() -> bool:
	return visible


## True bila menu opsi sedang terbuka.
func is_options_open() -> bool:
	return options_menu != null and options_menu.visible


## True bila panel simpan/muat sedang terbuka.
func is_save_menu_open() -> bool:
	return save_menu != null and save_menu.visible


## Pause diblokir selama dialog, toko terbuka, tablet kamera terbuka, atau fade
## berjalan.
func can_pause() -> bool:
	if _dialog_active:
		return false
	if is_shop_open():
		return false
	if get_tree().get_first_node_in_group(&"camera_monitor") != null:
		return false
	if is_fading():
		return false
	return true


## Toko (ui_shop) hadir sebagai `ShopUI` di scene aktif saat dibuka.
func is_shop_open() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	var shop: Node = scene.find_child(SHOP_NODE_NAME, true, false)
	if shop is CanvasLayer:
		return (shop as CanvasLayer).visible
	return false


## True selama overlay fade SceneManager belum transparan penuh.
func is_fading() -> bool:
	var rect: Node = SceneManager.get_node_or_null(FADE_RECT_PATH)
	if rect is ColorRect:
		return (rect as ColorRect).color.a > 0.001
	return false


## Menjeda game dan menampilkan menu.
func open() -> void:
	if visible:
		return
	visible = true
	get_tree().paused = true
	resume_button.grab_focus()
	print("[UIPause] pause")


## Melanjutkan game dan menyembunyikan menu (termasuk menu opsi / simpan-muat).
func close() -> void:
	if not visible:
		return
	if is_options_open():
		options_menu.close_options()
	if is_save_menu_open():
		save_menu.close_menu()
	visible = false
	get_tree().paused = false
	print("[UIPause] lanjut")


func _on_resume_pressed() -> void:
	close()


func _on_options_pressed() -> void:
	options_menu.open_options()


## Tombol "Simpan": buka panel slot manual. Hanya bila kondisi bisa disimpan.
func _on_save_pressed() -> void:
	if not SaveManager.can_save_now():
		return
	save_menu.open_save()


## Tombol "Muat": buka panel daftar slot. Tidak apa-apa bila belum ada save.
func _on_load_pressed() -> void:
	save_menu.open_load()


## Panel simpan/muat tutup sendiri; kembalikan fokus ke tombol "Lanjut".
func _on_save_menu_closed() -> void:
	if is_open():
		resume_button.grab_focus()


## Panel meminta memuat slot: lepas jeda dulu, baru panggil SaveManager.
func _on_load_requested(slot_id: String) -> void:
	close()
	SaveManager.load_from_slot(slot_id)


func _on_menu_pressed() -> void:
	# Progres run hilang -> minta konfirmasi dulu.
	confirm_dialog.open("Kembali ke Menu Utama?",
		"Progres run ini akan hilang dan tidak bisa dilanjutkan. Tetap kembali ke menu utama?",
		"Ya, ke menu", "Batal")


func _on_menu_cancelled() -> void:
	# Popup dibatalkan: kembalikan fokus ke tombol "Keluar".
	menu_button.grab_focus()


func _on_menu_confirmed() -> void:
	# Lanjutkan dulu agar fade/transisi SceneManager tidak ikut terjeda.
	close()
	SceneManager.change_scene(MAIN_MENU_PATH)


func _on_dialog_started() -> void:
	_dialog_active = true
	# Dialog beku (D-017); pastikan tidak terjeda saat dialog muncul.
	close()


func _on_dialog_ended() -> void:
	_dialog_active = false
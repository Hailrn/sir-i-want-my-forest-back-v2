extends Node
## level_1_setup — jaring pengaman saat `scenes/maps/LEVEL_1.tscn` dijalankan
## langsung (F6) sebagai level malam.
##
## Di alur normal, Rasman sudah memberi senter di desa sebelum Level 1. Scene
## map ini juga bisa dibuka sendiri; bila pemain belum memegang senter, beri
## satu unit + daya penuh agar malam tetap bisa dimainkan. Bila senter sudah
## ada (alur normal), tidak ada yang diubah.

const ITEM_FLASHLIGHT: String = "senter"


func _ready() -> void:
	if GameState.has_flashlight():
		return
	if not GameState.add_item(ITEM_FLASHLIGHT, 1):
		push_warning("[LEVEL_1] gagal memberi senter awal (inventory penuh?)")
		return
	GameState.refill_flashlight()
	SignalBus.tutorial_event.emit.call_deferred("flashlight")
	print("[LEVEL_1] senter awal diberikan (mode uji langsung)")

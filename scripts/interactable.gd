extends Area2D
class_name Interactable
## Objek yang dapat diinteraksi pemain (Sprint 1, Prompt 02).
##
## Interaksi dijalankan oleh `InteractionArea` milik pemain:
##   - `hold_duration == 0` -> cukup tekan aksi `interact` sekali.
##   - `hold_duration > 0`  -> aksi harus ditahan selama sekian detik
##     (dipakai Prompt 06: cabut sawit, dengan progress bar).
## Objek memancarkan `interacted(player)` tepat sekali per interaksi selesai.

## Dipancarkan saat satu interaksi selesai; `player` adalah node pemain.
signal interacted(player: Node)

## Teks yang ditampilkan prompt UI dengan format "[E] <prompt_text>".
## Isi final ditulis tim Game Research; gunakan tanda placeholder.
@export var prompt_text: String = "[PLACEHOLDER — Game Research]"
## 0 = tekan sekali; > 0 = harus ditahan selama sekian detik.
@export_range(0.0, 10.0, 0.1) var hold_duration: float = 0.0
## Bila false, objek diabaikan sistem interaksi (mis. setelah dipakai habis).
@export var enabled: bool = true


## Dipanggil `InteractionArea` ketika interaksi selesai.
func interact(player: Node) -> void:
	if not enabled:
		return
	interacted.emit(player)


func _on_interacted(player: Node) -> void:
	# Handler contoh yang hanya dihubungkan oleh scene uji
	# (env_interact_dummy.tscn, Prompt 02) agar konsol mencetak "interacted".
	print("[Interactable] interacted by %s" % player.name)

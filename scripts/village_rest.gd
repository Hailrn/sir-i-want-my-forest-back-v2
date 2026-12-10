extends Node
## village_rest — memulihkan status pemain otomatis setiap tiba di desa
## (permintaan user 2026-12-10).
##
## Desa adalah zona aman/hub: setelah menamatkan sebuah stage pemain kembali ke
## desa untuk beristirahat, belanja, lalu masuk stage berikutnya. Agar setiap
## penyelesaian stage memberi "istirahat" yang nyata, node ini memulihkan
## **HP, mental (sanity), stamina, dan kelaparan** ke kondisi penuh saat desa
## dimuat.
##
## Tidak menambah autoload baru (AGENTS.md §2 / D-010): memakai `GameState` yang
## sudah ada. Dipasang sebagai node `VillageRest` di `scenes/levels/lvl_village.tscn`.

func _ready() -> void:
	# Deferred agar tidak berlomba dengan pemulihan scene/autoload lain.
	_restore.call_deferred()


## Memulihkan seluruh status yang relevan. `restore_stats_full()` menangani
## sanity (mental) + HP; `reset_survival()` menangani stamina + kelaparan.
func _restore() -> void:
	GameState.restore_stats_full()
	GameState.reset_survival()
	print("[VillageRest] status dipulihkan penuh di desa (HP/mental/stamina/kelaparan)")
extends Node
## GameState — autoload (Sprint 0 stub; Sprint 1 Prompt 05: fase hari).
## Menyimpan variabel global lintas scene. Nilai default/parameter
## keseimbangan dibaca dari data/balance.json pada prompt terkait.

## Fase hari (GDD §4.1). Urutan nilai enum dipakai juga oleh `env_phase_trigger`
## lewat `@export_enum` — jangan mengubah urutan tanpa memperbarui scene trigger.
enum Phase { SIANG, MALAM, PAGI }

var forest_health: int = 0
var currency: int = 0
var sanity: int = 0
var hp: int = 0
## Fase hari aktif. Default SIANG sesuai GDD §4.1 (bicara dengan NPC dulu).
var phase: Phase = Phase.SIANG
var current_level: int = 0


## Mengubah fase hari. Memancarkan `SignalBus.phase_changed` **tepat sekali**
## per perpindahan: bila fase yang diminta sama dengan fase aktif, tidak ada
## sinyal yang dipancarkan.
func set_phase(p: Phase) -> void:
	if p == phase:
		return
	phase = p
	print("[GameState] set_phase -> %s" % get_phase_name(phase))
	SignalBus.phase_changed.emit(phase)


## Nama fase untuk UI/debug ("SIANG"/"MALAM"/"PAGI").
func get_phase_name(p: Phase) -> String:
	return String(Phase.keys()[p])

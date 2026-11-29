extends Node
## GameState — autoload (Sprint 0 stub; Sprint 1 Prompt 05: fase hari).
## Menyimpan variabel global lintas scene. Nilai default/parameter
## keseimbangan dibaca dari data/balance.json pada prompt terkait.

## Fase hari (GDD §4.1). Urutan nilai enum dipakai juga oleh `env_phase_trigger`
## lewat `@export_enum` — jangan mengubah urutan tanpa memperbarui scene trigger.
enum Phase { SIANG, MALAM, PAGI }

## Batas atas `forest_health` (GDD §4.2: Forest Health 0–100).
const FOREST_HEALTH_MAX: int = 100

var forest_health: int = 0
var currency: int = 0
var sanity: int = 0
var hp: int = 0
## Jumlah bibit yang dipegang pemain. **STUB SEMENTARA (Prompt 06)** — akan
## digantikan inventory GLoot pada Prompt 07. Tidak dipersist ke SaveManager.
var seed_count: int = 0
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


## Menambah `forest_health` (mis. saat menanam pohon) lalu menjepitnya ke
## rentang 0–FOREST_HEALTH_MAX. Memancarkan `SignalBus.forest_health_changed`
## **tepat sekali** per panggilan dengan nilai terbaru.
func add_forest_health(amount: int) -> void:
	forest_health = clampi(forest_health + amount, 0, FOREST_HEALTH_MAX)
	print("[GameState] add_forest_health(%d) -> %d" % [amount, forest_health])
	SignalBus.forest_health_changed.emit(forest_health)


## True bila pemain masih memegang bibit.
func has_seed() -> bool:
	return seed_count > 0


## Memakai satu bibit. Mengembalikan true bila berhasil (dan mengurangi
## `seed_count`); false bila bibit habis. **Stub Prompt 06** — digantikan
## inventory pada Prompt 07.
func consume_seed() -> bool:
	if seed_count <= 0:
		return false
	seed_count -= 1
	print("[GameState] consume_seed -> seed_count=%d" % seed_count)
	return true

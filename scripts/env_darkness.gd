extends CanvasModulate
## env_darkness — menggelapkan kanvas permainan sesuai fase hari + halusinasi.
##
## Dipakai agar `PointLight2D` senter (D-023) benar-benar "menerangi": penggelapan
## lewat `CanvasModulate` (kanvas permainan) bukan overlay di `CanvasLayer`, karena
## cahaya dijumlahkan *setelah* modulate sehingga tetap menembus gelap.
##
## Warna fase dibaca dari `data/balance.json` bagian `phase_modulate` (data-driven,
## AGENTS §2) — sengaja **tidak** hitam pekat (masih ada visibilitas tanpa senter).
## Di atas warna fase, sistem halusinasi (`GameState.hallucination_darken_amount()`)
## meredupkan tambahan saat sanity turun; tetap tidak hitam pekat.
## HUD (CanvasLayer terpisah) tidak ikut digelapkan.
##
## Transisi warna fase dihaluskan (memakai `fade_duration`) dan penggelapan
## halusinasi diterapkan tiap frame, jadi keduanya terbarui tanpa perlu sinyal.

const BALANCE_PATH: String = "res://data/balance.json"

## Durasi transisi warna saat fase berganti (detik). 0 = langsung.
@export_range(0.0, 5.0, 0.05) var fade_duration: float = 0.4

## Warna modulate per indeks `GameState.Phase` (SIANG/MALAM/PAGI).
var _color_by_phase: Array[Color] = []
## Warna fase saat ini (hasil transisi halus) & target (warna fase aktif).
var _current: Color = Color.WHITE
var _target: Color = Color.WHITE


func _ready() -> void:
	_load_balance()
	SignalBus.phase_changed.connect(_on_phase_changed)
	_target = _phase_color(GameState.phase)
	_current = _target
	_apply()


func _process(delta: float) -> void:
	if fade_duration <= 0.0:
		_current = _target
	else:
		_current = _current.lerp(_target, clampf(delta / fade_duration, 0.0, 1.0))
	_apply()


## Menggabungkan warna fase dengan penggelapan halusinasi. Alpha dipertahankan 1
## agar kanvas tetap opak; hanya kanal RGB yang diredupkan.
func _apply() -> void:
	var factor: float = clampf(1.0 - GameState.hallucination_darken_amount(), 0.0, 1.0)
	color = Color(_current.r * factor, _current.g * factor, _current.b * factor, 1.0)


func _phase_color(p: int) -> Color:
	return _color_by_phase[p] if p >= 0 and p < _color_by_phase.size() else Color.WHITE


func _load_balance() -> void:
	# Default: tanpa penggelapan (putih) bila balance.json tidak lengkap.
	for _i: int in GameState.Phase.keys().size():
		_color_by_phase.append(Color.WHITE)
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[EnvDarkness] %s tidak ditemukan; pakai warna default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("phase_modulate"):
		push_warning("[EnvDarkness] bagian 'phase_modulate' tidak ada di %s" % BALANCE_PATH)
		return
	var modulate_by_phase: Dictionary = parsed["phase_modulate"]
	for i: int in GameState.Phase.keys().size():
		var key: String = String(GameState.Phase.keys()[i])
		if modulate_by_phase.has(key):
			_color_by_phase[i] = Color(String(modulate_by_phase[key]))


func _on_phase_changed(p: int) -> void:
	_target = _phase_color(p)

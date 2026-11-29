extends CanvasLayer
## ui_phase_overlay — tint warna per fase hari (Sprint 1, Prompt 05).
##
## Menimpa (overlay) seluruh layar dengan warna sesuai fase aktif. Nilai warna
## dibaca dari `data/balance.json` bagian `phase_tint` (data-driven, AGENTS §2);
## tidak ada angka warna yang di-hardcode di skrip.
##
## Overlay memperbarui diri saat `SignalBus.phase_changed` terpancar.

const BALANCE_PATH: String = "res://data/balance.json"

## Durasi transisi warna saat fase berganti (detik). 0 = langsung.
@export_range(0.0, 5.0, 0.05) var fade_duration: float = 0.4

## Warna per indeks `GameState.Phase` (SIANG/MALAM/PAGI); diisi dari balance.json.
var _tint_by_phase: Array[Color] = []

@onready var tint: ColorRect = $Tint
@onready var phase_label: Label = $PhaseLabel


func _ready() -> void:
	_load_balance()
	SignalBus.phase_changed.connect(_on_phase_changed)
	_apply_phase(GameState.phase)


func _load_balance() -> void:
	# Default transparan (siang normal) bila balance.json tidak lengkap.
	_tint_by_phase = [Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, 0)]
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[PhaseOverlay] %s tidak ditemukan; pakai warna default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary) or not parsed.has("phase_tint"):
		push_warning("[PhaseOverlay] bagian 'phase_tint' tidak ada di %s" % BALANCE_PATH)
		return
	var tints: Dictionary = parsed["phase_tint"]
	for i: int in GameState.Phase.keys().size():
		var key: String = String(GameState.Phase.keys()[i])
		if tints.has(key):
			_tint_by_phase[i] = Color(String(tints[key]))


func _apply_phase(p: int) -> void:
	var target: Color = _tint_by_phase[p] if p >= 0 and p < _tint_by_phase.size() else Color(1, 1, 1, 0)
	phase_label.text = GameState.get_phase_name(p)
	if fade_duration <= 0.0:
		tint.color = target
		return
	var tween: Tween = create_tween()
	tween.tween_property(tint, "color", target, fade_duration)


func _on_phase_changed(p: int) -> void:
	_apply_phase(p)
	print("[PhaseOverlay] phase_changed -> %s" % GameState.get_phase_name(p))
	_on_phase_changed_hook(p)


## Hook kosong: titik perluasan untuk logika level saat fase berubah
## (dipakai pada level asli nanti). Sengaja tidak berisi apa-apa (Prompt 05).
func _on_phase_changed_hook(_phase: int) -> void:
	pass

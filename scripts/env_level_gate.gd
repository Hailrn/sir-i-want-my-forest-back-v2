extends Area2D
## LevelGate — gerbang level yang **dilewati** (bukan interaksi tekan tombol).
##
## Dipakai untuk gerbang hutan di desa (Level 1/2/3): pemain cukup berjalan masuk
## ke zona, lalu SceneManager memudarkan layar dan memuat level tujuan. Berbeda
## dari `env_level_exit` (`Interactable`, tekan aksi `interact`) yang tetap
## dipakai untuk pintu rumah/interaksi lain.
##
## Gating sama dengan `env_level_exit`: `gate_meta` + `gate_requires_meta` +
## `debug_bypass_gate` (lihat komentar di skrip itu). Zona hanya memicu sekali
## selama transisi; pesan gating ditampilkan sekali per kunjungan (diulang
## setelah pemain keluar dari zona).
##
## Visual placeholder (AGENTS.md §2, D-008): diamond `Polygon2D` samar + papan
## `ColorRect`/`Label`. Ganti dengan aset final nanti.

## Kunci id level tujuan di `data/levels.json` (mis. "lvl_1").
@export var target_level_id: StringName = &""
## Nama spawn point di level tujuan (mis. "default").
@export var spawn_id: StringName = &"default"
## Gating: bila meta ini bernilai true, gerbang menampilkan `gate_message`.
@export var gate_meta: StringName = &""
## Pesan singkat saat gerbang di-gate (placeholder).
@export var gate_message: String = ""
## Bila true, arti `gate_meta` dibalik — gerbang **terkunci selama meta masih
## false** dan terbuka setelah meta true (Level 3 butuh `l2_completed`).
@export var gate_requires_meta: bool = false
## Jalur cepat khusus build debug: gating diabaikan di build debug.
@export var debug_bypass_gate: bool = false
## Bila false, zona diabaikan (tidak memicu perpindahan).
@export var enabled: bool = true
## Teks papan penunjuk (placeholder; isi final oleh Game Research). Kosong
## (default) = papan & label gerbang disembunyikan (Prompt 43).
@export var sign_text: String = "":
	set(value):
		sign_text = value
		if is_node_ready():
			_update_sign()
## Nama node pemain yang dianggap memicu gerbang.
@export var player_node_name: StringName = &"Player"

## True setelah transisi dimulai agar tidak terpicu dua kali.
var _transitioning: bool = false
## True bila pesan gating sudah tampil untuk kunjungan saat ini.
var _message_shown: bool = false
var _gate_overlay: CanvasLayer = null
var _sign_label: Label = null
var _sign_board: ColorRect = null


func _ready() -> void:
	_sign_label = get_node_or_null("SignLabel") as Label
	_sign_board = get_node_or_null("SignBoard") as ColorRect
	_update_sign()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _update_sign() -> void:
	var show_sign: bool = not sign_text.strip_edges().is_empty()
	if _sign_label != null:
		_sign_label.text = sign_text
		_sign_label.visible = show_sign
	if _sign_board != null:
		_sign_board.visible = show_sign


func _on_body_entered(body: Node2D) -> void:
	if not enabled or _transitioning:
		return
	if String(body.name) != String(player_node_name):
		return
	var gate_locked: bool = false
	if not gate_meta.is_empty():
		var gate_flag: bool = bool(GameState.get_meta(gate_meta, false))
		gate_locked = (not gate_flag) if gate_requires_meta else gate_flag
	if gate_locked:
		if debug_bypass_gate and OS.is_debug_build():
			print("[DEBUG] gate bypass: area '%s' (gate '%s' belum terpenuhi) — hanya build debug" % [name, gate_meta])
		else:
			if not _message_shown:
				_message_shown = true
				_show_gate_message()
			return
	var path: String = SceneManager.get_level_path(target_level_id)
	if path.is_empty():
		push_warning("LevelGate: id level tidak punya path: '%s'" % target_level_id)
		return
	# Cegah pemicu ganda selama transisi (scene lama dibekukan, bukan dihapus).
	_transitioning = true
	enabled = false
	SceneManager.change_scene(path, spawn_id)


func _on_body_exited(body: Node2D) -> void:
	if String(body.name) == String(player_node_name):
		_message_shown = false


## Menampilkan pesan singkat tanpa transisi (gating gerbang terkunci).
## Overlay dibuat runtime; ukuran/gaya placeholder (AGENTS.md §2).
func _show_gate_message() -> void:
	if _gate_overlay != null and is_instance_valid(_gate_overlay):
		return
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "GateMessage"
	layer.layer = 50
	add_child(layer)
	_gate_overlay = layer
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(center)
	var panel: Panel = Panel.new()
	panel.custom_minimum_size = Vector2(560, 90)
	center.add_child(panel)
	var label: Label = Label.new()
	label.text = gate_message if not gate_message.is_empty() else "[PLACEHOLDER — Game Research] Jalan ini belum bisa dilewati."
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel.add_child(label)
	await get_tree().create_timer(2.0).timeout
	if is_instance_valid(layer):
		layer.queue_free()
	if _gate_overlay == layer:
		_gate_overlay = null
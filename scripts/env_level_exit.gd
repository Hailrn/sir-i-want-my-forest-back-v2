extends Interactable
## LevelExit — pintu pindah level (Sprint 1, Prompt 04).
##
## Memakai sistem interaksi `Interactable` (Prompt 02): pemain mendekat lalu
## menekan aksi `interact`. Saat selesai, SceneManager memuat level tujuan dan
## menempatkan Player di spawn yang ditentukan.
##
## `target_level_id` adalah kunci di `data/levels.json` (bukan path langsung);
## `spawn_id` adalah nama `Marker2D` bergrup `spawn_points` di level tujuan.

## Kunci id level tujuan di `data/levels.json` (mis. "lvl_2").
@export var target_level_id: StringName = &""
## Nama spawn point di level tujuan (mis. "from_lvl_1").
@export var spawn_id: StringName = &"default"
## Gating (Prompt 16c, Bagian B): bila meta ini bernilai true, pintu menampilkan
## `gate_message` dan tidak berpindah scene. Kosong = tanpa gating.
@export var gate_meta: StringName = &""
## Pesan singkat saat pintu di-gate (placeholder).
@export var gate_message: String = ""
## Prompt 18: bila true, arti `gate_meta` dibalik — pintu **terkunci selama
## meta masih false** dan terbuka setelah meta true (mis. Level 3 baru bisa
## dimasuki setelah `l2_completed`). Default false = perilaku lama (terkunci
## bila meta true, dipakai `DepartDoor` agar Level 1 tidak bisa diulang).
@export var gate_requires_meta: bool = false
## Jalur cepat **khusus build debug** (Prompt 18): bila true dan build debug,
## gating diabaikan dan pintu tetap bisa dipakai (mencetak `[DEBUG] gate bypass`).
## Di build rilis flag ini tidak berefek. Dipakai `Level3Door` di desa agar
## pengujian bisa melompat ke arena tanpa menyelesaikan Level 1–2.
@export var debug_bypass_gate: bool = false

var _gate_overlay: CanvasLayer = null


func interact(player: Node) -> void:
	if not enabled:
		return
	# Level 1 di desa di-gate setelah selesai (Opsi A); retry fail tidak lewat
	# pintu ini (fail_handler memanggil SceneManager langsung), jadi tetap jalan.
	# Prompt 18: `gate_requires_meta` membalik artinya (terkunci sebelum selesai).
	var gate_locked: bool = false
	if not gate_meta.is_empty():
		var gate_flag: bool = bool(GameState.get_meta(gate_meta, false))
		gate_locked = (not gate_flag) if gate_requires_meta else gate_flag
	if gate_locked:
		if debug_bypass_gate and OS.is_debug_build():
			print("[DEBUG] gate bypass: pintu '%s' (gate '%s' belum terpenuhi) — hanya build debug" % [name, gate_meta])
		else:
			_show_gate_message()
			return
	var path: String = SceneManager.get_level_path(target_level_id)
	if path.is_empty():
		push_warning("LevelExit: id level tidak punya path: '%s'" % target_level_id)
		return
	# Cegah interaksi ganda selama transisi (player lama dibekukan, bukan dihapus).
	enabled = false
	interacted.emit(player)
	SceneManager.change_scene(path, spawn_id)


## Menampilkan pesan singkat tanpa transisi (gating Level 1 setelah selesai).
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
	label.text = gate_message if not gate_message.is_empty() else "[PLACEHOLDER — Game Research] Pintu ini belum bisa dibuka."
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

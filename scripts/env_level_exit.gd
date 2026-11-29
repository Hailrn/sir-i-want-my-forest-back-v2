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


func interact(player: Node) -> void:
	if not enabled:
		return
	var path: String = SceneManager.get_level_path(target_level_id)
	if path.is_empty():
		push_warning("LevelExit: id level tidak punya path: '%s'" % target_level_id)
		return
	# Cegah interaksi ganda selama transisi (player lama dibekukan, bukan dihapus).
	enabled = false
	interacted.emit(player)
	SceneManager.change_scene(path, spawn_id)

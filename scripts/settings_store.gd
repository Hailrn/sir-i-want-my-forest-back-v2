class_name Settings
extends RefCounted
## Settings — penyimpanan setelan pemain (Prompt 20, Bagian A).
##
## Setelan disimpan di `user://settings.cfg` lewat `ConfigFile` (satu bagian
## `settings`, satu kunci per setelan). Semua fungsi `static` agar bisa dipanggil
## dari autoload/scene mana pun tanpa node tambahan (D-010: tanpa autoload baru).
##
## Kunci setelan:
##   master_volume, music_volume, sfx_volume, ambient_volume (0.0–1.0)
##   fullscreen (bool), ui_scale (100/125/150)
##   reduce_shake, show_hints, show_sound_captions (bool)
##   dialog_text_speed (0.25–3.0; 1.0 = normal)
##
## Berkas rusak/hilang/tipe salah -> nilai default per kunci, tanpa crash.
## `apply_all()` dipanggil `SceneManager._ready()` saat boot (satu-satunya
## sentuhan SceneManager untuk setelan).

const SETTINGS_PATH: String = "user://settings.cfg"
const SECTION: String = "settings"

const DEFAULT_SETTINGS: Dictionary = {
	"master_volume": 1.0,
	"music_volume": 0.8,
	"sfx_volume": 0.9,
	"ambient_volume": 0.7,
	"fullscreen": false,
	"ui_scale": 100,
	"reduce_shake": false,
	"show_hints": true,
	"show_sound_captions": true,
	"dialog_text_speed": 1.0,
}

## Kunci volume -> nama bus audio di `default_bus_layout.tres`.
const BUS_BY_KEY: Dictionary = {
	"master_volume": "Master",
	"music_volume": "Music",
	"sfx_volume": "SFX",
	"ambient_volume": "Ambient",
}

const UI_SCALE_OPTIONS: Array[int] = [100, 125, 150]

## Nilai yang sedang aktif (cache). `_loaded` mencegah baca disk berulang.
static var _values: Dictionary = {}
static var _loaded: bool = false


## Salinan nilai default (tanpa menyentuh disk).
static func defaults() -> Dictionary:
	return DEFAULT_SETTINGS.duplicate(true)


## Semua setelan aktif (memuat dari disk bila belum).
static func all() -> Dictionary:
	if not _loaded:
		load_from_disk()
	return _values.duplicate(true)


## Satu nilai setelan; jatuh ke default bila kunci tidak dikenal.
static func get_value(key: String) -> Variant:
	if not _loaded:
		load_from_disk()
	if _values.has(key):
		return _values[key]
	return DEFAULT_SETTINGS.get(key)


## Ubah satu setelan: validasi -> terapkan langsung -> simpan ke disk.
static func set_value(key: String, value: Variant) -> void:
	if not _loaded:
		load_from_disk()
	if not DEFAULT_SETTINGS.has(key):
		push_warning("[Settings] kunci tidak dikenal: %s" % key)
		return
	_values[key] = _sanitize(key, value)
	_apply_key(key)
	_save_to_disk()


## Balikkan setelan fullscreen (dipakai aksi input `fullscreen`, F11).
static func toggle_fullscreen() -> bool:
	var enabled: bool = not bool(get_value("fullscreen"))
	set_value("fullscreen", enabled)
	return enabled


## Muat dari disk lalu terapkan semuanya. Dipanggil `SceneManager._ready()`.
static func apply_all() -> Dictionary:
	var values: Dictionary = load_from_disk()
	for key: String in values.keys():
		_apply_key(key)
	return values


## Baca `user://settings.cfg`; berkas hilang/rusak -> default.
static func load_from_disk() -> Dictionary:
	var values: Dictionary = DEFAULT_SETTINGS.duplicate(true)
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load(SETTINGS_PATH)
	if err == OK:
		for key: String in DEFAULT_SETTINGS.keys():
			if cfg.has_section_key(SECTION, key):
				values[key] = _sanitize(key, cfg.get_value(SECTION, key))
	elif err != ERR_FILE_NOT_FOUND:
		push_warning("[Settings] %s rusak/tidak terbaca (error %d); pakai default" % [
			SETTINGS_PATH, err
		])
	_values = values
	_loaded = true
	return values.duplicate(true)


## Tulis seluruh setelan aktif ke disk.
static func save_to_disk() -> void:
	if not _loaded:
		load_from_disk()
	_save_to_disk()


# ---------------------------------------------------------------------------
# Internal
# ---------------------------------------------------------------------------

static func _save_to_disk() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	for key: String in _values.keys():
		cfg.set_value(SECTION, key, _values[key])
	var err: Error = cfg.save(SETTINGS_PATH)
	if err != OK:
		push_warning("[Settings] gagal menyimpan %s (error %d)" % [SETTINGS_PATH, err])


## Validasi tipe & rentang; nilai aneh kembali ke default tanpa error.
static func _sanitize(key: String, value: Variant) -> Variant:
	var fallback: Variant = DEFAULT_SETTINGS.get(key)
	if key == "ui_scale":
		if not (value is int or value is float):
			return fallback
		var scale_value: int = int(value)
		return scale_value if UI_SCALE_OPTIONS.has(scale_value) else int(fallback)
	if fallback is bool:
		return value if value is bool else fallback
	if key == "dialog_text_speed":
		if not (value is float or value is int):
			return fallback
		return clampf(float(value), 0.25, 3.0)
	if fallback is float:
		if not (value is float or value is int):
			return fallback
		return clampf(float(value), 0.0, 1.0)
	if fallback is int:
		if not (value is int or value is float):
			return fallback
		return int(value)
	return value


static func _apply_key(key: String) -> void:
	match key:
		"master_volume", "music_volume", "sfx_volume", "ambient_volume":
			_apply_bus(String(BUS_BY_KEY[key]), float(_values.get(key, 1.0)))
		"fullscreen":
			_apply_fullscreen(bool(_values.get(key, false)))
		"ui_scale":
			_apply_ui_scale(int(_values.get(key, 100)))
		"reduce_shake", "show_hints":
			_apply_meta(key, bool(_values.get(key, false)))
		_:
			pass


## Terapkan volume linear ke bus audio (0 = mute). Bus tidak ada -> lewati.
static func _apply_bus(bus_name: String, linear: float) -> void:
	var index: int = AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var level: float = clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_mute(index, level <= 0.001)
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(level, 0.001)))


static func _apply_fullscreen(enabled: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode: DisplayServer.WindowMode = (
		DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	)
	DisplayServer.window_set_mode(mode)


static func _apply_ui_scale(scale_value: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	tree.root.content_scale_factor = float(scale_value) / 100.0


## Tulis flag ke meta `GameState` agar sistem lama (player, tutorial) ikut.
## `show_hints` juga diteruskan ke node yang punya `set_hints_enabled`.
static func _apply_meta(key: String, value: bool) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	var game_state: Node = tree.root.get_node_or_null("GameState")
	if game_state != null:
		game_state.set_meta(StringName(key), value)
	if key == "show_hints":
		_notify_hint_listeners(tree.root, value)


static func _notify_hint_listeners(node: Node, enabled: bool) -> void:
	if node.has_method("set_hints_enabled"):
		node.set_hints_enabled(enabled)
	for child: Node in node.get_children():
		_notify_hint_listeners(child, enabled)
extends CanvasLayer
## ui_hud — bar Sanity & HP + pemakaian obat (Sprint 2, Prompt 08; GDD §4.2).
##
## Menampilkan `GameState.sanity`/`GameState.hp` sebagai progress bar; nilai
## maksimum dibaca dari `GameState` (yang memuatnya dari `data/balance.json`
## bagian `stats`, D-011) sehingga tidak ada angka yang di-hardcode di sini.
## Bar disegarkan saat `SignalBus.stats_changed` terpancar dan disinkronkan
## sekali saat `_ready()`.
##
## Tombol `use_medicine` memakai satu item `obat` untuk memulihkan sanity.
## Tombol debug `debug_sanity` (F9) hanya aktif di debug build.

@onready var sanity_bar: ProgressBar = $Panel/SanityBar
@onready var sanity_value: Label = $Panel/SanityValue
@onready var hp_bar: ProgressBar = $Panel/HpBar
@onready var hp_value: Label = $Panel/HpValue
@onready var hint: Label = $Panel/Hint


func _ready() -> void:
	sanity_bar.max_value = GameState.sanity_max
	hp_bar.max_value = GameState.hp_max
	hint.text = "[PLACEHOLDER — Game Research] Q: pakai obat · R: pakai perbekalan"
	SignalBus.stats_changed.connect(_refresh)
	_refresh(GameState.sanity, GameState.hp)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_medicine"):
		get_viewport().set_input_as_handled()
		_use_medicine()
	elif event.is_action_pressed("use_supplies"):
		get_viewport().set_input_as_handled()
		_use_supplies()
	elif OS.is_debug_build() and event.is_action_pressed("debug_sanity"):
		get_viewport().set_input_as_handled()
		GameState.apply_sanity_damage(GameState.debug_sanity_damage, "debug F9")


func _use_supplies() -> void:
	if GameState.use_supplies():
		print("[UIHud] perbekalan dipakai -> sanity %d/%d" % [GameState.sanity, GameState.sanity_max])
	else:
		print("[UIHud] tidak ada perbekalan untuk dipakai")


func _use_medicine() -> void:
	if GameState.use_medicine():
		print("[UIHud] obat dipakai -> sanity %d/%d" % [GameState.sanity, GameState.sanity_max])
	else:
		print("[UIHud] tidak ada obat untuk dipakai")


func _refresh(sanity: int, hp: int) -> void:
	sanity_bar.value = sanity
	sanity_value.text = "%d / %d" % [sanity, GameState.sanity_max]
	hp_bar.value = hp
	hp_value.text = "%d / %d" % [hp, GameState.hp_max]

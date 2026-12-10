extends Node
## GameState — autoload (Sprint 0 stub; Sprint 1 Prompt 05: fase hari;
## Sprint 2 Prompt 07: inventory GLoot + currency/shop + safe snapshot;
## Sprint 2 Prompt 08: sanity/HP + aturan gagal & ulang stage;
## Sprint 3 Prompt 11: kericuhan (recklessness) pemicu penjaga hutan).
##
## Menyimpan variabel global lintas scene. Nilai default/parameter
## keseimbangan dibaca dari data/balance.json pada prompt terkait.
##
## Inventory (Prompt 07, GDD §4.2) memakai GLoot 3.0.2: satu node `Inventory`
## dibuat runtime di bawah autoload ini (tidak ada autoload baru, D-010), dibatasi
## `ItemCountConstraint` (kapasitas dari `data/balance.json` bagian `inventory`).
## Protoset dibaca dari `data/items/items.json` (nama/harga/`max_stack_size`).

## Fase hari (GDD §4.1). Urutan nilai enum dipakai juga oleh `env_phase_trigger`
## lewat `@export_enum` — jangan mengubah urutan tanpa memperbarui scene trigger.
enum Phase { SIANG, MALAM, PAGI }

## Batas atas `forest_health` (GDD §4.2: Forest Health 0–100).
const FOREST_HEALTH_MAX: int = 100

## Protoset item (GLoot) dan file parameter keseimbangan.
const ITEMS_PROTOSET_PATH: String = "res://data/items/items.json"
const BALANCE_PATH: String = "res://data/balance.json"
## Id prototipe bibit (dipakai menanam, GDD §4.2).
const ITEM_BIBIT: String = "bibit"
## Nilai cadangan bila `data/balance.json` tidak lengkap.
const DEFAULT_INVENTORY_CAPACITY: int = 8
const DEFAULT_WAGE: int = 30
## Nilai cadangan stat bila `data/balance.json` tidak lengkap (Prompt 08).
const DEFAULT_SANITY_MAX: int = 100
const DEFAULT_HP_MAX: int = 100
const DEFAULT_MEDICINE_RESTORE: int = 30
const DEFAULT_DEBUG_SANITY_DAMAGE: int = 25
## Nama pemain (Prompt 25): diisi lewat popup di awal prolog, lalu dipakai di
## seluruh dialog lewat penanda `{{GameState.player_name}}`. Nama kanonik
## "Disa" tetap menjadi nilai awal/prefill, tetapi pemain boleh menggantinya.
const NAME_INPUT_SCENE_PATH: String = "res://scenes/ui/ui_name_input.tscn"
const DEFAULT_PLAYER_NAME: String = "Disa"
const PLAYER_NAME_MAX_LENGTH: int = 20
## Id prototipe obat (dipakai tombol `use_medicine`, GDD §4.2).
const ITEM_MEDICINE: String = "obat"
## Id prototipe perbekalan (dipakai tombol `use_supplies`, Prompt 18).
const ITEM_SUPPLIES: String = "perbekalan"
## Id prototipe sesajen (ritual Level 3; jaring pengaman Prompt 18).
const ITEM_SESAJEN: String = "sesajen"
## Id prototipe sesajen ultra pro max: item ritual Level 3 yang ditaruh di altar
## untuk memanggil hantu penjaga (permintaan user 2026-12-10). Dibeli dari
## Rasman setelah `l2_completed`.
const ITEM_SESAJEN_PRO_MAX: String = "sesajen_ultra_pro_max"
## Id prototipe senter (equipment permanen, pemberian Rasman) & baterai.
const ITEM_FLASHLIGHT: String = "senter"
const ITEM_BATTERY: String = "baterai"
## Id prototipe tablet pemantau kamera (permintaan user 2026-12-08).
const ITEM_TABLET: String = "tablet"
## Id prototipe kamera pengintai (item terbatas, dipasang di tiang; permintaan
## user 2026-12-09).
const ITEM_CAMERA: String = "kamera"
## Nilai cadangan senter/baterai bila `data/balance.json` tidak lengkap.
const DEFAULT_FLASHLIGHT_CHARGE_MAX: float = 100.0
const DEFAULT_FLASHLIGHT_DRAIN_PER_SEC: float = 1.5
const DEFAULT_BATTERY_RESTORE: float = 50.0
const DEFAULT_FLASHLIGHT_RECHARGE_DURATION: float = 3.0
## Nilai cadangan pemulihan sanity dari perbekalan (Prompt 18; dibaca dari
## `data/balance.json` bagian `stats.supplies_sanity_restore`).
const DEFAULT_SUPPLIES_SANITY_RESTORE: int = 20
## Nilai cadangan mekanik kelaparan & stamina (dari `data/balance.json`
## bagian `survival`; D-011). Aktif hanya di level hutan (lvl_1/2/3).
const DEFAULT_HUNGER_MAX: float = 100.0
const DEFAULT_HUNGER_PER_SEC: float = 0.35
const DEFAULT_HUNGER_STARVING_THRESHOLD: float = 100.0
const DEFAULT_HUNGER_HP_PER_SEC: float = 0.5
const DEFAULT_HUNGER_SPEED_MULTIPLIER: float = 0.6
const DEFAULT_SUPPLIES_HUNGER_RESTORE: float = 40.0
const DEFAULT_STAMINA_MAX: float = 100.0
const DEFAULT_STAMINA_DRAIN_PER_SEC: float = 20.0
const DEFAULT_STAMINA_REGEN_PER_SEC: float = 12.0
const DEFAULT_STAMINA_SPRINT_RESUME: float = 40.0
## Nilai cadangan sistem halusinasi (difficulty naik seiring sanity turun;
## dari `data/balance.json` bagian `hallucination`). Aktif hanya di level hutan
## lewat node `HallucinationDirector` di lvl_1/2/3.
const DEFAULT_HALLUCINATION_START_SANITY: int = 75
const DEFAULT_HALLUCINATION_SANITY_ZERO_FAILS: bool = false
const DEFAULT_HALLUCINATION_ENEMY_SPEED_MAX: float = 1.8
const DEFAULT_HALLUCINATION_ENEMY_HEAR_MAX: float = 2.0
const DEFAULT_HALLUCINATION_DARKEN_MAX: float = 0.55
const DEFAULT_HALLUCINATION_EXTRA_ENEMIES_MAX: int = 2
const DEFAULT_HALLUCINATION_EXTRA_SPAWN_INTENSITY: float = 0.6
const DEFAULT_HALLUCINATION_EXTRA_SPAWN_DISTANCE: float = 360.0
const DEFAULT_HALLUCINATION_SPAWN_CHECK_INTERVAL: float = 5.0
## Meta run yang dibersihkan `reset_new_game()` (BUG-011, Prompt 18;
## Prompt 21 menambah checkpoint & kartu fakta yang sudah dilihat).
const RUN_META_KEYS: Array[StringName] = [
	&"l1_completed",
	&"l1_wage_paid",
	&"l1_supplies_given",
	&"l2_completed",
	&"l2_supplies_given",
	&"last_fail_pending",
	&"checkpoint",
	&"fact_card_seen",
	&"rasman_flashlight_given",
	&"pre_l1_ready",
	&"prolog_village_done",
]
## Meta checkpoint objektif (Prompt 21; lihat DECISIONS D-019).
const CHECKPOINT_META: StringName = &"checkpoint"
## Id objektif bertipe bukti/kamera yang dipertahankan saat retry (cadangan
## bila `data/balance.json` tidak lengkap).
const DEFAULT_CHECKPOINT_OBJECTIVE_IDS: Array[String] = [
	"camera", "evidence", "gudang", "truck", "aparat",
]
## Nilai cadangan kericuhan/penjaga hutan bila `data/balance.json` tidak lengkap
## (Prompt 11; parameter final dibaca dari bagian `guardian`).
const DEFAULT_RECKLESSNESS_MAX: int = 100
const DEFAULT_GUARDIAN_SIGN_THRESHOLD: int = 30
const DEFAULT_GUARDIAN_ATTACK_THRESHOLD: int = 70
const DEFAULT_RECKLESSNESS_NOISE_GAIN: int = 12
const DEFAULT_RECKLESSNESS_NOISE_SPRINT_GAIN: int = 20
const DEFAULT_RECKLESSNESS_TRAMPLE_GAIN: int = 20
const DEFAULT_RECKLESSNESS_CALM_DELAY: float = 4.0
const DEFAULT_RECKLESSNESS_DECAY_PER_SEC: float = 2.0

## Dipancarkan saat isi inventory berubah (item ditambah/dikurangi). UI
## (ui_inventory, ui_shop) mendengarkan sinyal ini untuk menyegarkan tampilan.
signal inventory_changed
## Dipancarkan saat `currency` berubah (beli, upah, pulih snapshot).
signal currency_changed(value: int)
## Dipancarkan saat status senter berubah (on/off atau daya berubah).
signal flashlight_changed(on: bool, charge: float, charge_max: float)
## Dipancarkan saat urutan slot hotbar berubah (diatur di layar inventory).
signal hotbar_changed

var forest_health: int = 0
## Uang pemain (upah dari NPC, dipakai untuk belanja). GDD §4.1/§4.2.
var currency: int = 0
var sanity: int = 0
var hp: int = 0
## Batas atas sanity/HP; dari `data/balance.json` bagian `stats` (Prompt 08).
var sanity_max: int = DEFAULT_SANITY_MAX
var hp_max: int = DEFAULT_HP_MAX
## Pemulihan sanity/HP saat memakai satu obat; dari `stats.medicine_restore`.
var medicine_restore: int = DEFAULT_MEDICINE_RESTORE
## Pemulihan sanity saat memakai satu perbekalan; dari
## `stats.supplies_sanity_restore` (Prompt 18).
var supplies_sanity_restore: int = DEFAULT_SUPPLIES_SANITY_RESTORE
## Jaring pengaman ritual Level 3: bila true, altar memberi 1 sesajen gratis
## saat pemain datang tanpa sesajen (dari `boss.free_sesajen_if_missing`).
var free_sesajen_if_missing: bool = true
## Besarnya sanity yang dikurangi tombol debug F9; dari `stats.debug_sanity_damage`.
var debug_sanity_damage: int = DEFAULT_DEBUG_SANITY_DAMAGE
## Path scene level yang harus diulang setelah gagal (Prompt 08). Diisi
## `fail_handler` saat pemain gagal, dibaca lagi saat pemain bicara di desa.
var retry_level_path: String = ""
## Fase hari aktif. Default SIANG sesuai GDD §4.1 (bicara dengan NPC dulu).
var phase: Phase = Phase.SIANG
var current_level: int = 0
## Nama pemain yang diinputkan di awal prolog (Prompt 25). Serialisasi ikut
## disimpan agar dialog setelah muat tetap memakai nama yang sama.
var player_name: String = DEFAULT_PLAYER_NAME
## True selama popup input nama terbuka (mencegah popup ganda).
var _name_prompt_active: bool = false

## Statistik agregat satu run (Prompt 18; diperluas Prompt 21). Kunci:
##   cameras_placed (int) — jumlah titik kamera yang sudah dipasang,
##   palms_removed (int) — jumlah sawit yang dicabut,
##   saplings_planted (int) — jumlah pohon muda yang ditanam,
##   times_spotted (int) — berapa kali pemain terlihat patroli,
##   fails (int) — berapa kali pemain gagal (termasuk gagal boss),
##   evidence_found (int) — jumlah bukti/kamera yang ditemukan,
##   play_seconds (float) — lama bermain sejak "Mulai".
var run_stats: Dictionary = _default_run_stats()
## Checkpoint objektif bukti/kamera dipertahankan saat retry (Prompt 21, D-019).
var checkpoint_enabled: bool = true
## Daftar id objektif yang dianggap bertipe bukti/kamera.
var checkpoint_objective_ids: Array = DEFAULT_CHECKPOINT_OBJECTIVE_IDS.duplicate()

## Inventory GLoot pemain (dibuat di `_ready`). Diganti dari `seed_count` stub
## Prompt 06 — jumlah `bibit` kini dibaca dari sini.
var inventory: Inventory = null
## Kapasitas inventory (jumlah baris/item stack); dari `data/balance.json`.
var inventory_capacity: int = DEFAULT_INVENTORY_CAPACITY
## Nominal upah pagi; dari `data/balance.json` (tombol uji `grant_wage`).
var wage_amount: int = DEFAULT_WAGE

## Senter & baterai (equipment permanen; GDD §4.2). Daya `flashlight_charge`
## terkuras saat `flashlight_on`; baterai memulihkan `battery_restore` saat isi
## ulang tuntas (`flashlight_recharge_duration` detik tahan aksi `use_item`).
var flashlight_on: bool = false
var flashlight_charge: float = 0.0
var flashlight_charge_max: float = DEFAULT_FLASHLIGHT_CHARGE_MAX
var flashlight_drain_per_sec: float = DEFAULT_FLASHLIGHT_DRAIN_PER_SEC
var battery_restore: float = DEFAULT_BATTERY_RESTORE
var flashlight_recharge_duration: float = DEFAULT_FLASHLIGHT_RECHARGE_DURATION
## Urutan slot hotbar HUD (id prototipe, maks 6); dapat diubah di inventory.
var hotbar_order: Array[String] = []
## Bentuk pemakaian tiap prototipe (id -> nilai `use` di `data/items/items.json`).
## Dipakai `use_item()` & UI inventory/hotbar untuk menampilkan tombol "Pakai"
## pada semua item yang berfungsi (permintaan user 2026-12-08).
var _item_uses: Dictionary = {}

## Kericuhan pemain 0..`recklessness_max` (Prompt 11; GDD §2.2 pilar 4, §4.2).
## Naik dari suara (terutama mencabut tanpa jongkok) dan bibit terinjak; turun
## pelan saat tenang. Penjaga hutan membaca nilai ini untuk fase tanda/serang.
var recklessness: int = 0
var recklessness_max: int = DEFAULT_RECKLESSNESS_MAX
var guardian_sign_threshold: int = DEFAULT_GUARDIAN_SIGN_THRESHOLD
var guardian_attack_threshold: int = DEFAULT_GUARDIAN_ATTACK_THRESHOLD
var recklessness_noise_gain: int = DEFAULT_RECKLESSNESS_NOISE_GAIN
var recklessness_noise_sprint_gain: int = DEFAULT_RECKLESSNESS_NOISE_SPRINT_GAIN
var recklessness_trample_gain: int = DEFAULT_RECKLESSNESS_TRAMPLE_GAIN
var recklessness_calm_delay: float = DEFAULT_RECKLESSNESS_CALM_DELAY
var recklessness_decay_per_sec: float = DEFAULT_RECKLESSNESS_DECAY_PER_SEC

## Timer tanpa kenaikan (untuk menunda peluruhan) dan akumulator pecahan
## peluruhan agar `recklessness` (int) tetap turun halus.
var _calm_timer: float = 0.0
var _decay_accum: float = 0.0
## True saat dialog aktif; gameplay (termasuk peluruhan) dibekukan (D-017).
var _dialog_active: bool = false

## Kelaparan & stamina (mekanik survival di level hutan). Aktif hanya saat
## `survival_enabled` true, diatur node `SurvivalNeeds` yang ada di lvl_1/2/3.
## `hunger` naik terus seiring waktu; bila mencapai `hunger_starving_threshold`
## pemain "kelaparan": stamina tidak mengisi, HP turun perlahan, gerak melambat.
var survival_enabled: bool = false
var hunger: float = 0.0
var hunger_max: float = DEFAULT_HUNGER_MAX
var stamina: float = DEFAULT_STAMINA_MAX
var stamina_max: float = DEFAULT_STAMINA_MAX
## True saat stamina menyentuh 0; sprint diblokir sampai stamina pulih kembali
## ke `stamina_sprint_resume` (default 40).
var sprint_locked: bool = false
var hunger_per_sec: float = DEFAULT_HUNGER_PER_SEC
var hunger_starving_threshold: float = DEFAULT_HUNGER_STARVING_THRESHOLD
var hunger_hp_per_sec: float = DEFAULT_HUNGER_HP_PER_SEC
var hunger_speed_multiplier: float = DEFAULT_HUNGER_SPEED_MULTIPLIER
var supplies_hunger_restore: float = DEFAULT_SUPPLIES_HUNGER_RESTORE
var stamina_drain_per_sec: float = DEFAULT_STAMINA_DRAIN_PER_SEC
var stamina_regen_per_sec: float = DEFAULT_STAMINA_REGEN_PER_SEC
var stamina_sprint_resume: float = DEFAULT_STAMINA_SPRINT_RESUME
## Akumulator damage HP pecahan saat kelaparan (agar `hp` int turun bertahap).
var _hunger_damage_accum: float = 0.0

## Halusinasi (difficulty scaling seiring sanity turun). Saat sanity turun dari
## `start_sanity` menuju 0, intensitas naik 0..1 secara kontinu; musuh jadi lebih
## cepat & peka, area makin gelap, dan musuh ekstra muncul (dibatasi). Saat
## `sanity_zero_fails` false, sanity 0 **tidak** memicu gagal (mode brutal).
var hallucination_start_sanity: int = DEFAULT_HALLUCINATION_START_SANITY
var hallucination_sanity_zero_fails: bool = DEFAULT_HALLUCINATION_SANITY_ZERO_FAILS
var hallucination_enemy_speed_max: float = DEFAULT_HALLUCINATION_ENEMY_SPEED_MAX
var hallucination_enemy_hear_max: float = DEFAULT_HALLUCINATION_ENEMY_HEAR_MAX
var hallucination_darken_max: float = DEFAULT_HALLUCINATION_DARKEN_MAX
var hallucination_extra_enemies_max: int = DEFAULT_HALLUCINATION_EXTRA_ENEMIES_MAX
var hallucination_extra_spawn_intensity: float = DEFAULT_HALLUCINATION_EXTRA_SPAWN_INTENSITY
var hallucination_extra_spawn_distance: float = DEFAULT_HALLUCINATION_EXTRA_SPAWN_DISTANCE
var hallucination_spawn_check_interval: float = DEFAULT_HALLUCINATION_SPAWN_CHECK_INTERVAL

## Snapshot aman untuk aturan fail (D-012): currency + isi inventory yang
## tidak boleh hilang saat pemain gagal. Diambil saat shop ditutup dan saat
## fase MALAM dimulai.
var _safe_snapshot: Dictionary = {}

## State dunia per scene level (path scene -> { id node -> Dictionary state }).
## Diisi objek yang benar-benar berubah karena aksi pemain (sawit dicabut, bibit
## ditanam, kamera terpasang, bukti diambil, altar selesai). Dipakai SaveManager
## agar load di tengah level memulihkan objek dunia, bukan hanya stat global.
var world_state: Dictionary = {}
## Progres objektif per id level (id level -> { "counts": {...}, "complete": bool }).
var level_progress: Dictionary = {}
## True selama SaveManager memuat save. `level_objectives` membacanya untuk
## mencegah pemberian bibit / penghitungan ganda saat scene dimuat ulang.
var loading_save: bool = false


func _ready() -> void:
	_load_balance()
	sanity = sanity_max
	hp = hp_max
	_setup_inventory()
	SignalBus.noise_emitted.connect(_on_noise_emitted)
	SignalBus.sapling_trampled.connect(_on_sapling_trampled)
	SignalBus.dialog_started.connect(_on_dialog_started)
	SignalBus.dialog_ended.connect(_on_dialog_ended)
	SignalBus.player_spotted.connect(_on_player_spotted)


## Meluruhkan kericuhan saat pemain tenang (tidak menimbulkan suara/menginjak
## bibit selama `recklessness_calm_delay`). Dibekukan saat dialog aktif (D-017).
## Prompt 21: waktu bermain dihitung di sini (kecuali saat menu utama).
func _process(delta: float) -> void:
	_accumulate_play_time(delta)
	if _dialog_active:
		return
	_drain_flashlight(delta)
	_calm_timer += delta
	if _calm_timer < recklessness_calm_delay or recklessness <= 0:
		return
	_decay_accum += recklessness_decay_per_sec * delta
	while _decay_accum >= 1.0:
		_decay_accum -= 1.0
		add_recklessness(-1, "tenang")


## Mengubah fase hari. Memancarkan `SignalBus.phase_changed` **tepat sekali**
## per perpindahan: bila fase yang diminta sama dengan fase aktif, tidak ada
## sinyal yang dipancarkan. Saat masuk MALAM, `safe_snapshot()` dipanggil
## (dasar aturan fail, D-012).
func set_phase(p: Phase) -> void:
	if p == phase:
		return
	phase = p
	print("[GameState] set_phase -> %s" % get_phase_name(phase))
	if phase == Phase.MALAM:
		safe_snapshot()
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


# ---------------------------------------------------------------------------
# Kericuhan / penjaga hutan (Prompt 11; GDD §2.2 pilar 4, §4.2)
# ---------------------------------------------------------------------------

## Menambah/mengurangi `recklessness` lalu menjepitnya ke
## 0..`recklessness_max`. Kenaikan mereset timer tenang; `SignalBus.
## recklessness_changed` dipancarkan tepat sekali bila nilai benar-benar berubah.
func add_recklessness(amount: int, source: String = "") -> void:
	if amount == 0:
		return
	var previous: int = recklessness
	recklessness = clampi(recklessness + amount, 0, recklessness_max)
	if recklessness == previous:
		return
	if amount > 0:
		_calm_timer = 0.0
		_decay_accum = 0.0
	print("[GameState] recklessness %+d dari '%s' -> %d/%d" % [amount, source, recklessness, recklessness_max])
	SignalBus.recklessness_changed.emit(recklessness)


## Mengosongkan kericuhan (mis. saat stage diulang setelah gagal).
func reset_recklessness() -> void:
	recklessness = 0
	_calm_timer = 0.0
	_decay_accum = 0.0
	print("[GameState] reset_recklessness -> 0")
	SignalBus.recklessness_changed.emit(recklessness)


## Suara (mis. mencabut sawit) menaikkan kericuhan; mencabut sambil sprint tetap
## berisik, kali ini **lebih besar** (sprint tidak senyap — GDD §4.2).
func _on_noise_emitted(_position: Vector2, _radius: float) -> void:
	var gain: int = recklessness_noise_gain
	if _player_is_sprinting():
		gain = recklessness_noise_sprint_gain
	add_recklessness(gain, "noise")


## Menginjak bibit/pohon muda menaikkan kericuhan (GDD §4.2).
func _on_sapling_trampled(_position: Vector2) -> void:
	add_recklessness(recklessness_trample_gain, "bibit terinjak")


## True bila node Player di scene aktif sedang sprint. Dipakai untuk
## membedakan suara cabut sprint vs berjalan biasa tanpa mengubah `env_palm_oil`.
func _player_is_sprinting() -> bool:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	var player: Node = scene.find_child("Player", true, false)
	return player != null and player.get("is_sprinting") == true


## D-017: peluruhan kericuhan ikut dibekukan selama dialog aktif.
func _on_dialog_started() -> void:
	_dialog_active = true


func _on_dialog_ended() -> void:
	_dialog_active = false


# ---------------------------------------------------------------------------
# Statistik run & checkpoint objektif (Prompt 21)
# ---------------------------------------------------------------------------

## Menambah satu statistik run (dibuat bila belum ada). `amount` boleh pecahan.
func add_run_stat(key: String, amount: float = 1.0) -> void:
	run_stats[key] = float(run_stats.get(key, 0.0)) + amount


## Menghitung waktu bermain selama bukan di menu utama.
func _accumulate_play_time(delta: float) -> void:
	var scene: Node = get_tree().current_scene
	if scene != null and scene.scene_file_path.ends_with("ui_main_menu.tscn"):
		return
	run_stats["play_seconds"] = float(run_stats.get("play_seconds", 0.0)) + delta


## Pemain terlihat patroli -> `times_spotted` bertambah (Prompt 21).
func _on_player_spotted() -> void:
	add_run_stat("times_spotted", 1)


## Menyimpan id objektif bukti/kamera yang sudah selesai untuk `level_id`
## (dipakai saat retry; D-019).
func mark_objective_checkpoint(level_id: String, objective_id: String) -> void:
	if not checkpoint_enabled or level_id == "":
		return
	var data: Dictionary = get_meta(CHECKPOINT_META, {})
	var completed: Array = data.get(level_id, []) if data.get(level_id) is Array else []
	if completed.has(objective_id):
		return
	completed = completed.duplicate()
	completed.append(objective_id)
	data[level_id] = completed
	set_meta(CHECKPOINT_META, data)
	print("[GameState] checkpoint %s: %s selesai (total %d)" % [level_id, objective_id, completed.size()])


## Daftar id objektif bukti/kamera yang harus dipulihkan untuk `level_id`.
func get_checkpoint_objectives(level_id: String) -> Array:
	var data: Dictionary = get_meta(CHECKPOINT_META, {})
	var completed: Variant = data.get(level_id, [])
	return completed if completed is Array else []


## True bila id objektif termasuk kategori dipertahankan saat retry.
func is_checkpoint_objective(objective_id: String) -> bool:
	return checkpoint_objective_ids.has(objective_id)


## Menghapus seluruh checkpoint (dipakai saat game baru).
func clear_checkpoint() -> void:
	if has_meta(CHECKPOINT_META):
		remove_meta(CHECKPOINT_META)


## True bila kartu fakta indeks `index` sudah pernah ditampilkan pada run ini.
## Kunci memakai String agar tetap sama setelah save/load lewat JSON (kunci
## integer berubah menjadi String saat JSON diurai).
func is_fact_card_seen(index: int) -> bool:
	var seen: Dictionary = get_meta(&"fact_card_seen", {})
	return bool(seen.get(str(index), false))


## Menandai kartu fakta indeks `index` sudah ditampilkan.
func mark_fact_card_seen(index: int) -> void:
	var seen: Dictionary = get_meta(&"fact_card_seen", {})
	seen[str(index)] = true
	set_meta(&"fact_card_seen", seen)


# ---------------------------------------------------------------------------
# Inventory (GLoot)
# ---------------------------------------------------------------------------

## Menyiapkan node `Inventory` GLoot beserta batas kapasitasnya.
func _setup_inventory() -> void:
	if not ResourceLoader.exists(ITEMS_PROTOSET_PATH):
		push_error("[GameState] protoset tidak ditemukan: %s" % ITEMS_PROTOSET_PATH)
		return
	var protoset: JSON = load(ITEMS_PROTOSET_PATH) as JSON
	if protoset == null:
		push_error("[GameState] protoset bukan JSON resource: %s" % ITEMS_PROTOSET_PATH)
		return
	inventory = Inventory.new()
	inventory.name = "PlayerInventory"
	inventory.protoset = protoset
	_init_hotbar_order(protoset)
	_load_item_uses(protoset)
	var constraint: ItemCountConstraint = ItemCountConstraint.new()
	constraint.name = "CapacityConstraint"
	constraint.capacity = inventory_capacity
	inventory.add_child(constraint)
	add_child(inventory)
	inventory.item_added.connect(_on_inventory_item_added)
	inventory.item_removed.connect(_on_inventory_item_removed)
	print("[GameState] inventory siap (kapasitas %d)" % inventory_capacity)


## Mengisi urutan slot hotbar dari urutan prototipe di `data/items/items.json`
## (maks 6). Urutan boleh diubah pemain lewat layar inventory.
func _init_hotbar_order(protoset: JSON) -> void:
	hotbar_order.clear()
	var data: Variant = protoset.data
	if data is Dictionary:
		for id: String in (data as Dictionary).keys():
			if hotbar_order.size() >= HOTBAR_SLOT_COUNT:
				break
			hotbar_order.append(id)


## Mengisi peta bentuk pemakaian item dari field `use` di `data/items/items.json`.
func _load_item_uses(protoset: JSON) -> void:
	_item_uses.clear()
	var data: Variant = protoset.data
	if not (data is Dictionary):
		return
	for id: String in (data as Dictionary).keys():
		var entry: Variant = (data as Dictionary)[id]
		if entry is Dictionary and (entry as Dictionary).has("use"):
			var use_kind: String = String((entry as Dictionary)["use"]).strip_edges()
			if use_kind != "":
				_item_uses[id] = use_kind


## Bentuk pemakaian sebuah prototipe ("" bila item tidak punya aksi pakai).
func get_item_use(prototype_id: String) -> String:
	return String(_item_uses.get(prototype_id, ""))


## True bila item punya aksi pakai (dipakai UI untuk menampilkan tombol "Pakai").
func is_item_usable(prototype_id: String) -> bool:
	return get_item_use(prototype_id) != ""


## Memakai satu item berdasarkan bentuk pemakaiannya (`use` di items.json).
## Mengembalikan `{ "ok": bool, "message": String, "action": String }`.
## `action` diisi "tablet" bila pemanggil harus membuka layar monitor kamera.
## Semua item punya respons agar tombol "Pakai" selalu berfungsi
## (permintaan user 2026-12-08).
func use_item(prototype_id: String) -> Dictionary:
	if get_item_count(prototype_id) <= 0:
		return {"ok": false, "message": "Item tidak ada di inventory.", "action": ""}
	var use_kind: String = get_item_use(prototype_id)
	match use_kind:
		"medicine":
			if use_medicine():
				return {"ok": true, "message": "Obat dipakai.", "action": ""}
			return {"ok": false, "message": "Tidak bisa memakai obat.", "action": ""}
		"supplies":
			if use_supplies():
				return {"ok": true, "message": "Perbekalan dipakai.", "action": ""}
			return {"ok": false, "message": "Tidak bisa memakai perbekalan.", "action": ""}
		"battery":
			if not has_flashlight():
				return {"ok": false, "message": "Senter belum dimiliki.", "action": ""}
			if flashlight_charge >= flashlight_charge_max:
				return {"ok": false, "message": "Daya senter sudah penuh.", "action": ""}
			if use_battery():
				return {"ok": true, "message": "Baterai dipakai, daya senter terisi.", "action": ""}
			return {"ok": false, "message": "Tidak bisa memakai baterai.", "action": ""}
		"flashlight":
			if not has_flashlight():
				return {"ok": false, "message": "Senter belum dimiliki.", "action": ""}
			if not can_use_flashlight() and not flashlight_on:
				return {"ok": false, "message": "Daya senter habis; isi dengan baterai.", "action": ""}
			var on: bool = toggle_flashlight()
			return {"ok": true, "message": "Senter %s." % ("menyala" if on else "mati"), "action": ""}
		"tablet":
			# UI pemanggil yang membuka layar monitor (butuh host scene).
			return {"ok": true, "message": "", "action": "tablet"}
		"camera":
			# Pemasangan dilakukan lewat interaksi di tiang listrik, bukan dari sini.
			return {"ok": false, "message": "Dekati tiang listrik, lalu tekan E untuk memasang kamera.", "action": ""}
		"plant":
			return {"ok": false, "message": "Bibit: dekatkan ke titik tanam lalu tekan E.", "action": ""}
		"ritual":
			return {"ok": false, "message": "Sesajen: dipakai di ritual Level 3.", "action": ""}
		_:
			return {"ok": false, "message": "Item ini belum bisa dipakai.", "action": ""}


## Jumlah total satu prototipe, menjumlahkan seluruh stack (mis. "bibit").
func get_item_count(prototype_id: String) -> int:
	if inventory == null:
		return 0
	var total: int = 0
	for item: InventoryItem in inventory.get_items_with_prototype_id(prototype_id):
		total += item.get_stack_size()
	return total


## True bila masih ada ruang untuk menambah satu unit prototipe tersebut.
func can_add_item(prototype_id: String) -> bool:
	if inventory == null or not inventory.get_prototree().has_prototype(prototype_id):
		return false
	var probe: InventoryItem = inventory.create_item(prototype_id)
	if probe == null:
		return false
	return inventory.can_add_item(probe)


## Menambah `amount` unit prototipe ke inventory (menggabung stack bila ada).
## Mengembalikan false bila prototipe tidak dikenal, jumlah > max_stack, atau
## inventory penuh.
func add_item(prototype_id: String, amount: int = 1) -> bool:
	if inventory == null or amount <= 0:
		return false
	var item: InventoryItem = inventory.create_item(prototype_id)
	if item == null or item.get_prototype() == null:
		return false
	if not item.set_stack_size(amount):
		return false
	if not inventory.add_item_automerge(item):
		return false
	print("[GameState] add_item %s x%d -> total %d" % [prototype_id, amount, get_item_count(prototype_id)])
	return true


## Mengurangi `amount` unit prototipe dari inventory. Mengembalikan false bila
## persediaan kurang. Stack yang habis otomatis dilepas dari inventory.
func remove_item(prototype_id: String, amount: int = 1) -> bool:
	if inventory == null or amount <= 0:
		return false
	if get_item_count(prototype_id) < amount:
		return false
	var remaining: int = amount
	for item: InventoryItem in inventory.get_items_with_prototype_id(prototype_id):
		if remaining <= 0:
			break
		var take: int = mini(item.get_stack_size(), remaining)
		remaining -= take
		item.set_stack_size(item.get_stack_size() - take)
	print("[GameState] remove_item %s x%d -> total %d" % [prototype_id, amount, get_item_count(prototype_id)])
	return true


## True bila pemain masih memegang bibit.
func has_seed() -> bool:
	return get_item_count(ITEM_BIBIT) > 0


## Memakai satu bibit (saat menanam pohon). Mengembalikan false bila habis.
func consume_seed() -> bool:
	return remove_item(ITEM_BIBIT, 1)


func _on_inventory_item_added(_item: InventoryItem) -> void:
	inventory_changed.emit()


func _on_inventory_item_removed(_item: InventoryItem) -> void:
	inventory_changed.emit()


# ---------------------------------------------------------------------------
# Senter & baterai (equipment permanen; GDD §4.2)
# ---------------------------------------------------------------------------

## True bila pemain memegang item `senter` di inventory.
func has_flashlight() -> bool:
	return get_item_count(ITEM_FLASHLIGHT) > 0


## True bila senter benar-benar bisa menyala (punya senter & daya > 0).
func can_use_flashlight() -> bool:
	return has_flashlight() and flashlight_charge > 0.0


## Menyalakan/mematikan senter bila memungkinkan. Mengembalikan status akhir.
func toggle_flashlight() -> bool:
	if flashlight_on:
		flashlight_on = false
	elif can_use_flashlight():
		flashlight_on = true
	else:
		print("[GameState] toggle_flashlight: senter belum ada / daya habis")
	_flashlight_changed()
	return flashlight_on


## Mengisi ulang daya senter sebesar `amount` (dipakai isi ulang tuntas).
func recharge_flashlight(amount: float) -> void:
	flashlight_charge = clampf(flashlight_charge + amount, 0.0, flashlight_charge_max)
	_flashlight_changed()


## Mengisi penuh daya senter (dipakai jaring pengaman/reset).
func refill_flashlight() -> void:
	flashlight_charge = flashlight_charge_max
	_flashlight_changed()


## Mengosongkan daya & mematikan senter (dipakai saat run baru).
func clear_flashlight() -> void:
	flashlight_on = false
	flashlight_charge = 0.0
	_flashlight_changed()


## Memakai satu baterai untuk mengisi ulang daya (instan; dari layar inventory).
func use_battery() -> bool:
	if not has_flashlight() or flashlight_charge >= flashlight_charge_max:
		return false
	if get_item_count(ITEM_BATTERY) <= 0:
		return false
	if not remove_item(ITEM_BATTERY, 1):
		return false
	recharge_flashlight(battery_restore)
	print("[GameState] use_battery -> daya %.0f/%.0f" % [flashlight_charge, flashlight_charge_max])
	return true


## True bila masih bisa mengisi ulang (punya senter, ada baterai, daya belum penuh).
func can_recharge_battery() -> bool:
	return has_flashlight() and get_item_count(ITEM_BATTERY) > 0 and flashlight_charge < flashlight_charge_max


## Menguras daya senter saat menyala; otomatis mati bila daya habis.
func _drain_flashlight(delta: float) -> void:
	if not flashlight_on:
		return
	flashlight_charge = maxf(flashlight_charge - flashlight_drain_per_sec * delta, 0.0)
	if flashlight_charge <= 0.0:
		flashlight_on = false
		print("[GameState] senter mati: daya habis")
	_flashlight_changed()


func _flashlight_changed() -> void:
	flashlight_changed.emit(flashlight_on, flashlight_charge, flashlight_charge_max)


# ---------------------------------------------------------------------------
# Hotbar (6 slot; urutan dapat diatur di layar inventory)
# ---------------------------------------------------------------------------

## Jumlah slot hotbar HUD.
const HOTBAR_SLOT_COUNT: int = 6


## Daftar id prototipe per slot hotbar (maks 6); slot kosong = "".
func get_hotbar_slots() -> Array[String]:
	var slots: Array[String] = []
	for i: int in HOTBAR_SLOT_COUNT:
		slots.append(hotbar_order[i] if i < hotbar_order.size() else "")
	return slots


## Menggeser satu slot hotbar searah (`direction` -1 naik / +1 turun).
func move_hotbar_slot(index: int, direction: int) -> bool:
	var j: int = index + direction
	if index < 0 or index >= hotbar_order.size() or j < 0 or j >= hotbar_order.size():
		return false
	var tmp: String = hotbar_order[index]
	hotbar_order[index] = hotbar_order[j]
	hotbar_order[j] = tmp
	hotbar_changed.emit()
	return true


# ---------------------------------------------------------------------------
# Currency & upah (GDD §4.1, §4.2)
# ---------------------------------------------------------------------------

## Menambah uang pemain dan memancarkan `currency_changed`.
func add_currency(amount: int, source: String = "add_currency") -> void:
	if amount == 0:
		return
	currency += amount
	print("[GameState] add_currency(%d) -> %d" % [amount, currency])
	_log_currency_change(amount, source)
	currency_changed.emit(currency)


## Mengurangi uang bila cukup. Mengembalikan false (tanpa mengubah apa pun)
## bila uang kurang.
func spend_currency(amount: int, source: String = "spend_currency") -> bool:
	if amount < 0 or currency < amount:
		return false
	currency -= amount
	print("[GameState] spend_currency(%d) -> %d" % [amount, currency])
	_log_currency_change(-amount, source)
	currency_changed.emit(currency)
	return true


## Mencatat perubahan `currency` ke console — **hanya build debug** (Prompt 16b
## Bagian G: diagnostik urutan upah/uang). Tidak berjalan di build rilis.
func _log_currency_change(delta: int, source: String) -> void:
	if not OS.is_debug_build():
		return
	var sign_text: String = ("+" if delta >= 0 else "") + str(delta)
	print("[CURRENCY] %s → %d | source=%s" % [sign_text, currency, source])


## Upah pagi dari NPC (GDD §4.1). `amount < 0` memakai nominal dari
## `data/balance.json`. Dipanggil dari dialog/trigger pagi (Prompt 10); tombol
## uji di ui_shop memakai fungsi yang sama.
func grant_wage(amount: int = -1) -> void:
	var value: int = wage_amount if amount < 0 else amount
	print("[GameState] grant_wage(%d)" % value)
	add_currency(value, "wage")


# ---------------------------------------------------------------------------
# Sanity & HP (GDD §4.2, Prompt 08)
# ---------------------------------------------------------------------------

## Mengurangi sanity `amount` (mis. terlihat musuh, terkena serangan; Prompt 09)
## dan menjepitnya ke 0..`sanity_max`. `source` hanya untuk log/debug.
func apply_sanity_damage(amount: int, source: String = "") -> void:
	if amount <= 0:
		return
	sanity = clampi(sanity - amount, 0, sanity_max)
	print("[GameState] apply_sanity_damage(%d) dari '%s' -> sanity %d/%d" % [amount, source, sanity, sanity_max])
	_emit_stats_changed()


## Mengurangi HP `amount` dan menjepitnya ke 0..`hp_max`. `source` untuk log.
func apply_hp_damage(amount: int, source: String = "") -> void:
	if amount <= 0:
		return
	hp = clampi(hp - amount, 0, hp_max)
	print("[GameState] apply_hp_damage(%d) dari '%s' -> hp %d/%d" % [amount, source, hp, hp_max])
	_emit_stats_changed()


## Memulihkan sanity **dan** HP sebesar `amount` (dipakai obat, GDD §4.2).
func heal(amount: int) -> void:
	if amount <= 0:
		return
	sanity = clampi(sanity + amount, 0, sanity_max)
	hp = clampi(hp + amount, 0, hp_max)
	print("[GameState] heal(%d) -> sanity %d/%d, hp %d/%d" % [amount, sanity, sanity_max, hp, hp_max])
	_emit_stats_changed()


## Mengembalikan sanity & HP ke nilai maksimum (dipakai saat gagal/istirahat).
func restore_stats_full() -> void:
	sanity = sanity_max
	hp = hp_max
	print("[GameState] restore_stats_full -> sanity %d, hp %d" % [sanity, hp])
	_emit_stats_changed()


## Memakai satu item `obat` dari inventory untuk memulihkan sanity (tombol
## `use_medicine`). Mengembalikan false bila tidak ada obat.
func use_medicine() -> bool:
	if get_item_count(ITEM_MEDICINE) <= 0:
		print("[GameState] use_medicine: tidak ada obat")
		return false
	if not remove_item(ITEM_MEDICINE, 1):
		return false
	print("[GameState] use_medicine: obat dipakai")
	heal(medicine_restore)
	return true


## Memakai satu `perbekalan` untuk memulihkan **sanity** saja (Prompt 18;
## aksi input `use_supplies`). Mengembalikan false bila tidak ada perbekalan.
func use_supplies() -> bool:
	if get_item_count(ITEM_SUPPLIES) <= 0:
		print("[GameState] use_supplies: tidak ada perbekalan")
		return false
	if not remove_item(ITEM_SUPPLIES, 1):
		return false
	sanity = clampi(sanity + supplies_sanity_restore, 0, sanity_max)
	# Makan: perbekalan juga menurunkan kelaparan (mekanik survival level).
	hunger = clampf(hunger - supplies_hunger_restore, 0.0, hunger_max)
	print("[GameState] use_supplies: perbekalan dipakai -> sanity %d/%d, kelaparan %d/%d" % [
		sanity, sanity_max, int(round(hunger)), int(round(hunger_max))
	])
	_emit_stats_changed()
	return true


## Jaring pengaman ritual Level 3 (Prompt 18): bila pemain tiba di altar tanpa
## sesajen ultra pro max (item ritual yang sekarang dipakai), beri 1 gratis agar
## stage tidak pernah buntu. Dikendalikan `data/balance.json` bagian
## `boss.free_sesajen_if_missing` (default true).
## Mengembalikan true bila sesajen pro max diberikan.
func ensure_ritual_supply() -> bool:
	if not free_sesajen_if_missing:
		return false
	if get_item_count(ITEM_SESAJEN_PRO_MAX) > 0:
		return false
	if not add_item(ITEM_SESAJEN_PRO_MAX, 1):
		push_warning("[GameState] jaring pengaman sesajen pro max gagal (inventory penuh?)")
		return false
	print("[GameState] jaring pengaman: sesajen ultra pro max gratis diberikan karena pemain tidak punya")
	return true


## Mengosongkan Forest Health untuk pengulangan level setelah gagal (Prompt 08).
## Progres di dalam level sendiri ter-reset karena scene dimuat ulang.
func reset_level_progress() -> void:
	forest_health = 0
	reset_recklessness()
	print("[GameState] reset_level_progress -> forest_health 0")
	SignalBus.forest_health_changed.emit(forest_health)


# ---------------------------------------------------------------------------
# Kelaparan & stamina (mekanik survival level hutan)
# ---------------------------------------------------------------------------

## True bila pemain sudah "kelaparan" (hunger mencapai ambang).
func is_starving() -> bool:
	return hunger >= hunger_starving_threshold


## True bila pemain boleh berlari sekarang. Di luar level (mekanik survival
## nonaktif) selalu boleh. Di level: tidak boleh saat stamina habis (terkunci)
## atau stamina 0; otomatis aktif kembali saat stamina pulih ke ambang.
func can_sprint() -> bool:
	if not survival_enabled:
		return true
	return not sprint_locked and stamina > 0.0


## Memperbarui kelaparan & stamina satu frame. `sprinting` = pemain sedang
## berlari. Kelaparan naik terus seiring waktu; stamina terkuras saat lari dan
## mengisi saat tidak lari **kecuali** saat kelaparan. Saat kelaparan, HP turun
## perlahan. Dipanggil node `SurvivalNeeds` di lvl_1/2/3.
func tick_survival(delta: float, sprinting: bool) -> void:
	if not survival_enabled:
		return
	hunger = clampf(hunger + hunger_per_sec * delta, 0.0, hunger_max)
	var starving: bool = is_starving()
	if sprinting:
		stamina = maxf(stamina - stamina_drain_per_sec * delta, 0.0)
	elif not starving:
		stamina = minf(stamina + stamina_regen_per_sec * delta, stamina_max)
	if stamina <= 0.0:
		if not sprint_locked:
			sprint_locked = true
			print("[GameState] stamina habis -> sprint terkunci sampai stamina >= %.0f" % stamina_sprint_resume)
	elif sprint_locked and stamina >= stamina_sprint_resume:
		sprint_locked = false
		print("[GameState] stamina pulih -> sprint aktif kembali")
	if starving:
		_hunger_damage_accum += hunger_hp_per_sec * delta
		while _hunger_damage_accum >= 1.0:
			_hunger_damage_accum -= 1.0
			apply_hp_damage(1, "kelaparan")
	else:
		_hunger_damage_accum = 0.0


## Mengembalikan kelaparan & stamina ke kondisi awal level baru (hunger 0,
## stamina penuh, sprint tidak terkunci). Dipanggil `SurvivalNeeds` saat masuk
## level (kecuali sedang memuat save) dan `reset_new_game()`.
func reset_survival() -> void:
	hunger = 0.0
	stamina = stamina_max
	sprint_locked = false
	_hunger_damage_accum = 0.0
	print("[GameState] reset_survival -> hunger 0, stamina %.0f" % stamina)


## Menyegarkan `survival_enabled` dari ada/tidaknya node `SurvivalNeeds` di
## dalam scene aktif (grup `survival_needs`). Dipanggil deferred oleh node itu
## saat keluar dari tree agar transisi antar-level tidak bergantung urutan
## `_exit_tree`/`_ready`.
func refresh_survival_active() -> void:
	survival_enabled = get_tree().get_nodes_in_group("survival_needs").size() > 0


# ---------------------------------------------------------------------------
# Halusinasi (difficulty scaling seiring sanity turun)
# ---------------------------------------------------------------------------

## Intensitas halusinasi 0..1 berdasarkan sanity saat ini. 0 saat sanity >=
## `start_sanity` (default 75), naik kontinu sampai 1 saat sanity 0.
func get_hallucination_intensity() -> float:
	if hallucination_start_sanity <= 0:
		return 0.0
	var ratio: float = float(hallucination_start_sanity - sanity) / float(hallucination_start_sanity)
	return clampf(ratio, 0.0, 1.0)


## Pengali kecepatan musuh (patroli & hantu) akibat halusinasi: 1.0 saat normal,
## naik sampai `hallucination_enemy_speed_max` saat sanity 0.
func hallucination_enemy_speed_multiplier() -> float:
	return lerpf(1.0, hallucination_enemy_speed_max, get_hallucination_intensity())


## Pengali jangkauan dengar musuh akibat halusinasi: 1.0 saat normal, naik
## sampai `hallucination_enemy_hear_max` saat sanity 0.
func hallucination_enemy_hear_multiplier() -> float:
	return lerpf(1.0, hallucination_enemy_hear_max, get_hallucination_intensity())


## Besar penggelapan tambahan (0..`hallucination_darken_max`) akibat halusinasi.
## Dibaca `env_darkness` untuk menggandakan warna modulate fase (tidak hitam).
func hallucination_darken_amount() -> float:
	return hallucination_darken_max * get_hallucination_intensity()


# ---------------------------------------------------------------------------
# New game (BUG-011, Prompt 18)
# ---------------------------------------------------------------------------

## Nilai awal `run_stats` (dipakai `reset_new_game()`; Prompt 21 memperluas).
func _default_run_stats() -> Dictionary:
	return {
		"cameras_placed": 0,
		"palms_removed": 0,
		"saplings_planted": 0,
		"times_spotted": 0,
		"fails": 0,
		"evidence_found": 0,
		"play_seconds": 0.0,
	}


## Mengembalikan **seluruh** state run ke kondisi permainan baru (BUG-011).
## Dipanggil tombol "Mulai" di menu utama. Tidak menyentuh parameter balancing.
func reset_new_game() -> void:
	currency = 0
	forest_health = 0
	phase = Phase.SIANG
	current_level = 0
	player_name = DEFAULT_PLAYER_NAME
	retry_level_path = ""
	sanity = sanity_max
	hp = hp_max
	run_stats = _default_run_stats()
	_safe_snapshot.clear()
	reset_recklessness()
	reset_survival()
	survival_enabled = false
	clear_flashlight()
	if inventory != null:
		inventory.clear()
	clear_world_state()
	loading_save = false
	for key: StringName in RUN_META_KEYS:
		if has_meta(key):
			remove_meta(key)
	print("[GameState] reset_new_game -> state bersih (currency 0, inventory kosong, fase SIANG)")
	currency_changed.emit(currency)
	inventory_changed.emit()
	SignalBus.forest_health_changed.emit(forest_health)
	SignalBus.phase_changed.emit(phase)
	_emit_stats_changed()


## Menyimpan path scene level yang harus diulang setelah gagal (fail_handler).
func set_retry_level_path(path: String) -> void:
	retry_level_path = path


## Path scene level yang harus diulang; "" bila tidak ada.
func get_retry_level_path() -> String:
	return retry_level_path


# ---------------------------------------------------------------------------
# Nama pemain (Prompt 25)
# ---------------------------------------------------------------------------

## Membersihkan nama pemain. Mengembalikan "" bila nama tidak valid (kosong
## atau hanya simbol), sehingga pemanggil bisa menampilkan pesan galat.
## Aturan: buang spasi tepi & karakter kontrol, buang `< > { }` (penanda
## dialog), rapatkan spasi ganda, batasi `PLAYER_NAME_MAX_LENGTH` karakter,
## dan wajib mengandung minimal satu huruf atau angka.
func sanitize_player_name(raw: String) -> String:
	var filtered: String = ""
	var text: String = raw.strip_edges()
	for i: int in text.length():
		var code: int = text.unicode_at(i)
		if code < 0x20 or code == 0x7F:
			continue
		var character: String = char(code)
		if character in ["<", ">", "{", "}"]:
			continue
		filtered += character
	filtered = filtered.strip_edges()
	while filtered.contains("  "):
		filtered = filtered.replace("  ", " ")
	if filtered.length() > PLAYER_NAME_MAX_LENGTH:
		filtered = filtered.substr(0, PLAYER_NAME_MAX_LENGTH).strip_edges()
	if filtered.is_empty():
		return ""
	var letter_number: RegEx = RegEx.new()
	if letter_number.compile("[\\p{L}\\p{N}]") != OK:
		return filtered
	if letter_number.search(filtered) == null:
		return ""
	return filtered


## Menyimpan nama pemain yang sudah dibersihkan; nama tidak valid -> default.
func set_player_name(value: String) -> void:
	var cleaned: String = sanitize_player_name(value)
	player_name = cleaned if not cleaned.is_empty() else DEFAULT_PLAYER_NAME
	print("[GameState] player_name -> '%s'" % player_name)


## Membuka popup input nama di tengah layar dan menunggu pemain menekan
## "Lanjut". Dipanggil dari dialog prolog lewat mutasi `do
## GameState.ask_player_name()` sehingga dialog berhenti sejenak di baris
## "..." sampai nama diisi. Bila scene popup hilang, pakai nama saat ini.
func ask_player_name() -> void:
	if _name_prompt_active:
		return
	if not ResourceLoader.exists(NAME_INPUT_SCENE_PATH):
		push_warning("[GameState] popup nama tidak ditemukan: %s" % NAME_INPUT_SCENE_PATH)
		return
	var packed: PackedScene = load(NAME_INPUT_SCENE_PATH) as PackedScene
	if packed == null:
		push_warning("[GameState] popup nama gagal dimuat: %s" % NAME_INPUT_SCENE_PATH)
		return
	_name_prompt_active = true
	var popup: CanvasLayer = packed.instantiate() as CanvasLayer
	# Ditambahkan ke root agar tampil di atas balon dialog (layer lebih tinggi).
	get_tree().root.add_child(popup)
	var chosen: String = await popup.submitted
	_name_prompt_active = false
	set_player_name(chosen)


func _emit_stats_changed() -> void:
	SignalBus.stats_changed.emit(sanity, hp)


# ---------------------------------------------------------------------------
# Snapshot aman (aturan fail, D-012)
# ---------------------------------------------------------------------------

## Menyimpan currency + isi inventory sebagai snapshot aman. Dipanggil saat shop
## ditutup (ui_shop) dan saat fase MALAM dimulai (`set_phase`).
func safe_snapshot() -> void:
	if inventory == null:
		return
	_safe_snapshot = {
		"currency": currency,
		"inventory": inventory.serialize(),
	}
	var item_summary: String = ""
	for item: InventoryItem in inventory.get_items():
		item_summary += "%s x%d " % [item.get_title(), item.get_stack_size()]
	print("[GameState] safe_snapshot -> currency=%d, items=[%s]" % [currency, item_summary.strip_edges()])


## Memulihkan currency + isi inventory dari snapshot terakhir (dasar aturan fail,
## D-012). Tidak melakukan apa-apa bila belum ada snapshot.
func restore_snapshot() -> void:
	if _safe_snapshot.is_empty():
		print("[GameState] restore_snapshot: belum ada snapshot")
		return
	var previous_currency: int = currency
	currency = int(_safe_snapshot.get("currency", currency))
	var data: Variant = _safe_snapshot.get("inventory", {})
	if inventory != null and data is Dictionary:
		inventory.deserialize(data)
	print("[GameState] restore_snapshot -> currency=%d, items=%d" % [currency, inventory.get_item_count() if inventory != null else 0])
	if currency != previous_currency:
		_log_currency_change(currency - previous_currency, "restore_snapshot")
	currency_changed.emit(currency)
	inventory_changed.emit()


## True bila sudah ada snapshot aman.
func has_safe_snapshot() -> bool:
	return not _safe_snapshot.is_empty()


# ---------------------------------------------------------------------------
# Simpan/Muat: state run & state dunia (Prompt 24)
# ---------------------------------------------------------------------------

## Path scene level yang sedang aktif (kunci `world_state`). "" bila tak ada.
func current_scene_path() -> String:
	var scene: Node = get_tree().current_scene if get_tree() != null else null
	if scene != null and scene.scene_file_path != "":
		return scene.scene_file_path
	return ""


## Id stabil sebuah node di dalam scene-nya (path relatif dari root scene).
## Node yang dibuat runtime dapat mengeset meta `persist_id` agar id-nya tetap
## mengikuti objek asal (mis. tanah bekas sawit memakai id sawitnya).
func persist_id(node: Node) -> String:
	if node == null:
		return ""
	if node.has_meta("persist_id"):
		return String(node.get_meta("persist_id"))
	var scene: Node = get_tree().current_scene if get_tree() != null else null
	if scene != null and (scene == node or scene.is_ancestor_of(node)):
		return String(scene.get_path_to(node))
	return String(node.name)


## State dunia tersimpan untuk satu objek (kosong bila belum ada).
func get_world_state(scene_key: String, id: String) -> Dictionary:
	if scene_key == "" or id == "":
		return {}
	var level: Variant = world_state.get(scene_key, null)
	if level is Dictionary:
		var state: Variant = (level as Dictionary).get(id, null)
		if state is Dictionary:
			return state
	return {}


## Menyimpan state dunia satu objek (menyalin `state` agar tidak ikut berubah).
func set_world_state(scene_key: String, id: String, state: Dictionary) -> void:
	if scene_key == "" or id == "":
		return
	var level: Variant = world_state.get(scene_key, null)
	if not (level is Dictionary):
		level = {}
		world_state[scene_key] = level
	(level as Dictionary)[id] = state.duplicate(true)


## Menghapus state dunia satu objek (mis. bila objek kembali ke kondisi awal).
func clear_world_state_entry(scene_key: String, id: String) -> void:
	if scene_key == "" or id == "":
		return
	var level: Variant = world_state.get(scene_key, null)
	if level is Dictionary:
		(level as Dictionary).erase(id)


## Progres objektif tersimpan untuk satu id level (kosong bila belum ada).
func get_level_progress(level_id: String) -> Dictionary:
	if level_id == "":
		return {}
	var data: Variant = level_progress.get(level_id, null)
	return data if data is Dictionary else {}


## Menyimpan progres objektif satu level.
func set_level_progress(level_id: String, counts: Dictionary, complete: bool) -> void:
	if level_id == "":
		return
	level_progress[level_id] = {"counts": counts.duplicate(true), "complete": complete}


## Menghapus seluruh state dunia & progres level (dipakai saat game baru).
func clear_world_state() -> void:
	world_state.clear()
	level_progress.clear()


## Mengemas seluruh state run (lintas scene) untuk disimpan SaveManager.
func serialize_run() -> Dictionary:
	var meta: Dictionary = {}
	for key: StringName in RUN_META_KEYS:
		if has_meta(key):
			meta[String(key)] = get_meta(key)
	return {
		"currency": currency,
		"player_name": player_name,
		"forest_health": forest_health,
		"phase": int(phase),
		"current_level": current_level,
		"retry_level_path": retry_level_path,
		"sanity": sanity,
		"hp": hp,
		"run_stats": run_stats.duplicate(true),
		"flashlight_on": flashlight_on,
		"flashlight_charge": flashlight_charge,
		"recklessness": recklessness,
		"hunger": hunger,
		"stamina": stamina,
		"sprint_locked": sprint_locked,
		"hotbar_order": hotbar_order.duplicate(),
		"meta": meta,
		"inventory": inventory.serialize() if inventory != null else {},
		"safe_snapshot": _safe_snapshot.duplicate(true),
	}


## Menerapkan state run dari save. Nilai langsung di-*set* (bukan ditambah)
## sehingga tidak ada duplikasi uang/item. Memancarkan sinyal UI terkait.
func apply_run(data: Dictionary) -> void:
	if data.is_empty():
		return
	currency = int(data.get("currency", currency))
	player_name = sanitize_player_name(String(data.get("player_name", player_name)))
	if player_name.is_empty():
		player_name = DEFAULT_PLAYER_NAME
	forest_health = clampi(int(data.get("forest_health", forest_health)), 0, FOREST_HEALTH_MAX)
	phase = clampi(int(data.get("phase", int(phase))), 0, Phase.size() - 1)
	current_level = int(data.get("current_level", current_level))
	retry_level_path = String(data.get("retry_level_path", ""))
	sanity = clampi(int(data.get("sanity", sanity)), 0, sanity_max)
	hp = clampi(int(data.get("hp", hp)), 0, hp_max)
	var stats: Variant = data.get("run_stats", null)
	if stats is Dictionary:
		run_stats = (stats as Dictionary).duplicate(true)
	flashlight_on = bool(data.get("flashlight_on", false))
	flashlight_charge = clampf(float(data.get("flashlight_charge", 0.0)), 0.0, flashlight_charge_max)
	recklessness = clampi(int(data.get("recklessness", 0)), 0, recklessness_max)
	hunger = clampf(float(data.get("hunger", 0.0)), 0.0, hunger_max)
	stamina = clampf(float(data.get("stamina", stamina_max)), 0.0, stamina_max)
	sprint_locked = bool(data.get("sprint_locked", false))
	_hunger_damage_accum = 0.0
	var hotbar: Variant = data.get("hotbar_order", null)
	if hotbar is Array:
		hotbar_order = []
		for entry: Variant in hotbar:
			hotbar_order.append(String(entry))
	for key: StringName in RUN_META_KEYS:
		if has_meta(key):
			remove_meta(key)
	var meta: Variant = data.get("meta", null)
	if meta is Dictionary:
		for key: Variant in (meta as Dictionary).keys():
			set_meta(StringName(String(key)), (meta as Dictionary)[key])
	var inv: Variant = data.get("inventory", null)
	if inventory != null and inv is Dictionary:
		inventory.deserialize(inv)
	var snapshot: Variant = data.get("safe_snapshot", null)
	_safe_snapshot = (snapshot as Dictionary).duplicate(true) if snapshot is Dictionary else {}
	_calm_timer = 0.0
	_decay_accum = 0.0
	print("[GameState] apply_run -> currency=%d, health=%d, fase=%s, items=%d" % [
		currency, forest_health, get_phase_name(phase),
		inventory.get_item_count() if inventory != null else 0
	])
	refresh_ui_signals()


## Memancarkan ulang sinyal UI dari nilai GameState saat ini. Dipakai setelah
## memuat save (HUD scene baru menyegarkan bar/angka) dan oleh `apply_run`.
func refresh_ui_signals() -> void:
	currency_changed.emit(currency)
	inventory_changed.emit()
	flashlight_changed.emit(flashlight_on, flashlight_charge, flashlight_charge_max)
	SignalBus.forest_health_changed.emit(forest_health)
	SignalBus.phase_changed.emit(phase)
	SignalBus.recklessness_changed.emit(recklessness)
	_emit_stats_changed()


# ---------------------------------------------------------------------------
# Keseimbangan (data/balance.json)
# ---------------------------------------------------------------------------

func _load_balance() -> void:
	inventory_capacity = DEFAULT_INVENTORY_CAPACITY
	wage_amount = DEFAULT_WAGE
	sanity_max = DEFAULT_SANITY_MAX
	hp_max = DEFAULT_HP_MAX
	medicine_restore = DEFAULT_MEDICINE_RESTORE
	debug_sanity_damage = DEFAULT_DEBUG_SANITY_DAMAGE
	supplies_sanity_restore = DEFAULT_SUPPLIES_SANITY_RESTORE
	hunger_max = DEFAULT_HUNGER_MAX
	hunger_per_sec = DEFAULT_HUNGER_PER_SEC
	hunger_starving_threshold = DEFAULT_HUNGER_STARVING_THRESHOLD
	hunger_hp_per_sec = DEFAULT_HUNGER_HP_PER_SEC
	hunger_speed_multiplier = DEFAULT_HUNGER_SPEED_MULTIPLIER
	supplies_hunger_restore = DEFAULT_SUPPLIES_HUNGER_RESTORE
	stamina_max = DEFAULT_STAMINA_MAX
	stamina_drain_per_sec = DEFAULT_STAMINA_DRAIN_PER_SEC
	stamina_regen_per_sec = DEFAULT_STAMINA_REGEN_PER_SEC
	stamina_sprint_resume = DEFAULT_STAMINA_SPRINT_RESUME
	hallucination_start_sanity = DEFAULT_HALLUCINATION_START_SANITY
	hallucination_sanity_zero_fails = DEFAULT_HALLUCINATION_SANITY_ZERO_FAILS
	hallucination_enemy_speed_max = DEFAULT_HALLUCINATION_ENEMY_SPEED_MAX
	hallucination_enemy_hear_max = DEFAULT_HALLUCINATION_ENEMY_HEAR_MAX
	hallucination_darken_max = DEFAULT_HALLUCINATION_DARKEN_MAX
	hallucination_extra_enemies_max = DEFAULT_HALLUCINATION_EXTRA_ENEMIES_MAX
	hallucination_extra_spawn_intensity = DEFAULT_HALLUCINATION_EXTRA_SPAWN_INTENSITY
	hallucination_extra_spawn_distance = DEFAULT_HALLUCINATION_EXTRA_SPAWN_DISTANCE
	hallucination_spawn_check_interval = DEFAULT_HALLUCINATION_SPAWN_CHECK_INTERVAL
	flashlight_charge_max = DEFAULT_FLASHLIGHT_CHARGE_MAX
	flashlight_drain_per_sec = DEFAULT_FLASHLIGHT_DRAIN_PER_SEC
	battery_restore = DEFAULT_BATTERY_RESTORE
	flashlight_recharge_duration = DEFAULT_FLASHLIGHT_RECHARGE_DURATION
	free_sesajen_if_missing = true
	recklessness_max = DEFAULT_RECKLESSNESS_MAX
	guardian_sign_threshold = DEFAULT_GUARDIAN_SIGN_THRESHOLD
	guardian_attack_threshold = DEFAULT_GUARDIAN_ATTACK_THRESHOLD
	recklessness_noise_gain = DEFAULT_RECKLESSNESS_NOISE_GAIN
	recklessness_noise_sprint_gain = DEFAULT_RECKLESSNESS_NOISE_SPRINT_GAIN
	recklessness_trample_gain = DEFAULT_RECKLESSNESS_TRAMPLE_GAIN
	recklessness_calm_delay = DEFAULT_RECKLESSNESS_CALM_DELAY
	recklessness_decay_per_sec = DEFAULT_RECKLESSNESS_DECAY_PER_SEC
	checkpoint_enabled = true
	checkpoint_objective_ids = DEFAULT_CHECKPOINT_OBJECTIVE_IDS.duplicate()
	if not FileAccess.file_exists(BALANCE_PATH):
		push_warning("[GameState] %s tidak ditemukan; pakai nilai default" % BALANCE_PATH)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BALANCE_PATH))
	if not (parsed is Dictionary):
		push_warning("[GameState] gagal mengurai %s" % BALANCE_PATH)
		return
	var data: Dictionary = parsed
	var inv: Variant = data.get("inventory")
	if inv is Dictionary:
		if inv.has("capacity"):
			inventory_capacity = maxi(1, int(inv["capacity"]))
	var wage: Variant = data.get("wage")
	if wage is Dictionary and wage.has("amount"):
		wage_amount = int(wage["amount"])
	var flashlight: Variant = data.get("flashlight")
	if flashlight is Dictionary:
		if flashlight.has("charge_max"):
			flashlight_charge_max = maxf(1.0, float(flashlight["charge_max"]))
		if flashlight.has("drain_per_sec"):
			flashlight_drain_per_sec = maxf(0.0, float(flashlight["drain_per_sec"]))
		if flashlight.has("battery_restore"):
			battery_restore = maxf(1.0, float(flashlight["battery_restore"]))
		if flashlight.has("recharge_duration"):
			flashlight_recharge_duration = maxf(0.1, float(flashlight["recharge_duration"]))
	var stats: Variant = data.get("stats")
	if stats is Dictionary:
		if stats.has("sanity_max"):
			sanity_max = maxi(1, int(stats["sanity_max"]))
		if stats.has("hp_max"):
			hp_max = maxi(1, int(stats["hp_max"]))
		if stats.has("medicine_restore"):
			medicine_restore = maxi(1, int(stats["medicine_restore"]))
		if stats.has("debug_sanity_damage"):
			debug_sanity_damage = maxi(1, int(stats["debug_sanity_damage"]))
		if stats.has("supplies_sanity_restore"):
			supplies_sanity_restore = maxi(1, int(stats["supplies_sanity_restore"]))
	var survival: Variant = data.get("survival")
	if survival is Dictionary:
		if survival.has("hunger_max"):
			hunger_max = maxf(1.0, float(survival["hunger_max"]))
		if survival.has("hunger_per_sec"):
			hunger_per_sec = maxf(0.0, float(survival["hunger_per_sec"]))
		if survival.has("hunger_starving_threshold"):
			hunger_starving_threshold = clampf(
				float(survival["hunger_starving_threshold"]), 1.0, hunger_max)
		if survival.has("hunger_hp_per_sec"):
			hunger_hp_per_sec = maxf(0.0, float(survival["hunger_hp_per_sec"]))
		if survival.has("hunger_speed_multiplier"):
			hunger_speed_multiplier = clampf(float(survival["hunger_speed_multiplier"]), 0.05, 1.0)
		if survival.has("supplies_hunger_restore"):
			supplies_hunger_restore = maxf(0.0, float(survival["supplies_hunger_restore"]))
		if survival.has("stamina_max"):
			stamina_max = maxf(1.0, float(survival["stamina_max"]))
		if survival.has("stamina_drain_per_sec"):
			stamina_drain_per_sec = maxf(0.0, float(survival["stamina_drain_per_sec"]))
		if survival.has("stamina_regen_per_sec"):
			stamina_regen_per_sec = maxf(0.0, float(survival["stamina_regen_per_sec"]))
		if survival.has("stamina_sprint_resume"):
			stamina_sprint_resume = clampf(float(survival["stamina_sprint_resume"]), 0.0, stamina_max)
	var hallucination: Variant = data.get("hallucination")
	if hallucination is Dictionary:
		if hallucination.has("start_sanity"):
			hallucination_start_sanity = clampi(int(hallucination["start_sanity"]), 1, sanity_max)
		if hallucination.has("sanity_zero_fails"):
			hallucination_sanity_zero_fails = bool(hallucination["sanity_zero_fails"])
		if hallucination.has("enemy_speed_max"):
			hallucination_enemy_speed_max = maxf(1.0, float(hallucination["enemy_speed_max"]))
		if hallucination.has("enemy_hear_max"):
			hallucination_enemy_hear_max = maxf(1.0, float(hallucination["enemy_hear_max"]))
		if hallucination.has("darken_max"):
			hallucination_darken_max = clampf(float(hallucination["darken_max"]), 0.0, 0.95)
		if hallucination.has("extra_enemies_max"):
			hallucination_extra_enemies_max = maxi(0, int(hallucination["extra_enemies_max"]))
		if hallucination.has("extra_spawn_intensity"):
			hallucination_extra_spawn_intensity = clampf(float(hallucination["extra_spawn_intensity"]), 0.0, 1.0)
		if hallucination.has("extra_spawn_distance"):
			hallucination_extra_spawn_distance = maxf(0.0, float(hallucination["extra_spawn_distance"]))
		if hallucination.has("spawn_check_interval"):
			hallucination_spawn_check_interval = maxf(0.5, float(hallucination["spawn_check_interval"]))
	var checkpoint: Variant = data.get("checkpoint")
	if checkpoint is Dictionary:
		if checkpoint.has("enabled"):
			checkpoint_enabled = bool(checkpoint["enabled"])
		if checkpoint.get("objective_ids") is Array:
			checkpoint_objective_ids = (checkpoint["objective_ids"] as Array).duplicate()
	var boss: Variant = data.get("boss")
	if boss is Dictionary and boss.has("free_sesajen_if_missing"):
		free_sesajen_if_missing = bool(boss["free_sesajen_if_missing"])
	var guardian: Variant = data.get("guardian")
	if guardian is Dictionary:
		if guardian.has("recklessness_max"):
			recklessness_max = maxi(1, int(guardian["recklessness_max"]))
		if guardian.has("sign_threshold"):
			guardian_sign_threshold = maxi(0, int(guardian["sign_threshold"]))
		if guardian.has("attack_threshold"):
			guardian_attack_threshold = maxi(0, int(guardian["attack_threshold"]))
		if guardian.has("noise_gain"):
			recklessness_noise_gain = maxi(0, int(guardian["noise_gain"]))
		if guardian.has("noise_sprint_gain"):
			recklessness_noise_sprint_gain = maxi(0, int(guardian["noise_sprint_gain"]))
		if guardian.has("trample_gain"):
			recklessness_trample_gain = maxi(0, int(guardian["trample_gain"]))
		if guardian.has("calm_delay"):
			recklessness_calm_delay = maxf(0.0, float(guardian["calm_delay"]))
		if guardian.has("decay_per_sec"):
			recklessness_decay_per_sec = maxf(0.0, float(guardian["decay_per_sec"]))

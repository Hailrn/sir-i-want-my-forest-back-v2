# DOKUMENTASI LENGKAP — Sir I want my forest back

> Dokumen ini menjelaskan **setiap file, setiap folder, dan setiap bagian kode** di dalam
> proyek: kegunaannya, fitur yang dilayaninya, file lain yang bekerja sama dengannya, dan
> alasan mengapa dirancang demikian. Dokumen ini **tidak mengubah kode apa pun** — murni
> dokumentasi.
>
> Sumber kebenaran desain tetap `docs/GDD.md`; aturan kerja agent ada di `AGENTS.md`.
> Dokumen pelengkap lain: `docs/RINGKASAN_PROYEK.md` (ringkasan arsitektur), `PROGRESS.md`
> (status tiap prompt), `DECISIONS.md` (keputusan arsitektur D-0xx), `ASSETS.md` (daftar aset),
> `BUGS.md` (daftar bug), `OPEN_QUESTIONS.md` (pertanyaan terbuka).

---

## Daftar Isi

1. [Gambaran Umum Proyek](#1-gambaran-umum-proyek)
2. [Arsitektur Tingkat Tinggi](#2-arsitektur-tingkat-tinggi)
3. [Alur Permainan (Game Flow)](#3-alur-permainan-game-flow)
4. [Autoload (Lapisan Sistem)](#4-autoload-lapisan-sistem)
5. [File Konfigurasi & Root](#5-file-konfigurasi--root)
6. [Folder `scripts/` (63 skrip)](#6-folder-scripts-63-skrip)
7. [Folder `scenes/` (88 scene)](#7-folder-scenes-88-scene)
8. [Folder `data/`](#8-folder-data)
9. [Folder `assets/`](#9-folder-assets)
10. [Folder `addons/`](#10-folder-addons)
11. [Folder `docs/`](#11-folder-docs)
12. [Folder `prompts/`](#12-folder-prompts)
13. [Folder `qa_tmp/` dan `builds/`](#13-folder-qa_tmp-dan-builds)
14. [Peta Ketergantungan & Alur Data](#14-peta-ketergantungan--alur-data)
15. [Kesimpulan & Catatan](#15-kesimpulan--catatan)

---

## 1. Gambaran Umum Proyek

**Sir I want my forest back** adalah game **stealth-survival isometrik 2D** tentang **Disa**,
perempuan muda yang pulang kampung dan mendapati hutan masa kecilnya dibakar untuk dijadikan
kebun sawit ilegal yang dibekingi oknum aparat. Pemain menyelidiki secara diam-diam, mencabut
sawit, menanam kembali pohon asli (mekanik **Forest Health**), menghindari patroli dan penjaga
hutan (hantu) yang juga menyerang jika pemain ceroboh, lalu menghadapi makelar di Level 3
lewat ritual sesajen.

| Aspek | Nilai |
|---|---|
| Engine | **Godot 4.7.2 stable** (Flatpak `org.godotengine.Godot`, Fedora 44) |
| Bahasa skrip | **GDScript** dengan *static typing* |
| Renderer | **GL Compatibility** (`gl_compatibility`, D-018) |
| Resolusi | 1280×720, stretch `canvas_items` |
| Target platform | Windows 10/11 x86_64 + Linux x86_64 |
| Struktur cerita | Prolog + 3 level + epilog, ±25–30 menit |
| Bahasa konten | Indonesia (teks game), Inggris (kode/nama variabel/node) |
| Scene utama | `res://scenes/ui/ui_main_menu.tscn` |
| Addon | Dialogue Manager 4.2.0, GLoot 3.0.2 |
| Visual/audio | **Placeholder** (aset hand-drawn menyusul) |

Mekanik inti: gerak 8 arah isometrik, stealth (kerucut pandang + dengar), cabut/tanam sawit +
Forest Health, sanity/HP, inventory terbatas (GLoot), shop NPC, siklus siang/malam/pagi,
survival (kelaparan & stamina), kericuhan (recklessness) yang memicu penjaga hutan, sistem
halusinasi, dan boss ritual. Konten teks/dialog/fakta masih bertanda
`[PLACEHOLDER — Game Research]`.

### 1.1 Realita kapasitas

Proyek dikerjakan dengan waktu/tenaga terbatas (proyek akhir kuliah). Karena itu keputusan
teknis cenderung **hemat**: memakai `TileMapLayer` bawaan tanpa addon berat, stealth manual
(`Area2D` + `RayCast2D`), placeholder `ColorRect`+`Label`, serta data-driven JSON alih-alih
hardcode. Semua parameter keseimbangan ditaruh di `data/balance.json` supaya bisa disetel tanpa
menyentuh kode.

Supaya mudah ditelusuri, organisasi proyek mengikuti aturan `AGENTS.md`: file `snake_case`,
node `PascalCase`, prefix scene `ui_`, `lvl_`, `npc_`, `env_` (juga `enemy_`, `player`).

---

## 2. Arsitektur Tingkat Tinggi

### 2.1 Lapisan sistem

```
┌──────────────────────────────────────────────────────────────────────────┐
│ AUTOLOAD (hidup lintas scene — D-010)                                    │
│  GameState   state global: fase hari, inventory (GLoot), currency,       │
│              sanity/HP, Forest Health, recklessness, survival,           │
│              halusinasi, run_stats, checkpoint, world_state, snapshot     │
│  SignalBus   katalog sinyal global (tanpa logika)                        │
│  SceneManager pergantian scene + fade + penempatan spawn point            │
│  SaveManager simpan/muat 1 slot auto + 3 slot manual (JSON di user://)   │
│  DialogueManager  (addon) — mengeksekusi berkas .dialogue                 │
└──────────────────────────────────────────────────────────────────────────┘
        ▲ sinyal / panggilan          │ membaca data
        │                             ▼
┌──────────────────────────────────────────────────────────────────────────┐
│ GAMEPLAY                                                                  │
│  Player · Enemy (patroli, penjaga hutan) · Boss (makelar + hantu)         │
│  Environment (env_*) · Sistem (survival, halusinasi, ritual, forest)      │
│  Objective (level_objectives) · Fail (fail_handler) · Prolog              │
└──────────────────────────────────────────────────────────────────────────┘
        ▲ sinyal / panggilan          │ membaca data
        │                             ▼
┌──────────────────────────────────────────────────────────────────────────┐
│ UI (CanvasLayer)                                                          │
│  HUD · Inventory · Shop · MainMenu · Options · Pause · SaveMenu ·         │
│  DialogueBalloon · ConfirmPopup · Prolog · Epilog · FactCard · dll.       │
└──────────────────────────────────────────────────────────────────────────┘
        │ membaca parameter
        ▼
┌──────────────────────────────────────────────────────────────────────────┐
│ DATA (data-driven)                                                        │
│  balance.json · items.json · levels.json · guardians.json · tutorial.json │
│  facts/karhutla.json · dialog/*.dialogue · levels/*_objectives.json       │
└──────────────────────────────────────────────────────────────────────────┘
```

### 2.2 Prinsip arsitektur

1. **Autoload minimum (D-010).** Hanya `GameState`, `SignalBus`, `SceneManager`, `SaveManager`
   plus `DialogueManager` dari addon. Autoload baru butuh persetujuan user & dicatat di
   `DECISIONS.md`.
2. **Komunikasi lewat sinyal.** Modul tidak saling menemukan langsung bila bisa lewat
   `SignalBus` (mis. `noise_emitted`, `stats_changed`, `phase_changed`).
3. **Data-driven (D-011).** Angka keseimbangan, dialog, daftar item, tujuan level, kartu fakta
   semua di `data/`. Skrip tidak menyimpan angka balancing.
4. **Placeholder-friendly (D-008).** Sprite memakai slot `@export var texture: Texture2D`;
   default `ColorRect`+`Label`. Tidak ada path tekstur di-hardcode di logika, sehingga swap aset
   (`ASSETS.md`) tidak menyentuh logika.
5. **Player di-instantiate ulang tiap scene (AS-012)** tetapi state disimpan di `GameState`
   sehingga tidak hilang saat pindah level.
6. **Dialog membekukan gameplay (D-017).** Saat `dialog_started`, peluruhan kericuhan, spawn
   halusinasi, efek layar, dan input gerak dibekukan/disembunyikan agar tidak merusak narasi.

---

## 3. Alur Permainan (Game Flow)

```
ui_main_menu.tscn  (Mulai/Lanjutkan/Muat/Opsi/Keluar; latar = lvl_prolog di SubViewport)
        │ Mulai
        ▼
lvl_prolog.tscn ──► lvl_prolog2.tscn ──► lvl_village.tscn
   (prolog di bus)    (auto-walk Disa,      (hub desa: NPC, ibu,
                       dialog Ibu,           shop, misi, gerbang)
                       input nama)
        │
        ▼
lvl_pre_l1.tscn  (koridor hutan; sawit pertama, Rasman beri senter, gerbang)
        │
        ▼
lvl_1.tscn (LEVEL_1)  Level 1: objektif survei, cabut/ tanam, patroli, hantu
        │ selesai → pulang ke desa (pagi)
        ▼
lvl_village.tscn (upah + perbekalan) ──► lvl_2.tscn (LEVEL_2) ──► lvl_village ──► lvl_3.tscn (LEVEL_3)
        │                                                                           (boss ritual)
        ▼
lvl_epilog.tscn ──► ui_end_summary.tscn ──► ui_end_screen.tscn
                                  (jalur gagal boss: lvl_boss_defeat.tscn → ulang via desa)
```

Alur diorkestrasi oleh `SceneManager.change_scene()` (peta `data/levels.json`),
`level_objectives.gd` (progres tujuan), dialog `data/dialog/*.dialogue`, `fail_handler.gd`
(alur gagal → ulang), dan `SaveManager` (autosave tiap 300 dtk). Rincian tiap langkah ada di
bagian skrip & scene.

---

## 4. Autoload (Lapisan Sistem)

Keempat autoload dideklarasikan di `project.godot` bagian `[autoload]` dan aktif di seluruh
scene, ditambah `DialogueManager` dari addon.

### 4.1 `autoload/game_state.gd` — `GameState` (1478 baris)

**Fungsi/tujuan.** Menyimpan **seluruh state global lintas scene**: fase hari, inventory,
uang, sanity/HP, Forest Health, kericuhan, survival, halusinasi, statistik run, checkpoint,
state dunia, dan snapshot aman. Ini "otak" data permainan.

**Node induk.** `extends Node`.

**Fitur yang dilayani.** Hampir semua mekanik inti: fase hari, inventory/shop, sanity/HP,
Forest Health, kericuhan→penjaga hutan, survival (kelaparan/stamina), halusinasi, ritual boss,
save/load, statistik akhir run, nama pemain.

**Bagian-bagian penting.**

- **Enum & konstanta.** `enum Phase { SIANG, MALAM, PAGI }` (urutan dipakai `env_phase_trigger`
  via `@export_enum`). `FOREST_HEALTH_MAX = 100`. Path `ITEMS_PROTOSET_PATH`
  (`data/items/items.json`) & `BALANCE_PATH` (`data/balance.json`). Id prototipe: `bibit`,
  `obat`, `perbekalan`, `sesajen`, `senter`, `baterai`, `tablet`. Nama pemain default `"Disa"`
  (maks 20 karakter). Semua `DEFAULT_*` adalah nilai cadangan bila `balance.json` tidak lengkap.
- **Sinyal.** `inventory_changed`, `currency_changed(value)`, `flashlight_changed(on, charge,
  charge_max)`, `hotbar_changed`.
- **State utama.** `forest_health`, `currency`, `sanity`/`hp` (+maks, `medicine_restore`,
  `supplies_sanity_restore`, `free_sesajen_if_missing`), `phase`, `current_level`, `player_name`,
  `run_stats`, `checkpoint_enabled`/`checkpoint_objective_ids`, `inventory`+`inventory_capacity`,
  `wage_amount`, var senter, `hotbar_order`, `_item_uses`, var kericuhan, var survival, var
  halusinasi, `_safe_snapshot`, `world_state`, `level_progress`, `loading_save`.
- **`_ready()`** memuat balance, mengisi sanity/HP, menyiapkan inventory GLoot, menghubungkan
  sinyal noise/trample/dialog/player_spotted.
- **`_process(delta)`** menghitung waktu bermain, menguras daya senter, meluruhkan kericuhan saat
  tenang (dibekukan saat dialog — D-017).
- **Fase hari.** `set_phase()` (emit `phase_changed` sekali; masuk MALAM → `safe_snapshot()`),
  `get_phase_name()`.
- **Forest Health.** `add_forest_health()` (jepit 0–100 + emit).
- **Kericuhan.** `add_recklessness()`, `reset_recklessness()`, `_on_noise_emitted()` (sprint
  lebih berisik), `_on_sapling_trampled()`, `_player_is_sprinting()`.
- **Statistik & checkpoint.** `add_run_stat()`, `_accumulate_play_time()`, `_on_player_spotted()`,
  `mark_objective_checkpoint()`, `get_checkpoint_objectives()`, `is_checkpoint_objective()`,
  `clear_checkpoint()`, `is_fact_card_seen()`, `mark_fact_card_seen()`.
- **Inventory (GLoot).** `_setup_inventory()` (node `Inventory` runtime + `ItemCountConstraint`,
  D-010), `_init_hotbar_order()`, `_load_item_uses()`, `get_item_count()`, `can_add_item()`,
  `add_item()`, `remove_item()`, `has_seed()`, `consume_seed()`, `use_item()`
  (`{ok, message, action}`), `get_item_use()`, `is_item_usable()`.
- **Senter & baterai.** `has_flashlight()`, `can_use_flashlight()`, `toggle_flashlight()`,
  `recharge_flashlight()`, `refill_flashlight()`, `clear_flashlight()`, `use_battery()`,
  `can_recharge_battery()`, `_drain_flashlight()`.
- **Hotbar.** `HOTBAR_SLOT_COUNT = 6`, `get_hotbar_slots()`, `move_hotbar_slot()`.
- **Currency & upah.** `add_currency()`, `spend_currency()`, `_log_currency_change()` (hanya build
  debug — diagnostik Prompt 16b), `grant_wage()`.
- **Sanity & HP.** `apply_sanity_damage()`, `apply_hp_damage()`, `heal()`, `restore_stats_full()`,
  `use_medicine()`, `use_supplies()` (sanity + turunkan kelaparan), `ensure_ritual_supply()`
  (jaring pengaman sesajen Level 3), `reset_level_progress()`.
- **Survival.** `is_starving()`, `can_sprint()`, `tick_survival()`, `reset_survival()`,
  `refresh_survival_active()` (berbasis grup node `survival_needs`).
- **Halusinasi.** `get_hallucination_intensity()`, `hallucination_enemy_speed_multiplier()`,
  `hallucination_enemy_hear_multiplier()`, `hallucination_darken_amount()`.
- **New game.** `_default_run_stats()`, `reset_new_game()` (bersihkan seluruh state run; tombol
  "Mulai"), `set_retry_level_path()`/`get_retry_level_path()`.
- **Nama pemain.** `sanitize_player_name()` (buang karakter kontrol & `< > { }`, rapatkan spasi,
  batasi panjang, wajib ada huruf/angka), `set_player_name()`, `ask_player_name()` (popup
  `ui_name_input` di root, menunggu sinyal `submitted`).
- **Snapshot aman (D-012).** `safe_snapshot()`, `restore_snapshot()`, `has_safe_snapshot()`.
- **Simpan/muat state.** `current_scene_path()`, `persist_id()` (id stabil node; bisa diarahkan
  via meta `persist_id`), `get_world_state()`/`set_world_state()`/`clear_world_state_entry()`,
  `get_level_progress()`/`set_level_progress()`, `clear_world_state()`, `serialize_run()`,
  `apply_run()`, `refresh_ui_signals()`.
- **Balance.** `_load_balance()` membaca `balance.json` bagian `inventory`, `wage`, `flashlight`,
  `stats`, `survival`, `hallucination`, `checkpoint`, `boss`, `guardian` dengan fallback.

**Bekerja sama dengan.** `SignalBus` (sinyal), `SaveManager` (serialize/apply), `SceneManager`,
seluruh skrip gameplay (kericuhan, survival), UI (inventory/shop/HUD).

**Kenapa begitu.** State di satu tempat membuat pergantian scene tidak mereset permainan,
memudahkan save/load, dan menjaga angka balancing hanya di satu berkas data.

### 4.2 `autoload/signal_bus.gd` — `SignalBus` (107 baris)

**Fungsi/tujuan.** Katalog **sinyal global** tanpa logika. Semua pemancar/pendengar lintas skrip
bertemu di sini.

**Node induk.** `extends Node`. Setiap sinyal diberi `@warning_ignore("unused_signal")` karena
hanya dideklarasikan (dipancarkan/dihubungkan di skrip lain).

| Sinyal | Parameter | Pemancar utama | Pendengar utama |
|---|---|---|---|
| `dialog_started` / `dialog_ended` | — | `ui_dialogue_balloon` | `player`, `npc_dialog`, `GameState`, `SaveManager`, banyak UI |
| `phase_changed` | `phase:int` | `GameState.set_phase` | `ui_phase_overlay`, `env_darkness`, `env_lamp`, `enemy_patrol`, `audio_cue` |
| `noise_emitted` | `position, radius` | `player` (langkah), `env_palm_oil` (cabut) | `GameState`, `enemy_patrol` |
| `forest_health_changed` | `value:int` | `GameState` | `ui_forest_health_bar`, `forest_recovery`, `audio_cue` |
| `sapling_trampled` | `position` | `env_tree_sapling` | `GameState`, `audio_cue` |
| `player_spotted` | — | `enemy_patrol` | `GameState` (statistik) |
| `stats_changed` | `sanity, hp` | `GameState` | `ui_hud`, `fail_handler`, `player`, `audio_cue` |
| `level_objectives_complete` | — | `level_objectives` | `boss_encounter_director`, `audio_cue`, `objective_hint` |
| `recklessness_changed` | `value:int` | `GameState` | `enemy_guardian`, UI |
| `guardian_sign_phase` / `guardian_attack_phase` | — | `enemy_guardian` | audio/efek |
| `guardian_sign` | `position, variant_id` | `enemy_guardian` | `audio_cue` |
| `guardian_jumpscare` | — | `enemy_guardian` | `ui_hud` |
| `fact_card_requested` | `index:int` | `env_evidence` | `level_objectives`/UI kartu fakta |
| `item_feedback` | `message` | UI inventory/hotbar, `boss_encounter_director`, `sesajen_ram_site` | `ui_hud` (toast) |
| `ritual_completed` | — | `env_altar` / `sesajen_ram_site` | `boss_ghost_effects`, `audio_cue` |
| `boss_defeated` | — | `boss_makelar` | `fail_handler`, `boss_ghost_effects`, `boss_encounter_director`, `audio_cue` |
| `boss_player_defeated` | — | `boss_makelar` | `fail_handler`, `boss_ghost_effects` |
| `tutorial_event` | `hint_id` | `env_palm_oil`, `enemy_patrol`, `level_1_setup`, `npc_shop` | `ui_tutorial_hint` |
| `objective_progressed` | `objective_id, count, required` | `level_objectives` | `objective_hint` |
| `objective_completed` | `objective_label` | `level_objectives` | `ui_hud` (toast) |

**Kenapa begitu.** Sinyal global mengurangi ketergantungan antar-file; menambah pendengar baru
tidak perlu mengubah pemancar.

### 4.3 `autoload/scene_manager.gd` — `SceneManager` (237 baris)

**Fungsi/tujuan.** Mengatur **pergantian scene** dengan fade + penempatan pemain di spawn point,
serta aksi layar penuh (F11) global.

**Node induk.** `extends Node`.

**Bagian penting.**

- Konstanta `LEVELS_PATH` (`data/levels.json`), `DEFAULT_SPAWN_ID`, `SPAWN_GROUP`
  (`spawn_points`), `TRANSITION_WATCHDOG_SEC` (12 dtk). `@export` `fade_duration`/`fade_color`.
- **`_ready()`** memanggil `Settings.apply_all()`, `process_mode = ALWAYS` (F11 saat pause),
  memuat level, membuat overlay fade, menyiapkan watchdog.
- **`change_scene(path, spawn_id, fade_in)`** — fade hitam → `change_scene_to_file` → tunggu 2
  frame → pindahkan `Player` ke marker spawn → fade masuk. `fade_in=false` menahan layar hitam
  agar pemanggil (SaveManager) memulihkan posisi dulu.
- **`fade_in()`, `_start_watchdog()`, `_end_transition()`, `_on_watchdog_timeout()`** — pengaman
  transisi macet (perbaikan muat dari menu utama).
- **`_setup_fade_overlay()`** — `CanvasLayer` (layer 100) berisi `ColorRect` fade + `Label`
  "Memuat…".
- **`_place_player()`, `_find_player()`, `_find_spawn_point()`**, `get_level_path()`,
  `is_transitioning()`.

**Bekerja sama dengan.** `GameState`, `Settings`, semua scene level/UI, `SaveManager`.

**Kenapa begitu.** Autoload tetap hidup antar scene sehingga state tidak hilang; player
di-instantiate ulang tiap scene (AS-012) lalu dipindahkan ke spawn point lewat marker bergrup
`spawn_points`. Watchdog mencegah pemain "terjebak gagal memuat".

### 4.4 `autoload/save_manager.gd` — `SaveManager` (382 baris)

**Fungsi/tujuan.** Simpan/muat: **1 slot otomatis** (`auto`, ditimpa tiap 300 dtk) dan **3 slot
manual** (`slot1`..`slot3`), JSON di `user://saves/`.

**Node induk.** `extends Node`.

**Bagian penting.**

- Konstanta `AUTOSAVE_SLOT`, `MANUAL_SLOTS`, `ALL_SLOTS`, `SAVE_VERSION = 1`,
  `AUTOSAVE_INTERVAL = 300`, `SAVE_DIR`, `SAVABLE_SCENES` (level gameplay), `SCENE_LABELS`,
  `SHOP_NODE_NAME`.
- Sinyal `save_completed(slot_id, ok)`, `load_started(slot_id)`, `slots_changed`.
- **`_process()`** autosave: timer di-cap (tidak menumpuk) agar progres tidak hilang saat ditunda.
- **`can_save_now()`**, **`autosave_allowed()`** (tidak pause/dialog/toko/transisi).
- **`save_to_slot()`** → `_gather()` → `_write_slot()`. Hanya autosave yang mereset timernya.
- **`_gather()`** mengemas versi, timestamp, datetime, path+label scene, posisi pemain,
  `GameState.serialize_run()`, `world_state`, `level_progress`; `_capture_live_objects()` meminta
  state objek hidup (mis. Boss `save_state()`).
- **`load_from_slot()`** membaca slot, `loading_save = true`, `apply_run()`, pulihkan
  `world_state`/`level_progress`, `change_scene(..., fade_in=false)`, pulihkan fase & posisi
  (`_restore_player_position()` + `reset_smoothing()` kamera), lalu `fade_in()`.
- **Info slot.** `has_slot()`, `get_slot_info()`, `get_latest_slot()`, `delete_slot()`,
  `slot_display_name()`, `scene_label()`, `reset_autosave_timer()`.
- **Internal.** `_slot_path()`, `_ensure_dir()`, `_write_slot()` (tulis `.tmp` lalu rename —
  atomik), `_read_slot()` (validasi versi), `_shop_open()`.

**Bekerja sama dengan.** `GameState`, `SceneManager`, `ui_save_menu`, `ui_main_menu`,
`SignalBus`.

**Kenapa begitu.** Semua nilai dipulihkan dengan **set** (bukan tambah) supaya tidak ada
duplikasi uang/item; GLoot `deserialize()` mengosongkan dulu; bibit awal/penghitungan objektif
dilewati saat memuat (`loading_save`). Penulisan atomik mencegah save korup; autosave ditunda
saat pause/dialog/toko.

---

## 5. File Konfigurasi & Root

### 5.1 `project.godot`

- **`[application]`** — `config/name` = "Sir I want my forest back"; `run/main_scene` =
  `res://scenes/ui/ui_main_menu.tscn`; fitur "4.7", "GL Compatibility".
- **`[autoload]`** — `GameState`, `SignalBus`, `SceneManager`, `SaveManager`, `DialogueManager`.
  Urutan penting: GameState lebih dulu agar siap saat skrip lain `_ready()`.
- **`[display]`** — viewport 1280×720, stretch `canvas_items`.
- **`[editor_plugins]`** — mengaktifkan plugin `dialogue_manager` & `gloot`.
- **`[input]`** — peta aksi: `move_up/down/left/right` (WASD + panah), `sprint` (Shift),
  `interact` (E), `inventory` (I), `use_medicine` (Q), `use_item` (R), `pause` (Esc),
  `fullscreen` (F11), `debug_sanity` (F9), `dialog_skip` (X), `toggle_flashlight` (F),
  `hotbar_1`..`hotbar_6` (1–6).
- **`[internationalization]`** — daftar berkas `.dialogue` untuk ekstraksi terjemahan.
- **`[rendering]`** — renderer `gl_compatibility` (D-018).

### 5.2 `export_presets.cfg`

Dua preset ekspor: **Windows Desktop** (`builds/windows/...exe`) & **Linux**
(`builds/linux/...x86_64`). Keduanya `export_filter="all_resources"` dengan `include_filter`
khusus `data/**/*.json` dan `exclude_filter` yang membuang scene uji (`lvl_hello`,
`lvl_test_*`, `lvl_sprint1_demo`, `env_interact_dummy`) serta `docs/*`, `prompts/*`. Format
biner tertanam (embed_pck), arsitektur x86_64. **Kenapa begitu.** JSON harus ikut agar build
tetap data-driven; scene uji & dokumentasi tidak membengkakkan build.

### 5.3 `default_bus_layout.tres`

Layout bus audio: `Master` → bus `Music`, `SFX`, `Ambient`. Dipakai `audio_cue.gd` &
`settings_store.gd` untuk mengatur volume per kategori.

### 5.4 `.gitignore`

Mengabaikan `.godot/`, `builds/`, `*.tmp`, `export_credentials.cfg`, `.mcp/`, dan `qa_tmp/`
(scratch QA). Menjaga repo hanya berisi sumber & aset yang perlu.

### 5.5 `icon.svg` / `icon.svg.import`

Ikon aplikasi/editor (dipakai `application/icon` pada ekspor). `.import` = metadata impor Godot.

### 5.6 Berkas markdown root

| Berkas | Kegunaan |
|---|---|
| `AGENTS.md` | Aturan kerja agent: ringkasan proyek, aturan teknis, Git & timebox, batasan wajib, tool MCP, verifikasi wajib, prosedur swap aset & update docs. |
| `PROGRESS.md` | Status tiap prompt/sprint (⬜/🚧/✅) + catatan tanggal/commit. **±75 baris fitur** (Sprint 0 – pasca-handover). |
| `DECISIONS.md` | Keputusan arsitektur **D-001…D-027** (🔒) + **"Asumsi Sementara" AS-001…AS-146**. |
| `ASSETS.md` | Daftar aset (`Placeholder | Target Final | Path | Status`), acuan swap aset. |
| `BUGS.md` | **33 entri** (template BUG-NNN + BUG-001…BUG-032) + status. |
| `OPEN_QUESTIONS.md` | Pertanyaan terbuka pra-Prompt 00. |
| `README_prompts.md` | Panduan prompt, urutan eksekusi, alur branch/merge (agent tidak push ke `main`). |

---

## 6. Folder `scripts/` (63 skrip)

Semua logika gameplay/UI. Skrip terbagi: **inti gameplay**, **interaksi**, **NPC**, **musuh &
boss**, **environment**, **sistem**, **prolog**, dan **UI**. Total ±11.200 baris.

### 6.1 Inti Gameplay

#### `scripts/player.gd` (479 baris, `CharacterBody2D`)
- **Tujuan.** Karakter Disa: gerak isometrik 8 arah, `AnimatedSprite2D` (set `idle_*`/`walk_*`/
  `flashlight_*`/`working`), `Sprite2D`/`Placeholder` bila `texture` diisi. Menangani sprint,
  senter (cahaya + animasi), area interaksi geser depan, getar kamera, dan langkah kaki (SFX +
  noise).
- **Fitur.** Gerak 8 arah isometrik (D-013), sprint (pengganti jongkok), senter, interaksi,
  stealth noise, feedback kamera (Prompt 19), langkah kaki (Prompt 20C).
- **Fungsi penting.** `_ready()`, `_process()` (getar kamera), `_physics_process()` (input 8 arah,
  sprint via `GameState.can_sprint()`, Y dikali `iso_y_scale`, `move_and_slide`, toggle senter,
  animasi, area interaksi, senter, footsteps), `_update_facing()`/`_should_hold_diagonal()` (grace
  arah diagonal), `set_working()`, `set_interacting()`, `_movement_locked()`, `_update_animation()`,
  `_update_flashlight_light()`, `_on_flashlight_changed()`, `_on_stats_changed()` (getar),
  `_tick_footsteps()`.
- **Data.** `balance.json` §`stealth` (noise walk/sprint), §`audio` (interval langkah),
  §`feedback` (kekuatan/durasi getar kamera); state `GameState`.
- **Bekerja sama dengan.** `GameState`, `SignalBus`, `interaction_area.gd`, `enemy_patrol.gd`
  (membaca `is_hidden`/`is_sprinting`), `prolog_village.gd`.
- **Sinyal.** connect `dialog_started/ended`, `stats_changed`, `GameState.flashlight_changed`;
  emit `noise_emitted` (tiap langkah).
- **Kenapa.** Sumbu Y dikali `iso_y_scale` (D-013) agar tampak isometrik 2:1; grace diagonal
  mencegah kedip animasi; footsteps dibuat runtime agar `player.tscn` tak perlu diubah.

#### `scripts/level_objectives.gd` (356 baris, `Node2D`)
- **Tujuan.** Controller objektif level (dipakai Level 1 & 2 lewat `@export`). Membaca daftar
  objektif dari JSON, target dari `balance.json`, menyambungkan sinyal objek, memperbarui UI,
  membuka pintu keluar saat selesai, menangani checkpoint, kartu fakta karhutla, & `forest_recovery`.
- **Fitur.** Progres objektif per level (cabut sawit, tanam tunas, bukti/kamera), checkpoint
  bukti (D-019), kartu fakta (Prompt 21), save/load progres.
- **Fungsi penting.** `@export` (`objectives_list`, `exit_door_path`, `objectives_path`,
  `balance_section`, `start_phase`, `grant_supplies`, `supplies_meta`, `exit_meta`, `exit_phase`,
  `exit_scene_path`), `_ready()`, `_increment()`, `_on_objective()`, `_on_node_added()` (deteksi
  tunas baru ditanam), `_check_complete()`, `_restore_checkpoint()`/`_restore_progress()`/
  `_save_progress()`, `get_level_fact_index()`, `_show_level_fact_card()`,
  `_show_evidence_fact_card()`, `get_objectives_state()` (dipakai boss_encounter_director),
  `_grant_supplies()`, `_add_bibit()`.
- **Data.** `balance.json` (`balance_section`: `start_bibit`, `start_currency`, `start_tablet`,
  `saplings_required`), `data/levels/lvl_1_objectives.json`/`lvl_2_objectives.json`,
  `data/facts/karhutla.json`; scene `ui_fact_card.tscn`, `forest_recovery.tscn`; script
  `env_tree_sapling.gd`.
- **Bekerja sama dengan.** `GameState`, `SignalBus`, `SceneManager`, `Interactable`/`npc_*`,
  `boss_encounter_director.gd`.
- **Sinyal.** emit `objective_progressed`, `objective_completed`, `level_objectives_complete`;
  menyambung `Interactable.interacted` & `SceneTree.node_added`.
- **Kenapa.** Diparametrisasi lewat `@export` agar satu skrip melayani banyak level;
  `_grant_supplies()` melindungi dari duplikasi saat load; `_add_bibit` satu-satu karena batas
  `max_stack_size` (bibit maks 5, L2 butuh 6).

#### `scripts/fail_handler.gd` (257 baris, `Node`, `class_name FailHandler`)
- **Tujuan.** Alur gagal & ulang stage (GDD §4.2/§4.4). Di level: saat HP 0 (atau sanity 0 bila
  flag aktif), simpan stage untuk diulang, pulihkan snapshot aman, reset progres & fase SIANG,
  kembali ke desa. Di desa: toast lalu auto-dialog Ibu ("lanjut sekarang"/"istirahat dulu"). Juga
  menangani cabang boss (menang → epilog, kalah → scene kalah khusus).
- **Fitur.** Kematian/retry, pemulihan aman (D-012), transisi epilog & scene kalah boss.
- **Fungsi penting.** `_ready()`, `_on_stats_changed()`, `_begin_fail()`, `_prepare_recovery()`,
  `_go_to_village_after_fail()`, `_on_boss_defeated()`, `_on_boss_player_defeated()`,
  `_maybe_run_fail_intro()`, `_run_fail_intro()` (memakai `ui_fail_toast.tscn` + `ibu.start_dialog()`),
  `_on_dialogue_ended()`, `_retry_level()`, `_should_auto_dialog()`.
- **Data.** `balance.json` §`fail.dialog_every_n`; dialog `village_ibu_after_fail.dialogue`.
- **Sinyal.** connect `stats_changed`, `boss_defeated`, `boss_player_defeated`; memakai
  `DialogueManager.dialogue_ended`.
- **Kenapa.** Tidak menambah autoload baru (D-010); pemisahan "di level" vs "di desa" memberi
  pemulihan aman + kontrol retry; throttle dialog Ibu mencegah pengulangan tiap kali gagal.

### 6.2 Sistem Interaksi

#### `scripts/interactable.gd` (33 baris, `Area2D`, `class_name Interactable`)
- **Tujuan.** Objek dasar yang dapat diinteraksi. Dukung interaksi sekali-tekan (`hold_duration
  == 0`) dan tahan (`> 0`, mis. mencabut sawit). Emit `interacted` sekali per interaksi selesai.
- **Fungsi penting.** `signal interacted(player)`, `@export prompt_text`, `hold_duration`,
  `enabled`, `interact(player)`, `_on_interacted()` (contoh scene uji).
- **Bekerja sama dengan.** `interaction_area.gd` (memanggil `interact()`), subkelas
  (`npc_dialog`, `npc_shop`, `env_*`), `level_objectives.gd`.
- **Kenapa.** Basis serbaguna agar semua objek interaktif berbagi kontrak; pemisahan data objek
  (`Interactable`) dari deteksi pemain (`InteractionArea`) menjaga tanggung jawab.

#### `scripts/interaction_area.gd` (99 baris, `Area2D`, anak Player)
- **Tujuan.** Melacak `Interactable` terdekat, menampilkan prompt "[E] <prompt_text>" lewat
  `ui_interact_prompt.tscn`, memicu interaksi saat aksi `interact` ditahan/ditekan. Saat tahan
  berdurasi, minta animasi "working" & membekukan gerak pemain.
- **Fungsi penting.** `@export prompt_ui_scene`, `_ready()`, `_process()` (deteksi tepi naik
  manual, `_hold_time`/`_hold_completed`, `set_working`/`set_interacting`), `_refresh_target()`,
  `_update_prompt()`.
- **Bekerja sama dengan.** `interactable.gd`, `player.gd`, `ui_interact_prompt.tscn`.
- **Kenapa.** Deteksi tepi naik manual lebih tahan urutan frame; pembekuan gerak saat interaksi
  (permintaan user 2026-12-07).

### 6.3 NPC

#### `scripts/npc_dialog.gd` (64 baris, `Interactable`)
- **Tujuan.** `Interactable` yang memulai dialog via Dialogue Manager. `state_aware` memilih
  resource dialog berdasarkan state `GameState` (khusus Ibu). `start_dialog()` publik agar alur
  gagal memicu dialog tanpa interaksi pemain.
- **Fungsi penting.** `@export dialogue_resource`, `dialogue_cue`, `balloon_scene`, `state_aware`;
  `_ready()`, `start_dialog()`, `_resolve_dialogue()` (prioritas `last_fail_pending` >
  `l1_completed` > first), `_on_dialog_ended()`.
- **Data.** `data/dialog/village_ibu_first.dialogue`, `village_ibu_after_fail.dialogue`,
  `village_ibu_after_l1.dialogue`; meta GameState.
- **Bekerja sama dengan.** `DialogueManager`, `SignalBus`, `fail_handler.gd`, `GameState`.
- **Kenapa.** `state_aware` default false agar NPC lain aman; `start_dialog` publik untuk
  auto-trigger fail_handler.

#### `scripts/npc_shop.gd` (96 baris, `Interactable`)
- **Tujuan.** NPC penyedia (Rasman): membuka `ui_shop.tscn` saat diinteraksi, menonaktifkan diri
  sampai toko ditutup. Pertemuan pertama memutar `rasman_first.dialogue` + memberi item `senter`
  (daya penuh) sebelum membuka toko.
- **Fungsi penting.** `@export shop_ui_scene`, `balloon_scene`, `first_meet_dialogue`,
  `first_meet_cue`, `open_shop_after_first_meet`; `interact()`, `_should_show_first_meet()`,
  `_start_first_meet()`, `_on_first_meet_ended()` (beri senter + tutorial + buka toko),
  `_open_shop()`, `_on_shop_closed()`.
- **Data.** `data/dialog/rasman_first.dialogue`; meta `rasman_flashlight_given`; `ui_shop.tscn`.
- **Sinyal.** emit `tutorial_event` ("flashlight"); `DialogueManager.dialogue_ended`, `ui.closed`.
- **Kenapa.** Menonaktifkan diri mencegah toko terbuka ganda; flag `open_shop_after_first_meet`
  memungkinkan Rasman di koridor pra-L1 hanya berkenalan + memberi senter.

### 6.4 Musuh & Boss

#### `scripts/enemy_patrol.gd` (723 baris, `CharacterBody2D`)
- **Tujuan.** Musuh patroli dengan kerucut pandang (GDD §4.2/§4.4). Berpatroli acak di area
  `waypoints` via `NavigationAgent2D`, mendeteksi pemain (kerucut + line-of-sight + bukan
  bersembunyi) dengan meter deteksi, mengejar dengan steering + pathfinding, dan menyelidiki suara
  (`noise_emitted`). Damage sanity hanya saat tertangkap.
- **Fitur.** AI stealth, patroli, kejaran, pendengaran suara, indikator deteksi "?"/"!",
  pembekuan saat dialog (D-017), senter musuh saat malam, pengali halusinasi.
- **Fungsi penting.** `enum State { PATROL, PAUSE, LOOK, COOLDOWN, INVESTIGATE, CHASE }`,
  `_ready()`, `_configure_nav_agent()`, `_physics_process()`, `_process_patrol()`,
  `_process_investigate()`, `_update_detection()`, `_can_see()`, `_player_in_cone()`,
  `_has_line_of_sight()`, `_on_player_spotted()`, `_start_chase()`, `_process_chase()`,
  `_on_caught()`, `_end_chase()`, `_on_noise_emitted()`, `_build_vision_cone()`,
  `_init_detection_indicator()`/`_update_detection_indicator()`, `_apply_flashlight_phase()`,
  `_load_balance()`.
- **Data.** `balance.json` §`stealth` (vision_angle_deg, vision_distance, detection_rate, dst,
  chase_*, hear_radius, catch_distance, chase_leash_distance).
- **Sinyal.** connect `noise_emitted`, `dialog_started/ended`; emit `player_spotted`,
  `tutorial_event` ("sprint_near_patrol").
- **Kenapa.** Waypoint = offset terhadap posisi awal (`_home_position`, BUG-005) agar musuh tidak
  bergeser keluar map; chase memakai steering (belokan halus) + leash; indikator "?"/"!" beda
  bentuk/teks (aksesibilitas).

#### `scripts/enemy_guardian.gd` (439 baris, `Node2D`)
- **Tujuan.** Penjaga hutan/hantu (Sprint 3 Prompt 11). Satu skrip untuk semua varian (D-014),
  data dari `guardians.json` diberikan `guardian_spawner` via `configure()`. Perilaku dipicu
  `GameState.recklessness`: HIDDEN, SIGN (bayangan + SFX, tanpa damage), ATTACK (kurangi sanity +
  damage berkala), ROAM (berkeliaran Level 1).
- **Fungsi penting.** `enum State { HIDDEN, SIGN, ATTACK, ROAM }`, `configure()` (identitas varian),
  `_process()` dispatch, `_process_sign()`/`_process_attack()`/`_process_roam()`, `_enter_sign()`/
  `_enter_attack()`/`_enter_hidden()`, `_place_near_player()`, `_update_jumpscare()`,
  `_update_variant_visual()`, `_load_balance()`.
- **Data.** `guardians.json`; `balance.json` §`guardian` (sign/attack_threshold, duration,
  cooldown, hit radius, near_sanity_dps, jumpscare_interval, roam_*).
- **Bekerja sama dengan.** `guardian_spawner.gd`, `boss_ghost_effects.gd` (mengendalikan
  instance-nya), `GameState`, `SignalBus`, `ui_hud`.
- **Sinyal.** connect `dialog_started/ended`; emit `guardian_sign_phase`, `guardian_sign`,
  `guardian_attack_phase`, `guardian_jumpscare`.
- **Kenapa.** Satu skrip multi-varian (D-014); ambang `recklessness` mengaitkan kemunculan hantu
  dengan gaya bermain; hybrid roam+attack untuk Level 3.

#### `scripts/guardian_spawner.gd` (78 baris, `Node2D`)
- **Tujuan.** Memunculkan satu penjaga hutan sesuai varian `guardians.json` (D-014). Flag
  `guardian_attack_enabled` (L1=false hanya tanda, L2+=bisa menyerang) & `roam_enabled`.
- **Fungsi penting.** `@export guardian_scene`, `variant_id`, `guardian_attack_enabled`,
  `roam_enabled`; `_ready()`, `_load_variant()`, `_spawn()` (memanggil `configure()`, tambah
  sebagai **saudara** agar Y-sort benar).
- **Data.** `data/guardians.json`.
- **Kenapa.** Data-driven (D-014) memisahkan identitas varian dari logika; `call_deferred`
  menghindari error "Parent node is busy"; hantu sebagai saudara agar Y-sort mengikuti posisinya.

#### `scripts/boss_makelar.gd` (514 baris, `CharacterBody2D`)
- **Tujuan.** Boss makelar Level 3 (GDD §3/§4/§5/§9). Versi minimal: kejar + serangan kontak
  ber-cooldown, tanpa fase; pergerakan via `NavigationAgent2D`. "Keberanian" boss (`courage`)
  turun saat dikerubungi hantu (dikendalikan `boss_ghost_effects.gd`); habis → `boss_defeated`;
  HP Disa habis → `boss_player_defeated`; timer habis → Disa kalah.
- **Fungsi penting.** `@export texture`; parameter dari balance (chase_speed, contact_damage,
  contact_sanity_damage, contact_cooldown, contact_radius, windup, level_time_limit, courage_max,
  repath_interval); `_ready()`, `_physics_process()` (dispatch: stun, windup, pathfinding +
  `_update_stuck` + `_try_contact_hit`), `_update_level_timer()`, `_on_time_expired()`,
  `_process_windup()`/`_resolve_windup()` (telegraf serangan), API hantu `set_slow()`,
  `clear_slow()`, `apply_confusion()`, `stun()`, `drain_courage()`, `defeat()`, save/load
  `save_state()`/`_apply_persisted()`.
- **Data.** `balance.json` §`boss`; state dunia via `GameState`.
- **Sinyal.** connect `dialog_started/ended`; emit `boss_defeated`, `boss_player_defeated`.
- **Kenapa.** Versi minimal sesuai GDD §9(d) (tanpa fase); pathfinding + pelepas sudut
  (`_update_stuck`) mencegah tersangkut; telegraf serangan memberi kesempatan menghindar.

#### `scripts/boss_ghost_effects.gd` (331 baris, `Node2D`)
- **Tujuan.** Dipicu `ritual_completed`: memunculkan satu `enemy_guardian` varian
  `boss_placeholder`, lalu **mengendalikan** hantu itu untuk mengerubungi boss — memperlambat
  (`set_slow`), mengacaukan arah (`apply_confusion`), menakut-nakuti (`stun`), dan menurunkan
  keberanian (`drain_courage`) hingga `boss_defeated`. `enemy_guardian.gd` tidak diubah (di-`set_process(false)`).
- **Fungsi penting.** `@export boss_path`, `altar_path`, `require_circle`, `ritual_circle_scene`,
  `variant_id`, `guardian_scene`, `orbit_radius`, `orbit_speed`; `_ready()`, `_process()` (orbit +
  harass), `_courage_drain_rate()`, `_on_ritual_completed()`, `_apply_persisted()`,
  `_spawn_circle()`, `_spawn_ghost()`, `_stop_harassment()`.
- **Data.** `balance.json` §`boss`; `guardians.json`; `ritual_circle.tscn`, `enemy_guardian.tscn`.
- **Sinyal.** connect `ritual_completed`, `boss_defeated`, `boss_player_defeated`.
- **Kenapa.** Memisahkan logika "hantu mengganggu boss" agar `enemy_guardian.gd` tetap bersih;
  memakai `has_method()` agar aman bila scene dirakit tanpa skrip; `require_circle` memberi
  fleksibilitas level dengan/tanpa altar.

#### `scripts/boss_encounter_director.gd` (136 baris, `Node`)
- **Tujuan.** Pengarah pertemuan boss Level 3: makelar muncul setelah semua objektif pendukung
  selesai, pintu ke epilog terbuka setelah makelar tumbang. Saat load, memulihkan alur.
- **Fungsi penting.** `@export boss_path`, `exit_door_path`, `objectives_path`, `ram_site_path`,
  `deactivate_boss_on_start`, `spawn_near_player`, `boss_spawn_offset`, `boss_start_position`,
  `use_boss_start_position`, `announcement_text`; `_ready()`, `_boss_is_defeated()`,
  `_objectives_complete()` (memanggil `get_objectives_state`), `_on_objectives_complete()`,
  `_activate_boss()`, `_on_boss_defeated()`, `_set_boss_active()`.
- **Data.** Status objektif via `LevelObjectives.get_objectives_state()`; meta/state `GameState`.
- **Sinyal.** connect `level_objectives_complete`, `boss_defeated`; emit `item_feedback` (toast
  makelar muncul).
- **Kenapa.** Memisahkan urutan encounter dari skrip boss; mengunci pintu (yang tadinya dibuka
  `level_objectives`) agar epilog hanya terbuka setelah boss tumbang; memulihkan state dari save.

### 6.5 Environment (`scripts/env_*.gd`)

#### `scripts/env_palm_oil.gd` (213 baris, `Interactable`)
Sawit ilegal yang dicabut pemain (interaksi tahan-durasi). Saat selesai: sawit dihapus,
memunculkan `env_soil_patch.tscn`, dan memancarkan noise. `_process()` mengisi progress bar saat
ditahan; pertama kali jadi target → `tutorial_event("hold_interact")`. `interact()` menonaktifkan
diri, catat `world_state {type:"palm", mode:"removed"}`, emit `noise_emitted`, SFX lokal di node
induk (agar tetap bunyi setelah `queue_free`), partikel, spawn tanah, `queue_free`.
`_apply_persisted()` memulihkan saat load. Data: `balance.json` §`harvest`
(`palm_hold_duration`, `palm_noise_radius`). **Kenapa** SFX lokal + potong berkas: `noise_emitted`
juga dipakai langkah kaki (AS-135).

#### `scripts/env_soil_patch.gd` (167 baris, `Interactable`)
Petak tanah bekas sawit; menanam pohon dengan mengonsumsi satu `bibit` dan menaikkan Forest
Health, lalu menjadi bibit/pohon muda. `interact()` → `GameState.consume_seed()` (tolak + pesan
bila tidak ada), `add_forest_health()`, catat `world_state {type:"palm", mode:"planted"}`, partikel,
teks melayang, spawn `env_tree_sapling`, `queue_free`. `_apply_persisted()` memulihkan tanpa
konsumsi ulang (meta `restored_from_save`). Data: `balance.json` §`harvest.plant_forest_health`.

#### `scripts/env_tree_sapling.gd` (24 baris, `Area2D`)
Bibit/pohon muda hasil tanam; saat pemain menginjak → emit `SignalBus.sapling_trampled`
(pemicu kericuhan → penjaga hutan). Bukan `Interactable` agar diabaikan sistem interaksi.

#### `scripts/env_tree.gd` (44 baris, `StaticBody2D`, `@tool`)
Pohon desa statis, memakai lembar 5 varian (`Pohon.png`) dipotong `AtlasTexture` berdasarkan
`variant_regions`. `_apply_texture()` memilih varian; origin = kaki untuk Y-sort.

#### `scripts/env_house.gd` (65 baris, `StaticBody2D`, `@tool`)
Rumah desa statis; slot tekstur tunggal atau lembar 9 varian (`Variant_Rumah.png`). `flip_h`
mencerminkan lewat `scale.x` (idempoten, termasuk collision & `Door`). Node `Door` (Marker2D)
calon titik interaksi pindah map.

#### `scripts/env_bush.gd` (56 baris, `Area2D`, `@tool`)
Semak tempat bersembunyi; saat pemain masuk area → `is_hidden = true` sehingga kerucut pandang
musuh mengabaikannya. `@export hide_enabled`, `variant` (setter `_apply_texture`). Bukan
`Interactable` (cukup berdiri di dalam).

#### `scripts/env_campfire.gd` (35 baris, `StaticBody2D`)
Api unggun desa dengan `PointLight2D` hangat berkedip halus (D-024). `_process()` mengatur
`energy` dengan dua sinus. Interaksi belum ditambahkan.

#### `scripts/env_lamp.gd` (35 baris, `StaticBody2D`)
Lampu jalan: menyala fase MALAM, mati SIANG, mengikuti `phase_changed`. `_apply_phase()` set
`_light.energy`. Mengikuti pola `env_darkness.gd`.

#### `scripts/env_darkness.gd` (75 baris, `CanvasModulate`)
Menggelapkan kanvas sesuai fase hari + halusinasi agar senter `PointLight2D` (D-023) benar-benar
"menerangi". `_load_balance()` membaca `balance.json` §`phase_modulate` (key sesuai nama
`GameState.Phase`); `_process()` lerp `_current` ke `_target`; `_apply()` menggabungkan warna fase
dengan `GameState.hallucination_darken_amount()`. **Kenapa** `CanvasModulate` (bukan overlay):
cahaya dijumlahkan setelah modulate sehingga tetap menembus gelap. HUD di CanvasLayer terpisah
tidak ikut gelap.

#### `scripts/env_phase_trigger.gd` (50 baris, `Interactable`)
Memindahkan fase hari lewat pilihan pemain: menampilkan balon konfirmasi ya/tidak
(`phase_choice.dialogue`), "Ya" → `GameState.set_phase(target_phase)`. `@export_enum("SIANG",
"MALAM","PAGI") target_phase`, `dialogue_resource`, `balloon_scene`. Konfirmasi mencegah pemain
tak sengaja mengganti waktu.

#### `scripts/env_altar.gd` (240 baris, `Interactable`)
Altar sesajen untuk ritual boss (Sprint 3 Prompt 13B). Menjalankan ritual tahan-durasi,
mengonsumsi `sesajen` saat mulai, emit `ritual_completed`. `interact()` **sengaja no-op** (agar
`InteractionArea` tidak memicu ritual dua kali); loop di `_process()` supaya konsumsi tepat saat
mulai dan progres bisa reset saat pemain menjauh (`interrupt_distance`). `_complete_ritual()`
set `world_state {type:"altar", completed:true}` dan emit `ritual_completed`. Data:
`balance.json` §`boss` (`ritual_duration`, `ritual_interrupt_distance`). `_ready()` memanggil
`GameState.ensure_ritual_supply()` (jaring pengaman).

#### `scripts/env_camera_spot.gd` (100 baris, `Interactable`)
Titik pemasangan kamera pengintai; sekali pakai + perubahan visual + pencatatan
`run_stats.cameras_placed`. `add_to_group("camera_spots")`, `is_installed()`,
`get_view_position()` (untuk monitor tablet). `interact()` set visual terpasang, toast, tambah
statistik, catat `world_state {type:"camera", installed:true}`. Fitur rekaman kamera **dipotong**
(AS-038).

#### `scripts/env_evidence.gd` (34 baris, `Interactable`)
Bukti yang diperiksa; mencatat "sudah diambil" ke `world_state` agar tidak dihitung dua kali saat
load. `interact()` set `enabled=false` + catat `world_state {type:"evidence", collected:true}`.

#### `scripts/env_level_exit.gd` (87 baris, `Interactable`)
Pintu pindah level lewat interaksi tekan; memakai `SceneManager` untuk memuat tujuan + spawn.
Mendukung gating meta (`gate_meta`, `gate_requires_meta`, `gate_message`, `debug_bypass_gate`).
`_show_gate_message()` = overlay `CanvasLayer` runtime (placeholder).

#### `scripts/env_level_gate.gd` (127 baris, `Area2D`)
Gerbang level yang **dilewati** (cukup berjalan masuk zona), berbeda dari `env_level_exit`.
Gating meta + papan penunjuk (`sign_text`). `_on_body_entered()` hanya node `Player`; pesan
gating tampil sekali per kunjungan.

### 6.6 Sistem

#### `scripts/audio_cue.gd` (364 baris, `Node`)
Memetakan sinyal `SignalBus`/`GameState` menjadi pemutaran `AudioStream` (musik, ambient, SFX)
sekaligus isyarat visual suara (keterangan arah + denyut tepi layar). Satu instance per scene via
`audio_cues.tscn`. `@export` stream per cue (plant, sapling_trampled, damage, forest_health,
phase_change, objectives_complete, ritual_completed, boss_defeated, guardian_sign,
guardian_attack, flashlight). `_play()` memotong cue (`DEFAULT_SFX_BOUNDS`) dengan token
`_play_id`; `_show_caption()`/`_direction_text()`/`_pulse_edge()` = aksesibilitas. Data:
`balance.json` §`audio`; setelan `Settings.get_value("show_sound_captions")`. Sinyal: connect
banyak sinyal; **tidak emit**. **Kenapa** sentralisasi: skrip gameplay tidak perlu memutar suara
sendiri; stream kosong = no-op (placeholder).

#### `scripts/forest_recovery.gd` (128 baris, `Node`)
Membuat Forest Health memengaruhi dunia level: tint hijau ke tanah/vegetasi (`self_modulate`
lerp coklat→hijau) dan partikel ambient pada ambang tertentu. `apply_health()` hitung `tier` dari
threshold; `_collect_targets()` kumpulkan `TileMapLayer` + `CanvasItem` bernama di `GROUND_NAMES`.
Data: `balance.json` §`forest_recovery` (`thresholds`, `particle_amount`). Sinyal: connect
`forest_health_changed`. Ditambahkan di `lvl_3.tscn` dan oleh `level_objectives`.

#### `scripts/hallucination_director.gd` (138 baris, `Node`)
Memunculkan musuh ekstra saat intensitas halusinasi memuncak, menghapus kelebihannya saat
turun. `_sync_extras()` (spawn/`queue_free`), `_allowed_extra()` (intensitas vs
`extra_spawn_intensity`, dibatasi `extra_enemies_max`), `_pick_spawn_position()` (dekat musuh
acak atau sekitar player pada `extra_spawn_distance`). Data: `balance.json` §`hallucination` via
`GameState`. Sinyal: connect `dialog_started/ended` (D-017). **Kenapa** director hanya urus
spawn; efek lain (musuh lebih cepat/peka, gelap) ditangani `enemy_patrol`/`enemy_guardian`/
`env_darkness`.

#### `scripts/survival_needs.gd` (72 baris, `Node`)
Mekanik kelaparan & stamina di level hutan (lvl_1/2/3): menaikkan kelaparan, menguras/mengisi
stamina, menerapkan efek kelaparan (HP turun + gerak lambat), dan membekukan saat dialog.
`_ready()` reset survival (kecuali `loading_save`), `add_to_group("survival_needs")`,
`GameState.survival_enabled = true`; `_exit_tree()` → `refresh_survival_active()` (deferred);
`_process()` → `GameState.tick_survival()` + `_apply_player_speed()`. Data: `balance.json`
§`survival` via `GameState`. **Kenapa** keaktifan berbasis grup + refresh deferred: urutan
`_ready`/`_exit_tree` saat transisi antar-level tidak boleh diandalkan.

#### `scripts/nav_region_builder.gd` (222 baris, `NavigationRegion2D`)
Membangun `NavigationPolygon` saat runtime dari batas area + rintangan statis agar musuh bisa
mencari jalur tanpa baking manual. `_rebuild()` (bake dari geometry), `_resolve_bounds()`
(dari `Control.get_global_rect()` atau `TileMapLayer.get_used_rect()`), `_collect_obstructions()`
(hanya `StaticBody2D`), `_shape_outline()` (Rectangle/Circle/Capsule/ConvexPolygon),
`_inflate_polygon()`. **Kenapa** agar jalur ikut bila layout dipindah.

#### `scripts/occluder_fade.gd` (76 baris, `Area2D`)
Memudarkan objek tinggi yang menghalangi Disa (Y-sort), kembali normal saat pemain keluar/berpindah
depan. `_process()` target alpha = `fade_alpha` bila `_player_is_behind()` else 1.0;
`move_toward`. Data: `balance.json` §`feedback` (`occluder_fade_alpha`, `occluder_fade_speed`).
**Kenapa** pemindaian hanya selama pemain di dalam Area2D.

#### `scripts/ritual_circle.gd` (83 baris, `Area2D`)
Lingkaran hantu di sekitar altar setelah ritual selesai; keberanian boss turun hanya bila boss di
dalam lingkaran. `configure(radius)`, `contains_point()`, `_build()` (Polygon2D fill + Line2D ring
48 segmen + CircleShape2D), `_process()` pulse. Dipakai `boss_ghost_effects.gd`. Bentuk (bukan
hanya warna) demi aksesibilitas.

#### `scripts/sesajen_ram_site.gd` (106 baris, `Node2D`)
Level 3 alternatif ritual: pemain memegang sesajen lalu menabrakkannya ke penjaga hutan dalam
radius; satu sesajen dikonsumsi + `ritual_completed` (menggantikan altar). `_process()` cek
pemain punya sesajen & dekat hantu → `_ram()`. `armed` diaktifkan `boss_encounter_director` agar
tabrakan tidak membuang sesajen sebelum finale. Data: `balance.json` §`boss.sesajen_ram_radius`.

#### `scripts/objective_hint.gd` (174 baris, `Node2D`)
Panah penunjuk objektif saat pemain diam (Prompt 19), anak `LevelObjectives`. Setelah idle
(`balance.json` §`hint.idle_seconds`), panah ">" di tepi layar menunjuk objektif tak selesai
terdekat; hilang saat ada kemajuan. `_build_ui()`, `_find_nearest_objective()`,
`_objective_candidates()`, `_find_soil_patches()`, `_show_arrow()`. Sinyal: connect
`objective_progressed`, `level_objectives_complete`, `dialog_started/ended`.

#### `scripts/settings_store.gd` (218 baris, `RefCounted`, `class_name Settings`)
Penyimpanan setelan pemain via `ConfigFile` di `user://settings.cfg`; semua fungsi `static`
(tanpa autoload baru, D-010). `DEFAULT_SETTINGS` (10 kunci), `BUS_BY_KEY`, `UI_SCALE_OPTIONS=
[100,125,150]`. `get_value()`, `set_value()`, `toggle_fullscreen()`, `apply_all()`,
`load_from_disk()`, `save_to_disk()`, `_sanitize()`, `_apply_bus()`, `_apply_fullscreen()`,
`_apply_ui_scale()`, `_apply_meta()` (meneruskan flag ke player/tutorial). Dipanggil
`SceneManager._ready()`; berkas rusak → default tanpa crash.

#### `scripts/dialog_portrait_library.gd` (43 baris, `Resource`, `class_name DialogPortraitLibrary`)
Memetakan `"<Karakter>/<ekspresi>"` → `Texture2D` (potret dialog). `@export default_expression
= "flat"`, `@export portraits: Dictionary`; `get_portrait(character, expression)` (fallback ke
`default_expression`), `_lookup()` (dukung nilai path string). Dipakai `ui_dialogue_balloon.gd`;
diisi lewat `data/portraits.tres`.

#### `scripts/level_1_setup.gd` (21 baris, `Node`)
Jaring pengaman saat `scenes/maps/LEVEL_1.tscn` dijalankan langsung (F6) sebagai level malam:
bila pemain belum punya senter, beri satu + daya penuh + `tutorial_event("flashlight")`. Di alur
normal tidak mengubah apa pun. `call_deferred` agar emit aman setelah node siap.

### 6.7 Prolog

#### `scripts/prolog_village.gd` (392 baris, `@tool`, `Node2D`)
Prolog 2 (`lvl_prolog2.tscn`): Disa berjalan otomatis melewati `WalkPath` ke `TalkPoint` dekat
Ibu, lalu dialog `prolog.dialogue` (input nama lewat popup). Setelah selesai meta
`prolog_village_done` diset dan (bila `advance_to_village`) pindah ke desa. `_draw()`/`_draw_marker()`
menggambar pratinjau jalur di editor (`@tool`). `_begin()` tunggu `SceneManager`, `_prepare_cutscene()`
(bekukan input, nonaktifkan Ibu & InteractionArea, matikan smoothing kamera, `_disable_gates()`),
`_walk_path()`, `_start_dialogue()`, `_finish_cutscene()`, `_go_to_village()`. **Kenapa** jalur
dari Marker2D agar desainer bisa memindahkan titik langsung di viewport; menonaktifkan gerbang
sementara mencegah auto-walk memicu perpindahan scene.

#### `scripts/pre_level1_forest.gd` (174 baris, `Node2D`)
Koridor hutan sekali jalan menuju Level 1 (`lvl_pre_l1.tscn`). Mengatur alur: monolog Disa saat
dekat tunas, sawit tercabut → dialog terkejut → Rasman muncul & jalan masuk → percakapan pertama →
gerbang Level 1 terbuka bila sawit tercabut DAN Rasman sudah memberi senter. `_maybe_play_intro()`,
`_on_palm_cut()`, `_reveal_rasman()` (tween), `_start_first_meet()` (panggil `interact` Rasman
tanpa input), `_refresh_gate()`. Gating lewat meta `pre_l1_ready` + `rasman_flashlight_given`.

### 6.8 UI (`scripts/ui_*.gd`, 21 berkas)

#### `scripts/ui_hud.gd` (624 baris, `CanvasLayer`)
HUD inti: bar Mental & HP, obat, umpan balik layar (flash damage, vignette sanity, toast objektif
— Prompt 19), hotbar 6 slot, indikator senter/kelaparan/stamina/halusinasi, layar kaget
(jumpscare), dan monitor kamera tablet. Hotbar dibangun runtime. `_process()` mengurus isi ulang
baterai (tahan). `_use_selected_item()`, `_open_tablet_monitor()`, `_use_medicine()`,
`_refresh()`, `_flash_damage()`, `_update_vignette()`, `_on_objective_completed()`,
`_on_item_feedback()`, `show_toast()`, `_on_jumpscare()`, `_build_hotbar()`, `_refresh_hotbar()`,
`_build_flashlight_indicator()`, `_build_survival_indicator()`, `_build_hallucination_indicator()`,
`_load_item_names()`. Data: `balance.json` (feedback, ambang sanity, alpha vignette), 
`tutorial.json` (whisper), `items.json` (nama item). Sinyal: connect `stats_changed`,
`objective_completed`, `guardian_jumpscare`, `item_feedback`, `dialog_started/ended`,
`GameState.inventory_changed`, `GameState.flashlight_changed`. **Kenapa** angka dari balance (D-011),
efek dibekukan saat dialog (D-017), hotbar runtime agar scene ramping.

#### `scripts/ui_dialogue_balloon.gd` (342 baris, `CanvasLayer`)
Balon dialog memakai komponen bawaan Dialogue Manager (`DialogueLabel`, `DialogueResponsesMenu`).
Menampilkan potret, nama pembicara, teks, tombol lanjut, daftar pilihan. `@export portrait`,
`portrait_library`, `player_character_key = "Disa"`. `dialogue_line` setter → `apply_dialogue_line()`/
`_close_balloon()`. `start()`, `next()`, `skip_all()` (telusuri tiap baris sekali agar efek `do`
tidak dobel), `_update_portrait()`, `_fit_portrait_to_bottom()`, `_load_text_speed()` (dari
`Settings`). Data: `balance.json` §`dialog`, `data/portraits.tres`, tag `[#portrait=...]`. Sinyal:
emit `dialog_started` (di `start()`) & `dialog_ended` (di `_close_balloon()`).

#### `scripts/ui_inventory.gd` (339 baris, `CanvasLayer`)
UI inventory grid. Menampilkan isi `GameState.inventory` (GLoot); item dipakai & urutan hotbar
diatur di sini. `@export item_icon_placeholder`, `box_texture`, `box_selected_texture`.
`refresh()`, `_build_tile()`, `_on_tile_hover()`/`_tooltip_position()`, `_update_actions()`,
`_on_use_pressed()`, `_open_tablet_monitor()`, `_on_move_pressed(direction)`. `_setup_pause_menu()`
menyisipkan `ui_pause` sekali per scene. Sinyal: connect `dialog_started/ended`; emit
`item_feedback`. **Kenapa** item dipakai data-driven dari `use` di items.json; refresh pada
`item_property_changed` mengatasi BUG-006; dialog memblokir Tab (D-017).

#### `scripts/ui_shop.gd` (181 baris, `CanvasLayer`)
UI toko NPC. Daftar item + harga dari `items.json`; beli dengan `GameState.currency`. Snapll
`safe_snapshot()` saat tutup (dasar aturan fail D-012); tombol debug upah (hanya build debug).
`_build_rows()`, `_build_row()`, `_build_icon()`, `_on_buy_pressed()` (validasi uang/slot,
kembalikan uang bila gagal), `_on_wage_pressed()`, `_load_protoset()`. Sinyal: emit `closed`.

#### `scripts/ui_main_menu.gd` (309 baris, `Control`)
Menu utama; cutscene prolog menyatu sebagai latar di `SubViewport`, HUD menu di `CanvasLayer`.
Tombol Mulai/Lanjutkan/Muat/Opsi/Keluar + transisi geser HUD + smoke check build (`--smoke`).
`_refresh_continue_button()`, `_on_continue_pressed()` (konfirmasi), `_on_start_pressed()`
(`GameState.reset_new_game()`), `_slide_menu_out()`, `_run_smoke()` (validasi JSON/dialogue/scene
build ekspor). Bekerja sama dengan `GameState`, `SaveManager`, `SceneManager`, `prolog`,
`ui_save_menu`, `ui_options`, `ui_confirm_popup`.

#### `scripts/ui_camera_monitor.gd` (193 baris, `CanvasLayer`)
Layar pemantau kamera via tablet (permintaan user 2026-12-08). Menampilkan siaran **nyata** tiap
titik kamera terpasang memakai `SubViewport` berbagi `world_2d`. `static func open(host)`,
`_build_ui()`, `_populate_feeds()`, `_installed_camera_spots()` (grup `camera_spots` &
`is_installed()`), `_build_feed()` (`Camera2D` pada `get_view_position()`). Dipanggil `ui_hud` &
`ui_inventory`. **Kenapa** `SubViewport` berbagi `world_2d` agar feed menampilkan isi level nyata;
`process_mode = ALWAYS` agar input diterima saat tree dijeda.

#### `scripts/ui_confirm_popup.gd` (70 baris, `Control`, `class_name UIConfirmPopup`)
Popup konfirmasi modal serbaguna (gaya "lanjutkan-popup"). Sinyal `confirmed`/`cancelled`;
`open(title, question, confirm_text, cancel_text)`, `is_open()`, `close()`, `cancel()`.
Dipakai `ui_main_menu`, `ui_pause`, `ui_save_menu`. **Kenapa** satu scene untuk semua konfirmasi;
pemanggil yang mengatur ESC agar urutan penutupan popup vs panel terkendali.

#### `scripts/ui_pause.gd` (197 baris, `CanvasLayer`)
Menu pause via aksi `pause` (ESC): Lanjut/Opsi/Simpan/Muat/Menu Utama. Aturan pause
(`can_pause()`, `is_shop_open()`, `is_fading()`, dialog aktif). `open()`, `close()`,
`_on_menu_confirmed()` (kembali ke menu utama). Sinyal: connect `dialog_started/ended`.
**Kenapa** `process_mode = ALWAYS`; aturan pause mencegah konflik dengan dialog (D-017), toko,
dan fade transisi.

#### `scripts/ui_options.gd` (364 baris, `CanvasLayer`)
Menu opsi & aksesibilitas (Prompt 20 bagian A); kontrol dibangun runtime. Tab Audio, Tampilan,
Aksesibilitas, Dialog, Kontrol (daftar tombol dari `InputMap`). `open_options()`, `_build_ui()`,
`_build_*_tab()`, `_add_slider()`, `_add_toggle()`, `_on_slider_changed()`, `_event_text()`.
Data: `Settings`, `InputMap`, `@export theme` (`settings_theme.tres`). `_loading` mencegah
umpan balik melingkar.

#### `scripts/ui_save_menu.gd` (247 baris, `CanvasLayer`)
Panel simpan/muat berbasis daftar slot. `enum Mode { SAVE, LOAD }`; sinyal `closed`,
`load_requested(slot_id)`. `open_save()`, `open_load()`, `_rebuild_slots()`, `_add_slot_row()`,
`_on_save_slot_pressed()`, `_on_load_slot_pressed()`, `_on_delete_slot_pressed()`; konfirmasi
timpa/muat via `UIConfirmPopup`. Bekerja sama dengan `SaveManager`; panel tidak memanggil
`load_from_slot` sendiri agar pemilik menutup (melepas jeda) dulu.

#### `scripts/ui_prolog.gd` (555 baris, `@tool`, `Node2D`)
Cutscene pembuka isometrik: Disa turun dari bus, berjalan menghampiri Ibu, lalu berbicara. Dua
mode: `auto_start = true` (scene mandiri) & `false` (latar menu utama). `@export` grup Movement,
Bus, Pacing, Actors, Menu Background. `_draw()`/`_draw_path_markers()` pratinjau jalur di editor
(`@tool`). `_prepare_cutscene()`, `_play_drop_sequence()`, `_bus_arrive()`/`_bus_leave()`,
`_walk_path()`, `_start_monologue()`, `_start_fog_dialogue()`, `_finish_sequence()`. Data:
`prolog_monolog.dialogue`, `prolog_fog_monolog.dialogue`, `ui_dialogue_balloon.tscn`. Bekerja
sama dengan `DialogueManager`, `SceneManager`, `Player`, `Interactable` (Ibu), `ui_main_menu`.

#### `scripts/ui_epilog.gd` (160 baris, `Control`)
Epilog & kartu fakta (Prompt 14; Prompt 21: 3 varian epilog). Pilih varian berdasarkan
`saplings_planted` (ambang `ending.epilog_b_threshold`=6, `epilog_c_threshold`=10), putar
`.dialogue`, tampilkan kartu fakta ke-3, lalu ringkasan run. `pick_epilog_path()`,
`_start_epilog()`, `_on_dialogue_ended()`, `_show_facts()`, `_show_card()`, `_finish()`. Data:
`facts/karhutla.json`, `balance.json` §`ending`.

#### `scripts/ui_end_summary.gd` (72 baris, `Control`)
Ringkasan run sebelum layar TAMAT (Prompt 21 bagian C). Menampilkan `GameState.run_stats`
(sawit dicabut, bibit ditanam, kamera, bukti, terlihat, gagal, waktu) + peringkat A/B/C.
`_populate()`, `_add_row()`, `_format_time()` (MM:SS), `_rank_letter()` (ambang dari `ending`).

#### `scripts/ui_end_screen.gd` (25 baris, `Control`)
Layar akhir "TAMAT" + subjudul "Hutan mulai pulih." + tombol kembali ke menu utama.

#### `scripts/ui_boss_defeat.gd` (37 baris, `Control`)
Scene kalah boss "oknum menang". Setelah tombol ditekan: set meta `last_fail_pending = true` lalu
ke `lvl_village` agar toast + dialog Ibu dari alur gagal dimainkan. Menyatukan alur kalah boss
dengan alur gagal biasa (Prompt 08).

#### `scripts/ui_fail_toast.gd` (39 baris, `CanvasLayer`)
Toast singkat setelah gagal; di-instansiasi `fail_handler` di desa, diputar ~3 detik lalu emit
`finished`. Pemisahan sementara (self-free) agar tidak permanen di scene.

#### `scripts/ui_fact_card.gd` (44 baris, `CanvasLayer`)
Satu kartu fakta karhutla; tombol "Lanjut" emit `advanced`. `show_fact(fact, next_text)`;
`_unhandled_input()` (Esc). Dipakai ulang oleh `ui_epilog` & pengambilan bukti.

#### `scripts/ui_forest_health_bar.gd` (25 baris, `CanvasLayer`)
Bar Forest Health (0–100) + label nilai; `bar.max_value = GameState.FOREST_HEALTH_MAX`; connect
`forest_health_changed`. Semua ambang dari `GameState` (tanpa hardcode).

#### `scripts/ui_phase_overlay.gd` (64 baris, `CanvasLayer`)
Overlay tint warna per fase (`balance.json` §`phase_tint`) + label fase; `_apply_phase()`,
`_on_phase_changed()`; `_on_phase_changed_hook()` sengaja kosong sebagai titik perluasan.

#### `scripts/ui_tutorial_hint.gd` (163 baris, `CanvasLayer`)
Petunjuk kontekstual sekali-tampil per run; teks & durasi dari `tutorial.json`. `set_hints_enabled()`,
`_request()`, `_show_next()`, `_on_tutorial_event()`, `_on_stats_changed()` (ambang sanity/HP
rendah). Penanda `_seen` di meta GameState bertahan lintas scene.

#### `scripts/ui_name_input.gd` (57 baris, `CanvasLayer`)
Popup input nama di awal prolog (Prompt 25); prefill "Disa"; validasi via
`GameState.sanitize_player_name()`; modal (tahan ESC), emit `submitted` lalu `queue_free()`.

#### `scripts/ui_camera_monitor.gd` — lihat §6.8 (di atas).

---

## 7. Folder `scenes/` (88 scene)

Semua scene Godot 4; banyak memakai placeholder `ColorRect`+`Label` (D-008) dengan slot
`@export texture*` untuk swap aset. Sub-resource `AtlasTexture` (pemotongan spritesheet) tidak
didaftar satu per satu.

### 7.1 `scenes/characters/`

| Scene | Root | Script | Grup | Isi & fungsi |
|---|---|---|---|---|
| `player.tscn` (840 baris) | `Player` (CharacterBody2D) | `player.gd`; `interaction_area.gd` (anak) | — | AnimatedSprite2D (Disa: idle/movement/flashlight/working), Sprite, Placeholder, CollisionShape2D, Camera2D, InteractionArea, FlashlightLight (PointLight2D + Beam), prompt; dipakai semua level. |
| `npc_ibu.tscn` | `Ibu` (Area2D) | `npc_dialog.gd` (dialog `prolog.dialogue`) | `["npc_ibu"]` | AnimatedSprite2D Ibu, SolidBody; dipakai prolog/village. |
| `npc_shop.tscn` | `Shop` (Area2D) | `npc_shop.gd` (`ui_shop.tscn`, `rasman_first.dialogue`) | — | Rasman; dipakai `lvl_pre_l1`, `lvl_village`, `lvl_test_a`. |
| `npc_musuh.tscn` | `Warga` (Area2D) | `npc_dialog.gd` | — | NPC varian "penjaga"; tak ditemukan referensi langsung. |
| `npc_warga_cewe.tscn` | `Warga` (Area2D) | `npc_dialog.gd` | — | Warga perempuan; dipakai `lvl_prolog2`. |
| `npc_warga_cowo.tscn` | `Warga` (Area2D) | `npc_dialog.gd` | — | Warga laki-laki varian; tak ditemukan referensi langsung. |
| `npc_warga_laki.tscn` | `Warga` (Area2D) | `npc_dialog.gd` | — | Warga laki-laki; dipakai `lvl_prolog2`. |

### 7.2 `scenes/enemies/`

| Scene | Root | Script | Isi & fungsi |
|---|---|---|---|
| `enemy_patrol.tscn` | `EnemyPatrol` (CharacterBody2D, motion_mode=1) | `enemy_patrol.gd` | DetectionIndicator ("!"/"?"/Meter), NavAgent, VisionArea (CollisionPolygon2D), RayCast2D, VisionCone, Flashlight. Dipakai `LEVEL_1/2/3`, `lvl_test_iso`, `hallucination_director`. |
| `enemy_guardian.tscn` | `EnemyGuardian` (Node2D) | `enemy_guardian.gd` | Sprite (hidden), Placeholder (Shadow/Body/Label "PENJAGA HUTAN"), SignSfx. Dipakai `guardian_spawner`, `boss_ghost_effects`. |
| `boss_makelar.tscn` | `BossMakelar` (CharacterBody2D, motion_mode=1) | `boss_makelar.gd` | Sprite, Placeholder (merah), CollisionShape2D, NavAgent, instance `ui_boss_bar.tscn`. Dipakai `lvl_3`. |

### 7.3 `scenes/environment/` (dekor & objek)

| Scene | Root | Script | Fungsi |
|---|---|---|---|
| `env_altar.tscn` | `Altar` (Area2D) | `env_altar.gd` | Altar ritual (RitualProgress, MessageLabel). |
| `env_palm_oil.tscn` | `PalmOil` (Area2D) | `env_palm_oil.gd` | Sawit dicabut (progress bar); dipakai `LEVEL_1/2/3`, `lvl_pre_l1`. |
| `env_soil_patch.tscn` | `SoilPatch` (Area2D) | `env_soil_patch.gd` | Petak tanah menanam; dipakai `env_palm_oil`. |
| `env_tree_sapling.tscn` | `TreeSapling` (Area2D) | `env_tree_sapling.gd` | Bibit hasil tanam; dipakai `env_soil_patch`. |
| `env_tree.tscn` | `Tree` (StaticBody2D) | `env_tree.gd` | Pohon asli (5 varian); dipakai `LEVEL_*`, `village_map`, `lvl_pre_l1`. |
| `env_dry_tree.tscn` | `DryTree` (StaticBody2D) | — | Pohon kering/gosong; dipakai `LEVEL_*`. |
| `env_bush.tscn` | `Bush` (Area2D, layer 2) | `env_bush.gd` | Semak sembunyi (variant); dipakai `village_map`, `lvl_test_iso`. |
| `env_bush_forest.tscn` | `Bush` (Area2D, layer 2) | `env_bush.gd` | Semak hutan besar; dipakai `LEVEL_1/2`. |
| `env_house.tscn` | `House` (StaticBody2D) | `env_house.gd` | Rumah (9 varian, Door); dipakai `village_map`. |
| `env_campfire.tscn` / `env_campfire_animated.tscn` | `Campfire` (StaticBody2D) | `env_campfire.gd` | Api unggun (+cahaya); dipakai `village_map`, `LEVEL_*`. |
| `env_lamp.tscn` | `Lamp` (StaticBody2D) | `env_lamp.gd` | Lampu jalan (malam); dipakai `village_map`. |
| `env_park_lamp.tscn` | `ParkLamp` (StaticBody2D) | `env_lamp.gd` | Lampu taman; dipakai `LEVEL_1/2`. |
| `env_phase_trigger.tscn` | `PhaseTrigger` (Area2D) | `env_phase_trigger.gd` | Trigger ganti fase; dipakai scene uji. |
| `env_level_exit.tscn` | `LevelExit` (Area2D) | `env_level_exit.gd` | Pintu pindah level; dipakai scene uji. |
| `env_level_gate.tscn` | `LevelGate` (Area2D) | `env_level_gate.gd` | Gerbang level zona; dipakai `lvl_pre_l1/prolog2/village`. |
| `env_fog_overlay.tscn` | `EnvFogOverlay` (CanvasLayer) | — | Overlay kabut (ShaderMaterial FBM); dipakai `lvl_prolog`. |
| `env_interact_dummy.tscn` | `InteractDummy` (Area2D) | `interactable.gd` | Objek interaksi uji. |
| `env_barrel.tscn`, `env_bench_1/2`, `env_chair`, `env_crate`, `env_fence_1/2`, `env_hay`, `env_mailbox`, `env_power_pole`, `env_scarecrow`, `env_bus_station` | StaticBody2D | — | Dekor/penghalang desa & level. |

### 7.4 `scenes/hud/`

| Scene | Root | Script | Fungsi |
|---|---|---|---|
| `ui_hud.tscn` | `UIHud` (CanvasLayer 4) | `ui_hud.gd` | HUD utama (bar sanity/HP, hint, damage flash, vignette, whisper, toast, jumpscare, hotbar); anak `FailHandler`. |
| `ui_objectives.tscn` | `UIObjectives` (CanvasLayer 4) | — | Panel daftar objektif (Board + List). |
| `ui_forest_health_bar.tscn` | `ForestHealthBar` (CanvasLayer 5) | `ui_forest_health_bar.gd` | Bar Forest Health. |
| `ui_phase_overlay.tscn` | `PhaseOverlay` (CanvasLayer 5) | `ui_phase_overlay.gd` | Tint fase + label. |
| `ui_boss_bar.tscn` | `BossBar` (CanvasLayer 5) | — | Bar keberanian + timer boss. |
| `ui_interact_prompt.tscn` | `InteractPrompt` (CanvasLayer 5) | — | Label "[E] …". |
| `ui_fail_toast.tscn` | `UIFailToast` (CanvasLayer 50) | `ui_fail_toast.gd` | Toast pingsan. |
| `ui_tutorial_hint.tscn` | `UITutorialHint` (CanvasLayer 20) | `ui_tutorial_hint.gd` | Hint tutorial. |

### 7.5 `scenes/items/`

| Scene | Root | Script | Fungsi |
|---|---|---|---|
| `env_camera_spot.tscn` | `CameraSpot` (Area2D) | `env_camera_spot.gd` | Titik pasang kamera (grup `camera_spots`). |
| `env_evidence.tscn` | `Evidence` (Area2D) | `env_evidence.gd` | Bukti yang diperiksa. |

### 7.6 `scenes/levels/` (perakitan level & scene uji)

| Scene | Root (instance) | Isi penting & fungsi |
|---|---|---|
| `lvl_1.tscn` | `Lvl1` ← `LEVEL_1.tscn` | Player, GuardianSpawner (kuntilanak, attack off, roam on), SurvivalNeeds, HallucinationDirector, OccluderFade, EnemyPatrol1. Level 1 (hutan terbakar). |
| `lvl_2.tscn` | `Lvl2` ← `LEVEL_2.tscn` | LevelObjectives (`lvl_2_objectives.json`, `start_phase=1`, exit `lvl_3`), UIObjectives, ObjectiveHint, HUD, InventoryUI, EnvDarkness, PhaseOverlay, TutorialHint, GuardianSpawner (genderuwo, attack on), NpcBriefing (`lvl2_intro.dialogue`), SurvivalNeeds, HallucinationDirector. |
| `lvl_3.tscn` | `Lvl3` ← `LEVEL_3.tscn` | LevelObjectives (`lvl_3_objectives.json`, exit `lvl_epilog`), GuardianSpawner, Boss (`boss_makelar`), SesajenRamSite, BossGhostEffects (`require_circle=false`), BossEncounterDirector. Level 3 (boss ritual). |
| `lvl_village.tscn` | `LvlVillage` ← `village_map.tscn` | Ibu (`state_aware`), Shop, FailHandler, NpcMission (`lvl1_intro`), NpcWage (`lvl1_wage`), gerbang ke `lvl_1/2/3`, InventoryUI, AudioCues. Hub desa. |
| `lvl_prolog2.tscn` | `LvlProlog2` ← `village_map.tscn` | Player, Ibu (`prolog2_ibu_after`), PrologVillage (`advance_to_village=false`), 4 warga, gerbang, AudioCues. Prolog 2. |
| `lvl_prolog.tscn` | `LvlProlog` (Node2D) | script `ui_prolog.gd`; Bus, Ibu (disabled), Player + CutsceneCamera, WalkPath, BusEntry/ExitPath, FogOverlay, ChapterLabel "PROLOG". Adegan prolog sinematik. |
| `lvl_pre_l1.tscn` | `LvlPreL1` (Node2D) | PreLevel1Forest (`pre_level1_forest.gd`), 15 pohon, TunasSawit (`env_palm_oil`), Rasman (`npc_shop`, tersembunyi), GateExit (`pre_l1_ready`). Koridor pra-L1. |
| `lvl_boss_defeat.tscn` | `LvlBossDefeat` (Control) | `ui_boss_defeat.gd`. Layar kalah boss. |
| `lvl_epilog.tscn` | `LvlEpilog` (Control) | `ui_epilog.gd`; AudioCues. Epilog. |
| `lvl_test_a.tscn` / `lvl_test_b.tscn` | Node2D | Level uji A↔B (fase, toko, inventory, pintu). |
| `lvl_test_iso.tscn` | `TestIso` (Node2D, y_sort) | Scene uji isometrik semua sistem (tile 64×32, patroli, guardian, dummy interaksi). |
| `lvl_sprint1_demo.tscn` | `LvlSprint1Demo` (Node2D, y_sort) | Demo Sprint 1 (tile iso, main menu, trigger fase). |
| `lvl_hello.tscn` | `root` (Node2D) | Scene hello world awal. |

### 7.7 `scenes/maps/` (data peta mentah)

| Scene | Root | Node | Scripts | Fungsi |
|---|---|---|---|---|
| `LEVEL_1.tscn` | `Level1` (Node2D) | ±185 | `level_1_setup.gd`, `nav_region_builder.gd`, `interactable.gd`, `level_objectives.gd`, `objective_hint.gd` | Peta hutan L1: TileMapLayer, pohon/sawit (`l1_palm`), kamera (`l1_camera`), bukti (`l1_evidence`), EnemyPatrol1, HUD, dll. |
| `LEVEL_2.tscn` | `Level1` (Node2D) | ±257 | sama | Peta hutan L2 (root bernama `Level1`, di-override `lvl_2.tscn`). |
| `LEVEL_3.tscn` | `Level1` (Node2D) | ±257 | sama | Peta hutan L3 (arena boss). |
| `village_map.tscn` | `VillageMap` (Node2D, y_sort) | ±96 | — | Peta desa (rumah, pagar, lampu, pohon, semak, kotak surat). |

### 7.8 `scenes/system/` (node sistem)

| Scene | Root | Script | Fungsi |
|---|---|---|---|
| `audio_cues.tscn` | `AudioCues` (Node) | `audio_cue.gd` | Bank audio terpusat + kanal Music/Ambient/Sfx. |
| `env_darkness.tscn` | `EnvDarkness` (CanvasModulate) | `env_darkness.gd` | Penggelap suasana. |
| `forest_recovery.tscn` | `ForestRecovery` (Node, grup `forest_recovery`) | `forest_recovery.gd` | Pemulihan visual hutan. |
| `hallucination_director.tscn` | `HallucinationDirector` (Node) | `hallucination_director.gd` | Sutradara halusinasi. |
| `occluder_fade.tscn` | `OccluderFade` (Area2D, grup `occluders`) | `occluder_fade.gd` | Memudarkan penghalang pandang. |
| `ritual_circle.tscn` | `RitualCircle` (Area2D) | `ritual_circle.gd` | Lingkaran ritual boss. |
| `survival_needs.tscn` | `SurvivalNeeds` (Node) | `survival_needs.gd` | Kebutuhan survival. |

### 7.9 `scenes/ui/`

| Scene | Root | Script | Fungsi |
|---|---|---|---|
| `ui_main_menu.tscn` | `UIMainMenu` (Control) | `ui_main_menu.gd` | **Scene utama**; latar = `lvl_prolog` di SubViewport; tombol menu; `UIOptions`, `SaveMenu`, `ContinueConfirm`. |
| `ui_dialogue_balloon.tscn` | `DialogueBalloon` (CanvasLayer 100) | `ui_dialogue_balloon.gd` | Balon dialog (portret, label, respons); dipakai semua NPC. |
| `ui_pause.tscn` | `UIPause` (CanvasLayer 90, grup `pause_menu`) | `ui_pause.gd` | Menu jeda. |
| `ui_options.tscn` | `UIOptions` (CanvasLayer 95, theme settings) | `ui_options.gd` | Panel pengaturan. |
| `ui_save_menu.tscn` | `UISaveMenu` (CanvasLayer 95) | `ui_save_menu.gd` | Menu simpan/muat. |
| `ui_confirm_popup.tscn` | `UIConfirmPopup` (Control) | `ui_confirm_popup.gd` | Popup konfirmasi generik. |
| `ui_inventory.tscn` | `InventoryUI` (CanvasLayer 6) | `ui_inventory.gd` | Inventory + hotbar. |
| `ui_shop.tscn` | `ShopUI` (CanvasLayer 6) | `ui_shop.gd` | Toko Rasman. |
| `ui_fact_card.tscn` | `UIFactCard` (CanvasLayer 20) | `ui_fact_card.gd` | Kartu fakta karhutla. |
| `ui_camera_monitor.tscn` | `CameraMonitor` (CanvasLayer 25) | `ui_camera_monitor.gd` | Monitor kamera tablet. |
| `ui_name_input.tscn` | `UINameInput` (CanvasLayer 120) | `ui_name_input.gd` | Input nama pemain. |
| `ui_end_screen.tscn` | `UIEndScreen` (Control) | `ui_end_screen.gd` | Layar TAMAT. |
| `ui_end_summary.tscn` | `UIEndSummary` (Control) | `ui_end_summary.gd` | Ringkasan perjalanan. |

---

## 8. Folder `data/`

Pemisahan data dari kode diwajibkan **D-011** & AGENTS §2 (data-driven). Ini memungkinkan
tuning/edisi tanpa menyentuh logika.

### 8.1 `data/balance.json`
Satu sumber seluruh angka keseimbangan. Bagian utama: `phase_tint`, `phase_modulate`, `harvest`,
`inventory` (`capacity`=8), `wage` (`amount`=30), `flashlight`, `stats`, `survival`,
`hallucination`, `tutorial`, `stealth`, `checkpoint`, `fail`, `forest_recovery`, `ending`,
`hint`, `audio`, `dialog`, `feedback`, `level_1`, `guardian`, `boss`, `levels.lvl_2`,
`levels.lvl_3`. Konsumen (via grep) ±25 skrip: `player.gd`, `enemy_patrol.gd`,
`enemy_guardian.gd`, `boss_makelar.gd`, `boss_ghost_effects.gd`, `env_*`, `ui_hud.gd`,
`ui_phase_overlay.gd`, `ui_epilog.gd`, `ui_end_summary.gd`, `fail_handler.gd`,
`hallucination_director.gd`, `guardian_spawner.gd`, `forest_recovery.gd`, `objective_hint.gd`,
`occluder_fade.gd`, `audio_cue.gd`, `sesajen_ram_site.gd`, `survival_needs.gd`,
`ui_dialogue_balloon.gd`, `level_objectives.gd`, `ui_main_menu.gd`.

### 8.2 `data/guardians.json`
Identitas varian penjaga hutan (D-014): `kuntilanak`, `genderuwo`, `pocong`, `boss_placeholder`
(nama, warna placeholder, speed, damage). Konsumen: `guardian_spawner.gd`, `enemy_guardian.gd`,
`boss_ghost_effects.gd`.

### 8.3 `data/levels.json`
Peta id level → path scene (`prolog`, `village`, `lvl_1`, `lvl_2`, `lvl_3`, `epilog`, `prolog2`,
`pre_l1`, plus id uji `lvl_test_a`/`lvl_test_b`). Konsumen: `scene_manager.gd`, `ui_main_menu.gd`
(smoke), `env_level_exit.gd`/`env_level_gate.gd`, `save_manager.gd`.

### 8.4 `data/items/items.json`
Protoset item GLoot + metadata. 7 item: `bibit`, `obat`, `perbekalan`, `sesajen`, `senter`,
`baterai`, `tablet`; tiap item punya `image`, `use` (`plant`/`medicine`/`supplies`/`ritual`/
`flashlight`/`battery`/`tablet`), `price`, `max_stack`. Konsumen: `ui_shop.gd`,
`ui_inventory.gd`, `ui_hud.gd`, `game_state.gd`. **Catatan:** `docs/ECONOMY.md` masih menyebut 5
item + penghapusan `baterai` (versi lama; data aktual memuat `baterai` & `tablet`).

### 8.5 `data/levels/lvl_{1,2,3}_objectives.json`
Daftar objektif per level; struktur seragam: 4 objektif (`camera`, `evidence`, `palm`, `sapling`)
dengan `id/group/balance_key/fact_on_collect/source/label/count/required`. Konsumen:
`level_objectives.gd`, `objective_hint.gd`.

### 8.6 `data/facts/karhutla.json`
3 kartu fakta karhutla (teks `[PLACEHOLDER — Game Research]`, AGENTS §4.7). Konsumen:
`ui_epilog.gd`, `ui_fact_card.gd`, `level_objectives.gd`. Konten ditulis Game Research; agent
dilarang mengarang fakta.

### 8.7 `data/tutorial.json`
6 petunjuk kontekstual onboarding (teks & durasi). Konsumen: `ui_hud.gd`, `ui_tutorial_hint.gd`.

### 8.8 `data/portraits.tres`
Pustaka potret dialog (`DialogPortraitLibrary`). Kunci `Karakter/ekspresi`
(Disa/Ibu/Rasman/Warga Cewe/Warga Laki × flat/happy/angry/confused). Konsumen:
`ui_dialogue_balloon.gd`, scene `ui_dialogue_balloon.tscn`.

### 8.9 `data/themes/settings_theme.tres`
`Theme` UI untuk layar Opsi (stylebox dari `assets/HUD/settings_hud/*.png`). Dipakai
`ui_options.tscn` via `@export theme`.

### 8.10 `data/dialog/*.dialogue` (25 berkas)
Format Dialogue Manager (GDSU): `~ start`, `=> END`, tag `[#portrait=...]`, baris aksi
`do GameState...()`, kondisi `if GameState.has_meta(...)`, variabel `{{GameState.player_name}}`,
pilihan `- ` + `set`.

- **Prolog/desa:** `prolog.dialogue` (kedatangan + `ask_player_name()`), `prolog_fog_monolog.dialogue`,
  `prolog_monolog.dialogue`, `prolog2_ibu_after.dialogue`, `phase_choice.dialogue`,
  `village_ibu_first.dialogue`, `village_ibu_after_l1.dialogue`, `village_ibu_after_fail.dialogue`,
  `pre_l1_monolog.dialogue`, `pre_l1_surprise.dialogue`, `rasman_first.dialogue`,
  `lvl1_wage.dialogue` (`grant_wage()`), `lvl1_intro.dialogue`, `lvl1_next.dialogue`,
  `fail.dialogue`, `warga_laki_1/2.dialogue`, `warga_cewe_1/2.dialogue`.
- **Level 2–3 & epilog:** `lvl2_intro.dialogue`, `lvl2_next.dialogue`, `epilog.dialogue` (lama),
  `epilog_a/b/c.dialogue` (3 varian ending berdasar `saplings_planted`).

Semua otomatis terdaftar di `project.godot` `locale/translations_pot_files` oleh importer
Dialogue Manager.

---

## 9. Folder `assets/`

Seluruh aset visual/audio. `assets/final/` masih kosong (berisi `.gitkeep`) — penanda tempat aset
final per kategori (`audio`, `characters`, `enemies`, `env`, `items`, `npc`, `tiles`, `ui`).

| Folder | Isi | Dipakai untuk |
|---|---|---|
| `assets/bgm/` | `BGM_JAZZ_HORROR.wav` | Musik latar (bus `Music`). |
| `assets/buildings/` | rumah, pagar, bangku, tong, tiang listrik, halte, lampu, scarecrow. | Prolog/desa/level (`env_*`). |
| `assets/bus/` | `Bus1.png`, `Bus2.png` | Adegan prolog. |
| `assets/Disa/` | idle, movement, portrait, flashlight, working. | Sprite & portrait Disa. |
| `assets/Environments/` | awan, bulan, matahari, asap, bunga, tanah kosong. | Dekor langit/lingkungan. |
| `assets/Fonts/Architects_Daughter/` | `ArchitectsDaughter-Regular.ttf` + lisensi. | Font tema UI. |
| `assets/HUD/` | tombol menu, board dialog, inventory, popup, settings_hud, status-bar. | Antarmuka. |
| `assets/Ibu/`, `assets/Rasman/`, `assets/Warga-cewe/`, `assets/Warga-laki/` | sprite/portrait NPC. | NPC desa. |
| `assets/isometric_tiles/` | tile grass & path. | TileSet peta (isometrik). |
| `assets/items/` | ikon item (bibit, sawit, obat, kamera, bukti, dll.). | Inventory & hotbar. |
| `assets/NPC/` | NPC umum + `boss/`, `guard/`, `kunti/`. | Karakter NPC & musuh. |
| `assets/Penjaga/` | sprite penjaga hutan. | `enemy_guardian`. |
| `assets/Plants/` | sawit/pohon/tanah kosong. | Objek tanam & sawit. |
| `assets/sfx/` | efek suara. | Bus `SFX`. |
| `assets/placeholders/` | placeholder generik (mis. `tile_iso_64x32.png`). | Fallback visual. |
| `assets/final/*` | (kosong, `.gitkeep`). | Target aset final per kategori. |

**Kenapa begitu.** Pemisahan `assets/final` vs folder kerja memudahkan prosedur swap aset:
ilustrator menaruh file final di `assets/final/<kategori>/`, lalu tim mengganti tekstur lewat
slot `@export` tanpa menyentuh logika (`docs/ASSET_SWAP_GUIDE.md`).

---

## 10. Folder `addons/`

- **`addons/dialogue_manager/`** — **Dialogue Manager 4.2.0** (Nathan Hoad). `plugin.cfg`:
  `version="4.2.0"`, `script="plugin.gd"`. Fungsi: parser `.dialogue` (GDSU), balon dialog
  (`DialogueLabel`, `DialogueResponsesMenu`), baris aksi `do`, `get_next_dialogue_line` (dipakai
  tombol "Lewati semua"). Terverifikasi aktif di Godot 4.7.2 (PROGRESS Prompt 03).
- **`addons/gloot/`** — **GLoot 3.0.2** (Peter Kish). `plugin.cfg`: `version="3.0.2"`,
  `script="gloot.gd"`. Fungsi: protoset item JSON + inventory runtime (dibuat runtime di bawah
  autoload `GameState` tanpa autoload baru — D-010/AS-022). Terverifikasi aktif (Prompt 07).
  Catatan: GLoot 3.0.2 tidak punya sinyal `item_stack_changed` → memakai
  `Inventory.item_property_changed` (AS-043).

Keduanya diaktifkan di `project.godot` `[editor_plugins]`. AGENTS §5: agent boleh memverifikasi
kompatibilitas tetapi **tanya user sebelum mengganti** addon.

---

## 11. Folder `docs/`

| Berkas | Isi |
|---|---|
| `GDD.md` | Sumber kebenaran desain; ekstraksi teks setia dari PDF (izin user, AS-002). |
| `RINGKASAN_PROYEK.md` | Ringkasan proyek/status (50 KB). |
| `HANDOVER.md` | Dokumen penyerahan (build, versi addon, alur). |
| `ECONOMY.md` | Audit ekonomi (harga item, upah, snapshot aman). Versi lama (5 item) — tak sinkron data aktual. |
| `PLAYER_FLASHLIGHT_HOTBAR.md` | Rincian D-020..D-024, AS-091..AS-104 (sprint/senter/hotbar). |
| `DIALOG_PORTRAITS.md` | Panduan potret ekspresi per baris dialog. |
| `ASSET_SWAP_GUIDE.md` | Panduan swap aset untuk manusia (ramah pemula Godot). |
| `PLAYTEST_KIT.md` | Kit playtest. |
| `HUMAN_CHECK.md` | Checklist uji tangan (H-01..H-32). |
| `QA_SPRINT1.md`, `QA_SPRINT2.md`, `QA_FINAL.md`, `QA_FINAL2.md` | Laporan QA tiap tahap. |
| `TEST_WINDOWS.md` | Catatan uji build Windows. |
| `logs/` | Log ringkas + screenshot tiap prompt (`NN_nama.txt`/`.png`); ada `.gdignore`. |
| `DOKUMENTASI_LENGKAP.md` | **Dokumen ini** — dokumentasi menyeluruh semua file/folder. |
| `Sir I want my forest back Dokumen Perencanaan & Konteks Game.pdf` | PDF perencanaan asli (sumber `GDD.md`). |

---

## 12. Folder `prompts/`

18 berkas prompt (00–17). Tiap prompt berawalan header wajib: *"Baca AGENTS.md, PROGRESS.md,
DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan
dan jangan lanjut."*

| # | Judul | Fitur | DoD ringkas |
|---|---|---|---|
| 00 | Setup Sprint 0 | MCP smoke, Git, `.gitignore`, struktur folder, autoload stub, hello world | Godot 4.7.x terverifikasi; tool MCP dicocokkan; scene jalan tanpa error. |
| 01 | Player Movement | `player.tscn`, gerak 8 arah + Y×0.5, jalan/jongkok, tileset 64×32 | Gerak mulus, Y-sort benar, tanpa error. |
| 02 | Interaction Base | `Interactable`/`InteractionArea`/`ui_interact_prompt`/dummy, `hold_duration` | Pilih target terdekat, tekan/hold berfungsi. |
| 03 | Dialog System | Dialogue Manager, `prolog.dialogue`, `ui_dialogue_balloon`, `npc_ibu`, sinyal dialog | Dialog buka/tutup/pilihan; player beku. |
| 04 | Scene Loader | `SceneManager.change_scene` + fade, `levels.json`, `env_level_exit` | Transisi bolak-balik mulus, GameState tak reset. |
| 05 | Day Phase | Enum fase + `set_phase`, `env_phase_trigger`, `ui_phase_overlay` | Perpindahan fase; sinyal tepat sekali. |
| 06 | Harvest & Plant | `env_palm_oil`, `env_soil_patch`, `env_tree_sapling`, `forest_health`, bar | Cabut→tanah→tanam→Forest Health naik. |
| 07 | Inventory & Shop | GLoot + `items.json` + `ui_inventory`; `npc_shop`/`ui_shop` + upah | Inventory terbatas, beli memotong uang, snapshot aman D-012. |
| 08 | Sanity/HP & Fail/Retry | `GameState.sanity/hp` + API, `ui_hud`, fail→desa→retry | Fail/retry sesuai D-012; HUD tampil. |
| 09 | Stealth Base | `enemy_patrol` (kerucut + LOS + meter), `env_bush`, reaksi noise | Deteksi melambat saat jongkok; spotted→damage→cooldown. |
| 10 | Level 1 | `lvl_1` 4 zona, 2 kamera, bukti, cabut/tanam, patroli, `level_objectives` | Level 1 tamat end-to-end; objektif terhitung. |
| 11 | Guardian | `recklessness`, `guardians.json`, `enemy_guardian` fase tanda/serang | L1 hanya tanda; spike recklessness memicu serang. |
| 12 | Level 2 | `lvl_2` 5 zona, patroli, `lvl_2_objectives.json`, attack on | Level 2 tamat; reuse sistem. |
| 13 | Boss Level 3 | Arena + `boss_makelar`; `env_altar` ritual; hantu mengganggu boss | Ritual selesai → boss kalah; timer habis → gagal+retry. |
| 14 | Ending, Epilog, Menu & Pause | `ui_main_menu`, `ui_pause`, `lvl_epilog`, kartu fakta, layar akhir | Menu/pause berfungsi; epilog + kartu fakta tampil. |
| 15 | QA Sprint 1 | `lvl_sprint1_demo`, checklist, perbaikan bug | Checklist lulus; berhenti menunggu review manusia. |
| 16 | QA Sprint 2 | Level 1 end-to-end, `QA_SPRINT2.md`, skenario edge | Harness lulus; berhenti menunggu review. |
| 17 | Build & Export | Regresi penuh → `export_presets.cfg` Windows+Linux | Build Linux diuji; Windows tergekspor; regresi lulus. |

Urutan eksekusi disarankan (`README_prompts.md`):
`00→01→02→03→04→05→15(QA S1)→06→07→08→09→10→16(QA S2)→11→12→13→14→17`.

---

## 13. Folder `qa_tmp/` dan `builds/`

### 13.1 `qa_tmp/`
Direktori **scratch QA** (diabaikan Git, ±370 berkas): skrip probe `.gd`/`.tscn`
(`probe_*.gd`, `lvl23_driver.gd`, `mm_driver.gd`), skrip analisis Python (`*.py`), screenshot
`*.png`, log `*.log`, dan backup scene. Dipakai untuk memverifikasi mekanik (spawn, y-sort,
inventori, portrait, popup) tanpa mengotori repo. **Bukan bagian runtime game.**

### 13.2 `builds/`
Hasil ekspor: `builds/windows/sir_i_want_my_forest_back.exe` &
`builds/linux/sir_i_want_my_forest_back.x86_64`. Diabaikan Git.

---

## 14. Peta Ketergantungan & Alur Data

### 14.1 Alur state global
```
Input/aksi pemain ──► skrip gameplay ──► GameState (state global)
                                        │  emit SignalBus / sinyal internal
                                        ▼
                                 UI (HUD, inventory, shop, dll.) menyegarkan tampilan
SaveManager ── serialize_run()/apply_run() ──► user://saves/*.json
```

### 14.2 Alur stealth
```
player.gd (noise walk/sprint, is_hidden, is_sprinting)
   │ noise_emitted
   ▼
enemy_patrol.gd (kerucut pandang + LOS + meter deteksi; investigasi suara; chase)
   │ player_spotted / stats_changed
   ▼
GameState (statistik, sanity) ──► fail_handler (gagal → retry)
enemy_guardian.gd (recklessness → SIGN/ATTACK/ROAM) ──► jumpscare, sanity damage
```

### 14.3 Alur harvest & Forest Health
```
env_palm_oil (hold E) ──► world_state {palm, removed} + noise_emitted ──► env_soil_patch
env_soil_patch (consume_seed) ──► GameState.add_forest_health ──► forest_health_changed
   └─► forest_recovery (tint/partikel) + ui_forest_health_bar + level_objectives (progress)
env_tree_sapling (terinjak) ──► sapling_trampled ──► recklessness naik ──► penjaga hutan
```

### 14.4 Alur boss Level 3
```
BossEncounterDirector (objektif selesai) ──► aktifkan boss_makelar + arm SesajenRamSite
env_altar / sesajen_ram_site ──► ritual_completed
   └─► boss_ghost_effects (spawn enemy_guardian, orbit, drain_courage)
boss_makelar (courage 0) ──► boss_defeated ──► fail_handler → lvl_epilog → end summary → end screen
boss_makelar (HP Disa 0 / timer habis) ──► boss_player_defeated ──► lvl_boss_defeat → ulangi via desa
```

### 14.5 Alur prolog & transisi level
```
ui_main_menu (latar lvl_prolog) ──► Mulai ──► lvl_prolog (ui_prolog.gd) ──► lvl_prolog2
   (prolog_village.gd auto-walk + dialog + input nama) ──► lvl_village
   ──► lvl_pre_l1 (pre_level1_forest.gd, Rasman beri senter) ──► lvl_1 (LEVEL_1)
   ──► lvl_village (upah) ──► lvl_2 (LEVEL_2) ──► lvl_village ──► lvl_3 (LEVEL_3) ──► lvl_epilog
Semua perpindahan via SceneManager (peta data/levels.json) + spawn point bergrup spawn_points.
```

---

## 15. Kesimpulan & Catatan

1. **Arsitektur bersih.** Empat autoload + satu addon mengelola state, sinyal, transisi, dan
   dialog. Gameplay/UI saling bicara lewat sinyal, memudahkan penambahan fitur tanpa membongkar
   banyak file.
2. **Data-driven penuh.** Angka, dialog, item, objektif, kartu fakta semua di `data/` (D-011),
   sehingga tuning & edisi konten tidak menyentuh kode.
3. **Placeholder terkelola.** Slot `@export texture` + `assets/final/` memudahkan swap aset final
   (`docs/ASSET_SWAP_GUIDE.md`) tanpa mengubah logika (D-008).
4. **Ketidaksesuaian dokumen yang diketahui.** `docs/ECONOMY.md` lebih tua dari data (5 vs 7
   item); `level_objectives.gd` melewati batas 100 LOC karena hook Prompt 19; `docs/` lain
   (`RINGKASAN_PROYEK.md`, `DECISIONS.md`, `PROGRESS.md`) adalah sumber status terkini.
5. **Utang teknis terdokumentasi.** Fitur "kamera pengintai dengan rekaman & alert meter"
   (GDD §6) masih ⬜ di `PROGRESS.md`; BUG-014 (`tutorial_seen` tidak direset) pernah tercatat.
6. **Konten cerita/fakta.** Semua teks cerita & kartu fakta masih `[PLACEHOLDER — Game Research]`
   (AGENTS §4.7) — ditulis & diverifikasi tim Game Research sebelum rilis.

> Dokumen ini dapat diperbarui kapan saja tanpa mengubah kode game. Jika struktur file/kode
> berubah signifikan, perbarui bagian terkait di sini mengikuti prosedur update dokumentasi di
> `AGENTS.md §8`.

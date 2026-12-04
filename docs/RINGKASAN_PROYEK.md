# RINGKASAN PROYEK — Sir I want my forest back

Dokumen ringkasan menyeluruh: arsitektur, struktur berkas, fungsi tiap berkas, alur game,
progress, bug, dan keputusan yang sudah diterapkan.

| Item | Nilai |
|---|---|
| Tanggal dokumen | 2026-12-01 |
| Sumber kebenaran desain | `docs/GDD.md` |
| Aturan kerja agent | `AGENTS.md` |
| Status proyek | **Fitur selesai (Sprint 0–3 + Prompt 18–22)** · regresi Prompt 22 **66/66 PASS** · **build Windows + Linux ter-export & smoke Linux `[SMOKE] OK`** (Prompt 22) · sisa butir rasa/visual ⏳ MANUSIA |
| Versi kandidat | v1.0.0 (tag dibuat manusia) |
| Engine | Godot **4.7.2 stable** (Flatpak `org.godotengine.Godot`, build `4.7.2.stable.flathub.ed1daf0bf`) |
| Renderer / resolusi | **Compatibility** (`gl_compatibility`, D-018) · 1280×720 · stretch `canvas_items`/`keep` |
| Bahasa | Teks game: Indonesia · Kode/nama variabel/node: Inggris |
| Target platform | Windows 10/11 x86_64 · Linux x86_64 |
| Ukuran kode | ±43 skrip gameplay/UI + 4 autoload · ±7.300 baris GDScript · 49 scene · 15 berkas dialog |
| Jumlah commit | 63 (11 branch lokal) |
| Branch aktif | `test/qa-final2` (belum di-merge ke `main`; branch fitur `feat/depth` di belakangnya) |

---

## 1. Ringkasan singkat

Game **stealth-survival isometrik 2D** tentang **Disa**, perempuan muda yang pulang kampung dan
mendapati hutannya dibakar untuk kebun sawit ilegal yang dibekingi oknum aparat. Pemain
menyelidiki diam-diam, mencabut sawit, menanam kembali pohon asli (Forest Health), menghindari
patroli dan penjaga hutan (hantu yang juga menyerang bila pemain ceroboh), lalu mengalahkan
makelar di Level 3 lewat ritual sesajen.

Struktur: **prolog + 3 level + epilog**, durasi ±25–30 menit. Semua visual & audio masih
**placeholder** (kebijakan `@export var texture: Texture2D`, `ColorRect` + `Label`); aset
hand-drawn menyusul. Semua teks/dialog/fakta masih bertanda `[PLACEHOLDER — Game Research]`.

---

## 2. Arsitektur

### 2.1 Lapisan sistem

```
┌──────────────────────────────────────────────────────────────────────┐
│ AUTOLOAD (D-010) — hidup lintas scene                                │
│   GameState    state global: fase hari, inventory, currency,         │
│                sanity/HP, Forest Health, recklessness, meta, snapshot │
│   SignalBus    katalog sinyal global (tanpa logika)                  │
│   SceneManager change_scene() + fade + spawn point                   │
│   SaveManager  STUB (hanya mencetak; game dirancang 1 sesi)           │
│   DialogueManager (addon) — menyelesaikan baris dialog               │
└──────────────────────────────────────────────────────────────────────┘
        ▲ sinyal / panggilan method            │ baca data
        │                                      ▼
┌──────────────────────────────────────────────────────────────────────┐
│ SKRIP GAMEPLAY (scripts/)                                            │
│   Sistem:  Interactable, InteractionArea, FailHandler,               │
│            level_objectives, guardian_spawner                        │
│   Entitas: player, enemy_patrol, enemy_guardian, boss_makelar,       │
│            boss_ghost_effects                                        │
│   Environment: env_palm_oil, env_soil_patch, env_tree_sapling,       │
│            env_bush, env_level_exit, env_phase_trigger, env_altar    │
│   NPC:     npc_shop, npc_dialog                                      │
│   UI:      ui_* (HUD, inventory, shop, dialog balloon, objectives,   │
│            menu, pause, boss bar, kartu fakta, layar akhir, toast)   │
└──────────────────────────────────────────────────────────────────────┘
        ▲ instans / @export
        │
┌──────────────────────────────────────────────────────────────────────┐
│ SCENE (scenes/) — 42 berkas .tscn                                    │
│   Alur:  lvl_prolog, lvl_village, lvl_1, lvl_2, lvl_3, lvl_epilog,   │
│          lvl_boss_defeat, ui_main_menu, ui_end_screen                │
│   Komponen: enemy_*, boss_*, env_*, npc_*, player, ui_*              │
│   Uji lama: lvl_hello, lvl_test_iso, lvl_test_a/b, lvl_sprint1_demo  │
└──────────────────────────────────────────────────────────────────────┘
        ▲ dibaca
        │
┌──────────────────────────────────────────────────────────────────────┐
│ DATA (data/) — data-driven (D-011)                                   │
│   balance.json          SEMUA angka balancing                        │
│   levels.json           id level → path scene                        │
│   levels/*_objectives.json  definisi objektif per level              │
│   items/items.json      protoset GLoot (nama, harga, stack)          │
│   guardians.json        varian penjaga hutan (D-014)                 │
│   facts/karhutla.json   3 kartu fakta (masih placeholder)            │
│   dialog/*.dialogue     naskah dialog (Dialogue Manager)             │
└──────────────────────────────────────────────────────────────────────┘
```

### 2.2 Pola arsitektur yang dipakai

| Pola | Wujud | Keputusan |
|---|---|---|
| **Data-driven** | Semua angka balancing ada di `data/balance.json`; item di `items.json`; varian hantu di `guardians.json`; objektif di `levels/*.json` | D-011, AGENTS §2 |
| **Event bus** | `autoload/signal_bus.gd` — gameplay/UI tidak saling mencari; UI & sistem mendengarkan sinyal (`phase_changed`, `stats_changed`, `forest_health_changed`, `dialog_started/ended`, `level_objectives_complete`, `ritual_completed`, `boss_defeated`, `boss_player_defeated`, `sapling_trampled`, `noise_emitted`) | D-017 |
| **Pewarisan interaksi** | Semua objek yang bisa dipakai pemain mewarisi `Interactable` (Area2D + `hold_duration` + prompt) | D-007, Prompt 02 |
| **Autoload stubs** | `SaveManager` sengaja stub (game 1 sesi) | D-010 |
| **Placeholder policy** | `@export var texture: Texture2D`; default `ColorRect` + `Label` / `icon.svg`; logika tidak menyimpan path tekstur | D-008, AGENTS §2 |
| **Freeze saat dialog** | Movement, inventory, shop, patroli, guardian, peluruhan recklessness semuanya berhenti saat `dialog_started` | D-017, AS-045, AS-049 |
| **Player per-scene** | `Player` di-instansiasi di **tiap** scene (bukan dipindah antar-scene); `SceneManager` memindahkannya ke `Marker2D` bergrup `spawn_points` | AS-012 |
| **Satu skrip, banyak level** | `level_objectives.gd` diparameterkan `@export` (objectives_path, balance_section, start_phase, exit_meta, exit_phase, exit_scene_path, exit_door_path) untuk L1 & L2 | AS-051 |

### 2.3 Input map (`project.godot`)

| Aksi | Tombol | Dipakai oleh |
|---|---|---|
| `move_up/down/left/right` | WASD + panah | `player.gd` |
| `crouch` | Ctrl / Shift | `player.gd` (stealth) |
| `interact` | E (tahan untuk aksi berdurasi) | `interaction_area.gd` |
| `inventory` | Tab | `ui_inventory.gd` |
| `use_medicine` | Q | `ui_hud.gd` |
| `pause` | Esc | `ui_pause.gd` |
| `debug_sanity` | F9 (hanya `OS.is_debug_build()`) | `ui_hud.gd` |

### 2.4 Addon

| Addon | Versi | Fungsi |
|---|---|---|
| `addons/dialogue_manager` | 4.2.0 | Parser `.dialogue`, balon dialog, baris `do` (mis. `GameState.grant_wage()`) |
| `addons/gloot` | 3.0.2 | Protoset item + `Inventory` runtime di bawah autoload `GameState` |

---

## 3. Struktur folder

```
sir-i-want-my-forest-back/
├── project.godot              konfigurasi engine (autoload, input map, main scene, resolusi)
├── export_presets.cfg         preset export Windows Desktop + Linux (Prompt 17)
├── icon.svg (+ .import)       ikon aplikasi export (placeholder, Prompt 17)
├── .gitignore                 abaikan .godot/, builds/, *.tmp, export_credentials.cfg, .mcp/
├── AGENTS.md                  aturan kerja agent (wajib dibaca setiap prompt)
├── PROGRESS.md                status tiap prompt/fitur per sprint
├── DECISIONS.md               keputusan (D-001…D-017) + asumsi sementara (AS-001…AS-067)
├── ASSETS.md                  daftar placeholder & target aset final (+ prosedur swap)
├── BUGS.md                    catatan bug (BUG-001…BUG-013)
├── OPEN_QUESTIONS.md          pertanyaan terbuka untuk user
├── README_prompts.md          daftar prompt & nama branch per sprint
├── autoload/                  4 autoload GDScript (GameState, SignalBus, SceneManager, SaveManager)
├── addons/                    dialogue_manager, gloot
├── scenes/                    42 scene: lvl_*, ui_*, env_*, npc_*, enemy_*, boss_*, player
├── scripts/                   33 skrip GDScript (gameplay, UI, sistem)
├── data/
│   ├── balance.json           SEMUA parameter balancing
│   ├── levels.json            id level → path scene
│   ├── levels/                lvl_1_objectives.json, lvl_2_objectives.json
│   ├── items/items.json       protoset GLoot (5 item)
│   ├── guardians.json         4 varian penjaga hutan
│   ├── facts/karhutla.json    3 kartu fakta (placeholder)
│   └── dialog/                12 berkas .dialogue
├── assets/
│   ├── placeholders/          tile_iso_64x32.png (2 tile isometrik 64×32)
│   └── final/{characters,npc,enemies,env,tiles,ui,items,audio}/  (belum diisi)
├── docs/
│   ├── GDD.md                 game design document (ekstraksi PDF, sumber kebenaran)
│   ├── HANDOVER.md            dokumen penyerahan
│   ├── QA_FINAL.md            laporan regresi penuh + QA Sprint 3
│   ├── QA_FINAL2.md           QA integrasi final Prompt 22 (regresi 66/66 + build smoke)
│   ├── PLAYTEST_KIT.md        kit sesi playtest manusia (skenario, lembar catatan, kuesioner)
│   ├── QA_SPRINT1.md          laporan QA Sprint 1
│   ├── QA_SPRINT2.md          laporan QA Sprint 2
│   ├── TEST_WINDOWS.md        checklist uji build Windows (untuk manusia)
│   ├── RINGKASAN_PROYEK.md    dokumen ini
│   └── logs/                  log verifikasi per prompt (00…17) + screenshot
└── prompts/                   spesifikasi 00…17 + README_prompts.md
```

---

## 4. Fungsi tiap berkas

### 4.1 Autoload

| Berkas | Fungsi |
|---|---|
| `autoload/game_state.gd` | State global lintas scene (546 baris). Fase hari (`Phase.SIANG/MALAM/PAGI`), inventory GLoot runtime (kapasitas 8), currency + `grant_wage()` + snapshot aman `safe_snapshot()`/`restore_snapshot()` (D-012), sanity/HP + `apply_hp_damage()`/`apply_sanity_damage()`/`heal()`, Forest Health, `recklessness` (pemicu penjaga hutan) beserta peluruhan, meta run (`l1_completed`, `l1_wage_paid`, `l2_completed`, `last_fail_pending`), `retry_level_path`, `reset_level_progress()`. Angka dibaca dari `data/balance.json`. |
| `autoload/signal_bus.gd` | Katalog sinyal global tanpa logika (AS-001, warning dibungkam Prompt 15b). |
| `autoload/scene_manager.gd` | `change_scene(path, spawn_id)` dengan fade (`ColorRect` di `CanvasLayer` milik autoload), memindahkan node `Player` scene baru ke `Marker2D` bergrup `spawn_points`. |
| `autoload/save_manager.gd` | **Stub** — hanya mencetak aksi; save/load tidak diimplementasikan (game 1 sesi). |

### 4.2 Skrip sistem & gameplay

| Berkas | Fungsi |
|---|---|
| `scripts/interactable.gd` | `class_name Interactable` (Area2D): dasar semua objek yang bisa dipakai. `hold_duration == 0` → tekan sekali; `> 0` → tahan (progress bar). Memancarkan `interacted`. |
| `scripts/interaction_area.gd` | Child `Player`: melacak `Interactable` terdekat, menampilkan prompt `[E] ...` via `ui_interact_prompt`, memicu interaksi (tekan/tahan). |
| `scripts/level_objectives.gd` | Controller objektif level (diparameterkan `@export`, AS-051): membaca `objectives_path` + angka dari `balance_section`, menghitung progres per grup/nama node, memancarkan `SignalBus.level_objectives_complete`, mengaktifkan pintu keluar, memberi perbekalan awal (AS-036), menyetel meta + fase keluar. Dipakai L1 dan L2. |
| `scripts/fail_handler.gd` | `class_name FailHandler`: mendeteksi gagal dari `stats_changed` (sanity/HP ≤ 0). **Di level** → restore snapshot, reset progres, fase SIANG, ke desa. **Di arena boss** → cabang khusus: `boss_defeated` → `lvl_epilog`; `boss_player_defeated`/mati di `lvl_3` → `_begin_boss_fail()` → `lvl_boss_defeat`. **Di desa** → toast gagal + dialog Ibu otomatis, lalu memuat ulang stage (AS-027, AS-064). |
| `scripts/guardian_spawner.gd` | Memunculkan satu penjaga hutan sesuai `variant_id` dari `data/guardians.json`; flag `@export guardian_attack_enabled` (L1=false hanya tanda; L2=true bisa menyerang); spawn `call_deferred` (BUG-009). |
| `scripts/player.gd` | Disa: gerak isometrik 8 arah, `crouch`, kamera follow. Placeholder `Sprite2D` bila `texture` diisi, jika tidak `ColorRect` + `Label`. Semua angka `@export` (D-008, D-013). |
| `scripts/enemy_patrol.gd` | Musuh patroli (CharacterBody2D): PATROL antar `waypoints` (offset relatif posisi **awal**, AS-042), kerucut pandang `VisionArea` + `CollisionPolygon2D`, LOS `RayCast2D`, meter deteksi 0–1, jongkok memperlambat, terlihat → sanity −15 + COOLDOWN. Ikut freeze saat dialog (AS-049). |
| `scripts/enemy_guardian.gd` | Satu skrip untuk semua varian hantu (D-014), dikonfigurasi lewat `configure()`. Dipicu `GameState.recklessness`: fase **tanda** (suara/bayangan) lalu fase **serang** (kejar + serang ber-interval). Freeze saat dialog (AS-049). |
| `scripts/boss_makelar.gd` | Bos Level 3: skrip kejar + serangan kontak ber-cooldown, timer level, bar keberanian (`drain_courage()`), kondisi menang `boss_defeated`, kalah `boss_player_defeated`. Angka dari `balance.json` §`boss` (AS-059). |
| `scripts/boss_ghost_effects.gd` | Dipicu `ritual_completed`: memunculkan hantu `boss_placeholder`, mengorbitkannya di sekitar bos, memberi efek memperlambat / mengacaukan / mengagetkan (bar keberanian turun). Tidak mengubah `enemy_guardian.gd` (AS-058). |
| `scripts/npc_shop.gd` | Interactable: membuka `ui_shop.tscn`, menonaktifkan diri sampai toko ditutup. |
| `scripts/npc_dialog.gd` | Interactable: memulai dialog via Dialogue Manager; `state_aware` memilih resource dialog berdasarkan state `GameState` (NPC Ibu: sebelum L1 / setelah gagal / setelah L1); `start_dialog()` publik untuk alur gagal (AS-035, Prompt 16c). |

### 4.3 Skrip environment

| Berkas | Fungsi |
|---|---|
| `scripts/env_palm_oil.gd` | Sawit ilegal: tahan E (durasi dari `balance.json` §`harvest`), lalu sawit dihapus, tanah dibuat di posisi sama, memancarkan `noise_emitted` (memicu recklessness) dan sinyal objektif. |
| `scripts/env_soil_patch.gd` | Petak tanah: menanam = konsumsi 1 bibit (`GameState.consume_seed()`), Forest Health +10, diganti `env_tree_sapling.tscn`. |
| `scripts/env_tree_sapling.gd` | Bibit/pohon muda hasil tanam: Area2D, memancarkan `SignalBus.sapling_trampled(position)` bila diinjak (konsumen: recklessness → penjaga hutan). |
| `scripts/env_bush.gd` | Semak: pemain di dalamnya → `is_hidden = true` sehingga kerucut pandang musuh mengabaikannya. |
| `scripts/env_level_exit.gd` | Pintu pindah level: `target_level_id` (kunci `data/levels.json`, bukan path langsung), `spawn_id`, `gate_meta`/`gate_message` (gating, AS-044). |
| `scripts/env_phase_trigger.gd` | Memindahkan fase hari lewat pilihan pemain (dialog konfirmasi ya/tidak `phase_choice.dialogue` → `GameState.set_phase()`). |
| `scripts/env_altar.gd` | Altar sesajen: `hold_duration` = `boss.ritual_duration`; menolak tanpa sesajen, mengonsumsi sesajen saat ritual **dimulai**, terputus + reset bila pemain menjauh `ritual_interrupt_distance`, selesai → `ritual_completed` (AS-057); `_ready` memanggil `GameState.ensure_ritual_supply()` (jaring pengaman sesajen, Prompt 18). |
| `scripts/env_camera_spot.gd` | Titik pasang kamera (Prompt 18): sekali pakai, `Body` hijau + label "Terpasang" + toast, menaikkan `GameState.run_stats.cameras_placed`. Fitur rekaman tetap dipotong (AS-038). |

> Catatan: `env_evidence.tscn` (titik bukti) memakai `scripts/interactable.gd` **langsung** — tidak
> punya skrip khusus. Progresnya dihitung `level_objectives.gd` dari grup node + sinyal `interacted`.
> Sejak Prompt 18 hanya `env_camera_spot` yang punya skrip sendiri.

### 4.4 Skrip UI

| Berkas | Fungsi |
|---|---|
| `scripts/ui_main_menu.gd` | Menu utama (main scene): judul + "Mulai" (memuat prolog dari `data/levels.json`) + "Keluar". Placeholder `ColorRect`/`Label`/`Button`. |
| `scripts/ui_pause.gd` | Menu pause (Esc): `get_tree().paused = true`, `process_mode = ALWAYS`, tombol "Lanjut" & "Menu Utama". |
| `scripts/ui_hud.gd` | HUD sanity/HP + pemakaian obat (Q); aksi debug `debug_sanity` (F9) hanya `OS.is_debug_build()`. |
| `scripts/ui_forest_health_bar.gd` | Progress bar Forest Health (0–100, dari `GameState.FOREST_HEALTH_MAX`); disegarkan lewat `forest_health_changed`. |
| `scripts/ui_inventory.gd` | Inventory sederhana (Tab): daftar stack GLoot, ikon + nama + jumlah; mendengarkan `inventory_changed`/`currency_changed` **dan** `Inventory.item_property_changed` (BUG-006); slot kosong disembunyikan (BUG-007); diblokir saat dialog (BUG-008/AS-045); juga meng-instansiasi menu pause per scene gameplay (AS-062). |
| `scripts/ui_shop.gd` | Toko: daftar item + harga dari `data/items/items.json`, beli pakai `currency`, tolak bila uang/slot kurang; menyimpan `safe_snapshot()` saat ditutup; tombol debug upah disembunyikan di build rilis (BUG-001). |
| `scripts/ui_dialogue_balloon.gd` | Balon dialog (CanvasLayer): memakai komponen bawaan Dialogue Manager (`DialogueLabel`, `DialogueResponsesMenu`); potret placeholder, nama pembicara, pilihan respons; `next()`, `_on_response_selected()`. |
| `scripts/ui_boss_defeat.gd` | Scene kalah bos "oknum menang" → tombol → alur gagal Prompt 08 (meta `last_fail_pending`) → desa → retry `lvl_3` (AS-064). |
| `scripts/ui_end_screen.gd` | Layar akhir "TAMAT" + tombol kembali ke menu. |
| `scripts/ui_epilog.gd` | Epilog: `epilog.dialogue` → kartu fakta berurutan dari `data/facts/karhutla.json` → layar akhir. |
| `scripts/ui_fact_card.gd` | Satu kartu fakta (judul, isi, sumber) + tombol "Lanjut" → sinyal `advanced`. Isi masih placeholder (AGENTS §4.7). |
| `scripts/ui_fail_toast.gd` | Toast singkat saat gagal (~3 dtk: fade in 0.3 / tahan 2.4 / fade out 0.3), lalu memancarkan `finished` agar dialog Ibu dipicu otomatis (bukan autoload). |
| `scripts/ui_phase_overlay.gd` | Tint warna seluruh layar per fase, warna dari `balance.json` §`phase_tint`. |
| `scripts/ui_prolog.gd` | Memutar `prolog.dialogue` lalu pindah ke desa (guard agar tidak transisi dua kali). |

> Catatan: tiga panel UI **tanpa skrip sendiri** — diisi oleh sistem lain:
> `ui_objectives.tscn` (daftar objektif, diisi `level_objectives.gd` lewat `objectives_list`),
> `ui_interact_prompt.tscn` (prompt `[E] ...`, diisi `interaction_area.gd`), dan
> `ui_boss_bar.tscn` (bar keberanian + timer, diisi `boss_makelar.gd`).

### 4.5 Scene

| Scene | Fungsi |
|---|---|
| `scenes/ui/ui_main_menu.tscn` | **Main scene** — menu utama (Mulai / Keluar). |
| `scenes/levels/lvl_prolog.tscn` | Prolog: dialog Ibu → desa (`ui_prolog.gd`). |
| `scenes/levels/lvl_village.tscn` | Hub desa: `Ibu`, `Shop`, `NpcMission`, `NpcWage`, `DepartDoor` (L1, ter-gate AS-044), `Level2Door`, `Level3Door` (tanpa gate, AS-056), `InventoryUI`, `FailHandler`. |
| `scenes/levels/lvl_1.tscn` | Level 1 (4 zona: jalan/hutan/sawit/semak, Y-sort): 2 `Camera`, 2 `Evidence`, 6 `PalmOil` (wajib 5), 1 `Bush`, 1 `EnemyPatrol1`, `GuardianSpawner` (attack=false), `LevelObjectives`, `ExitDoor`. Fase MALAM → keluar PAGI ke desa. |
| `scenes/levels/lvl_2.tscn` | Level 2 (5 zona + 2 dark zone): bukti gudang 2 / truk 1 / aparat 2, 8 sawit (wajib 6), 5 semak, 2 patroli, `GuardianSpawner` (`genderuwo`, attack=true), `NpcBriefing`, `PhaseTriggerMalam`, `Level3Door` (→ `lvl_3`, aktif setelah objektif; perbaikan BUG-012). |
| `scenes/levels/lvl_3.tscn` | Arena bos: `Altar`, `Boss` (makelar), 3 penghalang (`PillarA/B/C`), `BossGhostEffects`, `HUD`, `InventoryUI`. Menang = `boss_defeated` → epilog. |
| `scenes/levels/lvl_epilog.tscn` | Epilog + kartu fakta + layar akhir. |
| `scenes/levels/lvl_boss_defeat.tscn` | Scene kalah bos ("oknum menang") + tombol coba lagi. |
| `scenes/ui/ui_end_screen.tscn` | Layar "TAMAT" + tombol menu. |
| `scenes/characters/player.tscn` | Disa: CharacterBody2D + placeholder + `InteractionArea` + kamera + `CollisionShape2D`. |
| `scenes/characters/npc_ibu.tscn` | NPC Ibu (npc_dialog, state-aware). |
| `scenes/characters/npc_shop.tscn` | NPC penyedia (membuka toko). |
| `scenes/enemies/enemy_patrol.tscn` | Musuh patroli: `VisionArea`, `CollisionPolygon2D`, `Polygon2D` kerucut, `RayCast2D`, `Shadow`. |
| `scenes/enemies/enemy_guardian.tscn` | Penjaga hutan (satu scene, semua varian lewat data). |
| `scenes/enemies/boss_makelar.tscn` | Bos makelar (CharacterBody2D). |
| `scenes/environment/env_palm_oil.tscn` | Sawit ilegal. |
| `scenes/environment/env_soil_patch.tscn` | Petak tanah bekas sawit. |
| `scenes/environment/env_tree_sapling.tscn` | Bibit/pohon muda. |
| `scenes/environment/env_bush.tscn` | Semak persembunyian. |
| `scenes/items/env_evidence.tscn` | Titik bukti. |
| `scenes/items/env_camera_spot.tscn` | Titik pasang kamera. |
| `scenes/environment/env_level_exit.tscn` | Pintu pindah level (generik, dipakai desa & L2). |
| `scenes/environment/env_phase_trigger.tscn` | Trigger pindah fase (dipakai L2, `lvl_1`, scene uji). |
| `scenes/environment/env_altar.tscn` | Altar sesajen. |
| `scenes/environment/env_interact_dummy.tscn` | Dummy uji interaksi (sisa Sprint 1). |
| `scenes/hud/ui_hud.tscn` | HUD (bar sanity/HP + hint + node `FailHandler`); bar Forest Health adalah scene terpisah. |
| `scenes/hud/ui_forest_health_bar.tscn` | Bar Forest Health. |
| `scenes/ui/ui_inventory.tscn` | Panel inventory. |
| `scenes/ui/ui_shop.tscn` | Panel toko. |
| `scenes/ui/ui_dialogue_balloon.tscn` | Balon dialog. |
| `scenes/hud/ui_objectives.tscn` | Panel objektif. |
| `scenes/hud/ui_interact_prompt.tscn` | Prompt interaksi. |
| `scenes/hud/ui_boss_bar.tscn` | Bar keberanian bos. |
| `scenes/ui/ui_pause.tscn` | Menu pause. |
| `scenes/hud/ui_phase_overlay.tscn` | Overlay tint fase. |
| `scenes/ui/ui_fact_card.tscn` | Kartu fakta. |
| `scenes/hud/ui_fail_toast.tscn` | Toast gagal. |
| `scenes/levels/lvl_hello.tscn` | Scene hello world (Sprint 0). |
| `scenes/levels/lvl_test_iso.tscn` | Scene uji isometrik (Sprint 1) + guardian attack=true. |
| `scenes/levels/lvl_test_a.tscn`, `lvl_test_b.tscn` | Scene uji transisi (Sprint 1). |
| `scenes/levels/lvl_sprint1_demo.tscn` | Scene demo QA Sprint 1. |

### 4.6 Data

| Berkas | Fungsi |
|---|---|
| `data/balance.json` | **Satu tempat semua angka balancing** (D-011): `phase_tint`, `harvest`, `inventory`, `wage`, `stats`, `stealth`, `level_1`, `guardian`, `boss`, `levels.lvl_2`. |
| `data/levels.json` | Peta id → path scene: `prolog`, `village`, `lvl_1`, `lvl_2`, `lvl_3`, `epilog` (+ id uji `lvl_test_a/b`). |
| `data/levels/lvl_1_objectives.json` | 4 objektif L1 (camera/evidence/palm/sapling) + `balance_key` + grup node. |
| `data/levels/lvl_2_objectives.json` | 5 objektif L2 (gudang/truck/aparat/palm/sapling). |
| `data/items/items.json` | Protoset GLoot: `bibit`, `obat`, `perbekalan`, `baterai`, `sesajen` (nama/harga/`max_stack_size` placeholder). |
| `data/guardians.json` | 4 varian: `kuntilanak`, `genderuwo`, `pocong`, `boss_placeholder` (nama, warna, speed, damage). |
| `data/facts/karhutla.json` | 3 kartu fakta karhutla — **wajib** ditulis & diverifikasi Game Research sebelum rilis. |
| `data/dialog/prolog.dialogue` | Prolog (9 baris + cabang). |
| `data/dialog/phase_choice.dialogue` | Konfirmasi ya/tidak pindah fase. |
| `data/dialog/fail.dialogue` | Dialog saat gagal. |
| `data/dialog/lvl1_intro.dialogue` | Briefing L1. |
| `data/dialog/lvl1_next.dialogue` | Penutup L1. |
| `data/dialog/lvl1_wage.dialogue` | Upah NPC desa (`do GameState.grant_wage()`, dijaga meta `l1_wage_paid`). |
| `data/dialog/village_ibu_first.dialogue` | Ibu — sebelum L1. |
| `data/dialog/village_ibu_after_fail.dialogue` | Ibu — setelah gagal. |
| `data/dialog/village_ibu_after_l1.dialogue` | Ibu — setelah L1. |
| `data/dialog/lvl2_intro.dialogue` | Briefing L2. |
| `data/dialog/lvl2_next.dialogue` | ("Level 3 segera hadir") — kini tak dipakai scene, berkas tetap ada. |
| `data/dialog/epilog.dialogue` | Epilog. |

### 4.7 Dokumentasi & aset

| Berkas | Fungsi |
|---|---|
| `docs/GDD.md` | Game design document — sumber kebenaran desain (ekstraksi setia dari PDF, AS-002). |
| `docs/HANDOVER.md` | Penyerahan: cara jalan, kontrol, struktur, aset placeholder, known bugs, cara build, alur Git, daftar serah. |
| `docs/QA_FINAL.md` | Regresi penuh Prompt 17 (59/59 PASS) + QA Sprint 3, termasuk detail perbaikan BUG-012. |
| `docs/QA_FINAL2.md` | QA integrasi final Prompt 22: regresi 66/66 PASS, skenario soft-lock B1–B7, build Windows+Linux + smoke. |
| `docs/PLAYTEST_KIT.md` | Kit playtest manusia: skenario tugas, lembar catatan per sesi, kuesioner, instruksi rekam layar, kasus uji khusus. |
| `docs/HUMAN_CHECK.md` | Satu daftar berurut H-01..H-32 butir yang butuh mata manusia (kolom hasil kosong). |
| `docs/QA_SPRINT1.md`, `docs/QA_SPRINT2.md` | Laporan QA sprint sebelumnya. |
| `docs/TEST_WINDOWS.md` | Checklist uji build Windows oleh manusia (termasuk 3 cek khusus build rilis). |
| `docs/logs/*` | Log verifikasi tiap prompt + tangkapan layar (Sprint 0–1; setelahnya lingkungan headless tanpa screenshot). |
| `docs/logs/.gdignore` | Mencegah Godot mengimpor berkas dokumentasi/log. |
| `assets/placeholders/tile_iso_64x32.png` | Tileset isometrik 64×32 (2 tile) — D-004. |
| `assets/final/**` | Tujuan aset final (belum diisi; kosong + `.gitkeep`). |

---

## 5. Alur game

### 5.1 Alur naratif (GDD §3)

1. **Prolog** — Disa tiba, melihat asap, bertanya pada Ibu, dari kejauhan melihat orang-orang yang
   hanya diam saat hutan terbakar. Ia tahu hutan akan dijadikan kebun sawit.
2. **Desa** — Bertemu NPC penyedia yang sependapat; NPC menyebut suasana hutan mencekam di malam
   hari dan menawarkan perlengkapan serta upah.
3. **Level 1 — Awal Penyelidikan** — pasang kamera, kumpulkan bukti, cabut sawit, tanam pohon asli.
   Penjaga hutan diperkenalkan hanya lewat **tanda** (suara/bayangan).
4. **Level 2 — Jejak Pelaku** — area lebih luas, patroli anak buah, bukti mengarah ke oknum aparat.
   Penjaga hutan mulai **menyerang** bila Disa ceroboh.
5. **Level 3 — Boss** — konfrontasi dengan makelar. Disa memakai **sesajen** untuk memanggil penjaga
   hutan; ritual butuh waktu sementara bos mengejar. Setelah hantu muncul, ia terus mengganggu bos.
6. **Epilog** — bukti disiarkan, hutan mulai pulih, pesan edukasi karhutla ditampilkan (3 kartu fakta).

### 5.2 Alur scene

```
ui_main_menu ──"Mulai"──▶ lvl_prolog ──selesai──▶ lvl_village
                                                      │
                       ┌──────────────────────────────┤
                       │ DepartDoor (gate l1_completed)│
                       ▼                               ▼
                    lvl_1 ──selesai/PAGI────────▶ lvl_village
                                                      │ Level2Door
                                                      ▼
                    lvl_2 ──objektif selesai/PAGI──▶ lvl_3
                    (Level3Door di L2, aktif setelah objektif)
                                                      │
              boss_defeated ──────────────────────────┴──────────▶ lvl_epilog ▶ ui_end_screen ▶ ui_main_menu
              boss_player_defeated / HP 0 ──▶ lvl_boss_defeat ▶ lvl_village ▶ (retry) lvl_3
```

Pintu `Level3Door` di **desa** juga ada dan **tanpa gating** (jalur cepat/uji, AS-056).

### 5.3 Fase hari

`GameState.Phase` = `SIANG(0)` → `MALAM(1)` → `PAGI(2)`.

| Transisi | Pemicu | Efek |
|---|---|---|
| SIANG → MALAM | `env_phase_trigger` (pemain memilih "Ya") atau `LevelObjectives._ready` L1/L2 (`start_phase = MALAM`) | `ui_phase_overlay` menint layar; `safe_snapshot()` disimpan (AS-025) |
| MALAM → PAGI | Level selesai (`exit_phase = PAGI`) | Mana/upah tersedia; masuk pilihan berikutnya |
| ke SIANG | Gagal/retry | `GameState.set_phase(SIANG)` saat `reset_level_progress()` |

### 5.4 Objektif per level

| Level | Objektif | Angka (balance) |
|---|---|---|
| L1 | Pasang kamera · bukti · cabut sawit · tanam bibit | kamera 2 · bukti 2 · sawit wajib 5 dari 6 · bibit 5 · start 5 bibit + 20 uang · mulai MALAM |
| L2 | Gudang bibit · jalur truk · bukti aparat · sawit · tanam | gudang 2 · truk 1 · aparat 2 · sawit wajib 6 dari 8 · bibit 6 · mulai SIANG |
| L3 | Tidak pakai `level_objectives`; kondisi menang = `boss_defeated` (AS-060) | Timer level 180 dtk; keberanian bos 100 |

### 5.5 Aturan gagal & ulang stage (D-012)

- Currency **tidak** berkurang; item terakhir yang dibeli tetap ada; progres level direset
  (Forest Health 0, recklessness 0, fase SIANG, stats dipulihkan penuh).
- Alur di level: stats habis → `FailHandler` restore snapshot → desa → **toast gagal** + dialog Ibu
  otomatis → stage dimuat ulang.
- Alur di arena bos: stats habis / timer habis → scene **"Oknum menang"** → tombol → desa → toast +
  dialog Ibu → ulang `lvl_3`.

### 5.6 Mekanik utama

| Mekanik | Ringkas |
|---|---|
| Gerak | 8 arah dinormalisasi, sumbu Y ×0.5 (D-013); jongkok memperlambat |
| Interaksi | `[E]` dekat objek; tahan untuk aksi berdurasi (cabut sawit 1,5 dtk, ritual 6 dtk) |
| Cabut & tanam | Cabut sawit → jadi petak tanah + `noise_emitted`; tanam bibit → Forest Health +10 |
| Stealth | Kerucut pandang 70° / 220 px, LOS raycast, meter deteksi 0,6/dtk (×0,4 saat jongkok), terlihat → sanity −15 + cooldown 4 dtk; semak menyembunyikan |
| Recklessness | 0–100: cabut sawit +12 (jongkok +3), bibit terinjak +20; meluruh 2/dtk setelah 4 dtk tenang; ≥30 → penjaga **tanda**, ≥70 → **menyerang** |
| Ekonomi | Toko: `bibit` 10, `obat` 15, `perbekalan` 8, `baterai` 12, `sesajen` 25; upah +30 sekali setelah L1 |
| Boss | Makelar mengejar (95 px/dtk) + kontak 12 HP/3 sanity ber-cooldown 1,2 dtk; ritual sesajen 6 dtk; hantu mengurangi keberanian 16/dtk |

---

## 6. Progress

### 6.1 Per sprint (GDD §8)

| Sprint | Prompts | Status | Isi |
|---|---|---|---|
| Sprint 0 — Setup | 00 | ✅ | MCP smoke test, Git, struktur folder, autoload stub, hello world, `docs/GDD.md` |
| Sprint 1 — Fondasi | 01–05, 15, 15b | ✅ | Player 8 arah, interaksi, dialog, SceneManager, fase hari; QA Sprint 1 lulus |
| Sprint 2 — Gameplay inti / L1 | 06–10, 16, 16b, 16c | ✅ | Cabut/tanam + Forest Health, inventory + shop + upah, sanity/HP + fail/retry, stealth, Level 1 lengkap; 6 perbaikan playtest #1; polish (Ibu state-aware, gating L1, fail toast, inventory lock) |
| Sprint 3 — Level 2, boss, cerita penuh | 11–14 | ✅ | Penjaga hutan, Level 2, boss + ritual sesajen, ending/epilog/kartu fakta/menu/pause |
| Hari 13–14 — Stabilisasi & penyerahan | 17–22 | 🚧 (manusia menandai ✅) | Regresi penuh, bug Critical diperbaiki, dokumen penyerahan + preset export; build Windows & Linux ter-export (Prompt 22), smoke Linux `[SMOKE] OK`; sisa uji tangan/aset/teks menunggu manusia |

### 6.2 Detail Sprint 3

| Fitur | Prompt | Status | Catatan |
|---|---|---|---|
| Penjaga hutan (trigger ceroboh, tanda, serangan) | 11 | ✅ | `recklessness` + 4 varian data + `enemy_guardian` + `guardian_spawner`; 25/25 PASS |
| Level 2 | 12 | ✅ | 5 zona + 2 patroli + 5 semak + dark zone + `genderuwo`; 20/20 + fail 6/6 PASS; BUG-010 diperbaiki |
| Boss Level 3 + ritual sesajen | 13 | ✅ | Arena, `boss_makelar`, `env_altar`, `boss_ghost_effects`, `ui_boss_bar`; 43/43 PASS |
| Ending, epilog, kartu fakta, menu, pause | 14 | ✅ | Menu utama (main scene), pause, prolog, epilog, scene kalah boss; 28/28 PASS; BUG-011 dicatat |
| Regresi + build + dokumen | 17 | ✅ (17) / 🚧 build | 59/59 PASS; BUG-012 (Critical) diperbaiki; preset export + ikon + 4 dokumen |
| Integritas alur, audit ekonomi, renderer Compatibility + smoke | 18 | ✅ | Reset "Mulai" (BUG-011), gating BUG-013, jaring pengaman sesajen, renderer Compatibility (D-018), smoke build Linux; 30/30 PASS |
| Onboarding, keterbacaan stealth & umpan balik | 19 | ✅ | Tutorial, indikator patroli, okulasi, panah objektif, flash/getar/partikel/vignette; 70/70 PASS; BUG-014 dicatat |
| Menu opsi, aksesibilitas, dialog & audio terpasang | 20 | ✅ | `Settings` + `ui_options`, skip dialog & pause, bus audio + isyarat hantu; 35/35 PASS |
| Kedalaman gameplay (checkpoint, telegraf boss, ending) | 21 | ✅ | Checkpoint bukti/kamera, investigasi suara, telegraf + lingkaran hantu, epilog A/B/C + ringkasan + kartu fakta; 131/131 (lalu 66 di Prompt 22); BUG-015 fixed |
| QA & integrasi final + build smoke + kit playtest | 22 | 🚧 (manusia menandai ✅) | 66/66 PASS (regresi 38 + edge 28), export Windows+Linux, smoke `[SMOKE] OK`, `PLAYTEST_KIT.md`; tidak ada Critical/Major baru |

### 6.3 Fitur Should/Could yang tidak dikerjakan (butuh persetujuan user)

| Fitur | Status | Sumber |
|---|---|---|
| Kamera pengintai dengan rekaman petunjuk | ⬜ | GDD §6 Should |
| Alert meter & baterai kamera | ⬜ | GDD §6 Should |

### 6.4 Riwayat branch

| Branch | Cakupan |
|---|---|
| `feat/setup` | Sprint 0 |
| `feat/core` | Sprint 1 (Prompt 01–05, 15, 15b) |
| `feat/gameplay-l1` | Sprint 2 (Prompt 06–10, 16, 16b, 16c) |
| `feat/guardian-l2` | Sprint 3 bagian pertama (Prompt 11–12) |
| `feat/boss-ending` | Sprint 3 bagian kedua (Prompt 13–14) |
| `feat/build` | Prompt 17 (regresi, dokumen penyerahan, preset export) |
| `feat/integrity-fix` | Prompt 18 (reset new game, gating, ekonomi, renderer) |
| `feat/ux-readability` | Prompt 19 (onboarding, stealth, umpan balik) |
| `feat/options-audio` | Prompt 20 (opsi, aksesibilitas, dialog, audio) |
| `feat/depth` | Prompt 21 (checkpoint, telegraf boss, ending) |
| `test/qa-final2` | Prompt 22 (QA final, build smoke, kit playtest) — **aktif** |
| `main` | Merge per sprint dilakukan manusia |

---

## 7. Bug

### 7.1 Ringkasan status

| ID | Severity | Status | Ringkas |
|---|---|---|---|
| BUG-001 | Minor | ✅ Fixed (16b) | Tombol `[DEBUG] Terima upah` memberi upah tanpa syarat → disembunyikan di build rilis via `OS.is_debug_build()` |
| BUG-002 | Minor | ✅ Fixed (16b) | Dua "berangkat" di desa (`PhaseTrigger` vs `DepartDoor`) → `PhaseTrigger` desa dihapus |
| BUG-003 | Minor | ✅ Fixed (16) | Snapshot level terlewat bila fase sudah MALAM sebelum berangkat → `safe_snapshot()` eksplisit |
| BUG-004 | Minor | ✅ Fixed (16b) | Inventory tidak bisa dibuka di desa → `ui_inventory` ditambahkan ke desa |
| BUG-005 | Major | ✅ Fixed (16b) | Patroli berjalan keluar map (drift karena `position + waypoints`) → anchor `_home_position` |
| BUG-006 | Major | ✅ Fixed (16b) | Jumlah bibit di UI tidak berkurang → dengarkan `Inventory.item_property_changed` (GLoot) |
| BUG-007 | Minor | ✅ Fixed (16b) | Slot item kosong (0) masih tampil → `row.visible = stack_size > 0` |
| BUG-008 | Minor | ✅ Fixed (16c) | Tab inventory tetap berfungsi saat dialog aktif → `_dialog_active` |
| BUG-009 | Major | ✅ Fixed (11) | `guardian_spawner` gagal `add_child` saat scene dimuat → `call_deferred` |
| BUG-010 | Major | ✅ Fixed (12) | Grup bukti truk tidak cocok (`l2_evidence_truk` vs `l2_evidence_truck`) → Level 2 tak bisa tamat |
| BUG-011 | **Major** | ✅ Fixed (18) | Tombol "Mulai" tidak me-reset `GameState` (mewarisi currency/item/meta run sebelumnya) → `GameState.reset_new_game()` dipanggil dari tombol "Mulai"; severity dinaikkan atas persetujuan user 2026-12-01 |
| BUG-012 | **Critical** | ✅ Fixed (17) | Level 2 tamat tetapi `Level3Door` hanya dialog "Level 3 segera hadir" → alur L2→L3 terputus, pemain terkurung. Diperbaiki jadi `env_level_exit` → `lvl_3` (disetujui user 2026-11-30) |
| BUG-013 | Minor | ✅ Fixed (18) | Pesan gating `DepartDoor` masih "Level 1 sudah selesai. Level 2 segera hadir." → kini mengarahkan ke pintu Level 2 |

| BUG-014 | Minor | ⬜ Terbuka | `tutorial_seen` tidak direset saat "Mulai" (butuh izin menyentuh `autoload/game_state.gd`) |
| BUG-015 | Minor | ✅ Fixed (21) | `add_child` forest_recovery gagal saat scene setup ("Parent node is busy") → `call_deferred` |

**Tidak ada bug Critical/Major terbuka.** Terbuka: BUG-014 (Minor). BUG-011/013/015 sudah diperbaiki.

### 7.2 Non-bug yang diketahui (bukan kegagalan)

- `WARNING: SceneManager: Player tidak ditemukan di scene UIMainMenu/LvlProlog/LvlEpilog/UIEndScreen/LvlBossDefeat`
  — scene non-gameplay memang tanpa `Player` (AS-065); tidak memblokir alur.
- `ObjectDB instances leaked` / `resources still in use at exit` hanya muncul saat harness memanggil
  `get_tree().quit()` (cache statis GLoot), bukan pada `run_project`.
- `WARNING: signal ... declared but never explicitly used` di `signal_bus.gd` — sifatnya
  desain (sinyal hanya dideklarasikan), dibungkam Prompt 15b.

---

## 8. Keputusan yang sudah diterapkan

### 8.1 Keputusan inti (🔒 tidak boleh diubah agent)

| ID | Keputusan |
|---|---|
| D-001 | Godot **4.7.2 stable**, Flatpak, Fedora 44 |
| D-002 | MCP `Coding-Solo/godot-mcp` via opencode |
| D-003 | Isometrik: `TileMapLayer` bawaan + Y-sort; addon Iso & Orbit hanya referensi |
| D-004 | Ukuran tile isometrik **64×32 (2:1)**, `tile_shape = isometric` |
| D-005 | Dialog: **Dialogue Manager**, sumber `data/dialog/*.dialogue` |
| D-006 | Inventory: **GLoot**, protoset JSON di `data/items/` |
| D-007 | Stealth manual: Area2D + RayCast2D |
| D-008 | Placeholder via `@export var texture: Texture2D`; default `ColorRect`/`Label`/`icon.svg` |
| D-009 | Prefix scene: `ui_`, `lvl_`, `npc_`, `env_`, `enemy_`, `boss_` |
| D-010 | Autoload wajib: `GameState`, `SignalBus`, `SceneManager`, `SaveManager` (stub) |
| D-011 | **Semua** parameter balancing di `data/balance.json` |
| D-012 | Aturan fail: currency tetap, item terakhir tetap, progres level direset |
| D-013 | Gerak isometrik: input 8 arah dinormalisasi, sumbu Y ×0,5 |
| D-014 | Penjaga hutan: 1 skrip + `data/guardians.json` berisi varian |
| D-015 | Judul: **"Sir I want my forest back"** (menggantikan "Penjaga Rimba") |
| D-016 | Renderer Forward+; 1280×720; stretch `canvas_items` |
| D-017 | Saat dialog aktif, **semua** sistem gameplay freeze (semua listen `dialog_started/ended`) |

### 8.2 Keputusan/asumsi yang paling berpengaruh

| ID | Inti | Status |
|---|---|---|
| AS-012 | Player di-instansiasi **per scene** (bukan dipindah antar-scene) | Diterima |
| AS-022 | Inventory GLoot dibuat **runtime** di bawah autoload `GameState` (tanpa autoload baru) | Menunggu review |
| AS-025 | Snapshot aman (D-012) memakai `Inventory.serialize()/deserialize()` | Menunggu review |
| AS-027 | Alur gagal di `fail_handler.gd` sebagai node (bukan autoload) | Menunggu review |
| AS-035 | Upah diberikan **NPC desa** lewat baris dialog `do GameState.grant_wage()`, dijaga meta | Menunggu review |
| AS-036 | Perbekalan awal L1 (5 bibit + 20 uang) diberi `level_objectives._ready` + top-up bibit | Menunggu review |
| AS-044 | Gating Opsi A: `DepartDoor` di-gate setelah `l1_completed` (lihat BUG-013) | 🔒 Dikonfirmasi user |
| AS-045 | Inventory diblokir selama dialog aktif | 🔒 Dikonfirmasi user |
| AS-047 | Parameter guardian di `balance.json` §`guardian`; identitas varian di `guardians.json` | Menunggu review |
| AS-048 | Flag per level = `@export guardian_attack_enabled` di `guardian_spawner` | Menunggu review |
| AS-051 | `level_objectives.gd` diparameterkan `@export` untuk L1 & L2 (nilai default = perilaku L1) | Menunggu review |
| AS-052 | Angka L2 di `balance.json` §`levels.lvl_2` (path bertitik) | Menunggu review |
| AS-057 | Kebijakan pemutusan ritual = **reset**; sesajen dikonsumsi saat ritual dimulai & tidak dikembalikan | Menunggu review |
| AS-058 | `boss_ghost_effects.gd` tanpa mengubah `enemy_guardian.gd` (hantu diorbitkan manual) | Menunggu review |
| AS-060 | Kondisi menang L3 = `SignalBus.boss_defeated`; timer level 180 dtk → fail biasa | Menunggu review |
| AS-062 | Menu pause di-instansiasi per scene gameplay dari `ui_inventory.gd` | Menunggu review |
| AS-065 | Warning "Player tidak ditemukan" di scene non-gameplay dibiarkan | Menunggu review |
| AS-066 | "Mulai" belum reset `GameState` → **BUG-011**, butuh keputusan user | Butuh keputusan |
| AS-067 | Alur L2→L3 disambungkan (perbaikan BUG-012) | 🔒 Disetujui user 2026-11-30 |

> Daftar lengkap AS-001…AS-067 ada di `DECISIONS.md`.

### 8.3 Butuh keputusan user (belum diterapkan)

Tidak ada lagi butir alur yang menunggu keputusan (BUG-011, BUG-013, dan gating `Level3Door`
desa diselesaikan Prompt 18). Sisa:

1. **Teks final** — semua `[PLACEHOLDER — Game Research]` (dialog, item, gating, kartu fakta
   karhutla) masih menunggu Game Research.
2. **Uji tangan manusia** — lihat `docs/HUMAN_CHECK.md` (H-01..H-32 ⏳ MANUSIA: tampilan, rasa
   kontrol, build Windows/Linux dengan layar) + sesi `docs/PLAYTEST_KIT.md`.
3. **Merge `test/qa-final2` → `main`** oleh manusia setelah review + tag rilis.

---

## 9. QA & verifikasi

| Verifikasi | Hasil |
|---|---|
| Regresi penuh headless (Prompt 17) | **59 PASS / 0 FAIL** — Menu → Prolog → L1 → L2 → L3 → Epilog + jalur kalah bos, lewat jalur kode asli (`SceneManager`, `FailHandler`, `DialogueManager`, `ui_*`) |
| `run_project` 7 scene + `get_debug_output` | `errors=[]` (menu, desa, lvl_1, lvl_2, lvl_3, prolog, epilog) |
| Import headless (`--editor --quit`) | tanpa parse error |
| QA Sprint 1 (Prompt 15) | 44 PASS / 0 FAIL (driver) + 3× run demo scene tanpa error |
| QA Sprint 2 (Prompt 16) | 99 PASS / 0 FAIL (3 putaran penuh, stealth, shop, fail/retry, D-012, edge) |
| Probe per prompt | 06: 14/14 · 07: 58/58 · 08: 31/31 · 09: 22/22 · 11: 25/25 · 12: 20/20 + fail 6/6 · 13: 43/43 · 14: 28/28 · 18: 30/30 |
| Build Linux Prompt 18 (Compatibility) | 7 scene `script_errors=0`; smoke build `[SMOKE] OK` dengan `debug_build=false`; scene uji & `docs/`/`prompts/` tidak terekspor |
| QA final Prompt 22 | probe headless **66/66 PASS** (regresi alur 38 + edge B1–B7 28); `run_project` 7 scene `errors=[]`; export Windows+Linux; smoke Linux `[SMOKE] OK` (`debug_build=false`); `[CURRENCY]` mati (strings=0) — lihat `docs/QA_FINAL2.md` |
| Log | `docs/logs/00…21_*.txt`, `docs/logs/22_regression.txt`, `docs/logs/22_build.txt`, laporan `docs/QA_SPRINT1.md`, `QA_SPRINT2.md`, `QA_FINAL.md`, `QA_FINAL2.md` |

**Batasan yang jujur** (dicatat di `docs/QA_FINAL.md` §1):
- Harness **tidak** menekan tombol/keyboard nyata → rasa kontrol, lama menahan E, dan respons kamera
  belum diuji otomatis.
- Balon dialog tidak menyelesaikan animasi ketik di lingkungan headless, sehingga akhir dialog dipicu
  lewat `DialogueManager.dialogue_ended` dan baris `do` dijalankan lewat `get_next_dialogue_line`
  (keduanya jalur asli, tetapi bukan input manusia).
- **Screenshot tidak tersedia** di lingkungan headless ini (hanya tersedia sampai Sprint 1).
- **Durasi playthrough belum diukur stopwatch** (estimasi L1 ±7–8 mnt, L2 ±8–9 mnt, L3 ±5 mnt,
  total ±25–30 mnt) dan belum diuji 3–5 pemain luar (GDD §8 Hari 13–14).

### 9.1 Cek khusus build rilis (terverifikasi Prompt 22)

| Butir | Status | Implementasi / bukti |
|---|---|---|
| Tombol `[DEBUG] Terima upah` tidak tampil di rilis | ✅ jalur kode + smoke | `ui_shop.gd`: `wage_button.visible = OS.is_debug_build()`; smoke `debug_build=false` |
| F9 `debug_sanity` tidak berfungsi di rilis | ✅ jalur kode + smoke | `ui_hud.gd`: cabang dijaga `OS.is_debug_build()`; smoke `debug_build=false` |
| Log `[CURRENCY]` tidak muncul di rilis | ✅ | `game_state.gd`: return awal bila bukan debug; `strings` build = **0** kemunculan |
| Bypass gate L3 mati di rilis | ✅ jalur kode + smoke | `env_level_exit.gd`: `debug_bypass_gate and OS.is_debug_build()` |
| Scene uji & `docs`/`prompts` tidak di PCK | ✅ | smoke `TEST_SCENE_PATHS`/`DEV_ONLY_FILES`; log export bersih |

Tampilan aktual tombol/log saat bermain tetap dicek manusia (H-31 di `docs/HUMAN_CHECK.md`).

---

## 10. Build & penyerahan

### 10.1 Status build

| Item | Status |
|---|---|
| Export templates Godot 4.7.2 | ✅ **Terpasang** di `~/.var/app/org.godotengine.Godot/data/godot/export_templates/4.7.2.stable/` (2,0 GB) |
| `export_presets.cfg` | ✅ Preset "Windows Desktop" + "Linux", x86_64, `embed_pck=true`, ikon `res://icon.svg`, nama produk "Sir I want my forest back", output `builds/`; `exclude_filter` membuang scene uji + `docs/*` + `prompts/*` (Prompt 18) |
| `icon.svg` | ✅ Placeholder 128×128 (pohon + tanah); wajib di-swap ilustrator dengan nama berkas sama |
| Renderer | ✅ **Compatibility** (`gl_compatibility`, D-018) sejak Prompt 18; 7 scene utama tanpa script error |
| Export build Linux | ✅ **Selesai** (Prompt 22) — `builds/linux/sir_i_want_my_forest_back.x86_64` (74.324.360 B, ±70,9 MiB), smoke `[SMOKE] OK`, `debug_build=false` |
| Export build Windows | ✅ **Selesai** (Prompt 22, **belum diuji di Windows**) — `builds/windows/sir_i_want_my_forest_back.exe` (109.954.136 B, ±104,9 MiB) |
| Uji build Linux di mesin ini (layar) | ⏳ MANUSIA (`docs/HUMAN_CHECK.md` H-10) |
| Uji build Windows oleh manusia | ⏳ MANUSIA (`docs/TEST_WINDOWS.md`) |

Perintah export (siap dijalankan saat freeze):

```bash
flatpak run org.godotengine.Godot --headless --path . \
  --export-release "Windows Desktop" builds/windows/sir_i_want_my_forest_back.exe
flatpak run org.godotengine.Godot --headless --path . \
  --export-release "Linux" builds/linux/sir_i_want_my_forest_back.x86_64
chmod +x builds/linux/sir_i_want_my_forest_back.x86_64
```

`builds/`, `.godot/`, dan `export_credentials.cfg` **tidak** di-commit.

### 10.2 Aset placeholder yang belum di-swap

**Semua visual & audio masih placeholder** (41+ baris di `ASSETS.md`, semuanya ⬜): karakter Disa,
NPC (Ibu/penyedia/warga/briefing), musuh (patroli, 4 varian penjaga, bos, hantu), environment
(sawit, petak, bibit, semak, altar, pintu, bukti, kamera), tileset, UI (HUD, inventory, shop,
dialog, objektif, menu, pause, bar bos, kartu fakta, layar akhir), ilustrasi cerita, ikon item,
dan seluruh audio. Prosedur swap: **AGENTS.md §7**.

Semua teks dialog/label/fakta masih `[PLACEHOLDER — Game Research]`; **3 kartu fakta karhutla wajib
ditulis & diverifikasi sumbernya** (KLHK/BNPB) sebelum rilis (AGENTS §4.7).

### 10.3 Langkah yang tersisa

1. Uji build Linux & Windows oleh manusia (`docs/HUMAN_CHECK.md`, `docs/TEST_WINDOWS.md`).
2. Swap aset final + verifikasi teks/fakta oleh Game Research.
3. Review & merge `test/qa-final2` → `main` oleh manusia; tag `v1.0.0`.
4. Arsip submission (source + build).

---

## 11. Utang teknis & risiko

| Item | Dampak | Catatan |
|---|---|---|
| `SaveManager` stub | Tidak ada save/load | Sengaja; permainan dirancang 1 sesi |
| Ekonomi tanpa income setelah upah pertama | Pemain bisa masuk L3 tanpa uang | Jaring pengaman sesajen menutup kasus terburuk; audit lengkap `docs/ECONOMY.md` |
| Restore snapshot mengembalikan uang belanja | Celah eksploitasi D-012 | Dicatat `docs/ECONOMY.md` §5/§7; tidak diubah tanpa persetujuan user |
| Audio belum ada | Tanpa SFX/musik/ambient | Slot `AudioStreamPlayer` (bus `Music`/`SFX`/`Ambient`) disiapkan di `ASSETS.md` |
| Kamera pengintai & alert meter (GDD Should) | Fitur potong | Butuh persetujuan user bila ingin dikerjakan |
| Balancing belum diuji pemain luar | Kesulitan mungkin belum pas | GDD §10 mitigasi risiko; parameter terpusat di `balance.json` |
| Pacing boss & lingkaran hantu belum dirasakan manusia | Telegraf 0.65 dtk / drain 4.0/dtk (±25 dtk) bisa terlalu ketat/longgar | Uji H-25/H-26 di `docs/HUMAN_CHECK.md`; angka di `balance.json` §`boss` |
| Ambang varian ending (6/10 bibit) masih placeholder | Ending B/C bisa terlalu mudah/sulit | `balance.json` §`ending`; perlu playtest penuh |
| Scene uji Sprint 0–2 masih ada (`lvl_hello`, `lvl_test_iso`, `lvl_test_a/b`, `lvl_sprint1_demo`, `env_interact_dummy`) | Referensi saja, tidak dipakai alur utama | `data/levels.json` masih memuat id uji demi pintu scene uji (AS-013/AS-039, TODO PROGRESS.md) |
| 1 warning `add_child` sinkron pernah muncul | Sudah diperbaiki (`call_deferred`) | BUG-009, Prompt 14 |

---

## 12. Rujukan silang

| Kebutuhan | Baca |
|---|---|
| Desain & ruang lingkup | `docs/GDD.md` |
| Aturan kerja agent | `AGENTS.md` |
| Progress per fitur/prompt | `PROGRESS.md` |
| Keputusan & asumsi lengkap | `DECISIONS.md` |
| Daftar bug lengkap | `BUGS.md` |
| Daftar aset & prosedur swap | `ASSETS.md` |
| Hasil regresi penuh | `docs/QA_FINAL.md`, `docs/QA_FINAL2.md` + `docs/logs/17_qa_regression.txt`, `docs/logs/22_regression.txt` |
| Kit & hasil playtest manusia | `docs/PLAYTEST_KIT.md`, `docs/HUMAN_CHECK.md` |
| Penyerahan proyek | `docs/HANDOVER.md` |
| Uji build Windows | `docs/TEST_WINDOWS.md` |
| Log verifikasi per prompt | `docs/logs/` |
| Spesifikasi tiap prompt | `prompts/` + `README_prompts.md` |
| Pertanyaan terbuka untuk user | `OPEN_QUESTIONS.md` |

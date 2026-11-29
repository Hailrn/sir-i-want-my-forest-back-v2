# DECISIONS.md — Sir I want my forest back

Keputusan berstatus 🔒 **tidak boleh diubah agent**. Agent hanya boleh menambah entri baru (status 🟡 Diusulkan) dan menunggu persetujuan user.

| ID | Keputusan | Alasan | Status | Tanggal |
|---|---|---|---|---|
| D-001 | Godot 4.7.2 stable, Flatpak, Fedora 44 | Dikunci user | 🔒 | |
| D-002 | MCP: Coding-Solo/godot-mcp via opencode | Dikunci user | 🔒 | |
| D-003 | Isometrik: TileMapLayer bawaan + Y-sort; Iso & Orbit hanya referensi | Tanpa dependensi berat | 🔒 | |
| D-004 | Ukuran tile isometrik 64×32 (rasio 2:1), `tile_shape = isometric` | Standar; ubah hanya setelah tanya user | 🔒 Dikonfirmasi user (OPEN_QUESTIONS #7) | 2026-11-29 |
| D-005 | Dialog: Dialogue Manager; sumber dialog berupa `data/dialog/*.dialogue` | Format native addon; tetap data-driven | 🔒 Dikonfirmasi user via instruksi Prompt 03 | 2026-11-29 |
| D-006 | Inventory: GLoot; prototypes JSON di `data/items/` | Dikunci user | 🔒 | |
| D-007 | Stealth manual: Area2D + RayCast2D | Tidak ada addon dominan | 🔒 | |
| D-008 | Placeholder via `@export var texture: Texture2D`, default ColorRect/Label/icon.svg | Mudah di-swap | 🔒 | |
| D-009 | Prefix: `ui_`, `lvl_`, `npc_`, `env_` (+ `enemy_`, `boss_` untuk musuh) | Konvensi user + perluasan minimal | 🔒 Dikonfirmasi user (Prompt 15b) | 2026-11-29 |
| D-010 | Autoload wajib: `GameState`, `SignalBus`, `SceneManager`, `SaveManager` (stub) | Dikunci user | 🔒 | |
| D-011 | Parameter keseimbangan di satu file `data/balance.json` | GDD §10 (mitigasi risiko playtest) | 🔒 | |
| D-012 | Aturan fail: currency tidak berkurang; item terakhir dibeli tetap; progres level direset (GDD §4.2) | GDD | 🔒 | |
| D-013 | Pergerakan isometrik: input 8 arah dinormalisasi lalu sumbu Y diskalakan 0.5 | Tampak isometrik 2:1 | 🔒 Dikonfirmasi user (OPEN_QUESTIONS #7) | 2026-11-29 |
| D-014 | Penjaga hutan: 1 skrip + `data/guardians.json` berisi varian (Kuntilanak/Genderuwo/Pocong + 1 boss placeholder) | Hantu final belum diputuskan Game Research (GDD §13.2) | 🔒 Dikonfirmasi user (Prompt 15b) | 2026-11-29 |
| D-015 | Judul game: "Sir I want my forest back" (menggantikan "Penjaga Rimba") | Revisi user | 🔒 | |
| D-016 | Renderer Forward+; resolusi dasar 1280×720, stretch `canvas_items` | Jawaban user OPEN_QUESTIONS #11 + spesifikasi Prompt 00 | 🔒 | 2026-11-29 |

## Asumsi Sementara (diisi agent; harus ditinjau user)
| ID | Asumsi | Prompt | Status |
|---|---|---|---|
| AS-001 | Sinyal di `SignalBus` dideklarasikan tanpa parameter (hanya nama sinyal sesuai Prompt 00); parameter ditambahkan saat sinyal benar-benar dipakai | 00 | Menunggu review |
| AS-002 | `docs/GDD.md` dibuat agent sebagai ekstraksi setia dari PDF yang sudah ada (izin user), tanpa mengubah isi | 00 | Diterima user |
| AS-003 | Addon Dialogue Manager 4.2.0 & GLoot 3.0.2 belum diaktifkan di Project Settings (baru dimuat); aktivasi saat dipakai (Prompt 03/07) | 00 | Menunggu review |
| AS-004 | Addon GLoot terlihat dipindahkan user dari `gloot/` ke `addons/gloot/` (belum di-commit); agent tidak menyentuh perubahan ini | 00 | Diterima user (commit `chore(addons)`) |
| AS-005 | TileMapLayer tanah harus `z_index = -1` agar tidak menutupi objek ber-Y negatif saat root di-Y-sort | 01 | Diterima user 2026-11-29 |
| AS-006 | Sinyal/input diuji dengan skrip sementara (dihapus sebelum commit); tidak ada berkas uji yang ikut di-commit | 01 | Diterima user 2026-11-29 |
| AS-007 | Handler contoh `Interactable._on_interacted()` hanya dihubungkan scene uji; dummy tidak punya skrip sendiri karena daftar file Prompt 02 terbatas | 02 | Diterima user 2026-11-29 |
| AS-008 | Deteksi "tekan sekali" memakai tepi-naik (`is_action_pressed` + state) alih-alih `is_action_just_pressed` agar tidak bergantung urutan frame | 02 | Diterima user 2026-11-29 |
| AS-009 | Setelah menambah `class_name` baru, perlu satu kali `godot --headless --import` agar cache global class ter-refresh | 02 | Diterima user 2026-11-29 |
| AS-010 | Balon dialog (`ui_dialogue_balloon`) memakai komponen bawaan DialogueLabel + DialogueResponsesMenu; BBCode dimatikan pada node teks agar `[PLACEHOLDER — Game Research]` tampil literal | 03 | Diterima user 2026-11-29 |
| AS-011 | Saat dialog aktif, NPC yang memulai di-`enabled = false` (cegah trigger ganda) dan diaktifkan lagi pada `SignalBus.dialog_ended`; hanya berlaku untuk satu NPC aktif | 03 | Diterima user 2026-11-29 |
| AS-012 | Player ditangani **per-scene** (di-instantiate di tiap scene), bukan dipindah antar-scene saat transisi; SceneManager mencari node bernama `Player` di scene baru lalu memindahkannya ke spawn | 04 | Diterima user 2026-11-29 |
| AS-013 | `data/levels.json` memuat 6 id kanonik bernilai `null` (level asli belum ada) **plus** dua id uji `lvl_test_a`/`lvl_test_b` agar pintu uji dapat diuji; id uji akan dihapus saat level asli dibuat | 04 | Diterima user 2026-11-29 |
| AS-014 | LevelExit mem-override `interact()` (tanpa `super`) agar tidak memakai handler contoh `Interactable._on_interacted`; `enabled=false` dipasang sebelum transisi untuk mencegah pemicu ganda | 04 | Diterima user 2026-11-29 |
| AS-015 | `env_phase_trigger.target_phase` memakai `@export_enum("SIANG","MALAM","PAGI")` (nilai 0/1/2) yang dipetakan langsung ke indeks `GameState.Phase`; urutan enum tidak boleh diubah tanpa memperbarui scene trigger | 05 | Diterima user 2026-11-29 |
| AS-016 | Pilihan ya/tidak dialog dibaca dengan mengirim `Dictionary` sebagai `extra_game_state` ke Dialogue Manager; baris `set confirmed = true` di `data/dialog/phase_choice.dialogue` mengubahnya | 05 | Diterima user 2026-11-29 |
| AS-017 | `project.godot` bertambah entri `res://data/dialog/phase_choice.dialogue` di `locale/translations_pot_files` — efek samping otomatis importer Dialogue Manager (sama seperti `prolog.dialogue` pada Prompt 03), bukan perubahan manual. `GameState.phase` belum dipersist ke SaveManager (stub). | 05 | Diterima user 2026-11-29 |
| AS-018 | Scene demo QA `lvl_sprint1_demo` **tidak** didaftarkan ke `data/levels.json` (Prompt 15 hanya boleh mengubah scene demo + dokumen QA di luar perbaikan bug Prompt 01–05). Pintunya menunjuk ke id uji `lvl_test_a` yang sudah ada; uji "5× bolak-balik" memakai `SceneManager.change_scene(path)` langsung antara `lvl_test_a` dan scene demo. | 15 | Diterima user 2026-11-29 |
| AS-019 | `GameState.seed_count` (int, default 0) dipakai sebagai **stub sementara** pengganti inventory GLoot (Prompt 07); `has_seed()`/`consume_seed()` membungkus aksesnya agar penggantian nanti terpusat. Tidak dipersist ke SaveManager. | 06 | Menunggu review |
| AS-020 | Progress bar sawit dijalankan **di dalam** `env_palm_oil.gd` (bukan mengubah `Interactable`/`InteractionArea`): skrip mengisi bar saat `Input.is_action_pressed("interact")` sementara objek adalah `InteractionArea.current_target` terdekat (dibaca lewat properti publik). Pemicu cabut tetap milik `InteractionArea` via `hold_duration` yang ada. | 06 | Menunggu review |
| AS-021 | Parameter cabut/tanam baru diletakkan di `data/balance.json` bagian `harvest` (`palm_hold_duration`=1.5, `palm_noise_radius`=140.0, `plant_forest_health`=10); `hold_duration` sawit diisi dari sini saat `_ready()` sehingga nilai Inspector tidak dipakai. Deteksi "terinjak" sapling memakai `Area2D.body_entered` + cek nama badan `"Player"` (pola SceneManager); konsumen `sapling_trampled` menyusul Prompt 11. | 06 | Menunggu review |
| AS-022 | Inventory GLoot dibuat **runtime** di bawah autoload `GameState` (node `Inventory` + `ItemCountConstraint` capacity), tanpa autoload baru (D-010). `seed_count` stub dihapus; `has_seed()`/`consume_seed()` dipertahankan sebagai pembungkus (menambah/mengurangi `bibit` di inventory) agar `env_soil_patch.gd` tidak berubah logika. | 07 | Menunggu review |
| AS-023 | `data/balance.json` mendapat bagian `inventory.capacity`=8 dan `wage.amount`=30 meski file itu tidak tercantum di daftar "File yang boleh disentuh" Prompt 07 — atas **persetujuan user** (D-011: parameter keseimbangan di balance.json). | 07 | Diterima user 2026-11-29 |
| AS-024 | Harga & nama item placeholder disimpan di `data/items/items.json` (bukan balance.json) karena Prompt 07 meminta "harga dari data/items/items.json"; harga/nama final ditulis Game Research. `max_stack_size` memakai skema bawaan GLoot (bukan kunci `max_stack`). | 07 | Menunggu review |
| AS-025 | Snapshot aman (D-012) memakai `Inventory.serialize()`/`deserialize()` GLoot; `safe_snapshot()` dipanggil di `ui_shop.close()` dan saat `GameState.set_phase(MALAM)`. `restore_snapshot()` baru berupa API + pemicu yang diminta Prompt 07; pemanggilan pada alur fail menyusul Prompt 08. | 07 | Menunggu review |
| AS-026 | Input `inventory` dipetakan ke **Tab** (`keycode` 4194306) dan `ui_inventory` di-toggle di `_unhandled_input`. UI toko ditutup lewat tombol/`ui_cancel`; sementara pemain tetap bisa bergerak (pause penuh menyusul Prompt 14). | 07 | Menunggu review |
| AS-027 | Alur gagal ditempatkan di `scripts/fail_handler.gd` (`class_name FailHandler`) sebagai node di dalam `ui_hud.tscn` (level) dan `lvl_village.tscn` (desa) — tanpa autoload baru (D-010). Deteksi gagal memakai `SignalBus.stats_changed` (bukan sinyal tambahan): saat sanity/hp ≤ 0 di level, handler memanggil `restore_snapshot()`, `reset_level_progress()` (Forest Health 0), `set_phase(SIANG)`, lalu `SceneManager.change_scene` ke desa. | 08 | Menunggu review |
| AS-028 | `heal(amount)` memulihkan sanity **dan** HP sekaligus (API prompt hanya punya satu parameter, tanpa target); obat memakai `heal(medicine_restore)` sesuai GDD §4.2 "pulih dengan obat". Nilai baru `stats.sanity_max`/`hp_max`/`medicine_restore`/`debug_sanity_damage` diletakkan di `data/balance.json` (D-011). Saat gagal sanity/HP dipulihkan penuh agar stage dapat diulang. | 08 | Menunggu review |
| AS-029 | Input `use_medicine` (Q) dan `debug_sanity` (F9) ditambahkan ke input map `project.godot`. File itu tidak tercantum di daftar Prompt 08, tetapi AGENTS §4.6 mengizinkan perubahan input map; F9 dibatasi `OS.is_debug_build()`. Importer Dialogue Manager otomatis menambahkan `data/dialog/fail.dialogue` ke `locale/translations_pot_files` (pola AS-017). | 08 | Menunggu review |
| AS-030 | Desa uji `lvl_village.tscn` berisi spawn `default`, `npc_shop`, `env_phase_trigger` (minimal sesuai prompt) **plus** `npc_ibu` (memakai `fail.dialogue`) dan node `FailHandler`, karena alur "bicara dengan NPC" butuh NPC dialog (npc_shop membuka toko). Stage yang gagal disimpan di `GameState.retry_level_path` saat gagal lalu dimuat ulang setelah dialog selesai. `data/levels.json` tidak diubah; SceneManager dipanggil dengan path langsung. | 08 | Menunggu review |
| AS-031 | `enemy_patrol.waypoints` adalah **offset lokal** dari posisi node (`target = position + waypoints[i]`), bukan koordinat absolut; ini memudahkan instans scene di posisi mana pun. Parameter stealth baru diletakkan di `data/balance.json` bagian `stealth` (D-011). | 09 | Menunggu review |
| AS-032 | Anggota kerucut diuji lewat `Area2D.get_overlapping_bodies()` (VisionArea `collision_layer=2`, `collision_mask=1`); LOS lewat `RayCast2D` mask 1 dengan `add_exception(self)`. Pemain/tembok di layer 1 sehingga raycast mengenai keduanya; musuh mendeteksi pemain bila collider pertama adalah pemain. Saat meter penuh, `player_spotted` dipancarkan, sanity dikurangi `spot_sanity_damage`, lalu state `COOLDOWN` (diam) sebelum patroli lagi — belum ada kejaran (sesuai Prompt 09). | 09 | Menunggu review |

_Ratifikasi massal dilakukan di Prompt 15b atas persetujuan user setelah manual smoke test lvl_sprint1_demo (2026-11-29)._

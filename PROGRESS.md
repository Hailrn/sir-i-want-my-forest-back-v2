# PROGRESS.md — Sir I want my forest back

Legenda: ⬜ belum · 🚧 sedang dikerjakan · ✅ selesai (lolos DoD + dicommit). Update hanya oleh agent setelah DoD lolos, atau oleh manusia.

## Sprint 0 — Setup
| Fitur | Status | Prompt | Catatan |
|---|---|---|---|
| MCP smoke test, Git, struktur folder, autoload stub, hello world | ✅ | 00 | 2026-11-29 · branch `feat/setup` · Godot 4.7.2; 14 tool MCP cocok dgn AGENTS §5; Forward+; `docs/GDD.md` dikonversi dari PDF (izin user) |

## Sprint 1 — Fondasi (GDD §8)
| Fitur | Status | Prompt | Catatan |
|---|---|---|---|
| Player + gerak 8 arah isometrik + kamera follow | ✅ | 01 | 2026-11-29 · branch `feat/core` · 2 mode (jalan/jongkok), Y*0.5, input WASD+panah/Ctrl+Shift/E, `lvl_test_iso` (tile 64×32) · log `docs/logs/01_player_movement.txt` |
| Interaction base + prompt UI | ✅ | 02 | 2026-11-29 · branch `feat/core` · `Interactable`/`InteractionArea`/`ui_interact_prompt`/`env_interact_dummy`; pilih target terdekat, tekan/hold · log `docs/logs/02_interaction_base.txt` |
| Dialog system + data prolog | ✅ | 03 | 2026-11-29 · branch `feat/core` · Dialogue Manager 4.2.0 aktif di 4.7.2; `prolog.dialogue` (9 baris + cabang) → `ui_dialogue_balloon`/`npc_ibu`/`npc_dialog`; `SignalBus.dialog_started/ended` + beku player · log `docs/logs/03_dialog_system.txt` |
| SceneManager + transisi level | ✅ | 04 | 2026-11-29 · branch `feat/core` · `change_scene(path, spawn_id)` + fade (ColorRect di CanvasLayer autoload); `data/levels.json`; `env_level_exit` (`Interactable`); uji A↔B `lvl_test_a`/`lvl_test_b`; `GameState` persisten · log `docs/logs/04_scene_loader.txt` |
| Day phase (siang/malam/pagi) | ✅ | 05 | 2026-11-29 · branch `feat/core` · `GameState.Phase` + `set_phase()` (sinyal tepat sekali); `env_phase_trigger` (konfirmasi ya/tidak) + `ui_phase_overlay` (tint dari `data/balance.json`); 3 trigger di `lvl_test_a` · log `docs/logs/05_day_phase.txt` |
| QA & integrasi Sprint 1 (review manusia) | ✅ | 15 | 2026-11-29 · branch feat/core · manual smoke test lulus oleh user; asumsi diratifikasi; warning signal_bus.gd dibersihkan · siap merge ke main (oleh manusia) |
| Housekeeping pre-merge (ratifikasi + warning cleanup) | ✅ | 15b | 2026-11-29 · branch feat/core · tanpa perubahan gameplay |

## Sprint 2 — Gameplay Inti / Level 1 (GDD §8)
| Fitur | Status | Prompt | Catatan |
|---|---|---|---|
| Cabut sawit + tanam pohon + Forest Health | ✅ | 06 | 2026-11-29 · branch `feat/gameplay-l1` · `env_palm_oil`/`env_soil_patch`/`env_tree_sapling` + `ui_forest_health_bar`; parameter di `data/balance.json` (§`harvest`); `GameState.seed_count` stub; sinyal `noise_emitted`/`forest_health_changed`/`sapling_trampled`; uji logika 14/14 PASS · log `docs/logs/06_harvest_plant.txt` |
| Inventory (GLoot) + shop NPC + upah | ✅ | 07 | 2026-11-29 · branch `feat/gameplay-l1` · GLoot 3.0.2 aktif; protoset `data/items/items.json` (5 item); inventory runtime di `GameState` (kapasitas `balance.json` §`inventory`=8); `ui_inventory` (Tab); `npc_shop`/`ui_shop` + `grant_wage`/snapshot aman (D-012); uji logika 58/58 PASS · log `docs/logs/07_inventory_shop.txt` |
| Sanity/HP + fail/retry | ✅ | 08 | 2026-11-29 · branch `feat/gameplay-l1` · `GameState` sanity/hp (`data/balance.json` §`stats`) + `SignalBus.stats_changed`; `ui_hud` (bar Sanity/HP, obat `use_medicine`=Q, debug `F9` hanya debug build); `fail_handler` → `lvl_village` → dialog `fail.dialogue` → ulang stage; `restore_snapshot` (D-012) + Forest Health & fase SIANG direset; uji logika 31/31 PASS · log `docs/logs/08_sanity_hp.txt` |
| Stealth dasar (patroli, kerucut pandang, semak) | ✅ | 09 | 2026-11-29 · branch `feat/gameplay-l1` · `enemy_patrol` (waypoints offset + jeda, kerucut Area2D/CollisionPolygon2D/Polygon2D, RayCast2D LOS, meter deteksi 0–1, jongkok memperlambat, spot→sanity−15→cooldown) + `env_bush` (`is_hidden`); parameter `data/balance.json` §`stealth`; uji headless 22/22 PASS · log `docs/logs/09_stealth_base.txt` |
| Level 1 tersusun lengkap | ✅ | 10 | 2026-11-29 · branch `feat/gameplay-l1` · `lvl_1` 4 zona (jalan/hutan/sawit/semak) + Y-sort; 2 kamera, 2 bukti, 6 sawit (wajib 5), 5 tanam, 1 patroli, 1 semak; `level_objectives` (99 baris kode) + `ui_objectives` + `SignalBus.level_objectives_complete`; desa: intro NPC, upah NPC (`grant_wage` via dialog `do`), pintu Level 1, pesan "Level 2 segera hadir"; parameter `balance.json` §`level_1`; probe logika + `run_project` lulus, errors=[] · log `docs/logs/10_level_1.txt` |
| QA & integrasi Sprint 2 (review manusia) | ✅ | 16 | 2026-11-30 · branch `feat/gameplay-l1` · laporan `docs/QA_SPRINT2.md` + `docs/logs/16_qa.txt`; harness end-to-end 99/99 PASS; `run_project` village & lvl_1 `errors=[]`; BUG-003 (snapshot fase-MALAM) diperbaiki; temuan playtest #1 ditutup di 16b/16c (diverifikasi manual user 2026-11-30) · ditandai ✅ di Prompt 17 atas persetujuan user |
| 16b bug fix (hasil playtest #1) | ✅ | 16b | 2026-11-30 · branch `feat/gameplay-l1` · 6 isu diperbaiki: BUG-001 (tombol debug upah), BUG-002 (PhaseTrigger desa dihapus), BUG-004 (inventory di desa), BUG-005 (patroli keluar map), BUG-006 (label bibit), BUG-007 (slot kosong); plus log `[CURRENCY]` debug; `docs/logs/16b_verify.txt` + `16b_currency.txt` · **diverifikasi manual user 2026-11-30** |
| 16c Sprint 2 polish (Ibu state dialog, gating L1, fail toast, inventory lock) | ✅ | 16c | 2026-11-30 · branch `feat/gameplay-l1` · Ibu state-aware (`village_ibu_first/after_fail/after_l1`), gate `DepartDoor` via `gate_meta` (AS-044), fail toast + auto-dialog Ibu, inventory lock (AS-045/BUG-008); probe headless 14/14 PASS; `run_project` village/lvl_1 & 4 skenario state `errors=[]`; `level_objectives.gd` tetap 100 baris kode · log `docs/logs/16c_verify.txt` |

## Sprint 3 — Level 2, Boss, Cerita Penuh (GDD §8)
| Fitur | Status | Prompt | Catatan |
|---|---|---|---|
| Penjaga hutan (trigger ceroboh, serangan, suara/bayangan) | ✅ | 11 | 2026-11-30 · branch `feat/guardian-l2` · `GameState.recklessness` (noise/jongkok, bibit terinjak, decay) + `data/guardians.json` 4 varian + `enemy_guardian` (fase tanda/serang) + `guardian_spawner` (flag L1 false / lvl_test_iso true); D-017 dialog freeze untuk guardian, patroli, dan decay; probe headless 25/25 PASS; `run_project` lvl_test_iso & lvl_1 `errors=[]` · log `docs/logs/11_guardian.txt` |
| Level 2 | ✅ | 12 | 2026-11-30 · branch `feat/guardian-l2` · `scenes/lvl_2.tscn` 5 zona (jalan masuk, area gelap, gudang bibit, jalur truk, kebun sawit) + 2 patroli + 5 semak + overlay gelap + `genderuwo` (`guardian_attack_enabled=true`); objektif dari `data/levels/lvl_2_objectives.json` (gudang/truk/aparat/sawit/bibit, angka `balance.json` §`levels.lvl_2`) lewat `level_objectives.gd` yang diparameterkan (AS-051); alur siang→malam→pagi + pintu L3 ("segera hadir"); desa `Level2Door` → `lvl_2`; fail/retry L2 OK; probe headless 20/20 PASS + fail 6/6 PASS; `run_project` lvl_2 & village `errors=[]`; BUG-010 fixed; durasi est. ±8–9 mnt · log `docs/logs/12_level_2.txt` |
| Boss Level 3 + ritual sesajen | ✅ | 13 | 2026-11-30 · branch `feat/boss-ending` · `scenes/lvl_3.tscn` (arena + 3 penghalang + altar) · `boss_makelar` kejar + serangan kontak ber-cooldown (parameter `balance.json` §`boss`) · `env_altar` ritual sesajen (dikonsumsi saat mulai, terputus+reset bila menjauh, timer level) · `boss_ghost_effects` hantu `boss_placeholder` mengganggu boss (slow/confuse/stun, bar keberanian turun) · `ui_boss_bar`; sinyal `ritual_completed`/`boss_defeated`/`boss_player_defeated`; `lvl_3` di `data/levels.json`; pintu Level 3 di desa; 3 commit (`chase ai`/`altar ritual`/`ghost harassment`); probe headless 43/43 PASS + `run_project` lvl_3/village `errors=[]` · log `docs/logs/13_boss.txt` |
| Ending, epilog, kartu fakta, menu utama, pause | ✅ | 14 | 2026-11-30 · branch `feat/boss-ending` · menu utama `ui_main_menu` (main scene, Mulai/Keluar) + `ui_pause` (ESC, `process_mode=ALWAYS`) via host `ui_inventory`; `lvl_prolog` memutar `prolog.dialogue` → desa; `lvl_epilog` (epilog.dialogue → citra placeholder → 3 kartu `data/facts/karhutla.json` → `ui_end_screen`); `lvl_boss_defeat` (oknum menang) → desa lewat alur gagal → retry `lvl_3`; cabang boss di `fail_handler` (`boss_defeated`→epilog, `boss_player_defeated`→scene kalah); probe headless 28/28 PASS; `run_project` menu/lvl_3/village `errors=[]`; BUG-011 dicatat · log `docs/logs/14_ending.txt` |

## Hari 13–14 — Stabilisasi & Penyerahan
| Fitur | Status | Prompt | Catatan |
|---|---|---|---|
| Regresi penuh + build Windows/Linux + dokumentasi penyerahan | 🚧 | 17 | 2026-11-30 · branch `feat/build` · regresi penuh **59/59 PASS** (Menu → Prolog → L1 → L2 → L3 → Epilog + jalur kalah boss); `run_project` 7 scene `errors=[]`; **BUG-012 (Critical)** alur L2→L3 diperbaiki atas persetujuan user; `export_presets.cfg` + `icon.svg` + `docs/QA_FINAL.md` + `docs/TEST_WINDOWS.md` + `docs/HANDOVER.md` siap; **export build ditunda atas instruksi user (feature freeze belum diumumkan)** · log `docs/logs/17_qa_regression.txt` |
| Integritas alur, audit ekonomi, renderer Compatibility + smoke | ✅ | 18 | 2026-12-01 · branch `feat/integrity-fix` · **A**: `GameState.reset_new_game()` dipanggil "Mulai" (BUG-011 fixed), pesan gating Level 1 → Level 2 (BUG-013 fixed), `Level3Door` desa ter-gate `l2_completed` (+`gate_requires_meta`, bypass hanya build debug); **B**: `run_stats.cameras_placed` + `env_camera_spot` beri umpan balik & sekali pakai, `ensure_ritual_supply()` di altar (flag `boss.free_sesajen_if_missing`), `baterai` dihapus, `perbekalan` → `use_supplies` (R) pulihkan sanity, `docs/ECONOMY.md`; **C**: renderer `gl_compatibility` (D-018), `exclude_filter` scene uji + `docs/`/`prompts/`, mode `--smoke`, build Linux `[SMOKE] OK` (`debug_build=false`) + build Windows diekspor; probe **30/30 PASS**, 7 scene `script_errors=0` · log `docs/logs/18_flow.txt`, `18_renderer.txt`, `18_build_linux.txt` |
| Onboarding, keterbacaan stealth & umpan balik | ✅ | 19 | 2026-12-01 · branch `feat/ux-readability` · 3 commit (`d26ee7c` tutorial+HUD, `b21900d` stealth, `67e088e` feedback) · **A** `ui_tutorial_hint` + `data/tutorial.json` (6 petunjuk sekali/run via meta `tutorial_seen`, flag `show_hints`) + label HUD "Mental"/"HP" + ikon; **B** indikator `?`/`!`+bar di patroli (ambang `stealth.detection_warn_threshold`), `occluder_fade` (grup `occluders`, L1 pohon/sawit, L2 pohon/sawit, L3 pilar), `objective_hint` (idle `hint.idle_seconds`); **C** flash damage, getar kamera (`reduce_shake`), `CPUParticles2D` cabut/tanam, "+10 Hutan", toast objektif, vignette radial ambang 50/25 + bisikan; probe **70/70 PASS** (19A 21, 19B 23, 19C 26), `run_project` lvl_1/2/3 `errors=[]` · BUG-014 dicatat · log `docs/logs/19_onboarding.txt` |
| Menu opsi, aksesibilitas, dialog & audio terpasang | ✅ | 20 | 2026-12-01 · branch `feat/options-audio` · 3 commit (`settings+options`, `dialog skip/pause`, `audio+viz`) · **A** `Settings` static (`user://settings.cfg`, ConfigFile) volume Master/Music/SFX/Ambient, fullscreen (F11), skala UI 100/125/150, reduce_shake, show_hints, show_sound_captions, kecepatan teks; diterapkan `SceneManager._ready`; `ui_options` 5 tab (Kontrol dibaca dari `InputMap` runtime) + tombol Opsi di menu utama/pause; **B** pause: konfirmasi Menu Utama + blokir saat dialog/toko/fade/opsi; dialog: aksi `dialog_skip` (X), tombol "Lewati semua" menelusuri baris lewat `get_next_dialogue_line` sehingga `do` dieksekusi tepat sekali & berhenti di pilihan; **C** `default_bus_layout.tres` (Master/Music/SFX/Ambient), `audio_cues` di menu/desa/lvl_1–3/epilog, `SignalBus.guardian_sign(position, variant_id)` → SFX + keterangan arah + denyut tepi layar (flag show_sound_captions), langkah kaki di `player.gd`; probe **35/35 PASS**, 6 scene `script_errors=0`; audio sintetis opsional TIDAK dibuat (timebox) · log `docs/logs/20_options_audio.txt` |

## Fitur Should/Could (tidak punya prompt, butuh persetujuan user sebelum dikerjakan)
| Fitur | Status | Prompt | Catatan |
|---|---|---|---|
| Kamera pengintai dengan rekaman petunjuk | ⬜ | — | GDD §6 Should |
| Alert meter & baterai kamera | ⬜ | — | GDD §6 Should |

### TODO — bersihkan data/levels.json
- `lvl_1` sudah diisi (Prompt 10); `village` juga diisi path scene desa
- `lvl_2` sudah diisi (Prompt 12) → `res://scenes/lvl_2.tscn`
- `lvl_3` sudah diisi (Prompt 13) → `res://scenes/lvl_3.tscn`
- `data/levels.json`: `prolog` → `res://scenes/lvl_prolog.tscn`, `epilog` → `res://scenes/lvl_epilog.tscn` (Prompt 14). Id uji `lvl_test_a`/`lvl_test_b` **masih dibiarkan** sampai scene uji terkait dipensiunkan: `lvl_test_a.tscn`, `lvl_test_b.tscn`, dan `lvl_sprint1_demo.tscn` masih menunjuk id tersebut lewat `env_level_exit`; menghapus id akan memutus pintu uji itu. Hapus bersamaan saat scene uji dipensiunkan.

### TODO — verifikasi di Prompt 17
- [ ] Build Windows rilis: tombol `[DEBUG] Terima upah` di shop harus TIDAK tampil
- [ ] Build Windows rilis: F9 (debug_sanity) harus TIDAK berfungsi
- [ ] Build Windows rilis: log `[CURRENCY]` tidak muncul di console
- [x] Regresi penuh (harness 59/59 PASS) + `docs/QA_FINAL.md` (2026-11-30)
- [x] `export_presets.cfg`, `icon.svg`, `docs/TEST_WINDOWS.md`, `docs/HANDOVER.md` (2026-11-30)
- [ ] Export build Windows + Linux via CLI (ditunda: menunggu feature freeze dari manusia)
- [ ] Uji build Linux di mesin ini (setelah export) + simpan log `docs/logs/17_build.txt`
- [ ] Uji build Windows oleh manusia (`docs/TEST_WINDOWS.md`)

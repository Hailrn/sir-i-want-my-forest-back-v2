extends Node
## SignalBus — autoload stub (Sprint 0, Prompt 00).
## Hanya deklarasi sinyal awal. Tidak ada logika di sini.
##
## Catatan (Prompt 15b): tiap sinyal di bawah ini memang tidak dipakai **di dalam
## kelas ini** (hanya dideklarasikan, lalu dipancarkan/dihubungkan lintas skrip via
## `SignalBus.<nama>`), sehingga GDScript memunculkan warning "declared but never
## explicitly used in the class". Warning dibungkam dengan
## `@warning_ignore("unused_signal")` tanpa mengubah nama, parameter, atau sifat aktif
## sinyal. Jangan hapus anotasi sebelum sinyal benar-benar dipakai/hapus.

## Dipakai Prompt 03: dipancarkan `ui_dialogue_balloon`, dihubungkan `player`/`npc_dialog`.
@warning_ignore("unused_signal")
signal dialog_started
## Dipakai Prompt 03: dipancarkan `ui_dialogue_balloon`, dihubungkan `player`/`npc_dialog`.
@warning_ignore("unused_signal")
signal dialog_ended
## Dipancarkan GameState.set_phase() saat fase hari berganti (Prompt 05).
## `phase` memakai nilai enum GameState.Phase (SIANG=0, MALAM=1, PAGI=2).
@warning_ignore("unused_signal")
signal phase_changed(phase: int)
## Dipancarkan saat objek menimbulkan suara (Prompt 06: cabut sawit).
## `position` = lokasi suara (global), `radius` = jangkauan suara (px) dari
## `data/balance.json`. Dipakai Prompt 09/11 (enemy_patrol/guardian mendengar suara).
@warning_ignore("unused_signal")
signal noise_emitted(position: Vector2, radius: float)
## Dipancarkan GameState saat `forest_health` berubah (Prompt 06).
## `value` = nilai Forest Health terbaru (0–100).
@warning_ignore("unused_signal")
signal forest_health_changed(value: int)
## Dipancarkan saat pemain menginjak bibit/pohon muda (Prompt 06).
## `position` = lokasi bibit yang terinjak. Konsumen (penjaga hutan) menyusul di Prompt 11.
@warning_ignore("unused_signal")
signal sapling_trampled(position: Vector2)
## Dipakai Prompt 09: dipancarkan `enemy_patrol` saat meter deteksi penuh (pemain
## terlihat). Konsumen penjaga hutan menyusul Prompt 11. Tanpa parameter (AS-001).
@warning_ignore("unused_signal")
signal player_spotted
## Dipancarkan GameState saat `sanity` atau `hp` berubah (Prompt 08).
## `sanity`/`hp` = nilai terbaru (0..maks dari `data/balance.json`). ui_hud
## menyegarkan bar; fail_handler memicunya alur gagal bila salah satu mencapai 0.
@warning_ignore("unused_signal")
signal stats_changed(sanity: int, hp: int)
## Dipancarkan `level_objectives` (Prompt 10) saat semua objektif Level 1 selesai.
## Tanpa parameter (AS-001); konsumen mengaktifkan pintu keluar / memperbarui UI.
@warning_ignore("unused_signal")
signal level_objectives_complete
## Dipancarkan GameState saat `recklessness` berubah (Prompt 11).
## `value` = nilai kericuhan terbaru (0..`guardian.recklessness_max`).
@warning_ignore("unused_signal")
signal recklessness_changed(value: int)
## Dipancarkan `enemy_guardian` saat masuk fase tanda (Prompt 11, ambang rendah).
@warning_ignore("unused_signal")
signal guardian_sign_phase
## Dipancarkan `enemy_guardian` pada fase tanda (Prompt 20C) dengan posisi
## sumber suara (global) dan id varian hantu. Konsumen: `audio_cue` (SFX +
## keterangan visual arah suara) dan sistem isyarat visual lain.
@warning_ignore("unused_signal")
signal guardian_sign(position: Vector2, variant_id: String)
## Dipancarkan `enemy_guardian` saat masuk fase serang (Prompt 11, ambang tinggi).
@warning_ignore("unused_signal")
signal guardian_attack_phase
## Dipancarkan `enemy_guardian` secara berkala (interval dari `data/balance.json`
## §`guardian.jumpscare_interval`) untuk efek kaget layar penuh. `ui_hud`
## menampilkan foto jumpscare (placeholder) sesaat. Hanya level yang memiliki
## penjaga hutan (lvl_1/2) yang memicunya.
@warning_ignore("unused_signal")
signal guardian_jumpscare
## Dipancarkan `env_evidence` saat bukti ditemukan; `level_objectives` menampilkan
## kartu fakta karhutla (bisa ditutup) dari `data/facts/karhutla.json` sesuai
## `index`. Terpisah dari kartu fakta akhir level (yang muncul saat semua objektif
## selesai).
@warning_ignore("unused_signal")
signal fact_card_requested(index: int)
## Dipancarkan saat pemain memakai item dari inventory/hotbar dan ingin memberi
## umpan balik singkat (mis. "Bibit harus ditanam di titik tanam"). `ui_hud`
## menampilkannya sebagai toast (permintaan user 2026-12-08).
@warning_ignore("unused_signal")
signal item_feedback(message: String)
## Dipancarkan `env_altar` saat ritual sesajen selesai (Prompt 13).
## `boss_ghost_effects` memakainya untuk memunculkan hantu pengganggu boss.
@warning_ignore("unused_signal")
signal ritual_completed
## Dipancarkan `boss_makelar` saat "keberanian" boss habis (Prompt 13).
## Ending/kartu fakta menyusul di Prompt 14.
@warning_ignore("unused_signal")
signal boss_defeated
## Dipancarkan `boss_makelar` saat Disa tumbang di arena (Prompt 13).
## Scene kalah khusus dibuat di Prompt 14; untuk sekarang fail-handler biasa.
@warning_ignore("unused_signal")
signal boss_player_defeated

## Pemicu petunjuk kontekstual (Prompt 19). `hint_id` mengacu ke kunci di
## `data/tutorial.json`; `ui_tutorial_hint` menampilkannya sekali per run.
## Pemancar: `env_palm_oil` ("hold_interact"), `enemy_patrol`
## ("sprint_near_patrol"), dan sistem lain yang relevan.
@warning_ignore("unused_signal")
signal tutorial_event(hint_id: String)

## Dipancarkan `level_objectives` setiap progres objektif (Prompt 19).
## `objective_hint` memakainya untuk mereset timer idle dan menyembunyikan panah.
@warning_ignore("unused_signal")
signal objective_progressed(objective_id: String, count: int, required: int)
## Dipancarkan `level_objectives` saat satu objektif mencapai target (Prompt 19);
## `ui_hud` menampilkannya sebagai toast.
@warning_ignore("unused_signal")
signal objective_completed(objective_label: String)

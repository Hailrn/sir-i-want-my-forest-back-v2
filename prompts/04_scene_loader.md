> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 04 — Scene Loader
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §3, §5 (urutan Prolog → L1 → L2 → L3 → Epilog).
**Prerequisite:** 03 ✅
**Tugas:** Implementasi nyata `SceneManager`. (1) `change_scene(path: String, spawn_id: StringName = &"default")` dengan fade out/in (`ColorRect` di `CanvasLayer` milik autoload), memuat scene baru, lalu menempatkan Player pada `Marker2D` grup `spawn_points` yang `name == spawn_id`. (2) `data/levels.json`: peta id level → path (`prolog`, `village`, `lvl_1`, `lvl_2`, `lvl_3`, `epilog`; path yang belum ada bernilai `null`). (3) `scripts/env_level_exit.gd` (`Interactable`) dengan `@export target_level_id` dan `spawn_id`. (4) Dua scene uji: `scenes/lvl_test_a.tscn` dan `lvl_test_b.tscn` dengan pintu pulang-pergi. `GameState` tidak boleh ter-reset saat pindah scene.
**File yang boleh disentuh:** `autoload/scene_manager.gd`, `data/levels.json`, `scripts/env_level_exit.gd`, `scenes/env_level_exit.tscn`, `scenes/lvl_test_a.tscn`, `scenes/lvl_test_b.tscn`.
**JANGAN:** mengubah scene lain, membuat level asli, menambah save/load, mengubah `player.tscn` (cara menangani Player antar-scene: pilih yang paling sederhana dan catat di DECISIONS Asumsi Sementara).
**DoD:** A↔B bolak-balik dengan fade; player muncul di spawn yang benar; `GameState.currency` (nilai uji) bertahan; tidak ada error atau node ganda.
**Verifikasi MCP:** `run_project` `lvl_test_a.tscn`; lakukan perpindahan beberapa kali; `get_debug_output`.
**Update dokumentasi:** PROGRESS.md (04), ASSETS.md, DECISIONS.md (Asumsi Sementara), BUGS.md.
**Git:** branch `feat/core`, commit `feat(scene): scene manager with fade transition and spawn points`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 08 — Sanity/HP & Fail/Retry
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md (D-011, D-012), ASSETS.md, docs/GDD.md §4.2 (sanity/HP, gagal), §4.4.
**Prerequisite:** 07 ✅
**Tugas:** (1) `GameState.sanity`, `GameState.hp` (maks dari `data/balance.json`) dengan API `apply_sanity_damage(amount, source)`, `apply_hp_damage(amount, source)`, `heal(amount)` dan sinyal `SignalBus.stats_changed`. (2) Pemakaian item `obat` dari inventory memulihkan sanity (tombol `use_medicine`). (3) `scenes/ui_hud.tscn`: bar sanity & HP, tampil di level. (4) Fail: bila sanity ≤ 0 atau hp ≤ 0, fade out → `SceneManager.change_scene` ke `scenes/lvl_village.tscn` (desa sederhana; bila belum ada, buat minimal: 1 spawn + `npc_shop` + `env_phase_trigger`) → pemain bicara dengan NPC (dialog placeholder `data/dialog/fail.dialogue`) → ulang stage. Saat fail: `restore_snapshot()` (currency & item sesuai snapshot Prompt 07), `forest_health` dan progres level direset, fase kembali ke SIANG. (5) Tombol debug (`F9`: kurangi sanity 25) hanya aktif di debug build.
**File yang boleh disentuh:** `autoload/game_state.gd`, `autoload/signal_bus.gd`, `scenes/ui_hud.tscn`, `scripts/ui_hud.gd`, `scenes/lvl_village.tscn`, `data/dialog/fail.dialogue`, `data/balance.json`, `scripts/fail_handler.gd`, `scenes/lvl_test_a.tscn` (menaruh HUD).
**JANGAN:** membuat musuh (itu Prompt 09), mengubah aturan fail di GDD, menambah efek visual/audio, mengubah shop.
**DoD:** Damage menurunkan bar; obat memulihkan; sanity 0 memicu alur fail dan Disa kembali ke desa; currency tidak berkurang; item terakhir dibeli tetap ada; stage dapat diulang; tidak ada error.
**Verifikasi MCP:** `run_project`; beli item, masuk level uji, `F9` hingga fail, cek currency/inventory; `get_debug_output`.
**Update dokumentasi:** PROGRESS.md (08), ASSETS.md, DECISIONS.md, BUGS.md.
**Git:** branch `feat/gameplay-l1`, commit `feat(sanity): sanity/hp, fail and retry with safe currency`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

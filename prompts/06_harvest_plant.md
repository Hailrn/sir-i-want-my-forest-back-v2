> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 06 — Harvest & Plant
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §4.2 (cabut sawit, tanam pohon), §5 (Level 1: tanam 5 bibit).
**Prerequisite:** 05 ✅
**Tugas:** (1) `scenes/env_palm_oil.tscn` (`Interactable` dengan `hold_duration` dari `data/balance.json`, progress bar kecil di atas objek). Saat selesai: objek hilang, muncul `scenes/env_soil_patch.tscn` di posisi sama, dan pancarkan `SignalBus.noise_emitted(position, radius)` (radius dari balance.json). (2) `env_soil_patch.tscn` (`Interactable`): menanam mengurangi `GameState.seed_count` (**stub sementara**, akan digantikan inventory di Prompt 07) dan mengganti dirinya dengan `scenes/env_tree_sapling.tscn`. (3) `GameState.forest_health` (0–100) naik per pohon ditanam (nilai dari balance.json) dan memancarkan `SignalBus.forest_health_changed`. (4) `scenes/ui_forest_health_bar.tscn`. (5) Bila pemain menginjak sapling, pancarkan `SignalBus.sapling_trampled` (hanya sinyal; konsumennya di Prompt 11).
**File yang boleh disentuh:** `scenes/env_palm_oil.tscn`, `scenes/env_soil_patch.tscn`, `scenes/env_tree_sapling.tscn`, `scenes/ui_forest_health_bar.tscn`, `scripts/env_palm_oil.gd`, `scripts/env_soil_patch.gd`, `scripts/env_tree_sapling.gd`, `scripts/ui_forest_health_bar.gd`, `autoload/game_state.gd`, `autoload/signal_bus.gd`, `data/balance.json`, `scenes/lvl_test_iso.tscn`.
**JANGAN:** membuat inventory/shop, menambah animasi, mengubah Interactable (gunakan `hold_duration` yang sudah ada; jika kurang, tanya user), membuat logika penjaga hutan.
**DoD:** Menahan E pada sawit menampilkan progress dan menyelesaikan cabut; tanah muncul; tanam dengan `seed_count > 0` menaikkan Forest Health; `seed_count == 0` menolak dengan pesan; sinyal noise terpancar; tidak ada error.
**Verifikasi MCP:** `run_project` `lvl_test_iso.tscn` (3 sawit, `seed_count = 3` untuk uji); `get_debug_output`.
**Update dokumentasi:** PROGRESS.md (06), ASSETS.md (sawit/tanah/sapling/bar), DECISIONS.md (Asumsi Sementara: `seed_count` stub), BUGS.md.
**Git:** branch `feat/gameplay-l1`, commit `feat(harvest): uproot palm oil, plant saplings, forest health`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

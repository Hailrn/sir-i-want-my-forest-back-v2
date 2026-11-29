> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 09 — Stealth Base
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md (D-007, D-011), ASSETS.md, docs/GDD.md §4.2 (stealth), §4.4 (Level 1 santai), §6 (stealth dasar 1 jenis patroli).
**Prerequisite:** 08 ✅
**Tugas:** (1) `scenes/enemy_patrol.tscn` (`CharacterBody2D`, placeholder `@export texture`): patroli melewati `Path2D`/array `waypoints` dengan jeda di tiap titik. (2) Kerucut pandang: `Area2D` + `CollisionPolygon2D` (sudut dan jarak dari balance.json) + `RayCast2D` untuk cek garis pandang terhalang; visualisasi kerucut via `Polygon2D` semi-transparan. (3) Deteksi: bila player di kerucut, tidak terhalang, dan tidak bersembunyi, meter `detection` (0–1) naik (lebih lambat bila jongkok); mencapai 1 → `SignalBus.player_spotted`, `GameState.apply_sanity_damage(...)`, lalu musuh kembali patroli setelah cooldown (belum ada kejaran). (4) `scenes/env_bush.tscn` (`Area2D`): player di dalam → `is_hidden = true`. (5) Musuh mendengar `noise_emitted` dalam radius → menoleh ke arah suara (tanpa mengejar).
**File yang boleh disentuh:** `scenes/enemy_patrol.tscn`, `scripts/enemy_patrol.gd`, `scenes/env_bush.tscn`, `scripts/env_bush.gd`, `scripts/player.gd` (hanya menambah `is_hidden`, maks 5 baris), `data/balance.json`, `autoload/signal_bus.gd`, `scenes/lvl_test_iso.tscn`.
**JANGAN:** menambah alert meter UI global, kejar-kejaran, jenis musuh ke-2, mengubah sistem sanity/HP, memakai addon.
**DoD:** Musuh berpatroli; terdeteksi di kerucut mengurangi sanity setelah meter penuh; bersembunyi di semak mencegah deteksi; tembok/penghalang memblokir pandangan; jongkok memperlambat deteksi; suara cabut membuat musuh menoleh; tidak ada error.
**Verifikasi MCP:** `run_project` `lvl_test_iso.tscn`; uji tiap skenario; `get_debug_output` (log deteksi); screenshot kerucut bila bisa.
**Update dokumentasi:** PROGRESS.md (09), ASSETS.md (musuh, semak), BUGS.md.
**Git:** branch `feat/gameplay-l1`, commit `feat(stealth): patrol, vision cone, hiding in bushes`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 01 — Player Movement
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md (D-003, D-004, D-013), ASSETS.md, docs/GDD.md §4.2, §10 (risiko isometrik).
**Prerequisite:** 00 ✅
**Tugas:** Buat `player.tscn` (`CharacterBody2D`) dengan placeholder `ColorRect`+`Label` ("DISA") dan `@export var texture: Texture2D`, `CollisionShape2D`, `Camera2D` (follow, smoothing, limit bisa diatur). Gerak 8 arah: input dinormalisasi lalu sumbu Y diskalakan 0.5 (D-013). Dua mode: jalan dan jongkok (tahan tombol; kecepatan lebih rendah; properti publik `is_crouching: bool` dan `noise_radius: float` untuk stealth nanti). Semua angka (speed, crouch multiplier, smoothing) lewat `@export`. Input map: `move_up/down/left/right` (WASD+panah), `crouch` (Ctrl/Shift), `interact` (E). Buat `scenes/lvl_test_iso.tscn` berisi `TileMapLayer` isometrik (tile 64×32, tile placeholder sederhana) dan 3 `ColorRect` "pohon" ber-`y_sort_enabled` untuk menguji urutan depth.
**File yang boleh disentuh:** `scenes/player.tscn`, `scripts/player.gd`, `scenes/lvl_test_iso.tscn`, `assets/placeholders/*` (tile/ikon), `project.godot` (hanya input map), `ASSETS.md`.
**JANGAN:** refactor autoload, menambah interaksi/dialog/stealth, memakai addon, hardcode tekstur, membuat animasi.
**DoD:** Player bergerak 8 arah tanpa jitter; kamera mengikuti; jongkok memperlambat; Y-sort benar (player di depan/belakang pohon sesuai posisi); tidak ada error.
**Verifikasi MCP:** `run_project` pada `lvl_test_iso.tscn`; `get_debug_output`; bila bisa, screenshot posisi di depan dan belakang pohon.
**Update dokumentasi:** PROGRESS.md (01), ASSETS.md (tile & player placeholder), BUGS.md, DECISIONS.md (jika D-004/D-013 dikonfirmasi user, catat statusnya; jangan ubah sendiri).
**Git:** branch `feat/core`, commit `feat(player): 8-direction isometric movement and camera`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

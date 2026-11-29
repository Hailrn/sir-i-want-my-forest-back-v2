> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 12 — Level 2
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §3 (poin 4), §4.4 (kesulitan menengah), §5 (Level 2).
**Prerequisite:** 11 ✅
**Tugas:** Susun `scenes/lvl_2.tscn` dengan memakai ulang sistem yang ada. (1) Area lebih luas (±4–5 zona), **2 patroli**, beberapa `env_bush`, **area gelap** (`CanvasModulate`/`PointLight2D` sederhana atau overlay `ColorRect` per zona; senter/visibilitas terbatas cukup berupa overlay gelap, tanpa shader). (2) Objektif sesuai GDD §5: cari gudang bibit/jalur truk (`env_evidence` bertanda khusus), cabut dan tanam lebih banyak (jumlah dari balance.json), kumpulkan bukti yang mengarah ke aparat (`bukti_aparat`, teks placeholder). (3) `data/levels/lvl_2_objectives.json` memakai `level_objectives.gd` yang sama. (4) `guardian_attack_enabled = true`. (5) Alur siang (dialog `data/dialog/lvl2_intro.dialogue` placeholder) → malam → pagi → pintu ke Level 3 (null dulu → "Segera hadir"). Parameter kesulitan lebih tinggi dari L1 lewat balance.json (bagian `levels.lvl_2`).
**File yang boleh disentuh:** `scenes/lvl_2.tscn`, `data/levels/lvl_2_objectives.json`, `data/dialog/lvl2_*.dialogue`, `data/balance.json`, `data/levels.json`, `scenes/lvl_village.tscn` (hanya menambah pintu/trigger Level 2).
**JANGAN:** mengubah skrip sistem inti, membuat jenis musuh baru, menulis cerita final, menyentuh Level 1, menambah kamera pengintai.
**DoD:** Level 2 dapat ditamatkan siang→pagi; 2 patroli aktif; area gelap terlihat; guardian menyerang bila ceroboh; bukti aparat dapat dikumpulkan; fail/retry bekerja; tidak ada error; durasi ±8–9 menit (catat).
**Verifikasi MCP:** `run_project`; mainkan penuh; `get_debug_output`.
**Update dokumentasi:** PROGRESS.md (12), ASSETS.md, DECISIONS.md, BUGS.md.
**Git:** branch `feat/guardian-l2`, commit `feat(level2): compose level 2 with more patrols, dark zones, guardian attacks`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

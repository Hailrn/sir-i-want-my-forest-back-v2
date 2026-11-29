> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 10 — Level 1
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §3 (poin 3), §4.1, §5 (Level 1), §4.4.
**Prerequisite:** 09 ✅ (dan 03, 04, 05, 06, 07, 08)
**Tugas:** Susun `scenes/lvl_1.tscn` dan alur siang → malam → pagi. (1) 3–5 zona semi-open (TileMapLayer + Y-sort): area jalan masuk, jalur hutan, area sawit, semak. (2) Objektif sesuai GDD §5: pasang 2 kamera (**sementara hanya titik interaksi `env_camera_spot`; fitur rekaman kamera pengintai adalah Should dan di luar prompt ini, catat di DECISIONS**), kumpulkan 1–2 bukti (`env_evidence`, `Interactable` + teks placeholder), cabut sawit (jumlah dari balance.json), tanam 5 bibit; 1 patroli; 1 `env_bush`; HUD dan bar Forest Health. (3) `scripts/level_objectives.gd` (≤100 LOC): daftar objektif dari `data/levels/lvl_1_objectives.json`, hitung progres lewat sinyal, `SignalBus.level_objectives_complete`, plus `scenes/ui_objectives.tscn`. (4) Alur: siang di `lvl_village` (shop, dialog NPC placeholder `data/dialog/lvl1_intro.dialogue`) → trigger berangkat → MALAM di `lvl_1` → semua objektif selesai → pintu keluar aktif → PAGI: NPC memberi upah (`grant_wage`) → pintu ke Level 2 (target `lvl_2` null dulu → tampilkan pesan "Segera hadir").
**File yang boleh disentuh:** `scenes/lvl_1.tscn`, `scripts/level_objectives.gd`, `scenes/ui_objectives.tscn`, `scenes/env_camera_spot.tscn`, `scenes/env_evidence.tscn`, `data/levels/lvl_1_objectives.json`, `data/dialog/lvl1_*.dialogue`, `data/levels.json`, `scenes/lvl_village.tscn` (hanya menambah NPC/trigger Level 1).
**JANGAN:** mengubah skrip sistem inti (cabut, tanam, stealth, sanity) di luar bug fatal yang dilaporkan dulu ke user; menambah fitur kamera pengintai penuh; menulis cerita final; membuat Level 2.
**DoD:** Level 1 dapat ditamatkan dari siang sampai pagi; fail dan retry bekerja di level ini; upah masuk; shop memberi item; tidak ada error; durasi main kira-kira 7–8 menit (diukur kasar, catat).
**Verifikasi MCP:** `run_project` `lvl_village.tscn` dan mainkan satu putaran penuh; `get_debug_output`; log objektif; screenshot bila bisa.
**Update dokumentasi:** PROGRESS.md (10), ASSETS.md, DECISIONS.md, BUGS.md.
**Git:** branch `feat/gameplay-l1`, commit `feat(level1): compose level 1 with objectives and day flow`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 14 — Ending, Epilog, Menu & Pause
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §2.5, §3 (poin 6), §5 (Epilog), §6 (Must: menu, pause, layar akhir), §12 (pesan edukasi).
**Prerequisite:** 13 ✅
**Tugas:** Dua bagian berurutan; commit terpisah.
- **A. Menu & pause:** `scenes/ui_main_menu.tscn` (Mulai, Keluar; judul "Sir I want my forest back"), `scenes/ui_pause.tscn` (ESC; `process_mode = ALWAYS`; Lanjut, Menu Utama). Atur main scene ke menu utama; "Mulai" memulai Prolog (`prolog` di levels.json; bila Prolog belum tersusun, buat `scenes/lvl_prolog.tscn` minimal yang memutar `prolog.dialogue` lalu menuju `lvl_village`).
- **B. Epilog & akhir:** `scenes/lvl_epilog.tscn` (kartu teks berurutan dari `data/dialog/epilog.dialogue`, ilustrasi placeholder), `data/facts/karhutla.json` berisi kartu fakta **dengan teks placeholder** `[PLACEHOLDER — Game Research, wajib verifikasi sumber KLHK/BNPB]` (jangan mengarang data), `scenes/ui_fact_card.tscn`, `scenes/ui_end_screen.tscn` (tamat, kembali ke menu), `scenes/lvl_boss_defeat.tscn` (oknum menang; setelah itu mengulang stage sesuai aturan fail, memanfaatkan fail handler Prompt 08). Hubungkan `boss_defeated` → epilog dan `boss_player_defeated` → scene kalah.
**File yang boleh disentuh:** `scenes/ui_main_menu.tscn`, `scenes/ui_pause.tscn`, `scenes/ui_fact_card.tscn`, `scenes/ui_end_screen.tscn`, `scenes/lvl_epilog.tscn`, `scenes/lvl_boss_defeat.tscn`, `scenes/lvl_prolog.tscn`, `scripts/ui_*.gd`, `data/dialog/epilog.dialogue`, `data/facts/karhutla.json`, `data/levels.json`, `project.godot` (main scene, input `pause`), `scripts/fail_handler.gd` (hanya menambah cabang boss).
**JANGAN:** menulis teks edukasi/fakta final, menambah multi-ending, opsi/volume/bahasa, mengubah level atau sistem inti.
**DoD:** Menu → Prolog → Village berjalan; pause membekukan game dan dapat dilanjutkan; boss tumbang membuka epilog + kartu fakta + layar akhir → kembali ke menu; Disa mati di boss menampilkan scene kalah lalu mengulang stage; tidak ada error.
**Verifikasi MCP:** `run_project` dari menu; uji dua cabang boss (debug shortcut boleh sementara, hapus lagi sebelum commit atau bungkus `OS.is_debug_build()`); `get_debug_output`.
**Update dokumentasi:** PROGRESS.md (14), ASSETS.md (menu/ilustrasi/scene kalah), BUGS.md.
**Git:** branch `feat/boss-ending`, commit `feat(menu): main menu and pause`, `feat(ending): epilog, fact cards, boss defeat scene`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

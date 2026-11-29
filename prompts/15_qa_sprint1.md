> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 15 — QA & Integrasi Sprint 1 (⚠️ wajib review manusia)
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §8 (Sprint 1 DoD), §6 (Must), §10.
**Prerequisite:** 01–05 ✅ (jalankan segera setelah Prompt 05; lihat urutan di README_prompts.md)
**Tugas:** Integrasi dan uji **tanpa menambah fitur**. (1) Buat scene integrasi `scenes/lvl_sprint1_demo.tscn` yang menggabungkan: Player, tilemap kecil, NPC Ibu (dialog prolog), pintu ke scene lain, dan trigger fase. (2) Jalankan checklist manual dan catat hasil di `docs/QA_SPRINT1.md`: gerak 8 arah, jongkok, Y-sort, interaksi, dialog (buka/tutup/pilihan), scene transition (5x bolak-balik), fase siang→malam→pagi, tidak ada error/warning baru, FPS wajar, tidak ada node bocor setelah pindah scene. (3) Perbaiki **hanya bug kecil dalam file Prompt 01–05**; bug lain ke BUGS.md. (4) Susun daftar "Review manusia" dan **berhenti menunggu ✅ manusia**.
**File yang boleh disentuh:** `scenes/lvl_sprint1_demo.tscn`, `docs/QA_SPRINT1.md`, `BUGS.md`, file Prompt 01–05 (hanya perbaikan bug yang tercatat).
**JANGAN:** menambah fitur, mengubah desain, merge ke `main`, menandai Sprint 1 selesai sendiri.
**DoD:** Checklist QA terisi; tidak ada Critical bug terbuka; demo scene berjalan dari awal ke akhir tanpa error; laporan siap untuk review manusia.
**Verifikasi MCP:** `run_project` demo scene 3x berturut-turut; `get_debug_output` tiap kali; simpan log ke `docs/logs/15_qa.txt`.
**Update dokumentasi:** PROGRESS.md (15 → 🚧 sampai manusia menyetujui; manusia yang menandai ✅), BUGS.md.
**Git:** branch `feat/core`, commit `test(qa): sprint 1 integration scene and report`, push ke branch (merge ke main oleh manusia).
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

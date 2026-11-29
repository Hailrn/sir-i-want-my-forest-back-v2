> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 16 — QA & Integrasi Sprint 2 (⚠️ wajib review manusia)
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §8 (Sprint 2 DoD), §4.4, §10.
**Prerequisite:** 06–10 ✅, dan 15 disetujui manusia (✅)
**Tugas:** Uji Level 1 end-to-end **tanpa menambah fitur**. (1) Mainkan alur penuh: village (siang, shop) → Level 1 (malam) → pagi (upah). Catat di `docs/QA_SPRINT2.md`: shop (beli, uang kurang, slot penuh), cabut/tanam/Forest Health, sanity/HP, fail→retry (currency tak berkurang, item terakhir dibeli tetap), stealth (kerucut, semak, jongkok, noise), objektif, durasi main, error/warning. (2) Skenario edge: fail tepat saat membeli/menanam, fail 3x beruntun, kehabisan bibit. (3) Perbaiki **hanya bug kecil** dalam file Prompt 06–10; sisanya ke BUGS.md dengan severity. (4) Catat saran balancing di laporan (jangan mengubah angka; manusia yang memutuskan lewat `data/balance.json`). (5) **Berhenti menunggu review manusia** (playtest internal #1).
**File yang boleh disentuh:** `docs/QA_SPRINT2.md`, `BUGS.md`, file Prompt 06–10 (hanya perbaikan bug tercatat), `data/balance.json` (hanya bila manusia meminta).
**JANGAN:** menambah fitur, mengubah desain Level 1, menyetel balancing sendiri, merge ke `main`.
**DoD:** Level 1 tamat 3x berturut-turut tanpa crash; fail/retry sesuai D-012; tidak ada Critical bug terbuka; laporan QA siap.
**Verifikasi MCP:** `run_project` dari village; mainkan alur penuh; `get_debug_output`; log di `docs/logs/16_qa.txt`.
**Update dokumentasi:** PROGRESS.md (16 → 🚧; manusia menandai ✅), BUGS.md.
**Git:** branch `feat/gameplay-l1`, commit `test(qa): sprint 2 level 1 end-to-end report`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

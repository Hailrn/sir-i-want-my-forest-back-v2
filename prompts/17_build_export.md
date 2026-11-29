> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 17 — Build, Export & Penyerahan
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §6, §8 (Hari 13–14), §13 poin 5.
**Prerequisite:** 01–16 ✅; feature freeze diumumkan manusia; export templates Godot 4.7.2 terpasang (jika belum, tanya user).
**Tugas:** (1) **Regresi penuh** (lakukan dulu): mainkan Menu → Prolog → L1 → L2 → L3 → Epilog dan jalur kalah boss; catat di `docs/QA_FINAL.md` (ini sekaligus QA Sprint 3, karena tidak ada prompt QA terpisah). Perbaiki hanya bug Critical/Major yang sudah disetujui user. (2) Buat `export_presets.cfg` untuk **Windows Desktop** dan **Linux/X11** (ikon dari `icon.svg`, nama "Sir I want my forest back"). (3) Export via CLI (tidak ada tool MCP untuk ini), mis. `flatpak run org.godotengine.Godot --headless --export-release "Windows Desktop" builds/windows/sir_i_want_my_forest_back.exe` dan `... "Linux" builds/linux/sir_i_want_my_forest_back.x86_64`. (4) Uji build Linux di mesin ini (jalankan dan cek tidak crash); build Windows **diuji manusia di mesin lain** (agent menyiapkan checklist `docs/TEST_WINDOWS.md`). (5) `docs/HANDOVER.md`: cara menjalankan, kontrol, struktur proyek, daftar aset placeholder yang belum di-swap (dari ASSETS.md), bug yang diketahui, versi Godot, cara membangun ulang; plus daftar penyerahan dosen (laporan, demo, dokumentasi) sebagai kotak centang kosong.
**File yang boleh disentuh:** `export_presets.cfg`, `builds/` (di-.gitignore), `docs/QA_FINAL.md`, `docs/TEST_WINDOWS.md`, `docs/HANDOVER.md`, `BUGS.md`, `PROGRESS.md`, file bug yang disetujui.
**JANGAN:** menambah fitur, mengubah balancing, meng-commit hasil build ke Git, merge ke `main`, mengubah file aset final.
**DoD:** Build Linux dan Windows berhasil dibuat; build Linux berjalan penuh tanpa crash di mesin ini; HANDOVER.md lengkap; tidak ada Critical bug terbuka; build Windows diserahkan ke manusia untuk uji.
**Verifikasi MCP:** `run_project` untuk regresi; `get_debug_output`; untuk build hasil export gunakan shell dan simpan log ke `docs/logs/17_build.txt`.
**Update dokumentasi:** PROGRESS.md (17 → ✅ setelah manusia mengonfirmasi uji Windows), ASSETS.md (status akhir), BUGS.md.
**Git:** branch `feat/build`, commit `chore(build): export presets and handover docs`, push ke branch; tag rilis (`v1.0.0`) hanya oleh manusia.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

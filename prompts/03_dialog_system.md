> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 03 — Dialog System
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md (D-005), ASSETS.md, docs/GDD.md §3 (poin 1–2), §7 (Game Research menulis dialog), §12.
**Prerequisite:** 02 ✅; Dialogue Manager terpasang (cek `addons/dialogue_manager`; jika belum, tanya user).
**Tugas:** Integrasi Dialogue Manager. (1) Aktifkan plugin (bila belum) dan konfirmasi kompatibel 4.7.2. (2) `data/dialog/prolog.dialogue` berisi ±10 baris dialog Disa–Ibu berteks **placeholder berbahasa Indonesia** (`[PLACEHOLDER — Game Research]`) dengan satu percabangan pilihan sederhana. (3) `scenes/ui_dialogue_balloon.tscn` sederhana (panel, nama pembicara, teks, tombol lanjut; slot potret `@export var portrait: Texture2D`). (4) `scenes/npc_ibu.tscn` (`Interactable` + placeholder) yang memulai dialog `prolog`. (5) Saat dialog mulai/selesai, pancarkan `SignalBus.dialog_started/ended` dan bekukan input player (player mendengarkan sinyal).
**File yang boleh disentuh:** `data/dialog/prolog.dialogue`, `scenes/ui_dialogue_balloon.tscn`, `scripts/ui_dialogue_balloon.gd`, `scenes/npc_ibu.tscn`, `scripts/npc_dialog.gd`, `scripts/player.gd` (hanya menambah listener sinyal dialog, maks 8 baris), `autoload/signal_bus.gd` (hanya bila sinyal belum ada), `project.godot` (hanya enable plugin).
**JANGAN:** menulis cerita final, mengganti addon, membuat sistem dialog sendiri, mengedit scene level selain menaruh `npc_ibu` di `lvl_test_iso.tscn`.
**DoD:** Menekan E di dekat Ibu membuka dialog; teks tampil dan bisa dilanjutkan; pilihan bekerja; player tidak bisa bergerak saat dialog dan bisa kembali setelahnya; tidak ada error.
**Verifikasi MCP:** `run_project`; `get_debug_output`; screenshot balon dialog bila bisa.
**Update dokumentasi:** PROGRESS.md (03), ASSETS.md (potret/UI), DECISIONS.md (catat bila format `.dialogue` disetujui user), BUGS.md.
**Git:** branch `feat/core`, commit `feat(dialog): dialogue manager integration with prolog data`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

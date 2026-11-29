> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 05 — Day Phase
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §4.1.
**Prerequisite:** 04 ✅
**Tugas:** State machine sederhana tiga fase: `SIANG`, `MALAM` (petang–tengah malam), `PAGI`. (1) Enum dan `GameState.set_phase(p)` yang memancarkan `SignalBus.phase_changed(phase)`. (2) Perpindahan fase **lewat pilihan pemain**: `scenes/env_phase_trigger.tscn` (`Interactable`) dengan `@export target_phase` dan prompt (contoh: "Berangkat ke hutan (mulai malam)"). Konfirmasi ya/tidak lewat dialog Dialogue Manager `data/dialog/phase_choice.dialogue` (teks placeholder). (3) `scenes/ui_phase_overlay.tscn`: `CanvasLayer` + `ColorRect` yang tint-nya berubah per fase (nilai warna dari `data/balance.json`, bagian `phase_tint`; buat file bila belum ada) + `Label` nama fase. (4) Hook kosong `phase_changed` untuk dipakai level nanti.
**File yang boleh disentuh:** `autoload/game_state.gd`, `autoload/signal_bus.gd`, `scenes/env_phase_trigger.tscn`, `scripts/env_phase_trigger.gd`, `scenes/ui_phase_overlay.tscn`, `scripts/ui_phase_overlay.gd`, `data/dialog/phase_choice.dialogue`, `data/balance.json`, `scenes/lvl_test_a.tscn` (menaruh trigger).
**JANGAN:** menambah timer waktu nyata otomatis, mengubah SceneManager, membuat logika shop/upah/misi, mengubah level asli.
**DoD:** Tiga trigger berpindah SIANG→MALAM→PAGI→SIANG sesuai pilihan; overlay berubah warna; sinyal terpancar tepat sekali per perpindahan; memilih "tidak" membatalkan; tidak ada error.
**Verifikasi MCP:** `run_project` `lvl_test_a.tscn`; `get_debug_output` memuat log `phase_changed`.
**Update dokumentasi:** PROGRESS.md (05), ASSETS.md, BUGS.md.
**Git:** branch `feat/core`, commit `feat(phase): day/night/morning state machine with player choice`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

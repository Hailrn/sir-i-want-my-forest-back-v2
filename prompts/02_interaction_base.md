> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 02 — Interaction Base
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §4.2.
**Prerequisite:** 01 ✅
**Tugas:** Sistem interaksi generik. (1) `scripts/interactable.gd` (`Area2D`, `class_name Interactable`) dengan `@export var prompt_text: String`, sinyal `interacted(player)`, dan dukungan `hold_duration: float` (0 = tekan sekali; >0 = tahan, dipakai Prompt 06). (2) `InteractionArea` (`Area2D`) di `player.tscn` yang melacak `Interactable` terdekat. (3) `scenes/ui_interact_prompt.tscn` (`CanvasLayer` + `Label`) menampilkan "[E] <prompt_text>" saat ada target. (4) `scenes/env_interact_dummy.tscn` untuk uji: mencetak "interacted" saat ditekan.
**File yang boleh disentuh:** `scripts/interactable.gd`, `scripts/interaction_area.gd`, `scenes/ui_interact_prompt.tscn`, `scenes/env_interact_dummy.tscn`, `scenes/player.tscn` (hanya menambah child `InteractionArea`), `scenes/lvl_test_iso.tscn` (menaruh dummy).
**JANGAN:** mengubah gerak player, menambah dialog atau inventory, menulis teks cerita, mengubah `project.godot`.
**DoD:** Mendekati dummy memunculkan prompt; menjauh menyembunyikan; menekan `interact` memicu sinyal tepat sekali; bila ada dua dummy, yang terdekat dipilih; tidak ada error.
**Verifikasi MCP:** `run_project` `lvl_test_iso.tscn`; `get_debug_output` memuat "interacted"; screenshot prompt bila bisa.
**Update dokumentasi:** PROGRESS.md (02), ASSETS.md, BUGS.md.
**Git:** branch `feat/core`, commit `feat(interaction): base interactable and prompt ui`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

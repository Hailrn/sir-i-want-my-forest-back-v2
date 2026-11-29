> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 13 — Boss Level 3
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md (D-014), ASSETS.md, docs/GDD.md §3 (poin 5), §4.3, §4.4 (Level 3), §5 (Level 3), §9 poin (d) (boss = skrip kejar + timer ritual).
**Prerequisite:** 12 ✅
**Tugas:** Tiga bagian berurutan; commit terpisah; bila melewati 45 menit, berhenti dan laporkan.
- **A. Arena & boss kejar:** `scenes/lvl_3.tscn` (arena kecil, 1 zona luas, beberapa penghalang), `scenes/boss_makelar.tscn` + `scripts/boss_makelar.gd`: mengejar player (kecepatan dari balance.json), serangan kontak dengan cooldown → `apply_hp_damage`/sanity; tanpa fase tambahan.
- **B. Ritual sesajen:** `scenes/env_altar.tscn` (`Interactable`, `hold_duration` = durasi ritual dari balance.json); butuh item `sesajen` di inventory (dikonsumsi saat mulai); progres ritual ditampilkan; ritual **terputus** bila player menjauh dari altar (progres reset atau jeda; pilih reset dan catat); waktu ritual terbatas (timer level).
- **C. Hantu mengganggu boss:** ritual selesai → spawn `enemy_guardian` (varian `boss_placeholder` dari guardians.json) yang terus mengganggu boss: memperlambat (speed multiplier), mengacaukan arah (dorongan arah acak berkala), menakut-nakuti (stun singkat). Boss punya bar "keberanian" (dari balance.json) yang turun selama dikerubungi hantu; habis → `SignalBus.boss_defeated`; Disa mati → `SignalBus.boss_player_defeated` (scene kalah dibuat di Prompt 14; di sini cukup log dan fail-handler biasa).
**File yang boleh disentuh:** `scenes/lvl_3.tscn`, `scenes/boss_makelar.tscn`, `scripts/boss_makelar.gd`, `scenes/env_altar.tscn`, `scripts/env_altar.gd`, `scripts/boss_ghost_effects.gd`, `scenes/ui_boss_bar.tscn`, `data/balance.json`, `data/guardians.json`, `data/levels.json`, `autoload/signal_bus.gd`, `scenes/lvl_village.tscn` (hanya pintu Level 3).
**JANGAN:** menambah fase boss/serangan khusus, mengubah `enemy_patrol` atau sistem inti, menambah cutscene/jumpscare, menulis cerita final.
**DoD:** A: boss mengejar dan melukai dengan cooldown. B: altar menolak tanpa sesajen; ritual berjalan sesuai durasi; menjauh memutus ritual. C: hantu muncul setelah ritual dan memperlambat/mengacaukan/menakuti boss; bar turun; boss tumbang memicu `boss_defeated`; disa mati memicu fail biasa; tidak ada error.
**Verifikasi MCP:** `run_project` `lvl_3.tscn` (inventory uji berisi `sesajen`); uji tiap skenario; `get_debug_output`.
**Update dokumentasi:** PROGRESS.md (13), ASSETS.md (boss, altar, bar), DECISIONS.md, BUGS.md.
**Git:** branch `feat/boss-ending`, commit `feat(boss): chase ai`, `feat(boss): altar ritual`, `feat(boss): ghost harassment`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

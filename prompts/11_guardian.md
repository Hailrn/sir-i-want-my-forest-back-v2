> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 11 — Guardian (Penjaga Hutan)
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md (D-014), ASSETS.md, docs/GDD.md §2.3, §2.2 (pilar 4), §3 (poin 3–4), §4.2 (penjaga hutan), §13 (hantu belum diputuskan).
**Prerequisite:** 10 ✅
**Tugas:** (1) `GameState.recklessness` (0–100): bertambah dari `noise_emitted`, `sapling_trampled`, dan mencabut tanpa jongkok; berkurang pelan saat tenang; ambang dari balance.json. (2) `data/guardians.json` memuat varian: `kuntilanak`, `genderuwo`, `pocong`, `boss_placeholder` (nama, warna placeholder, speed, damage; hantu final dipilih Game Research). (3) `scenes/enemy_guardian.tscn` + `scripts/enemy_guardian.gd`: fase **tanda** (ambang rendah: SFX placeholder + bayangan `ColorRect` di tepi layar/dekat player) dan fase **serang** (ambang tinggi: mendekati player dan memberi `apply_sanity_damage`, menghilang setelah durasi atau saat recklessness turun). (4) Flag per level `guardian_attack_enabled` (L1: false → hanya tanda; L2+: true). (5) Efek sanity turun pelan saat dekat guardian.
**File yang boleh disentuh:** `scenes/enemy_guardian.tscn`, `scripts/enemy_guardian.gd`, `scripts/guardian_spawner.gd`, `data/guardians.json`, `data/balance.json`, `autoload/game_state.gd`, `autoload/signal_bus.gd`, `scenes/lvl_1.tscn` (hanya menaruh `guardian_spawner`), `scenes/lvl_test_iso.tscn`.
**JANGAN:** mengubah patroli musuh, membuat boss, menambah jumpscare/audio final, menentukan jenis hantu final, mengubah sistem cabut/tanam selain emit sinyal yang sudah ada.
**DoD:** Berisik/ceroboh menaikkan recklessness; fase tanda muncul pada ambang rendah; fase serang (flag aktif) membuat guardian mendekat dan mengurangi sanity; tenang menurunkan recklessness dan guardian menghilang; Level 1 hanya menampilkan tanda; semua varian dapat di-spawn lewat data; tidak ada error.
**Verifikasi MCP:** `run_project` `lvl_test_iso.tscn` (flag serang aktif) dan `lvl_1.tscn` (flag nonaktif); `get_debug_output` (log recklessness); screenshot bila bisa.
**Update dokumentasi:** PROGRESS.md (11), ASSETS.md, DECISIONS.md (D-014), BUGS.md.
**Git:** branch `feat/guardian-l2`, commit `feat(guardian): reckless-triggered forest guardian with sign and attack phases`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

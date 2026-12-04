# QA_SPRINT1.md — QA & Integrasi Sprint 1

Prompt: `prompts/15_qa_sprint1.md` · Tanggal: 2026-11-29 · Branch: `feat/core` · Godot 4.7.2 (Flatpak, Forward+)
Scene integrasi: `scenes/levels/lvl_sprint1_demo.tscn` · Log: `docs/logs/15_qa.txt`

Demo scene menggabungkan seluruh fondasi Sprint 1: Player (01), area interaksi + prompt (02),
NPC Ibu + dialog prolog (03), pintu `LevelExit` ke scene lain (04), dan trigger fase + overlay (05),
di atas `TileMapLayer` isometrik kecil (placeholder `tile_iso_64x32.png`, tile_map_data dari `lvl_test_iso`).

> Catatan metode: tidak ada penguji manusia di sesi ini, jadi checklist dijalankan lewat **driver uji
> sementara** (scene + skrip di luar commit, dihapus setelah verifikasi) yang menyimulasikan input
> nyata (`Input.action_press`), plus **3× run_project** scene demo apa adanya. Semua temuan tetap harus
> dikonfirmasi manusia (lihat bagian Review Manusia).
>
> Cara uji manual: `flatpak run org.godotengine.Godot --path . res://scenes/levels/lvl_sprint1_demo.tscn`

## A. Checklist QA Sprint 1

| # | Butir (GDD §8 DoD) | Metode | Hasil | Bukti |
|---|---|---|---|---|
| 1 | Gerak 8 arah isometrik | Driver: 8 arah disimulasikan, cek tanda & rasio Y/X | ✅ | log: `gerak 8-arah: kanan/kiri/atas/bawah + 4 diagonal`, diagonal `\|dy/dx\|≈0.5` (D-013) |
| 2 | Jongkok (mode lambat, noise kecil) | Driver: tahan `crouch`, cek state & kecepatan | ✅ | `jongkok=29.2` vs `berdiri=55.8`, `noise=16.0`, `is_crouching false` setelah lepas |
| 3 | Y-sort | Driver: cek `y_sort_enabled` root + `Ground.z_index=-1`; cek visual piksel | ✅ | `root y_sort_enabled`, `Ground z_index = -1`; di screenshot pohon y-lebih-besar menutupi Player, pohon y-lebih-kecil di belakang |
| 4 | Interaksi (target terdekat + prompt) | Driver: teleport ke Ibu, cek `current_target` + prompt | ✅ | `target=Ibu`, prompt `[E] [PLACEHOLDER — Game Research] Bicara dengan Ibu` |
| 5 | Dialog: buka | Driver: tekan `interact` pada Ibu | ✅ | `SignalBus.dialog_started` (1×), balon muncul |
| 6 | Dialog: pilihan | Driver: cek 2 respons pada prolog lalu pilih satu | ✅ | `2 pilihan prolog` (teks placeholder Game Research) |
| 7 | Dialog: tutup | Driver: lanjut sampai habis | ✅ | `SignalBus.dialog_ended` terpancar, NPC aktif kembali |
| 8 | Scene transition (5× bolak-balik) | Driver: pintu demo→lvl_test_a, lalu `SceneManager.change_scene` demo↔lvl_test_a 10× | ✅ | `pintu demo -> lvl_test_a`, `5x bolak-balik (10 perpindahan)`, `player di spawn point` |
| 9 | Fase siang→malam→pagi | Driver: trigger fase + konfirmasi ya | ✅ | `set_phase -> MALAM` → `set_phase -> PAGI`, label overlay MALAM/PAGI |
| 10 | Tidak ada error/warning baru | `run_project` 3× + driver | ✅ | 0 parse error, 0 runtime error; hanya warning pra-ada `signal_bus.gd` |
| 11 | FPS wajar | Driver: `Performance.TIME_FPS` | ✅ | `FPS=59.0` (target 60, vsync) |
| 12 | Tidak ada node bocor setelah pindah scene | Driver: hitung node & orphan sebelum/sesudah 11 transisi | ✅ | `base=49 after=49`, `orphans=0`, `nodes=49` |
| 13 | Demo scene berjalan awal→akhir tanpa error | `run_project` scene demo 3× berturut-turut | ✅ | output konsol identik & bersih (log `15_qa.txt` §Verifikasi MCP) |

Ringkasan driver: **44 PASS / 0 FAIL**.

## B. Bug

**Tidak ada bug baru ditemukan.** Semua butir lulus; **tidak ada perubahan** pada berkas Prompt 01–05.
Tidak ada Critical/Major/Minor yang perlu diperbaiki pada prompt ini. Tidak ada entri baru di `BUGS.md`.
Warning `signal_bus.gd` (`signal ... declared but never explicitly used`) bersifat pra-ada dan wajar
untuk global signal bus — sudah dicatat sejak Prompt 05, bukan regresi.

## C. Daftar Review Manusia (⚠️ wajib)

Sprint 1 **belum ditandai selesai** — menunggu keputusan manusia. Yang perlu ditinjau:

1. **Jalankan demo manual** `res://scenes/levels/lvl_sprint1_demo.tscn` (WASD/panah gerak, tahan Ctrl/Shift/E
   jongkok, E interaksi, Space/Enter lanjut dialog, panah atas/bawah pilih respons) dan nilai apakah
   rasa gerak isometrik + Y-sort sudah memadai.
2. **Periksa screenshot** `docs/logs/15_qa_demo_siang.png`, `15_qa_demo_malam.png`, `15_qa_demo_pagi.png`
   (tint fase, label, tata letak placeholder).
3. **Konfirmasi keputusan/Asumsi** yang menumpuk: AS-005, AS-007–AS-017 (semua "Menunggu review") dan
   D-009 (prefix, 🟡). Lihat `DECISIONS.md`.
4. **Setujui/tolak** penambahan scene `lvl_sprint1_demo.tscn` sebagai scene demo QA — tidak ditambahkan
   ke `data/levels.json` (id di sana hanya untuk level uji kanonik; pintu demo menunjuk ke `lvl_test_a`).
5. **Tandai Sprint 1 ✅** di `PROGRESS.md` bila disetujui (baris Prompt 15 masih 🚧 sampai review).
6. **Merge** branch `feat/core` ke `main` bila lolos (dilakukan manusia).

## D. Batasan yang dipatuhi

- Tidak menambah fitur baru; hanya scene integrasi + dokumen QA (sesuai "File yang boleh disentuh").
- Tidak mengubah `project.godot`, `data/levels.json`, atau desain.
- Tidak menyentuh/mengganti `addons/`.
- Skrip/scene driver uji bersifat sementara dan **tidak** ikut di-commit.

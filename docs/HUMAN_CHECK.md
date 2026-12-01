# HUMAN_CHECK.md — Verifikasi yang butuh manusia

Semua butir di bawah **belum diverifikasi** dan tidak boleh dianggap PASS. Agent hanya bisa
menjalankan Godot headless (tanpa layar, tanpa input keyboard/mouse, tanpa screenshot) di
lingkungan ini. Status awal: ⏳ MANUSIA.

| # | Butir | Cara cek | Status |
|---|---|---|---|
| H-01 | Umpan balik kamera terlihat: `Body` berubah hijau, label jadi "Terpasang", toast muncul ±2 detik | Jalankan `lvl_1`, dekat ke Camera1/Camera2, tekan E | ⏳ MANUSIA |
| H-02 | Toast sesajen cadangan terbaca saat masuk arena tanpa sesajen | Kosongkan sesajen (buang/beli habis), masuk `lvl_3` | ⏳ MANUSIA |
| H-03 | Tombol `R` (perbekalan) berfungsi dan hint HUD "Q: pakai obat · R: pakai perbekalan" terbaca | Beli perbekalan di toko, turunkan sanity (F9 di debug build), tekan R | ⏳ MANUSIA |
| H-04 | Pesan pintu Level 3 desa ("Selesaikan Level 2 dulu...") tampil & tidak menutupi UI lain | Desa sebelum `l2_completed`, interaksi Level3Door | ⏳ MANUSIA |
| H-05 | Pesan pintu Level 1 desa mengarahkan ke pintu Level 2 (BUG-013) | Desa setelah L1 selesai, interaksi DepartDoor | ⏳ MANUSIA |
| H-06 | "Mulai" dari menu setelah menyelesaikan run: run baru bersih (uang 0, inventory kosong, fase SIANG, upah bisa diklaim lagi) | Main sampai ending, kembali ke menu, "Mulai" | ⏳ MANUSIA |
| H-07 | "Mulai" dua kali berurutan dari menu tanpa error | Klik "Mulai", kembali ke menu (Alt+F4/keluar), klik "Mulai" lagi | ⏳ MANUSIA |
| H-08 | Tampilan renderer Compatibility setara sebelumnya (warna HUD, overlay malam, dialog) di Linux | Jalankan build/editor dengan layar, bandingkan dengan screenshot lama bila ada | ⏳ MANUSIA |
| H-09 | Build Windows Desktop berjalan di Windows 10/11 (belum diuji sama sekali) | Jalankan `builds/windows/sir_i_want_my_forest_back.exe` | ⏳ MANUSIA |
| H-10 | Build Linux (bukan headless) bisa dibuka dengan layar & resolusi 1280×720 stretch `canvas_items`/`keep` | `./builds/linux/sir_i_want_my_forest_back.x86_64` | ⏳ MANUSIA |
| H-11 | Rasa ekonomi: 30 upah + 20 modal cukup/tidak untuk L2–L3 (lihat `docs/ECONOMY.md` §6–7) | Mainkan sekali penuh tanpa memakai jaring pengaman | ⏳ MANUSIA |
| H-12 | Teks placeholder gating/ritual/kamera final dari Game Research sudah menggantikan placeholder | Review `data/items/items.json`, `scenes/lvl_village.tscn`, `scripts/env_camera_spot.gd` | ⏳ MANUSIA |

Catatan: hasil otomatis yang **sudah** lulus ada di `docs/logs/18_flow.txt`,
`docs/logs/18_renderer.txt`, dan `docs/logs/18_build_linux.txt` (probe 30/30, 7 scene tanpa
script error, smoke build Linux `[SMOKE] OK` dengan `debug_build=false`).
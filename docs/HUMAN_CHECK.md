# HUMAN_CHECK.md — Verifikasi yang butuh manusia

Semua butir di bawah **belum diverifikasi oleh manusia** dan tidak boleh dianggap PASS. Agent hanya
menjalankan Godot **headless** (tanpa layar, tanpa input keyboard/mouse, tanpa screenshot), sehingga
tidak dapat mengklaim rasa kontrol, keterbacaan visual, atau kesulitan.

Cara pakai:
- Jalankan sesi sesuai `docs/PLAYTEST_KIT.md`, lalu isi kolom **Hasil** (`✅` / `❌` / catatan).
- Hasil otomatis yang **sudah** lulus ada di `docs/QA_FINAL2.md` + `docs/logs/22_regression.txt`
  (probe headless 66/66 PASS), `docs/logs/22_build.txt` (export + smoke Linux `[SMOKE] OK`), dan
  log per prompt di `docs/logs/`. Butir di bawah ini **tidak** tercakup oleh hasil otomatis itu.

| # | Butir | Cara cek | Hasil (diisi manusia) |
|---|---|---|---|
| H-01 | Umpan balik kamera terlihat: `Body` berubah hijau, label jadi "Terpasang", toast muncul ±2 detik | Jalankan `lvl_1`, dekat ke Camera1/Camera2, tekan E | |
| H-02 | Toast sesajen cadangan terbaca saat masuk arena tanpa sesajen | Kosongkan sesajen (buang/beli habis), masuk `lvl_3` | |
| H-03 | Tombol `R` (perbekalan) berfungsi dan hint HUD "Q: pakai obat · R: pakai perbekalan" terbaca | Beli perbekalan di toko, turunkan sanity (F9 di debug build), tekan R | |
| H-04 | Pesan pintu Level 3 desa ("Selesaikan Level 2 dulu...") tampil & tidak menutupi UI lain | Desa sebelum `l2_completed`, interaksi Level3Door | |
| H-05 | Pesan pintu Level 1 desa mengarahkan ke pintu Level 2 (BUG-013) | Desa setelah L1 selesai, interaksi DepartDoor | |
| H-06 | "Mulai" dari menu setelah menyelesaikan run: run baru bersih (uang 0, inventory kosong, fase SIANG, upah bisa diklaim lagi) | Main sampai ending, kembali ke menu, "Mulai" | |
| H-07 | "Mulai" dua kali berurutan dari menu tanpa error | Klik "Mulai", kembali ke menu (Alt+F4/keluar), klik "Mulai" lagi | |
| H-08 | Tampilan renderer Compatibility setara sebelumnya (warna HUD, overlay malam, dialog) di Linux | Jalankan build/editor dengan layar, bandingkan dengan screenshot lama bila ada | |
| H-09 | Build Windows Desktop berjalan di Windows 10/11 (belum diuji sama sekali) | Jalankan `builds/windows/sir_i_want_my_forest_back.exe` | |
| H-10 | Build Linux (bukan headless) bisa dibuka dengan layar & resolusi 1280×720 stretch `canvas_items`/`keep` | `./builds/linux/sir_i_want_my_forest_back.x86_64` | |
| H-11 | Rasa ekonomi: 30 upah + 20 modal cukup/tidak untuk L2–L3 (lihat `docs/ECONOMY.md` §6–7) | Mainkan sekali penuh tanpa memakai jaring pengaman | |
| H-12 | Teks placeholder gating/ritual/kamera final dari Game Research sudah menggantikan placeholder | Review `data/items/items.json`, `scenes/levels/lvl_village.tscn`, `scripts/env_camera_spot.gd` | |
| H-13 | Petunjuk kontekstual terbaca & tidak menutupi UI: muncul sekali per run, hilang saat dialog, teks tidak terpotong | Main `lvl_1` dari awal: tunggu 4 dtk, dekat sawit, masuk kerucut patroli, buka Tab, turunkan mental | |
| H-14 | Indikator `?`/`!` + bar di atas patroli terbaca dan bentuknya jelas berbeda (bukan hanya warna) | Dekati patroli L1/L2, jongkok/berdiri, biarkan meter penuh | |
| H-15 | Objek tinggi (pohon/sawit/pilar) memudar saat Disa di belakangnya dan pulih mulus | L1/L2/L3: berjalan di belakang pohon/sawit/pilar | |
| H-16 | Panah objektif muncul di tepi layar setelah ±12 dtk tanpa kemajuan, menunjuk objektif terdekat, hilang saat ada kemajuan | `lvl_1`/`lvl_2`: diam tanpa berinteraksi, lalu interaksi satu sawit | |
| H-17 | Flash merah + getar kamera terasa pas (tidak berlebihan); partikel cabut/tanam & teks "+10 Hutan" terlihat; toast objektif terbaca | Terlihat patroli, cabut sawit, tanam, selesaikan satu objektif | |
| H-18 | Vignette sanity menguat pada mental 50 & 25; bisikan placeholder muncul di 25 dan hilang saat dialog | Turunkan mental (F9 debug build) bertahap | |
| H-19 | Seluruh efek baru tidak mengganggu dialog/pause (D-017): hint, toast, flash, panah hilang selama dialog; pause tetap bekerja | Buka dialog NPC & pause saat efek aktif | |
| H-20 | Menu Opsi terbaca & nyaman: 5 tab, slider/toggle berfungsi, "Kontrol" menampilkan tombol nyata | Menu utama → "Opsi"; ubah volume/skala UI, buka tab Kontrol | |
| H-21 | F11 mengganti layar penuh di menu, desa, level, dan saat pause | Tekan F11 di beberapa scene, restart game (setelan tersimpan) | |
| H-22 | Skip dialog terasa benar: X menyelesaikan teks, "Lewati semua" berhenti di pilihan respons dan tidak melewatkan efek `do` | Dialog upah warga L1: tekan X lalu "Lewati semua"; uang hanya bertambah 30 | |
| H-23 | Kejelasan suara & isyarat hantu: SFX tanda + keterangan arah + denyut tepi layar tidak mengganggu dialog; volume bus seimbang | Buat recklessness ≥30 di L1/L2, dengar & lihat isyarat; uji slider volume | |
| H-24 | Konfirmasi "Menu Utama" di pause jelas & tidak salah klik; pause tidak muncul saat dialog/toko/fade | Buka pause → Menu Utama (Batal & Ya); coba pause saat dialog & toko | |
| H-25 | Telegraf serangan boss terbaca sebagai **bentuk cincin** (bukan hanya warna) dan memberi waktu menghindar yang adil | `lvl_3`: dekat bos, amati cincin sebelum kontak; coba menjauh saat cincin muncul | |
| H-26 | Fase lingkaran hantu terasa pas: boss cukup mudah digiring ke lingkaran, keberanian turun ±25 dtk murni, timer 180 dtk tidak terlalu ketat/longgar | `lvl_3`: selesaikan ritual, giring bos ke lingkaran, ukur waktu sampai tumbang | |
| H-27 | Retry terasa adil: bukti/kamera yang sudah didapat tetap, sawit/bibit diulang, dan checkpoint terlihat di panel objektif | Gagal di `lvl_1` setelah memasang 2 kamera, lalu retry | |
| H-28 | Dialog Ibu otomatis saat gagal tidak mengulang terus: gagal ke-2/4 hanya toast, Ibu tetap bisa diajak bicara untuk retry | Sengaja gagal 3–4 kali di level yang sama | |
| H-29 | Patroli investigasi suara terasa masuk akal: menoleh/berjalan ke sumber suara, tidak mengejar, lalu kembali patroli; jongkok membantu | Cabut sawit di dekat patroli, jongkok vs berdiri | |
| H-30 | Ringkasan run & peringkat terbaca; tiga varian epilog A/B/C berbeda jelas; kartu fakta L1/L2/epilog tidak menumpuk aneh | Tamatkan run dengan 0/6/10+ bibit (atau atur `run_stats` di debug) | |
| H-31 | Build rilis: tombol `[DEBUG] Terima upah` benar-benar tidak tampil, F9 tidak bereaksi, dan tidak ada log `[CURRENCY]` di console saat bermain | Jalankan build rilis Linux/Windows (bukan editor), buka toko, tekan F9, beli item | |
| H-32 | Tidak ada UI terpotong pada skala UI 125%/150% dan resolusi 1280×720 (teks dialog, HUD, ringkasan) | Menu Opsi → skala 150%, main sebentar, cek dialog/ringkasan | |
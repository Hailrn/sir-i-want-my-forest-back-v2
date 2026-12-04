# TEST_WINDOWS.md — Checklist uji build Windows (untuk manusia)

Build Windows **belum dibuat** (menunggu feature freeze). Setelah di-export, uji dengan langkah
di bawah di mesin Windows dan catat hasilnya. Prompt 17 hanya menyiapkan checklist ini; agent
tidak menguji Windows.

- Versi game: **Sir I want my forest back v1.0.0** (kandidat)
- Engine: **Godot 4.7.2 stable** (Forward+/Vulkan)
- Berkas yang diserahkan: satu `sir_i_want_my_forest_back.exe` (PCK tertanam)
- Lokasi build di repo: `builds/windows/` (folder `builds/` **tidak** di-commit ke Git)

## 0. Persiapan

- [ ] Windows 10/11 64-bit dengan driver GPU terbaru (Vulkan; Intel/AMD/NVIDIA).
- [ ] Salin `builds/windows/sir_i_want_my_forest_back.exe` ke folder lokal (bukan di dalam drive jaringan/OneDrive).
- [ ] Catat spesifikasi mesin: CPU / GPU / RAM / versi Windows: ______________________

## 1. Menjalankan

- [ ] Klik dua kali `sir_i_want_my_forest_back.exe`.
- [ ] Bila SmartScreen muncul ("Windows protected your PC"): *More info* → *Run anyway* (build belum
      ditandatangani).
- [ ] Game terbuka di **Menu Utama** (judul "Sir I want my forest back"), tanpa crash.
- [ ] Resolusi 1280×720, gambar tidak terpotong; coba ubah ukuran jendela (stretch `canvas_items`).

## 2. Alur utama (±25–30 menit)

- [ ] **Menu → Mulai** memuat prolog (dialog Ibu).
- [ ] Pilih salah satu respons dialog; prolog selesai → **desa**.
- [ ] Desa: interaksi pakai **E**, gerak **WASD/panah**, **Tab** membuka inventory, **ESC** membuka
      menu pause (Lanjut / Menu Utama).
- [ ] **Level 1**: melewati pintu "Berangkat ke hutan"; fase berubah ke **MALAM**.
      - [ ] 2 kamera + 2 bukti diinteraksi.
      - [ ] Cabut 6 sawit (tahan E ±1,5 dtk), tanam 5 bibit di petak tanah.
      - [ ] Forest Health bertambah 10 per tanam (total 50).
      - [ ] Hindari kerucut pandang patroli; jongkok (Ctrl/Shift) memperlambat deteksi; semak
            menyembunyikan.
      - [ ] Objektif selesai → pintu keluar aktif → kembali ke desa, fase **PAGI**.
- [ ] Desa: bicara ke NPC upah → uang +30 (sekali saja; bicara lagi tidak menambah).
- [ ] **Level 2**: jalur truk/gudang/aparat, 6 sawit, 6 tanam; guardian bisa menyerang bila ceroboh.
      - [ ] Setelah semua objektif, pintu **Level 3** di ujung arena aktif dan memuat Level 3
            (perbaikan BUG-012).
- [ ] **Level 3**: altar butuh **sesajen** (beli di toko desa). Tahan E di altar selama ritual
      (±6 dtk, jangan menjauh) → hantu mengganggu makelar → bar keberanian turun → **epilog**.
- [ ] Epilog: dialog → 3 kartu fakta → layar **TAMAT** → tombol kembali ke menu.

## 3. Jalur kalah boss

- [ ] Masuk Level 3, biarkan makelar menyerang sampai HP habis (atau timer 180 dtk habis).
- [ ] Muncul scene **"Oknum menang"** → tombol coba lagi → desa (toast + dialog Ibu otomatis)
      → stage Level 3 dimuat ulang; currency & item tidak hilang (D-012), stats penuh.

## 4. Fail/retry di level biasa

- [ ] Di Level 1/2, biarkan sanity/HP habis → toast gagal → dialog Ibu → stage diulang.
- [ ] Uang tidak berkurang, item terakhir yang dibeli tetap ada, Forest Health kembali 0.

## 5. Kontrol lain

- [ ] **Q** memakai obat (bila punya) dan sanity/HP pulih.
- [ ] **Tab** saat dialog aktif **tidak** membuka inventory (BUG-008).
- [ ] **ESC** saat dialog aktif tidak membuka pause (D-017).
- [ ] Tombol keluar di menu utama menutup game tanpa error.

## 6. Verifikasi khusus build RILIS (wajib, tidak bisa diuji di build debug)

- [ ] Toko: tombol **"[DEBUG] Terima upah"** **TIDAK** terlihat.
- [ ] Tekan **F9** di level: sanity **tidak** berkurang (aksi debug mati).
- [ ] Log `[CURRENCY]` **tidak** muncul. Cara cek:
      `%APPDATA%\Godot\app_userdata\Sir I want my forest back\logs\godot.log`
      (cari teks `[CURRENCY]`; harus tidak ada).

## 7. Yang perlu dilaporkan

- [ ] Tidak ada crash / freeze sepanjang satu playthrough penuh.
- [ ] Catat error di `godot.log` (bila ada) + langkah reproduksinya.
- [ ] Catat durasi playthrough: ______ menit.
- [ ] Catat masalah visual/teks (mis. teks placeholder `[PLACEHOLDER — Game Research]`, tata letak UI).
- [ ] Catat FPS rata-rata bila terasa berat: ______ FPS.

## 8. Format laporan singkat

```
Mesin      : <CPU> / <GPU> / <RAM> / <Windows ver>
Build      : builds/windows/sir_i_want_my_forest_back.exe (v1.0.0 kandidat)
Durasi     : <menit> (menu -> TAMAT)
Alur utama : PASS / FAIL (catatan: ...)
Kalah boss : PASS / FAIL (catatan: ...)
Debug rilis: tombol upah [ada/tidak], F9 [aktif/tidak], log [CURRENCY] [ada/tidak]
Masalah    : <daftar + langkah reproduksi + kutipan godot.log>
Kesimpulan : layak rilis / perlu perbaikan
```
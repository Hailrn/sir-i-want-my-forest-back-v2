# DIALOG_PORTRAITS.md — Potret Dialog per Karakter & Ekspresi

Panduan menambah / mengganti foto potret di balon dialog, termasuk karakter
selain Disa. Ditulis untuk editor Godot (tidak perlu menyentuh kode).

## Ringkasan cara kerja

Tiap baris dialog bisa menentukan ekspresi potret lewat **tag** di akhir baris:

```
Disa: Aku harus segera menemui Ibu. [#portrait=flat]
Ibu: Hati-hati, Nak. [#portrait=happy]
```

Tag `[#portrait=...]` **dibuang dari teks** yang tampil, jadi pemain tidak
melihatnya. Balon dialog lalu memilih tekstur berdasarkan:

1. **Karakter** pembicara (nama sebelum tanda `:` di file dialog), dan
2. **Ekspresi** dari tag (`flat`, `happy`, dst).

Pemetaan karakter + ekspresi → tekstur disimpan di satu berkas:
`data/portraits.tres` (resource `DialogPortraitLibrary`). Logika pemilihannya
ada di `scripts/ui_dialogue_balloon.gd` (`_update_portrait_for_line`).

Aturan bawaan:

- Tanpa tag → memakai `default_expression` (sekarang `flat`).
- Ekspresi tidak ada di peta → jatuh balik ke ekspresi default karakter itu.
- Karakter belum punya potret → slot potret kosong (tidak error).
- Potret pemain selalu dicari di bawah kunci kanonik **`Disa`**, walau pemain
  mengganti nama saat bermain (lihat `player_character_key` di Inspector balon).

## Ekspresi Disa yang sudah tersedia

| Ekspresi (tag) | Berkas |
|---|---|
| `flat` (default) | `assets/Disa/portrait_flat.png` |
| `happy` | `assets/Disa/portrait_happy.png` |
| `angry` | `assets/Disa/portrait_angy.png` |
| `confused` | `assets/Disa/portrait_confuse.png` |

Contoh di `data/dialog/prolog_monolog.dialogue` dan `data/dialog/prolog.dialogue`.

## Menambah potret untuk karakter lain (mis. Ibu)

1. **Siapkan gambar.** Potret persegi, latar transparan (PNG), sekitar
   768×768. Simpan ke `assets/<Karakter>/portrait_<ekspresi>.png`
   (huruf kecil, `snake_case`), contoh:
   `assets/Ibu/portrait_flat.png`, `assets/Ibu/portrait_happy.png`.

2. **Impor di Godot.** Buka editor → panel **FileSystem** → file baru muncul
   otomatis terimpor. (Dari terminal: `flatpak run org.godotengine.Godot --headless --path . --import`.)

3. **Buka peta potret.** Klik dua kali `data/portraits.tres`. Di panel
   **Inspector** ada properti **Portraits** (Dictionary). Tambahkan entri:

   | Key | Value |
   |---|---|
   | `Ibu/flat` | (tarik `portrait_flat.png` dari FileSystem) |
   | `Ibu/happy` | (tarik `portrait_happy.png`) |

   > **Penting:** nama di depan garis miring harus **sama persis** dengan nama
   > pembicara di file dialog. Kalau dialog menulis `Ibu: ...`, kuncinya harus
   > `Ibu/...` (huruf besar/kecil berpengaruh).

4. **Pasang tag di dialog.** Buka `data/dialog/<nama>.dialogue`, tambahkan tag
   di akhir baris karakter itu:

   ```
   Ibu: [PLACEHOLDER — Game Research] Hati-hati, Nak. [#portrait=happy]
   ```

5. **Uji.** Jalankan scene yang memakai dialog itu dan lihat potret berganti
   sesuai tag. Simpan berkas — Godot mengimpor ulang `.dialogue` otomatis.

## Menambah ekspresi baru untuk karakter yang sudah ada

Cukup tambah satu entri di `data/portraits.tres`, mis. `Disa/sad` →
`portrait_sad.png`, lalu pakai `[#portrait=sad]` di dialog. Tidak perlu ubah
kode.

## Aturan & catatan teknis

- **Nama ekspresi** tidak peka huruf besar/kecil (`Happy` = `happy`).
- **Nama karakter** peka huruf besar/kecil dan harus persis sama dengan label
  pembicara di dialog.
- **Slot potret** di layar berukuran 193×193 px dan memakai *keep aspect
  centered*, jadi potret persegi paling rapi. Tidak perlu menyesuaikan ukuran
  gambar ke 193 px — cukup persegi.
- **Fallback manual:** di Inspector scene `scenes/ui/ui_dialogue_balloon.tscn`,
  properti `Portrait` bisa diisi satu tekstur sebagai cadangan bila karakter
  tidak ada di peta. Biasanya tidak perlu.
- **Ganti kunci pemain:** `player_character_key` (default `Disa`) menentukan
  kunci potret untuk baris milik pemain, karena nama tampilan pemain bisa
  diganti lewat popup nama.
- Potret dipilih ulang **setiap baris**, termasuk saat "Lewati semua".

## Troubleshooting

| Gejala | Penyebab umum |
|---|---|
| Potret tidak muncul | Nama karakter di kunci `.tres` tidak sama persis dengan nama pembicara di dialog. |
| Ekspresi tidak berubah | Tag salah tulis, atau entri `Karakter/ekspresi` belum ada di `.tres`. |
| Muncul potret default terus | Ekspresi yang diminta tidak ada → jatuh balik ke `default_expression`. |
| Potret pemain hilang setelah ganti nama | Seharusnya tidak; pastikan kunci memakai `Disa/...` dan `player_character_key` = `Disa`. |
| Gambar pecah/buram | PNG kecil lalu diperbesar; gunakan resolusi ~768×768. |
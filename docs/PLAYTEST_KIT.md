# PLAYTEST_KIT.md — Kit Playtest Manusia

Dokumen ini menyiapkan sesi playtest oleh **manusia** (bukan agent). Agent tidak dapat menekan
tombol, mengambil screenshot, atau mengukur rasa; semua hasil di sini diisi fasilitator/pemain.
Isi game masih **placeholder** untuk visual/audio dan semua teks bertanda
`[PLACEHOLDER — Game Research]`.

- Versi build: `v1.0.0` kandidat (build rilis Prompt 22, `debug_build=false`)
- Platform uji minimum: Linux (mesin dev) + Windows 10/11
- Durasi sesi: ±40–60 menit per pemain (main penuh + kuesioner)
- Jumlah pemain disarankan: **3–5 orang** yang belum pernah melihat game

> Aturan fasilitator: **jangan memberi petunjuk gameplay** saat sesi berlangsung kecuali pemain
> benar-benar macet >3 menit. Catat momen bingung apa adanya. Tujuan sesi adalah menemukan
> kebingungan, bukan membuat pemain "lulus".

---

## 1. Skenario tugas untuk pemain

Sampaikan **hanya** instruksi di bawah ini ke pemain. Jangan menambahkan tips.

> Kamu memainkan **Disa**, perempuan muda yang pulang kampung dan mendapati hutan desanya dibakar
> untuk kebun sawit ilegal. Tugasmu menyelidiki diam-diam dan memulihkan hutan. Ini game
> *stealth-survival*: kamu bisa terluka dan "ditangkap" bila ceroboh.
>
> 1. Dari menu utama, tekan **Mulai** dan mainkan sampai layar **TAMAT**.
> 2. Coba selesaikan **ketiga level** dan kalahkan/menangkan konfrontasi terakhir.
> 3. Gunakan menu **Opsi** bila perlu mengatur volume/ukuran UI.
> 4. Bila kamu gagal di tengah level, coba **ulangi** dan perhatikan apa yang berubah.
>
> Kamu boleh berhenti kapan saja. Kami mengamati, bukan menilai.

**Jangan diberitahukan ke pemain** (baru ditanyakan di kuesioner/observasi):
kontrol spesifik (Tab = inventory, R = perbekalan, F11 = fullscreen), keberadaan jaring pengaman
sesajen, ambang ending, telegraf boss, atau bahwa ada penjaga hutan.

---

## 2. Lembar catatan per sesi

Salin satu blok per pemain. Isi dengan **stopwatch** dan observasi langsung.

```
Sesi #____   Tanggal: __________   Fasilitator: __________
Pemain: inisial ____  Usia ____  Pengalaman game stealth: tidak / sedikit / banyak
Platform: [ ] Linux   [ ] Windows   Resolusi: ______   Build: __________
Rekaman layar: [ ] ya (file: ____________)   [ ] tidak
```

### 2.1 Waktu tiap level (stopwatch — mulai saat scene dimuat, stop saat keluar/TAMAT)

| Segmen | mulai | selesai | durasi | Catatan |
|---|---|---|---|---|
| Menu → Prolog | | | | |
| Desa (pertama) | | | | |
| Level 1 | | | | |
| Level 2 | | | | |
| Level 3 (boss) | | | | |
| Epilog → TAMAT | | | | |
| **Total** | | | | |

### 2.2 Kematian / gagal

| # | Level | Lokasi (deskripsikan) | Penyebab (patroli/hantu/HP/boss/timer) | Retry? | Catatan |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |

Jumlah gagal total: ____   Gagal boss: ____   Gagal level: ____

### 2.3 Momen bingung / tersesat

| Waktu | Level | Apa yang membingungkan | Berapa lama sampai paham | Butuh bantuan? |
|---|---|---|---|---|
| | | | | |
| | | | | |
| | | | | |

### 2.4 Pemahaman & kesadaran (isi ya/tidak + komentar)

| Pertanyaan observasi | Ya | Tidak | Komentar |
|---|---|---|---|
| Paham tutorial/onboarding tanpa diberi tahu? | | | |
| Menyadari tanda penjaga hutan (suara/bayangan) sebelum diserang? | | | |
| Mengerti bahwa menjaga jarak/jongkok membantu stealth? | | | |
| Menemukan cara memakai inventory & perbekalan sendiri? | | | |
| Klimaks boss terasa seru/menegangkan? | | | |
| Tiga varian ending terasa berbeda? (bila sempat ulang) | | | |

### 2.5 Catatan bebas fasilitator

```
(emosi pemain, momen "aha", frustrasi, bug yang terlihat, saran)
```

---

## 3. Kuesioner singkat pasca-main

Pemain mengisi sendiri setelah sesi (skala 1–5: 1 = sangat buruk/tidak jelas, 5 = sangat baik/jelas).

| # | Pertanyaan | 1 | 2 | 3 | 4 | 5 | Komentar |
|---|---|---|---|---|---|---|---|
| Q1 | Seberapa **pas** tingkat kesulitan keseluruhan? | | | | | | |
| Q2 | Seberapa **jelas** tujuan tiap level? | | | | | | |
| Q3 | Seberapa **nyaman** rasa kontrol gerak & interaksi? | | | | | | |
| Q4 | Seberapa **jelas** umpan balik saat terdeteksi/terluka? | | | | | | |
| Q5 | Seberapa **adil** telegraf serangan boss? | | | | | | |
| Q6 | Seberapa **terbaca** HUD, indikator, dan teks? | | | | | | |
| Q7 | Apakah **pesan edukasi karhutla** tersampaikan? (ya/tidak + alasan) | | | | | | |

Pertanyaan terbuka:
1. Bagian mana yang paling menyenangkan?
2. Bagian mana yang paling membuat frustrasi/bingung?
3. Apakah kamu menyadari ada penjaga hutan (hantu) sebelum ia menyerang? Kapan?
4. Apakah kamu merasa "terkurung" atau buntu di titik mana pun? Di mana?
5. Satu hal yang paling ingin kamu ubah?

---

## 4. Instruksi rekam layar

Tujuan: merekam sesi untuk analisis ulang (bukan untuk submission).

- **Linux (X11):**
  ```bash
  # pilih salah satu yang terpasang
  ffmpeg -f x11grab -framerate 30 -video_size 1280x720 -i :0.0 \
    -c:v libx264 -preset veryfast -pix_fmt yuv420p sesi_${USER}_$(date +%H%M).mp4
  # atau OBS Studio (Flatpak): flatpak run com.obsproject.Studio
  ```
- **Linux (Wayland):** gunakan OBS Studio (`com.obsproject.Studio`) atau `wf-recorder`:
  ```bash
  wf-recorder -f sesi_$(date +%H%M).mp4
  ```
- **Windows:** Xbox Game Bar (`Win+G` → Record) atau OBS Studio.
- Simpan dengan pola nama `sesi_<inisial>_<YYYYMMDD>_<platform>.mp4`.
- **Jangan** commit rekaman ke repo (simpan di luar repo, mis. `/tmp` atau drive eksternal).
- Catat timestamp tiap momen penting (mis. `12:30 pemain bingung di gudang L2`) di lembar §2.

---

## 5. Kasus uji khusus

Lakukan **setelah** main utama (atau di sesi terpisah), catat hasilnya.

### 5.1 Pemain mencoba "loncat" ke boss
- Instruksi: dari desa, coba masuk Level 3 sebelum menyelesaikan Level 2.
- **Harapan:** pintu Level 3 desa menolak dengan pesan gating; tidak memuat arena.
- Hasil: ______________________________

### 5.2 Pemain boros uang
- Instruksi: belanjakan semua uang di toko secepat mungkin, lalu masuk Level 3 tanpa sesajen.
- **Harapan:** altar tetap menyediakan sesajen (jaring pengaman); boss tetap bisa dikalahkan.
- Hasil: ______________________________

### 5.3 Keluar-masuk menu
- Instruksi: main sebentar → Esc → Menu Utama → Mulai lagi; ulangi 2–3 kali.
- **Harapan:** run baru bersih (uang 0, inventory kosong, fase siang), tidak ada error, tidak ada
  state lama yang terbawa.
- Hasil: ______________________________

### 5.4 (tambahan) Gagal berulang di Level 3
- Instruksi: sengaja kalah di boss 3×.
- **Harapan:** selalu bisa retry, sesajen tetap tersedia, dialog Ibu tidak mengulang terus (gagal
  ke-2/4 hanya toast).
- Hasil: ______________________________

---

## 6. Rekap hasil (diisi setelah semua sesi)

| Sesi | Total waktu | Gagal | Momen bingung | Q1 (kesulitan) | Q7 (edukasi) | Catatan utama |
|---|---|---|---|---|---|---|
| 1 | | | | | | |
| 2 | | | | | | |
| 3 | | | | | | |
| 4 | | | | | | |
| 5 | | | | | | |

Tindak lanjut: temuan dimasukkan ke `BUGS.md` (bila bug) atau `OPEN_QUESTIONS.md`
(bila keputusan desain); **jangan** mengubah balancing tanpa persetujuan.
# Sir I want my forest back: Dokumen Perencanaan & Konteks Game

Proyek Akhir Kuliah · Godot · 2D Isometrik Hand-drawn · PC · Single-player

> Catatan konversi: berkas ini adalah ekstraksi teks setia dari
> `docs/Sir I want my forest back Dokumen Perencanaan & Konteks Game.pdf`
> (tanpa menambah atau mengubah isi). Tabel dipertahankan apa adanya di dalam
> blok kode agar isi dan pemenggalan halaman tidak berubah.

## 1. Ringkasan Eksekutif

Sir I want my forest back adalah game stealth-survival isometrik 2D tentang Disa, perempuan muda yang
pulang ke kampung halamannya dan mendapati hutan masa kecilnya dibakar untuk dijadikan lahan sawit
ilegal. Dengan bantuan NPC warga kampung dan roh penjaga hutan yang marah, Disa menyelidiki,
mencabut sawit ilegal, menanam kembali pohon asli, dan akhirnya menghadapi makelar pembabat
hutan yang dilindungi oknum aparat.

Perasaan yang dituju: pemain sadar bahwa kelestarian alam penting, karena rusaknya alam pada
akhirnya menyusahkan manusia (contoh nyata: karhutla di Kalimantan).

```
Aspek                          Keputusan

Target pemain                  Pemuda 17-30 tahun, terbuka terhadap pesan edukasi

Platform                       PC

Engine                         Godot

Visual                         2D isometrik, hand-drawn

Mode                           Single-player

Durasi main                    ±30 menit sekali tamat

Bahasa                         Indonesia

Audio                          Teks + efek suara, musik dari aset gratis

Referensi                      Yomawari: Night Alone (suasana, berjalan sendirian di malam hari),
                               Five Nights at Freddy's (tekanan, kamera pengintai, manajemen
                               sumber daya)

Komposisi nuansa               60% realistis-investigatif, 40% horor-supranatural
```

### 1.1 Realita Kapasitas (penting dibaca)

- Waktu: 2 minggu. Sprint 4 hari, jadi ada 3 sprint penuh + 2 hari penutup.
- Tenaga: 5 orang x ±10 jam/minggu = ±100 jam orang total (asumsi 10 jam per orang per minggu;
  jika 10 jam adalah total per orang, kapasitas separuhnya dan scope harus dipotong lagi).
- Hanya satu programmer, sehingga ia adalah bottleneck utama. Strategi: semua yang bisa
  dikerjakan tanpa kode (data dialog, tilemap, penempatan objek di editor Godot, UI) dibagikan ke
  anggota lain.
- Konsekuensi: 3 level harus kecil dan memakai ulang sistem yang sama. Konten dibuat dari satu
  sistem inti (tanam/cabut, stealth, sanity), bukan tiga game berbeda.

## 2. Konteks Game (GDD Ringkas)

### 2.1 Premis

Disa pulang kampung setelah lama merantau. Kampungnya diselimuti asap karena kebakaran hutan.
Hutan tempat ia tumbuh besar sengaja dibakar untuk dijadikan kebun sawit ilegal oleh makelar yang
dibekingi oknum aparat. Disa tidak bisa melapor begitu saja karena aparat ikut terlibat, jadi ia memilih
mengumpulkan bukti dan memulihkan hutan secara diam-diam.

### 2.2 Pilar Desain

1. Sendirian di hutan malam: tegang, sunyi, terasa diawasi (gaya Yomawari).
2. Bukti dan pengawasan: kamera pengintai dan manajemen baterai/sumber daya (gaya FNaF).
3. Memulihkan, bukan hanya bertahan: setiap pohon yang ditanam terasa bermakna.
4. Alam tidak memihak: penjaga hutan juga menyerang Disa jika ia ceroboh.

### 2.3 Tokoh

```
Tokoh                                             Peran

Disa                                              Protagonis (perempuan, tidak bisa dikustomisasi).
                                                  Anak kampung yang pulang; motivasi: rasa bersalah
                                                  karena lama pergi dan marah atas kerusakan hutan.

Ibu Disa                                          Penyampai informasi awal; penyimpan cerita
                                                  legenda penjaga hutan.

NPC Penyedia (nama fiktif, mis. Pak/Bu            Warga kampung yang kesal; memberi kamera,
Rasman)                                           perbekalan, bibit, obat, sesajen; membayar upah
                                                  usai tiap misi.

Penjaga Hutan                                     Makhluk hantu mitologi Indonesia (diputuskan di
                                                  tahap riset, mis. Kuntilanak, Genderuwo, atau Wewe
                                                  Gombel; pilih yang paling cocok dengan tema
                                                  penjaga hutan). Marah pada perusak hutan.

Makelar ilegal (Bos Level 3)                      Antagonis utama lapangan; pelaku pembabatan
                                                  hutan ilegal yang bekerja sama dengan oknum
                                                  aparat.

Oknum aparat & anak buah                          Patroli dan ancaman di Level 1-2; dalang di balik
                                                  layar.

Orang-orang yang diam (Prolog)                    Penonton kebakaran; misteri awal (pekerja bayaran/
                                                  warga yang takut).
```

### 2.4 Setting

Kampung dan hutan fiktif di Indonesia (nama rekaan), dengan nuansa budaya Nusantara. Pesan edukasi
mengambil contoh karhutla di Kalimantan.

### 2.5 Ending

- Satu ending utama: pelaku terungkap dan hutan mulai pulih.
- Scene kalah khusus Boss: jika Disa mati di Level 3, tampil scene oknum menang, lalu pemain
  mengulang stage.

## 3. Alur Cerita per Babak

1. Prolog (story pengenalan): Disa tiba, melihat asap, bertanya pada ibu, lalu dari kejauhan melihat
   orang-orang yang diam saja saat hutan terbakar. Ia tahu hutan akan dijadikan sawit.
2. Bertemu NPC: hari berikutnya Disa bertemu NPC yang sependapat. NPC menyebut suasana
   hutan mencekam di malam hari: "mungkin penjaga hutan ini sudah marah." NPC menawarkan
   perlengkapan dan upah.
3. Level 1, Awal Penyelidikan: pasang kamera, cari tanda kegiatan ilegal, cabut sawit, tanam pohon
   asli. Pengenalan penjaga hutan lewat tanda (suara, bayangan).
4. Level 2, Jejak Pelaku: area lebih luas, patroli anak buah, bukti mengarah ke oknum aparat.
   Penjaga hutan mulai menampakkan diri dan menyerang Disa bila ia merusak hutan atau
   ceroboh.
5. Level 3, Boss: konfrontasi dengan makelar. Disa memakai sesajen untuk memanggil penjaga
   hutan. Pemanggilan butuh waktu sementara bos mengejar dan menyerang Disa. Setelah hantu
   muncul, ia terus mengganggu bos.
6. Epilog: bukti diserahkan/disiarkan, hutan mulai pulih, pesan edukasi karhutla ditampilkan.

## 4. Mekanik Gameplay

### 4.1 Alur Hari (berpindah lewat pilihan pemain)

```
Fase                               Isi

Siang                              Bicara dengan NPC, ambil misi, belanja di shop, pasang kamera
                                   tersembunyi.

Petang - tengah malam              Sesi penyelidikan: stealth, kumpulkan bukti, cabut sawit, tanam
                                   pohon asli, sampai objektif selesai.

Pagi                               Kembali ke NPC, terima upah, belanja, lanjut ke level berikutnya.
```

### 4.2 Mekanik Inti (MVP)

- Gerak isometrik 8 arah, jalan dan jongkok (lebih senyap).
- Stealth: kerucut pandang patroli, suara langkah, area gelap/semak sebagai tempat sembunyi.
- Cabut sawit ilegal: interaksi dengan durasi singkat (progress bar), menimbulkan sedikit suara.
- Tanam pohon asli: pakai bibit dari inventory pada petak tanah yang bekas sawit; menaikkan
  Forest Health.
- Sanity/HP: turun jika terlihat musuh, terkena serangan, atau dekat penjaga hutan marah; pulih
  dengan obat.
- Inventory terbatas: bibit, obat, perbekalan, baterai kamera, sesajen (Level 3).
- Kamera pengintai: dipasang siang hari; rekaman dilihat saat sesi malam/pagi untuk memberi
  petunjuk bukti.
- Shop NPC: beli bibit, obat, baterai, sesajen memakai upah.
- Penjaga hutan: muncul bergantung perilaku pemain. Jika Disa merusak hutan atau ceroboh
  (mencabut sembarangan, menginjak tanaman bibit, ribut), penjaga hutan menyerang Disa juga.
- Gagal: jika sanity/HP habis, Disa keluar dari hutan, bicara lagi dengan NPC, dan mengulang stage.
  Currency tidak berkurang dan item yang terakhir dibeli tetap ada di inventory.

### 4.3 Mekanik Boss (Level 3)

- Boss mengejar dan menyerang Disa secara aktif.
- Disa menaruh sesajen di altar/titik tertentu untuk memanggil hantu; pemanggilan butuh waktu
  (ritual berdurasi), sementara Disa harus kabur/bertahan dari boss.
- Hantu muncul dan terus mengganggu boss (memperlambat, mengacaukan arah, menakut-
  nakuti) hingga boss tumbang/menyerah.
- Disa mati: scene oknum menang lalu mengulang stage dengan aturan fail biasa.

### 4.4 Kurva Kesulitan

```
Level       Tekanan            Gambaran

1           Santai             Patroli sedikit dan lambat, sanity turun pelan, tutorial tersirat.

2           Menengah           Patroli lebih banyak, area lebih gelap, penjaga hutan mulai menyerang
                               bila ceroboh.

3           Menekan            Boss mengejar, waktu ritual terbatas, sumber daya ketat.
```

## 5. Desain Level (Semi-open, berbasis area per level)

Setiap level adalah satu area semi-open berukuran kecil (±3-5 zona) dengan objektif jelas. Durasi target
total ±30 menit.

```
Level     Durasi target     Objektif                              Isi utama

Prolog    3-4 menit         Pengenalan cerita                     Adegan teks/dialog Disa-Ibu, melihat
                                                                  kebakaran, bertemu NPC, tutorial
                                                                  singkat.

1         7-8 menit         Pasang 2 kamera, kumpulkan 1-2        1 jenis patroli, tanda penjaga hutan
                             bukti, cabut sawit, tanam 5 bibit     (suara/bayangan).
Level      Durasi target       Objektif                              Isi utama

2          8-9 menit           Cari gudang bibit/jalur truk, cabut   2 patroli, semak untuk bersembunyi,
                               dan tanam lebih banyak, bukti         penjaga hutan aktif.
                               mengarah ke aparat

3          6-7 menit           Kalahkan makelar dengan ritual        Arena boss, altar, kejar-kejaran.
                               sesajen

Epilog     1-2 menit           Ending dan pesan edukasi              Teks, kilas hutan pulih, fakta karhutla.
```

## 6. Ruang Lingkup (Prioritas MoSCoW)

Must (MVP, wajib ada):

- Story pengenalan (prolog + dialog NPC)
- Gerak isometrik, interaksi, kamera game
- Cabut sawit + tanam pohon asli + Forest Health
- Shop NPC dan sistem upah
- Siklus siang-malam-pagi berpindah lewat pilihan
- Stealth dasar (1 jenis patroli) dan sanity/HP
- Fail-state dan retry sesuai aturan
- 3 level (Level 3 versi sederhana) dan ending
- Menu utama, pause, dan layar akhir

Should (jika waktu cukup):

- Kamera pengintai dengan rekaman petunjuk
- Penjaga hutan menyerang pemain yang ceroboh
- Boss dengan mekanik sesajen penuh
- Alert meter dan baterai kamera

Could (jika sangat longgar):

- Upgrade perlengkapan, Evidence Board, partikel asap/api

Won't (dipotong):

- Minigame farming currency, multi-ending, voice acting, kustomisasi karakter, multiplayer, bahasa
  Inggris, build non-PC

## 7. Tim & Pembagian Peran

```
Peran                              Tanggung jawab utama                       Dukungan lintas tugas

Project Manager                    Jadwal, sprint board, QA/playtest,         Membantu penempatan
                                   dokumentasi, integrasi konten ke           objek dan data level di editor
                                   Godot
Peran                           Tanggung jawab utama                       Dukungan lintas tugas

Programmer                      Semua logika inti: gerak, stealth,         Fokus hanya di kode; tugas
                                interaksi, inventory, shop, siklus hari,   non-kode didelegasikan
                                boss

Ilustrator                      Karakter, tileset isometrik, pohon,        Boleh memakai aset gratis/AI
                                sawit, UI, potret dialog                   sebagai dasar, lalu
                                                                           diseragamkan gayanya

Game Research                   Riset karhutla dan mitologi, naskah        Menulis dialog langsung ke
                                dialog, teks edukasi, desain level di      format data (JSON/CSV)
                                atas kertas

Effects (Visual & Sound)        Efek visual (asap, api, cahaya senter,     Implementasi shader/
                                vignette malam), SFX, pemilihan musik      partikel sederhana di Godot
```

Kesepakatan kerja: daily check-in singkat via chat, satu repo Git dengan branch per fitur, scene Godot
dipisah per fitur untuk menghindari konflik merge.

## 8. Rencana Sprint

Asumsi mulai Sabtu 28 November 2026. Sesuaikan tanggal jika berbeda.

### Sprint 1 (Hari 1-4): Fondasi

Tujuan: pemain bisa berjalan di hutan isometrik, berinteraksi, dan story pengenalan berjalan.

```
Peran                       Task

PM                          Setup repo Git, Godot project, board task; finalisasi scope MVP; susun
                            checklist playtest

Programmer                  Gerak isometrik 8 arah, kamera, sistem interaksi, dialog box, sistem
                            scene/level loader, state fase (siang/malam/pagi)

Ilustrator                  Sprite Disa (idle/jalan), tileset hutan dasar, pohon asli, sawit, NPC, potret
                            dialog

Game Research               Naskah prolog dan dialog NPC, daftar pesan karhutla, pilihan hantu
                            mitologi, sketsa tiga level

Effects                     Overlay asap, pencahayaan malam sederhana, SFX langkah/UI, pilih musik
                            latar
```

Definition of Done: build bisa dijalankan; Disa berjalan di peta kecil, mengobrol dengan NPC, prolog
terbaca hingga selesai.

### Sprint 2 (Hari 5-8): Gameplay Inti

Tujuan: Level 1 dapat dimainkan dari siang sampai pagi.

```
Peran                          Task

PM                             Susun Level 1 di editor, integrasi dialog, playtest internal #1

Programmer                     Cabut sawit, tanam pohon, Forest Health, inventory, shop dan upah,
                               sanity/HP, fail-state dan retry (currency dan item aman), patroli musuh
                               dasar dengan kerucut pandang

Ilustrator                     Animasi cabut/tanam, musuh patroli, ikon item, UI shop dan HUD, tileset
                               zona gelap

Game Research                  Dialog shop dan hasil misi, teks petunjuk bukti, desain detail Level 2 dan 3

Effects                        Efek cabut/tanam, SFX interaksi, suara ambient hutan, efek kena damage/
                               sanity rendah
```

Definition of Done: Level 1 bisa ditamatkan, fail dan retry berfungsi, shop memberi item, upah masuk.

### Sprint 3 (Hari 9-12): Level 2, Boss, Cerita Penuh

Tujuan: seluruh alur dari prolog sampai ending dapat dimainkan.

```
Peran                          Task

PM                             Susun Level 2 dan 3, integrasi ending, playtest internal #2

Programmer                     Level 2 (patroli lebih banyak), penjaga hutan (serangan bila ceroboh), AI
                               boss mengejar, mekanik sesajen dan ritual, scene boss menang/kalah,
                               kamera pengintai jika waktu cukup

Ilustrator                     Sprite boss dan penjaga hutan, altar sesajen, scene kekalahan, ilustrasi
                               epilog, menu utama

Game Research                  Dialog Level 2-3, teks ending dan fakta karhutla, uji akurasi konten

Effects                        Efek kemunculan hantu dan ritual, musik boss, SFX jumpscare ringan,
                               suasana malam lebih pekat
```

Definition of Done: satu playthrough penuh 25-35 menit tanpa crash, ending tampil.

### Hari 13-14: Stabilisasi & Penyerahan

Tujuan: build rilis stabil, bebas bug kritis.

- Feature freeze di awal Hari 13.
- Perbaikan bug, penyeimbangan kesulitan (Level 1-3), playtest dengan 3-5 orang luar tim.
- Polishing UI, volume audio, teks salah ketik.
- Export build PC (Windows), uji di mesin lain, siapkan dokumentasi proyek dan video demo.

## 9. Backlog Prioritas

```
#        Fitur                                   Prioritas         Estimasi (jam)       PIC

1        Gerak isometrik + interaksi             Must              6                    Programmer

2        Dialog + prolog                         Must              6                    Programmer +
                                                                                        Research

3        Siklus siang-malam-pagi                 Must              6                    Programmer

4        Cabut sawit + tanam + Forest            Must              8                    Programmer
         Health

5        Shop + upah + inventory                 Must              8                    Programmer

6        Stealth dasar + patroli                 Must              8                    Programmer

7        Sanity/HP + fail/retry                  Must              5                    Programmer

8        Level 1-3 (penyusunan)                  Must              12                   PM

9        Boss + sesajen                          Must/Should       10                   Programmer

10       Penjaga hutan menyerang                 Should            6                    Programmer
         ceroboh

11       Kamera pengintai                        Should            6                    Programmer

12       Menu, pause, ending                     Must              4                    PM + Programmer
```

Estimasi programmer mencapai ±85 jam, melebihi kapasitas ±20-25 jam. Karena itu, hal berikut sangat
disarankan: (a) memakai template/addon Godot gratis untuk gerak isometrik, dialog, dan inventory; (b)
PM ikut menulis skrip sederhana; (c) kamera pengintai dan penjaga hutan menyerang dibuat sangat
sederhana; (d) boss dibuat sebagai skrip kejar + timer ritual saja.

## 10. Daftar Risiko

```
Risiko                    Dampak                             Mitigasi

Programmer tunggal Fitur terlambat                           Pakai addon/template, delegasikan pekerjaan
jadi bottleneck                                              non-kode, potong fitur Should lebih dulu

Aset AI/gratis            Visual terlihat berantakan         Tetapkan palet warna dan outline sejak Sprint
gayanya tidak                                                1, ilustrator melakukan penyeragaman
seragam

Isometrik di Godot        Bug visual dan gerak               Uji prototipe di Hari 1, gunakan TileMap
(urutan gambar/                                              isometrik bawaan dan Y-sort
depth, navigasi)
rumit
Risiko                  Dampak                         Mitigasi

Boss terlalu rumit      Level 3 tidak selesai          Versi minimal: kejar + ritual berbasis timer,
                                                       tanpa fase tambahan

Konflik merge di Git    Kehilangan pekerjaan           Scene terpisah per fitur, commit kecil dan
                                                       sering

Waktu playtest          Kesulitan tidak seimbang       Playtest di akhir Sprint 2 dan 3, parameter
minim                                                  kesulitan disimpan di satu file

Isu sensitif (aparat,   Salah tafsir                   Nama dan lokasi fiktif; konsultasikan
mitologi)                                              penggambaran hantu dengan riset budaya
```

## 11. Daftar Aset Minimal

- Seni: Disa, NPC, 1-2 jenis musuh, makelar, penjaga hutan, tileset hutan/tanah/sawit, 3 jenis
  pohon asli, UI (HUD, shop, dialog), ikon item, 2-3 ilustrasi cerita.
- Audio: langkah (tanah/daun), cabut/tanam, ambient hutan malam, SFX hantu, SFX UI, 3 trek
  musik (menu, eksplorasi malam, boss).
- Teks: prolog, dialog NPC per level, teks bukti, teks ending, kartu fakta karhutla.

## 12. Pesan Edukasi

Game menyampaikan bahwa rusaknya alam akan menyusahkan manusia di kemudian hari. Disisipkan
secara halus lewat: asap tebal yang mengganggu kampung, dialog Ibu dan NPC tentang dampak
kebakaran, dan kartu fakta di layar loading/epilog berbasis data karhutla Kalimantan (tim Game Research
wajib memverifikasi sumber, mis. data KLHK/BNPB dan media tepercaya). Hindari ceramah; biarkan
pemain merasakan dampaknya lewat suasana dan konsekuensi gameplay.

## 13. Asumsi & Hal yang Perlu Dikonfirmasi

1. "10 jam" dianggap per orang per minggu. Jika total per orang, scope perlu dipangkas (mis. hanya
   2 level + boss ringkas).
2. Jenis hantu spesifik belum diputuskan (diserahkan ke Game Research).
3. Tanggal mulai diasumsikan 28 November 2026.
4. Keputusan memakai addon Godot untuk percepatan perlu disepakati di awal Sprint 1.
5. Kriteria penilaian dosen (dokumentasi, demo, laporan) belum diketahui; sebaiknya ditambahkan
   ke daftar penyerahan di Hari 13-14.

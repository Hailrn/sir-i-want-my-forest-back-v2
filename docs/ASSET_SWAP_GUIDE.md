# Panduan Ganti Aset — Placeholder ke Aset Final

> **Untuk siapa dokumen ini?** Untuk **developer (manusia)** — termasuk yang baru
> pertama kali pakai Godot. Semua langkah dibilang seperti mengklik di editor
> Godot. Tidak perlu bisa menulis kode untuk mengganti sebagian besar aset.
>
> Versi: 2026-12-03 · Engine: Godot **4.7.2** (dites lewat Flatpak di Fedora).
> Dokumen ini menggantikan versi lama yang ditulis dengan gaya instruksi agen.

**Bacaan pendukung:**
- `ASSETS.md` — daftar semua aset (Placeholder → Target Final → Status ⬜/✅). Ini
  "buku besar"-nya: setiap kali kamu selesai mengganti satu aset, ubah statusnya di sini.
- `DECISIONS.md` — keputusan teknis yang tidak boleh diubah sembarangan
  (contoh: **D-004** ukuran tile isometrik **64×32 px**, **D-008** placeholder pakai
  slot `@export var texture`, **D-009** awalan nama file).
- `AGENTS.md` §7 — versi singkat prosedur ini untuk asisten AI. Isinya sama, tapi
  ditulis untuk agen (memakai tool otomatis). Kalau kamu manusia, pakai dokumen ini.

---

## 1. Kalau kamu belum pernah pakai Godot

Baca bagian ini dulu (±10 menit). Sisanya jauh lebih mudah setelah ini.

### 1.1 Buka project
1. Jalankan Godot 4.7.2 (di Fedora: `flatpak run org.godotengine.Godot`).
2. Di Project Manager klik **Import**, arahkan ke folder project ini
   (`.../sir-i-want-my-forest-back/`), pilih `project.godot`, lalu **Import & Edit**.
3. Kalau project sudah pernah dibuka, cukup klik namanya di daftar dan **Edit**.

### 1.2 Kenali 4 panel editor
| Panel | Biasanya di | Fungsinya |
|---|---|---|
| **FileSystem** | kiri bawah | Daftar semua file. Cari `.tscn` (scene) atau `.png` (gambar) di sini. |
| **Scene** | kiri atas | Struktur node di scene yang sedang dibuka (kaya "lapisan"). |
| **Inspector** | kanan | Pengaturan node yang sedang dipilih. Di sinilah kamu mengisi gambar/audio. |
| **Output / Debugger** | bawah | Tempat pesan muncul. **Tulisan merah = error**, kuning = peringatan. |

### 1.3 Istilah penting
- **Scene** = satu file `.tscn` (contoh: `scenes/characters/npc_ibu.tscn`). Bisa
  berisi karakter, level, menu, dll.
- **Node** = satu "benda" di dalam scene (contoh: `Body`, `Label`, `Sprite`).
  Node bisa punya anak (child), membentuk pohon.
- **Inspector** = properti node. Kalau node root dipilih, kamu melihat properti
  buatan skrip (mis. **Texture**, **Portrait**, **Ambient Stream**).
- **Resource** = nilai yang bisa dipakai ulang (gambar = `Texture2D`, suara =
  `AudioStream`, tileset = `TileSet`).
- **Pivot / titik kaki** = titik acuan node. Di game ini, sprite karakternya
  diatur supaya **kaki** ada di `y = 0` node-nya, biar urutan depan-belakang benar.

### 1.4 Perintah editor yang sering dipakai
| Aksi | Cara |
|---|---|
| Buka scene | klik dua kali file `.tscn` di panel FileSystem |
| Tambah node | pilih induk → klik **+** di panel Scene → pilih tipe node |
| Pindah/ubah properti | klik node → ubah di Inspector |
| Isi gambar | seret file PNG dari FileSystem ke kolom properti di Inspector |
| Jalankan scene yang lagi dibuka | **F6** |
| Jalankan game dari awal | **F5** |
| Simpan scene | **Ctrl + S** |
| Lihat error | panel **Output** (atau Debugger) di bawah |

> Tips: kalau ada tulisan merah di Output saat menjalankan scene, salin pesannya.
> Sering kali jelas: nama node atau nama file yang salah.

---

## 2. Hal yang wajib kamu tahu sebelum mulai

### 2.1 Apa itu "placeholder"?
Supaya game bisa dimainkan sebelum art jadi, semua visual sementara berupa
**kotak warna (`ColorRect`) + teks (`Label`)**, atau slot gambar kosong. Tugasmu:
menggantinya dengan gambar/audio final **tanpa mengubah cara kerja game**.

### 2.2 Tiga cara mengganti aset
| Cara | Kapan dipakai | Perlu kode? |
|---|---|---|
| **A. Isi slot tekstur/audio** | Node sudah menyediakan properti seperti **Texture**, **Portrait**, **Ambient Stream** | ❌ tidak |
| **B. Ganti kotak dengan sprite** | Masih `ColorRect`/`Label`; kamu tambah `Sprite2D`/`AnimatedSprite2D` dan sembunyikan yang lama | biasanya ❌, kadang perlu kode (§6) |
| **C. Ubah file data** | Tileset, ikon item (`.json`), warna/tint | ❌ tidak |

Pilih cara sesuai tabel di §4. Kalau ragu, mulai dari **Cara A**.

### 2.3 Folder & penamaan file final
Taruh aset final di:

```
assets/final/<kategori>/<nama_snake_case>.png   (atau .ogg/.wav)
```

Kategori yang sudah disiapkan: `characters`, `npc`, `enemies`, `env`, `tiles`,
`ui`, `items`, `audio` (folder `effects` boleh dibuat bila perlu).

Aturan nama: **huruf kecil, pakai garis bawah** (`ibu_idle.png`, bukan `Ibu Idle.png`).
Awalan nama scene juga dipertahankan (`ui_`, `lvl_`, `npc_`, `env_`, `enemy_`, `boss_` — D-009).

### 2.4 Aturan emas (jangan dilanggar)
1. **Jangan ubah logika/gameplay** hanya demi gambar. Ganti visual saja.
2. **Jangan ubah `CollisionShape2D`/`CollisionPolygon2D`.** Kalau sprite lebih
   besar dari kotak lamanya, cukup atur posisi/skala visual — biarkan collision.
3. **Jangan hapus** node lama. Cukup sembunyikan (`visible = false`) supaya gampang
   dikembalikan.
4. **Jangan hardcode path gambar di kode.** Pakai slot di Inspector atau file
   `data/*.json` (D-008).
5. **Tile isometrik tetap 64×32 px** (D-004). Atlas ubin harus kelipatan itu.
6. **Titik kaki di `y = 0`** untuk semua sprite karakter/objek yang di-Y-sort.
7. **Pixel art:** set import **Filter = Nearest** dan **Mipmaps = off** agar tajam.

### 2.5 Git singkat (biar aman)
- Buat branch sendiri: `git checkout -b feat/assets-<nama>`.
- Kerjakan ganti aset, simpan, uji.
- Commit per aset: `git commit -m "chore(assets): swap <nama> to final"`.
- **Jangan push/merge ke `main`.** Merge ke `main` dilakukan setelah review.

### 2.6 Mengatur import pixel art (sekali per file gambar)
1. Klik file `.png` di panel FileSystem.
2. Buka tab **Import** (di sebelah Inspector).
3. Set **Filter → Nearest**, **Mipmaps → Off** (untuk sprite beranimasi).
4. Klik **Reimport**.
> Kalau hasilnya buram saat di-zoom, hampir pasti Filter-nya masih Linear.

---

## 3. Cara A — mengisi slot tekstur/audio (paling mudah)

Contoh umum: memberi gambar ke musuh yang slotnya sudah disiapkan.

1. Buka scene (klik dua kali `.tscn` di FileSystem).
2. Di panel Scene, klik **node root** (paling atas, mis. `EnemyPatrol`).
3. Di Inspector cari properti **Texture** (kadang ada di grup khusus, mis.
   "Flashlight"). Kalau tidak ketemu, gulir ke bawah.
4. Seret file PNG final dari FileSystem ke kolom **Texture**.
5. Simpan (**Ctrl + S**). Jalankan scene (**F6**).
6. Lihat Output: harus tidak ada tulisan merah **ERROR**.
7. Sesuaikan posisi/skala kalau perlu (§7).

Kalau node punya properti tambahan seperti **Portrait** (balon dialog) atau
**Ambient Stream** (suara latar), caranya persis sama.

**Cara curang yang sah:** banyak node punya properti `texture` lewat skrip
(`@export var texture`). Kalau properti itu diisi, game otomatis menyembunyikan
placeholder dan menampilkan sprite. Jadi cukup isi, tanpa sentuh scene tree.

---

## 4. Peta aset — "aset X diganti di mana?"

Kolom **Cara** merujuk §3: **A** = isi slot, **B** = tambah/ganti sprite, **C** = ubah data.
Kolom terakhir = catatan penting.

### 4.1 Karakter & NPC
| Aset | Scene | Node / properti | Cara | Catatan |
|---|---|---|---|---|
| Player Disa | `scenes/characters/player.tscn` | `AnimatedSprite2D` (SpriteFrames) | B | **Sudah pakai art final user** (`assets/Disa/`). Mengganti = edit SpriteFrames (lihat §5.1). `Sprite`/`Placeholder` sudah tersembunyi. |
| Potret dialog Disa | `assets/Disa/Dialog-Portrait.png` | properti **Portrait** di balon dialog | A | Isi di node root `DialogueBalloon` scene `ui_dialogue_balloon.tscn` (§5.5). |
| NPC Ibu | `scenes/characters/npc_ibu.tscn` | `AnimatedSprite2D` dari `assets/Ibu/StepMom.png` | B | Sudah memakai sprite user (8 arah `idle_*`). Ganti dengan mengganti tekstur atlas SpriteFrames. |
| NPC Shop (Rasman) | `scenes/characters/npc_shop.tscn` | `Body` (ColorRect) + `NameLabel` | B | Belum ada sprite. Contoh lengkap di §5.2. |
| NPC warga | di dalam `scenes/levels/lvl_village.tscn` / `lvl_2.tscn` | `Body`/`Label` inline | B | Karena menyatu di scene level, ganti langsung di sana. |

### 4.2 Musuh
| Aset | Scene | Node / properti | Cara | Catatan |
|---|---|---|---|---|
| Musuh patroli | `scenes/enemies/enemy_patrol.tscn` | root `EnemyPatrol` → **Texture** | A | Sekali isi, placeholder otomatis hilang. Jangan ubah `DetectionIndicator`. |
| Penjaga hutan (hantu) | `scenes/enemies/enemy_guardian.tscn` | root → **Texture** | A | 1 slot untuk semua varian; gambar berbeda per varian **butuh kode** (§6). `sign_sfx` di node yang sama untuk suara. |
| Boss makelar | `scenes/enemies/boss_makelar.tscn` | root `BossMakelar` → **Texture** (sprite di posisi `0,-24`) | A | Jangan ubah `NavAgent`/collision. |

### 4.3 Objek dunia (`env_*`) — semuanya masih `ColorRect`
Semua ini **Cara B**: kamu tambah `Sprite2D` dan sembunyikan `Body`/`Label` lama.
Node penting yang harus dipertahankan ditulis di catatan.

| Aset | Scene | Pertahankan node ini | Target final |
|---|---|---|---|
| Sawit | `scenes/environment/env_palm_oil.tscn` | `ProgressBar`, `CollisionShape2D` | `assets/final/env/palm_oil.png` |
| Petak tanah | `scenes/environment/env_soil_patch.tscn` | `MessageLabel`, `CollisionShape2D` | `assets/final/env/soil_patch.png` |
| Bibit / pohon muda | `scenes/environment/env_tree_sapling.tscn` | `CollisionShape2D` | `assets/final/env/tree_*.png` |
| Semak | `scenes/environment/env_bush.tscn` | `CollisionShape2D` | `assets/final/env/bush.png` |
| Altar sesajen | `scenes/environment/env_altar.tscn` | `RitualProgress`, `MessageLabel`, `CollisionShape2D` | `assets/final/env/altar.png` |
| Pintu/gerbang level | `scenes/environment/env_level_exit.tscn` | `CollisionShape2D` | `assets/final/env/level*_gate.png` |
| Titik kamera | `scenes/items/env_camera_spot.tscn` | `Toast`, `CollisionShape2D` | `assets/final/env/camera_spot.png` |
| Bukti aparat | `scenes/items/env_evidence.tscn` | `CollisionShape2D` | `assets/final/env/evidence.png` |
| Trigger fase (scene uji) | `scenes/environment/env_phase_trigger.tscn` | `CollisionShape2D` | gerbang/pondok |

> Objek yang punya 2 tampilan (mis. kamera "belum/sudah terpasang") atau gambar
> berbeda per instance (pintu berbeda tiap level) butuh sedikit kode — lihat §6.

### 4.4 Tileset & latar level
| Aset | Scene | Sumber sekarang | Cara | Catatan |
|---|---|---|---|---|
| Ubin rumput desa | `scenes/levels/lvl_village.tscn` | `TileSetAtlasSource` → `assets/isometric_tiles/grass/plain.png` | C | **Region 64×32**. Ganti tekstur atlas-nya (§5.4). |
| Ubin hutan Level 1 | `scenes/levels/lvl_1.tscn` | `TileSetAtlasSource` → `assets/placeholders/tile_iso_64x32.png` | C | Sama, region 64×32. |
| Ubin prolog | `scenes/levels/lvl_prolog.tscn` | `TileSet` → `assets/isometric_tiles/grass/grass_tileset.tres` | C | Tileset berisi 8 sumber (rumput + jalan). Lihat §5.4. |
| Latar Level 1 | `scenes/levels/lvl_1.tscn` | node `Background` (ColorRect) | B | Ganti jadi `Sprite2D`/`TextureRect`. |
| Jalan & area gelap Level 2 | `scenes/levels/lvl_2.tscn` | `PathMain`, `PathTruck`, `DarkZoneGudang`, `DarkZoneTengah` (ColorRect) | B | Area gelap sebaiknya tetap overlay/efek, bukan gambar penuh. |
| Latar Level 3 | `scenes/levels/lvl_3.tscn` | `Background`, `ArenaFloor` (ColorRect) | B | — |
| Latar prolog | `scenes/levels/lvl_prolog.tscn` | tanah `TileMapLayer` + jalan/terminal/bus/rumah/pohon `Polygon2D` | B | Latar isometrik final menyusul; polygon aman diganti sprite. |
| Latar epilog / kalah boss | `scenes/levels/lvl_epilog.tscn`, `lvl_boss_defeat.tscn` | `Background`, `Illustration` (ColorRect) | B | Ilustrasi cerita. |

### 4.5 UI / HUD (belum ada Theme)
Cara cepat: buat **Theme** global lalu pasang ke root tiap scene `ui_*`/`hud`.
Belum ada file Theme; membuatnya aman tapi mengubah tampilan banyak kontrol —
kerjakan sadar (§6).

| Layar | Scene | Node penting |
|---|---|---|
| HUD utama | `scenes/hud/ui_hud.tscn` | `Panel`, `SanityIcon`/`HpIcon` (ColorRect), `SanityBar`/`HpBar`, `Vignette` (TextureRect), `Toast/Panel` |
| Bar Forest Health | `scenes/hud/ui_forest_health_bar.tscn` | `Panel`, `Bar` |
| Panel objektif | `scenes/hud/ui_objectives.tscn` | `Panel`, `Title`, `List` |
| Bar boss | `scenes/hud/ui_boss_bar.tscn` | `Panel`, `CourageBar` |
| Prompt interaksi | `scenes/hud/ui_interact_prompt.tscn` | `PromptLabel` (bisa ikon font) |
| Petunjuk kontekstual | `scenes/hud/ui_tutorial_hint.tscn` | `Panel`, `Label` |
| Inventory | `scenes/ui/ui_inventory.tscn` | `Panel`, `Items` (baris dibuat runtime) |
| Toko | `scenes/ui/ui_shop.tscn` | `Panel`, `Items` |
| Balon dialog | `scenes/ui/ui_dialogue_balloon.tscn` | `Balloon/Panel`, `PortraitFrame`, tombol |
| Menu utama | `scenes/ui/ui_main_menu.tscn` | `Background` (ColorRect), `Center/VBox`, tombol |
| Pause | `scenes/ui/ui_pause.tscn` | `Dim` (ColorRect), `Center/Panel/VBox` |
| Opsi | `scenes/ui/ui_options.tscn` | UI dibuat oleh `scripts/ui_options.gd` (butuh kode, §6) |
| Kartu fakta | `scenes/ui/ui_fact_card.tscn` | `Dim`, `Center/Panel` |
| Ringkasan run | `scenes/ui/ui_end_summary.tscn` | `Background`, `Center/VBox` |
| Layar TAMAT | `scenes/ui/ui_end_screen.tscn` | `Background`, `Center/VBox` |
| Toast gagal | `scenes/hud/ui_fail_toast.tscn` | `Panel`, `Label`, `AnimationPlayer` |
| Overlay fase | `scenes/hud/ui_phase_overlay.tscn` | `Tint` (ColorRect), warnanya dari `balance.json` |

### 4.6 Efek (dibuat otomatis oleh kode)
Vignette bisa diganti tanpa kode. Sisanya perlu ubah kode (§6).

| Efek | Sumber | Aset final |
|---|---|---|
| Vignette sanity | `TextureRect` `Vignette` di `ui_hud.tscn` | `assets/final/ui/vignette.png` |
| Partikel cabut/tanam | dibuat runtime (`env_palm_oil.gd`, `env_soil_patch.gd`) | `assets/final/env/particles_*.png` |
| Lingkaran hantu ritual | `scenes/system/ritual_circle.tscn` | `assets/final/env/ritual_circle.png` |
| Telegraf serangan boss | `Line2D` runtime (`boss_makelar.gd`) | `assets/final/ui/boss_telegraph.png` |
| Pemulihan hutan | `scenes/system/forest_recovery.tscn` | `assets/final/env/forest_recovery_*.png` |

### 4.7 Audio
Semua slot audio ada di node **`AudioCues`** (`scenes/system/audio_cues.tscn`) yang
di-*instance* di `ui_main_menu`, `lvl_village`, `lvl_1`–`lvl_3`, `lvl_epilog`.

1. Buka scene level (mis. `scenes/levels/lvl_1.tscn`).
2. Klik node **`AudioCues`**.
3. Di Inspector isi salah satu properti:
   - `Music Stream` — musik (menu utama & Level 3).
   - `Ambient Stream` — suara latar per level.
   - 9 slot SFX: `Palm Pull Stream`, `Plant Stream`, `Sapling Trampled Stream`,
     `Damage Stream`, `Forest Health Stream`, `Phase Change Stream`,
     `Objectives Complete Stream`, `Ritual Completed Stream`,
     `Boss Defeated Stream`, `Guardian Sign Stream`.
4. Langkah kaki diisi di node `Player` → properti **Footstep Sfx**.
5. Suara tanda hantu di node root `enemy_guardian.tscn` → **Sign Sfx**.

Format: `.ogg` untuk musik/ambient (set **Loop = on** di tab Import), `.wav` untuk
SFX pendek. Bus audio sudah disiapkan: `Master`, `Music`, `SFX`, `Ambient`
(`default_bus_layout.tres`).

### 4.8 Ikon item
Ikon dibaca GLoot dari string path di `data/items/items.json`. Kalau kosong, muncul
kotak warna kecil.

1. Taruh gambar, mis. `assets/final/items/bibit.png`.
2. Buka `data/items/items.json`, isi pada item terkait:
   ```json
   "bibit": { "image": "res://assets/final/items/bibit.png", ... }
   ```
3. Jalankan scene yang punya inventory (inventory/toko) → ikon muncul.

### 4.9 Ikon aplikasi
`icon.svg` di root project (dipakai saat export). Ganti dengan nama sama, atau
sediakan PNG dan ubah `application/icon` di `export_presets.cfg`.

---

## 5. Resep langkah-demi-langkah

### 5.1 Mengganti art Disa / Ibu (SpriteFrames) — tingkat lanjut
Disa dan Ibu sudah memakai sprite (bukan kotak). Art-nya adalah **atlas** yang
dipotong jadi banyak animasi di dalam `SpriteFrames`.

1. Buka `scenes/characters/player.tscn` (atau `npc_ibu.tscn`).
2. Klik node `AnimatedSprite2D`.
3. Di Inspector klik **Sprite Frames** untuk membuka editor SpriteFrames (panel bawah).
4. Pilih animasi (mis. `idle_down`), lihat koordinat **region** di atlas.
5. Ganti sumber gambar: di daftar tekstur SpriteFrames, arahkan ke PNG final.
   **Penting:** ukuran & tata letak tiap frame harus sama seperti aslinya, atau
   region akan salah potong.
6. Sesuaikan `scale` bila ukuran berubah (di scene: Disa `0.075`, Ibu `0.085`).
7. **F6** scene, cek Output tidak ada ERROR, cek visual.
> Kalau art final beda grid, lebih aman regenerasi `SpriteFrames` dari awal.
> Ini pekerjaan kode/aset yang serius — kerjakan sadar, bukan sekadar "ganti file".

### 5.2 NPC toko: `ColorRect` → `Sprite2D`
1. Buka `scenes/characters/npc_shop.tscn`.
2. Klik root `Shop` → tambah node anak: **Sprite2D**, beri nama `Sprite`.
3. Pilih `Sprite` → Inspector → isi **Texture** dengan `assets/final/npc/rasman.png`.
4. Atur agar kaki di `y = 0`: default `centered = true`, jadi set
   `position.y = -(tinggi_gambar × scale) / 2`. (Atau set `centered = false` lalu
   atur `offset.y = -tinggi`, lebih intuitif.)
5. Pilih `Body` (ColorRect) → set **visible = false**. (Jangan dihapus.)
6. Label nama: biarkan, atau sembunyikan bila nama sudah ada di sprite.
7. **Ctrl+S**, **F6**, cek Output, sesuaikan ukuran.

### 5.3 Musuh patroli: isi slot Texture
1. Buka `scenes/enemies/enemy_patrol.tscn`.
2. Klik node root `EnemyPatrol`.
3. Inspector → **Texture** → isi `assets/final/enemies/patrol.png`.
4. Sprite muncul di `(0,0)`; geser `Sprite` (node anak) atau sesuaikan posisinya
   supaya kaki di `y = 0`.
5. Jalankan level → cek Output. Tidak ada kode yang diubah.

### 5.4 Mengganti ubin (tileset)
1. Buka scene level (mis. `scenes/levels/lvl_village.tscn`).
2. Klik node `TileMapLayer` yang memakai tileset.
3. Di Inspector, klik resource **Tile Set** → "Open in Editor" / edit.
4. Pada `TileSetAtlasSource`, ganti **Texture** ke atlas ubin final.
5. **Pastikan `Texture Region Size` = 64×32** (D-004). Atlas final harus kelipatan
   64×32 dan tata letak tile harus sama posisinya.
6. Kembali ke scene, cek visual (ubin tidak bergeser) dan tidak ada ERROR.
> Kalau atlas final beda tata letak, sel-sel di map harus di-*remap* — lakukan
> per level dan uji satu per satu.

### 5.5 Potret di balon dialog
1. Buka `scenes/ui/ui_dialogue_balloon.tscn`.
2. Klik node root `DialogueBalloon`.
3. Inspector → properti **Portrait** → isi PNG potret (mis.
   `assets/Disa/Dialog-Portrait.png`).
4. Placeholder `PortraitPlaceholder` otomatis hilang, `Portrait` (TextureRect) muncul.
   Satu scene balon hanya punya satu slot potret — ganti potret per NPC butuh kode (§6).

### 5.6 Audio ambient level
1. Buka `scenes/levels/lvl_1.tscn` → klik node `AudioCues`.
2. Inspector → **Ambient Stream** → isi `.ogg` (pastikan sudah di-import dengan Loop on).
3. (Opsional) isi **Music Stream**.
4. Jalankan `lvl_1`; pesan `[AudioCue] ambient scene kosong` di Output harus hilang.

---

## 6. Aset yang butuh perubahan kode

Ini bukan sekadar "ganti gambar". Kerjakan sebagai tugas terpisah dan uji lebih
teliti (idealnya tulis di `PROGRESS.md`/`BUGS.md` bila menemukan masalah):

- **Penjaga hutan per-varian** — `enemy_guardian.tscn` hanya 1 slot `texture`.
  Memilih tekstur per varian (`kuntilanak`/`genderuwo`/`pocong`) butuh kode di
  `guardian_spawner.gd`/`enemy_guardian.gd` (ideal: path di `data/guardians.json`).
- **Titik kamera 2 tampilan** — skrip mengubah `Body.color`/`Label.text`; sprite
  "belum/sudah terpasang" butuh perubahan logika.
- **Pintu berbeda tiap level** — `env_level_exit.tscn` dipakai ulang; perlu slot
  `texture` + `@export` per-instance.
- **Potret per-NPC** — balon dialog hanya 1 slot `portrait`.
- **Animasi tambahan Player** (lari/jongkok/senter) — dikendalikan `player.gd`;
  menambah set animasi baru berarti menyentuh kode pemutar animasi.
- **Partikel, lingkaran ritual, telegraf boss, teks "+N Hutan"** — dibuat runtime
  tanpa tekstur.
- **Theme UI global** — belum ada; membuatnya mengubah tampilan semua kontrol.
- **UI opsi** — sebagian dibangun runtime oleh `scripts/ui_options.gd`.

---

## 7. Menyiapkan file gambar/audio yang benar

### 7.1 Ukuran & format
- **PNG** dengan latar **transparan** untuk karakter/objek.
- Orientasi kamera game: isometrik (tampak atas-miring). Titik kaki sprite = bawah tengah.
- Ukuran sprite sumber sangat besar (mis. Disa ±495 px tinggi) lalu diperkecil di
  scene; **jangan** perkecil gambar aslinya dulu — cukup atur `scale`.

### 7.2 Menghitung skala
`tinggi_tampil_px = tinggi_gambar_px × scale`

Contoh: gambar tinggi 495 px × `scale 0.075` ≈ **37 px** di layar. Pakai angka ini
untuk menyamakan ukuran antar karakter (Ibu di `0.085`).

### 7.3 Meletakkan sprite di tanah (titik kaki)
- `Sprite2D` default `centered = true` (titik tengah di origin). Agar kaki
  menyentuh `y = 0` (sesuai Y-sort): `position.y = -(tinggi_gambar × scale) / 2`.
- Cara intuitif lain: set `centered = false`, lalu `offset = Vector2(-lebar/2, -tinggi)`
  (sudut kiri-atas digeser ke kiri-bawah).
- Untuk `ColorRect`, lihat `offset_top`/`offset_bottom`: placeholder yang ada
  sudah punya `offset_bottom = 0`, artinya kakinya di `y = 0`. Tiru itu.

### 7.4 Audio
- Musim/ambient: `.ogg`, **Loop = on** di tab Import.
- SFX pendek: `.wav`.
- Pilih bus yang sesuai (Music/SFX/Ambient).

---

## 8. Cek hasil & commit (setelah tiap aset)

1. Jalankan scene terkait (**F6**; untuk cek alur dari awal, **F5**).
2. Lihat panel **Output**: **tidak boleh ada tulisan merah ERROR**. Peringatan
   kuning boleh, tapi catat.
3. Periksa mata sendiri:
   - Kaki sprite pas di tanah, ukuran wajar.
   - Urutan depan-belakang benar (karakter di belakang pohon yang lebih tinggi).
   - Tidak menutupi UI.
   - Warna/tint fase tidak merusak tampilan.
4. Ubah status baris aset di `ASSETS.md`: ⬜ → ✅ (tambah catatan singkat bila perlu).
5. Commit: `chore(assets): swap <nama> to final`.
6. Ulangi untuk aset berikutnya.

Kalau mengganti **banyak aset** sekaligus, gunakan satu branch
`feat/assets-<nama>` dan jangan push ke `main`.

---

## 9. Kalau macet

| Gejala | Kemungkinan penyebab | Solusi |
|---|---|---|
| Gambar buram saat di-zoom | Filter masih Linear | tab Import → **Filter = Nearest** → Reimport |
| Sprite melayang / tenggelam | Titik kaki salah | atur `position.y`/`offset` seperti §7.3 |
| Sprite muncul di belakang padahal harusnya depan | Y-sort | pastikan induk punya `y_sort_enabled` dan kaki di `y = 0`; atur `z_index` hanya bila perlu |
| Kotak warna lama masih terlihat | `ColorRect` belum disembunyikan | set `visible = false` pada `Body`/`Label` lama |
| Tulisan merah ERROR di Output | Node/tekstur salah | baca pesan; biasanya nama node atau file |
| Ikon item tidak muncul | path di `items.json` salah/kosong | cek ejaan `res://...` dan file benar-benar ada |
| Audio tidak berbunyi | belum Loop / salah bus | cek Loop di tab Import, cek bus Music/SFX/Ambient |
| Ubin bergeser/aneh | region bukan 64×32 | kembalikan `Texture Region Size` ke 64×32 (D-004) |

---

## 10. Rujukan
- `ASSETS.md` — daftar lengkap aset + target + status.
- `DECISIONS.md` — **D-004** (tile 64×32), **D-008** (placeholder `@export` texture),
  **D-009** (awalan nama file).
- `AGENTS.md` §7 — versi singkat prosedur (untuk asisten AI).
- `docs/GDD.md` §11 — daftar aset minimal yang dibutuhkan game.

### Lampiran — daftar folder target final
```
assets/final/characters/   → sprite karakter utama
assets/final/npc/          → NPC + potret dialog
assets/final/enemies/      → musuh & boss
assets/final/env/          → sawit, tanah, pohon, semak, altar, dll.
assets/final/tiles/        → atlas ubin
assets/final/ui/           → latar menu, panel, ikon HUD, ilustrasi cerita
assets/final/items/        → ikon item
assets/final/audio/        → musik, ambient, SFX
```

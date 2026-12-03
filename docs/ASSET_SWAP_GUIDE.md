# ASSET_SWAP_GUIDE.md — Cara Ganti Aset Placeholder → Final

Status: dokumen panduan (⚠️ belum tentu terbarui otomatis). Pemilik kebenaran prosedur tetap **AGENTS.md §7**; daftar baris placeholder tetap **ASSETS.md**; keputusan arsitektur tetap **DECISIONS.md** (D-004 tile 64×32, D-008 `@export var texture`).

> Tujuan dokumen ini: menjawab "aset X ada di node mana, dan caranya bagaimana" untuk **setiap elemen** game. Verifikasi terakhir: Godot `4.7.2.stable.flathub` (via godot-mcp), `run_project` menu + `lvl_1` → `errors=[]`.

---

## 0. TL;DR — hanya ada 4 mekanisme ganti aset

| # | Mekanisme | Dipakai oleh | Cara |
|---|---|---|---|
| 1 | **Slot `@export var texture: Texture2D`** (atau `portrait`, `sign_sfx`, dll.) | Player, Patroli, Penjaga hutan, Boss, Potret dialog, semua SFX/musik | Isi lewat Inspector (atau via scene `.tscn`). **Tanpa ubah kode.** |
| 2 | **Node inline `ColorRect` + `Label`** | NPC, semua objek `env_*`, latar/ilustrasi level, pintu | Tambah/ganti jadi `Sprite2D`/`AnimatedSprite2D`/`TextureRect`. **Butuh persetujuan user** (AGENTS §7 langkah 4). |
| 3 | **Data-driven** | Tileset atlas, ikon item (`items.json`), warna/variant hantu (`guardians.json`), tint fase (`balance.json`) | Ubah nilai di resource/data, bukan scene. |
| 4 | **Skin UI via `Theme`** | Semua layar `ui_*` (Panel/Button/ProgressBar) | Buat `Theme` + `StyleBoxTexture`, pasang di root scene. **Belum ada** — perlu dibuat lebih dulu. |

> ⚠️ Hanya **1** file placeholder gambar yang benar-benar ada: `assets/placeholders/tile_iso_64x32.png`. Sisanya placeholder **inline** (`ColorRect`/`Label` di dalam `.tscn`). Jadi kolom "Path" di `ASSETS.md` (mis. `assets/placeholders/npc_ibu.svg`) itu **rencana**, bukan file nyata.

---

## 0b. Struktur folder `scenes/` (reorganisasi 2026-12-03)

Semua scene dipindah ke subfolder per tipe elemen; **nama berkas tidak berubah** (prefix `ui_`/`lvl_`/`env_`/`npc_`/`enemy_`/`boss_` tetap, D-009).

| Folder | Isi |
|---|---|
| `scenes/characters/` | Player & NPC (`player`, `npc_*`) |
| `scenes/enemies/` | Musuh (`enemy_*`, `boss_*`) |
| `scenes/environment/` | Objek dunia (`env_altar`, `env_bush`, `env_level_exit`, `env_palm_oil`, `env_phase_trigger`, `env_soil_patch`, `env_tree_sapling`, `env_interact_dummy`) |
| `scenes/items/` | Objek interaktif/bisa diambil/dipasang (`env_camera_spot`, `env_evidence`) |
| `scenes/hud/` | Overlay in-game (`ui_hud`, `ui_forest_health_bar`, `ui_objectives`, `ui_boss_bar`, `ui_phase_overlay`, `ui_fail_toast`, `ui_interact_prompt`, `ui_tutorial_hint`) |
| `scenes/ui/` | Layar/menu (`ui_main_menu`, `ui_options`, `ui_pause`, `ui_inventory`, `ui_shop`, `ui_dialogue_balloon`, `ui_fact_card`, `ui_end_summary`, `ui_end_screen`) |
| `scenes/levels/` | Level & scene uji (`lvl_*`) |
| `scenes/system/` | Sistem lintas-scene (`audio_cues`, `occluder_fade`, `forest_recovery`, `ritual_circle`) |

Semua referensi sudah disesuaikan: `res://scenes/...` di `.tscn`/`.gd`, `data/levels.json`, `project.godot` (`run/main_scene`), `export_presets.cfg` (`exclude_filter`), dan komentar skrip. Path pada tabel-tabel di bawah memakai lokasi baru.

---

## 1. Aturan wajib saat swap (jangan dilanggar)

1. **Jangan ubah logika/skrip** hanya untuk mengganti gambar (AGENTS §7 langkah 3). Kalau aset butuh perubahan kode, itu **tugas terpisah** dan **wajib tanya user** (lihat §5).
2. **Jangan hapus** node/fungsi yang tidak dibuat untuk swap (AGENTS §4.2). Kalau harus hapus, tanya user.
3. **Jangan hardcode path tekstur di logika.** Pakai slot `@export` atau `data/*.json` (D-008).
4. **Ukuran tile isometrik 64×32** (D-004). Atlas harus kelipatan 64×32.
5. **Jangan ubah `CollisionShape2D`/`CollisionPolygon2D`** saat swap art. Bila sprite lebih besar, sesuaikan **offset visual** saja, bukan collision — kalau perlu ubah collision, tanya user.
6. **Y-sort & pivot:** untuk `Node2D` ber-`y_sort_enabled`, taruh sprite dengan titik kaki (pivot bawah) di `y = 0` node, seperti `ColorRect` placeholder saat ini.
7. **Pixel art:** di tab Import PNG, set **Filter = Nearest** (nonaktifkan `filter`) agar tidak buram saat di-scale. Untuk sprite beranimasi, set juga **Mipmaps = off**.
8. **Setelah swap:** `run_project` scene terkait → `get_debug_output` harus `errors=[]` → update `ASSETS.md` (Status → ✅) → commit `chore(assets): swap <nama> to final`.

---

## 2. Peta cepat: elemen → node → cara ganti

### A. Karakter, NPC, musuh

| Elemen | Scene | Node tempat pasang | Placeholder sekarang | Target final (ASSETS.md) | Mekanisme |
|---|---|---|---|---|---|
| Player Disa | `scenes/characters/player.tscn` | `AnimatedSprite2D` (BARU, lihat §7) **atau** `Sprite` via `texture` | `Placeholder/Body` + `Placeholder/NameLabel` (keduanya `visible=false`) | `assets/final/characters/disa.png` | 1 atau 2 |
| Cahaya / sinar senter | `scenes/characters/player.tscn` | `FlashlightLight/Light` (**PointLight2D**) — properti **Texture** (default `GradientTexture2D` radial); opsional `FlashlightLight/Beam` (Sprite2D) untuk sprite sinar yang terlihat (isi teksturnya) | `GradientTexture2D` radial prosedural (tanpa file) | `assets/final/effects/flashlight_light.png` (tekstur PointLight2D) / `flashlight_beam.png` (`Beam`) | 1 (tanpa kode; tampil otomatis saat senter menyala, mengarah ke arah hadap) |
| NPC Ibu | `scenes/characters/npc_ibu.tscn` | `Body` (ColorRect) + `NameLabel` | ColorRect rose + "IBU" | `assets/final/npc/ibu.png` | 2 |
| Potret dialog | `scenes/ui/ui_dialogue_balloon.tscn` | `%Portrait` (TextureRect) via `@export var portrait` | `%PortraitPlaceholder` (ColorRect) | `assets/final/npc/*.png` | 1 |
| NPC Shop (Rasman) | `scenes/characters/npc_shop.tscn` | `Body` + `NameLabel` | ColorRect biru + "RASMAN" | `assets/final/npc/rasman.png` | 2 |
| NPC warga (level) | `scenes/levels/lvl_village.tscn`, `lvl_2.tscn` (inline) | `Body`/`Label` di dalam scene level | ColorRect + "WARGA" | `assets/final/npc/warga.png` | 2 |
| Musuh patroli | `scenes/enemies/enemy_patrol.tscn` | `Sprite` via `@export var texture` | `Placeholder/Body` + "MUSUH" | `assets/final/enemies/patrol.png` | 1 |
| Penjaga hutan (hantu) | `scenes/enemies/enemy_guardian.tscn` | `Sprite` via `@export var texture` | `Placeholder/Shadow`+`Body`+`NameLabel` | `assets/final/enemies/guardian_*.png` | 1 (per-varian butuh kode, §5) |
| Boss makelar | `scenes/enemies/boss_makelar.tscn` | `Sprite` via `@export var texture` (pos `0,-24`) | `Placeholder/Body` + "MAKELAR" | `assets/final/enemies/boss_makelar.png` | 1 |

### B. Objek environment (`env_*`)

Semua **belum** punya slot `texture` → ganti pakai mekanisme 2 (tambah `Sprite2D`).

| Elemen | Scene | Node | Target final | Catatan |
|---|---|---|---|---|
| Sawit | `scenes/environment/env_palm_oil.tscn` | `Body`, `Label`, `ProgressBar` | `assets/final/env/palm_oil.png` | Pertahankan `ProgressBar` |
| Petak tanah | `scenes/environment/env_soil_patch.tscn` | `Body`, `Label`, `MessageLabel` | `assets/final/env/soil_patch.png` | Pertahankan `MessageLabel` |
| Bibit/pohon muda | `scenes/environment/env_tree_sapling.tscn` | `Body`, `Label` | `assets/final/env/tree_*.png` | 3 jenis → bisa variasikan per-instance |
| Semak | `scenes/environment/env_bush.tscn` | `Body`, `Label` | `assets/final/env/bush.png` | — |
| Altar sesajen | `scenes/environment/env_altar.tscn` | `Body`, `Label`, `RitualProgress`, `MessageLabel` | `assets/final/env/altar.png` | Pertahankan `RitualProgress` |
| Titik kamera | `scenes/items/env_camera_spot.tscn` | `Body`, `Label`, `Toast` | `assets/final/env/camera_spot.png` | Skrip ubah `Body.color` → butuh 2 state sprite (§5) |
| Bukti aparat | `scenes/items/env_evidence.tscn` | `Body`, `Label` | `assets/final/env/evidence.png` | — |
| Pintu/gerbang | `scenes/environment/env_level_exit.tscn` | `Body`, `Label` | `assets/final/env/level*_gate.png` | Dipakai ulang banyak pintu → 1 sprite saja / butuh override per-instance (§5) |
| Trigger fase | `scenes/environment/env_phase_trigger.tscn` | `Body`, `Label` | objek gerbang/pondok | scene uji |

### C. Tileset & latar/ilustrasi level

| Elemen | Scene | Sumber sekarang | Cara ganti |
|---|---|---|---|
| Tileset hutan/tanah | `scenes/levels/lvl_1.tscn`, `lvl_test_iso.tscn`, `lvl_sprint1_demo.tscn` | `TileSetAtlasSource` → `assets/placeholders/tile_iso_64x32.png` | Mekanisme 3: gali sub-resource `TileSetAtlasSource_*`, ganti `texture`. **region tetap 64×32.** |
| Latar Level 1 | `scenes/levels/lvl_1.tscn` | `Background` (ColorRect, `z_index=-2`) | ganti jadi `Sprite2D`/`TextureRect` |
| Latar Level 2 | `scenes/levels/lvl_2.tscn` | `Background`, `PathMain`, `PathTruck`, `DarkZoneGudang`, `DarkZoneTengah` | ColorRect → Sprite2D; **area gelap** sebaiknya tetap overlay/efek, bukan gambar penuh |
| Latar Level 3 | `scenes/levels/lvl_3.tscn` | `Background`, `ArenaFloor` | ColorRect → Sprite2D |
| Latar desa | `scenes/levels/lvl_village.tscn` | `Background` (ColorRect) | ColorRect → Sprite2D |
| Label zona | `lvl_1.tscn` (`ZoneJalan`…), `lvl_2`, `lvl_3` | `Label` teks | ganti jadi penanda/art di gambar latar, lalu hapus label (tanya user) |

### D. UI / HUD / skin

Belum ada `Theme` global. Untuk swap cepat tanpa ubah tata letak, buat **`Theme`** (`res://assets/final/ui/game_theme.tres`) berisi `StyleBoxTexture` untuk `Panel`, `Button`, `ProgressBar.background`, `ProgressBar.fill`, lalu set `theme` di root tiap scene `ui_*`.

| Layar | Scene | Node penting | Target final |
|---|---|---|---|
| HUD stats | `scenes/hud/ui_hud.tscn` | `Panel`, `SanityBar`, `HpBar`, `SanityIcon`(ColorRect)+`HpIcon`, `Hint`, `Toast/Panel` | `assets/final/ui/hud_stats.png`, `hud_icons.png`, `toast.png` |
| Vignette sanity | `scenes/hud/ui_hud.tscn` | `Vignette` (TextureRect, `GradientTexture2D`) | `assets/final/ui/vignette.png` |
| Bar Forest Health | `scenes/hud/ui_forest_health_bar.tscn` | `Panel`, `Bar` | `assets/final/ui/hud_forest_health.png` |
| Panel objektif | `scenes/hud/ui_objectives.tscn` | `Panel`, `Title`, `List` | `assets/final/ui/objectives_panel.png` |
| Bar boss | `scenes/hud/ui_boss_bar.tscn` | `Panel`, `CourageBar` | `assets/final/ui/boss_bar.png` |
| Prompt interaksi | `scenes/hud/ui_interact_prompt.tscn` | `PromptLabel` | ikon tombol (font/ikon) |
| Petunjuk kontekstual | `scenes/hud/ui_tutorial_hint.tscn` | `Panel`, `Label` | `assets/final/ui/tutorial_hint.png` |
| Inventory | `scenes/ui/ui_inventory.tscn` | `Panel`, `Items` (baris runtime) | ikon item (§H) + skin panel |
| Toko | `scenes/ui/ui_shop.tscn` | `Panel`, `Items` | skin panel + ikon item |
| Dialog | `scenes/ui/ui_dialogue_balloon.tscn` | `Balloon/Panel`, `PortraitFrame`, `ContinueButton`, `SkipAllButton` | skin + potret (§A) |
| Menu utama | `scenes/ui/ui_main_menu.tscn` | `Background`(ColorRect), `Center/VBox`, tombol | `assets/final/ui/main_menu.png` |
| Pause | `scenes/ui/ui_pause.tscn` | `Dim`(ColorRect), `Center/Panel/VBox` | `assets/final/ui/pause_menu.png` |
| Opsi | `scenes/ui/ui_options.tscn` (UI runtime) | dibangun `scripts/ui_options.gd` | `assets/final/ui/options_menu.png` |
| Kartu fakta | `scenes/ui/ui_fact_card.tscn` | `Dim`, `Center/Panel` | `assets/final/ui/fact_card.png` |
| Ringkasan run | `scenes/ui/ui_end_summary.tscn` | `Background`, `Center/VBox` | `assets/final/ui/end_summary.png` |
| Layar TAMAT | `scenes/ui/ui_end_screen.tscn` | `Background`, `Center/VBox` | `assets/final/ui/end_screen.png` |
| Toast gagal | `scenes/hud/ui_fail_toast.tscn` | `Panel`, `Label`, `AnimationPlayer` | skin toast |
| Overlay fase | `scenes/hud/ui_phase_overlay.tscn` | `Tint`(ColorRect), `PhaseLabel` | tint dari `balance.json` |
| Ilustrasi prolog | `scenes/levels/lvl_prolog.tscn` | `Background`(ColorRect), `Illustration`(ColorRect) | `assets/final/ui/story_prolog.png` |
| Ilustrasi epilog | `scenes/levels/lvl_epilog.tscn` | `Background`, `Illustration` | `assets/final/ui/story_epilog.png` |
| Kalah boss | `scenes/levels/lvl_boss_defeat.tscn` | `Background`, `Illustration` | `assets/final/ui/story_boss_defeat.png` |

### E. Efek visual (dibuat runtime oleh skrip)

| Elemen | Sumber | Aset final | Catatan |
|---|---|---|---|
| Vignette | `ui_hud.tscn` `Vignette.texture` (`GradientTexture2D`) | `assets/final/ui/vignette.png` | Bisa diganti tanpa kode (hanya `modulate.a` yang diubah skrip) |
| Partikel cabut/tanam | `CPUParticles2D` runtime (`env_palm_oil.gd`, `env_soil_patch.gd`) | `assets/final/env/particles_*.png` | Butuh kode untuk set `texture` (§5) |
| "+10 Hutan" | `Label` runtime | font/animasi final | butuh kode untuk font (§5) |
| Lingkaran hantu ritual | `scenes/system/ritual_circle.tscn` (`Line2D` + `Polygon2D`) | `assets/final/env/ritual_circle.png` | butuh kode (§5) |
| Telegraf boss | `Line2D` runtime (`boss_makelar.gd`) | `assets/final/ui/boss_telegraph.png` | butuh kode (§5) |
| Pemulihan hutan | `scenes/system/forest_recovery.tscn` + `forest_recovery.gd` | `assets/final/env/forest_recovery_*.png` | butuh kode (§5) |
| Occluder fade | `scenes/system/occluder_fade.tscn` | — | logika, tanpa aset |

### F. Audio

| Elemen | Tempat | Cara ganti |
|---|---|---|
| Musik menu / boss | `audio_cue.gd` → `music_stream`, di instance `scenes/system/audio_cues.tscn` (menu utama & `lvl_3`) | Isi lewat Inspector per-instance |
| Ambient per level | `ambient_stream` di tiap instance `audio_cues` (desa, lvl_1–3, epilog) | Isi lewat Inspector |
| 9 SFX sinyal | `audio_cues.tscn` (`palm_pull_stream`, `plant_stream`, `sapling_trampled_stream`, `damage_stream`, `forest_health_stream`, `phase_change_stream`, `objectives_complete_stream`, `ritual_completed_stream`, `boss_defeated_stream`, `guardian_sign_stream`) | Isi lewat Inspector |
| Langkah kaki | `player.gd` → `footstep_sfx` (+ `footstep_bus`) | Isi lewat Inspector, node dibuat runtime |
| SFX tanda hantu (lama) | `enemy_guardian.gd` → `sign_sfx` (`SignSfx`) | Isi lewat Inspector |
| Bus | `default_bus_layout.tres` (Master/Music/SFX/Ambient) | sudah ada |

**Import audio:** set Loop untuk musik/ambient (tab Import → Loop on). Gunakan `.ogg` (musik/ambient) atau `.wav` (SFX pendek).

### G. Ikon item

Ikon **per item** dibaca GLoot dari properti `image` (string path) di `data/items/items.json`; kalau kosong, jatuh ke `@export var item_icon_placeholder` di `ui_inventory.tscn`/`ui_shop.tscn`, lalu `ColorRect` kecil.

```
"bibit": { ..., "image": "res://assets/final/items/bibit.png" }
```

### H. Ikon aplikasi

`icon.svg` di root (dipakai `export_presets.cfg`, `application/icon`). Ganti file dengan nama sama, atau buat PNG dan ubah `application/icon` di preset (tanya user).

---

## 3. Cara pakai godot-mcp untuk swap

1. `launch_editor` — buka editor untuk inspeksi/drag-drop (paling aman untuk mekanisme 2 & skin UI).
2. `add_node` — tambah `Sprite2D`/`TextureRect` ke scene.
3. `load_sprite` — isi tekstur ke node `Sprite2D` yang sudah ada.
4. `save_scene` — simpan (`save-as` untuk varian).
5. `run_project` (scene tertentu) + `get_debug_output` — verifikasi `errors=[]`.
6. `stop_project` setelah selesai.

> Untuk swap **mekanisme 1** (slot `@export`), paling praktis pakai editor (Inspector) atau mengisi nilai di `.tscn`. MCP `load_sprite` hanya bekerja bila node `Sprite2D` sudah ada.

---

## 4. Contoh langkah lengkap

### Contoh 1 — NPC Ibu (`ColorRect` → `Sprite2D`)
1. Buka `scenes/characters/npc_ibu.tscn`.
2. Pilih node `Body` (ColorRect). Biarkan dulu (jangan hapus).
3. Tambah `Sprite2D` sebagai anak root `Ibu`, beri nama `Sprite`.
4. Set `Sprite.texture = assets/final/npc/ibu.png`.
5. Atur `Sprite.position` supaya titik kaki di `y = 0` (samakan dengan `Body` `offset_bottom = 0`). Sesuaikan `Sprite.scale` bila perlu.
6. Sembunyikan `Body` (`visible = false`). Boleh juga hapus `Label` "IBU" bila nama sudah ada di potret/nama dialog — **tanya user** sebelum hapus.
7. `run_project` scene desa, cek `get_debug_output`, simpan, update `ASSETS.md`.

### Contoh 2 — Musuh patroli (mekanisme 1)
1. Buka `scenes/enemies/enemy_patrol.tscn`.
2. Pilih root `EnemyPatrol` → Inspector → properti **Texture**.
3. Isi `assets/final/enemies/patrol.png`. Skrip otomatis menyembunyikan `Placeholder` dan menampilkan `Sprite` (`_update_visual()`).
4. Karena sprite default ada di `(0,0)`, geser `Sprite.position` agar kaki di `y = 0`.
5. Verifikasi. **Tidak ada kode yang diubah.**

### Contoh 3 — Ambient Level 1
1. Buka `scenes/levels/lvl_1.tscn`, pilih node `AudioCues`.
2. Inspector → `Ambient Stream` → isi `assets/final/audio/ambient/hutan_malam.ogg` (pastikan file sudah di-import dengan Loop on).
3. (Opsional) `Music Stream` untuk trek eksplorasi bila diinginkan.
4. Jalankan `lvl_1` → log `[AudioCue] ambient scene kosong` harus hilang.

### Contoh 4 — Ikon item "bibit"
1. Taruh `assets/final/items/bibit.png`.
2. Edit `data/items/items.json`: `"image": "res://assets/final/items/bibit.png"`.
3. Jalankan scene dengan inventory → ikon muncul menggantikan `ColorRect`.

---

## 5. Swap yang BUTUH perubahan kode (tanya user dulu)

Ini di luar "ganti gambar" murni. Jangan dikerjakan tanpa persetujuan (AGENTS §4.3):

- **Penjaga hutan per-varian** (`kuntilanak`/`genderuwo`/`pocong`): `enemy_guardian.tscn` hanya punya satu slot `texture`; memilih tekstur per-varian butuh kode di `guardian_spawner.gd`/`enemy_guardian.gd` (idealnya path tekstur di `data/guardians.json`).
- **Titik kamera 2-state**: `env_camera_spot.gd` mengubah `Body.color` + `Label.text`; sprite "belum/sudah terpasang" butuh mengganti logika ke `Sprite2D`/frame.
- **Pintu/gerbang berbeda-beda**: `env_level_exit.tscn` dipakai ulang oleh banyak pintu; gambar berbeda per pintu butuh penambahan slot `texture` + `@export` per-instance.
- **Potret per-NPC**: `ui_dialogue_balloon.tscn` hanya punya satu `@export var portrait`. Banyak karakter → duplikat balon per NPC (set `balloon_scene` di `npc_dialog.gd`) atau kode pemilih potret.
- **Animasi Player jalan/jongkok**: `player.gd` **tidak** menggerakkan `AnimatedSprite2D` (tidak ada `play()`/ganti animasi). Hanya animasi `idle_down` yang berjalan. Animasi gerak butuh kode.
- **Partikel, ritual circle, telegraf boss, "+N Hutan"**: semua dibuat runtime tanpa tekstur; butuh kode untuk memasang `texture`/font.
- **Tema UI global**: belum ada `Theme`; membuatnya aman untuk aset, tapi mengubah default kontrol — konfirmasi dulu.

---

## 6. Verifikasi & commit (setelah tiap swap)

1. `run_project` scene yang memuat elemen (mis. `lvl_1`, `lvl_village`, `ui_main_menu`).
2. `get_debug_output` → **tidak ada parse/runtime error** (`errors=[]`). Warning boleh, dicatat.
3. Tampilan diperiksa manual (Y-sort, ukuran, posisi kaki, tidak menutupi UI).
4. `ASSETS.md`: baris terkait → Status ✅ (dan catatan singkat bila perlu).
5. Commit: `chore(assets): swap <nama> to final`.
6. `stop_project`.

Catatan: untuk **semua aset sekaligus** di satu sprint, ikuti aturan branch AGENTS §3 (`feat/<scope>`), jangan push ke `main`.

---

## 7. ⚠️ Status kerja yang belum di-commit (per 2026-12-03)

Saat dokumen ini ditulis, `git status` menunjukkan perubahan **milik user** yang belum di-commit — **jangan ditimpa**:

- `scenes/characters/player.tscn` — sudah ditambah `AnimatedSprite2D` (`assets/Disa/Idle.png`, `AtlasTexture` region `(14,0,380,495)`, `scale 0.075`, `position (0,-17.115)`), `Sprite` & `Placeholder/*` disembunyikan, `Camera2D.zoom = 5.465`, collision body `(10,11)`.
- `project.godot` — `window/stretch/aspect="keep"` dihapus.
- `assets/Disa/` — 5 PNG: `Idle.png`, `Movements.png`, `Idle-Flashlight.png`, `Movements-flashlight.png`, `Dialog-Portrait.png`.

Arti untuk swap berikutnya:
- Pola yang dipakai user = **`AnimatedSprite2D`** (bukan `texture`). Ini sah, tapi: (a) perhatikan `CollisionShape2D`/`Camera2D.zoom` — itu **gameplay**, bukan sekadar art, jadi perubahan zoom/collision sebaiknya dipisah dari commit aset; (b) animasi jalan/jongkok belum di-drive `player.gd` (§5).
- `assets/Disa/Dialog-Portrait.png` cocok untuk slot `portrait` balon dialog (`ui_dialogue_balloon.tscn`), tapi lihat keterbatasan potret per-NPC (§5).
- Folder target resmi tetap `assets/final/characters/` (ASSETS.md). Pindahkan aset Disa ke sana saat rapi (atau sepakati folder baru dengan user).

---

## 8. Referensi
- `AGENTS.md` §7 — prosedur "How to Swap Assets" (resmi).
- `ASSETS.md` — daftar baris placeholder + target final + status.
- `DECISIONS.md` D-004 (tile 64×32), D-008 (placeholder `@export var texture`), D-009 (prefix).
- `docs/GDD.md` §11 — daftar aset minimal.

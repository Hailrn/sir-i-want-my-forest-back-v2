# ASSETS.md — Placeholder → Aset Final

Status: ⬜ placeholder · 🚧 final dalam proses · ✅ sudah di-swap. **Cara swap untuk developer (manusia): `docs/ASSET_SWAP_GUIDE.md`** (langkah demi langkah, ramah pemula Godot). Versi singkat untuk asisten AI: AGENTS.md §7. Referensi daftar aset: GDD §11.

| Placeholder | Target Final | Path | Status |
|---|---|---|---|
| Label hello (ColorRect latar + Label teks) di `scenes/levels/lvl_hello.tscn` | — (scene uji Sprint 0, tak perlu aset final) | inline di `scenes/levels/lvl_hello.tscn` | ⬜ |
| Player Disa (ColorRect + Label "DISA") | Sprite Disa idle/jalan/sprint + animasi bekerja, 8 arah, dengan/tanpa senter (32 animasi + 1 "working") | `assets/Disa/Idle.png`, `Movements.png`, `Idle-Flashlight.png`, `Movements-flashlight.png`, `Working.png` (+ `Dialog-Portrait.png`, varian `*-fixed`) | ✅ |
| Potret dialog Disa (ekspresi per baris) | Potret ekspresi: flat/happy/angry/confused | `assets/Disa/portrait_flat.png`, `portrait_happy.png`, `portrait_angy.png`, `portrait_confuse.png` → peta `data/portraits.tres` | ✅ |
| NPC Ibu | Sprite + potret dialog Ibu | `assets/Ibu/StepMom.png` (idle 8 arah) + `assets/Ibu/Idle-front-animated.png` (idle depan 2 frame) + `assets/Ibu/Portrait.png` (potret dialog 4 ekspresi) → final `assets/final/npc/ibu.png` | ⬜ |
| NPC Penyedia/Shop (Pak/Bu Rasman) | Sprite + potret | `assets/placeholders/npc_shop.svg` → `assets/final/npc/rasman.png` | ⬜ |
| Musuh patroli (penjaga) | Sprite 8 arah | `assets/Penjaga/Move-idle.png` (8 arah, via `AnimatedSprite2D` di `enemy_patrol.tscn`) | ✅ |
| Penjaga hutan (varian hantu) | Sprite 8 arah + portrait | Kuntilanak: `assets/NPC/kunti/Move-idle.png` (8 arah, `kuntilanak_frames.tres`) + `assets/NPC/kunti/Portrait.png` (4 ekspresi); varian lain (genderuwo/pocong) masih `ColorRect` placeholder → `assets/final/enemies/guardian_*.png` | ✅ |
| Foto jumpscare hantu layar penuh (`JumpscareLayer/Jumpscare` di `scenes/hud/ui_hud.tscn`, `@export jumpscare_texture`) | Foto jumpscare final (wajah hantu, layar penuh) | `assets/NPC/kunti/Portrait.png` (ekspresi marah, `AtlasTexture` 768×512) → `assets/final/enemies/jumpscare.png` | ✅ |
| Boss makelar | Sprite boss | `assets/NPC/boss/Idle-down.png` (2048×2048, di-trim `AtlasTexture` 1702×1881) via `@export texture` di `scenes/enemies/boss_makelar.tscn` | ✅ |
| Tileset hutan/tanah | Tileset isometrik | `assets/placeholders/tile_iso_64x32.png` → `assets/final/tiles/forest_tileset.png` | ⬜ |
| Tileset sawit | Tileset/objek sawit | `assets/placeholders/env_palm_oil.svg` → `assets/final/env/palm_oil.png` | ⬜ |
| Pohon asli (3 jenis) | Sprite pohon | `assets/placeholders/env_tree_*.svg` → `assets/final/env/tree_*.png` | ⬜ |
| Semak | Sprite semak | `assets/placeholders/env_bush.svg` → `assets/final/env/bush.png` | ⬜ |
| Petak tanah bekas sawit (soil patch) | Sprite tanah gundul/bekas tebang | `assets/Environments/TanahKosong.png` | ✅ |
| Bar Forest Health (HUD) | Skin HUD final | `assets/HUD/status-bar/forest-health-bar-empty.png` + `forest-health-progress.png` | ✅ |
| Bar Sanity & HP (HUD) | Skin HUD final | `assets/HUD/status-bar/mental-bar-empty.png` / `mental-progress.png`, `HP-bar-empty.png` / `HP-progress.png` | ✅ |
| Bar Kelaparan & Stamina (HUD, dibangun runtime di `scripts/ui_hud.gd` sebagai `TextureProgressBar`) | Skin HUD final | `assets/HUD/status-bar/hunger-{bar-empty,progress}.png`, `stamina-{bar-empty,progress}.png` | ✅ |
| Label indikator Halusinasi (HUD, dibangun runtime di `scripts/ui_hud.gd`, teks placeholder) | Ikon/skin HUD final | runtime `scripts/ui_hud.gd` → `assets/final/ui/hud_hallucination.png` | ⬜ |
| Altar sesajen | Sprite altar | `assets/placeholders/env_altar.svg` → `assets/final/env/altar.png` | ⬜ |
| Ikon item (bibit, obat, perbekalan, baterai, senter, sesajen, tablet) | Ikon final | `assets/items/{MEDKIT,MAKANAN,SAJEN,Flashlight,Baterai,TABLET}.png` + `assets/items/bibit_icon.tres` | ✅ |
| Ikon item sesajen ultra pro max | Ikon final | `assets/items/SESAJEN_ULTRA_PRO_MAX.png` (aset user, `image` di `data/items/items.json`) | ✅ |
| Altar sesajen Level 3 (`SesajenRamSite`) | Sprite altar | `ColorRect` + `Label` "ALTAR" inline di `scenes/levels/lvl_3.tscn` → `assets/final/env/altar.png` | ⬜ |
| UI: HUD, dialog, shop, menu | Skin UI final | `assets/placeholders/ui_*` → `assets/final/ui/*` | ⬜ |
| Menu Opsi/settings (panel kayu, tombol, tab, slider, toggle, dropdown, scrollbar) | Skin UI settings final | `assets/HUD/settings_hud/*` → tema `data/themes/settings_theme.tres` | ✅ |
| Ilustrasi cerita (2–3) & scene kalah boss | Ilustrasi | `assets/placeholders/story_*.svg` → `assets/final/ui/story_*.png` | ⬜ |
| SFX langkah, cabut/tanam, UI, hantu, jumpscare | SFX final | `assets/placeholders/audio/` → `assets/final/audio/sfx/` | ⬜ |
| Ambient hutan malam | Audio loop | `assets/placeholders/audio/` → `assets/final/audio/ambient/` | ⬜ |
| Musik: menu/prolog, stage level, boss makelar | 3 trek (aset user) | `assets/bgm/BGM_JAZZ_HORROR.wav` (menu utama + cutscene prolog), `BGM_STAGE.wav` (L1–L3 + koridor `lvl_pre_l1`), `BGM_BOSS.wav` (boss L3) — semua loop | ✅ |

| Titik pasang kamera (Sprite2D `assets/items/Kamera.png`, modulasi hijau + "Terpasang" + toast setelah dipakai) | Sprite kamera pengintai (+ sprite kamera terpasang) | `assets/items/Kamera.png` | ✅ |
| Titik bukti (Sprite2D `assets/items/Bukti Berita.png`) | Sprite barang bukti | `assets/items/Bukti Berita.png` | ✅ |
| Cahaya sinar senter (`Player/FlashlightLight/Light`: PointLight2D, tekstur = gradient radial; `Beam` = sprite sinar opsional) | Tekstur cahaya senter (mask radial) | `scenes/characters/player.tscn` → `assets/final/effects/flashlight_light.png` | ⬜ |
| Panel UI objektif (`ui_objectives.tscn`, latar `TextureRect` task-board) | Skin HUD objektif final | `assets/HUD/task-board.png` | ✅ |
| NPC desa Level 1 (Misi/Upah, ColorRect + Label "WARGA") | Sprite + potret NPC warga | inline di `scenes/levels/lvl_village.tscn` → `assets/final/npc/warga.png` | ⬜ |
| Gerbang area Level 2 di desa (`Level2Door`, Polygon2D zona + papan "HUTAN → LEVEL 2") | Sprite gerbang/pintu | `scenes/environment/env_level_gate.tscn` → `assets/final/env/level2_gate.png` | ⬜ |
| Gerbang area Level 1 di desa (`DepartDoor`, Polygon2D zona + papan "HUTAN → LEVEL 1") | Sprite gerbang/pintu | `scenes/environment/env_level_gate.tscn` → `assets/final/env/level1_gate.png` | ⬜ |
| Zona Level 1 (Label teks: jalan/hutan/sawit/semak) | Environment art + penanda zona | inline di `scenes/levels/lvl_1.tscn` → `assets/final/env/lvl1_zones.png` | ⬜ |
| Zona Level 2 (Label teks: jalan masuk/area gelap/gudang/truk/sawit) | Environment art + penanda zona | inline di `scenes/levels/lvl_2.tscn` → `assets/final/env/lvl2_zones.png` | ⬜ |
| Area gelap Level 2 (overlay `ColorRect` alfa 0.5–0.55) | Efek visibilitas/senter final | inline di `scenes/levels/lvl_2.tscn` → `assets/final/env/lvl2_dark.png` | ⬜ |
| Pintu Level 3 (`Level3Door`, ColorRect + Label "PINTU L3") | Sprite gerbang/pintu | inline di `scenes/levels/lvl_2.tscn` → `assets/final/env/level3_gate.png` | ⬜ |
| NPC briefing Level 2 (ColorRect + Label "WARGA") | Sprite + potret NPC warga | inline di `scenes/levels/lvl_2.tscn` → `assets/final/npc/warga.png` | ⬜ |
| Arena Level 3 (Label zona + ColorRect penghalang) | Environment art + penanda zona | inline di `scenes/levels/lvl_3.tscn` → `assets/final/env/lvl3_zones.png` | ⬜ |
| Gerbang area Level 3 di desa (`Level3Door` desa, Polygon2D zona + papan "JALAN → LEVEL 3") | Sprite gerbang/pintu | `scenes/environment/env_level_gate.tscn` → `assets/final/env/level3_gate.png` | ⬜ |
| Bar keberanian boss (`scenes/hud/ui_boss_bar.tscn`) | Skin HUD boss | inline di `scenes/hud/ui_boss_bar.tscn` → `assets/final/ui/boss_bar.png` | ⬜ |
| Menu utama (`scenes/ui/ui_main_menu.tscn` — latar cutscene prolog di `SubViewport` + HUD `CanvasLayer` dengan `TextureRect` gradient bayangan + 5 `TextureButton`) | Skin menu + ilustrasi latar | inline di `scenes/ui/ui_main_menu.tscn` → `assets/final/ui/main_menu.png` | ⬜ |
| Menu pause (`scenes/ui/ui_pause.tscn`, latar `TextureRect` + `TextureButton` menu utama) | Skin pause final | `assets/HUD/Pause-Menu-Board.png`, `assets/HUD/Button-{Lanjutkan,opsi,Load,Keluar}*.png`, `assets/HUD/lanjutkan-popup/lanjutkan-popup-btn.png` (tombol "Simpan" — belum ada aset khusus) | ✅ |
| Menu simpan/muat (`scenes/ui/ui_save_menu.tscn`, latar `TextureRect` load-save-board; daftar slot dibangun runtime) | Skin panel simpan/muat | `assets/HUD/load-save-board.png` | ✅ |
| Popup input nama (`scenes/ui/ui_name_input.tscn`, latar `TextureRect` siapa-namamu-board) | Skin popup nama | `assets/HUD/siapa-namamu-board.png` | ✅ |
| Cutscene prolog isometrik (`scenes/levels/lvl_prolog.tscn`: `TileMapLayer` rumput + jalan/terminal/rumah/pohon `Polygon2D`; bus `AnimatedSprite2D` dari `assets/bus/`; `player.tscn`, `npc_ibu.tscn`) | Latar isometrik final + terminal/rumah + sprite masuk Disa & Ibu | inline di `scenes/levels/lvl_prolog.tscn` → `assets/final/ui/story_prolog.png` (+ aset env final) | ⬜ |
| Overlay asap/kabut prolog (`scenes/environment/env_fog_overlay.tscn`, `ColorRect` + shader fbm inline, `CanvasLayer` layer 1) | Layer kabut/asap final (mis. `AnimatedSprite2D`/tekstur asap) | inline di `scenes/environment/env_fog_overlay.tscn` → `assets/final/env/fog_overlay.png` | ⬜ |
| Ilustrasi epilog (`scenes/levels/lvl_epilog.tscn`, ColorRect + Label) | Ilustrasi cerita epilog/pemulihan hutan | inline di `scenes/levels/lvl_epilog.tscn` → `assets/final/ui/story_epilog.png` | ⬜ |
| Kartu fakta karhutla (`scenes/ui/ui_fact_card.tscn`, Panel + Label) | Skin kartu fakta | inline di `scenes/ui/ui_fact_card.tscn` → `assets/final/ui/fact_card.png` | ⬜ |
| Layar akhir "TAMAT" (`scenes/ui/ui_end_screen.tscn`, latar tamat-board + `TextureButton` kembali) | Skin layar akhir | `assets/HUD/tamat-board.png`, `assets/HUD/kembali-ke-menu-btn*.png` | ✅ |
| Scene kalah boss (`scenes/levels/lvl_boss_defeat.tscn`, ColorRect + Label) | Ilustrasi oknum menang | inline di `scenes/levels/lvl_boss_defeat.tscn` → `assets/final/ui/story_boss_defeat.png` | ⬜ |
| Ikon export (`icon.svg` root, dipakai `export_presets.cfg`) | Ikon aplikasi final (pohon/hutan) | `icon.svg` (placeholder Prompt 17) | ⬜ |
| Petunjuk kontekstual (`scenes/hud/ui_tutorial_hint.tscn`: Panel + Label) | Skin panel petunjuk + ikon tombol | inline `scenes/hud/ui_tutorial_hint.tscn` → `assets/final/ui/tutorial_hint.png` | ⬜ |
| Indikator deteksi patroli (Label `?`/`!` + bar kecil di `enemy_patrol.tscn`) | Ikon mata/tanda seru final | inline `scenes/enemies/enemy_patrol.tscn` → `assets/final/ui/detection_icons.png` | ⬜ |
| Ikon label HUD Mental/HP (ColorRect + huruf "M"/"+") | Ikon mental & HP final | inline `scenes/hud/ui_hud.tscn` → `assets/final/ui/hud_icons.png` | ⬜ |
| Panah penunjuk objektif (Label ">" runtime di `objective_hint.gd`) | Ikon panah/screen marker | runtime `scripts/objective_hint.gd` → `assets/final/ui/objective_arrow.png` | ⬜ |
| Vignette sanity (`GradientTexture2D` radial di `ui_hud.tscn`) | Vignette + efek bisikan final | inline `scenes/hud/ui_hud.tscn` → `assets/final/ui/vignette.png` | ⬜ |
| Partikel cabut/tanam (`CPUParticles2D` runtime) | Partikel final (tanah/daun) | runtime `scripts/env_palm_oil.gd`, `scripts/env_soil_patch.gd` → `assets/final/env/particles_*.png` | ⬜ |
| Teks melayang "+10 Hutan" (`Label` runtime) | Font/animasi final | runtime `scripts/env_soil_patch.gd` | ⬜ |
| Toast objektif (Panel + Label di `ui_hud.tscn`) | Skin toast final | inline `scenes/hud/ui_hud.tscn` → `assets/final/ui/toast.png` | ⬜ |
| Objek memudar saat Disa di belakang (`scenes/system/occluder_fade.tscn`) | — (logika tanpa aset) | `scenes/system/occluder_fade.tscn` | ⬜ |
| Menu opsi/aksesibilitas (`scenes/ui/ui_options.tscn`, UI runtime: TabContainer + slider/toggle) | Skin menu opsi + ikon aksesibilitas | runtime `scripts/ui_options.gd` → `assets/final/ui/options_menu.png` | ⬜ |
| Slot audio `scenes/system/audio_cues.tscn` (music menu/boss, ambient per level, 10 slot SFX) | Musik menu/boss, ambient 3 level + desa, SFX cabut/tanam/langkah/luka/fase/tujuan/ritual/boss/tanda hantu | `assets/placeholders/audio/` → `assets/final/audio/{music,ambient,sfx}/` | ⬜ |
| Keterangan suara penjaga hutan (`audio_cue.gd`: Label teks arah + denyut tepi layar `ColorRect`) | Ikon arah suara + efek tepi final | runtime `scripts/audio_cue.gd` → `assets/final/ui/sound_caption.png` | ⬜ |
| Lingkaran hantu ritual (`scenes/system/ritual_circle.tscn`: `Line2D` cincin + `Polygon2D` isi) | Efek lingkaran sihir/hantu final (animasi) | runtime `scripts/ritual_circle.gd` → `assets/final/env/ritual_circle.png` | ⬜ |
| Pemulihan hutan (`scenes/system/forest_recovery.tscn`: tint tanah + `CPUParticles2D`) | Partikel daun/benih + tekstur tanah pulih per ambang | runtime `scripts/forest_recovery.gd` → `assets/final/env/forest_recovery_*.png` | ⬜ |
| Telegraf serangan boss (`Line2D` cincin runtime di `boss_makelar.gd`) | Efek telegraf serangan final | runtime `scripts/boss_makelar.gd` → `assets/final/ui/boss_telegraph.png` | ⬜ |
| Ringkasan run (`scenes/ui/ui_end_summary.tscn`, latar `TextureRect` journey-summary-board) | Skin layar ringkasan + ikon statistik | `assets/HUD/journey-summary-board.png` | ✅ |
| Varian teks epilog A/B/C (`data/dialog/epilog_{a,b,c}.dialogue`) | Teks epilog final (3 tingkat pemulihan) | `data/dialog/` (Game Research) | ⬜ |
| Rumah desa (9 varian) `scenes/environment/env_house.tscn` | Sprite rumah isometrik final (9 varian) | `assets/buildings/Variant_Rumah.png` (lembar 3×3), `assets/buildings/Rumah_1.png` (tunggal) | ✅ |
| Halte bus desa `scenes/environment/env_bus_station.tscn` | Sprite halte/terminal final | `assets/buildings/bus_station.png` | ✅ |
| Props desa: tong `env_barrel.tscn`, peti `env_crate.tscn` | Sprite props final | `assets/buildings/barrel.png` (tong region `3,2,60,94`; peti region `80,31,67,82`) | ✅ |
| Props desa: api unggun `env_campfire.tscn`, kursi `env_chair.tscn`, pagar `env_fence_1/2.tscn`, jerami `env_hay.tscn`, lampu `env_lamp.tscn`, kotak surat `env_mailbox.tscn`, orang-orangan `env_scarecrow.tscn` | Sprite props final | `assets/buildings/{campfire,chair,fence1,fence2,hay,lamp,mailbox,scarecrow}.png` | ✅ |
| Pohon statis 5 varian `scenes/environment/env_tree.tscn` (`variant` 0–4, tanpa animasi) | Sprite pohon final (menggantikan baris "Pohon asli (3 jenis)") | `assets/Plants/Pohon.png` (5 sel 138×213) | ✅ |
| Semak bersembunyi `scenes/environment/env_bush.tscn` (2 varian: polos + berbuah via `variant`) | Sprite semak final (menggantikan baris "Semak") | `assets/Environments/bush2.png` (polos), `bush1.png` (berbuah) | ✅ |
| Panel Inventory (`scenes/ui/ui_inventory.tscn`, latar `TextureRect` Inventory-Board + grid kotak item runtime) | Skin inventory final | `assets/HUD/inventory/Inventory-Board.png`, `Item-Box-Inventory.png`, `Selected-Item-Box-Inventory.png` | ✅ |
| Kotak slot hotbar & grid inventory (runtime di `scripts/ui_hud.gd`/`ui_inventory.gd`, `StyleBoxTexture`/`TextureRect` 104×104) | Bingkai slot normal & terpilih | `assets/HUD/inventory/Item-Box-Inventory.png`, `assets/HUD/inventory/Selected-Item-Box-Inventory.png` | ✅ |
| Popup konfirmasi (`scenes/ui/ui_confirm_popup.tscn`: latar `lanjutkan-popup-outter-box.png` + panel `lanjutkan-popup-inner-box.png` + **kedua** tombol banner `lanjutkan-popup-btn.png`) | Panel popup konfirmasi | `assets/HUD/lanjutkan-popup/…` | ✅ |
| Sprite bibit/pohon muda (`scenes/environment/env_tree_sapling.tscn`) & pagar (`env_fence_1/2.tscn`) | Sprite final | `assets/Plants/Bibit_Tanaman_Normal.png`; `assets/buildings/Fence1(manual).png`, `Fence2(manual).png` | ✅ |

## Catatan Prompt 17
- **Ikon export** `icon.svg` di root dibuat sebagai **placeholder** (SVG 128×128: pohon + tanah + siluet) untuk `export_presets.cfg` (`application/icon="res://icon.svg"`, `modify_resources=true`). Ikon final menyusul dengan nama berkas sama; tidak perlu mengubah preset.
- **`export_presets.cfg`** memakai `embed_pck=true` sehingga hasil build berupa satu berkas per platform. `builds/` di-.gitignore.
- **BUG-012 fix**: node `Level3Door` di `scenes/levels/lvl_2.tscn` kini instance `env_level_exit.tscn` (tampilan memakai `Body`/`Label`/`CollisionShape2D` bawaan scene itu, bukan placeholder inline lama). Tidak ada aset gambar baru.
- Tidak ada berkas gambar/audio baru selain `icon.svg`.

> Agent: tambah baris baru di sini setiap membuat placeholder baru.

## Catatan Prompt 20
- **Bus audio** `default_bus_layout.tres` dibuat: Master (bawaan), **Music**, **SFX**, **Ambient** (semua `send = Master`). Semua `AudioStreamPlayer` baru memakai bus ini.
- **`scenes/system/audio_cues.tscn`** dipasang sebagai anak di `ui_main_menu`, `lvl_village`, `lvl_1`, `lvl_2`, `lvl_3`, `lvl_epilog`. Slot `music_stream`/`ambient_stream` + 10 slot SFX masih **kosong** (no-op + log sekali) sampai ilustrator/komposer mengisi `assets/final/audio/`.
- **Menu opsi** `scenes/ui/ui_options.tscn`: UI dibangun runtime (TabContainer: Audio, Tampilan, Aksesibilitas, Dialog, Kontrol); tanpa berkas gambar. Tab Kontrol membaca `InputMap`.
- **Keterangan suara hantu**: Label (teks arah, `[PLACEHOLDER — Game Research]`) + 4 `ColorRect` tepi layar tipis yang berdenyut; dibuat runtime oleh `scripts/audio_cue.gd`.
- **Langkah kaki**: `AudioStreamPlayer` dibuat runtime di `player.gd` (tanpa node baru di `player.tscn`); slot SFX = `@export var footstep_sfx` (kosong = tanpa suara).
- **Slot SFX penjaga hutan lama** (`enemy_guardian.sign_sfx`) tetap ada; cue baru memakai `SignalBus.guardian_sign`. Isi salah satu (atau keduanya) saat audio final tersedia — hindari dua SFX berbunyi bersamaan.
- Tidak ada berkas gambar/audio baru di Prompt 20 (audio sintetis opsional tidak dikerjakan karena timebox).

## Catatan Prompt 19
- **Petunjuk kontekstual** `scenes/hud/ui_tutorial_hint.tscn` (CanvasLayer layer 20, Panel + Label). Semua teks dari `data/tutorial.json` dan bertanda `[PLACEHOLDER — Game Research]`; Game Research menulis isi final (termasuk `whisper`).
- **Indikator deteksi** `scenes/enemies/enemy_patrol.tscn`: Label `?` (26 px, kuning) dan `!` (30 px, oranye) + `ProgressBar` kecil; dibedakan lewat bentuk/teks, bukan warna saja. Angka ambang di `balance.json` §`stealth`.
- **Ikon HUD Mental/HP** memakai `ColorRect` + `Label` ("M"/"+") di `scenes/hud/ui_hud.tscn` (placeholder policy AGENTS §2).
- **Panah objektif** dibuat runtime oleh `scripts/objective_hint.gd` (Label ">" diputar); tanpa berkas gambar.
- **Vignette sanity** memakai `GradientTexture2D` (FILL_RADIAL) pada `TextureRect` di `scenes/hud/ui_hud.tscn`; bisikan memakai Label (teks dari `data/tutorial.json`).
- **Partikel** cabut/tanam memakai `CPUParticles2D` tanpa tekstur (kotak warna), dibuat runtime; teks melayang "+10 Hutan" memakai Label runtime.
- **Toast objektif** memakai Panel + Label di `scenes/hud/ui_hud.tscn`; teks = label objektif (sudah placeholder) + " — selesai".
- **Flash damage** memakai `ColorRect` full-screen di `scenes/hud/ui_hud.tscn` (alpha dari `balance.json` §`feedback`).
- **Okulasi** `scenes/system/occluder_fade.tscn` (Area2D, grup `occluders`) tidak punya aset visual sendiri; ia memudarkan objek induk.
- Tidak ada berkas gambar/audio baru di Prompt 19.

## Catatan Prompt 01
- **Tile placeholder** `assets/placeholders/tile_iso_64x32.png` sudah dibuat (atlas 128×32 berisi 2 tile isometrik 64×32: tanah + rumput) dan dipakai di `scenes/levels/lvl_test_iso.tscn` → melengkapi baris "Tileset hutan/tanah" di atas.
- **Placeholder Player Disa** (ColorRect + Label "DISA") berada **inline** di `scenes/characters/player.tscn`, ditambah slot `@export var texture: Texture2D` pada `scripts/player.gd`. Sengaja tanpa berkas gambar (AGENTS.md §2), jadi belum butuh baris aset baru.
- **Pohon uji** (`Tree1`–`Tree3` di `scenes/levels/lvl_test_iso.tscn`) hanya ColorRect untuk menguji Y-sort, bukan aset final.

## Catatan Prompt 02
- **Dummy interaksi** `scenes/environment/env_interact_dummy.tscn` (ColorRect kuning + Area2D) hanya untuk uji sistem interaksi, bukan aset final.
- **Prompt UI** `scenes/hud/ui_interact_prompt.tscn` (CanvasLayer + Label) memakai teks placeholder `[PLACEHOLDER — Game Research]` sampai Game Research menulis isi final; format tampil `[E] <prompt_text>`.

## Catatan Prompt 03
- **Balon dialog** `scenes/ui/ui_dialogue_balloon.tscn` (panel + potret + nama + teks + tombol "Lanjut ▸" + menu pilihan) memakai gaya placeholder di dalam scene; melengkapi baris "UI: HUD, dialog, shop, menu" di atas (target final `assets/final/ui/`).
- **Potret Ibu**: slot `@export var portrait: Texture2D` pada `scripts/ui_dialogue_balloon.gd`; saat kosong tampil placeholder `ColorRect` + `Label` "IBU" (tanpa berkas gambar, AGENTS.md §2). Target final `assets/final/npc/ibu.png` (baris "NPC Ibu" di atas).
- **Placeholder NPC Ibu** (`ColorRect` rose + `Label` "IBU") berada **inline** di `scenes/characters/npc_ibu.tscn`; sprite final menyusul sesuai baris "NPC Ibu".
- Teks dialog di `data/dialog/prolog.dialogue` masih bertanda `[PLACEHOLDER — Game Research]`; isi final ditulis tim Game Research.

## Catatan Prompt 04
- **Pintu level** `scenes/environment/env_level_exit.tscn` (Area2D + ColorRect biru + Label "PINTU"); prompt memakai teks `[PLACEHOLDER — Game Research]`. Target final gate/pintu di `assets/final/env/` menyusul.
- **Overlay fade** dibuat runtime (`ColorRect`) di dalam `CanvasLayer` autoload `SceneManager` — tanpa berkas gambar; melengkapi baris "UI: HUD, dialog, shop, menu".
- **Scene uji** `scenes/levels/lvl_test_a.tscn`/`lvl_test_b.tscn` (ColorRect latar + Label "LEVEL A/B") hanya untuk uji transisi A↔B, bukan aset final (sama seperti `lvl_hello`/`lvl_test_iso`).

## Catatan Prompt 05
- **Trigger fase** `scenes/environment/env_phase_trigger.tscn` (Area2D + ColorRect cokelat + Label "FASE") hanya untuk uji perpindahan fase, bukan aset final. Target final: objek interaksi (gerbang/pondok) di `assets/final/env/` menyusul.
- **Overlay fase** `scenes/hud/ui_phase_overlay.tscn` (`CanvasLayer` + `ColorRect` tint + `Label` nama fase) memakai warna dari `data/balance.json` bagian `phase_tint`; tanpa berkas gambar. Melengkapi baris "UI: HUD, dialog, shop, menu".
- Teks pada `data/dialog/phase_choice.dialogue` masih bertanda `[PLACEHOLDER — Game Research]`; isi final ditulis tim Game Research.
- Label fase ("SIANG/MALAM/PAGI") memakai font default; skin UI final menyusul.

## Catatan Prompt 06
- **Sawit** `scenes/environment/env_palm_oil.tscn` (Area2D + `ColorRect` cokelat + `Label` "SAWIT" + `ProgressBar` kecil) memakai placeholder inline; target final melengkapi baris "Tileset sawit" (`assets/final/env/palm_oil.png`). `Label` "SAWIT"/`prompt_text` masih `[PLACEHOLDER — Game Research]`.
- **Petak tanah** `scenes/environment/env_soil_patch.tscn` (Area2D + `ColorRect` cokelat tua + `Label` "TANAH" + `Label` pesan tolak) placeholder inline; baris aset baru "Petak tanah bekas sawit" di atas. Target final `assets/final/env/soil_patch.png`.
- **Bibit/pohon muda** `scenes/environment/env_tree_sapling.tscn` (Area2D + `ColorRect` hijau + `Label` "BIBIT") placeholder inline; target final melengkapi baris "Pohon asli (3 jenis)" (`assets/final/env/tree_*.png`).
- **Bar Forest Health** `scenes/hud/ui_forest_health_bar.tscn` (`CanvasLayer` + `Panel` + `Label` + `ProgressBar`) memakai `Panel`/`ProgressBar` bawaan; baris aset baru "Bar Forest Health (HUD)" di atas. Melengkapi baris "UI: HUD, dialog, shop, menu".
- Semua teks placeholder (`prompt_text`, pesan "Tidak ada bibit", label objek) menunggu isi final tim Game Research.

## Catatan Prompt 07
- **Ikon item** (bibit, obat, perbekalan, baterai, sesajen): slot `@export var item_icon_placeholder: Texture2D` pada `scripts/ui_inventory.gd` dan `scripts/ui_shop.gd`; bila kosong dipakai `ColorRect` kecil. Nilai `image` di `data/items/items.json` sengaja kosong (placeholder). Melengkapi baris "Ikon item" di atas (target final `assets/final/items/*.png`).
- **UI Inventory** `scenes/ui/ui_inventory.tscn` (`CanvasLayer` + `Panel` + `Label` + baris item dibangun runtime) memakai `Panel`/`Label`/`ColorRect` bawaan; melengkapi baris "UI: HUD, dialog, shop, menu" (target final `assets/final/ui/`).
- **UI Shop** `scenes/ui/ui_shop.tscn` (`CanvasLayer` + `Panel` + daftar item + tombol Beli/Tutup + tombol uji upah) juga memakai kontrol bawaan; melengkapi baris "UI: HUD, dialog, shop, menu".
- **NPC Shop** `scenes/characters/npc_shop.tscn` (`Area2D` + `ColorRect` biru-abu + `Label` "RASMAN") placeholder inline; melengkapi baris "NPC Penyedia/Shop (Pak/Bu Rasman)" (target final `assets/final/npc/rasman.png`).
- **Sawit uji** di `scenes/levels/lvl_test_a.tscn` hanya instans `env_palm_oil.tscn` untuk uji alur tanam; bukan aset baru.
- Nama item, harga, dan teks toko masih `[PLACEHOLDER — Game Research]`; isi/harga final ditulis tim Game Research dan disetel lewat data.

## Catatan Prompt 08
- **HUD Sanity & HP** `scenes/hud/ui_hud.tscn` (`CanvasLayer` + `Panel` + dua `ProgressBar` + label + hint obat) memakai kontrol bawaan; baris aset baru "Bar Sanity & HP (HUD)" di atas. Melengkapi baris "UI: HUD, dialog, shop, menu" (target final `assets/final/ui/`). Label "Sanity"/"HP" dan hint "[PLACEHOLDER — Game Research] Q: pakai obat" menunggu skin/teks final.
- **Desa** `scenes/levels/lvl_village.tscn` (ColorRect latar + Label "DESA" + `npc_ibu`/`npc_shop`/`env_phase_trigger`) adalah scene uji alur gagal, bukan desa final; tidak butuh aset baru.
- **Dialog gagal** `data/dialog/fail.dialogue` masih bertanda `[PLACEHOLDER — Game Research]`; isi final ditulis tim Game Research.
- Tidak ada berkas gambar baru (AGENTS.md §2); semua visual memakai kontrol/placeholder bawaan.

## Catatan Prompt 09
- **Musuh patroli** `scenes/enemies/enemy_patrol.tscn` (`CharacterBody2D` + `Sprite2D` opsional lewat `@export var texture` + `ColorRect` merah + `Label` "MUSUH" + kerucut `Polygon2D` semi-transparan). Melengkapi baris "Musuh patroli" di atas (target final `assets/final/enemies/patrol.png`). Kerucut pandang hanya visualisasi debug; warna/opasitas mengikuti `detection`.
- **Semak** `scenes/environment/env_bush.tscn` (`Area2D` + `ColorRect` hijau + `Label` "SEMAK") placeholder inline; target final melengkapi baris "Semak" (`assets/final/env/bush.png`). Label "SEMAK" menunggu teks/skin final.
- **Tembok uji** `Wall1` di `scenes/levels/lvl_test_iso.tscn` hanya penghalang abu-abu untuk menguji garis pandang, bukan aset final.
- Tidak ada berkas gambar baru (AGENTS.md §2); semua visual memakai kontrol/placeholder bawaan.

## Catatan Prompt 11
- **Penjaga hutan** `scenes/enemies/enemy_guardian.tscn`: `Sprite2D` opsional lewat `@export var texture`, dengan placeholder `ColorRect` (bayangan tanda + tubuh saat serang) dan `Label` nama varian. Melengkapi baris "Penjaga hutan (varian hantu)" di atas (target final `assets/final/enemies/guardian_*.png`).
- **Warna placeholder varian** (kuntilanak/genderuwo/pocong/boss_placeholder) dibaca dari `data/guardians.json`; nama tampilan masih `[PLACEHOLDER — Game Research]` sampai Game Research memilih/menulis hantu final (GDD §13.2).
- **SFX tanda** memakai slot `@export var sign_sfx: AudioStream` pada `scripts/enemy_guardian.gd` (node `SignSfx`). Saat kosong hanya log placeholder yang dicetak; audio final menyusul di `assets/final/audio/sfx/` (baris "SFX ... hantu").
- **`scripts/guardian_spawner.gd`** tidak punya visual; hanya memilih varian dari data dan menempatkan guardian.

## Catatan Prompt 16c
- **Toast gagal** `scenes/hud/ui_fail_toast.tscn` (`CanvasLayer` + `Panel` + `Label` + `AnimationPlayer`) memakai kontrol bawaan; placeholder fade/hold 3 detik. Melengkapi baris "UI: HUD, dialog, shop, menu" (target final skin UI, `assets/final/ui/`). Teks `[PLACEHOLDER — Game Research] Kamu pingsan di hutan... Ibu menemukanmu.` menunggu isi final Game Research.
- **Pesan gating Level 1** dibuat runtime di `scripts/env_level_exit.gd` (`CenterContainer` + `Panel` + `Label`), tanpa berkas scene/gambar baru. Teks `[PLACEHOLDER — Game Research] Level 1 sudah selesai. Level 2 segera hadir.` menunggu isi final.
- **Dialog Ibu per state** (`data/dialog/village_ibu_first/after_fail/after_l1.dialogue`) masih bertanda `[PLACEHOLDER — Game Research]`; isi final ditulis tim Game Research.
- Tidak ada berkas gambar baru (AGENTS.md §2).

## Catatan Prompt 12
- **Level 2** `scenes/levels/lvl_2.tscn` memakai ulang semua placeholder yang sudah ada (player, patroli, semak, sawit, tanah, bibit, bukti, HUD, bar Forest Health, inventory, panel objektif, overlay fase). Latar/pohon/zona dibuat dari `ColorRect` + `Label` inline; bukan aset gambar baru (AGENTS.md §2).
- **Area gelap** dibuat dari overlay `ColorRect` semi-transparan (`DarkZoneGudang`, `DarkZoneTengah`, tanpa shader) sesuai izin prompt; target final efek visibilitas/senter (`assets/final/env/lvl2_dark.png`) — baris baru di atas.
- **Pintu Level 3** (`Level3Door`) dan **NPC briefing** (`NpcBriefing`) memakai `ColorRect` + `Label` inline; baris aset baru di atas.
- **Dialog** `data/dialog/lvl2_intro.dialogue` dan `data/dialog/lvl2_next.dialogue` masih bertanda `[PLACEHOLDER — Game Research]`; isi final ditulis tim Game Research.
- **Bukti aparat** memakai `env_evidence.tscn` dengan `prompt_text` `[PLACEHOLDER — Game Research] Bukti aparat: [isi menyusul]`.
- Tidak ada berkas gambar baru.

## Catatan Prompt 13
- **Boss makelar** `scenes/enemies/boss_makelar.tscn` (`CharacterBody2D` + `Sprite2D` opsional lewat `@export var texture` + `ColorRect` merah tua + `Label` "MAKELAR"). Melengkapi baris "Boss makelar" di atas (target final `assets/final/enemies/boss_makelar.png`). Nama tampilan menunggu Game Research.
- **Altar sesajen** `scenes/environment/env_altar.tscn` (`Area2D` `Interactable` + `ColorRect` + `Label` "ALTAR" + `ProgressBar` ritual + `Label` pesan). Melengkapi baris "Altar sesajen" (target final `assets/final/env/altar.png`). `Label`/`prompt_text`/pesan masih `[PLACEHOLDER — Game Research]`.
- **Bar keberanian boss** `scenes/hud/ui_boss_bar.tscn` (`CanvasLayer` + `Panel` + `ProgressBar` + label) memakai kontrol bawaan; baris aset baru "Bar keberanian boss" di atas. Melengkapi baris "UI: HUD, dialog, shop, menu".
- **Hantu pengganggu** memakai ulang `scenes/enemies/enemy_guardian.tscn` varian `boss_placeholder` (baris "Penjaga hutan") — tidak ada aset baru; warna dari `data/guardians.json`.
- **Arena Level 3** dan **pintu Level 3 di desa** dibuat dari `ColorRect` + `Label` inline; baris aset baru di atas. Tidak ada berkas gambar baru (AGENTS.md §2).
- Teks `[PLACEHOLDER — Game Research]` (label makelar, altar, pesan ritual) menunggu isi final tim Game Research.

## Catatan Prompt 14
- **Menu utama** `scenes/ui/ui_main_menu.tscn` (Control + ColorRect + Label/Button bawaan) memakai judul "Sir I want my forest back"; skin/ilustrasi final menyusul (`assets/final/ui/main_menu.png`). Baris aset baru di atas.
- **Menu pause** `scenes/ui/ui_pause.tscn` (CanvasLayer `process_mode = ALWAYS` + Panel/Label/Button) memakai kontrol bawaan; baris aset baru di atas.
- **Prolog** `scenes/levels/lvl_prolog.tscn` dan **epilog** `scenes/levels/lvl_epilog.tscn` memakai `ColorRect` + `Label` ilustrasi placeholder; baris aset baru di atas.
- **Kartu fakta** `scenes/ui/ui_fact_card.tscn` (CanvasLayer + Panel/Label/Button) memakai kontrol bawaan; teks dari `data/facts/karhutla.json` masih `[PLACEHOLDER — Game Research, wajib verifikasi sumber KLHK/BNPB]` dan **wajib** ditulis/divalidasi Game Research sebelum rilis.
- **Layar akhir** `scenes/ui/ui_end_screen.tscn` ("TAMAT" + tombol menu) dan **scene kalah boss** `scenes/levels/lvl_boss_defeat.tscn` ("oknum menang") memakai kontrol/ColorRect bawaan; baris aset baru di atas.
- Teks `data/dialog/epilog.dialogue` masih bertanda `[PLACEHOLDER — Game Research]`; isi final ditulis tim Game Research.
- Tidak ada berkas gambar baru (AGENTS.md §2).

## Catatan Prompt 18
- **Titik pasang kamera** `scenes/items/env_camera_spot.tscn` kini memakai `scripts/env_camera_spot.gd` (bukan `interactable.gd` langsung). Placeholder bertambah: node `Toast` (Label, tersembunyi) untuk pesan "[PLACEHOLDER — Game Research] Kamera terpasang", warna `Body` berubah ke `installed_color` (hijau), dan label berubah jadi "[PLACEHOLDER — Game Research] Terpasang". Ilustrator perlu 2 state sprite (belum/sudah terpasang) — baris tabel kamera sudah diperbarui.
- **Ikon item**: `baterai` dihapus dari `data/items/items.json` (item tanpa efek, Prompt 18 Bagian B); daftar ikon final tinggal bibit, obat, perbekalan, sesajen.
- **Hint HUD** `scenes/hud/ui_hud.tscn`/"Label" hint kini "[PLACEHOLDER — Game Research] Q: pakai obat · R: pakai perbekalan"; teks final milik Game Research.
- **Pesan gating & jaring pengaman** (pesan pintu Level 1/Level 3, pesan sesajen cadangan) masih placeholder di `scenes/levels/lvl_village.tscn`, `scripts/env_altar.gd`, dan `scripts/env_level_exit.gd`.
- Tidak ada berkas gambar/audio baru (AGENTS.md §2); semua visual tetap kontrol bawaan.

## Catatan Prompt 21
- **Lingkaran hantu** `scenes/system/ritual_circle.tscn` (`Area2D` + `Line2D` cincin + `Polygon2D` isi) dibuat runtime oleh `boss_ghost_effects` setelah ritual; warna/radius dari `balance.json` §`boss` (`ritual_circle_radius`). Baris aset baru di atas; tidak ada berkas gambar baru.
- **Pemulihan hutan** `scenes/system/forest_recovery.tscn` (`Node` + `CPUParticles2D` runtime + tint `self_modulate` pada `TileMapLayer`/`ColorRect` tanah) memakai kontrol/partikel bawaan; ambang 25/50/75 dari `balance.json` §`forest_recovery`. Baris aset baru di atas.
- **Telegraf boss** adalah `Line2D` cincin yang dibuat `boss_makelar.gd` (bentuk, bukan warna saja) — baris aset baru di atas.
- **Ringkasan run** `scenes/ui/ui_end_summary.tscn` (ColorRect + Label/Button) memakai kontrol bawaan; baris aset baru di atas.
- **Epilog** memilih `data/dialog/epilog_a.dialogue` / `_b` / `_c` berdasarkan `saplings_planted`; semuanya masih `[PLACEHOLDER — Game Research]`. `data/dialog/epilog.dialogue` lama dibiarkan (tidak dipakai) menunggu keputusan Game Research.
- **Kartu fakta** kini disebar: kartu 1 setelah L1, kartu 2 setelah L2, kartu 3 di epilog (`ui_fact_card.tscn`, teks `data/facts/karhutla.json` — wajib diverifikasi Game Research).
- Tidak ada berkas gambar/audio baru (AGENTS.md §2).

## Catatan Prompt 23 (pasca-handover — aset player & mekanik baru)
- **Player Disa**: `scenes/characters/player.tscn` memakai `AnimatedSprite2D` + `SpriteFrames` dengan **32 animasi** dari aset **final** user `assets/Disa/` — `Idle.png`, `Movements.png` (tanpa senter) dan `Idle-Flashlight.png`, `Movements-flashlight.png` (dengan senter), masing-masing 8 arah (idle/walk). `Dialog-Portrait.png` disediakan untuk potret dialog (belum dipakai scene). `Sprite2D`/`Placeholder` lama disembunyikan (`visible=false`). Baris tabel Player Disa di atas ditandai ✅.
- **Ikon item** bertambah **senter** (item baru); daftar ikon final: bibit, obat, perbekalan, baterai, senter, sesajen. Baris tabel diperbarui.
- **Hotbar & bar isi ulang** dibangun runtime di `scripts/ui_hud.gd` (`HBoxContainer` + 6 `Panel`/`Label`, `ProgressBar` isi ulang) memakai kontrol bawaan; tidak ada berkas gambar baru.
- **Hint HUD** berubah menjadi "[PLACEHOLDER — Game Research] 1-6: pilih slot · R: pakai · F: senter · Q: obat cepat"; indikator daya senter muncul setelah pemain mendapat item `senter`.
- **Dialog Rasman** baru: `data/dialog/rasman_first.dialogue` (teks `[PLACEHOLDER — Game Research]`).
- Tidak ada berkas gambar/audio baru (AGENTS.md §2); placeholder visual lain tetap seperti semula.
- **Animasi "working"** (penyesuaian pasca-handover 2026-12-03): set 3 frame dari `assets/Disa/Working.png` (atlas user) ditambahkan ke `SpriteFrames` `scenes/characters/player.tscn` dan diputar saat interaksi berdurasi (`hold_duration > 0`) ditahan — lihat AS-105. Baris tabel Player Disa diperbarui (33 animasi).
- **Sprite Ibu** (penyesuaian pasca-handover 2026-12-03): `scenes/characters/npc_ibu.tscn` kini memakai `assets/Ibu/StepMom.png` (8 arah idle, atlas user) menggantikan ColorRect/Label placeholder; potret dialog final & pemindahan ke `assets/final/npc/` masih menunggu keputusan user (baris "NPC Ibu" tetap ⬜).
- **Pilihan setelah mati** (revisi 2026-12-03): panel terpisah `ui_death_choice` **dihapus**; pilihan kini menjadi dua respons di dalam dialog Ibu (`data/dialog/village_ibu_after_fail.dialogue`) memakai `DialogueResponsesMenu` bawaan balon dialog (tanpa aset baru). Teks `[PLACEHOLDER — Game Research]`.
- **Collision NPC** memakai `StaticBody2D` + `CollisionShape2D` bawaan (tanpa aset gambar baru).
- **Cutscene pembuka** (`scenes/levels/lvl_prolog.tscn` + `scripts/ui_prolog.gd`, 23l): layar ilustrasi statis diganti **scene sungguhan** — latar desa/hutan dibuat dari `ColorRect` + `Polygon2D` (inline, tanpa berkas gambar), Disa (`player.tscn`) berjalan masuk lalu berdialog dengan Ibu (`npc_ibu.tscn`) memakai `data/dialog/prolog.dialogue`. Semua teks cerita tetap `[PLACEHOLDER — Game Research]`; latar final menyusul di `assets/final/ui/story_prolog.png` (baris tabel diperbarui).
- **Makelar (boss Level 3)** memakai `NavigationAgent2D` bawaan (tanpa aset baru) untuk memutar pilar.

## Catatan Prompt 23m (revisi cutscene prolog & makelar)
- **Prolog isometrik**: `scenes/levels/lvl_prolog.tscn` sekarang memakai `TileMapLayer` dengan tileset yang sudah ada `assets/isometric_tiles/grass/grass_tileset.tres` (source 0 — rumput polos; 3325 sel, `tile_map_data` di-embed) sebagai tanah. Jalan, terminal, bus, rumah Ibu, dan 5 pohon masih **placeholder `Polygon2D` inline** (tanpa berkas gambar baru), digambar bergaya kotak isometrik. Baris tabel "Cutscene prolog" diperbarui.
- **Bus placeholder** terdiri dari `Front`/`Top`/`Side`/jendela/roda/lampu; label teks `[PLACEHOLDER — Game Research] BUS DESA`. Animasi datang/pergi adalah tween posisi (bukan sprite), jadi penggantian aset final cukup mengganti bentuk polygon atau menambah slot tekstur bila diminta user.
- **Kamera cutscene**: `CutsceneCamera` (`Camera2D` zoom 1) menggantikan kamera player (zoom 3) selama prolog. Tidak ada aset baru.
- **Makelar**: perubahan hanya angka nav/collider dan logika anti-tersangkut; tidak ada aset baru. Collider badan menjadi 26×18 di `(0,-9)` (collider kaki).
- Semua teks cerita tetap `[PLACEHOLDER — Game Research]`; latar final menyusul (baris tabel prolog masih ⬜).

## Catatan 2026-12-05 (menu utama & prolog menyatu)
- Menu utama kini memakai `lvl_prolog.tscn` (`auto_start=false`) sebagai **latar hidup** di dalam `SubViewportContainer`/`SubViewport`; HUD menu (5 tombol yang sudah ada) pindah ke `CanvasLayer MenuHUD` di sisi kiri dengan panel bayangan `TextureRect` + `GradientTexture2D` bawaan (gelap→transparan).
- **Tidak ada berkas gambar/audio baru**: latar memakai placeholder prolog yang sudah tercatat; bayangan memakai gradient bawaan (inline di `scenes/ui/ui_main_menu.tscn`) dan akan menyatu dengan skin menu final `assets/final/ui/main_menu.png`.

## Catatan 2026-12-05 (overlay asap/kabut prolog)
- Overlay kabut baru `scenes/environment/env_fog_overlay.tscn` dibuat dari `CanvasLayer` + `ColorRect` + `ShaderMaterial` dengan shader **inline** (fbm bergerak memakai `TIME`, uniform `fog_color`/`density`/`speed`/`scale`/`bottom_heavy`). **Tanpa berkas gambar/audio baru.**
- Swap ke aset final (AGENTS.md §7): ganti `ColorRect` dengan `AnimatedSprite2D`/`TextureRect` bertema asap (butuh persetujuan user karena mengubah node), atau beri material/tekstur kabut final. Baris tabel "Overlay asap/kabut prolog" di atas.
- Monolog kedua (`data/dialog/prolog_fog_monolog.dialogue`) tanpa aset baru; teks masih `[PLACEHOLDER — Game Research]` meski kalimat awal diberikan user.

## Catatan 2026-12-05 (scene per aset building desa)
- **Satu scene per aset building** dibuat di `scenes/environment/` (origin = kaki, `scale`=1, collision perkiraan): `env_house` (9 varian rumah), `env_bus_station`, `env_barrel`/`env_crate` (dipisah dari `barrel.png`), `env_campfire`, `env_chair`, `env_fence_1`/`env_fence_2`, `env_hay`, `env_lamp`, `env_mailbox`, `env_scarecrow`, `env_tree` (animasi 2 frame). Aset disimpan apa adanya di `assets/buildings/` dan `assets/Plants/` (bukan `assets/final/`) mengikuti permintaan user; baris tabel di atas menandai sumber tiap scene.
- **Semak** `env_bush.tscn`: `ColorRect`/`Label` placeholder diganti `Sprite2D` + `preview_aset_baru 12.png`; varian berbunga `13.png` lewat `@export var texture` (`scripts/env_bush.gd`). Mekanik sembunyi tidak berubah.
- **Aset murni hiasan** `assets/Environments/` (cloud/moon/sun/smoke) **tidak** dibuat scene dan **tidak** di-commit (belum dipakai); `assets/Items/*.png` (ikon item) juga dibiarkan belum tersentuh.
- **Lampu & api unggun** memakai `PointLight2D` dengan pola tekstur gradient bawaan (`GradientTexture2D`, seperti senter di `player.tscn`) — tanpa berkas gambar cahaya baru.
- Teks/gaya tidak ada (props visual). Collision final diperiksa user saat merangkai `lvl_village`.

## Catatan 2026-12-05 (hias map desa + Y-sort + varian semak/pohon)
- **Map desa** `scenes/maps/village_map.tscn` dihias memakai scene aset yang sudah ada tanpa mengubah kerangka (tile/rumah/pagar tetap): grup `Decor` → `Trees` (15 pohon, `Pohon.png`), `Bushes` (14, `bush1`/`bush2`), `Lamps` (9), `Props` (mailbox/barrel/crate/hay/scarecrow/campfire/kursi). Skala disesuaikan dengan rumah (`Sprite.scale = 0.5`): pohon 0.80, lampu 0.55, props 0.60.
- **Y-sort**: root `VillageMap` dan semua grup jadi `Node2D` + `y_sort_enabled = true` (root Node→Node2D), `TileMapLayer` `z_index = -10`. Pembungkus `Node` biasa mematikan Y-sort; Node2D ber-ys menyortir dengan benar.
- **Semak** `env_bush.tscn`: 2 varian — `variant` 0 polos `bush2.png`, 1 berbuah `bush1.png` (aset menggantikan `preview_aset_baru 12/13.png` yang dihapus user). Default tetap polos.
- **Pohon** `env_tree.tscn`: diganti statis 5 varian dari `Pohon.png` (`variant` 0–4), tanpa animasi (menggantikan `Pohon_1/Pohon_2` 2 frame).

## Catatan 2026-12-05 (bus prolog pakai aset asli)
- **Bus prolog** `scenes/levels/lvl_prolog.tscn`: bus placeholder (`Polygon2D` kotak isometrik + label "BUS DESA") diganti `AnimatedSprite2D` memakai aset user `assets/bus/Bus1.png` + `Bus2.png` (1 bus, 2 frame animasi idle). SpriteFrames `idle` (speed 4, loop), `Sprite.scale = 0.2`, `offset = (-10, -321)` → origin di dasar roda. `rotation`/`skew` placeholder dihapus karena aset sudah digambar isometrik 2:1. Node `Bus` tetap `Node2D` di path `^"Bus"` sehingga skrip `ui_prolog.gd` (jalur datang/pergi via marker) tidak berubah.
- Aset `assets/bus/` disimpan apa adanya (belum `assets/final/`), mengikuti aset user lain.

## Catatan 2026-12-06 (potret balon & desa pakai village_map)
- **Potret balon dialog** `scenes/ui/ui_dialogue_balloon.tscn`/`scripts/ui_dialogue_balloon.gd`: potret kini rata **bawah** bingkai (`Portrait` di-anchor bawah + `stretch_mode=0`; dasar bingkai 223→193). Tanpa aset baru — memakai potret yang sudah ada di `data/portraits.tres`. Menunggu aset potret final; panduan `docs/DIALOG_PORTRAITS.md`.
- **Desa** `scenes/levels/lvl_village.tscn` kini **scene turunan** `scenes/maps/village_map.tscn`; seluruh objek `scenes/environment/` (rumah/pagar/pohon/semak/lampu/props) dipakai langsung dari map. Aset masih `assets/buildings/` & `assets/Plants/` apa adanya (belum `assets/final/`). Backdrop gelap = `ColorRect` (bukan aset). Label "DESA" (`Title`) disembunyikan, bukan dihapus.
- Posisi NPC/gerbang masih **provisional** (user akan merevisi saat merangkai desa); tidak ada baris tabel baru sampai penempatan final.

## Catatan 2026-12-07 (LEVEL_1 playable + potret)
- **LEVEL_1** `scenes/maps/LEVEL_1.tscn` kini memakai scene lingkungan yang sudah ada untuk 68 dekorasi (tanpa aset baru): `env_dry_tree` (`assets/Plants/Pohon kering.png`), `env_bush_forest` (`assets/buildings/Bush.png`), `env_power_pole` (`assets/buildings/TiangListrik.png`), `env_park_lamp` (`assets/buildings/ParkLamp.png`), `env_bench_1`/`env_bench_2` (`Bangku1.png`/`Bangku2.png`), `env_campfire_animated` (`Campfire1/2/3.png`). Tidak ada baris tabel baru karena memakai aset yang sudah tercatat.
- **Sawit** `env_palm_oil.tscn` memakai `assets/Plants/Tunas Sawit.png`; `Label` "SAWIT" disembunyikan lewat override tiap instance di LEVEL_1. Prompt interaksi tetap `[PLACEHOLDER — Game Research]`.
- **Potret balon dialog** `scenes/ui/ui_dialogue_balloon.tscn`: `Portrait` di dalam `Balloon/Panel/PortraitFrame`; ukuran/posisi diatur otomatis oleh `_fit_portrait_to_bottom()` di `scripts/ui_dialogue_balloon.gd` (satu faktor skala agar muat lebar+tinggi, rata tengah-bawah, `scale` direset). Untuk mengganti gambar/ekspresi, ubah `data/portraits.tres`; untuk mengubah bingkai, ubah offset `PortraitFrame`.
- **Pemetaan ekspresi potret (Prompt 44b)** — `data/portraits.tres` kini: Disa 4 ekspresi (`assets/Disa/portrait_*.png`); Ibu 4 kuadran `assets/Ibu/Portrait.png` (611×611, **benar**); Rasman 4 ekspresi memakai `assets/Rasman/Rasman-{flat,happy,angry,confuse}.png` (sebelumnya hanya `flat`); Warga Cewe `flat` = kuadran netral `assets/NPC/NPCCewe-Portrait.png`; Warga Laki `flat` = kuadran netral `assets/NPC/NPCLaki-Portrait.png`. **`NPCLaki-Portrait.png` diubah RGB→RGBA** (latar hitam di-floodfill transparan) agar tidak tampil kotak hitam — bila artis mengekspor ulang, pastikan latar transparan. Baris tabel NPC (Ibu/Rasman/Warga) tetap ⬜ karena potret **final** di `assets/final/npc/` belum ada; saat ini memakai aset mentah `assets/`.

## Catatan 2026-12-08 (penerapan aset HUD, ikon item, objek in-game)
- **Objek in-game**: `env_tree_sapling.tscn` (`assets/Plants/Bibit_Tanaman_Normal.png`, `AtlasTexture` region trim), `env_soil_patch.tscn` (`assets/Environments/TanahKosong.png`), `env_evidence.tscn` (`assets/items/Bukti Berita.png`), `env_camera_spot.tscn` (`assets/items/Kamera.png`, + `sprite.modulate` hijau saat terpasang lewat `scripts/env_camera_spot.gd`), `env_fence_1/2.tscn` (`assets/buildings/Fence1(manual).png` / `Fence2(manual).png`). `ColorRect`/`Label` placeholder lama **disembunyikan** (`visible=false`), bukan dihapus; collision/urutan node tidak berubah.
- **Ikon item** kini diisi lewat kolom `image` di `data/items/items.json`: `obat`→MEDKIT, `perbekalan`→MAKANAN, `sesajen`→SAJEN, `senter`→Flashlight, `baterai`→Baterai, `bibit`→`assets/items/bibit_icon.tres` (`AtlasTexture` memotong `Bibit_Tanaman_Normal.png` agar ikon tidak transparan berlebih), `tablet`→`assets/items/TABLET.png` (Prompt 44i). `scripts/ui_shop.gd` dan `scripts/ui_inventory.gd` membaca kolom ini (fallback `item_icon_placeholder`). `KAPAK.png` masih belum dipakai (tidak ada item yang cocok). `SESAJEN_ULTRA_PRO_MAX.png` **sudah dipakai** sejak Prompt 48e (item `sesajen_ultra_pro_max`, item ritual altar Level 3).
- **HUD status bar**: `SanityBar`/`HpBar` (`scenes/hud/ui_hud.tscn`) dan `Bar` (`scenes/hud/ui_forest_health_bar.tscn`) berganti ke `TextureProgressBar` dengan `nine_patch_stretch = true` (penting: tanpa ini tinggi minimum = ukuran tekstur asli ~4000px). Bar kelaparan/stamina dibangun runtime dari `@export` tekstur di root `ui_hud.tscn`. Ikon `ColorRect` lama (M/+) disembunyikan; tinggi bar disesuaikan (panel HUD memanjang, panel Forest Health dipindah ke atas agar tidak tumpang tindih).
- **Ikon kotak hotbar**: `scripts/ui_hud.gd` membangun `StyleBoxTexture` (nine-patch) dari `Item-Box-Inventory.png` (normal) dan `Selected-Item-Box-Inventory.png` (terpilih) — dimensi slot **104×104** (disamakan dengan kotak grid inventory, Prompt 44e).
- **Board menu/HUD**: latar `TextureRect` (`expand_mode = 1`, `stretch_mode = 0`) + `Panel` `StyleBoxEmpty` pada `ui_objectives` (task-board), `ui_end_summary` (journey-summary-board), `ui_end_screen` (tamat-board), `ui_pause` (Pause-Menu-Board), `ui_save_menu` (load-save-board), `ui_name_input` (siapa-namamu-board), `ui_inventory` (Inventory-Board). Label judul yang now redundant (TASK/RINGKASAN/SIAPA NAMAMU/TAMAT/PAUSE/INVENTORY sudah tercetak di board) **disembunyikan**.
- **Tombol menu (Prompt 44e)**: `ui_pause` kini memakai aset tombol menu utama — `TextureButton` `Button-Lanjutkan`/`Button-opsi`/`Button-Load`/`Button-Keluar` (+ `-hover`/`-clicked`) pada 283×64 `stretch_mode=5` (tidak melar), dan tombol "Simpan" memakai `StyleBoxTexture` `lanjutkan-popup-btn.png` + teks berfont `Architects Daughter` (Prompt 44g) agar seragam dengan tombol ber-aset (belum ada aset tombol "Simpan" khusus — target final `assets/final/ui/`). `ui_end_screen` `MenuButton` tetap `kembali-ke-menu-btn{-hover,-clicked}.png`.
- **Catatan**: `lanjutkan-popup-outter-box.png`/`-inner-box.png` dipakai popup konfirmasi di scene mandiri `scenes/ui/ui_confirm_popup.tscn` (Prompt 44f/44g), di-instance oleh `ui_save_menu.tscn` (`LoadConfirm` & `OverwriteConfirm`), `ui_main_menu.tscn` (`ContinueConfirm`, di `ConfirmLayer`), dan `ui_pause.tscn` (`MainMenuConfirm`). Bingkai kayu `outter-box` + panel `inner-box` (baut di sudut) + judul/pertanyaan + **dua** tombol banner `lanjutkan-popup-btn.png` (220×63, state normal/hover/pressed) berfont `Architects Daughter`. Popup memakai `Control` kustom (modal) menggantikan `ConfirmationDialog` bawaan; alur (`confirmed`/`cancelled`, ESC, tombol) tetap sama. Prompt 44g menyelesaikan migrasi: **tidak ada lagi `ConfirmationDialog` bawaan** di game.
- Akses autoload/`GameState` tetap; `ProgressBar` yang tidak punya aset (flashlight, recharge, boss bar) dibiarkan bawaan. Tidak ada tekstur hardcoded di logika — semua lewat `@export`/scene/`items.json`.

## Catatan 2026-12-08 (poles UI: pause, bar status, inventory grid, hotbar)
- **Bar status**: `Panel` HUD (`ui_hud.tscn`) dan panel Forest Health (`ui_forest_health_bar.tscn`) memakai `StyleBoxEmpty` — latar bawaan **dihapus** karena ikon (otak/jantung/lambung) + outline sudah ada di `assets/HUD/status-bar/*.png`. Label judul "Mental"/"HP"/"Forest Health" disembunyikan (ikon di aset sebagai penanda); bar dirapatkan dan indikator daya senter `show_percentage=false`. Prompt 44f: `texture_over` diisi tekstur `*-bar-empty` yang sama sehingga isi bar tampil **di belakang** bingkai + ikon (ikon selalu terlihat, bukan hanya di progress 0).
- **Inventory grid**: `ui_inventory.tscn`/`ui_inventory.gd` menampilkan item sebagai grid 4 kolom kotak `Item-Box-Inventory.png` (terpilih: `Selected-Item-Box-Inventory.png`), ikon di tengah, jumlah `xN` **di bawah** kotak, kotak kosong sampai `inventory_capacity`; nama item hanya muncul sebagai label mengambang di atas kursor saat hover. Fungsi lama (Pakai / atur urutan hotbar) tetap ada lewat bar aksi setelah klik kotak.
- **Hotbar**: slot `scripts/ui_hud.gd` diperbesar ke 104×104 agar sama dengan kotak inventory.
- **Teks placeholder**: penanda tampil `[PLACEHOLDER — Game Research]` dihapus dari seluruh teks in-game/data (`.gd`/`.tscn`/`.json`/`.dialogue`); dokumentasi/komentar konvensi tetap. Isi naratif tetap **belum final** dan menunggu tim Game Research.

## Catatan 2026-12-08 (lvl_1: hantu TANDA terlihat & jumpscare)
- **Hantu fase TANDA** kini menampilkan wujudnya: `scripts/enemy_guardian.gd` `_apply_state_visual()` menampilkan `Sprite` (bila `@export texture` diisi) atau `Body` (`ColorRect` placeholder) + `NameLabel` saat `State.SIGN` maupun `State.ATTACK`. Saat ini `Sprite.texture` kosong → yang tampil `ColorRect` `Body` (`ColorRect` bawaan `scenes/enemies/enemy_guardian.tscn`). Untuk mengganti: isi `enemy_guardian` `texture` di Inspector (target `assets/final/enemies/guardian_*.png`) — jangan hardcode path. Nama hantu di `NameLabel` diisi runtime dari `data/guardians.json` (`variant_name`).
- **Foto jumpscare** layar penuh: `JumpscareLayer/Jumpscare` (`TextureRect`, `KEEP_ASPECT_COVERED`, `EXPAND_IGNORE_SIZE`) di `scenes/hud/ui_hud.tscn`; tekstur lewat `@export jumpscare_texture` (di-assign di scene sebagai `ExtResource`, bukan hardcode path di logika). Placeholder `assets/placeholders/jumpscare_ghost.png` (1280×720, 8-bit, dibuat dari potret kuntilanak yang sudah ada + label "PLACEHOLDER — ganti foto jumpscare"; target final `assets/final/enemies/jumpscare.png`). Untuk swap: ganti nilai `jumpscare_texture` di Inspector root `ui_hud.tscn` (baris `jumpscare_texture = ExtResource(...)`). Interval ~5 menit data-driven di `data/balance.json` §`guardian.jumpscare_interval`.
- **Tidak ada aset baru selain placeholder jumpscare**; prompt interaksi (`ui_interact_prompt.tscn`) & tombol ▲/▼ hotbar hanya perubahan tata letak/teks.

## Catatan 2026-12-08 (ronde 2 `lvl_1`: tablet & kamera di tiang)
- **Item tablet**: ikon `assets/items/TABLET.png` (aset dari user) dipakai lewat kolom `image` item `tablet` di `data/items/items.json` — bukan hardcode path di logika. Tablet diberikan sekali per run lewat `data/balance.json` §`level_1.start_tablet`.
- **Monitor kamera tablet**: `scenes/ui/ui_camera_monitor.tscn` + `scripts/ui_camera_monitor.gd` menampilkan **siaran nyata** tiap `env_camera_spot` terpasang sebagai `SubViewport` (berbagi `world_2d` permainan + `Camera2D` di `get_view_position()`). Layar memakai gambar dari kamera, **bukan aset statis**; UI panel/label/tombol hanya placeholder (tanpa tekstur final). Bila belum ada kamera terpasang, tampil pesan kosong (tanpa aset).
- **Titik kamera in-game**: sprite kamera `scenes/items/env_camera_spot.tscn` diberi `z_index=2` + `offset (0,-150)` agar tampak terpasang di atas tiang listrik (`TiangListrik`/`TiangListrik2`); tekstur tetap `assets/items/Kamera.png` (via kolom/`@export`, bukan hardcode).
- **Hantu berkeliaran**: masih memakai `Body` (`ColorRect` placeholder) + `NameLabel` dari `scenes/enemies/enemy_guardian.tscn`; belum ada sprite final. Swap lewat `@export texture` (target `assets/final/enemies/guardian_*.png`) — tidak ada perubahan aset baru di ronde ini.
- **Tidak ada aset baru** pada prompt 44i selain mendaftarkan `assets/items/TABLET.png` sebagai ikon item `tablet`.

## Catatan 2026-12-08 (BGM stage, boss, koridor & loop)
- **3 trek BGM** (aset user, disimpan apa adanya di `assets/bgm/`): `BGM_JAZZ_HORROR.wav` (menu utama + cutscene prolog), `BGM_STAGE.wav` (Level 1–3 + koridor hutan pra-Level-1 `lvl_pre_l1`), `BGM_BOSS.wav` (pertarungan makelar di Level 3). Semua di-set **loop** lewat importer WAV (`edit/loop_mode=2` = Forward).
- **Pemasangan data-driven** (tanpa hardcode path di logika): slot `@export` `music_stream`/`boss_music_stream` pada `AudioCues` (`scenes/system/audio_cues.tscn`) diisi `ExtResource` di `scenes/maps/LEVEL_1/2/3.tscn` dan `scenes/levels/lvl_pre_l1.tscn`. `scripts/audio_cue.gd` mengganti ke `boss_music_stream` saat objektif Level 3 selesai (makelar muncul). Slot `ambient_stream` tetap kosong (placeholder).
- **Prolog**: BGM berasal dari `AudioCues` menu utama (`BGM_JAZZ_HORROR`) karena `lvl_prolog.tscn` berjalan di dalam `SubViewport` `ui_main_menu` — bukan node `AudioCues` tersendiri.

## Catatan 2026-12-08 (penjaga -> HP, aset Kuntilanak 8 arah + portrait)
- **Penjaga (musuh manusia, `enemy_patrol.tscn`) mengurangi HP**, bukan sanity (`GameState.apply_hp_damage`, nilai `data/balance.json` §`stealth.catch_hp_damage`=15). Hanya **hantu/penjaga hutan** (`enemy_guardian.tscn`) yang mengurangi sanity.
- **Kuntilanak**: `assets/NPC/kunti/Move-idle.png` (8 arah, 1536×1024, grid 384×512) dirakit jadi `assets/NPC/kunti/kuntilanak_frames.tres` (`SpriteFrames`, 8 animasi `idle_*`). Dipasang lewat `data/guardians.json` → `kuntilanak.frames` → `scripts/enemy_guardian.gd` `_load_anim_frames()` → `AnimatedSprite2D` `Anim` di `scenes/enemies/enemy_guardian.tscn`. Varian lain (genderuwo/pocong) tetap `ColorRect` placeholder; swap dengan mengisi `frames` di `guardians.json`.
- **Portrait Kuntilanak**: `assets/NPC/kunti/Portrait.png` (4 ekspresi, grid 2×2, sel 768×512) didaftarkan di `data/portraits.tres` sebagai `Kuntilanak/{flat,happy,angry,confused}` (untuk balloon dialog); ekspresi **marah** (kuadran kiri-bawah) dipakai sebagai foto **jumpscare** di `scenes/hud/ui_hud.tscn`.
- **Catatan nama berkas**: `assets/NPC/kunti/Move-idle._` (unduhan Google Drive, ekstensi rusak) di-rename ke `Move-idle.png` agar Godot mengimpornya. `assets/musuh/` berisi duplikat (zip + `Idle-down.png` = bos) — tidak dipakai ulang.
- **Tidak ada aset final baru**: semua masih memakai aset yang di-upload user; target final tetap `assets/final/enemies/guardian_*.png`.

## Catatan 2026-12-09 (kamera bos: tablet live, ikon kamera, tiang listrik)
- **Bingkai tablet**: `assets/items/Frame-tablet.png` (aset user, 1354×804) dipakai sebagai `frame_texture` (kolom `@export`, bukan hardcode path) di `scenes/ui/ui_camera_monitor.tscn` — bingkai tablet terpusat, layar umpan di dalamnya. Status ✅ (aset final dari user).
- **Ikon item kamera**: `assets/items/Kamera.png` dipakai sebagai sprite titik kamera (`env_camera_spot`) **dan** ikon item `kamera` lewat kolom `image` `data/items/items.json` — bukan hardcode di logika. Status ✅.
- **Tiang listrik + titik kamera**: `scenes/environment/env_camera_pole.tscn` (baru) menggabungkan `env_power_pole.tscn` (`assets/buildings/TiangListrik.png`) dengan titik kamera; ditempatkan di `scenes/maps/LEVEL_2.tscn` & `LEVEL_3.tscn` (L3 sengaja lebih banyak tiang daripada kamera). Tanpa aset baru (memakai tiang & kamera yang sudah tercatat).
- **Umpan tablet**: gambar umpan = render langsung dunia (`SubViewport` berbagi `world_2d`), bukan aset statis; bingkai + tombol/label UI memakai aset/teks. Noise TV saat ganti channel = shader runtime (tanpa berkas aset).
- **Tidak ada aset final baru** pada prompt 48 selain mendaftarkan `assets/items/Frame-tablet.png` (bingkai tablet) yang diimpor Godot.

### Pembaruan 2026-12-09 (Prompt 48b — tuning kamera & inventory)
- **Titik kamera** `scenes/items/env_camera_spot.tscn`: `Sprite` kamera (`assets/items/Kamera.png`) **disembunyikan default** (`visible=false`) dan hanya tampil saat kamera terpasang (`scripts/env_camera_spot.gd` `_set_installed_visual()`). Skala diperkecil `0.048`→**`0.03`**. `modulate` hijau (`installed_color`) tetap sebagai penanda aktif (tampak hanya saat terpasang).
- **Umpan tablet**: pembesaran kamera lewat `@export feed_zoom` (default 3.0) di `scripts/ui_camera_monitor.gd`; offset pandang `env_camera_spot.get_view_position()` `-120`→`-48`. Tanpa aset baru.
- **Inventory**: tombol tutup (`Panel/CloseButton`, teks "✕") di `scenes/ui/ui_inventory.tscn` memakai font tema default (belum ada aset tombol khusus) — target final skin UI inventory. Tanpa berkas aset baru.

### Pembaruan 2026-12-09 (Prompt 48c — aset boss makelar)
- **Boss makelar** kini memakai aset user `assets/NPC/boss/Idle-down.png` (2048×2048, satu frame idle menghadap depan/bawah). Padding transparan dipangkas lewat `AtlasTexture` (`region = Rect2(172, 28, 1702, 1881)` = bbox alpha) di dalam `scenes/enemies/boss_makelar.tscn`, dipasang lewat `@export var texture` (bukan hardcode di logika). `Sprite` diskalakan `0.045` dan dinaikkan ke `(0,-42)` agar kaki menyentuh tanah; `ColorRect`/`Label` "MAKELAR" placeholder otomatis disembunyikan `boss_makelar._apply_visual()`.
- **Baris tabel "Boss makelar"** di atas diperbarui ⬜ → ✅. Target final (bila ada versi 8 arah/beranimasi) tetap boleh menyusul.

### Pembaruan 2026-12-10 (Prompt 48e — altar sesajen ultra pro max)
- **Ikon item** `assets/items/SESAJEN_ULTRA_PRO_MAX.png` (aset user, 3690×2540) kini dipakai item baru `sesajen_ultra_pro_max` lewat kolom `image` di `data/items/items.json`; baris tabel baru ditambahkan (✅).
- **Altar sesajen Level 3** `scenes/levels/lvl_3.tscn` (node `SesajenRamSite`): placeholder `ColorRect` + `Label` "ALTAR" inline (belum ada aset altar final) — baris tabel baru (⬜), target final `assets/final/env/altar.png` (sama seperti `env_altar.tscn`). Tidak ada berkas aset baru lain.

### Pembaruan 2026-12-10 (Prompt 48f — hantu Level 3 = Kuntilanak)
- **Hantu Level 3** kini seragam varian **kuntilanak** (permintaan user): `GuardianSpawner.variant_id` `"genderuwo"`→`"kuntilanak"` dan `BossGhostEffects.variant_id="kuntilanak"` di `scenes/levels/lvl_3.tscn`. **Tidak ada berkas aset baru** — memakai `assets/NPC/kunti/kuntilanak_frames.tres` (baris tabel "Penjaga hutan (varian hantu)" di atas sudah ✅). Baris tabel tidak berubah; hanya varian yang dipasang berbeda.
- **Catatan visual:** `scripts/boss_ghost_effects.gd` `_force_ghost_visible()` sekarang menampilkan `AnimatedSprite2D` untuk varian ber-animasi (kuntilanak) dan menyembunyikan placeholder `ColorRect`; varian tanpa aset (genderuwo/pocong) tetap `ColorRect`.

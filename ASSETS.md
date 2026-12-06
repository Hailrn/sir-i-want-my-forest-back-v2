# ASSETS.md — Placeholder → Aset Final

Status: ⬜ placeholder · 🚧 final dalam proses · ✅ sudah di-swap. **Cara swap untuk developer (manusia): `docs/ASSET_SWAP_GUIDE.md`** (langkah demi langkah, ramah pemula Godot). Versi singkat untuk asisten AI: AGENTS.md §7. Referensi daftar aset: GDD §11.

| Placeholder | Target Final | Path | Status |
|---|---|---|---|
| Label hello (ColorRect latar + Label teks) di `scenes/levels/lvl_hello.tscn` | — (scene uji Sprint 0, tak perlu aset final) | inline di `scenes/levels/lvl_hello.tscn` | ⬜ |
| Player Disa (ColorRect + Label "DISA") | Sprite Disa idle/jalan/sprint + animasi bekerja, 8 arah, dengan/tanpa senter (32 animasi + 1 "working") | `assets/Disa/Idle.png`, `Movements.png`, `Idle-Flashlight.png`, `Movements-flashlight.png`, `Working.png` (+ `Dialog-Portrait.png`, varian `*-fixed`) | ✅ |
| Potret dialog Disa (ekspresi per baris) | Potret ekspresi: flat/happy/angry/confused | `assets/Disa/portrait_flat.png`, `portrait_happy.png`, `portrait_angy.png`, `portrait_confuse.png` → peta `data/portraits.tres` | ✅ |
| NPC Ibu | Sprite + potret dialog Ibu | `assets/Ibu/StepMom.png` (idle 8 arah) + `assets/Ibu/Idle-front-animated.png` (idle depan 2 frame) + `assets/Ibu/Portrait.png` (potret dialog 4 ekspresi) → final `assets/final/npc/ibu.png` | ⬜ |
| NPC Penyedia/Shop (Pak/Bu Rasman) | Sprite + potret | `assets/placeholders/npc_shop.svg` → `assets/final/npc/rasman.png` | ⬜ |
| Musuh patroli | Sprite anak buah | `assets/placeholders/enemy_patrol.svg` → `assets/final/enemies/patrol.png` | ⬜ |
| Penjaga hutan (varian hantu) | Sprite hantu terpilih | `assets/placeholders/enemy_guardian.svg` → `assets/final/enemies/guardian_*.png` | ⬜ |
| Boss makelar | Sprite boss | `assets/placeholders/boss_makelar.svg` → `assets/final/enemies/boss_makelar.png` | ⬜ |
| Tileset hutan/tanah | Tileset isometrik | `assets/placeholders/tile_iso_64x32.png` → `assets/final/tiles/forest_tileset.png` | ⬜ |
| Tileset sawit | Tileset/objek sawit | `assets/placeholders/env_palm_oil.svg` → `assets/final/env/palm_oil.png` | ⬜ |
| Pohon asli (3 jenis) | Sprite pohon | `assets/placeholders/env_tree_*.svg` → `assets/final/env/tree_*.png` | ⬜ |
| Semak | Sprite semak | `assets/placeholders/env_bush.svg` → `assets/final/env/bush.png` | ⬜ |
| Petak tanah bekas sawit (soil patch) | Sprite tanah gundul/bekas tebang | `assets/placeholders/env_soil_patch.svg` → `assets/final/env/soil_patch.png` | ⬜ |
| Bar Forest Health (HUD) | Skin HUD final | `assets/placeholders/ui_*` → `assets/final/ui/hud_forest_health.png` | ⬜ |
| Bar Sanity & HP (HUD) | Skin HUD final | `assets/placeholders/ui_*` → `assets/final/ui/hud_stats.png` | ⬜ |
| Bar Kelaparan & Stamina (HUD, dibangun runtime di `scripts/ui_hud.gd` dengan `ProgressBar`/`Label` bawaan) | Skin HUD final | runtime `scripts/ui_hud.gd` → `assets/final/ui/hud_survival.png` | ⬜ |
| Label indikator Halusinasi (HUD, dibangun runtime di `scripts/ui_hud.gd`, teks placeholder) | Ikon/skin HUD final | runtime `scripts/ui_hud.gd` → `assets/final/ui/hud_hallucination.png` | ⬜ |
| Altar sesajen | Sprite altar | `assets/placeholders/env_altar.svg` → `assets/final/env/altar.png` | ⬜ |
| Ikon item (bibit, obat, perbekalan, baterai, senter, sesajen) | Ikon final | `assets/placeholders/item_*.svg` → `assets/final/items/*.png` | ⬜ |
| UI: HUD, dialog, shop, menu | Skin UI final | `assets/placeholders/ui_*` → `assets/final/ui/*` | ⬜ |
| Menu Opsi/settings (panel kayu, tombol, tab, slider, toggle, dropdown, scrollbar) | Skin UI settings final | `assets/HUD/settings_hud/*` → tema `data/themes/settings_theme.tres` | ✅ |
| Ilustrasi cerita (2–3) & scene kalah boss | Ilustrasi | `assets/placeholders/story_*.svg` → `assets/final/ui/story_*.png` | ⬜ |
| SFX langkah, cabut/tanam, UI, hantu, jumpscare | SFX final | `assets/placeholders/audio/` → `assets/final/audio/sfx/` | ⬜ |
| Ambient hutan malam | Audio loop | `assets/placeholders/audio/` → `assets/final/audio/ambient/` | ⬜ |
| Musik (menu, eksplorasi malam, boss) | 3 trek | `assets/placeholders/audio/` → `assets/final/audio/music/` | ⬜ |

| Titik pasang kamera (ColorRect + Label "KAMERA", berubah hijau + "Terpasang" + toast setelah dipakai) | Sprite kamera pengintai (+ sprite kamera terpasang) | inline `scenes/items/env_camera_spot.tscn` → `assets/final/env/camera_spot.png` | ⬜ |
| Titik bukti (ColorRect + Label "BUKTI") | Sprite barang bukti | inline `scenes/items/env_evidence.tscn` → `assets/final/env/evidence.png` | ⬜ |
| Cahaya sinar senter (`Player/FlashlightLight/Light`: PointLight2D, tekstur = gradient radial; `Beam` = sprite sinar opsional) | Tekstur cahaya senter (mask radial) | `scenes/characters/player.tscn` → `assets/final/effects/flashlight_light.png` | ⬜ |
| Panel UI objektif (`ui_objectives.tscn`) | Skin HUD objektif final | inline `scenes/hud/ui_objectives.tscn` → `assets/final/ui/objectives_panel.png` | ⬜ |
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
| Menu pause (`scenes/ui/ui_pause.tscn`, Panel + Button) | Skin pause final | inline di `scenes/ui/ui_pause.tscn` → `assets/final/ui/pause_menu.png` | ⬜ |
| Menu simpan/muat (`scenes/ui/ui_save_menu.tscn`, Panel + Label + Button + ConfirmationDialog; daftar slot dibangun runtime) | Skin panel simpan/muat | inline `scenes/ui/ui_save_menu.tscn` → `assets/final/ui/save_menu.png` | ⬜ |
| Popup input nama (`scenes/ui/ui_name_input.tscn`, Panel + Label + LineEdit + Button) | Skin popup nama | inline `scenes/ui/ui_name_input.tscn` → `assets/final/ui/name_input.png` | ⬜ |
| Cutscene prolog isometrik (`scenes/levels/lvl_prolog.tscn`: `TileMapLayer` rumput + jalan/terminal/rumah/pohon `Polygon2D`; bus `AnimatedSprite2D` dari `assets/bus/`; `player.tscn`, `npc_ibu.tscn`) | Latar isometrik final + terminal/rumah + sprite masuk Disa & Ibu | inline di `scenes/levels/lvl_prolog.tscn` → `assets/final/ui/story_prolog.png` (+ aset env final) | ⬜ |
| Overlay asap/kabut prolog (`scenes/environment/env_fog_overlay.tscn`, `ColorRect` + shader fbm inline, `CanvasLayer` layer 1) | Layer kabut/asap final (mis. `AnimatedSprite2D`/tekstur asap) | inline di `scenes/environment/env_fog_overlay.tscn` → `assets/final/env/fog_overlay.png` | ⬜ |
| Ilustrasi epilog (`scenes/levels/lvl_epilog.tscn`, ColorRect + Label) | Ilustrasi cerita epilog/pemulihan hutan | inline di `scenes/levels/lvl_epilog.tscn` → `assets/final/ui/story_epilog.png` | ⬜ |
| Kartu fakta karhutla (`scenes/ui/ui_fact_card.tscn`, Panel + Label) | Skin kartu fakta | inline di `scenes/ui/ui_fact_card.tscn` → `assets/final/ui/fact_card.png` | ⬜ |
| Layar akhir "TAMAT" (`scenes/ui/ui_end_screen.tscn`) | Skin layar akhir | inline di `scenes/ui/ui_end_screen.tscn` → `assets/final/ui/end_screen.png` | ⬜ |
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
| Ringkasan run (`scenes/ui/ui_end_summary.tscn`: ColorRect + Label/Button) | Skin layar ringkasan + ikon statistik | inline `scenes/ui/ui_end_summary.tscn` → `assets/final/ui/end_summary.png` | ⬜ |
| Varian teks epilog A/B/C (`data/dialog/epilog_{a,b,c}.dialogue`) | Teks epilog final (3 tingkat pemulihan) | `data/dialog/` (Game Research) | ⬜ |
| Rumah desa (9 varian) `scenes/environment/env_house.tscn` | Sprite rumah isometrik final (9 varian) | `assets/buildings/Variant_Rumah.png` (lembar 3×3), `assets/buildings/Rumah_1.png` (tunggal) | ✅ |
| Halte bus desa `scenes/environment/env_bus_station.tscn` | Sprite halte/terminal final | `assets/buildings/bus_station.png` | ✅ |
| Props desa: tong `env_barrel.tscn`, peti `env_crate.tscn` | Sprite props final | `assets/buildings/barrel.png` (tong region `3,2,60,94`; peti region `80,31,67,82`) | ✅ |
| Props desa: api unggun `env_campfire.tscn`, kursi `env_chair.tscn`, pagar `env_fence_1/2.tscn`, jerami `env_hay.tscn`, lampu `env_lamp.tscn`, kotak surat `env_mailbox.tscn`, orang-orangan `env_scarecrow.tscn` | Sprite props final | `assets/buildings/{campfire,chair,fence1,fence2,hay,lamp,mailbox,scarecrow}.png` | ✅ |
| Pohon statis 5 varian `scenes/environment/env_tree.tscn` (`variant` 0–4, tanpa animasi) | Sprite pohon final (menggantikan baris "Pohon asli (3 jenis)") | `assets/Plants/Pohon.png` (5 sel 138×213) | ✅ |
| Semak bersembunyi `scenes/environment/env_bush.tscn` (2 varian: polos + berbuah via `variant`) | Sprite semak final (menggantikan baris "Semak") | `assets/Environments/bush2.png` (polos), `bush1.png` (berbuah) | ✅ |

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

## Catatan 2026-12-06 (mekanik kelaparan + stamina)
- **Bar Kelaparan & Stamina** dibangun **runtime** di `scripts/ui_hud.gd` (dua `ProgressBar` + `Label` bawaan, ditambahkan ke `Panel` HUD saat `_ready`); tidak ada berkas gambar baru. Bar hanya tampil saat `GameState.survival_enabled` (level hutan `lvl_1`/`lvl_2`/`lvl_3`). Baris tabel "Bar Kelaparan & Stamina (HUD)" di atas, target skin final `assets/final/ui/hud_survival.png`.
- **Node `SurvivalNeeds`** (`scenes/system/survival_needs.tscn`) tidak punya visual sendiri; hanya logika. Tidak ada aset baru.
- Teks label `Kelaparan %d%% — makan perbekalan!` dan `Stamina %d%% (lelah)` adalah placeholder fungsional; skin/ikon final menyusul.

## Catatan 2026-12-07 (sistem halusinasi)
- **Label indikator Halusinasi** dibangun **runtime** di `scripts/ui_hud.gd` (`Label` bawaan, teks `[PLACEHOLDER — Game Research] Halusinasi %d%%`); tidak ada berkas gambar baru. Hanya tampil di level hutan saat intensitas > 0.
- **HallucinationDirector** (`scenes/system/hallucination_director.tscn`) tidak punya visual sendiri; musuh ekstra memakai scene `enemy_patrol.tscn` yang sudah ada. Tidak ada aset baru.
- Penggelapan halusinasi memakai `CanvasModulate` (`env_darkness`), bukan aset gambar.

## Catatan 2026-12-07 (aset Ibu: idle depan + potret dialog)
- **Idle depan Ibu** `scenes/characters/npc_ibu.tscn`: animasi `idle_down` diganti 2 frame dari `assets/Ibu/Idle-front-animated.png` (2 `AtlasTexture` pada `AnimatedSprite2D`; `autoplay="idle_down"`); 7 arah lainnya tetap dari `assets/Ibu/StepMom.png`. Tidak ada node baru (tanpa `ColorRect`/`Label` lagi).
- **Potret dialog Ibu** `data/portraits.tres`: 4 `AtlasTexture` dari kuadran `assets/Ibu/Portrait.png` (611×611): TL=`flat`, TR=`happy`, BL=`angry`, BR=`confused`. Dipakai baris dialog lewat tag `[#portrait=...]`; Disa tetap punya potretnya sendiri.
- Aset `assets/Ibu/` dipakai apa adanya (belum `assets/final/`), mengikuti aset user lain; baris tabel "NPC Ibu" di atas tetap ⬜ sampai dipindah ke `assets/final/npc/`.
- **Jendela potret balon** (berlaku **semua** karakter): `PortraitFrame` di `scenes/ui/ui_dialogue_balloon.tscn` digeser kanan (`offset_left` 44→70, `offset_right` 237→257) agar pas dengan jendela potret pada artwork `assets/HUD/Box dialog2.png`; tinggi bingkai (30..193) tidak diubah.

## Catatan 2026-12-07 (NPC warga + Rasman + tunas sawit)
- **Warga desa (NPC dasar)** `scenes/characters/npc_warga_laki.tscn` + `npc_warga_cewe.tscn`: `AnimatedSprite2D` 8 arah dari `assets/NPC/NPCLaki.png` (pria) dan `assets/NPC/NPCCewe.png` (wanita) — sama 1536×1024, region `Rect2(22+384·col, {0|503}, 377, 464)`, `position (0,-19.3)`, `scale 0.085`; idle sekali-frame per arah (aset masih lembar besar, belum `assets/final/`). Tidak ada `ColorRect`/`Label` (disembunyikan/`visible=false`).
- **Rasman** `scenes/characters/npc_shop.tscn`: sprite placeholder `ColorRect`/`Label` diganti `AnimatedSprite2D` 8 arah dari `assets/Rasman/Rasman-Idle.png` (1536×1024, layout sama). Dipakai di koridor `lvl_pre_l1` (muncul setelah sawit dicabut) dan sebagai `Shop` di `lvl_village`.
- **Tunas sawit** `scenes/levels/lvl_pre_l1.tscn`: `env_palm_oil.tscn` dengan `ColorRect`/`Label` bawaan disembunyikan + `Sprite2D` anak bertekstur `assets/Plants/Tunas Sawit.png` (`offset (0,-56)`, `scale 0.45`); setelah dicabut muncul `env_soil_patch` bawaan.
- **Potret dialog** `data/portraits.tres`: penambahan `Rasman/flat` (`assets/Rasman/Portrait_.png`), `Warga Laki/flat` (`assets/NPC/NPCLaki-Portrait.png`), `Warga Cewe/flat` (`assets/NPC/NPCCewe-Portrait.png`). Semua aset user dipakai apa adanya (belum `assets/final/`).
- **Koridor pra-Level-1** latar masih placeholder (`ColorRect` tanah/jalan + `env_tree`); tileset hutan final menyusul.

## Catatan 2026-12-07 (implementasi audio + revisi NPC/dialog)
- **Berkas audio user kini dipakai** (sebelumnya slot kosong). `scenes/system/audio_cues.tscn` mengisi slot SFX: `plant`=`assets/sfx/digging-dirt.mp3`, `sapling_trampled`=`Walk Dirt - Sound Effect for editing.mp3`, `damage`=`Taking an Eye Sound Effect.mp3`, `forest_health`=`Item Pickup Sound Effects - 10 Variations (Royalty-Free).mp3`, `phase_change`=`Creepy Whoosh (Horror Sound) - Sound Effect for editing.mp3`, `objectives_complete`=`Map Writing Tip (PC Version) Sound Effect.mp3`, `ritual_completed`=`Demonic Woman Scream (Horror Screech) - Sound Effect for editing.mp3`, `boss_defeated`=`Horror Laugh (Low Pitched) - Sound Effect for editing.mp3`, `guardian_sign`=`Creepy Forest Sting - Sound Effect for editing.mp3`, `guardian_attack`=`Tense Horror Ambience (Fast Violin Strike Noise) - Sound Effect for editing.mp3`, `flashlight`=`flashlight-switch-102792.mp3`. Cabut sawit = `assets/sfx/Chopping Tree - Sound Effect.mp3` (dipasang di `env_palm_oil.tscn` `pull_sfx`, **bukan** lagi lewat cue global).
- **Langkah kaki**: `scenes/characters/player.tscn` `footstep_sfx`=`assets/sfx/Footsteps Sand Sound Effect.mp3` (di `player.gd`, dibuat runtime).
- **BGM menu**: `assets/bgm/BGM_JAZZ_HORROR.wav` di `ui_main_menu.tscn` (`music_stream`), import diubah `edit/loop_mode=1` (berulang). Level lain **tanpa** BGM/ambient.
- **SFX ketik dialog**: `assets/sfx/dialogue_type_tick.wav` (**baru**, potongan 11 ms dari `assets/sfx/Pixel game text dialogue sound effect.mp3` memakai `atrim`+fade) dipakai balon dialog (`ui_dialogue_balloon.tscn` `type_sfx`) — satu tick per huruf. Berkas aslinya berisi deretan tick panjang, jadi tidak dipakai utuh.
- **Belum dipakai**: `assets/sfx/ganti baterai.mp3`, `schorsch1964-night-atmosphere-with-crickets-374652.mp3` (lihat AS-135/AS-136).
- **Sprite NPC desa**: `lvl_village` `NpcMission`/`NpcWage` memakai `npc_warga_laki.tscn`/`npc_warga_cewe.tscn` (`assets/NPC/NPCLaki.png`/`NPCCewe.png`) — tidak ada lagi NPC tanpa sprite di desa.
- **Dialog koridor**: monolog pembuka (`data/dialog/pre_l1_monolog.dialogue`) + dialog terkejut (`pre_l1_surprise.dialogue`) baru; teks `[PLACEHOLDER — Game Research]`. Ibu MC disebut "Viona" oleh NPC lain.

## Catatan 2026-12-07 (perbaikan SFX "kebablasan")
- **Tidak ada aset dipotong/hilang.** Perbaikan dilakukan di kode: `scripts/player.gd` menghentikan SFX langkah saat pemain berhenti; `scripts/env_palm_oil.gd` memutar **satu tebasan** (`pull_sfx_start`/`pull_sfx_duration`); `scripts/audio_cue.gd` memotong tiap cue ke satu variasi lewat `DEFAULT_SFX_BOUNDS` + token `_play_id`. Batas tiap cue memakai **berkas asli** dan bersifat **provisional**.
- **Berkas baru:** `assets/sfx/dialogue_type_tick.wav` (satu tick SFX ketik dialog; hasil potongan dari paket `Pixel game text dialogue sound effect.mp3`).
- **Dialog ulang Ibu:** `data/dialog/prolog2_ibu_after.dialogue` (**baru**) — Ibu mengarahkan Disa ke utara (investigasi pertama); dipakai `lvl_prolog2` `Ibu` untuk interaksi ulang (tanpa prompt nama).
- Semua teks baru masih `[PLACEHOLDER — Game Research]`; potret memakai `confused`/`flat`/`angry` yang sudah ada di `data/portraits.tres`.

## Catatan 2026-12-07 (spawn Prolog 2 + label gerbang)
- **Papan penunjuk gerbang tidak dipakai lagi**: `scenes/environment/env_level_gate.tscn` masih punya node `SignBoard` (`ColorRect` cokelat) + `SignLabel`, tetapi `sign_text` default kini `""` sehingga keduanya `visible=false`. Node tidak dihapus (bisa dipakai lagi bila papan penunjuk jadi dipakai). Zona `Zone`/`ZoneEdge` (diamond hijau) tetap tampil.
- **Spawn Prolog 2** disamakan dengan awal jalur auto-walk `(-515,-198)`; tidak ada aset baru.

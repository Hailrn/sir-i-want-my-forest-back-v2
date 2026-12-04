# Player Animation + Sprint + Flashlight/Battery + HUD Hotbar

Dokumen kerja (task + progress + hasil) untuk penyesuaian yang diminta user setelah
Handover. Basis: `AGENTS.md`. Karena ini penambahan fitur di luar prompt asli, semua
keputusan baru dicatat di `DECISIONS.md` dan semua teks cerita memakai penanda
`[PLACEHOLDER — Game Research]`.

## 1. Lingkup (dari permintaan user)
1. Player memakai animasi sesuai arah (8 arah) dan sesuai gerak (idle/walk).
2. `InteractionArea` menyesuaikan: bagian **depan** karakter jangkauannya lebih besar.
3. Mekanik **jongkok diganti sprint** (tahan tombol = lebih cepat, lebih berisik, lebih
   mudah terdeteksi). Tombol lama `crouch` (Ctrl/Shift) dipakai ulang sebagai `sprint`.
4. **Senter** sebagai equipment (item permanen di inventory) + toggle tombol **F** +
   mekanik **baterai** (item dibeli di Rasman). Isi ulang = **tahan R** dengan progress
   bar di atas karakter; bisa juga dari layar inventory.
5. **HUD hotbar 6 slot** di bawah-tengah: pilih slot dengan tombol **1–6**, pakai item
   terpilih dengan **R**; urutan slot bisa diatur di layar inventory.
6. Rasman **memberi senter saat pertama kali bertemu** (+ dialog baru).
7. Catat task/progress dan dokumentasikan hasil.

## 2. Keputusan desain (lihat juga DECISIONS.md)
- Set animasi: `flashlight_*` saat senter menyala, `idle_*`/`walk_*` saat mati.
- Interaksi depan: area digeser maju searah hadap (`interaction_forward_offset`).
- Sprint: `sprint_speed_multiplier` (default 1.6), `noise_radius_sprint` (default 96),
  deteksi patroli ×`detection_sprint_multiplier` (1.5), radius dengar ×
  `hear_radius_sprint_multiplier` (1.4), kericuhan naik lebih besar.
- Senter: daya (`flashlight.charge_max`) terkuras saat menyala; baterai memulihkan
  `battery_restore` saat isi ulang tuntas (`recharge_duration` detik tahan R).
- Senter tidak dijual di toko (tanpa `price`); baterai dijual dengan harga tetap
  (`12`) yang ditetapkan developer.
- Hotbar memetakan **6 prototipe item** sesuai `hotbar_order` (default urutan
  `data/items/items.json`). Item yang belum dimiliki tampil sebagai slot kosong.

## 3. Status task
| # | Task | File utama | Status |
|---|---|---|---|
| 1 | Animasi arah + idle/walk + set senter | `scripts/player.gd` | ✅ |
| 2 | InteractionArea depan lebih besar | `scripts/player.gd`, `scenes/characters/player.tscn` | ✅ |
| 3 | Jongkok → sprint (player, stealth, kericuhan, balance, tutorial, opsi) | `player.gd`, `enemy_patrol.gd`, `game_state.gd`, `balance.json`, `tutorial.json`, `ui_options.gd` | ✅ |
| 4 | Senter + baterai di GameState (daya, isi ulang, sinyal) | `game_state.gd`, `balance.json` | ✅ |
| 5 | Item `senter` + `baterai` | `data/items/items.json` | ✅ |
| 6 | Input map baru (F, R=use_item, 1–6) | `project.godot` | ✅ |
| 7 | HUD hotbar 6 slot + progress isi ulang + indikator daya | `ui_hud.gd`, `scenes/hud/ui_hud.tscn` | ✅ |
| 8 | Rasman memberi senter (dialog + grant) | `npc_shop.gd`, `scenes/characters/npc_shop.tscn`, `data/dialog/rasman_first.dialogue` | ✅ |
| 9 | Inventory: pakai item + atur urutan hotbar | `ui_inventory.gd`, `scenes/ui/ui_inventory.tscn` | ✅ |
| 10 | Dokumentasi (DECISIONS, PROGRESS, tutorial) | `DECISIONS.md`, `PROGRESS.md` | ✅ |

## 4. Pemetaan tombol akhir
| Tombol | Aksi | Catatan |
|---|---|---|
| WASD / panah | Gerak 8 arah | animasi `idle_*`/`walk_*` |
| Ctrl / Shift | **Sprint** (tahan) | lebih cepat, lebih berisik, mudah terdeteksi (pengganti jongkok) |
| F | Senter nyala/mati | butuh item `senter` & daya > 0 |
| R | Pakai item slot terpilih | tahan pada slot baterai = isi ulang (progress bar) |
| 1–6 | Pilih slot hotbar | highlight kuning pada slot aktif |
| Q | Obat cepat (dipertahankan) | pintasan lama |
| Tab | Inventory | tombol Pakai + ▲/▼ atur urutan hotbar |
| E | Interaksi | area interaksi digeser ke depan |

## 5. Nilai default baru (`data/balance.json` §`flashlight`)
| Kunci | Nilai | Arti |
|---|---|---|
| `charge_max` | 100.0 | daya maksimum senter |
| `drain_per_sec` | 1.5 | pengurasan daya saat menyala |
| `battery_restore` | 50.0 | daya dipulihkan per 1 baterai |
| `recharge_duration` | 3.0 | detik menahan R untuk satu baterai |

Harga `baterai` = **12** (tetap, dipilih agent; dapat diubah user) di
`data/items/items.json`. `senter` **tanpa** `price` sehingga tidak muncul di toko.

## 6. Hasil verifikasi (2026-12-03)
| Butir | Hasil |
|---|---|
| Parse/import seluruh proyek (`godot --headless --editor --quit`) | ✅ exit 0, **tidak ada** SCRIPT ERROR/Parse Error (hanya warning `TileSetAtlasSource` dari tileset WIP user) |
| `run_project` `scenes/levels/lvl_1.tscn` + `get_debug_output` | ✅ `errors=[]` |
| `run_project` `scenes/levels/lvl_village.tscn` + `get_debug_output` | ✅ `errors=[]` |
| `run_project` `scenes/ui/ui_main_menu.tscn` + `get_debug_output` | ✅ `errors=[]` |
| Animasi 8 arah cocok dengan nama di `player.tscn` | ✅ 32 animasi (`idle/walk/flashlight_idle/flashlight_walk` × 8 arah) |
| Screenshot | ❌ tidak tersedia (MCP tanpa tool screenshot; tidak ada akses `grim`/`import`) — bukti berupa log teks |
| Log ringkas | `docs/logs/23_player_flashlight_hotbar.txt` |

## 7. Catatan & asumsi sementara
- **Panel HUD** ditinggikan (`offset_bottom` 288 → 336) secara runtime untuk memuat
  indikator daya senter; node `Panel` di `ui_hud.tscn` tidak diubah permanen.
- **Hotbar** dibuat runtime (HBoxContainer 6 `Panel`+`Label`) agar `ui_hud.tscn` tidak
  perlu struktur node baru; urutan default = urutan kunci `data/items/items.json`.
- **Progress isi ulang** diposisikan via world→screen (`get_canvas_transform()`),
  bukan node world-space, agar tetap stabil dengan `Camera2D.zoom = 3.585`.
- **Sprint** memakai set animasi `walk_*`/`flashlight_walk_*` (tidak ada set khusus
  sprint di aset).
- **Cahaya senter:** node `Player/FlashlightLight` (`Node2D`) berisi `Light`
  (`PointLight2D`, tekstur = `GradientTexture2D` radial yang bisa diganti aset final) dan
  `Beam` (`Sprite2D`, slot sprite sinar opsional — tampil bila teksturnya diisi).
  `player.gd` menampilkan/menyembunyikan mengikuti `GameState.flashlight_on`, lalu
  menempatkan + memutar ke arah hadap; kecerahan meredup mengikuti daya baterai. Tuning
  lewat `@export` grup **Flashlight** pada node Player (`flashlight_forward_offset`,
  `flashlight_rotation_offset_deg`, `flashlight_light_color`, `flashlight_light_energy`,
  `flashlight_light_scale`, `flashlight_beam_scale`).
- **PointLight2D didukung renderer Compatibility** (Godot 4.7.2) — diverifikasi dengan
  screenshot (OFF gelap → ON terang). Agar gelap terasa nyata, `lvl_1`/`lvl_2` memakai
  `EnvDarkness` (`CanvasModulate`, §`phase_modulate`) sehingga cahaya senter dijumlahkan
  di atas gelap; MALAM sengaja tidak pekat (`#4a5578`) agar tetap terlihat tanpa senter.
  Bagian "bukan PointLight2D" pada D-021 **digantikan** oleh D-023.
- Semua teks baru memakai penanda `[PLACEHOLDER — Game Research]`.
- **WIP user** (`project.godot`, `scenes/characters/player.tscn`, `assets/Disa/`,
  `scenes/levels/lvl_sprint1_demo.tscn`, `scenes/levels/lvl_village.tscn`, `assets/isometric tiles/`)
  ikut di-commit bersama perubahan agent di branch baru `adjustment` (permintaan user
  2026-12-03); tidak ada push ke `main`.

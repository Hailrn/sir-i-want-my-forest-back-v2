# DECISIONS.md — Sir I want my forest back

Keputusan berstatus 🔒 **tidak boleh diubah agent**. Agent hanya boleh menambah entri baru (status 🟡 Diusulkan) dan menunggu persetujuan user.

| ID | Keputusan | Alasan | Status | Tanggal |
|---|---|---|---|---|
| D-001 | Godot 4.7.2 stable, Flatpak, Fedora 44 | Dikunci user | 🔒 | |
| D-002 | MCP: Coding-Solo/godot-mcp via opencode | Dikunci user | 🔒 | |
| D-003 | Isometrik: TileMapLayer bawaan + Y-sort; Iso & Orbit hanya referensi | Tanpa dependensi berat | 🔒 | |
| D-004 | Ukuran tile isometrik 64×32 (rasio 2:1), `tile_shape = isometric` | Standar; ubah hanya setelah tanya user | 🟡 Perlu konfirmasi | |
| D-005 | Dialog: Dialogue Manager; sumber dialog berupa `data/dialog/*.dialogue` | Format native addon; tetap data-driven | 🟡 Perlu konfirmasi (user menyebut JSON) | |
| D-006 | Inventory: GLoot; prototypes JSON di `data/items/` | Dikunci user | 🔒 | |
| D-007 | Stealth manual: Area2D + RayCast2D | Tidak ada addon dominan | 🔒 | |
| D-008 | Placeholder via `@export var texture: Texture2D`, default ColorRect/Label/icon.svg | Mudah di-swap | 🔒 | |
| D-009 | Prefix: `ui_`, `lvl_`, `npc_`, `env_` (+ `enemy_`, `boss_` untuk musuh) | Konvensi user + perluasan minimal | 🟡 Perlu konfirmasi prefix tambahan | |
| D-010 | Autoload wajib: `GameState`, `SignalBus`, `SceneManager`, `SaveManager` (stub) | Dikunci user | 🔒 | |
| D-011 | Parameter keseimbangan di satu file `data/balance.json` | GDD §10 (mitigasi risiko playtest) | 🔒 | |
| D-012 | Aturan fail: currency tidak berkurang; item terakhir dibeli tetap; progres level direset (GDD §4.2) | GDD | 🔒 | |
| D-013 | Pergerakan isometrik: input 8 arah dinormalisasi lalu sumbu Y diskalakan 0.5 | Tampak isometrik 2:1 | 🟡 Perlu konfirmasi | |
| D-014 | Penjaga hutan: 1 skrip + `data/guardians.json` berisi varian (Kuntilanak/Genderuwo/Pocong + 1 boss placeholder) | Hantu final belum diputuskan Game Research (GDD §13.2) | 🟡 Perlu konfirmasi | |
| D-015 | Judul game: "Sir I want my forest back" (menggantikan "Penjaga Rimba") | Revisi user | 🔒 | |

## Asumsi Sementara (diisi agent; harus ditinjau user)
| ID | Asumsi | Prompt | Status |
|---|---|---|---|
| | | | |

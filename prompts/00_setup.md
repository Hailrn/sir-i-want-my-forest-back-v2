> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 00 — Setup Sprint 0
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, docs/GDD.md §1, §2, §8, §11. (Prasyarat manusia: lima file dokumentasi sudah disalin ke root repo dan GDD ke `docs/GDD.md`. Jika `docs/GDD.md` tidak ada, **tanya user**, jangan membuat sendiri.)
**Prerequisite:** tidak ada (ini prompt pertama). Manusia sudah memasang Dialogue Manager dan GLoot di `addons/` (atau menjawab bahwa belum; lihat "Asumsi & pertanyaan terbuka").
**Tugas:** Sprint 0 dalam 8 langkah. Bila melebihi 45 menit, berhenti di akhir langkah yang selesai, commit, dan laporkan langkah berikutnya.
1. **MCP smoke test:** panggil `get_godot_version` (harus 4.7.x), `list_projects`, `get_project_info`. Laporkan daftar tool MCP yang benar-benar tersedia dan bandingkan dengan AGENTS.md §5; jika berbeda, usulkan koreksi (jangan edit sendiri).
2. **Git:** `git init` bila belum; buat branch `feat/setup`; buat `.gitignore` (isi minimal: `.godot/`, `builds/`, `*.tmp`, `export_credentials.cfg`, `.mcp/` bila ada).
3. **Struktur folder** (tambahkan `.gitkeep` di folder kosong): `scenes/`, `scripts/`, `autoload/`, `assets/placeholders/`, `assets/final/{characters,npc,enemies,env,tiles,ui,items,audio}/`, `data/dialog/`, `data/items/`, `docs/`, `docs/logs/`, `prompts/`. Salin berkas prompt ke `prompts/` bila belum ada.
4. **project.godot:** `config/name="Sir I want my forest back"`, resolusi dasar 1280×720 (stretch mode `canvas_items`), renderer Forward+ atau Compatibility (tanya user bila ragu; catat), tetapkan main scene ke `scenes/lvl_hello.tscn`.
5. **Autoload stub** di `autoload/`: `game_state.gd` (variabel kosong: `forest_health`, `currency`, `sanity`, `hp`, `phase`, `current_level`), `signal_bus.gd` (hanya deklarasi sinyal awal: `dialog_started`, `dialog_ended`, `phase_changed`, `noise_emitted`, `player_spotted`), `scene_manager.gd` (fungsi `change_scene(path: String)` stub yang hanya `print`), `save_manager.gd` (fungsi `save_game()`/`load_game()` stub yang hanya `print`). Daftarkan ke project.godot dengan nama `GameState`, `SignalBus`, `SceneManager`, `SaveManager`.
6. **Hello world:** `scenes/lvl_hello.tscn` (root `Node2D`) berisi `Label` "Sir I want my forest back — Hello" dan `ColorRect` latar. Buat via `create_scene` + `add_node`.
7. **Dokumentasi:** pastikan AGENTS/PROGRESS/DECISIONS/ASSETS/BUGS ada; tambahkan aset placeholder yang dibuat ke ASSETS.md; catat versi Godot dan hasil smoke test di `docs/logs/00_setup.txt`.
8. **Addon:** cek `addons/` apakah Dialogue Manager dan GLoot ada dan bisa diaktifkan di 4.7.2 (hanya cek dan aktifkan; jangan unduh tanpa izin user). Laporkan status kompatibilitas.
**File yang boleh disentuh:** semua file baru di root (`.gitignore`, 5 dokumen), `project.godot`, `autoload/*`, `scenes/lvl_hello.tscn`, `docs/logs/*`, `.gitkeep`.
**JANGAN:** menulis logika game, membuat scene selain `lvl_hello`, menambah autoload di luar empat yang disebut, mengunduh addon tanpa izin, push ke `main`.
**DoD:** (a) `get_godot_version` menampilkan 4.7.x; (b) 4 autoload terdaftar dan terbaca tanpa error; (c) struktur folder lengkap; (d) `run_project` menampilkan `lvl_hello` tanpa error; (e) semua dokumen ada; (f) commit awal ada di `feat/setup`.
**Verifikasi MCP:** `get_godot_version`, `get_project_info`, `run_project`, `get_debug_output`, `stop_project`; simpan log (dan screenshot bila bisa).
**Update dokumentasi:** PROGRESS.md (00 → ✅), ASSETS.md, BUGS.md bila ada.
**Git:** branch `feat/setup`, commit `feat(setup): init project, autoload stubs, hello world`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

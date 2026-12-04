# AGENTS.md — Sir I want my forest back

> File ini wajib dibaca agent di awal SETIAP prompt. Jika ada konflik antara prompt dan file ini, berhenti dan tanya user.

## 1. Ringkasan Proyek
**Sir I want my forest back** adalah game stealth-survival isometrik 2D (Godot 4.7.2) tentang Disa, perempuan muda yang pulang kampung dan mendapati hutannya dibakar untuk kebun sawit ilegal yang dibekingi oknum aparat. Pemain menyelidiki secara diam-diam, mencabut sawit, menanam kembali pohon asli, menghindari patroli dan penjaga hutan (hantu) yang juga menyerang jika pemain ceroboh, lalu menghadapi makelar di Level 3 lewat ritual sesajen. Struktur: prolog + 3 level + epilog, ±30 menit. Mekanik inti: gerak 8 arah, stealth (kerucut pandang), cabut/tanam + Forest Health, sanity/HP, inventory terbatas, shop NPC, siklus siang/malam/pagi. Visual saat ini **placeholder**; aset hand-drawn menyusul. Target: Windows + Linux. Konten game berbahasa Indonesia; kode berbahasa Inggris. Sumber kebenaran desain: `docs/GDD.md`.

## 2. Aturan Teknis
- **Engine:** Godot 4.7.2 stable (Flatpak, Fedora 44). Perintah CLI: `flatpak run org.godotengine.Godot` (alias ke `godot` bila ada). Bahasa: GDScript dengan static typing (`var x: int`, `func f() -> void`).
- **MCP:** Coding-Solo/godot-mcp (sudah terhubung via opencode). Lihat §5.
- **Isometrik:** `TileMapLayer` bawaan + Y-sort (`y_sort_enabled`). Tanpa addon berat. Iso & Orbit hanya referensi.
- **Dialog:** Dialogue Manager (nathanhoad/godot_dialogue_manager).
- **Inventory:** GLoot (Zehir/gloot), prototypes JSON.
- **Stealth:** manual (Area2D + RayCast2D).
- **Addon:** agent boleh memverifikasi kompatibilitas dengan 4.7.2 dan mengusulkan alternatif, tetapi **tanya user sebelum mengganti**.
- **Placeholder policy:** semua sprite memakai `@export var texture: Texture2D`. Default: `ColorRect` + `Label` atau `icon.svg`. Jangan hardcode path tekstur di logika.
- **Data-driven:** dialog di `data/dialog/`, item di `data/items/`, parameter keseimbangan di `data/balance.json`. Jangan hardcode angka balancing atau teks game di skrip.
- **Autoload wajib (sejak Sprint 0):** `GameState`, `SignalBus`, `SceneManager`, `SaveManager` (stub). Autoload tambahan butuh persetujuan user dan dicatat di DECISIONS.md.
- **Struktur folder:** `scenes/{characters,enemies,environment,items,hud,ui,levels,system}/`, `scripts/`, `autoload/`, `assets/placeholders/`, `assets/final/`, `data/dialog/`, `data/items/`, `docs/`, `prompts/`.
- **Konvensi:** file `snake_case`; node `PascalCase`; prefix scene `ui_`, `lvl_`, `npc_`, `env_` (juga `enemy_`, `player` bila relevan, dicatat di DECISIONS.md D-009).
- **Bahasa:** teks game Indonesia; nama variabel, fungsi, node, file Inggris.

## 3. Alur Kerja Git & Timebox
- Satu branch per sprint/fitur besar: `feat/<scope-besar>` (lihat README_prompts.md untuk nama branch per prompt).
- **Commit per prompt yang lolos DoD.** Format: `feat(<scope>): <pesan>`; bug: `fix(<scope>): <pesan>`; docs: `docs: <pesan>`.
- **Push hanya ke branch fitur. JANGAN push/merge ke `main`.** Merge ke main dilakukan manusia setelah review di akhir sprint.
- **Timebox: 45 menit per prompt.** Jika terlampaui: stop, commit hanya yang sudah lolos DoD (atau tidak commit sama sekali), laporkan.
- **Gagal 2x** pada DoD yang sama: stop total, tulis ke `BUGS.md`, jangan hapus atau ubah kode lain, laporkan.
- Header wajib di awal setiap prompt: *"Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut."*

## 4. Batasan (Wajib Dipatuhi)
1. **Jangan refactor** kode/scene di luar "File yang boleh disentuh" pada prompt.
2. **Jangan hapus** file, node, atau fungsi yang tidak dibuat prompt ini. Jika perlu dihapus, tanya user.
3. **Jangan tambah fitur** di luar spesifikasi prompt (termasuk "sekalian rapikan" dan "sekalian tambah").
4. **Jangan asumsi diam-diam.** Jika ambigu: berhenti dan tanya user. Jika terpaksa mengasumsi, catat di DECISIONS.md bagian "Asumsi Sementara" dan beri tahu user.
5. **Jangan ubah keputusan di DECISIONS.md** (status 🔒). Usulkan perubahan, jangan lakukan.
6. Jangan mengubah `project.godot` di luar yang diminta prompt (autoload, input map, main scene, display).
7. Jangan menulis konten cerita/fakta karhutla sendiri. Gunakan teks placeholder bertanda `[PLACEHOLDER — Game Research]`. Tim Game Research yang menulis dan memverifikasi isi final.
8. Jangan commit `.godot/`, build, atau file besar tidak perlu.
9. Jangan menyentuh addon (`addons/`) selain instalasi/aktivasi yang diminta.

## 5. Tool MCP yang Tersedia (Coding-Solo/godot-mcp)
> Diambil dari pengetahuan agent tentang repo; **verifikasi ulang di awal Prompt 00** dengan daftar tool yang benar-benar diekspos oleh server dan laporkan selisihnya.

| Tool | Fungsi |
|---|---|
| `launch_editor` | Membuka editor Godot untuk project |
| `run_project` | Menjalankan project (debug mode), menangkap output |
| `stop_project` | Menghentikan project yang sedang berjalan |
| `get_debug_output` | Mengambil output console/debug (error, warning, print) |
| `get_godot_version` | Versi Godot terpasang |
| `list_projects` | Mencari project Godot di sebuah direktori |
| `get_project_info` | Metadata project (nama, struktur, dsb.) |
| `create_scene` | Membuat file scene baru dengan node root bertipe tertentu |
| `add_node` | Menambah node ke scene yang ada (dengan properti) |
| `load_sprite` | Memuat tekstur ke node Sprite2D di scene |
| `save_scene` | Menyimpan scene (termasuk save-as varian) |
| `export_mesh_library` | Ekspor scene ke MeshLibrary (3D, biasanya tidak dipakai) |
| `get_uid` | Mengambil UID file (Godot 4.4+) |
| `update_project_uids` | Menyegarkan referensi UID dengan re-save resource |

**Catatan:** tidak ada tool MCP untuk screenshot atau export build. Screenshot hanya jika agent punya akses shell/OS (mis. `import`/`grim` atau menyimpan viewport via skrip debug); jika tidak, catat "screenshot tidak tersedia" dan sertakan log. Export build memakai CLI (`godot --headless --export-release`) di Prompt 17. Skrip `.gd`, `.tscn`, `.json`, `.dialogue` boleh ditulis langsung dengan tool file agent.

## 6. Verifikasi Wajib Setiap Prompt
1. `run_project` (atau `launch_editor` bila perlu inspeksi) pada scene yang relevan.
2. `get_debug_output`: **tidak boleh ada parse error atau runtime error** (warning boleh, tetapi catat).
3. Jika ada error: perbaiki dulu sebelum update dokumentasi dan commit.
4. `stop_project` setelah selesai.
5. Simpan log ringkas ke `docs/logs/<NN>_<nama>.txt` (dan screenshot ke `docs/logs/` bila bisa).
6. Laporkan hasil dalam format: ✅/❌ per butir DoD + ringkasan error yang ditemukan/diperbaiki.

## 7. Prosedur "How to Swap Assets" (Placeholder → Final)
1. Ilustrator menaruh file final di `assets/final/<kategori>/<nama_snake_case>.png` (kategori: `characters`, `npc`, `enemies`, `env`, `tiles`, `ui`, `items`, `audio`).
2. Cari baris aset di `ASSETS.md` (kolom Placeholder, Target Final, Path).
3. Buka scene terkait. Pada node yang memiliki `@export var texture: Texture2D`, tetapkan tekstur final lewat Inspector, atau ubah nilai default di skrip bila diminta. **Jangan** ubah logika.
4. Untuk `ColorRect`/`Label` placeholder: ganti dengan `Sprite2D`/`AnimatedSprite2D` hanya jika scene sudah menyediakan slot `texture`; jika belum, tanya user.
5. Untuk tileset: ganti `texture` pada `TileSetAtlasSource`; ukuran tile harus sama dengan DECISIONS.md D-004. Jika berbeda, tanya user.
6. Untuk audio: tetapkan `stream` pada `AudioStreamPlayer` (bus: `Music`, `SFX`, `Ambient`).
7. Jalankan scene dan cek `get_debug_output` serta tampilan visual.
8. Ubah Status di `ASSETS.md` menjadi ✅ dan commit: `chore(assets): swap <nama> to final`.

## 8. Prosedur Update Dokumentasi (Setelah DoD Lolos)
- **PROGRESS.md:** ubah status prompt (⬜ → 🚧 → ✅), isi kolom Catatan (tanggal, commit hash pendek, hal penting).
- **DECISIONS.md:** hanya **menambah** baris baru (D-0xx) bila keputusan arsitektur baru dibuat atas persetujuan user. Jangan mengubah entri 🔒.
- **ASSETS.md:** setiap placeholder baru wajib ditambah (Placeholder | Target Final | Path | Status ⬜).
- **BUGS.md:** setiap bug yang ditemukan tapi tidak diperbaiki di prompt ini ditambah (ID `BUG-NNN`). Bug yang diperbaiki diubah menjadi ✅ Fixed.
- Urutan: perbaiki error → update docs → commit → push ke branch fitur → laporan.

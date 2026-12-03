# HANDOVER.md — Sir I want my forest back

Dokumen penyerahan proyek (Prompt 17; disinkronkan Prompt 22). Terakhir diperbarui: 2026-12-01.

| Item | Nilai |
|---|---|
| Judul | **Sir I want my forest back** |
| Versi kandidat | **v1.0.0** (tag rilis hanya dibuat manusia) |
| Engine | **Godot 4.7.2 stable** (Flatpak `org.godotengine.Godot`, build `4.7.2.stable.flathub.ed1daf0bf`) |
| Renderer | Compatibility (`gl_compatibility`, D-018) |
| Resolusi dasar | 1280×720, stretch `canvas_items` |
| Platform target | Windows 10/11 x86_64, Linux x86_64 |
| Bahasa game | Indonesia (kode & nama variabel: Inggris) |
| Durasi | ±25–30 menit (prolog + 3 level + epilog) |
| Repo | branch rilis: `test/qa-final2` → merge ke `main` oleh manusia |

Status build: **sudah diekspor ulang** (Prompt 22) — Linux 74.324.360 B / Windows 109.954.136 B;
Linux diuji smoke (`[SMOKE] OK`, `debug_build=false`), Windows diekspor tetapi belum dijalankan di
mesin Windows. Uji tampilan/Windows oleh manusia: `docs/HUMAN_CHECK.md` + `docs/TEST_WINDOWS.md`.
Detail build: `docs/logs/22_build.txt`; laporan QA: `docs/QA_FINAL2.md`.

---

## 1. Cara menjalankan dari source

### Linux (mesin pengembangan)
```bash
cd /path/ke/sir-i-want-my-forest-back
flatpak run org.godotengine.Godot --path .              # jalan langsung (main scene: menu)
flatpak run org.godotengine.Godot --path . --editor     # buka editor
```
Bila ada alias `godot` (Flatpak) bisa dipakai: `godot --path .`.

### Windows
1. Pasang **Godot 4.7.2 stable** (64-bit, standard build).
2. Buka `project.godot` lewat Godot Project Manager → **Run** (F5).
3. Main scene sudah diset ke `scenes/ui/ui_main_menu.tscn`.

### Build hasil export
- Windows: `builds/windows/sir_i_want_my_forest_back.exe` (PCK tertanam, satu berkas).
- Linux: `builds/linux/sir_i_want_my_forest_back.x86_64` (PCK tertanam, satu berkas).
- Folder `builds/` **di-.gitignore** — hasil build tidak masuk Git.

---

## 2. Kontrol

| Aksi | Tombol |
|---|---|
| Gerak 8 arah | **WASD** / tombol panah |
| Jongkok (stealth) | **Ctrl** / **Shift** |
| Interaksi / cabut / tanam / ritual | **E** (tahan untuk aksi berdurasi) |
| Inventory | **Tab** |
| Pakai obat | **Q** |
| Pakai perbekalan | **R** |
| Pause | **ESC** |
| Layar penuh (semua scene) | **F11** |
| Lewati teks dialog | **X** (atau klik saat teks berjalan) |
| Lewati semua dialog | tombol **"Lewati semua"** di balon dialog |
| Opsi & aksesibilitas | tombol **"Opsi"** di menu utama / menu pause |
| Lanjut dialog | **E** / klik / **Enter** |
| Pilih respons dialog | klik / **Enter** / **W**/**S** + **Enter** |

Debug (hanya build **debug**, tidak ada di build rilis): **F9** = kurangi sanity.

Setelan pemain (volume Master/Music/SFX/Ambient, layar penuh, skala UI 100/125/150, kurangi getar
kamera, petunjuk kontekstual, keterangan suara, kecepatan teks dialog) disimpan di
`user://settings.cfg` dan dimuat saat boot (`SceneManager._ready`). Berkas rusak/hilang otomatis
kembali ke default. Menu pause meminta konfirmasi sebelum kembali ke menu utama (progres run hilang);
pause diblokir selama dialog, toko terbuka, atau transisi fade berjalan.

---

## 3. Struktur proyek

```
project.godot              konfigurasi (autoload, input map, main scene, resolusi)
export_presets.cfg         preset export Windows Desktop + Linux (Prompt 17)
icon.svg                   ikon placeholder export
autoload/                  GameState, SignalBus, SceneManager, SaveManager (stub), DialogueManager (addon)
addons/                    dialogue_manager (4.2.0), gloot (3.0.2)
scenes/                    semua scene: lvl_* (alur), ui_* (UI), env_* (objek), npc_*, enemy_*, boss_*, player
scripts/                   skrip gameplay/UI (GDScript, static typing)
data/
  balance.json             SEMUA parameter balancing (D-011)
  levels.json              id level -> path scene
  levels/lvl_1_objectives.json, lvl_2_objectives.json
  guardians.json           varian penjaga hutan (D-014)
  items/items.json         protoset item GLoot
  dialog/*.dialogue        naskah dialog (Dialogue Manager)
  facts/karhutla.json      3 kartu fakta (masih placeholder)
assets/placeholders/       aset placeholder (tile isometrik)
assets/final/              tujuan aset final (belum diisi)
docs/                      GDD, QA, log verifikasi, dokumen penyerahan
prompts/                   spesifikasi prompt per sprint (README_prompts.md)
```

Alur scene: `ui_main_menu` → `lvl_prolog` → `lvl_village` → `lvl_1` → desa → `lvl_2` → `lvl_3`
→ `lvl_epilog` → `ui_end_screen` (dan `lvl_boss_defeat` untuk jalur kalah boss).
Pintu Level 2 dan Level 3 juga tersedia di desa; pintu Level 3 di desa **tidak di-gate**
(jalur uji/cepat, AS-056).

### Yang sengaja belum ada
- **Save/load**: `SaveManager` masih stub. Permainan dirancang selesai dalam satu sesi.
- **Audio**: belum ada berkas audio; SFX/musik memakai slot `AudioStream` yang masih kosong.
- **Kamera pengintai + rekaman** dan **alert meter/baterai** (GDD §6 Should) tidak dikerjakan.
- Scene uji Sprint 0–2 (`lvl_hello`, `lvl_test_iso`, `lvl_test_a`, `lvl_test_b`,
  `lvl_sprint1_demo`, `env_interact_dummy`) masih ada untuk referensi; tidak dipakai alur utama.

---

## 4. Aset placeholder yang belum di-swap

**Semua visual & audio masih placeholder** (41 baris di `ASSETS.md`, semuanya ⬜). Ringkas:

| Kategori | Contoh placeholder saat ini | Target final |
|---|---|---|
| Karakter | `ColorRect` + `Label` "DISA" (inline `player.tscn`) | `assets/final/characters/disa.png` |
| NPC | Ibu, Rasman, warga desa, NPC briefing (`ColorRect`+`Label`) | `assets/final/npc/*.png` |
| Musuh | patroli, guardian (4 varian), boss makelar, hantu pengganggu | `assets/final/enemies/*.png` |
| Environment | sawit, petak tanah, bibit, semak, altar, pintu/gerbang, bukti, kamera | `assets/final/env/*.png` |
| Tileset | `assets/placeholders/tile_iso_64x32.png` (2 tile) | `assets/final/tiles/forest_tileset.png` |
| UI | HUD (sanity/HP, Forest Health), inventory, shop, dialog, objektif, menu, pause, bar boss, kartu fakta, layar akhir | `assets/final/ui/*` |
| Ilustrasi | prolog, epilog, scene kalah boss | `assets/final/ui/story_*.png` |
| Item | ikon bibit/obat/perbekalan/sesajen (belum ada gambar) | `assets/final/items/*.png` |
| Audio | SFX langkah/cabut-tanam/UI/hantu/jumpscare, ambient hutan malam, 3 trek musik | `assets/final/audio/{sfx,ambient,music}/` |

Prosedur swap: **AGENTS.md §7** (isi `@export var texture: Texture2D` lewat Inspector, jangan ubah
logika). Daftar lengkap + kolom Path ada di `ASSETS.md`.

Teks: seluruh dialog, label, dan 3 kartu fakta masih bertanda `[PLACEHOLDER — Game Research]`.
Kartu fakta karhutla **wajib** ditulis & diverifikasi sumbernya (KLHK/BNPB) sebelum rilis.

### Ikon export
`icon.svg` di root adalah **placeholder** (pohon + tanah, dibuat Prompt 17). Ganti dengan ikon final
dengan nama berkas sama; tidak perlu mengubah `export_presets.cfg`.

---

## 5. Bug yang diketahui

| ID | Severity | Status | Ringkas |
|---|---|---|---|
| BUG-011 | **Major** | ✅ Fixed (18) | Tombol **Mulai** kini memanggil `GameState.reset_new_game()`; run baru selalu bersih |
| BUG-013 | Minor | ✅ Fixed (18) | Pesan gating pintu Level 1 di desa kini mengarahkan ke pintu Level 2 |
| BUG-015 | Minor | ✅ Fixed (21) | `add_child` forest_recovery saat setup gagal → `call_deferred` |
| BUG-014 | Minor | ⬜ Terbuka | `tutorial_seen` tidak direset saat "Mulai" (butuh izin `autoload/game_state.gd`; lihat `docs/PLAYTEST_KIT.md` H-13) |

Tidak ada bug **Critical/Major** yang terbuka: BUG-012 (alur Level 2 → Level 3 terputus) ditemukan
pada regresi Prompt 17 dan **sudah diperbaiki** (lihat `docs/QA_FINAL.md` §5).

Catatan non-bug:
- `WARNING: SceneManager: Player tidak ditemukan` muncul di scene non-gameplay (menu/prolog/epilog/
  layar akhir/scene kalah). Tidak memblokir alur (AS-065).
- Balancing terakhir belum disetel lewat playtest eksternal (lihat saran di `docs/QA_SPRINT2.md` §8).

---

## 6. Cara membangun ulang (build)

### Prasyarat: export templates Godot 4.7.2
Unduh `Godot_v4.7.2-stable_export_templates.tpz` dari
`https://github.com/godotengine/godot/releases/tag/4.7.2-stable` (±1 GB), lalu pasang:

- **Linux (Flatpak):** ekstrak isi `templates/` ke
  `~/.var/app/org.godotengine.Godot/data/godot/export_templates/4.7.2.stable/`
- **Windows:** Godot Editor → *Editor → Manage Export Templates → Install from File…*

Alternatif GUI: *Editor → Manage Export Templates → Download and Install*.

### Export via CLI (Linux)
```bash
# Windows
flatpak run org.godotengine.Godot --headless --path . \
  --export-release "Windows Desktop" builds/windows/sir_i_want_my_forest_back.exe

# Linux
flatpak run org.godotengine.Godot --headless --path . \
  --export-release "Linux" builds/linux/sir_i_want_my_forest_back.x86_64
chmod +x builds/linux/sir_i_want_my_forest_back.x86_64
```
Preset (`export_presets.cfg`): nama **"Windows Desktop"** dan **"Linux"**, arsitektur x86_64,
`embed_pck=true`, ikon `res://icon.svg`, nama produk "Sir I want my forest back",
output ke `builds/`.

### Uji build
```bash
./builds/linux/sir_i_want_my_forest_back.x86_64        # jalankan, cek menu + satu level
# smoke headless (cek isi PCK + scene uji tersembunyi):
./builds/linux/sir_i_want_my_forest_back.x86_64 --headless --quit-after 600 -- --smoke
```
Simpan log ke `docs/logs/22_build.txt` (sudah ada dari Prompt 22). Build Windows diuji manusia di
mesin Windows (`docs/TEST_WINDOWS.md`).

### Verifikasi setelah perubahan kode
1. `flatpak run org.godotengine.Godot --headless --path . --editor --quit` → tidak ada parse error.
2. Jalankan scene terkait + cek console (`errors=[]`).
3. Regresi penuh: buat ulang harness headless (pola di `docs/QA_FINAL2.md` §1) — lalu hapus
   `qa_tmp/` sebelum commit.

---

## 7. Alur Git

- Branch fitur per sprint (`feat/setup`, `feat/core`, `feat/gameplay-l1`, `feat/guardian-l2`,
  `feat/boss-ending`, `feat/build`, `feat/integrity-fix`, `feat/ux-readability`, `feat/options-audio`,
  `feat/depth`, `test/qa-final2`). **Jangan** push/merge ke `main` — merge & tag `v1.0.0`
  dilakukan manusia setelah review.
- Format commit: `feat(scope): …`, `fix(scope): …`, `docs: …`, `chore(build): …`.
- `builds/`, `.godot/`, `export_credentials.cfg` di-.gitignore.

---

## 8. Daftar penyerahan (isi manual)

- [ ] Laporan proyek (PDF/DOCX)
- [ ] Video demo (±3–5 menit: menu → gameplay → boss → ending)
- [ ] Dokumentasi teknis (`README`, `docs/GDD.md`, `docs/HANDOVER.md`, `docs/QA_FINAL.md`, `docs/QA_FINAL2.md`)
- [ ] Build Windows diuji di mesin lain (`docs/TEST_WINDOWS.md` terisi)
- [ ] Build Linux diuji dengan layar di mesin ini (smoke headless sudah `[SMOKE] OK`, log `docs/logs/22_build.txt`)
- [ ] Sesi playtest manusia dijalankan (`docs/PLAYTEST_KIT.md`) & `docs/HUMAN_CHECK.md` terisi
- [ ] Aset final menggantikan placeholder (`ASSETS.md` semua ✅)
- [ ] Teks & fakta karhutla diverifikasi Game Research
- [ ] Feature freeze diumumkan & build final dibuat
- [ ] Review merge `test/qa-final2` → `main`
- [ ] Tag rilis `v1.0.0` (manusia)
- [ ] Arsip submission (source + build) diserahkan ke dosen
# QA_FINAL2.md — Regresi Final & QA Integrasi (Prompt 22)

Status: ✅ **Harness headless 66/66 PASS** · **build Windows + Linux ter-export** · Linux smoke
`[SMOKE] OK` · ⚠️ **butir rasa/visual/tombol tetap ⏳ MANUSIA**
Tanggal: 2026-12-01 · Branch: `test/qa-final2` · Prompt: 22
Engine: Godot 4.7.2.stable.flathub.ed1daf0bf (Flatpak, Fedora 44) · Compatibility (`gl_compatibility`)
Referensi: `docs/GDD.md` §8/§10 · `docs/QA_FINAL.md` §1 · `docs/ECONOMY.md` · `docs/HUMAN_CHECK.md`
Log mentah: `docs/logs/22_regression.txt`, `docs/logs/22_build.txt`

> Prompt 22 **tidak menambah fitur** dan **tidak mengubah balancing**. Tidak ada bug Critical/Major
> baru. Tidak ada file Prompt 18–21 yang perlu diubah (semua skenario edge lolos).

---

## 1. Metode & batasan jujur

1. **Harness headless `qa_tmp/probe_22.*`** (dihapus sebelum commit, AS-006) menjalankan alur
   **Menu → Prolog → Desa → L1 → Desa → L2 → L3 → Epilog → Ringkasan → TAMAT → Menu** dan
   7 skenario edge (B1–B7) **lewat jalur kode asli**: `SceneManager.change_scene`, `FailHandler`,
   `DialogueManager.get_next_dialogue_line` (mutasi `do` dieksekusi, `MutationBehaviour.DoNotWait`),
   `env_level_exit.interact`, `env_altar._try_start_ritual`, `boss_makelar.defeat`,
   `boss_ghost_effects._process`, `enemy_patrol._process_investigate`, `Settings.load_from_disk`.
   Probe dilepas dari `current_scene` & `fade_duration = 0.0` agar tidak ter-`free` saat transisi.
2. **`run_project` (MCP) pada 7 scene + `get_debug_output`**: `errors=[]` pada **semua** scene.
3. **Export rilis** Windows + Linux via CLI; build Linux dijalankan `--headless --quit-after 600
   -- --smoke`.
4. **Batasan yang dinyatakan terbuka** (sesuai aturan kejujuran Prompt 22):
   - Agent **tidak bisa menekan tombol/keyboard nyata** dan **tidak bisa screenshot** lewat MCP.
   - Rasa kontrol, keterbacaan visual, kesulitan, dan sensasi klimaks **tidak diklaim PASS**;
     ditandai ⏳ MANUSIA (`docs/HUMAN_CHECK.md`, `docs/PLAYTEST_KIT.md`).
   - Aksi berdurasi (tahan E) dan animasi ketik dialog dipicu lewat jalur kode, bukan input manusia.
   - Build **Windows** tidak dapat dijalankan di mesin Linux ini (hanya status ekspor terverifikasi).

---

## 2. A. Regresi alur penuh (padanan Prompt 17 + fitur 18–21)

Harness 59 butir Prompt 17 bersifat sementara dan sudah dihapus pada prompt-nya; probe Prompt 22
mencakup ulang alur yang sama (termasuk fitur 18–21) dengan **66 pemeriksaan**. Semua **PASS**.

| Grup | Fokus | Jml | Hasil |
|---|---|---|---|
| A | State awal baru bersih (currency 0, inventory kosong, fase SIANG/forest 0, sanity/HP penuh, retry path kosong, meta run bersih) + menu & tombol Mulai | 9 | ✅ |
| B | Prolog → desa; NPC Ibu & toko; FailHandler & inventory; pintu L1/L2; fase SIANG | 5 | ✅ |
| C | L1 fase MALAM; sawit & kamera; guardian hanya tanda; `forest_recovery` terpasang; objektif selesai & pintu aktif; statistik sawit/bibit; checkpoint kamera; keluar → desa PAGI; meta `l1_completed` | 9 | ✅ |
| D | L2 sawit & guardian menyerang; objektif selesai; checkpoint bukti; meta `l2_completed` | 4 | ✅ |
| E | Arena L3 lengkap; sesajen & ritual bisa dimulai; lingkaran & hantu muncul; keberanian turun **hanya** saat boss di lingkaran | 4 | ✅ |
| F | Boss tumbang → epilog | 1 | ✅ |
| G | 10 bibit → epilog C; kartu fakta epilog; kartu → ringkasan; ringkasan 7 baris; layar TAMAT; TAMAT → menu | 6 | ✅ |

**Total regresi alur: 38/38 PASS.**

---

## 3. B. Skenario edge & soft-lock (B1–B7)

| # | Skenario (sesuai prompt) | Pemeriksaan harness | Jml | Hasil |
|---|---|---|---|---|
| B1 | **Ekonomi/soft-lock**: habiskan uang → masuk L3 → sesajen tetap tersedia; gagal 3× di L3 tidak pernah buntu | masuk arena tanpa sesajen → `ensure_ritual_supply()` memberi 1; gagal 3× tetap punya sesajen & retry path; ritual masih bisa dimulai | 4 | ✅ |
| B2 | **State**: run penuh → epilog → menu → Mulai → `GameState` identik state baru (diff) | state dikotori lalu "Mulai" → `_state_signature()` sama persis dengan baseline (currency, fase, forest, sanity, hp, retry, `run_stats` tanpa `play_seconds`, meta run) | 2 | ✅ |
| B3 | **Gating**: pintu L3 desa tertutup sebelum `l2_completed` (mode rilis); L1 tak bisa diulang (AS-044); pesan gating benar | `Level3Door` pakai `gate_requires_meta`; tertutup sebelum → terbuka sesudah `l2_completed`; `DepartDoor` ter-gate setelah `l1_completed`; L1 tak bisa diulang | 5 | ✅ |
| B4 | **Gagal**: saat checkpoint tersimpan, saat dialog aktif, di tengah ritual; retry hanya pertahankan bukti/kamera | currency snapshot aman (D-012); retry: `camera>0` & `palm==0`; gagal saat dialog → desa tanpa crash; ritual tidak tersimpan `_completed` & sesajen ada | 4 | ✅ |
| B5 | **UI**: pause saat dialog/toko/fade; Tab saat dialog; upah tidak dobel; setelan dimuat ulang; `settings.cfg` rusak → default tanpa crash | pause diblokir saat dialog/toko/fade & diizinkan normal; Tab diblokir saat dialog; upah dialog dua kali tetap 30; setelan 0.42 dimuat; config rusak → default | 9 | ✅ |
| B6 | **Audio/isyarat**: stream kosong tidak error; `guardian_sign` memicu keterangan visual | AudioCues ada; `guardian_sign` → label arah "Suara hantu…" tampil | 2 | ✅ |
| B7 | **Stealth**: patroli yang menyelidiki suara selalu kembali ke jalur patroli (posisi wajar, tanpa keluar map) | setelah noise, `_process_investigate` berulang → state kembali `PATROL`; posisi `is_finite()` & dekat rumah (<400 px) | 2 | ✅ |

**Total skenario edge: 28/28 PASS.** (B1 4 · B2 2 · B3 5 · B4 4 · B5 9 · B6 2 · B7 2)

### 3.1 Kesimpulan soft-lock
Tidak ditemukan jalan buntu: (1) jaring pengaman sesajen menutup ekonomi habis; (2) run penuh lalu
"Mulai" mengembalikan state baru; (3) alur gating tidak menjebak; (4) gagal di titik mana pun tetap
bisa retry dan tidak menggandakan/merusak snapshot; (5) UI tidak mengunci diri; (6) isyarat tidak
crash; (7) patroli tidak keluar map.

---

## 4. C. Build rilis

Detail lengkap: `docs/logs/22_build.txt`.

| Butir | Hasil |
|---|---|
| Export Windows Desktop | ✅ exit 0 · `109.954.136` byte (±104,9 MiB) |
| Export Linux | ✅ exit 0 · `74.324.360` byte (±70,9 MiB) |
| Berkas dalam PCK | 446 (`embed_pck=true`) |
| Smoke build Linux (`--headless --quit-after 600 -- --smoke`) | ✅ `[SMOKE] OK`, `debug_build=false json=8 dialogue=15 levels=6`, exit 0 |
| Tombol `[DEBUG] Terima upah` tersembunyi | ✅ jalur kode `OS.is_debug_build()` + smoke `debug_build=false` |
| F9 mati | ✅ jalur kode `OS.is_debug_build()` + smoke `debug_build=false` |
| Log `[CURRENCY]` mati | ✅ `strings` = 0 kemunculan; tidak di log smoke |
| Bypass gate L3 mati | ✅ `debug_bypass_gate and OS.is_debug_build()` + smoke `debug_build=false` |
| Scene uji tidak di PCK | ✅ smoke `TEST_SCENE_PATHS` semua `exists==false`; log export tanpa scene uji |
| `docs/`/`prompts/`/`qa_tmp/` tidak di PCK | ✅ log export bersih |

`builds/` **tidak** di-commit (`.gitignore`).

---

## 5. Bug

- **Tidak ada bug baru** yang ditemukan pada Prompt 22.
- **Tidak ada Critical/Major terbuka.**
- Sisa terbuka (bukan regresi, di luar scope file Prompt 22):
  - `BUG-014` (Minor) — `tutorial_seen` tidak direset saat "Mulai" (butuh izin menyentuh
    `autoload/game_state.gd`; lihat `BUGS.md`).
  - `BUG-013` sudah ✅ Fixed (Prompt 18).
- Catatan non-bug: `data/levels.json` masih memuat id `lvl_test_a/b` demi pintu scene uji, padahal
  scene ujinya tidak diekspor (sudah dicatat TODO di `PROGRESS.md`; smoke mengecualikan id uji).

---

## 6. Saran balancing (dicatat saja; **tidak diubah**)

Sesuai aturan "jangan menyetel balancing sendiri", angka berikut hanya rekomendasi untuk manusia:

1. **Varian ending** `ending.epilog_b_threshold=6`, `epilog_c_threshold=10` — run penuh biasanya
   menanam 11 bibit, sehingga C hampir selalu tercapai. Pertimbangkan menaikkan ambang C atau
   mengaitkan kualitas ending ke `times_spotted`/`fails`.
2. **Lingkaran hantu** `boss.ghost_drain_per_sec=4.0` (≈25 dtk murni dari 100) sesuai target 25–40
   dtk; `boss.windup=0.65` dtk terasa perlu diuji tangan.
3. **Ekonomi** tanpa income setelah upah (lihat `docs/ECONOMY.md`); jaring pengaman sesajen menutup
   kasus terburuk tetapi tidak memberi pemain insentif berhemat.
4. **`fails`** saat ini juga menghitung kalah boss; bila ringkasan ingin memisahkan gagal level vs
   gagal boss, perlu kunci statistik baru (bukan perubahan balancing).

---

## 7. Yang tetap ⏳ MANUSIA

Semua butir rasa/visual/tombol ada di `docs/HUMAN_CHECK.md` (satu daftar berurut, kolom Hasil
kosong) dan prosedur sesinya di `docs/PLAYTEST_KIT.md`. Ringkas: build Windows/Linux dengan layar,
rasa kontrol & telegraf boss, keterbacaan HUD/isyarat/audio, kesulitan ekonomi, dan pemahaman pemain
nyata (minimal 3–5 orang).

---

## 8. Berkas & perintah

- Harness sementara: `qa_tmp/probe_22.gd` + `qa_tmp/probe_22_runner.tscn` (**dihapus sebelum commit**).
- Perintah probe:
  `flatpak run org.godotengine.Godot --headless --path . res://qa_tmp/probe_22_runner.tscn`
- Import: `... --headless --path . --editor --quit`
- Export + smoke: lihat `docs/logs/22_build.txt`.
- `run_project` 7 scene: `ui_main_menu`, `lvl_prolog`, `lvl_village`, `lvl_1`, `lvl_2`, `lvl_3`,
  `lvl_epilog` → `errors=[]`.
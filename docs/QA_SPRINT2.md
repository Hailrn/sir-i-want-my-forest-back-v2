# QA_SPRINT2.md — QA & Integrasi Sprint 2 (Level 1)

Status: 🚧 **Menunggu review manusia (playtest internal #1)**
Tanggal: 2026-11-30 · Branch: `feat/gameplay-l1`
Engine: Godot 4.7.2.stable.flathub (Flatpak) · Renderer Forward+ (Vulkan)
Referensi: GDD §8 (Sprint 2), §4.4, §10 · Log mentah: `docs/logs/16_qa.txt`

> Prompt 16 **tidak menambah fitur** dan tidak mengubah desain/angka balancing.
> Satu bug kecil diperbaiki di file Prompt 10 (lihat §5). Sisanya masuk `BUGS.md`.

---

## 1. Metode pengujian

Dua lapis, karena harness agent tidak dapat menekan tombol/keyboard secara nyata:

1. **Harness headless end-to-end** (skrip sementara, dihapus sebelum commit): menjalankan
   scene asli lewat `SceneManager`/`FailHandler` dan memanggil `interact()` objek,
   `ui_shop._on_buy_pressed()`, serta mutasi dialog persis seperti pemain.
   Driver ditempatkan sebagai anak `/root` agar bertahan saat ganti scene.
   **Hasil: 99 cek PASS / 0 FAIL.**
2. **MCP `run_project`** `lvl_village.tscn` lalu `lvl_1.tscn`, `get_debug_output`:
   renderer Vulkan, `errors=[]` pada kedua scene.

Batasan: verifikasi *input manusia* (tahan E, Tab, klik tombol, WASD) tetap perlu
playtest manusia. Harness memanggil jalur logika yang sama, tetapi tidak menguji
rasa kontrol.

---

## 2. Hasil checklist (GDD §8 DoD Sprint 2)

| Area | Hasil | Bukti ringkas |
|---|---|---|
| Alur penuh desa (siang) → Level 1 (malam) → pagi | ✅ | 3 putaran penuh; fase SIANG→MALAM→PAGI; pintu `DepartDoor` memuat `lvl_1`, `ExitDoor` kembali ke desa |
| Level 1 tamat 3x berturut-turut tanpa crash | ✅ | 3 putaran penuh berturut-turut, `QA_SUMMARY passes=99 failures=0` |
| Shop: beli berhasil | ✅ | uang −10, `bibit` +1 |
| Shop: uang kurang | ✅ | ditolak, uang & item tidak berubah, pesan "Uang tidak cukup" |
| Shop: slot/tas penuh | ✅ | inventory 8 stack; ditolak, uang tidak terpotong, pesan "Tas penuh" |
| Cabut sawit | ✅ | 6 sawit → 6 petak tanah + noise radius 140 |
| Tanam + Forest Health | ✅ | 5 tanam → Forest Health 50 (10/pohon) |
| Sanity/HP | ✅ | terdeteksi patroli → sanity −15; HP/obat lewat API `use_medicine` |
| Fail → retry (D-012) | ✅ | currency dipulihkan, item terakhir dibeli tetap, Forest Health reset, retry path = `lvl_1` |
| Fail 3x beruntun | ✅ | 3 siklus gagal→dialog→muat ulang tanpa crash |
| Stealth: kerucut | ✅ | deteksi naik saat pemain di kerucut |
| Stealth: jongkok | ✅ | 15 frame: jongkok 0.060 < berdiri 0.150 (pengali 0.4) |
| Stealth: semak | ✅ | `is_hidden` → deteksi turun |
| Stealth: noise | ✅ | `noise_emitted` → musuh `LOOK` |
| Objektif | ✅ | 2 kamera, 2 bukti, 5/6 sawit, 5 tanam → semua selesai → pintu aktif |
| Upah pagi | ✅ | NPC desa `grant_wage` +30, sekali (tidak dobel) |
| Durasi main | ⚠️ estimasi | 4 objektif + stealth + perjalanan ≈ **7–8 menit**; belum diukur stopwatch (butuh playtest manusia) |
| Error/warning runtime | ✅ | tidak ada warning/error gameplay; hanya artefak `quit()` GLoot (lihat §6) |

---

## 3. Skenario edge (diminta prompt)

| Edge | Hasil | Catatan |
|---|---|---|
| Fail tepat saat membeli | ✅ | Beli `obat` sebelum masuk level (uang 85) → masuk level (snapshot currency 105, obat 1) → habiskan uang & obat → gagal → `restore_snapshot` mengembalikan 105 + obat 1 (D-012) |
| Fail tepat saat menanam | ✅ | Objek yang dipakai/uang yang dibelanjakan setelah snapshot dipulihkan; Forest Health direset; scene dimuat ulang bersih |
| Fail 3x beruntun | ✅ | Loop gagal→desa→dialog→`lvl_1` 3x, tanpa crash |
| Kehabisan bibit | ✅ | Top-up saat masuk level menjamin ≥5 bibit (cukup untuk 5 tanam); menanam tanpa bibit ditolak ("Tidak ada bibit"), Forest Health tidak berubah |
| Fase sudah MALAM sebelum berangkat | ✅ (diperbaiki) | Lihat §5 — snapshot level kini tetap memuat perbekalan awal |

---

## 4. Sanity/HP, fail, dan aturan D-012

- Snapshot aman diambil saat fase MALAM (`set_phase`) **dan** saat toko ditutup.
- Gagal (sanity/HP 0) → `restore_snapshot()` + `reset_level_progress()` + fase SIANG +
  `restore_stats_full()` → desa; dialog `fail.dialogue` → muat ulang `lvl_1`.
- Diuji: currency **tidak berkurang**, item terakhir dibeli **tetap**, Forest Health **0**.
- Pemulihan penuh stats setelah gagal memungkinkan stage diulang (sesuai AS-028).

---

## 5. Bug ditemukan & diperbaiki (file Prompt 10)

### BUG-003 (Fixed) — Snapshot level terlewat bila fase sudah MALAM
- **Severity:** Minor
- **File:** `scripts/level_objectives.gd`
- **Reproduksi:** Di desa, pemain memakai `PhaseTrigger` (prompt "Berangkat ke hutan
  (mulai malam)") sehingga fase menjadi MALAM. Lalu memakai `DepartDoor` ke `lvl_1`.
- **Aktual (sebelum):** `_grant_supplies()` memberi 5 bibit + 20 uang, tetapi
  `set_phase(MALAM)` menjadi no-op (fase sudah MALAM) sehingga `safe_snapshot()` tidak
  terpanggil. Snapshot tetap dari desa (uang 0). Saat gagal, `restore_snapshot()`
  menghapus perbekalan awal → uang 0 (start currency hilang).
- **Perbaikan:** `GameState.safe_snapshot()` dipanggil eksplisit setelah
  `set_phase(MALAM)` di `_ready`, sehingga snapshot level selalu memuat perbekalan awal.
- **Verifikasi:** test "snapshot: masuk lvl_1 saat fase sudah MALAM" → snapshot currency
  20, dan gagal memulihkan 20.
- Dampak LOC: `level_objectives.gd` kini 100 baris kode non-komentar (tetap ≤100).

---

## 6. Error/warning

- Tidak ada parse error / runtime error pada harness (99/99 PASS) maupun `run_project`.
- "ObjectDB instances were leaked / resources still in use at exit" **hanya** muncul saat
  harness memanggil `get_tree().quit()`; berasal dari cache statis GLoot
  (`prototype.gd`), bukan regresi. `run_project` normal tidak memunculkannya.
- `run_project` `lvl_village.tscn`: `errors=[]`.
- `run_project` `lvl_1.tscn`: `errors=[]` (catatan: `safe_snapshot` terpanggil dua kali
  dengan data sama — sengaja, idempoten).

---

## 7. Isu terbuka (lihat `BUGS.md`)

| ID | Severity | Ringkas |
|---|---|---|
| BUG-001 | Minor | Tombol `[DEBUG] Terima upah` di `ui_shop` memberi upah tanpa syarat → bisa farming uang. Saran: sembunyikan di build rilis (`OS.is_debug_build()`) atau hapus. |
| BUG-002 | Minor | Dua "berangkat" di desa: `PhaseTrigger` (hanya set MALAM, prompt "Berangkat ke hutan") dan `DepartDoor` (benar-benar memuat `lvl_1`). Membingungkan. Perlu keputusan desain manusia (bukan diubah di QA). |

---

## 8. Saran balancing (TIDAK diubah; manusia memutuskan via `data/balance.json`)

1. **Uang awal 0 di desa (SIANG)** membuat toko tidak berguna pada kunjungan pertama;
   `start_currency=20` baru diberikan saat masuk `lvl_1`. Pertimbangkan memberi uang awal
   di desa/prolog agar langkah "siang, shop" pada alur bermakna, atau pindahkan pemberian
   `start_currency` ke desa.
2. **`wage=30` vs harga** (`bibit` 10, `obat` 15, `sesajen` 25): setelah satu malam pemain
   punya ±50; cukup untuk 1–2 item. Pantau saat playtest apakah terasa ketat/lega.
3. **`spot_sanity_damage=15`** dengan `sanity_max=100`: ±7 kali terdeteksi sebelum gagal;
   Level 1 "santai" sesuai GDR §4.4. Pantau bersama jumlah patroli.
4. **`inventory.capacity=8` stack** cukup longgar untuk 5 jenis item; "tas penuh" praktis
   hanya tercapai dengan membeli puluhan bibit. Jika ingin tekanan inventaris, turunkan
   kapasitas (keputusan manusia).
5. **`ui_inventory` tidak ada di desa** sehingga Tab tidak membuka tas saat di desa.
   Pertimbangkan menambahkannya (di luar izin Prompt 10) agar pemain bisa memeriksa hasil
   belanja sebelum berangkat.

---

## 9. DoD Prompt 16

- ✅ Level 1 tamat 3x berturut-turut tanpa crash (harness, 99/99 PASS; render `errors=[]`).
- ✅ Fail/retry sesuai D-012 (currency aman, item tetap, Forest Health reset).
- ✅ Tidak ada Critical bug terbuka (hanya Minor terdokumentasi di `BUGS.md`).
- ✅ Laporan QA siap (`docs/QA_SPRINT2.md` + `docs/logs/16_qa.txt`).

**Berhenti di sini menunggu review manusia (playtest internal #1).**
Fold PROGRESS.md 16 ditandai 🚧; manusia yang menandai ✅.
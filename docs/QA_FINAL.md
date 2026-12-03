# QA_FINAL.md — Regresi Penuh & QA Sprint 3

Status: ✅ **Harness lulus 59/59 PASS** · build/export menunggu feature freeze (lihat §8)
Tanggal: 2026-11-30 · Branch: `feat/build` · Prompt: 17
Engine: Godot 4.7.2.stable.flathub.ed1daf0bf (Flatpak, Fedora 44) · Vulkan 1.4 / Forward+
Referensi: GDD §6, §8 (Hari 13–14), §13 poin 5 · Log mentah: `docs/logs/17_qa_regression.txt`

> Prompt 17 **tidak menambah fitur** dan **tidak mengubah balancing**. Satu bug Critical
> (BUG-012, alur Level 2 → Level 3 terputus) diperbaiki **setelah disetujui user**; perubahan
> hanya pada `scenes/levels/lvl_2.tscn` (node `Level3Door`).

---

## 1. Metode

1. **Harness headless end-to-end** (skrip sementara `qa_tmp/probe_17.*`, dihapus sebelum commit):
   menjalankan alur **Menu → Prolog → Desa → Level 1 → Desa → Level 2 → Level 3 → Epilog**
   dan **jalur kalah boss** lewat jalur kode asli (`SceneManager`, `FailHandler`,
   `DialogueManager`, `ui_*`), memanggil `interact()` objek, `_on_buy_pressed()`, dan
   menyelesaikan dialog lewat sinyal/handler asli. **Hasil: 59 PASS / 0 FAIL.**
2. **MCP `run_project`** pada 7 scene (menu, desa, lvl_1, lvl_2, lvl_3, prolog, epilog) +
   `get_debug_output`: **`errors=[]` pada semua scene**.
3. **Import headless** (`--headless --editor --quit`) setelah perubahan: tanpa parse error;
   `icon.svg` terimpor.

Batasan yang jujur: harness **tidak** menekan tombol/keyboard nyata (tidak menguji rasa kontrol,
lama menahan E, atau respons kamera). Balon dialog tidak menyelesaikan animasi ketik di lingkungan
headless, sehingga akhir dialog dipicu lewat `DialogueManager.dialogue_ended` dan baris `do`
(upah) dijalankan lewat `get_next_dialogue_line` — keduanya jalur asli, tetapi bukan input manusia.
Screenshot tidak tersedia di lingkungan ini (tidak ada window yang bisa ditangkap).

---

## 2. Hasil per tahap

| # | Tahap | Hasil | Bukti ringkas |
|---|---|---|---|
| A | Menu utama → Prolog | ✅ | judul, tombol Mulai/Keluar, tidak pause; "Mulai" memuat `lvl_prolog`; balon dialog prolog tampil |
| B | Prolog → Desa | ✅ | prolog berakhir → `lvl_village`; inventory (Tab) tersedia di desa; menu pause ter-instansiasi; FailHandler & Ibu ada; pintu L1/L2/L3 ada; fase SIANG |
| B | Toko desa (uang 0) | ✅ | toko terbuka; beli bibit ditolak (uang tidak cukup), item tidak bertambah, tanpa error |
| C | Desa → Level 1 | ✅ | `DepartDoor` memuat `lvl_1`; fase MALAM; perbekalan 5 bibit + 20 uang; guardian hanya fase tanda (`attack=false`) |
| C | Level 1 selesai | ✅ | 2 kamera + 2 bukti + 6 sawit dicabut + 5 tanam → Forest Health 50; pintu keluar aktif |
| C | Level 1 → Desa (pagi) | ✅ | fase PAGI; meta `l1_completed`; upah tersedia |
| D | Gating pintu L1 (AS-044) | ✅ | setelah `l1_completed`, `DepartDoor` menampilkan pesan dan **tidak** berpindah scene |
| D | Upah NPC desa | ✅ | +30 sekali; meta `l1_wage_paid`; interaksi kedua tidak menambah uang |
| E | Desa → Level 2 | ✅ | `Level2Door` memuat `lvl_2`; fase SIANG; bibit di-top-up ≥6; guardian **menyerang** (`attack=true`) |
| E | Level 2 selesai | ✅ | bukti gudang 2 / truk 1 / aparat 2, sawit 6, tanam 6 → pintu Level 3 aktif |
| E | Level 2 → Level 3 | ✅ (setelah fix) | `Level3Door` memuat `lvl_3`; meta `l2_completed`; fase PAGI (lihat §5 BUG-012) |
| F | Level 3 (menang) | ✅ | altar menolak tanpa sesajen; ritual mengonsumsi sesajen; ritual selesai → hantu pengganggu muncul; keberanian boss habis → epilog |
| G | Epilog → Tamat | ✅ | `epilog.dialogue` → 3 kartu fakta → layar akhir "TAMAT" → kembali ke menu |
| H | Jalur kalah boss | ✅ | HP 0 di arena → `lvl_boss_defeat` ("oknum menang") → tombol coba lagi → desa (toast + dialog Ibu otomatis) → ulang `lvl_3`; stats pulih, retry path benar |
| — | Regresi jalur alternatif | ✅ | pintu Level 3 di desa (`Level3Door` desa) tetap memuat `lvl_3` |

Checklist GDD §8 Hari 13–14 "satu playthrough penuh 25–35 menit tanpa crash, ending tampil":
**alur terpenuhi tanpa crash** (harness). **Durasi belum diukur stopwatch** — butuh playtest manusia
(estimasi dari QA Sprint 2 + laporan level: L1 ±7–8 mnt, L2 ±8–9 mnt, L3 ±5 mnt, total ±25–30 mnt).

---

## 3. Error / warning runtime

| Sumber | Hasil |
|---|---|
| Harness 59 cek | tidak ada `SCRIPT ERROR` / `ERROR` (kecuali artefak `quit()` di bawah) |
| `run_project` menu, desa, lvl_1, lvl_2, lvl_3, prolog, epilog | `errors=[]` (Vulkan/Forward+) |
| Import headless | tanpa parse error |

Diketahui & bukan regresi:
- `WARNING: SceneManager: Player tidak ditemukan di scene UIMainMenu/LvlProlog/LvlEpilog/UIEndScreen/LvlBossDefeat`
  — scene non-gameplay memang tanpa `Player` (AS-065, `scene_manager.gd` di luar cakupan).
- `ObjectDB instances leaked` / `resources still in use at exit` hanya muncul saat harness memanggil
  `get_tree().quit()` (cache statis GLoot), bukan saat `run_project`.

---

## 4. Bug ditemukan di regresi ini

| ID | Severity | Status | Ringkas |
|---|---|---|---|
| BUG-012 | **Critical** | ✅ Fixed (Prompt 17, disetujui user) | Level 2 tamat → `Level3Door` hanya dialog "Level 3 segera hadir", tidak memuat `lvl_3`; tidak ada jalan kembali ke desa → progresi terputus |
| BUG-013 | Minor | 🔴 Open (butuh keputusan user) | Pesan gating `DepartDoor` masih "Level 1 sudah selesai. Level 2 segera hadir." padahal Level 2 sudah ada |

Tidak ada Critical/Major lain yang terbuka setelah BUG-012 diperbaiki.

---

## 5. Perbaikan BUG-012 (disetujui user 2026-11-30)

- **Gejala:** setelah semua objektif Level 2 selesai, `Level3Door` (skrip `npc_dialog` +
  `lvl2_next.dialogue`) hanya memutar dialog "Level 3 segera hadir". Level 2 tidak punya pintu
  kembali ke desa, sehingga pemain **terkurung** dan tidak bisa mencapai Level 3/Epilog tanpa
  keluar ke menu dan memulai ulang.
- **Akar masalah:** AS-054 (Prompt 12) sengaja menunda konversi pintu karena `lvl_3` belum ada;
  Prompt 13 hanya menambahkan pintu Level 3 di **desa** (AS-056) dan tidak menyambungkan alur L2.
- **Perbaikan:** node `Level3Door` di `scenes/levels/lvl_2.tscn` diganti dari `npc_dialog` menjadi instance
  `scenes/environment/env_level_exit.tscn` (`target_level_id = &"lvl_3"`, `spawn_id = "default"`, `enabled = false`
  sampai objektif selesai). `level_objectives` tetap menyetel `l2_completed` + fase PAGI dan
  `exit_scene_path = ""` (tidak ada transisi ganda). Ext_resource `lvl2_next.dialogue` dilepas dari
  scene (berkas datanya tetap ada). Tidak ada perubahan logika/angka.
- **Verifikasi:** harness cek `E/BUG-012 fixed: pintu L3 di L2 memuat lvl_3`, meta `l2_completed`,
  fase PAGI → PASS; `run_project lvl_2` `errors=[]`.

---

## 6. Isu / catatan terbuka (bukan blocker rilis)

1. **BUG-011 (Minor, BUGS.md)** — "Mulai" di menu belum me-reset `GameState` (new game). Butuh
   keputusan user: menambah API `reset_new_game()` di `autoload/game_state.gd` (di luar daftar berkas
   prompt-prompt sebelumnya).
2. **Pintu Level 3 di desa tidak di-gate** (AS-056) — pemain bisa langsung melompat ke arena dari
   desa tanpa menyelesaikan L1/L2. Sengaja dibiarkan sebagai jalur uji/cepat; bila ingin alur ketat,
   perlu gating meta `l2_completed` (keputusan desain user).
3. **Teks gating `DepartDoor` sudah usang** — lihat BUG-013. Teks adalah konten placeholder
   Game Research; agent tidak menulis teks final.
4. **Semua teks/dialog/fakta masih placeholder** `[PLACEHOLDER — Game Research]`, termasuk 3 kartu
   fakta karhutla yang **wajib** diverifikasi sumbernya sebelum rilis (AGENTS §4.7).
5. **Durasi playthrough** belum diukur stopwatch dan belum diuji 3–5 pemain luar (GDD §8 Hari 13–14).

---

## 7. Checklist rilis yang belum bisa diuji tanpa build rilis

| Butir | Status | Catatan |
|---|---|---|
| Tombol `[DEBUG] Terima upah` tidak tampil di build rilis | ⏳ (kode siap) | `scripts/ui_shop.gd`: `wage_button.visible = OS.is_debug_build()` |
| F9 `debug_sanity` tidak berfungsi di build rilis | ⏳ (kode siap) | `scripts/ui_hud.gd`: cabang dijaga `OS.is_debug_build()` |
| Log `[CURRENCY]` tidak muncul di rilis | ⏳ (kode siap) | `autoload/game_state.gd`: `_log_currency_change()` return lebih awal bila bukan debug |

Ketiganya **harus diverifikasi pada build hasil export** (lihat `docs/TEST_WINDOWS.md` langkah 6–8).

---

## 8. Status DoD Prompt 17

| Butir DoD | Status |
|---|---|
| Regresi penuh (Menu → Prolog → L1 → L2 → L3 → Epilog + jalur kalah boss) | ✅ harness 59/59 PASS |
| `docs/QA_FINAL.md` (sekaligus QA Sprint 3) | ✅ |
| `export_presets.cfg` Windows + Linux, ikon `icon.svg`, nama "Sir I want my forest back" | ✅ dibuat (belum diuji export) |
| Export build Windows & Linux via CLI | ⏸ **ditunda atas instruksi user** (feature freeze belum diumumkan) |
| Build Linux diuji di mesin ini tanpa crash | ⏸ menunggu export |
| `docs/TEST_WINDOWS.md` untuk uji manusia | ✅ |
| `docs/HANDOVER.md` | ✅ |
| Tidak ada Critical bug terbuka | ✅ (BUG-012 diperbaiki) |

**Berhenti di sini menunggu feature freeze + export.** PROGRESS.md Prompt 17 tetap 🚧 sampai
build dibuat dan uji Windows dikonfirmasi manusia.
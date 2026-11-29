# README_prompts.md — Sir I want my forest back

## Cara Memakai
1. Siapkan repo: salin `AGENTS.md`, `PROGRESS.md`, `DECISIONS.md`, `ASSETS.md`, `BUGS.md` ke root, dan GDD (PDF → teks/Markdown) ke `docs/GDD.md`. Folder `prompts/` diisi file prompt ini.
2. Pasang addon manual dulu bila perlu (Dialogue Manager, GLoot) ke `addons/`.
3. Satu sesi opencode per prompt. Tempel isi file prompt (atau rujuk file-nya) ke agent. Mulai dari `00_setup.md`.
4. Setelah agent selesai: periksa laporan DoD, `PROGRESS.md`, dan commit di branch fitur. Jika ✅, lanjut ke prompt berikutnya.
5. Di akhir sprint: review manusia, lalu merge branch fitur ke `main` oleh manusia (agent tidak pernah push ke `main`).
6. Jika agent gagal 2x: baca `BUGS.md`, putuskan (revisi prompt, pecah lagi, atau perbaiki manual), baru lanjut.

## Urutan Eksekusi Disarankan
Penomoran file adalah urutan penyusunan; **urutan jalan** menyisipkan QA di akhir tiap sprint:

`00` → `01` → `02` → `03` → `04` → `05` → **`15` (QA S1)** → `06` → `07` → `08` → `09` → `10` → **`16` (QA S2)** → `11` → `12` → `13` → `14` → `17` (regresi penuh + build)

## Tabel Dependency
| Prompt | Fitur | Prerequisite | Branch | Sprint (GDD §8) |
|---|---|---|---|---|
| 00 | Setup | — | `feat/setup` | 0 |
| 01 | Player movement | 00 | `feat/core` | 1 |
| 02 | Interaction base | 01 | `feat/core` | 1 |
| 03 | Dialog system | 02 (+ Dialogue Manager) | `feat/core` | 1 |
| 04 | Scene loader | 03 | `feat/core` | 1 |
| 05 | Day phase | 04 | `feat/core` | 1 |
| 15 | QA Sprint 1 (review manusia) | 01–05 | `feat/core` | 1 |
| 06 | Harvest & plant | 05 | `feat/gameplay-l1` | 2 |
| 07 | Inventory & shop | 06 (+ GLoot) | `feat/gameplay-l1` | 2 |
| 08 | Sanity/HP & fail/retry | 07 | `feat/gameplay-l1` | 2 |
| 09 | Stealth base | 08 | `feat/gameplay-l1` | 2 |
| 10 | Level 1 | 03–09 | `feat/gameplay-l1` | 2 |
| 16 | QA Sprint 2 (review manusia) | 06–10, 15 disetujui | `feat/gameplay-l1` | 2 |
| 11 | Guardian | 10 | `feat/guardian-l2` | 3 |
| 12 | Level 2 | 11 | `feat/guardian-l2` | 3 |
| 13 | Boss Level 3 | 12 | `feat/boss-ending` | 3 |
| 14 | Ending, epilog, menu, pause | 13 | `feat/boss-ending` | 3 |
| 17 | Build & penyerahan | 01–16 | `feat/build` | Hari 13–14 |

## Catatan Tambahan
- Prompt 07 dan 13 terdiri dari 2–3 sub-bagian berurutan; bila melewati 45 menit, agent berhenti di batas bagian.
- Fitur Should/Could (kamera pengintai penuh, alert meter, baterai kamera) **tidak punya prompt**; jangan dikerjakan sebelum user menyetujui dan prompt-nya dibuat.
- Konten naratif/edukasi final (dialog, fakta karhutla) ditulis Game Research; agent hanya memakai placeholder.
- Pakai prompt dengan **satu sesi bersih** per prompt agar konteks tidak membengkak; kontinuitas dibawa oleh PROGRESS.md/DECISIONS.md.

# BUGS.md — Sir I want my forest back

Template ringkas. Salin blok ini per bug. Status: 🔴 Open · 🟡 Investigating · ✅ Fixed · ⛔ Won't fix.

```
### BUG-NNN — <judul singkat>
- Status: 🔴
- Severity: Critical / Major / Minor
- Ditemukan di prompt: NN        Branch/commit: <hash>
- Langkah reproduksi:
  1.
- Hasil aktual:
- Hasil diharapkan:
- Log/screenshot: docs/logs/<file>
- Dugaan penyebab / yang sudah dicoba:
- Perlu keputusan user? ya/tidak
```

## Daftar Bug
_(belum ada)_

> Prompt 06 (Sprint 2, `docs/logs/06_harvest_plant.txt`) — **tidak ada bug baru**. Uji logika headless
> 14/14 PASS; `run_project` `lvl_test_iso.tscn` tanpa parse/runtime error (errors=[]). Butir DoD yang
> butuh input pemain (menahan E melihat progress) diuji manual oleh user.

> QA Prompt 15 (Sprint 1, `docs/QA_SPRINT1.md`) — **tidak ada bug baru**. Semua butir checklist QA
> lulus (driver 44 PASS / 0 FAIL; 3× run demo scene tanpa error), dan tidak ada perubahan pada berkas
> Prompt 01–05. Warning `signal_bus.gd` (`signal ... declared but never explicitly used`) bersifat
> pra-ada (dicatat sejak Prompt 05) dan bukan regresi; tidak diangkat menjadi entri bug.

> Prompt 07 (Sprint 2, `docs/logs/07_inventory_shop.txt`) — **tidak ada bug baru yang tersisa**.
> Uji logika headless 58/58 PASS (35 inventory + 19 shop + 4 snapshot-fase); `run_project`
> `lvl_test_a.tscn` tanpa error (`errors=[]`). Satu warning "parameter `prototype_id` never used"
> di `ui_shop.gd` ditemukan lewat `get_debug_output` dan **diperbaiki sebelum commit** (prefix `_`),
> jadi tidak dicatat sebagai bug. Butir DoD yang butuh input pemain (Tab inventory, klik beli,
> tahan E menanam) diverifikasi manual oleh user.

> Prompt 08 (Sprint 2, `docs/logs/08_sanity_hp.txt`) — **tidak ada bug baru yang tersisa**.
> Uji logika headless 31/31 PASS (stats, obat, F9, alur gagal, snapshot aman, ulang stage);
> `run_project` `lvl_test_a.tscn` dan `lvl_village.tscn` tanpa error (`errors=[]`). Butir DoD yang
> butuh input pemain (F9, Q obat, dialog Ibu di desa) diverifikasi lewat harness sintetis + manual.
> Catatan: "ObjectDB instances leaked / resources still in use at exit" hanya artefak harness
> yang memanggil `get_tree().quit()`, bukan error game.

> Prompt 09 (Sprint 2, `docs/logs/09_stealth_base.txt`) — **tidak ada bug baru yang tersisa**.
> Uji headless 22/22 PASS (parameter balance, kerucut, deteksi, jongkok, semak, penghalang,
> suara, patroli); `run_project` `lvl_test_iso.tscn` tanpa error (`errors=[]`).
> Satu bug semantik **ditemukan dan diperbaiki sebelum commit**: `waypoints` awalnya
> dibandingkan sebagai koordinat absolut terhadap `position` (musuh keluar jalur); kini
> diperlakukan sebagai offset lokal (`target = position + waypoints[i]`) dan diuji ulang.
> Error parse pada probe hanya milik harness sementara (sudah dihapus), bukan kode game.

> Prompt 10 (Sprint 2, `docs/logs/10_level_1.txt`) — **tidak ada bug baru yang tersisa**.
> `run_project` `lvl_village.tscn` dan `lvl_1.tscn` tanpa error (`errors=[]`); probe logika
> membuktikan 4 objektif terhitung, pintu keluar aktif saat selesai, keluar -> PAGI, dan
> NPC desa memberi upah sekali (+30, tidak dobel). Satu bug **ditemukan dan diperbaiki
> sebelum commit**: handler objektif memakai `.bind(id, node)` dan salah mengasumsikan
> argumen ikatan berada di depan; di Godot argumen `bind()` ditambahkan **setelah** argumen
> sinyal, sehingga tanda tangan diperbaiki menjadi `(_player, objective_id, node)`.
> "resources still in use at exit" hanya artefak harness `quit()` dari cache statis GLoot
> (bukan regresi). Butir DoD berbasis input (tahan E, Tab, klik beli) diuji via harness
> sintetis; verifikasi input manual disarankan saat review.

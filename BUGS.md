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

### BUG-001 — Tombol `[DEBUG] Terima upah` memberi upah tanpa syarat
- Status: ✅ Fixed (Prompt 16b)
- Severity: Minor
- Ditemukan di prompt: 16        Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Buka toko di desa (interaksi `Shop`).
  2. Tekan tombol `[DEBUG] Terima upah` berulang kali.
- Hasil aktual: `GameState.grant_wage()` dipanggil tiap tekan tanpa cek `l1_completed`/`l1_wage_paid`; uang bertambah terus (farming).
- Hasil diharapkan: upah hanya dari NPC setelah Level 1 selesai; tombol debug tidak tampil di build rilis.
- Log/screenshot: docs/logs/16_qa.txt
- Dugaan penyebab / yang sudah dicoba: tombol debug Prompt 07 dibiarkan di `ui_shop.tscn`/`ui_shop.gd`. Belum diubah pada QA (bukan bagian desain Level 1).
- Perbaikan: fixed via `OS.is_debug_build()` — `scripts/ui_shop.gd._ready()` menyetel `wage_button.visible = OS.is_debug_build()`, sehingga tombol tidak tampil di build rilis. Di build debug tombol tetap tampil untuk uji.
- Perlu keputusan user? tidak

### BUG-002 — Dua "berangkat" di desa membingungkan (PhaseTrigger vs DepartDoor)
- Status: ✅ Fixed (Prompt 16b)
- Severity: Minor
- Ditemukan di prompt: 16        Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Di desa, interaksi `PhaseTrigger` (prompt "[E] Berangkat ke hutan (mulai malam)") → hanya mengubah fase ke MALAM.
  2. Bandingkan dengan `DepartDoor` ("[E] Berangkat ke hutan (Level 1)") yang benar-benar memuat `lvl_1`.
- Hasil aktual: dua affordance "berangkat" dengan perilaku berbeda; `PhaseTrigger` tidak memindahkan scene.
- Hasil diharapkan: satu jalur berangkat yang jelas (atau `PhaseTrigger` dipensiunkan/diubah perannya).
- Log/screenshot: docs/logs/16_qa.txt
- Dugaan penyebab / yang sudah dicoba: `PhaseTrigger` warisan Prompt 05; Prompt 10 menambah `DepartDoor`. Efek samping snapshot-nya sudah diperbaiki (BUG-003), tetapi redundansi UX perlu keputusan desain.
- Perbaikan: node `PhaseTrigger` dihapus dari `scenes/levels/lvl_village.tscn` (satu jalur berangkat tersisa: `DepartDoor`). `scenes/environment/env_phase_trigger.tscn` **tetap ada** dan masih dipakai `lvl_1`/`lvl_test_a`/`lvl_sprint1_demo`. Tidak ada skrip/dialog desa yang bergantung pada node ini.
- Perlu keputusan user? tidak

### BUG-003 — Snapshot level terlewat bila fase sudah MALAM sebelum berangkat
- Status: ✅ Fixed (Prompt 16)
- Severity: Minor
- Ditemukan di prompt: 16        Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Di desa, set fase MALAM lewat `PhaseTrigger`.
  2. Berangkat ke `lvl_1` lewat `DepartDoor`.
  3. Biarkan sanity mencapai 0 (gagal).
- Hasil aktual (sebelum): `set_phase(MALAM)` menjadi no-op sehingga `safe_snapshot()` tidak terpanggil; perbekalan awal (20 uang, 5 bibit) tidak masuk snapshot dan hilang saat `restore_snapshot()`.
- Hasil diharapkan: snapshot level memuat perbekalan awal; gagal memulihkannya.
- Log/screenshot: docs/logs/16_qa.txt
- Dugaan penyebab / yang sudah dicoba: `safe_snapshot()` hanya dipanggil dari dalam `set_phase` ketika transisi ke MALAM. Diperbaiki dengan memanggil `GameState.safe_snapshot()` eksplisit setelah `set_phase(MALAM)` di `level_objectives._ready`. Diverifikasi test "snapshot: ... fase sudah MALAM".
- Perlu keputusan user? tidak

### BUG-004 — Inventory tidak bisa dibuka di desa
- Status: ✅ Fixed (Prompt 16b)
- Severity: Minor
- Ditemukan di prompt: 16b       Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Berada di `lvl_village.tscn`.
  2. Tekan Tab.
- Hasil aktual (sebelum): tidak terjadi apa-apa — scene desa tidak memuat `ui_inventory`, sehingga pemain tidak bisa memeriksa hasil belanja sebelum berangkat.
- Hasil diharapkan: Tab membuka/menutup inventory di desa seperti di level.
- Log/screenshot: docs/logs/16b_verify.txt
- Dugaan penyebab / yang sudah dicoba: `scenes/ui/ui_inventory.tscn` hanya di-instance di `lvl_1.tscn`.
- Perbaikan: menambah instance `InventoryUI` (`scenes/ui/ui_inventory.tscn`) ke `scenes/levels/lvl_village.tscn`. Diverifikasi: Tab buka/tutup berfungsi; tidak konflik dengan dialog/toko (tetap `_unhandled_input`, sama seperti di level).
- Perlu keputusan user? tidak

### BUG-005 — Enemy patroli berjalan keluar map dan tidak kembali
- Status: ✅ Fixed (Prompt 16b)
- Severity: Major
- Ditemukan di prompt: 16b       Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Jalankan `lvl_1.tscn`, amati `EnemyPatrol1` (waypoints offset `[(-140,0), (0,0)]`).
- Hasil aktual (sebelum): musuh berjalan ke kiri, lalu terus bergeser makin jauh setiap loop hingga keluar map dan tidak kembali.
- Hasil diharapkan: berputar dalam loop di sekitar titik awal (bolak-balik), tidak keluar batas map.
- Log/screenshot: docs/logs/16b_verify.txt
- Dugaan penyebab / diagnosis: **bukan** (a)/(b) — indeks loop sudah siklik `(_waypoint_index + 1) % size`; **bukan** (c) — nilai waypoint di scene masih dalam batas map. Penyebab sebenarnya: `_process_patrol` memakai `position + waypoints[i]`, padahal `position` terus berubah. Setelah sampai di waypoint, acuan ikut bergeser sehingga offset menumpuk (drift ±140 px/loop) → musuh keluar map.
- Perbaikan: menyimpan posisi awal node (`_home_position = position`) di `_ready()` dan menghitung `target = _home_position + waypoints[i]`; loop siklik dipertahankan. Semantik "offset lokal" kini relatif terhadap posisi **awal** node, bukan posisi yang bergerak.
- Verifikasi: 60 detik simulasi (600 physics frame @ time_scale 6) → `x∈[-98,34]`, `y` tetap 30, bergerak bolak-balik (loop) → PASS.
- Perlu keputusan user? tidak

### BUG-006 — Jumlah bibit di UI inventory tidak berkurang saat dipakai
- Status: ✅ Fixed (Prompt 16b)
- Severity: Major
- Ditemukan di prompt: 16b       Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Masuk level dengan ≥2 bibit. Buka inventory (Tab). Catat jumlah bibit.
  2. Tanam 1 pohon di petak tanah.
  3. Buka/lihat inventory lagi.
- Hasil aktual (sebelum): jumlah bibit di UI tetap (mis. 5), baru berubah menjadi hilang/0 ketika bibit terakhir habis.
- Hasil diharapkan: jumlah berkurang tepat setiap kali satu bibit dipakai (5 → 4 → 3 …).
- Log/screenshot: docs/logs/16b_verify.txt
- Dugaan penyebab / diagnosis: `ui_inventory` hanya menyegarkan saat `GameState.inventory_changed`, yang dipancarkan dari sinyal GLoot `item_added`/`item_removed` saja. Saat satu unit dipakai, `remove_item()` memanggil `item.set_stack_size(n-1)` → GLoot memancarkan **`item_property_changed`** (bukan `item_added`/`item_removed`), sehingga label tidak di-refresh. Baru ketika stack mencapai 0, item dilepas dari inventory → `item_removed` → UI ikut ter-refresh (tampak "jadi 0 kalau habis").
- Perbaikan: `ui_inventory` kini juga mendengarkan `Inventory.item_property_changed` (sinyal GLoot yang tersedia; tidak ada `item_stack_changed`) dan memanggil `refresh()`. Tanpa polling `_process`.
- Verifikasi: probe UI — bibit 5 → pakai 1 → label `Bibit x5` menjadi `Bibit x4` → PASS.
- Perlu keputusan user? tidak

### BUG-007 — Slot item kosong masih tampil di UI inventory
- Status: ✅ Fixed (Prompt 16b)
- Severity: Minor
- Ditemukan di prompt: 16b       Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Buka inventory ketika sebuah item stack kosong (0).
- Hasil aktual (sebelum): baris/slot tetap dirender dengan label `0`/`x0` alih-alih hilang.
- Hasil diharapkan: slot dengan jumlah 0 tidak ditampilkan.
- Log/screenshot: docs/logs/16b_verify.txt
- Dugaan penyebab / yang sudah dicoba: `_build_row()` selalu membuat baris tanpa memeriksa `stack_size`.
- Perbaikan: `row.visible = item.get_stack_size() > 0` di `scripts/ui_inventory.gd._build_row()`.
- Verifikasi: probe `_build_row` — stack 0 → `visible=false`; stack 1 → `visible=true` → PASS.
- Perlu keputusan user? tidak

### BUG-008 — Tab inventory tetap berfungsi saat dialog aktif
- Status: ✅ Fixed (Prompt 16c)
- Severity: Minor
- Ditemukan di prompt: 16c       Branch/commit: feat/gameplay-l1
- Langkah reproduksi:
  1. Di desa atau level, mulai dialog dengan NPC.
  2. Tekan Tab saat dialog masih terbuka.
- Hasil aktual (sebelum): inventory ikut terbuka/tertutup walau dialog aktif; gerak player sudah beku lewat `SignalBus.dialog_started/ended`, tetapi inventory tidak mendengarkan sinyal tersebut.
- Hasil diharapkan: Tab diabaikan selama dialog aktif; inventory yang sedang terbuka langsung tertutup saat dialog dimulai.
- Log/screenshot: docs/logs/16c_verify.txt
- Dugaan penyebab / yang sudah dicoba: `scripts/ui_inventory.gd` hanya menangani Tab di `_unhandled_input` tanpa memeriksa state dialog.
- Perbaikan: menambah `_dialog_active`; `dialog_started` menutup inventory dan memblokir Tab, `dialog_ended` mengaktifkan Tab kembali (Prompt 16c, AS-045).
- Perlu keputusan user? tidak

### BUG-009 — `guardian_spawner` gagal menambah guardian saat scene dimuat
- Status: ✅ Fixed (Prompt 11)
- Severity: Major (guardian tidak muncul)
- Ditemukan di prompt: 11        Branch/commit: feat/guardian-l2
- Langkah reproduksi:
  1. Jalankan `scenes/levels/lvl_test_iso.tscn` atau `scenes/levels/lvl_1.tscn`.
  2. Baca output debug.
- Hasil aktual (sebelum): `ERROR: Parent node is busy setting up children, add_child() failed.` di `guardian_spawner.gd:67`; guardian tidak masuk tree.
- Hasil diharapkan: guardian ter-spawn tanpa error.
- Log/screenshot: docs/logs/11_guardian.txt
- Dugaan penyebab / yang sudah dicoba: `_spawn()` dipanggil langsung dari `_ready()` spawner, saat parent masih menyiapkan anak-anak scene; `add_child` sinkron ke parent ditolak.
- Perbaikan: `_spawn.call_deferred()` di `scripts/guardian_spawner.gd` sehingga penambahan guardian terjadi setelah setup scene selesai.
- Verifikasi: `run_project` lvl_test_iso & lvl_1 → `errors=[]`; probe headless 25/25 PASS.
- Perlu keputusan user? tidak

### BUG-010 — Grup bukti jalur truk tidak cocok antara scene dan data objektif
- Status: ✅ Fixed (Prompt 12)
- Severity: Major (Level 2 tidak bisa ditamatkan)
- Ditemukan di prompt: 12        Branch/commit: feat/guardian-l2
- Langkah reproduksi:
  1. Jalankan probe Level 2 (`lvl_2.tscn`: ambil semua bukti, cabut 6 sawit, tanam 6 bibit).
  2. Amati apakah `LevelObjectives._complete` bernilai true.
- Hasil aktual (sebelum): node `EvidenceTruk1` berada di grup `l2_evidence_truk`, sedangkan `data/levels/lvl_2_objectives.json` mencari grup `l2_evidence_truck`; objektif `truck` tidak pernah bertambah sehingga level tak tamat.
- Hasil diharapkan: semua objektif (termasuk bukti jalur truk) dapat diselesaikan.
- Log/screenshot: docs/logs/12_level_2.txt
- Dugaan penyebab / yang sudah dicoba: salah ketik nama grup (`truk` vs `truck`) pada `scenes/levels/lvl_2.tscn`.
- Perbaikan: grup node `EvidenceTruk1` diubah menjadi `l2_evidence_truck` agar cocok dengan JSON objektif.
- Verifikasi: probe headless Level 2 20/20 PASS (termasuk `truck -> 1`); `run_project` lvl_2 & village `errors=[]`.
- Perlu keputusan user? tidak

> Prompt 12: BUG-010 (grup bukti truk) ditemukan dan diperbaiki di dalam prompt ini. Tidak ada bug baru terbuka.

> Prompt 16c menutup 3 isu desain (#2/#7/#8) + BUG-008 (inventory lock). Tidak ada bug baru terbuka.

_(bug lama: tidak ada)_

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

> Prompt 16 (Sprint 2 QA, `docs/logs/16_qa.txt`) — harness headless end-to-end
> **99 PASS / 0 FAIL** (3 putaran penuh, stealth, shop, fail/retry, D-012, edge);
> `run_project` `lvl_village.tscn` & `lvl_1.tscn` `errors=[]`. Ditemukan 3 isu:
> BUG-001 (Minor, terbuka, debug wage), BUG-002 (Minor, terbuka, redundansi trigger),
> BUG-003 (Minor, **diperbaiki**: snapshot level saat fase sudah MALAM). Tidak ada
> Critical terbuka. Butir berbasis input tetap perlu playtest manusia.

> Prompt 16b (Sprint 2 bug fix pasca-playtest #1, `docs/logs/16b_verify.txt`) — enam isu
> fungsional/UX diperbaiki: BUG-001 (debug wage button disembunyikan via `OS.is_debug_build()`),
> BUG-002 (PhaseTrigger desa dihapus; `env_phase_trigger.tscn` tetap ada untuk lvl_1),
> BUG-004 (instance `ui_inventory` ditambah ke desa), BUG-005 (patroli kini di-anchor ke posisi
> awal), BUG-006 (label inventory mendengarkan `item_property_changed` GLoot), BUG-007 (slot
> kosong disembunyikan). Ditambah log `[CURRENCY]` khusus debug (`docs/logs/16b_currency.txt`).
> Tidak ada perubahan balancing/`balance.json`; harness headless temp dihapus sebelum commit.

> Prompt 11 (`docs/logs/11_guardian.txt`) — probe headless **25 PASS / 0 FAIL** (recklessness
> naik dari noise/jongkok/bibit terinjak, fase tanda/serang, Level 1 hanya tanda, 4 varian
> ter-spawn dari data, dialog freeze guardian & patroli, peluruhan saat tenang). `run_project`
> `lvl_test_iso.tscn` (attack=true) & `lvl_1.tscn` (attack=false) `errors=[]`. Screenshot tidak
> tersedia pada lingkungan ini (tidak ada window yang dapat ditangkap `import`); log disertakan.

> Prompt 13 (`docs/logs/13_boss.txt`) — probe headless **43 PASS / 0 FAIL** (boss mengejar +
> serangan kontak ber-cooldown, timer level, altar menolak tanpa sesajen, konsumsi sesajen saat
> mulai, ritual terputus + reset saat menjauh, ritual selesai pada durasi, hantu `boss_placeholder`
> muncul dan dibekukan state machine-nya, slow/confuse/stun, keberanian turun lalu `boss_defeated`,
> Disa tumbang & timer habis → `boss_player_defeated` → fail-handler biasa ke desa, retry `lvl_3`,
> pintu Level 3 desa). `run_project` `lvl_3.tscn` & `lvl_village.tscn` tanpa parse/runtime error
> (`errors=[]`). Dua perbaikan **sebelum commit** (bukan bug terbuka): (1) `boss_makelar._try_contact_hit`
> memancarkan `boss_player_defeated` **sebelum** menerapkan sanity agar tidak dobel saat fail-handler
> memulihkan stats; (2) `env_altar._player_distance` disederhanakan (helper `_get_player_position_2d`
> berlebih). "ObjectDB leaked / resources still in use at exit" hanya artefak harness `quit()`,
> bukan error game. Tidak ada bug baru terbuka.

### BUG-011 — "Mulai" dari menu tidak me-reset state permainan
- Status: ✅ Fixed (Prompt 18)
- Severity: **Major** (dinaikkan dari Minor atas persetujuan user 2026-12-01)
- Ditemukan di prompt: 14        Branch/commit: feat/boss-ending
- Langkah reproduksi:
  1. Selesaikan permainan sampai layar akhir, lalu kembali ke menu utama.
  2. Tekan "Mulai" lagi dan masuk ke desa.
- Hasil aktual: `GameState` (currency, inventory, meta `l1_completed`/`l1_wage_paid`, fase, dst.)
  masih mewarisi run sebelumnya; gating pintu/objektif bisa berperilaku sesuai state lama.
- Hasil diharapkan: "Mulai" memulai permainan baru dengan state bersih (new game).
- Log/screenshot: docs/logs/14_ending.txt
- Dugaan penyebab / yang sudah dicoba: belum ada API reset/new-game di `autoload/game_state.gd`,
  yang berada di luar daftar berkas yang boleh disentuh Prompt 14. Tombol "Mulai" sengaja hanya
  memuat prolog (sesuai spesifikasi prompt).
- Perlu keputusan user? ya
- Catatan Prompt 17: masih terbuka (Minor, tidak memblokir build). Regresi Prompt 17 memulai run
  baru dari proses baru, sehingga dampak BUG-011 tidak terlihat di harness. Usulan perbaikan:
  tambah `GameState.reset_new_game()` (reset currency/inventory/meta/fase) dan panggil dari
  `ui_main_menu._on_start_pressed()`; butuh persetujuan karena menyentuh autoload.
- Perbaikan (Prompt 18): `GameState.reset_new_game()` ditambahkan (currency, inventory,
  fase SIANG, Forest Health, kericuhan, sanity/HP, `retry_level_path`, `run_stats`, snapshot aman,
  meta run `l1_completed`/`l1_wage_paid`/`l1_supplies_given`/`l2_completed`/`l2_supplies_given`/
  `last_fail_pending`) dan dipanggil dari `ui_main_menu._on_start_pressed()`.
- Verifikasi: probe Prompt 18 cek `A1/*` + `A1b/*` (state kotor sebelum, bersih sesudah tombol
  "Mulai") → PASS; `docs/logs/18_flow.txt`.

### BUG-012 — Level 2 tamat tetapi alur ke Level 3 terputus (pemain terkurung di Level 2)
- Status: ✅ Fixed (Prompt 17)
- Severity: **Critical** (progresi cerita tidak bisa diselesaikan tanpa restart)
- Ditemukan di prompt: 17        Branch/commit: feat/build
- Langkah reproduksi:
  1. Selesaikan semua objektif `lvl_2` (bukti gudang/truk/aparat, 6 sawit, 6 tanam).
  2. Interaksi `Level3Door` di ujung arena.
- Hasil aktual (sebelum): pintu hanya memutar `data/dialog/lvl2_next.dialogue`
  ("Level 3 segera hadir") dan **tidak** memuat `lvl_3`. `lvl_2` tidak memiliki pintu kembali ke
  desa, sehingga pemain tidak dapat melanjutkan ke Level 3/Epilog.
- Hasil diharapkan: pintu Level 3 memuat `scenes/levels/lvl_3.tscn` setelah objektif selesai.
- Log/screenshot: docs/logs/17_qa_regression.txt (cek `E/BUG-012`)
- Dugaan penyebab: AS-054 (Prompt 12) menunda konversi pintu karena `lvl_3` belum ada; Prompt 13
  hanya menambah pintu Level 3 di desa (AS-056) dan tidak menyambungkan alur L2 → L3.
- Perbaikan: node `Level3Door` di `scenes/levels/lvl_2.tscn` diganti dari `npc_dialog` menjadi instance
  `scenes/environment/env_level_exit.tscn` (`target_level_id = &"lvl_3"`, `spawn_id = "default"`,
  `enabled = false` sampai objektif selesai). `level_objectives` tetap menyetel `l2_completed` +
  fase PAGI dan `exit_scene_path = ""`. Ext_resource `lvl2_next.dialogue` dilepas dari scene
  (berkas datanya tidak dihapus).
- Verifikasi: harness Prompt 17 cek "E/BUG-012 fixed: pintu L3 di L2 memuat lvl_3", meta
  `l2_completed`, fase PAGI → PASS (59/59 total); `run_project lvl_2` `errors=[]`.
- Perlu keputusan user? ya — **disetujui user 2026-11-30** sebelum perbaikan dikerjakan.

### BUG-013 — Pesan gating pintu Level 1 di desa sudah usang
- Status: ✅ Fixed (Prompt 18)
- Severity: Minor
- Ditemukan di prompt: 17        Branch/commit: feat/build
- Langkah reproduksi:
  1. Selesaikan Level 1, kembali ke desa (fase PAGI).
  2. Interaksi `DepartDoor` (pintu ke Level 1).
- Hasil aktual: muncul pesan `[PLACEHOLDER — Game Research] Level 1 sudah selesai. Level 2 segera hadir.`
  padahal Level 2 dan Level 3 sudah ada dan dapat dimainkan lewat `Level2Door`/`Level3Door`.
- Hasil diharapkan: pesan mengarahkan pemain ke pintu Level 2 (atau gating dihapus dan pemain boleh
  mengulang Level 1).
- Log/screenshot: docs/logs/17_qa_regression.txt (cek `D/pintu L1 ter-gate`)
- Dugaan penyebab: teks `gate_message` di `scenes/levels/lvl_village.tscn` ditulis pada Prompt 16c saat
  Level 2 belum ada.
- Perlu keputusan user? ya — pilih salah satu: (a) ubah teks menjadi arahan ke Level 2, atau
  (b) hapus gating (AS-044) agar Level 1 bisa diulang. Teks final milik Game Research.
- Perbaikan (Prompt 18): opsi (a) dipilih — `gate_message` menjadi
  `[PLACEHOLDER — Game Research] Level 1 sudah selesai. Lanjutkan misi lewat pintu Level 2.`
  Gating tetap ada (Level 1 tidak bisa diulang lewat pintu; teks final tetap milik Game Research).
- Verifikasi: probe Prompt 18 cek `A2/*` ("pesan gating menyebut Level 2", pintu tetap ter-gate)
  → PASS; `docs/logs/18_flow.txt`.

> Prompt 17 (`docs/logs/17_qa_regression.txt`, `docs/QA_FINAL.md`) — regresi penuh
> **59 PASS / 0 FAIL** (Menu → Prolog → Desa → L1 → Desa → L2 → L3 → Epilog + jalur kalah boss),
> `run_project` 7 scene `errors=[]`. Ditemukan BUG-012 (**Critical**, diperbaiki setelah disetujui
> user) dan BUG-013 (Minor, terbuka, butuh keputusan desain/teks). Tidak ada Critical lain.

> Prompt 14 (`docs/logs/14_ending.txt`) — probe headless **28 PASS / 0 FAIL** (menu → prolog →
> desa; pause membekukan/melanjutkan; `boss_defeated` → epilog → kartu fakta → layar akhir → menu;
> mati di boss → scene kalah → desa → retry `lvl_3`). `run_project` `ui_main_menu`, `lvl_3`,
> `lvl_village` `errors=[]`. Satu error ditemukan & diperbaiki sebelum commit: `add_child` sinkron
> menu pause dari `_ready` `ui_inventory` ("Parent node is busy") → `add_child.call_deferred`.
> BUG-011 (reset new game saat "Mulai") dicatat terbuka, butuh keputusan user. Tidak ada bug lain.

> Prompt 18 (`docs/logs/18_flow.txt`, `18_renderer.txt`, `18_build_linux.txt`) — probe headless
> **30 PASS / 0 FAIL** (reset new game, gating desa, jaring pengaman sesajen, kamera, perbekalan),
> 7 scene utama `script_errors=0` di renderer Compatibility, build Linux `[SMOKE] OK` dengan
> `debug_build=false`. **BUG-011** (naik ke Major) dan **BUG-013** diperbaiki. Tidak ada bug baru
> yang ditemukan; butir yang butuh mata manusia dicatat di `docs/HUMAN_CHECK.md` (⏳ MANUSIA).

### BUG-014 — `tutorial_seen` tidak direset saat "Mulai" (petunjuk tidak tampil di run kedua)
- Status: ⬜ Terbuka (butuh izin menyentuh `autoload/game_state.gd`)
- Severity: Minor
- Ditemukan di prompt: 19        Branch/commit: feat/ux-readability (`d26ee7c`)
- Langkah reproduksi:
  1. Jalankan game dari menu, mainkan sampai petunjuk "bergerak"/"tahan E" muncul.
  2. Selesaikan/keluar run, kembali ke menu, tekan "Mulai" lagi dalam sesi yang sama.
- Hasil aktual: petunjuk kontekstual tidak muncul lagi karena meta `tutorial_seen` masih tersimpan
  di autoload `GameState` (prompt meminta "sekali per run", bukan sekali per sesi aplikasi).
- Hasil diharapkan: run baru menampilkan petunjuk lagi.
- Dugaan penyebab: `GameState.reset_new_game()` membersihkan `RUN_META_KEYS`, tetapi kunci
  `tutorial_seen` belum ada di daftar itu; `game_state.gd` **tidak** tercantum di "File yang boleh
  disentuh" Prompt 19 sehingga agent tidak mengubahnya.
- Perbaikan yang diusulkan: tambahkan `&"tutorial_seen"` ke `RUN_META_KEYS` di
  `autoload/game_state.gd` pada prompt berikutnya (Prompt 20 Settings) atas persetujuan user.
- Verifikasi sementara: probe Prompt 19A memastikan petunjuk muncul tepat sekali dalam satu run
  (`meta tutorial_seen` diisi, antrean tidak berulang) → PASS; `docs/logs/19_onboarding.txt`.

> Prompt 19 (`docs/logs/19_onboarding.txt`) — probe headless **70 PASS / 0 FAIL** (19A tutorial &
> label HUD 21, 19B indikator deteksi/okulasi/panah 23, 19C flash/getar/partikel/toast/vignette 26);
> `run_project` `lvl_1`/`lvl_2`/`lvl_3` `errors=[]`. Satu warning ditemukan & diperbaiki sebelum
> commit: variabel lokal `position` di `objective_hint.gd` membayangi properti `Node2D.position`.
> BUG-014 (Minor) dicatat terbuka; tampilan visual dicatat di `docs/HUMAN_CHECK.md`.

> Prompt 20 (`docs/logs/20_options_audio.txt`) — probe headless **35 PASS / 0 FAIL** (20A setelan
> simpan/muat, berkas rusak, F11, bus audio, menu opsi, meta aksesibilitas 20; 20B skip `do`
> tepat sekali + pause/konfirmasi 6; 20C cue/penjelasan suara 5). `run_project` headless
> `ui_main_menu`, `lvl_village`, `lvl_1`–`lvl_3`, `lvl_epilog`: tidak ada script/parse error
> (satu `ERROR: 1 resources still in use at exit` juga muncul di scene uji yang tidak diubah —
> artefak keluar headless, bukan regresi). Tidak ada bug baru; **BUG-014 tetap terbuka** karena
> `autoload/game_state.gd` di luar daftar berkas Prompt 20. Audio final belum ada (slot kosong =
> no-op), jadi kejelasan suara dicatat di `docs/HUMAN_CHECK.md` (H-20..H-24).

### BUG-015 — `add_child` forest_recovery gagal saat scene dimuat ("Parent node is busy setting up children")
- Status: ✅ Fixed (Prompt 21)
- Severity: Minor
- Ditemukan di prompt: 21        Branch/commit: feat/depth (`353ecbf`)
- Langkah reproduksi: muat `lvl_1`/`lvl_2`; `level_objectives._ready()` menambahkan node
  `ForestRecovery` ke `current_scene` saat scene masih menyiapkan anak-anaknya.
- Hasil aktual: `ERROR: Parent node is busy setting up children, add_child() failed`; node
  `forest_recovery` tidak terpasang sehingga tint/partikel pemulihan hutan tidak muncul di L1/L2.
- Perbaikan: `level_objectives._ensure_forest_recovery()` memakai
  `scene.add_child.call_deferred(packed.instantiate())`. Diverifikasi ulang probe regresi
  (C/L1 forest_recovery terpasang) + probe C.

> Prompt 21 (`docs/logs/21_depth.txt`) — probe headless **131 PASS / 0 FAIL** (A checkpoint/noise/
> throttle 25, B telegraf/lingkaran/dua jalur boss 15, C ending/forest recovery/ringkasan/kartu 23,
> regresi alur penuh 68) + `run_project` `lvl_1`/`lvl_2`/`lvl_3`/`lvl_epilog` `errors=[]`.
> BUG-015 ditemukan & diperbaiki sebelum commit. **BUG-014 tetap terbuka** (di luar scope Prompt 21).


> Prompt 22 (QA & integrasi final, `docs/logs/22_regression.txt`, `docs/logs/22_build.txt`,
> `docs/QA_FINAL2.md`) — probe headless **66 PASS / 0 FAIL** (regresi alur 38 + skenario edge
> B1–B7 28), `run_project` 7 scene `errors=[]`, export Windows+Linux + smoke Linux `[SMOKE] OK`
> (`debug_build=false`). **Tidak ada bug baru** dan **tidak ada Critical/Major terbuka**. Skenario
> soft-lock (ekonomi habis, run penuh→Mulai, gating, gagal di berbagai titik, UI pause/Tab/upah,
> audio isyarat, patroli investigasi) semuanya lolos lewat jalur kode asli. **BUG-014 tetap
> terbuka** (Minor; butuh izin menyentuh `autoload/game_state.gd` — di luar file Prompt 22).

### BUG-016 — Tombol balon dialog ("Lanjut"/"Lewati semua") tidak bisa diklik
- Status: ✅ Fixed (Prompt 23, permintaan user 2026-12-03)
- Severity: Major
- Ditemukan di prompt: 23        Branch/commit: adjustment
- Langkah reproduksi:
  1. Buka dialog apa pun (mis. prolog/Rasman) sampai baris tanpa pilihan.
  2. Klik tombol "Lanjut ▸" atau "Lewati semua".
- Hasil aktual: klik tidak berpengaruh; tombol seperti tidak bisa dipilih.
- Hasil diharapkan: klik menjalankan aksi (lanjut baris / lewati semua baris).
- Log/screenshot: docs/logs/27_dialog_button_fix.txt
- Dugaan penyebab / yang sudah dicoba: `Balloon/ResponsesCenter` (`CenterContainer`,
  layar penuh, `mouse_filter = PASS`) berada di atas `Balloon/Panel` sehingga menelan klik
  (`gui_get_hovered_control()` mengembalikan `ResponsesCenter`, bukan tombol). Mengubah
  `mouse_filter` ke `STOP` juga menelan; bukan batas headless (diuji di window nyata dengan
  `push_input(..., true)`).
- Perbaikan: `mouse_filter = 2` (IGNORE) pada `ResponsesCenter` di
  `scenes/ui/ui_dialogue_balloon.tscn`. Diverifikasi di window nyata: klik tombol
  `pressed_fired=true`; tombol pilihan respons tetap bisa diklik (hover = `Response0`).
- Perlu keputusan user? tidak

### BUG-017 — `lvl_village` error `TileSetAtlasSource` (tile di luar tekstur)
- Status: ✅ Fixed (Prompt 23g, permintaan user 2026-12-03)
- Severity: Minor
- Ditemukan di prompt: 23        Branch/commit: adjustment (WIP user)
- Langkah reproduksi:
  1. Jalankan `res://scenes/levels/lvl_village.tscn`.
- Hasil aktual: berulang
  `ERROR: Cannot create tile. The tile is outside the texture...`,
  `The TileSetAtlasSource atlas has no tile at (1, 0). (2, 0) (3, 0)`,
  `create_alternative_tile`.
- Hasil diharapkan: tidak ada error; rumput desa tampil.
- Log/screenshot: `docs/logs/29_village_tileset_fix.txt`, `docs/logs/29_village_grass.png`
- Dugaan penyebab / yang sudah dicoba: `TileSetAtlasSource` memakai
  `texture_region_size = Vector2i(64, 32)` dengan tekstur `assets/isometric tiles/Grass2.png`
  yang hanya **64×32 px** (satu tile), tetapi mendeklarasikan 8 tile
  (`0:0`..`3:0`, `0:1`..`3:1`) yang butuh gambar ≥256×64. Dekode `tile_map_data`
  (393 sel) menunjukkan **semua** sel memakai tile `(0,0)` saja, jadi 7 deklarasi
  sisanya tidak terpakai.
- Perbaikan: hapus baris `1:0/0`, `2:0/0`, `3:0/0`, `0:1/0`..`3:1/0` (sisakan `0:0/0 = 0`);
  samakan `TileSet.tile_size` `Vector2i(62, 30)` → `Vector2i(64, 32)` (D-004).
  Diverifikasi: import `exit 0` tanpa error tileset; `run_project` `lvl_village`
  `errors=[]`; screenshot rumput mulus (`docs/logs/29_village_grass.png`).
- Perlu keputusan user? tidak (atas permintaan user "iya perbaiki")

### BUG-018 — `scenes/maps/village_map.tscn` (WIP user) error `TileSetAtlasSource`
- Status: ⬜ Open (WIP user; tidak disentuh agent)
- Severity: Minor
- Ditemukan di prompt: 23h        Branch/commit: adjustment (WIP user, belum di-commit)
- Langkah reproduksi:
  1. Import/parse (`flatpak run org.godotengine.Godot --headless --editor --quit`) atau buka `scenes/maps/village_map.tscn`.
- Hasil aktual: 30 baris error berulang `TileSetAtlasSource has no tile at (x, y)` dan `Cannot create tile. The tile is outside the texture...` (mis. `(1, 3)`, `(2, 3)`, `(3, 3)`, `(0, 4)`..`(2, 4)`).
- Hasil diharapkan: tidak ada error; ubin map tampil.
- Log/screenshot: `/tmp/opencode/import.log` (sesi 2026-12-03).
- Dugaan penyebab: deklarasi tile di `TileSetAtlasSource` melebihi ukuran tekstur (pola BUG-017) atau `texture_region_size`/grid tidak cocok dengan spritesheet. Berkas **untracked** dan sedang disusun user (`git status`: `?? scenes/maps/`), jadi agent tidak mengubahnya.
- Perlu keputusan user? ya (user sedang menyusun map sendiri)

### BUG-019 — Makelar Level 3 tersangkut di balik pilar (laporan user)
- Status: ✅ Fixed (23m)
- Severity: Major
- Ditemukan di prompt: 23l (laporan user 2026-12-03)   Branch/commit: `adjustment` (sebelum revisi 23m)
- Langkah reproduksi:
  1. Jalankan `lvl_3`, sembunyi di sisi jauh PillarA (`(-260,-60)`) atau di balik PillarC (`(-300,-80)`).
  2. Biarkan makelar mengejar.
- Hasil aktual: dengan probe sebelum perbaikan, boss berhenti permanen pada jarak 219 px (PillarA) dan 262 px (PillarC) — tersangkut di sudut/tepi pilar. Pada permainan nyata user melaporkan "masih kadang bisa ngestuck".
- Hasil diharapkan: boss memutar pilar dan mencapai pemain di semua posisi sembunyi.
- Dugaan penyebab: collider badan 36×46 di `(0,-23)` menyangkut tepi pilar, clearance nav terlalu sempit (`radius` 18, `obstacle_margin` 22), dan tidak ada mekanisme lepas bila jalur mentok.
- Perbaikan: collider kaki 26×18 di `(0,-9)`; `NavAgent.radius` 24 / `path_desired_distance` 10 / `target_desired_distance` 16 / `path_max_distance` 40; `lvl_3.obstacle_margin` 34; deteksi tertahan 0.35 dtk → dorongan tegak lurus 0.4 dtk + repath; fallback arah langsung bila jalur nav habis (AS-112).
- Verifikasi: probe 10 posisi sembunyi (PillarA/B/C, sudut, altar, pojok arena) — **semua reached** (jarak minimum 11–18 px), `max_stuck` 9 frame hanya jeda repath; log `docs/logs/35_boss_stuck_iso_prolog.txt`.
- Perlu keputusan user? tidak (atas permintaan user "iya perbaiki")

### BUG-020 — Korupsi scene akibat merge: `ExtResource`/`SubResource` tak terdefinisi
- Status: ✅ Fixed (penyelamatan repo 2026-12-07)
- Severity: Critical (scene gagal dimuat, error berantai)
- Ditemukan di prompt: rescue (un-revert Prolog↔main)   Branch/commit: `main` `5599256` (diperbaiki `bb4c7f5`, `dae80c2`)
- Langkah reproduksi:
  1. Import project: `flatpak run org.godotengine.Godot --headless --path "$PWD" --import`.
- Hasil aktual: `scenes/characters/npc_ibu.tscn:16 - Parse Error: Can't load cached ext-resource id: 4_exp8y` → menyeret `lvl_village.tscn`, `lvl_prolog.tscn`, `ui_main_menu.tscn` (Failed loading resource). Selain itu `scenes/environment/env_palm_oil.tscn:18` (`ExtResource("3_sawit")` tak terdefinisi) memblok `lvl_pre_l1`, `lvl_1`, `lvl_2`, `LEVEL_1`.
- Hasil diharapkan: seluruh scene ter-parse tanpa error.
- Log/screenshot: sesi rescue 2026-12-07; log `docs/logs/61_repo_rescue.txt`.
- Dugaan penyebab: un-revert menyatukan **header `ext_resource` dari satu sisi** dengan **body dari sisi lain** yang memakai **id slot berbeda** (`4_*`, `3_*`) untuk berkas yang berbeda (`StepMom.png` vs `Idle-front-animated.png`; `Tunas Sawit.png` vs SFX cabut).
- Perbaikan: `npc_ibu.tscn` dipulihkan utuh dari commit `88e115e`; `env_palm_oil.tscn` ditulis ulang sebagai **gabungan** (`3_sawit` = Tunas Sawit.png milik teman, `4_pull` = SFX cabut milik Prolog). Ditambah skrip pencegah: memindai semua `.tscn` untuk referensi `Ext/SubResource` yang tidak terdefinisi → nol temuan.
- Verifikasi: import `exit 0`; 10 scene headless (menu, prolog, prolog2, pre_l1, village, lvl_1/2/3, LEVEL_1, village_map) tanpa SCRIPT/Parse Error.
- Perlu keputusan user? tidak (bagian dari penyelamatan yang diminta user)

### BUG-021 — NavRegionBuilder mengabaikan `ConvexPolygonShape2D` (musuh bisa menembus rintangan)
- Status: ✅ Fixed (Prompt 44b, 2026-12-07)
- Severity: Tinggi (nav mesh tidak sesuai collision; AI bisa jalan menembus rintangan)
- Ditemukan di prompt: 44b   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Jalankan `lvl_1` (headless), amati output `[NavRegionBuilder]`.
- Hasil aktual (sebelum): 46 rintangan ber-`ConvexPolygonShape2D` dilewati ("rintangan dilewati"), nav mesh hanya memuat Rectangle/Circle.
- Hasil diharapkan: semua `CollisionShape2D` yang memblokir pemain ikut jadi rintangan nav.
- Perbaikan: `scripts/nav_region_builder.gd` menangani `ConvexPolygonShape2D` (`_inflate_polygon`, `_largest_polygon`, `_polygon_area`).
- Verifikasi: `rintangan=139 poligon=222`, tanpa warning "dilewati"; audit collision `blocked=140 failed=0`.
- Perlu keputusan user? tidak.

### BUG-022 — Ekspresi potret salah/kurang (Rasman, Warga Cewe) + latar hitam Warga Laki
- Status: ✅ Fixed (Prompt 44b, 2026-12-07)
- Severity: Sedang (visual dialog; ekspresi tidak sesuai teks)
- Ditemukan di prompt: 44b   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Buka dialog `rasman_first.dialogue` (`[#portrait=happy]`, `[#portrait=confused]`) dan `warga_cewe_*` / `warga_laki_*`.
- Hasil aktual:
  * `data/portraits.tres` hanya punya `Rasman/flat` → `Rasman/happy` & `Rasman/confused` jatuh balik ke flat.
  * `Warga Cewe/flat` memakai kuadran **happy** (`Rect2(216,15,460,481)`), bukan wajah netral.
  * `assets/NPC/NPCLaki-Portrait.png` RGB tanpa alpha (latar hitam opak) → potret tampil sebagai kotak hitam di balon.
- Hasil diharapkan: tiap ekspresi menampilkan wajah yang benar, latar transparan.
- Perbaikan: `Rasman/*` memakai `Rasman-flat/happy/angry/confuse.png`; `Warga Cewe/flat` → kuadran netral `Rect2(785,525,589,499)`; `Warga Laki/flat` → `Rect2(290,26,419,472)`; `NPCLaki-Portrait.png` dijadikan RGBA (floodfill hitam dari 4 sudut, fuzz 4%).
- Verifikasi: probe potret windowed 15 kasus PASS (semua ekspresi tampil benar, tanpa kotak hitam); log `docs/logs/63_lvl1_ysort_collision_portraits.txt`.
- Perlu keputusan user? tidak (sesuai permintaan "cek dan benerin ekspresi potret").

### BUG-023 — Warning "Concave polygon is assigned to ConvexPolygonShape2D" di scene environment
- Status: ⬜ Open (warning, tidak memblokir)
- Severity: Rendah (Godot memakai convex hull; collision tetap menghalangi)
- Ditemukan di prompt: 44b   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Import/edit project → warning muncul saat scene environment dimuat.
- Hasil aktual: `scenes/environment/env_house/fence_1/fence_2/bench_1/bench_2/chair/crate/dry_tree/lamp/mailbox/power_pole` memakai `ConvexPolygonShape2D` dengan titik yang tidak sepenuhnya konveks.
- Hasil diharapkan: titik dibetulkan di editor (atau ganti ke `CollisionPolygon2D` mode `Segments`/`Convex`).
- Catatan: sudah ada sebelum perubahan ini; butuh keputusan/editan user karena menyentuh bentuk collision yang disusun user.
- Perlu keputusan user? ya (bentuk collision milik user; agent tidak mengubahnya).

### BUG-024 — Hantu fase TANDA tidak terlihat di `lvl_1` (hanya bayangan)
- Status: ✅ Fixed (Prompt 44h, 2026-12-08)
- Severity: Sedang (isi horor level tidak tersampaikan; pemain tak melihat hantu)
- Ditemukan di prompt: 44h   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Jalankan `lvl_1`, naikkan `recklessness` sampai fase TANDA (≥30) atau diamati saat hantu muncul.
- Hasil aktual: `scripts/enemy_guardian.gd` `_apply_state_visual()` hanya menampilkan `Sprite`/`Body`/`NameLabel` saat `State.ATTACK`; fase `State.SIGN` hanya menampilkan `Shadow` → hantu praktis tak terlihat.
- Hasil diharapkan: saat TANDA, wujud hantu (body + nama) terlihat, tanpa mengejar/menyerang (`guardian_attack_enabled=false`).
- Perbaikan: `showing = ATTACK or SIGN` pada `_apply_state_visual()`.
- Verifikasi: probe windowed `probe_vis69` → `state=1`, `body_vis=true`, `label_vis=true`, `shadow_vis=true`.
- Perlu keputusan user? tidak (diminta langsung; "opsi 1" = TANDA terlihat + jumpscare).

### BUG-025 — Prompt interaksi tertutup hotbar
- Status: ✅ Fixed (Prompt 44h, 2026-12-08)
- Severity: Sedang (petunjuk tombol interaksi tak terbaca)
- Ditemukan di prompt: 44h   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Berdiri di dekat Evidence1/Camera1 di `lvl_1`.
- Hasil aktual: `ui_interact_prompt.tscn` di CanvasLayer layer 0, label y 620..660 → tertutup hotbar (layer 4, y ~590..704).
- Hasil diharapkan: prompt terlihat di atas hotbar, di bawah menu modal.
- Perbaikan: `layer` 0→5, `offset_top/bottom` 620/660→546/586.
- Verifikasi: probe `probe_vis69` (`rect_top=546`, `layer=5`) + `probe_inv70` (prompt tak menumpuk panel inventory).
- Perlu keputusan user? tidak (diminta langsung).

### BUG-026 — Spawn `lvl_1` tidak sesuai titik sprite Player di map
- Status: ✅ Fixed (Prompt 44h, 2026-12-08)
- Severity: Sedang (pemain muncul di tempat berbeda dari yang ditempatkan desainer)
- Ditemukan di prompt: 44h   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Jalankan `lvl_1` (langsung maupun via gerbang dari `lvl_pre_l1`).
- Hasil aktual: node `Player` di `scenes/maps/LEVEL_1.tscn` = `(285,-141)`, tetapi marker `default` (dipakai `SceneManager`) = `(-160,190)` → spawn di `(-160,190)`.
- Hasil diharapkan: spawn = titik sprite Player di map `(285,-141)` (pilihan user).
- Perbaikan: marker `default` `LEVEL_1.tscn` → `(285,-141)`; override `Player` di `lvl_1.tscn` juga `(285,-141)` agar F6 = in-game. (Menggantikan pilihan AS-137.)
- Verifikasi: probe `probe_spawn70` → `player=(285,-141) marker=(285,-141) MATCH=true`, `max_move_from_spawn≈54` (tidak terjebak).
- Perlu keputusan user? tidak (user memilih "Ikuti sprite di map: (285,-141)").

### BUG-027 — Tombol ▲/▼ hotbar tidak terlihat hingga item dipilih
- Status: ✅ Fixed (Prompt 44h, 2026-12-08)
- Severity: Rendah (fitur urut hotbar tidak ditemukan)
- Ditemukan di prompt: 44h   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Buka inventory (Tab) tanpa memilih kotak item.
- Hasil aktual: `scripts/ui_inventory.gd` `_update_actions()` menyembunyikan baris aksi (`actions.visible = has_selection`) → ▲/▼ tak terlihat.
- Hasil diharapkan: ▲/▼ dan petunjuknya mudah ditemukan.
- Perbaikan: baris aksi **selalu** tampil; ▲/▼ tampil tapi `disabled` saat belum memilih; hint "▲/▼ atur urutan hotbar".
- Verifikasi: probe `probe_inv70` → `actions_vis=true`, `up_vis=true`, `up_down disabled=true` (belum memilih).
- Perlu keputusan user? tidak (diminta langsung).

### BUG-028 — Tombol "Pakai" tidak muncul untuk sebagian item
- Status: ✅ Fixed (Prompt 44i, 2026-12-08)
- Severity: Major (item tidak bisa dipakai dari inventory)
- Ditemukan di prompt: 44i   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Buka inventory (Tab) dan pilih item selain `obat`/`perbekalan`/`baterai` (mis. `senter`, `sesajen`, atau `tablet`).
- Hasil aktual: `scripts/ui_inventory.gd` memakai daftar tetap `USABLE_ITEMS = ["obat", "perbekalan", "baterai"]` → tombol "Pakai" disembunyikan untuk item lain; item `tablet` bahkan belum terdaftar sama sekali.
- Hasil diharapkan: **semua** item punya aksi "Pakai" (permintaan user: "pastikan semua item bisa berfungsi").
- Perbaikan: bentuk pakai dipindah ke data — field `use` per item di `data/items/items.json`→`GameState._load_item_uses()/get_item_use()/is_item_usable()`; aksi terpusat `GameState.use_item()` (mengembalikan `{ok,message,action}`); `ui_inventory`/`ui_hud` memakai `is_item_usable()`/`use_item()`. Item yang belum punya aksi di tempat (bibit→tanam, sesajen→ritual) memberi **pesan** alih-alih tombol mati.
- Verifikasi: probe `probe_round2` → `usable tablet/senter/bibit/sesajen=true`; `use senter` ok, `use bibit` pesan tanam, `use tablet` → action `tablet`.
- Perlu keputusan user? tidak (diminta langsung).

### BUG-029 — Titik pasang kamera mengapung, tidak di tiang listrik
- Status: ✅ Fixed (Prompt 44i, 2026-12-08)
- Severity: Minor (tata letak; kamera tampak melayang)
- Ditemukan di prompt: 44i   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Jalankan `lvl_1` dan lihat dua titik pasang kamera (`l1_camera`).
- Hasil aktual: `Camera1` di `(100,-20)` & `Camera2` di `(340,60)` — tidak berada di tiang `TiangListrik` (`(91,184)`)/`TiangListrik2` `(122,-178)`; sprite camera `offset (0,-19.85)` sehingga tampak mengapung.
- Hasil diharapkan: titik pasang di **tiang listrik** (pilihan user).
- Perbaikan: `scenes/maps/LEVEL_1.tscn` `Camera1`→`(122,-178)`, `Camera2`→`(91,184)`; `scenes/items/env_camera_spot.tscn` sprite `offset (0,-150)` + `z_index=2`.
- Verifikasi: probe `probe_round2` → `spot Camera1 pos=(122,-178)`, `Camera2 pos=(91,184)`.
- Perlu keputusan user? tidak (user memilih "Pindah ke tiang listrik").

### BUG-030 — Mengambil bukti tidak membuka jendela fakta karhutla
- Status: ✅ Fixed (Prompt 44i, 2026-12-08)
- Severity: Minor (konten fakta tidak tersampaikan)
- Ditemukan di prompt: 44i   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Interaksi dengan `Evidence1`/`Evidence2` di `lvl_1`.
- Hasil aktual: kartu fakta hanya tampil setelah **semua** objektif selesai (`level_objectives._show_level_fact_card`), bukan saat bukti diambil; tidak ada jalur yang bisa dibuka/ditutup per bukti.
- Hasil diharapkan: mengambil bukti membuka jendela fakta karhutla yang **bisa ditutup**.
- Perbaikan: `data/levels/lvl_1_objectives.json` objektif `evidence` diberi `fact_on_collect: true`; `scripts/level_objectives.gd` `_show_evidence_fact_card()` (indeks kartu bergilir) + `_show_fact_card()`; `scripts/ui_fact_card.gd` `show_fact(fact, next_text)` (tombol "Tutup") + Esc menutup.
- Verifikasi: probe `probe_round2` → kartu tampil (`factcard_btn=Tutup`) lalu tertutup.
- Perlu keputusan user? tidak (diminta langsung).

### BUG-031 — Hantu Level 1 tidak terlihat berkeliaran di peta
- Status: ✅ Fixed (Prompt 44i, 2026-12-08)
- Severity: Major (hantu tak terlihat kecuali fase TANDA/jumpscare)
- Ditemukan di prompt: 44i   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Jalankan `lvl_1` dan amati penjaga hutan.
- Hasil aktual: hantu hanya tampil sesaat di fase TANDA (`recklessness` rendah) dan jumpscare; tidak ada mode berkeliaran yang terlihat terus.
- Hasil diharapkan: hantu **berkeliaran di peta** tanpa menyerang (pilihan user "Berkeliling di peta").
- Perbaikan: state `ROAM` di `scripts/enemy_guardian.gd` + parameter `guardian.roam_*` (`data/balance.json`); `scripts/guardian_spawner.gd` `@export roam_enabled`; `scenes/levels/lvl_1.tscn` `roam_enabled=true`, `guardian_attack_enabled=false` (tanpa damage).
- Verifikasi: probe `probe_round2` → guardian `state=3 (ROAM)`, bergerak `132,1 px` dalam ~1,5 dtk, `body_visible=true`.
- Perlu keputusan user? tidak (user memilih "Berkeliling di peta").

### BUG-032 — "Muat game dari menu utama gagal" (tidak dapat direproduksi; mitigasi)
- Status: 🟡 Investigating → ✅ Akar masalah ditemukan (Prompt 44i, 2026-12-08)
- Severity: Major (bila benar terjadi, memblokir lanjut main)
- Ditemukan di prompt: 44i   Branch/commit: `feat/lvl1-uses-level1-map`
- Langkah reproduksi:
  1. Menu utama → "Lanjutkan" → popup konfirmasi → konfirmasi.
- Hasil aktual: pada branch fitur (nama aplikasi `Sir I want my forest back`) semua slot termuat normal. **Akar masalah ditemukan saat merge `main`:** commit `cdb5288` di `main` mengubah `project.godot` `config/name` menjadi `"Sir I Want My Forest Back V 22"`. Godot memakai `config/name` untuk `user://`, jadi folder simpanan berpindah ke `.../app_userdata/Sir I Want My Forest Back V 22/` (kosong) sementara simpanan lama ada di `.../app_userdata/Sir I want my forest back/saves/` → "Muat" tampak gagal.
- Hasil diharapkan: memuat selalu menemukan simpanan yang benar.
- Perbaikan/mitigasi: (1) saat merge `main`, `config/name` **dikembalikan** ke `"Sir I want my forest back"` agar `user://` lama tetap terbaca; (2) pengawas transisi `SceneManager` (`TRANSITION_WATCHDOG_SEC`=12 dtk) memulihkan state bila transisi macet; (3) `scripts/ui_main_menu.gd` `await` hasil `load_from_slot` + `push_warning` bila gagal.
- Log/screenshot: docs/logs/70_round2_fixes.txt
- Dugaan penyebab / yang sudah dicoba: nama aplikasi (`config/name`) = penentu folder `user://`; jangan diubah tanpa migrasi simpanan.
- Perlu keputusan user? tidak (nama lama dipertahankan agar simpanan tidak hilang).

### BUG-033 — Warning engine saat membuka tablet kamera (`SubViewport` size dengan container `stretch`)
- Status: ✅ Fixed (Prompt 48, 2026-12-09)
- Severity: Minor (warning, bukan crash; umpan tetap tampil)
- Ditemukan di prompt: 48   Branch/commit: `feat/boss-camera-tablet`
- Langkah reproduksi:
  1. Buka tablet kamera (`ui_camera_monitor`) yang berisi `SubViewportContainer(stretch=true)` + `SubViewport`.
  2. `_layout()` menetapkan `_viewport.size` manual.
- Hasil aktual: `WARNING: Can't change the size of a SubViewport with a SubViewportContainer parent that has stretch enabled.` (dari `scripts/ui_camera_monitor.gd`).
- Hasil diharapkan: tanpa warning; ukuran umpan mengikuti container.
- Perbaikan: jangan menetapkan `_viewport.size` manual — `SubViewportContainer.stretch=true` sudah mengurus ukuran `SubViewport`.
- Verifikasi: probe headless `qa_tmp/probe_camera.tscn` (dihapus) → warning hilang; umpan & capture tetap bekerja.
- Perlu keputusan user? tidak.

### BUG-034 — Warning UID kedaluwarsa pada `npc_ibu.tscn` di scene desa
- Status: ⬜ Open (pre-existing; ditemukan saat Prompt 48d, tidak diperbaiki di prompt ini)
- Severity: Minor (warning; Godot otomatis memakai path teks, scene tetap normal)
- Ditemukan di prompt: 48d   Branch: `feat/boss-camera-tablet`
- Langkah reproduksi:
  1. Muat `res://scenes/levels/lvl_village.tscn`.
- Hasil aktual: `WARNING: res://scenes/levels/lvl_village.tscn:5 - ext_resource, invalid UID: uid://dtqjxid7878s4 - using text path instead: res://scenes/characters/npc_ibu.tscn`.
- Hasil diharapkan: tanpa warning (UID di ext_resource cocok dengan `npc_ibu.tscn.uid`).
- Catatan: bukan akibat perubahan 48d; perlu re-save scene di editor atau samakan UID.
- Perlu keputusan user? tidak.

> Baca AGENTS.md, PROGRESS.md, DECISIONS.md, ASSETS.md, dan docs/GDD.md. Cek PROGRESS.md: jika prerequisite belum ✅, laporkan dan jangan lanjut.

### Prompt 07 — Inventory & Shop
**Baca dulu:** AGENTS.md, PROGRESS.md, DECISIONS.md (D-006, D-012), ASSETS.md, docs/GDD.md §4.1, §4.2 (inventory, shop, gagal), §5.
**Prerequisite:** 06 ✅; GLoot terpasang di `addons/gloot` (jika belum, tanya user).
**Tugas:** Dua bagian berurutan; commit terpisah. Jika bagian A melewati 45 menit, berhenti dan laporkan.
- **A. Inventory (GLoot):** aktifkan plugin; `data/items/items.json` (protoset) berisi item `bibit`, `obat`, `perbekalan`, `baterai`, `sesajen` (nama Indonesia, ikon placeholder `@export`, `max_stack` dari data); inventory terbatas (kapasitas dari balance.json); `scenes/ui_inventory.tscn` sederhana (toggle tombol `inventory`/Tab); ganti `GameState.seed_count` dengan jumlah `bibit` di inventory (Prompt 06 menanam → mengonsumsi bibit). Jangan menambah mekanik pemakaian selain `bibit`.
- **B. Shop & upah:** `scenes/npc_shop.tscn` (`Interactable`) membuka `scenes/ui_shop.tscn` (daftar item + harga dari `data/items/items.json`, beli memakai `GameState.currency`, menolak bila uang/slot kurang). `GameState.grant_wage(amount)` dipanggil dari dialog/trigger pagi (hanya fungsi + 1 tombol uji). Simpan `GameState.safe_snapshot()` (currency + isi inventory) yang dipanggil saat shop ditutup dan saat fase MALAM dimulai (dasar aturan fail, D-012).
**File yang boleh disentuh:** `data/items/items.json`, `scenes/ui_inventory.tscn`, `scripts/ui_inventory.gd`, `scenes/npc_shop.tscn`, `scenes/ui_shop.tscn`, `scripts/ui_shop.gd`, `scripts/npc_shop.gd`, `autoload/game_state.gd`, `scripts/env_soil_patch.gd` (hanya penggantian `seed_count`), `project.godot` (input `inventory` dan enable plugin), `scenes/lvl_test_a.tscn`.
**JANGAN:** menulis harga/teks final (placeholder), membangun sistem item aktif lain, menambah save ke disk, membuat addon sendiri, refactor Prompt 06 di luar penggantian `seed_count`.
**DoD:** A: item bertambah/berkurang di UI; kapasitas penuh menolak; menanam mengonsumsi `bibit`. B: membeli mengurangi uang dan menambah item; uang kurang ditolak; `grant_wage` menaikkan currency; snapshot tersimpan dan dapat dipulihkan lewat fungsi `restore_snapshot()` (diuji manual); tidak ada error.
**Verifikasi MCP:** `run_project`; beli, tanam, `grant_wage`; `get_debug_output`; log nilai snapshot.
**Update dokumentasi:** PROGRESS.md (07), ASSETS.md (ikon item/UI shop), DECISIONS.md, BUGS.md.
**Git:** branch `feat/gameplay-l1`, commit `feat(inventory): gloot inventory` lalu `feat(shop): shop npc, wage, safe snapshot`, push ke branch.
**Jika gagal 2x:** stop total, tulis ke `BUGS.md` (format di file itu), jangan hapus/ubah kode lain, laporkan ke user.

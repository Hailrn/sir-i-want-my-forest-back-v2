# ECONOMY.md — Audit Ekonomi & Item

Status: hasil audit Prompt 18 (Bagian B). Angka di sini adalah **placeholder** yang
dibaca dari `data/balance.json` / `data/items/items.json`; tim Game Research menulis
nilai final. Dokumen ini menjelaskan apa yang **benar-benar terjadi** di kode, bukan
desain ideal.

## 1. Sumber & Pemakaian Uang

| Arah | Jumlah | Lokasi | Catatan |
|---|---|---|---|
| Masuk — upah pagi dari NPC desa | 30 (`wage.amount`) | `npc_dialog.gd` + `lvl1_wage.dialogue` (`do GameState.grant_wage()`) | Dijaga meta `l1_wage_paid`, hanya setelah `l1_completed` |
| Masuk — modal awal Level 1 | 20 (`level_1.start_currency`) | `level_objectives._ready()` | Dijaga meta `l1_supplies_given` |
| Keluar — belanja toko | harga item | `ui_shop.gd` | Tidak ada pengembalian uang |
| Keluar — perbaikan/pajak | — | tidak ada | Tidak ada sink lain |

Tidak ada income berulang: setelah upah pertama, uang pemain monoton turun. Level 2 dan
Level 3 tidak memberi pemasukan, sehingga pemain yang boros bisa masuk arena tanpa
sesajen — inilah alasan jaring pengaman Bagian B2 ada (lihat §4).

## 2. Audit Item (`data/items/items.json`, 5 item saat audit)

| Id | Harga | Stack | Efek di kode | Dipakai di | Status |
|---|---|---|---|---|---|
| `bibit` | 10 | 5 | `env_soil_patch` → tanam 1 bibit, `forest_health` naik | L1 (wajib 5), L2 (wajib 6) | ✅ berfungsi |
| `obat` | 15 | 3 | `use_medicine` (Q) → `heal(30)`: sanity **dan** HP | semua level | ✅ berfungsi |
| `perbekalan` | 8 | 3 | **sebelum Prompt 18: tidak ada efek** (hanya item hiasan) → kini `use_supplies` (R) memulihkan sanity 20 | semua level | ✅ diperbaiki Prompt 18 |
| `sesajen` | 25 | 2 | `env_altar` mengonsumsi 1 sesajen untuk ritual Level 3 | L3 | ✅ berfungsi (ada jaring pengaman) |
| `baterai` | 12 | 3 | **tidak ada efek apa pun** — tidak dibaca skrip mana pun, tidak dipakai kamera | — | ❌ **dihapus** Prompt 18 |

Catatan: `env_camera_spot` (memasang kamera) **tidak** memerlukan baterai; fitur rekaman
kamera tetap dipotong (AS-038). Karena itu `baterai` adalah item mati dan dihapus dari
`items.json` (tidak ada referensi lain di skrip, scene, dialog, maupun docs selain
`ASSETS.md`/`RINGKASAN_PROYEK.md` yang diperbarui).

## 3. Alur Uang per Level

1. **Prolog** — tanpa uang.
2. **Desa (awal)** — modal 20 dari `level_objectives` L1, belanja di toko.
3. **Level 1** — 5 bibit; perlu 5 tanam + 2 kamera + 2 bukti + 5 sawit.
4. **Desa (setelah L1)** — upah 30 (sekali), belanja lagi.
5. **Level 2** — bibit tambahan, tanpa pemasukan baru.
6. **Desa (setelah L2)** — tanpa upah; pemain harus sudah menyiapkan sesajen.
7. **Level 3** — ritual butuh 1 sesajen; kalau habis, altar memberi 1 gratis (§4).

## 4. Jaring Pengaman Ritual (Prompt 18)

`env_altar._ready()` memanggil `GameState.ensure_ritual_supply()`:

- Aktif bila `data/balance.json` → `boss.free_sesajen_if_missing = true` (default).
- Bila pemain masuk arena dengan 0 sesajen, diberikan 1 sesajen + pesan placeholder.
- Bila inventory penuh, `push_warning` (tidak crash) — kondisi ini hanya mungkin bila
  8 slot terisi item lain, yang secara desain tidak terjadi di arena.
- Efek: Level 3 tidak bisa buntu hanya karena ekonomi; ritual selalu bisa dicoba.

## 5. Aturan Gagal (D-012) — Apa yang Sebenarnya Disimpan

`GameState.safe_snapshot()` menyimpan **hanya** `{ currency, inventory (serialize GLoot) }`.
Snapshot diambil di:

- `ui_shop.close()` — tepat setelah pemain menutup toko,
- `GameState.set_phase(MALAM)` — awal fase malam,
- `level_objectives._ready()` — awal level (setelah perbekalan awal),
- `boss_makelar._ready()` — awal arena Level 3.

Saat gagal, `fail_handler` memanggil `restore_snapshot()`: `currency` dan isi inventory
dikembalikan ke snapshot terakhir, lalu Forest Health/kericuhan/posisi level direset.

Konsekuensi nyata untuk kalimat D-012 "item terakhir dibeli tetap":

- Item yang dibeli **sebelum** snapshot terakhir tetap ada (tidak hilang saat gagal).
- Item yang didapat **setelah** snapshot terakhir (mis. menemukan item di tengah level)
  **hilang** saat restore — perilaku ini disengaja: hadiah di dalam level harus diambil
  ulang.
- Uang yang sudah dibelanjakan "kembali" karena `currency` dipulihkan, sehingga pembelian
  setelah snapshot pada praktiknya gratis bila pemain langsung gagal. Ini celah desain
  yang **tidak diubah** Prompt 18 (di luar wewenang); dicatat sebagai risiko di §7.

## 6. Keseimbangan Kasar (placeholder)

| Metrik | Nilai | Sumber |
|---|---|---|
| Upah sekali | 30 | `wage.amount` |
| Total uang maksimum sebelum L3 | 50 (20 modal + 30 upah) | `level_1.start_currency` + `wage` |
| Biaya paket minimal L1 (5 bibit) | 50 bila beli semua | `items.bibit.price` |
| Biaya sesajen | 25 | `items.sesajen.price` |
| Kapasitas inventory | 8 slot | `inventory.capacity` |

Dengan 50 uang, pemain tidak bisa membeli 5 bibit (50) **dan** sesajen (25). Karena
bibit awal sudah diberikan gratis (`start_bibit = 5`) plus top-up `saplings_required`,
uang 50 sebenarnya bebas dipakai untuk obat/perbekalan/sesajen. Ini konsisten dengan
jaring pengaman §4, tetapi perlu ditinjau Game Research agar tekanan ekonomi tidak
terlalu longgar.

## 7. Risiko & Pertanyaan Terbuka

1. **Tidak ada income setelah upah pertama** — pemain yang menghabiskan uang di L1
   masuk L2/L3 hanya dengan item sisa. Jaring pengaman sesajen menutup kasus terburuk.
2. **Restore snapshot mengembalikan uang belanja** (§5) — bisa dieksploitasi dengan
   sengaja gagal setelah belanja. Keputusan desain; butuh persetujuan user untuk diubah.
3. **Harga belum dituning** — semua angka placeholder. Perlu pass balancing terpisah
   (bukan Prompt 18).
4. **`perbekalan` dan `obat` tumpang tindih** — keduanya memulihkan sanity; `obat` lebih
   kuat (30 + HP) tetapi lebih mahal. Bisa disederhanakan/dibedakan tim desain.
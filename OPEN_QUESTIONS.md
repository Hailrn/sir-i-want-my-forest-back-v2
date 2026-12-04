# Asumsi & Pertanyaan Terbuka

Jawab sebelum eksekusi Prompt 00.

1. **Judul:** semua dokumen kini memakai "Sir I want my forest back" (menggantikan "Penjaga Rimba"). Nama folder repo/binary diasumsikan `sir_i_want_my_forest_back`. Setuju?
2. **Addon:** apakah Dialogue Manager dan GLoot sudah terpasang manual di `addons/`? Kompatibilitas keduanya dengan Godot 4.7.2 belum saya verifikasi (tidak ada akses jaringan saat menyusun); agent akan mengecek di Prompt 00.
3. **Format dialog:** Dialogue Manager memakai format `.dialogue`, bukan JSON. Saya memutuskan dialog disimpan sebagai `data/dialog/*.dialogue` (tetap data-driven). Jika Game Research bersikeras menulis JSON, perlu skrip konversi (prompt tambahan). Setuju? (D-005)
4. **Tool MCP:** daftar tool di AGENTS.md §5 ditulis dari pengetahuan saya tentang repo Coding-Solo/godot-mcp, belum diverifikasi langsung. Perhatikan: tidak ada tool screenshot maupun export build; screenshot butuh akses shell, export lewat CLI.
4b. Apakah Godot 4.7.2 memang yang terpasang? Agent akan melaporkan hasil `get_godot_version`.
5. **Platform:** GDD hanya menyebut build PC/Windows (§8 Hari 13–14), prompt Anda meminta Windows + Linux. Saya mengikuti prompt (keduanya).
6. **Jenis hantu:** GDD §13.2 menyatakan belum diputuskan; prompt Anda menyebut Kuntilanak/Genderuwo/Pocong + 1 boss placeholder. Saya memakai ketiganya sebagai varian data di `guardians.json` (D-014). Setuju?
7. **Tile isometrik 64×32 dan skala gerak Y 0.5** (D-004, D-013) — setuju atau ada ukuran tile dari Ilustrator?
8. **Kamera pengintai:** GDD Level 1 mensyaratkan "pasang 2 kamera", tetapi fitur rekaman adalah Should. Di Prompt 10 kamera hanya titik interaksi/objektif. Apakah mau dibuatkan prompt kamera pengintai penuh (jika waktu cukup)?
9. **Urutan QA:** QA Sprint 1 dan 2 (15/16) saya jalankan setelah Prompt 05 dan 10; QA Sprint 3 digabung ke awal Prompt 17. Setuju, atau mau prompt QA Sprint 3 terpisah?
10. **Prefix tambahan:** `enemy_` dan `boss_` di luar konvensi awal (D-009). Setuju?
11. **Renderer:** Forward+ atau Compatibility? (Pengaruh ke performa di laptop anggota tim.)
12. **Export templates 4.7.2** untuk Windows/Linux sudah terpasang di Flatpak Anda?
13. **Kapasitas:** GDD memperkirakan programmer hanya ±20–25 jam, padahal 18 prompt × maks 45 menit ≈ 13,5 jam agent, ditambah review manusia. Konfirmasi ulang asumsi "10 jam per orang per minggu" (GDD §13.1).
14. **Repo:** apakah ada remote Git (agar "push ke branch fitur" bisa dilakukan)? Jika tidak, agent hanya commit lokal.

Jawaban:
1. ✅ Setuju
2. ✅ Sudah
3. ✅ Setuju (native Dialogue Manager). JSON nanti kalau perlu
4. ✅ Setuju — biar agent cek
4b. ✅ Sudah dikonfirmasi
5. ✅ Setuju (ignore "PC only" di GDD)
6. ✅ Setuju sebagai varian data
7. ✅ Setuju; revisi hanya kalau Ilustrator protes
8. ✅ Setuju (full feature hanya jika waktu)
9. ✅ Setuju — hemat sesi
10. ✅ Setuju
11. Forward+
12. ✅ Sudah
13. ✅ Konfirmasi
14. ✅ Sudah

## Pertanyaan & sisa nice-to-have — Prompt 21 (Kedalaman Gameplay)
Semua butir DoD Prompt 21 sudah dikerjakan dan diverifikasi otomatis (131/131 PASS). Butir
berikut adalah keputusan rasa/teks yang **butuh manusia / Game Research**, bukan blocker:
1. **Ambang varian ending** `ending.epilog_b_threshold` = 6 dan `epilog_c_threshold` = 10 di
   `data/balance.json` masih placeholder (run lengkap biasanya menanam 11 bibit). Perlu playtest
   untuk memastikan ending B/C tercapai tanpa grind.
2. **Pacing lingkaran hantu**: `boss.ghost_drain_per_sec` = 4.0 → fase murni ±25 dtk (target prompt
   25–40 dtk) dan `boss.windup` = 0.65 dtk. Perlu uji rasa (H-25/H-26 di `docs/HUMAN_CHECK.md`).
3. **Teks** `data/dialog/epilog_{a,b,c}.dialogue` dan label ringkasan/peringkat masih
   `[PLACEHOLDER — Game Research]`; `data/dialog/epilog.dialogue` lama dibiarkan tidak dipakai.
4. **Overlay kartu fakta tidak mem-pause gameplay** (asumsi diterima karena level praktis selesai);
   bila ingin pause penuh, perlu perubahan kecil di `level_objectives`/`ui_fact_card`.
5. **`fails` dihitung juga saat kalah boss** (termasuk retry); bila ringkasan sebaiknya memisahkan
   gagal level vs gagal boss, perlu kunci statistik tambahan.
6. **BUG-014** (`tutorial_seen` tidak direset) tetap terbuka — di luar scope Prompt 21.

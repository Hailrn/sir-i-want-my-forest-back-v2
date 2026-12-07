from pathlib import Path

p = Path("DECISIONS.md")
lines = p.read_text(encoding="utf-8").splitlines()
idx = -1
for i, line in enumerate(lines):
    if line.startswith("| AS-"):
        idx = i
assert idx >= 0, "AS table not found"
row = (
    "| AS-129 | Permintaan user 2026-12-07: **(A) potret balon dialog** — revisi AS-127: "
    "potret diskalakan dengan **satu faktor** agar muat lebar **dan** tinggi `PortraitFrame`, "
    "diletakkan tengah-bawah, `scale`/`pivot_offset` direset (4 ekspresi; bingkai 193x163). "
    "**(B) `scenes/maps/LEVEL_1.tscn` jadi level malam yang bisa dimainkan:** instance "
    "`player.tscn`, 2 `env_camera_spot`, 2 `env_evidence`, 1 `enemy_patrol`, `ExitDoor` + "
    "`LevelObjectives`/`UIObjectives`, HUD/ForestHealth/Inventory/PhaseOverlay/TutorialHint/"
    "AudioCues/EnvDarkness, `NavRegion`; 10 sawit masuk grup `l1_palm`; musuh mendapat "
    "`VisionArea/Flashlight` yang menyala hanya saat MALAM. Komposisi seni lama dipertahankan "
    "(root tidak di-Y-sort). **Asumsi:** bila scene dijalankan langsung (F6) tanpa state desa, "
    "`scripts/level_1_setup.gd` memberi 1 `senter` + daya penuh + petunjuk F (alur normal dari "
    "Rasman tidak berubah); `ExitDoor` memakai alur `level_objectives` L1 (pulang ke desa saat "
    "objektif selesai). Verifikasi: run scene tanpa SCRIPT/Parse Error; clearance 9 titik; probe "
    "objektif 2 kamera/2 bukti/5 sawit/5 bibit, sembunyi di semak, deteksi/tangkap sanity; render "
    "malam + lampu + senter musuh on/off; log `docs/logs/53_level1_playable.txt`. | — | Menunggu review |"
)
lines.insert(idx + 1, row)
p.write_text("\n".join(lines) + "\n", encoding="utf-8")
print("inserted AS-129 after line", idx + 1)

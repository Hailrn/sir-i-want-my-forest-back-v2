extends Node
## SignalBus — autoload stub (Sprint 0, Prompt 00).
## Hanya deklarasi sinyal awal. Tidak ada logika di sini.
##
## Catatan (Prompt 15b): tiap sinyal di bawah ini memang tidak dipakai **di dalam
## kelas ini** (hanya dideklarasikan, lalu dipancarkan/dihubungkan lintas skrip via
## `SignalBus.<nama>`), sehingga GDScript memunculkan warning "declared but never
## explicitly used in the class". Warning dibungkam dengan
## `@warning_ignore("unused_signal")` tanpa mengubah nama, parameter, atau sifat aktif
## sinyal. Jangan hapus anotasi sebelum sinyal benar-benar dipakai/hapus.

## Dipakai Prompt 03: dipancarkan `ui_dialogue_balloon`, dihubungkan `player`/`npc_dialog`.
@warning_ignore("unused_signal")
signal dialog_started
## Dipakai Prompt 03: dipancarkan `ui_dialogue_balloon`, dihubungkan `player`/`npc_dialog`.
@warning_ignore("unused_signal")
signal dialog_ended
## Dipancarkan GameState.set_phase() saat fase hari berganti (Prompt 05).
## `phase` memakai nilai enum GameState.Phase (SIANG=0, MALAM=1, PAGI=2).
@warning_ignore("unused_signal")
signal phase_changed(phase: int)
## NOT YET USED — dipakai di Prompt 06 (radius suara dari balance.json saat cabut/rawat sawit) dan Prompt 09/11 (enemy_patrol/guardian mendengar suara).
@warning_ignore("unused_signal")
signal noise_emitted
## NOT YET USED — dipakai di Prompt 09 (enemy_patrol melihat player) dan Prompt 11 (guardian).
@warning_ignore("unused_signal")
signal player_spotted

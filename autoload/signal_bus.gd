extends Node
## SignalBus — autoload stub (Sprint 0, Prompt 00).
## Hanya deklarasi sinyal awal. Tidak ada logika di sini.

signal dialog_started
signal dialog_ended
## Dipancarkan GameState.set_phase() saat fase hari berganti (Prompt 05).
## `phase` memakai nilai enum GameState.Phase (SIANG=0, MALAM=1, PAGI=2).
signal phase_changed(phase: int)
signal noise_emitted
signal player_spotted

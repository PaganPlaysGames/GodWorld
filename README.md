# GodWorld (Roblox MMO RPG Framework)

A polished Roblox MMO RPG foundation inspired by old-school progression MMOs, built for Rojo and Roblox Studio.

## What is included now

- Persistent player profiles with:
  - retry-based DataStore reads/writes
  - autosave loop
  - save-on-leave
  - save-all on server shutdown (`BindToClose`)
- Server-authoritative progression:
  - Attack, Defense, Magic, Mining, Woodcutting
  - scaling max health from Defense level
  - experience + level curve
- Combat gameplay:
  - hit chance, crit chance, and stat-based damage
  - weapon power contribution from inventory weapons
- Economy and content:
  - consumables (healing)
  - gatherable materials
  - item sell values + selling flow
- Questline content:
  - `FirstBlood`
  - `NoviceForager`
  - `TimberAndStone`
  - automatic quest chain progression
- Client polish:
  - expanded HUD (health/max health, gathering levels, inventory summary, quest tracker)
  - system message feed
  - useful dev hotkeys for fast iteration

## Project layout

- `src/ReplicatedStorage/Shared` shared config/remotes/utilities
- `src/ServerScriptService/Services` server-authoritative systems
- `src/ServerScriptService/Runtime` server bootstrap
- `src/StarterPlayer/StarterPlayerScripts` client controllers and UI

## Setup

1. Install Rojo and Roblox Studio.
2. Run:
   ```bash
   rojo serve
   ```
3. Connect Studio via Rojo plugin.
4. Play test (ideally with 2+ players to test PvP attack flow).

## Test controls in-game

- `F` attack another connected player
- `H` use one Bread (consumable)
- `J` sell one Copper Ore

## Notes

This repository is a robust vertical slice and framework. To reach full production MMO scale, extend with map zones, NPC AI, anti-cheat telemetry, crafting stations, and server-to-server shard services.

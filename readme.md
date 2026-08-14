# Mobs Beaver for Luanti (Minetest / Mineclonia)

> **Work in Progress (WIP)**: This mod is currently a work in progress, but this simple mob is already fully playable!

A semi-aquatic beaver mob for Luanti / Minetest / Mineclonia built using the TenPlus1 **Mobs Redo** API.

The beaver acts exactly like `mobs_animal` animals and is designed to work both as a standalone mod (`mobs_beaver`) and as an easily integrable drop-in file (`beaver.lua`) for any other mob package.

---

## Features

- **Amphibious Semi-Aquatic Life**: Roams naturally on land, walks on riverbanks and beaches, and dives/swims smoothly through water.
- **Natural Animations**:
  - `Stand`: Calm idle posture.
  - `Stand1` (Gnaw): Periodically nibbles and chews on sticks/wood.
  - `Walk` & `Run`: Quadruped locomotion on land.
  - `Fly` (Swim): Fluid swimming strokes while submerged in water.
  - `Jump` & `Attack`: Agile obstacle clearing and defensive attacks when provoked.
  - `Die`: Smooth death sequence.
- **Ecological Interaction**:
  - Beavers follow and can be tamed or bred using saplings, sticks, wood, apples, and carrots.
  - They nibble on dry shrubs, fallen twigs, saplings, and grass in the wild.
- **Standard Mobs Redo Interactions**:
  - **Feeding & Breeding**: Feed 6 suitable items to tame or trigger breeding.
  - **Taming**: Once tamed, can be renamed with nametags.
  - **Protection**: Right-click with a protection rune to protect from harm.
  - **Capture**: Can be captured using a lasso or net into a portable spawn egg.
- **Game Engine & Subgame Support**:
  - Luanti / Minetest 5.0+
  - Minetest Game (`default`, `farming`, `flowers`)
  - Mineclonia / MineClone2 (`mcl_core`, `mcl_farming`, `mcl_flowers`, `mcl_mobitems`)
  - Ethereal, Everness, and other biome mods
  - Lucky Block integration

---

## Drops

When defeated, beavers drop:
- `mobs:meat_raw` (1–2)
- `default:stick` (1–3)
- `mobs:leather` (0–1)

---

## Installation

### Option 1: As a Standalone Mod

1. Copy or clone the `mob_beaver` directory into your Luanti / Minetest `mods/` folder.
2. Enable `mobs` (Mobs Redo) and `mobs_beaver` in your world configuration.
3. Start the game. Beavers will naturally spawn near rivers, lakes, and wetlands.

---

### Option 2: Integrating into `mobs_animal` or Any Other Mob Package

The file `beaver.lua` is specifically designed for drop-in integration into other mob packages:

1. Copy `beaver.lua` into the target mod directory (e.g., `mobs_animal/beaver.lua`).
2. Copy `models/mobs_beaver.b3d` into `mobs_animal/models/`.
3. Copy `textures/mobs_beaver.png` and `textures/mobs_beaver_inv.png` into `mobs_animal/textures/`.
4. In `mobs_animal/init.lua`, simply add:
   ```lua
   ddoo("beaver")
   ```
   Or anywhere in your mod:
   ```lua
   dofile(core.get_modpath(core.get_current_modname()) .. "/beaver.lua")
   ```

`beaver.lua` automatically detects the enclosing mod name, initializes translations, registers the mob entity, handles spawning, configures spawn eggs, and establishes compatibility aliases (e.g. `mobs:beaver`, `mobs_animal:beaver`, `mobs_beaver:beaver`).

---

## Spawning Configuration

By default, beavers spawn in temperate, riverbank, lake, and grassy biomes with water neighbors:
- **Interval**: 60 seconds
- **Chance**: 8000
- **Light level**: Minimum 10
- **Height**: 0 to 120

To customize spawning, you can define a `spawn.lua` file inside the mod directory or use `mobs:spawn(...)` in your custom scripts.

---

## License

- **Code**: MIT License (c) 2026 ronrob-lu
- **Beaver 3D Model & Textures**: Creative Commons CC0 1.0 Universal (Public Domain) by berengma
- See [licence.md](file:///Users/theo/development/mob_beaver/licence.md) for full license text.

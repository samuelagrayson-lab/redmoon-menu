# REDMOON / Luna Crossing — Game Menu UI

- **Live interactive preview:** https://samuelagrayson-lab.github.io/redmoon-menu/
- **Direct Godot 4.7.2 package download (`.zip`):** https://samuelagrayson-lab.github.io/redmoon-menu/the-redmoon-menu.zip

---

# REDMOON Game Menu UI (Dec 20) — Godot 4.7.2 Drop-In Package

A complete, modular Godot 4.7.2 game menu UI matching the uploaded **REDMOON / Luna Crossing** concept mockup (`reference/menu_concept_reference.jpg`, 1500 × 845). Nothing in `05 Godot Art Source/` was modified.

This package works in two ways:
1. **Standalone Preview:** Open `godot_ready/project.godot` in Godot 4.7.2 and press **F5**. It launches directly into the menu with the nocturnal harbor 3D pedestal stage, glowing amber tab indicator, `CHARACTER` / `MAP` / `INVENTORY` / `SKILLS` tabs, `"—"` attribute placeholders, empty equipment slots, and controller/keyboard footer prompts.
2. **Drop-In for REDMOON:** Copy the four folders (`assets/`, `shaders/`, `scenes/`, `scripts/`) from `godot_ready/` into the root of your Godot project (`res://`).

## Who built it (credits)
Per Akyii's Dec 10 rule, every asset records who built it and what was used:

| Asset | Built by | Made with |
|---|---|---|
| `reference/menu_concept_reference.jpg` | Provided by Akyii | Uploaded game menu mockup reference (1500 × 845 JPEG) |
| `assets/ui/game_menu/luna_crossing_map.png` | Copied from `01 Luna Crossing/01 Full Map/MAP.png` | Real Luna Crossing island map with white studio background stripped to transparent PNG via Swift CoreGraphics |
| `scripts/ui/redmoon_loadout_data.gd` | Antigravity (Dec 22) | Hand-written Godot 4 `Resource` class implementing REDMOON's Lv. 500 scaling formula, 5-slot attire, Wand Core Lv. 400, quickbar, and `ConfigFile` persistence |
| `assets/characters/jasmine_v40_base.glb` | Copied unchanged from `05 Godot Art Source/assets/characters/custom/` | Canonical Jasmine v40 glTF 2.0 base character model with embedded PBR textures |
| `assets/weapons/wand_of_gaia.glb` | Copied unchanged from `03 Wand of Gaia/Wand of Gaia - Ready for Claude/` | Game-ready green-crystal Wand of Gaia glTF 2.0 (`0.94 m`, grip origin `(0,0,0)`, emissive crystal) |
| `assets/ui/game_menu/icons/*.png` | Antigravity (Dec 21) | `wand_of_gaia_icon.png` (clean cutout from `source_reference_front.png` via Swift CoreGraphics) + `wand_core_icon.png` + 5 engraved Lv. 500 attire slot icons |
| `assets/ui/game_menu/menu_backdrop_luna_crossing.png` | Antigravity (Dec 20) | Derived from Akyii's mockup via native Swift + CoreGraphics surgical UI-removal inpainting (all text, hairlines, glow bar, and boxes stripped; harbor scene preserved) |
| `assets/ui/game_menu/*.tres` | Antigravity (Dec 20) | Hand-authored Godot 4 `SystemFont`, `FontVariation`, and `Theme` resources |
| `shaders/ui/*.gdshader` | Antigravity (Dec 20–21) | Hand-written Godot 4 `canvas_item` shaders (edge vignette, fading hairlines, amber tab glow, spinning 360° dais turntable + rim light) |
| `scenes/ui/components/equipment_slot.tscn`, `scripts/ui/equipment_slot.gd` | Antigravity (Dec 20) | Hand-authored Godot 4 scene text and GDScript |
| `scenes/ui/menu_pedestal_stage.tscn`, `scripts/ui/menu_pedestal_stage.gd` | Antigravity (Dec 20) | Hand-authored Godot 4 3D scene using procedural `NoiseTexture2D`, primitive meshes, and lights |
| `scenes/ui/redmoon_game_menu.tscn`, `scripts/ui/redmoon_game_menu.gd` | Antigravity (Dec 20) | Hand-authored Godot 4 UI scene text and GDScript |
| `godot_ready/project.godot`, `README_GODOT.md` | Antigravity (Dec 20) | Hand-authored Godot 4 project config and documentation |

## Files and target paths

| File (inside `godot_ready/`) | Target path in REDMOON |
|---|---|
| `assets/ui/game_menu/luna_crossing_map.png` | `res://assets/ui/game_menu/luna_crossing_map.png` |
| `scripts/ui/redmoon_loadout_data.gd` | `res://scripts/ui/redmoon_loadout_data.gd` |
| `assets/characters/jasmine_v40_base.glb` | `res://assets/characters/jasmine_v40_base.glb` |
| `assets/weapons/wand_of_gaia.glb` | `res://assets/weapons/wand_of_gaia.glb` |
| `assets/ui/game_menu/icons/*.png` | `res://assets/ui/game_menu/icons/*.png` |
| `assets/ui/game_menu/menu_backdrop_luna_crossing.png` | `res://assets/ui/game_menu/menu_backdrop_luna_crossing.png` |
| `assets/ui/game_menu/redmoon_serif_base.tres` | `res://assets/ui/game_menu/redmoon_serif_base.tres` |
| `assets/ui/game_menu/font_title.tres` | `res://assets/ui/game_menu/font_title.tres` |
| `assets/ui/game_menu/font_header.tres` | `res://assets/ui/game_menu/font_header.tres` |
| `assets/ui/game_menu/font_label.tres` | `res://assets/ui/game_menu/font_label.tres` |
| `assets/ui/game_menu/font_value.tres` | `res://assets/ui/game_menu/font_value.tres` |
| `assets/ui/game_menu/redmoon_menu_theme.tres` | `res://assets/ui/game_menu/redmoon_menu_theme.tres` |
| `shaders/ui/menu_vignette.gdshader` | `res://shaders/ui/menu_vignette.gdshader` |
| `shaders/ui/hairline_fade.gdshader` | `res://shaders/ui/hairline_fade.gdshader` |
| `shaders/ui/amber_tab_glow.gdshader` | `res://shaders/ui/amber_tab_glow.gdshader` |
| `shaders/ui/dais_turntable_360.gdshader` | `res://shaders/ui/dais_turntable_360.gdshader` |
| `scenes/ui/components/equipment_slot.tscn` | `res://scenes/ui/components/equipment_slot.tscn` |
| `scripts/ui/equipment_slot.gd` | `res://scripts/ui/equipment_slot.gd` |
| `scenes/ui/menu_pedestal_stage.tscn` | `res://scenes/ui/menu_pedestal_stage.tscn` |
| `scripts/ui/menu_pedestal_stage.gd` | `res://scripts/ui/menu_pedestal_stage.gd` |
| `scenes/ui/redmoon_game_menu.tscn` | `res://scenes/ui/redmoon_game_menu.tscn` |
| `scripts/ui/redmoon_game_menu.gd` | `res://scripts/ui/redmoon_game_menu.gd` |

## Wiring into REDMOON (`main.tscn`)

1. Instance `res://scenes/ui/redmoon_game_menu.tscn` as a child of your main scene root (it is a `CanvasLayer` on `layer = 100` with `process_mode = PROCESS_MODE_ALWAYS`).
2. In the Inspector, set:
   - **`start_open`**: `false` (leave `true` only when previewing standalone).
   - **`background_mode`**:
     - `STATIC_TEXTURE` (default) — renders the clean UI-free `menu_backdrop_luna_crossing.png` harbor painting behind the UI (1:1 match to the mockup). Toggle **`composite_3d_character_over_backdrop`** to overlay a live 3D Jasmine model on the painted pedestal with a transparent `SubViewport`.
     - `LIVE_3D_STAGE` — uses the built-in procedural nocturnal harbor 3D scene inside the `SubViewport`.
     - `TRANSPARENT_OVERLAY` — hides the backdrop so the live game world shows through behind the edge vignette.
   - **`character_preview_scene`**: drag Jasmine's `.glb` / `.tscn` here to place her on the glowing pedestal. Players can drag left/right in the open center viewport to rotate her.
   - **`map_texture`**: assign your Luna Crossing `MAP.png` to display it in the **MAP** tab.
   - **`auto_bind_player`**: `true` automatically binds to `../Player` (or the first node in group `"player"`) and reads `hp`/`max_hp`, `mp`/`max_mp`, `sp`/`max_sp`, `base_damage`, `dp`, `weapon_mode`, `outfit_mode`, `food_count`, `mana_potions`, `inventory`, `current_zone`, and `main_quest_stage`. When no `Player` node exists, values remain `"—"` and slots stay empty.
   - **`pause_tree_when_open`**: set `true` if opening the menu should pause gameplay.
   - **`prompt_mode`**: `AUTO` switches between `LB / RB · B` (gamepad) and `Q / E · ESC` (keyboard) on input.

## GDScript API

Signals emitted by `RedmoonGameMenu`:
- `menu_opened`
- `menu_closed`
- `tab_changed(tab_name: String)`
- `slot_selected(category: String, index: int, item_data: Dictionary)`
- `item_used(item_data: Dictionary)`
- `item_equipped(item_data: Dictionary, category: String)`
- `skill_selected(skill_data: Dictionary)`

Key methods:
```gdscript
$RedmoonGameMenu.open_menu()          # or open_menu(1) for MAP
$RedmoonGameMenu.close_menu()
$RedmoonGameMenu.toggle_menu()
$RedmoonGameMenu.set_location_subtitle("LUNA CROSSING")
$RedmoonGameMenu.set_attributes({
    "health": "150 / 150",
    "energy": "95 / 95",
    "stamina": "100 / 100",
    "damage": "16",
    "defense": "12",
})
$RedmoonGameMenu.set_weapon_slot({
    "name": "Wand of Gaia",
    "category": "GEAR",
    "equip_slot": "weapon",
    "description": "Relic orb wand.",
    # "icon": preload("res://...png"), # optional Texture2D
})
$RedmoonGameMenu.set_core_slot({"name": "Boss Core", "category": "GEAR"})
$RedmoonGameMenu.set_attire_slot(1, {"name": "Harbor Coat", "category": "GEAR"})
$RedmoonGameMenu.set_character_scene(preload("res://assets/characters/custom/jasmine_walk_in_place.glb"))
```

## Controls
- **Open / Close menu:** **`I`** (or `ui_menu` / gamepad **Back/Select**) opens; **`Esc`**, gamepad **`B`**, or clicking **`CLOSE`** closes (consumes `Esc` cleanly in `_input` so `game_menus.gd` Options never pops open simultaneously).
- **HUD & `main.tscn` coordination:** Instances on `layer = 105` (above `HUD`, below `game_menus.gd` at `layer = 110`). Automatically starts closed and pauses the tree when `../Player` exists (`auto_close_when_player_present = true`), and hides/restores sibling `../HUD` while open.
- **Switch tabs:** `LB` / `RB` (gamepad), `Q` / `E` or `Tab` / `Shift+Tab` (keyboard), or click a tab header.
- **Rotate dais / Jasmine:** Idle spin runs automatically (press **`Space`** to pause/resume); drag left/right with mouse or use **gamepad right stick** (`JOY_AXIS_RIGHT_X`).
- **Map zoom & pan:** Mouse wheel zooms (`1.0x–3.0x`), left-drag pans, and `PlayerPin` tracks `../Player.global_position` inside `map_world_bounds`.
- **Quickbar & persistence:** Click slots **`1`–`8`** on the `SKILLS` tab to bind the selected skill to `player.quickbar` and save to `user://redmoon_loadout.cfg` via `RedmoonLoadoutData`.

## Optional: Upgrade to Cinzel Font
`redmoon_serif_base.tres` is a `SystemFont` that prefers **Cinzel**, **Cormorant Garamond**, and **Trajan Pro**, falling back cleanly to **Palatino**, **Baskerville**, **Georgia**, or **Times New Roman** on macOS/Windows/Linux. For 100% identical letterforms across every platform:
1. Download the free SIL OFL **Cinzel** font (`Cinzel-Regular.ttf`).
2. Drop it into `assets/ui/game_menu/`.
3. Point `base_font` in `font_title.tres`, `font_header.tres`, `font_label.tres`, and `font_value.tres` to that `.ttf`.

## Verification Note
Verified live in **Godot 4.7.2 Forward+ (Metal 4.0, Apple M4)**:
- Full headless `--import --quit` passed cleanly (exit code `0`) across all PNG textures, GLBs, shaders, scenes, and GDScripts (`RedmoonLoadoutData` registered cleanly).
- All 4 tabs (`CHARACTER`, `MAP`, `INVENTORY`, `SKILLS`) rendered and visually inspected via live Forward+ screenshot capture (`1280×720`) with **0 script/shader/import errors**:
  - `CHARACTER`: floating Jasmine (`jasmine_v40_base.glb`), upright `wand_of_gaia.glb` with subtle emerald crystal kiss, spinning 360° amber dais shader, `ATTRIBUTES LV. 500`, 5 `ATTIRE` icons, `WEAPON` (`Wand of Gaia LV 500`), `CORE` (`Wand Core LV 400`).
  - `MAP`: transparent-cutout `luna_crossing_map.png` over dark harbor frame with Central Plaza player pin.
  - `INVENTORY` & `SKILLS`: padded dark-obsidian frames, icon grid, `USE`/`EQUIP`, and quickbar slots `1`–`8`.

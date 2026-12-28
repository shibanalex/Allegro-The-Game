# Allegro: The Game

Early Godot 4.8 prototype of a 2D narrative RPG with top-down interiors, custom 2D lighting/occlusion, post-processing shaders, and offline Python tools for building tilesets and normal maps.

## Structure

- `title_screen.tscn`, `scripts/title_screen.gd` — title screen with threaded scene preloading
- `intro_cutscene.tscn`, `scripts/intro_cutscene.gd` — `320x180` Bayer 4x4 dithered opening sequence
- `house_modular.tscn`, `dorm_modular.tscn` — Y-sorted modular interiors (`32x32` tile atlases, `PointLight2D`, wall occluders)
- `scripts/player.gd` — 4-direction movement and footstep audio triggers
- `scripts/room_atmosphere.gd`, `scripts/interaction_box.gd` — ambient lighting, lamp toggle (`F`), and object inspection (`E`)
- `scripts/dynamic_shadow.gd` — contact shadows and light-driven directional shadows
- `assets/shaders/` — `night_film.gdshader`, `light_shaft.gdshader`, `window_projection.gdshader`
- `tools/` — Python (`Pillow`, `numpy`, `scipy`) and Godot headless scripts for atlas packing, normal generation, and collision/playthrough checks

## Running

Open `project.godot` in Godot 4.8+ and run (`title_screen.tscn` is the main scene).

Headless checks:

```bash
godot --headless --script res://tools/verify_room_play.gd
godot --headless --script res://tools/verify_house_collision.gd
```

Normal map sync after editing tileset PNGs:

```bash
python3 tools/sync_normals.py
```

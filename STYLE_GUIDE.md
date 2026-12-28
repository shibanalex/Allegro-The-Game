# Visual Style Guide

## Direction

- **Top-down world:** nearest-neighbor pixel art (`32x32` tile grid, `48x48` character sheet) quantized to a 30-color dual-temperature palette with subtle Bayer `4x4` halftone dithering in midtones (`tools/apply_diary_palette.py`).
- **Characters:** `48x48` sprites (`12-16` colors, crisp `#121116` outlines, zero Lanczos blur).
- **Photo-dithered layer:** `320x180` / cut-in frames in 4-6 tone Bayer `4x4` dithered photography for cutscenes (`bed_intro_bg.png`), `assets/interactions/*` inspection windows, dreams, and selective uncanny wall/prop anchors.
- **Portraits:** `512x512` ink/charcoal or dithered portraits for close characters; hatched faceless silhouettes for the outside world.
- **Lighting & post-processing:** soft winter dusk (`CanvasModulate`), local `PointLight2D` with `LightOccluder2D`, `DynamicShadow`, and normal maps (`CanvasTexture`). `tilt_shift_amount = 0.0`, subdued `bloom_strength = 0.14`, subtle paper/grain + dramatic VHS (`vhs_strength = 0.10` baseline, spiking to `0.65-0.90` on memory flashes and dreams via `trigger_vhs_flash()`).
- **UI:** unified frameless smoked gradient + 1px `#d8e2ee` hairlines and cut-in frames across title screen, intro cutscene, and interactions.

## Master Palette (`assets/allegro_sepia_score.gpl`, 30 colors)

- **Ink / void:** `#121116`, `#1c1a21`
- **Cold winter slate:** `#1b2332`, `#293447`, `#3c4b66`, `#53647f`, `#6b7e9c`, `#889ab5`, `#a5b6cc`
- **Cool neutral / plaster:** `#2f3238`, `#4c5057`, `#73777d`, `#9ea2a6`
- **Dry muted walnut:** `#261d1a`, `#382b25`, `#4c3b32`, `#614c40`, `#786051`, `#917765`
- **Aged paper / skin / lamp:** `#aa937c`, `#c2ae96`, `#d6c7b2`, `#e4dac8`, `#d4a662`
- **Rare carmine / dusty plum (<10%):** `#3d1a1e`, `#4e2e36`, `#693f48`, `#5e252a`, `#803438`, `#a1494b`

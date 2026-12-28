# Visual Style Guide

## Direction

- Top-down interiors: nearest-neighbor pixel art (`16x16` / `32x32` tile grid, `48x48` character sheet) with soft interior shading inside crisp dark outlines (`#1a1514` / `#362a24`).
- Dialogue portraits: `512x512` ink/charcoal portraits in a 3-4 tone range.
- Cutscenes: `320x180` ordered Bayer 4x4 dithered frames.
- Lighting: `CanvasModulate` ambient base, local `PointLight2D` sources with wall occluders, and subtle post-processing (`night_film.gdshader`).

## Palette (`assets/allegro_sepia_score.gpl`)

- Paper / light: `#f4ecd8`, `#e1d4ba`, `#c6b497`, `#9e8b70`
- Ink / wood: `#75604a`, `#524133`, `#362a24`, `#1a1514`
- Cold shadows: `#a8adb0`, `#6c747d`, `#3d424d`, `#21232e`
- Accents (<10% of frame): `#b03636`, `#781c20`, `#d9a661`

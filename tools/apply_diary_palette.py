#!/usr/bin/env python3
"""Quantize top-down sprites and tilesets to the 30-color diary palette with subtle Bayer 4x4 halftones."""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent

PALETTE_HEX = [
    # Ink / Void
    "#121116", "#1c1a21",
    # Cold winter slate-blue
    "#1b2332", "#293447", "#3c4b66", "#53647f", "#6b7e9c", "#889ab5", "#a5b6cc",
    # Cool neutral
    "#2f3238", "#4c5057", "#73777d", "#9ea2a6",
    # Dry muted walnut
    "#261d1a", "#382b25", "#4c3b32", "#614c40", "#786051", "#917765",
    # Aged paper / skin / warm lamp
    "#aa937c", "#c2ae96", "#d6c7b2", "#e4dac8", "#d4a662",
    # Rare carmine / dusty plum
    "#3d1a1e", "#4e2e36", "#693f48", "#5e252a", "#803438", "#a1494b",
]
PAL_RGB = np.array(
    [[int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16)] for h in PALETTE_HEX],
    dtype=np.float32,
)

BAYER_4X4 = (
    np.array(
        [
            [0, 8, 2, 10],
            [12, 4, 14, 6],
            [3, 11, 1, 9],
            [15, 7, 13, 5],
        ],
        dtype=np.float32,
    )
    / 16.0
    - 0.5
)


def to_perceptual(rgb: np.ndarray) -> np.ndarray:
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    y = 0.299 * r + 0.587 * g + 0.114 * b
    u = (b - y) * 0.565
    v = (r - y) * 0.713
    return np.stack([y * 1.35, u * 1.15, v * 1.18], axis=-1)


PAL_PERC = to_perceptual(PAL_RGB)


def stylize_image(
    im: Image.Image,
    dither_amp: float = 7.0,
    desat: float = 0.24,
    cool_shift: float = 0.14,
    preserve_outline: bool = True,
) -> Image.Image:
    arr = np.asarray(im.convert("RGBA"), dtype=np.float32)
    h, w = arr.shape[:2]
    alpha = arr[..., 3]
    fg = alpha > 128
    rgb = arr[..., :3].copy()

    # Protect muted reds/plums from losing their hue when pulling down wood saturation
    redness = np.clip((rgb[..., 0] - np.maximum(rgb[..., 1], rgb[..., 2])) / 45.0, 0.0, 1.0)
    eff_desat = desat * (1.0 - 0.55 * redness)

    lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
    rgb = rgb * (1.0 - eff_desat[..., None]) + lum[..., None] * eff_desat[..., None]

    shadow_w = np.clip(1.0 - lum / 140.0, 0.0, 1.0)[..., None]
    rgb = rgb + shadow_w * cool_shift * np.array([-5.0, -2.0, 13.0], dtype=np.float32)
    rgb = np.clip(rgb, 0.0, 255.0)

    bayer = np.tile(BAYER_4X4, (h // 4 + 1, w // 4 + 1))[:h, :w]
    is_outline = preserve_outline & fg & (rgb.max(axis=-1) < 34.0)
    mid_weight = np.clip(1.0 - np.abs(lum / 255.0 - 0.45) * 1.9, 0.15, 1.0)
    dither_rgb = np.where(
        is_outline[..., None],
        rgb,
        np.clip(rgb + (bayer * dither_amp * mid_weight)[..., None], 0.0, 255.0),
    )

    p_in = to_perceptual(dither_rgb)
    out_idx = np.zeros((h, w), dtype=np.int32)
    for y in range(h):
        diff = p_in[y, :, None, :] - PAL_PERC[None, :, :]
        out_idx[y] = (diff * diff).sum(axis=-1).argmin(axis=-1)

    out_rgb = PAL_RGB[out_idx]
    out_rgb = np.where(is_outline[..., None], PAL_RGB[0], out_rgb)

    out = np.zeros((h, w, 4), dtype=np.uint8)
    out[fg, :3] = out_rgb[fg].astype(np.uint8)
    out[fg, 3] = 255
    return Image.fromarray(out, "RGBA")


def count_colors(im: Image.Image) -> int:
    a = np.asarray(im.convert("RGBA"))
    fg = a[a[..., 3] > 128][:, :3]
    return len(np.unique(fg.reshape(-1, 3), axis=0)) if len(fg) else 0


TARGETS = [
    # Characters (crisp silhouettes, minimal halftone noise)
    ("assets/characters/hero_allegro_sheet.png", 5.0, 0.22, 0.14),
    ("assets/characters/hero_tired_sheet.png", 5.0, 0.22, 0.14),
    # Furniture & props (controlled halftone, clean wood/blankets)
    ("assets/tilesets/house_furniture_atlas.png", 6.5, 0.26, 0.14),
    ("assets/tilesets/boy_room_furniture.png", 6.5, 0.26, 0.14),
    ("assets/tilesets/house_props_atlas.png", 5.5, 0.20, 0.12),
    ("assets/tilesets/simple_desk.png", 6.5, 0.26, 0.14),
    ("assets/tilesets/upright_piano_worn.png", 6.5, 0.24, 0.14),
    ("assets/tilesets/kitchen_wall_unit.png", 6.5, 0.26, 0.14),
    ("assets/tilesets/kitchen_table.png", 6.5, 0.26, 0.14),
    ("assets/tilesets/kitchen_chair_l.png", 5.5, 0.26, 0.14),
    ("assets/tilesets/kitchen_chair_r.png", 5.5, 0.26, 0.14),
    # Room architecture atlases (walls & floorboards carry stronger Bayer texture)
    ("assets/tilesets/house_atlas.png", 9.0, 0.26, 0.16),
    ("assets/tilesets/dorm_a_atlas.png", 9.0, 0.26, 0.16),
]


def main() -> None:
    for rel, amp, desat, cool in TARGETS:
        path = ROOT / rel
        if not path.is_file():
            continue
        im = Image.open(path).convert("RGBA")
        before = count_colors(im)
        out = stylize_image(im, dither_amp=amp, desat=desat, cool_shift=cool)
        after = count_colors(out)
        out.save(path)
        print(f"{rel}: {before:5d} -> {after:2d} colors")


if __name__ == "__main__":
    main()

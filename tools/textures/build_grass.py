"""Draws the clumps of puna grass for the grass cards (docs/DECISIONS/0030).

    python3 tools/textures/build_grass.py [out.png]

Needs numpy, scipy and Pillow. Drawn here from seeded strokes: no photographs, nothing
downloaded. One sheet of 4 x 2 cells: the top row, four clumps of ichu; the bottom row, four
of short grass. R: tone of each blade, G: how dry it is (0 green, 1 straw), B: how much light
goes through it (thin tips), A: cover. The root of a clump sits on the bottom edge of its cell.
"""

import math
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

OUT = "assets/environment/materials/grass.png"
CELL = 512
OVER = 3
S = CELL * OVER


def blade(draw, rng, x0: float, lean: float, height: float, width: float, droop: float, tone, dry) -> None:
    """A tapering blade, drawn from its root to its tip in short pieces."""
    n = 22
    pts = []
    for i in range(n + 1):
        t = i / n
        x = x0 + lean * height * (t**1.7)
        y = height * (t - droop * t**3.2)
        pts.append((x, S - 1 - y))
    for i in range(n):
        t = i / n
        w = max(width * (1.0 - t) ** 0.6 * (0.75 + 0.5 * min(t * 6, 1)), 1.2)
        (ax, ay), (bx, by) = pts[i], pts[i + 1]
        dx, dy = bx - ax, by - ay
        ln = math.hypot(dx, dy) or 1.0
        nx, ny = -dy / ln * w / 2, dx / ln * w / 2
        # Dark at the heart of the clump, bright towards the tips.
        shade = tone * (0.42 + 0.58 * min(t * 1.7, 1.0))
        light = 0.15 + 0.85 * t
        for side, k in ((-1, 0.82), (1, 1.12)):
            fill = (int(np.clip(shade * k, 0, 1) * 255), int(np.clip(dry + 0.25 * t, 0, 1) * 255), int(light * 255), 255)
            draw.polygon([(ax, ay), (bx, by), (bx + side * nx, by + side * ny), (ax + side * nx, ay + side * ny)], fill=fill)


def clump(rng, tall: bool) -> np.ndarray:
    img = Image.new("RGBA", (S, S), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    count = 150 if tall else 90
    # From the back to the front, the front ones lighter.
    for i in range(count):
        near = i / count
        spread = rng.normal(0, 1)
        x0 = S * (0.5 + spread * (0.055 if tall else 0.16))
        lean = np.clip(spread * 0.2 + rng.normal(0, 0.17 if tall else 0.2), -0.62, 0.62)
        height = S * (rng.uniform(0.5, 0.97) if tall else rng.uniform(0.3, 0.9)) * (1 - 0.35 * abs(lean))
        width = S * (rng.uniform(0.0045, 0.0085) if tall else rng.uniform(0.008, 0.015))
        blade(draw, rng, x0, lean, height, width, rng.uniform(0.02, 0.3) * abs(lean) * 2,
              np.clip(0.5 + 0.3 * near + rng.normal(0, 0.1), 0.2, 1), np.clip(rng.normal(0.62 if tall else 0.45, 0.22), 0, 1))
    if tall:
        # Seed heads: a few thin stalks above the rest.
        for _ in range(7):
            lean = rng.normal(0, 0.2)
            blade(draw, rng, S * (0.5 + rng.normal(0, 0.04)), lean, S * rng.uniform(0.9, 0.99) * (1 - 0.3 * abs(lean)), S * 0.004, 0.05, 0.95, 0.95)
    a = np.asarray(img).astype(np.float32) / 255
    # Colour under the transparent pixels, so that no dark edge bleeds into the blades.
    hard = a[..., 3] > 0.5
    idx = ndimage.distance_transform_edt(~hard, return_distances=False, return_indices=True)
    a[..., :3] = a[idx[0], idx[1], :3]
    # Nothing touches the border of the cell but the root.
    a[:, : OVER * 4, 3] = a[:, -OVER * 4 :, 3] = 0
    a[: OVER * 4, :, 3] = 0
    return a.reshape(CELL, OVER, CELL, OVER, 4).mean((1, 3))


def main() -> None:
    rng = np.random.default_rng(1438)
    rows = [np.concatenate([clump(rng, tall) for _ in range(4)], 1) for tall in (True, False)]
    sheet = np.concatenate(rows, 0)
    Image.fromarray((np.clip(sheet, 0, 1) * 255).round().astype(np.uint8), "RGBA").save(sys.argv[1] if len(sys.argv) > 1 else OUT)


main()

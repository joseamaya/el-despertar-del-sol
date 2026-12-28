"""Builds the textures of the people (docs/fases/F15-personajes.md).

    python3 tools/textures/build_people.py [hair | tufts | weave]...

Needs numpy, scipy and Pillow, and MakeHuman's CC0 "system assets" pack (MPFB_ASSETS).

- skin_<who>.png: MakeHuman's skin with its own colour divided out (mid grey: the colour of
  the character's GarmentLook as it is), and the eyes in the part of the trunk nobody sees.
- hair.png: locks drawn here from seeded noise (B: tone, A: cover), and the brows.
- tufts.png: two short tufts and a long one, one under the other, for the cards of hair of
  tools/blender/tufts.py (B: tone, A: cover).
- weave.png: wool woven by hand, drawn here. R, G: slope; B: tone; A: height.
"""

import os
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

import build_materials as materials

_BLENDER = os.path.expanduser("~/.config/blender/5.2/extensions")
ASSETS = os.environ.get("MPFB_ASSETS", os.path.join(_BLENDER, ".user/blender_org/mpfb/data"))
OUT = "assets/characters/people"
SKINS = {
    "young_man": "young_asian_male",
    "man": "middleage_asian_male",
    "old_man": "old_asian_male",
    "young_woman": "young_asian_female",
}
SIZE = 2048
# Where the eyes go, in shares of the texture: over the belly (tools/blender/people.py).
EYES = (0.28, 0.28, 0.16)
# A patch of the upper arms, whose colour stands for the whole skin.
PLAIN = (0.30, 0.09, 0.46, 0.18)
HAIR = (1024, 1024)


def to_linear(c: np.ndarray) -> np.ndarray:
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def to_srgb(c: np.ndarray) -> np.ndarray:
    c = np.clip(c, 0.0, 1.0)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def _read(path: str, size: int) -> np.ndarray:
    return np.asarray(Image.open(path).convert("RGB").resize((size, size), Image.LANCZOS), float) / 255.0


def skin(name: str) -> np.ndarray:
    folder = os.path.join(ASSETS, "skins", name)
    png = [f for f in os.listdir(folder) if f.endswith(".png")][0]
    tone = to_linear(_read(os.path.join(folder, png), SIZE))
    x0, y0, x1, y1 = [int(c * SIZE) for c in PLAIN]
    mean = tone[y0:y1, x0:x1].reshape(-1, 3).mean(axis=0)
    # Half of the hue variation stays: lips, ears and knuckles are redder than the rest.
    out = tone / mean * 0.25
    # The trunk is under the clothes: one colour, but for the neck and the arms.
    y, x = np.mgrid[0:SIZE, 0:SIZE] / SIZE
    trunk = (x > 0.17) & (x < 0.60) & (y > 0.25) & (y < 0.62)
    out[trunk] = 0.25
    out = to_srgb(out)
    side = int(EYES[2] * SIZE)
    left, top = int(EYES[0] * SIZE), int(EYES[1] * SIZE)
    eye = _read(os.path.join(ASSETS, "eyes", "materials", "brown_eye.png"), side)
    # A dark brown, nearly black iris, and a white that is not white.
    red = np.clip((eye[..., 0] - eye[..., 2]) * 3.0, 0.0, 1.0)[..., None]
    eye = eye * (1.0 - red) * np.array([0.86, 0.82, 0.78]) + red * eye * np.array([0.5, 0.55, 0.8])
    out[top : top + side, left : left + side] = eye
    return out


def hair() -> np.ndarray:
    """Left three quarters: locks hanging, tiling sideways, their ends ragged at the bottom.
    The rest: the brows, one over the other."""
    rng = np.random.default_rng(31)
    h, w = HAIR
    span = w * 3 // 4
    fine = np.zeros((h, span))
    for scale, amp in ((0.6, 1.1), (1.6, 1.0), (4.0, 0.7), (12.0, 0.45)):
        line = ndimage.gaussian_filter1d(rng.standard_normal((4, span)), scale, axis=1, mode="wrap")
        line /= line.std()
        # Each lock keeps its tone down its length and drifts a little.
        rows = ndimage.zoom(line, (h / 4, 1), order=3, mode="nearest")[:h]
        fine += rows * amp
    fine /= fine.std()
    tone = np.clip(0.5 + fine * 0.14, 0.05, 1.0)
    lock = ndimage.gaussian_filter1d(rng.standard_normal(span), 7.0, mode="wrap")
    thin = ndimage.gaussian_filter1d(rng.standard_normal(span), 1.4, mode="wrap")
    end = 0.93 + 0.035 * lock / lock.std() + 0.02 * thin / thin.std()
    v = np.arange(h)[:, None] / h
    cover = np.clip((end[None, :] - v) * 40.0 + 0.5, 0.0, 1.0)
    out = np.zeros((h, w, 4))
    out[:, :span] = np.stack([tone, tone, tone, cover], axis=-1)
    out[:, span:, :3] = 0.35
    side = w - span
    brow = Image.open(os.path.join(ASSETS, "eyebrows", "eyebrow001", "eyebrow001.png")).convert("RGBA")
    alpha = np.asarray(brow.resize((side, side), Image.LANCZOS), float)[..., 3] / 255.0
    out[:side, span:, 3] = np.clip(alpha * 1.5, 0.0, 1.0)
    return out


def tufts() -> np.ndarray:
    return np.vstack([tuft(np.random.default_rng(77 + k), 512, k == 2) for k in range(3)])


def tuft(rng, side: int, lock: bool) -> np.ndarray:
    """Strands from the root, at the top: a short tuft that opens, or a lock that closes."""
    scale = 2
    n = side * scale
    tone, cover = Image.new("L", (n, n), 0), Image.new("L", (n, n), 0)
    draw, mask = ImageDraw.Draw(tone), ImageDraw.Draw(cover)
    count = 150 if lock else 105
    for _ in range(count):
        root = rng.uniform(0.12, 0.88) if lock else rng.uniform(0.2, 0.8)
        close = 0.72 if lock else 1.2
        tip = 0.5 + (root - 0.5) * close + rng.normal(0.0, 0.035 if lock else 0.05)
        length = rng.uniform(0.62, 0.97) if lock else rng.uniform(0.5, 0.96)
        bow = rng.normal(0.0, 0.05)
        light = rng.normal(0.5, 0.13)
        wide = rng.uniform(3.2, 6.0) * scale
        steps = 14
        line = []
        for s in range(steps + 1):
            t = s / steps
            x = root + (tip - root) * t * t + bow * np.sin(np.pi * t)
            line.append((float(np.clip(x, 0.04, 0.96)) * n, (0.01 + length * t) * n))
        for s in range(steps):
            t = s / steps
            w = max(1, round(wide * (1.0 - 0.75 * t)))
            shade = int(np.clip(light * (0.5 + 0.75 * t), 0.05, 1.0) * 255)
            draw.line([line[s], line[s + 1]], fill=shade, width=w)
            mask.line([line[s], line[s + 1]], fill=255, width=w)
    cover = np.asarray(cover.resize((side, side), Image.BOX), float) / 255.0
    drawn = np.asarray(tone.resize((side, side), Image.BOX), float) / 255.0
    # Between the strands, the tone of those around: no dark or pale rims.
    spread, weight = ndimage.gaussian_filter(drawn, 8.0), ndimage.gaussian_filter(cover, 8.0)
    around = np.where(weight > 1e-3, spread / np.maximum(weight, 1e-3), 0.4)
    value = drawn + around * (1.0 - cover)
    return np.stack([value, value, value, cover], axis=-1)


def weave() -> np.ndarray:
    """A weft-faced plain weave, sixteen warps to the tile, its yarn uneven as hand-spun is."""
    rng = np.random.default_rng(7)
    n = materials.N
    y, x = np.mgrid[0:n, 0:n] / n
    slub = materials.noise(rng, 1.6, 2, 40, (1.0, 4.0)) * 0.12
    wander = materials.noise(rng, 2.4, 1, 12) * 0.05
    warps, wefts = 32, 64
    u, v = x * warps + wander, y * wefts + wander * 2.0
    over = np.where((np.floor(v) % 2) == 0, u, u + 1.0)
    bump = np.abs(np.sin(np.pi * over * 0.5)) ** 0.7 * np.abs(np.sin(np.pi * v)) ** 0.6
    fibre = materials.noise(rng, 1.0, 60, 400, (1.0, 0.25)) * 0.07
    height = bump * (0.8 + slub) + fibre
    row = np.floor(v).astype(int) % wefts
    yarn = rng.normal(0.0, 1.0, wefts)[row] * 0.10
    tone = 0.36 * (bump - bump.mean()) + yarn + slub * 0.5 + fibre
    return materials.pack(height, tone, 5.0)


def main() -> None:
    os.makedirs(OUT, exist_ok=True)
    only = sys.argv[1:]
    for who, name in SKINS.items() if not only else ():
        Image.fromarray((skin(name) * 255.0 + 0.5).astype(np.uint8)).save("%s/skin_%s.png" % (OUT, who))
    for name, make in (("hair", hair), ("tufts", tufts), ("weave", weave)):
        if only and name not in only:
            continue
        tex = make()
        if tex.dtype != np.uint8:
            tex = (np.clip(tex, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)
        Image.fromarray(tex, "RGBA").save("%s/%s.png" % (OUT, name))


main()

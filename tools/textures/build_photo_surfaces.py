"""Builds the photographed surfaces of the cinematic sample (docs/DECISIONS/0030).

    python3 tools/textures/build_photo_surfaces.py <folder with the photographs> [out.png]

Needs numpy and Pillow. The photographs are four CC0 materials of Poly Haven at 2K (colour,
OpenGL normal and ARM, in JPG), listed with their sources in docs/ASSET_SOURCES.md; they are
not kept in the repository. The atlas has the layers and the channels of surfaces.png
(build_materials.py): the slope, the tone around the colour of the palette and the height. The
layers nobody photographed are copied from it.
"""

import sys

import numpy as np
from PIL import Image

N = 1024
DRAWN = "assets/environment/materials/surfaces.png"
OUT = "assets/environment/materials/surfaces_photo.png"
# Layer of the atlas: photograph, strength of its slope, contrast of its tone, quarter turns.
LAYERS = {
    0: ("rock_boulder_dry", 1.7, 0.5, 1),
    3: ("brown_mud_dry", 1.0, 0.8, 0),
    4: ("grass_ground", 2.6, 2.0, 0),
    5: ("rock_boulder_dry", 2.2, 1.0, 0),
    6: ("aerial_ground_rock", 1.8, 0.9, 0),
}
# Stains wider than this share of the photograph are flattened: they give away the repetition.
STAIN = 0.16


def read(folder: str, name: str, kind: str) -> np.ndarray:
    image = Image.open(f"{folder}/{name}_{kind}_2k.jpg").convert("RGB")
    return np.asarray(image.resize((N, N), Image.BOX), dtype=float) / 255


def frequencies() -> tuple:
    return np.fft.fftfreq(N)[:, None], np.fft.rfftfreq(N)[None, :]


def wide(a: np.ndarray, sigma: float) -> np.ndarray:
    """`a` blurred over `sigma` pixels; it tiles."""
    fy, fx = frequencies()
    keep = np.exp(-2 * (np.pi * sigma) ** 2 * (fx * fx + fy * fy))
    return np.fft.irfft2(np.fft.rfft2(a) * keep, s=(N, N))


def height_of(dx: np.ndarray, dy: np.ndarray) -> np.ndarray:
    """The tiling height whose slopes are nearest to these (Frankot and Chellappa)."""
    fy, fx = frequencies()
    square = fx * fx + fy * fy
    square[0, 0] = 1
    z = -1j * (fx * np.fft.rfft2(dx) + fy * np.fft.rfft2(dy)) / (2 * np.pi * square)
    z[0, 0] = 0
    return np.fft.irfft2(z, s=(N, N))


def layer(folder: str, name: str, strength: float, contrast: float, turns: int) -> np.ndarray:
    colour = np.where((c := read(folder, name, "diff")) < 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    light = colour @ np.array([0.2126, 0.7152, 0.0722])
    light /= 0.35 * light.mean() + 0.65 * wide(light, STAIN * N)
    normal = read(folder, name, "nor_gl") * 2 - 1
    # Slopes along the image: right, and down (OpenGL's green points up).
    up = np.maximum(normal[..., 2], 0.2)
    dx, dy = -normal[..., 0] / up, normal[..., 1] / up
    dx, dy = dx - dx.mean(), dy - dy.mean()
    height = height_of(dx, dy)
    height -= wide(height, 0.1 * N)
    # Turned as an image, the slopes turn with it.
    for _ in range(turns):
        light, height = np.rot90(light), np.rot90(height)
        dx, dy = np.rot90(dy), -np.rot90(dx)
    dx, dy = dx * strength, dy * strength
    ln = np.sqrt(dx * dx + dy * dy + 1)
    tone = np.clip(light / light.mean(), 0, None) ** contrast
    tone *= 0.5 / tone.mean()
    lo, hi = np.percentile(height, (1, 99))
    out = [0.5 - dx / ln * 0.5, 0.5 - dy / ln * 0.5, tone, (height - lo) / (hi - lo)]
    print(name, "slope %.3f tone %.3f" % ((dx / ln).std() / 2, tone.std()))
    return (np.clip(np.stack(out, -1), 0, 1) * 255 + 0.5).astype(np.uint8)


def main() -> None:
    atlas = np.array(Image.open(DRAWN))
    for index, recipe in LAYERS.items():
        y, x = index // 3 * N, index % 3 * N
        was = atlas[y : y + N, x : x + N] / 255
        print(index, "drawn: slope %.3f tone %.3f" % (was[..., 0].std(), was[..., 2].std()))
        atlas[y : y + N, x : x + N] = layer(sys.argv[1], *recipe)
    out = sys.argv[2] if len(sys.argv) > 2 else OUT
    Image.fromarray(atlas, "RGBA").save(out, optimize=True)
    print(out, atlas.shape)


if __name__ == "__main__":
    main()

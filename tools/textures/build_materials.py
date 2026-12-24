"""Builds the tiling surfaces of the scenery (docs/fases/F15-realismo.md).

    python3 tools/textures/build_materials.py [out.png]

Needs numpy, scipy and Pillow. Everything is drawn here from seeded noise: no photographs
and nothing downloaded. One atlas of 3 x 3 square layers, read in Godot as a texture array;
each pixel holds R, G: the slope of the surface (a normal map), B: its tone (0.5: the colour
of the palette as it is), A: its height. scripts/world/surface_kind.gd names the layers.
"""

import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.spatial import cKDTree

import erosion

N = 1024
OUT = "assets/environment/materials/surfaces.png"


def noise(rng, beta: float, low: float = 1.0, high: float = N / 2, stretch=(1.0, 1.0)) -> np.ndarray:
    """Tiling noise whose power falls as 1 / f^beta between two frequencies; mean 0, std 1."""
    fy = np.fft.fftfreq(N, 1 / N)[:, None] * stretch[0]
    fx = np.fft.rfftfreq(N, 1 / N)[None, :] * stretch[1]
    f = np.hypot(fx, fy)
    amp = np.where((f >= low) & (f <= high), np.maximum(f, 1e-6) ** (-beta / 2), 0.0)
    z = np.fft.irfft2(np.fft.rfft2(rng.standard_normal((N, N))) * amp, s=(N, N))
    return (z - z.mean()) / z.std()


def cells(rng, count: int, warp: np.ndarray | None = None):
    """Distance to the nearest and second nearest of `count` tiling points (pixels), and which."""
    pts = rng.random((count, 2)) * N
    y, x = np.mgrid[0:N, 0:N].astype(float)
    if warp is not None:
        x, y = (x + warp[0]) % N, (y + warp[1]) % N
    d, i = cKDTree(pts, boxsize=N).query(np.stack([x.ravel(), y.ravel()], 1) % N, k=2, workers=8)
    return d[:, 0].reshape(N, N), d[:, 1].reshape(N, N), i[:, 0].reshape(N, N)


def blur(a: np.ndarray, s: float) -> np.ndarray:
    return ndimage.gaussian_filter(a, s, mode="wrap")


def step(a: np.ndarray, lo: float, hi: float) -> np.ndarray:
    t = np.clip((a - lo) / (hi - lo), 0, 1)
    return t * t * (3 - 2 * t)


def strands(rng, count, length, width, angle, spread, bend=0.0, base=None, lift=1.0):
    """Straws laid one over another: their height and the tone of each. Drawn with wrap."""
    pad = int(max(length) + 8)
    size = N + 2 * pad
    h, t = Image.new("F", (size, size), -1.0), Image.new("F", (size, size), 0.0)
    dh, dt = ImageDraw.Draw(h), ImageDraw.Draw(t)
    for k in range(count):
        x, y = rng.random(2) * N
        a = angle(x, y) + rng.normal(0, spread)
        ln, w = rng.uniform(*length), rng.uniform(*width)
        z = lift * k / count + rng.uniform(-0.05, 0.05)
        tone = rng.normal(0, 1)
        c = rng.normal(0, bend) if bend else 0.0
        pts = []
        for u in np.linspace(-0.5, 0.5, 5):
            b = a + c * u
            pts.append((x + np.cos(b) * ln * u, y + np.sin(b) * ln * u))
        for ox in (0, N, -N):
            for oy in (0, N, -N):
                if not (-pad < x + ox < N + pad and -pad < y + oy < N + pad):
                    continue
                q = [(px + ox + pad, py + oy + pad) for px, py in pts]
                dt.line(q, fill=tone, width=max(1, round(w)))
                for shrink, rise in ((1.0, 0.0), (0.6, 0.16), (0.25, 0.22)):
                    dh.line(q, fill=z + rise, width=max(1, round(w * shrink)))
    cut = np.s_[pad : pad + N, pad : pad + N]
    ha, ta = np.array(h)[cut], np.array(t)[cut]
    if base is not None:
        ta = np.where(ha < 0, base, ta)
        ha = np.maximum(ha, 0)
    return ha, ta


def pack(height: np.ndarray, tone: np.ndarray, depth: float, hollow: float = 6.0) -> np.ndarray:
    """Slope, tone (with the shade of its hollows) and height, from 0 to 1."""
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * depth
    dy = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * depth
    ln = np.sqrt(dx * dx + dy * dy + 1)
    span = height.std() + 1e-6
    shade = np.clip((blur(height, hollow) - height) / span, -1.0, 2.5)
    b = 0.5 * (1 + tone) * (1 - 0.24 * np.clip(shade, 0, None) + 0.08 * np.clip(-shade, 0, None))
    b *= 0.5 / b.mean()
    lo, hi = np.percentile(height, (1, 99))
    a = np.clip((height - lo) / (hi - lo), 0, 1)
    out = np.stack([0.5 - dx / ln * 0.5, 0.5 - dy / ln * 0.5, np.clip(b, 0, 1), a], -1)
    return (out * 255 + 0.5).astype(np.uint8)


def stone(rng):
    warp = (noise(rng, 3, 2, 40) * 14, noise(rng, 3, 2, 40) * 14)
    f1, f2, _ = cells(rng, 26, warp)
    crack = 1 - step(f2 - f1, 0, 5)
    crack *= step(noise(rng, 3, 2, 12), 0.1, 0.9)
    pits = step(noise(rng, 1.2, 30, 200), 1.5, 2.6)
    h = noise(rng, 2.6) * 0.5 + noise(rng, 1.6, 40) * 0.16 - crack * 1.2 - pits * 0.7
    lichen = step(noise(rng, 2.4, 3, 120), 0.95, 1.25)
    tone = noise(rng, 2.2, 2) * 0.12 + noise(rng, 0.6, 90) * 0.05 + lichen * 0.24 - crack * 0.35
    return pack(h, tone, 3.2, 8)


def thatch(rng):
    sway = noise(rng, 3, 1, 8) * 0.05
    h, t = strands(
        rng, 9500, (170, 420), (3, 7), lambda x, y: np.pi / 2 + sway[int(y) % N, int(x) % N], 0.07, 0.1
    )
    bundles = noise(rng, 2, 3, 40, (4.0, 1.0))
    return pack(h * 1.2 + bundles * 0.12, t * 0.13 + bundles * 0.08, 3.4, 5)


def adobe(rng):
    h = noise(rng, 2.8, 2) * 0.5 + noise(rng, 1.4, 60) * 0.07
    smear = noise(rng, 2, 4, 160, (3.0, 1.0)) * 0.16
    warp = (noise(rng, 3, 2, 30) * 20, noise(rng, 3, 2, 30) * 20)
    f1, f2, _ = cells(rng, 34, warp)
    crack = (1 - step(f2 - f1, 0, 3.2)) * step(noise(rng, 3, 1, 8), 0.2, 1.0)
    sh, st = strands(rng, 900, (14, 46), (1, 3), lambda x, y: rng.random() * np.pi, 0.5, 0.4, 0.0, 0.2)
    straw = sh > 0
    flake = step(noise(rng, 2.6, 2, 60), 1.2, 1.35)
    h = h + smear - crack * 0.9 + straw * 0.12 - flake * 0.35
    tone = noise(rng, 2.4, 1) * 0.09 + smear * 0.3 - crack * 0.3 + straw * 0.16 - flake * 0.12
    return pack(h, tone, 3.0, 7)


def pebbles(rng, sizes) -> tuple:
    """Rounded stones half sunk in the ground: height, tone and where they are."""
    h, t, m = np.zeros((N, N)), np.zeros((N, N)), np.zeros((N, N))
    for count, radius in sizes:
        warp = (noise(rng, 2.5, 6, 60) * radius * 0.35, noise(rng, 2.5, 6, 60) * radius * 0.35)
        d, _, i = cells(rng, count, warp)
        r = rng.uniform(0.45, 1.0, count)[i] * radius
        dome = np.sqrt(np.clip(1 - (d / r) ** 2, 0, 1)) * r / radius
        h = np.maximum(h, dome * radius / 20)
        t = np.where(dome > 0, rng.normal(0.1, 0.2, count)[i], t)
        m = np.maximum(m, dome > 0)
    return h, t, m


def earth(rng):
    ph, pt, pm = pebbles(rng, ((500, 8), (110, 15), (16, 26)))
    crumbs = np.abs(noise(rng, 1.6, 24, 260))
    h = noise(rng, 2.8, 2) * 0.34 + crumbs * 0.13 + ph * 0.95
    sh, _ = strands(rng, 380, (16, 70), (1, 3), lambda x, y: rng.random() * np.pi, 0.5, 0.7, 0.0, 0.2)
    straw = (sh > 0) & (pm == 0)
    tone = noise(rng, 2.4, 1) * 0.13 + crumbs * 0.05 - 0.06 + pt * pm + straw * 0.3
    return pack(h + straw * 0.14, tone, 3.4, 7)


def grass(rng):
    turn = noise(rng, 3, 2, 14) * 1.4
    lie = lambda x, y: turn[int(y) % N, int(x) % N]
    clump = noise(rng, 2.6, 4, 60)
    h, t = strands(rng, 17000, (26, 84), (2, 5), lie, 0.75, 0.9, -1.6)
    bare = step(clump, 1.0, 1.7)
    ground = noise(rng, 2, 10) * 0.05
    h = h * (1 - bare) + ground * bare + clump * 0.05
    tone = (t * 0.16 + (h - h.mean()) * 0.35) * (1 - bare) - 0.2 * bare
    return pack(h * 1.3, tone, 3.0, 6)


def rock(rng):
    """A cliff: beds that dip, broken by joints."""
    y, x = np.mgrid[0:N, 0:N] / N
    bend = noise(rng, 3, 1, 10) * 0.035
    beds = np.zeros((N, N))
    for k, w in ((5, 0.5), (13, 0.3), (29, 0.15)):
        p = (y + bend + x) * k + rng.random()
        beds += w * np.abs((p % 1) - 0.5) * 2
    warp = (noise(rng, 3, 2, 40) * 22, noise(rng, 3, 2, 40) * 22)
    f1, f2, i = cells(rng, 90, warp)
    joint = 1 - step(f2 - f1, 0, 7)
    block = rng.random(90)[i]
    h = beds * 0.8 + block * 0.6 - joint * 0.5 + noise(rng, 2.3, 3) * 0.24
    tone = (block - 0.5) * 0.2 + noise(rng, 2, 2) * 0.1 - joint * 0.25 + (beds - beds.mean()) * 0.15
    return pack(h, tone, 5.0, 10)


def path(rng):
    """Trodden earth: smooth, with small grit and the marks of feet."""
    ph, pt, pm = pebbles(rng, ((700, 5), (40, 11)))
    f1, _, i = cells(rng, 120, (noise(rng, 3, 3, 30) * 16, noise(rng, 3, 3, 30) * 16))
    prints = step(f1, 18, 44) * 0.22
    h = noise(rng, 3, 2) * 0.26 + noise(rng, 1.6, 40) * 0.06 + ph * 0.6 + prints
    tone = noise(rng, 2.4, 1) * 0.1 + noise(rng, 0.8, 60) * 0.03 + pt * pm + prints * 0.2
    return pack(h, tone, 3.0, 7)


def slope_erosion(rng):
    """Hills cut by the rain, for the far slopes: their gullies come from drops running down."""
    n = N // 2
    ridge = 1 - np.abs(erosion.fractal(rng, n, 3.4, 1, 24))
    h = (ridge * 0.7 + erosion.fractal(rng, n, 3.0, 2) * 0.4) * n * 0.05
    h = erosion.rain(h, rng, 26, 9000)
    big = ndimage.zoom(np.pad(h, 4, mode="wrap"), 2, order=3)[8 : 8 + N, 8 : 8 + N]
    tone = np.clip(blur(big, 16) - big, -4, 4)
    return pack(big, noise(rng, 2.4, 2) * 0.08 - tone / 4 * 0.12, 0.75, 10)


def fields(rng):
    """Plots seen from afar: B is what grows in each one, A the banks between them."""
    warp = (noise(rng, 3, 1, 12) * 10, noise(rng, 3, 1, 12) * 10)
    f1, f2, i = cells(rng, 150, warp)
    value, turn = rng.random(150)[i], (rng.random(150) * np.pi)[i]
    y, x = np.mgrid[0:N, 0:N]
    rows = np.sin((x * np.cos(turn) + y * np.sin(turn)) * 2 * np.pi / 9)
    bank = 1 - step(f2 - f1, 2, 9)
    out = pack(rows * 0.3 + bank * 1.5 + noise(rng, 2, 8) * 0.15, np.zeros((N, N)), 0.9)
    out[..., 2] = np.clip(value + noise(rng, 2, 4) * 0.05, 0, 1) * 255
    out[..., 3] = (1 - bank) * 255
    return out


LAYERS = [stone, thatch, adobe, earth, grass, rock, path, slope_erosion, fields]
RELIEF = "assets/environment/materials/relief.png"


def main() -> None:
    out = sys.argv[1] if len(sys.argv) > 1 else OUT
    tiles = [make(np.random.default_rng(1438 + i)) for i, make in enumerate(LAYERS)]
    atlas = np.vstack([np.hstack(tiles[k : k + 3]) for k in (0, 3, 6)])
    Image.fromarray(atlas, "RGBA").save(out, optimize=True)
    # The height of the hills by itself, for the shape of the far ground.
    hills = Image.fromarray(tiles[7][..., 3], "L").resize((N // 4, N // 4), Image.BOX)
    hills.save(RELIEF, optimize=True)
    print(out, atlas.shape)


if __name__ == "__main__":
    main()

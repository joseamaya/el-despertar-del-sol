"""Rain on a height field: thousands of drops at once cut gullies and leave their load below.
Only numpy, so that Blender's Python can use it too (tools/blender/pieces/apu.py)."""

import numpy as np


def fractal(rng, n: int, beta: float, low: float = 1.0, high: float = 1e9) -> np.ndarray:
    """Tiling noise whose power falls as 1 / f^beta; mean 0, std 1."""
    f = np.hypot(np.fft.fftfreq(n, 1 / n)[:, None], np.fft.rfftfreq(n, 1 / n)[None, :])
    amp = np.where((f >= low) & (f <= high), np.maximum(f, 1e-6) ** (-beta / 2), 0.0)
    z = np.fft.irfft2(np.fft.rfft2(rng.standard_normal((n, n))) * amp, s=(n, n))
    return (z - z.mean()) / z.std()


def _corners(x, y, n, wrap):
    ix, iy = np.floor(x).astype(int), np.floor(y).astype(int)
    fx, fy = x - ix, y - iy
    jx, jy = ix + 1, iy + 1
    if wrap:
        ix, iy, jx, jy = ix % n, iy % n, jx % n, jy % n
    else:
        ix, iy, jx, jy = (np.clip(v, 0, n - 1) for v in (ix, iy, jx, jy))
    at = (iy * n + ix, iy * n + jx, jy * n + ix, jy * n + jx)
    return at, ((1 - fx) * (1 - fy), fx * (1 - fy), (1 - fx) * fy, fx * fy), fx, fy


def rain(
    h: np.ndarray, rng, rounds: int, drops: int, steps: int = 48, wrap: bool = True,
    inertia: float = 0.08, capacity: float = 5.0, erode: float = 0.28, settle: float = 0.22,
) -> np.ndarray:
    """`h` in cells of height (a slope of 1 is 45 degrees) after `rounds` showers."""
    n = h.shape[0]
    flat = h.astype(float).ravel().copy()
    for _ in range(rounds):
        x, y = rng.random(drops) * (n - 1), rng.random(drops) * (n - 1)
        dx, dy = np.zeros(drops), np.zeros(drops)
        speed, water, load = np.ones(drops), np.ones(drops), np.zeros(drops)
        for _ in range(steps):
            at, w, fx, fy = _corners(x, y, n, wrap)
            a, b, c, d = (flat[i] for i in at)
            gx, gy = (b - a) * (1 - fy) + (d - c) * fy, (c - a) * (1 - fx) + (d - b) * fx
            here = sum(v * k for v, k in zip((a, b, c, d), w))
            dx, dy = dx * inertia - gx * (1 - inertia), dy * inertia - gy * (1 - inertia)
            ln = np.maximum(np.hypot(dx, dy), 1e-9)
            dx, dy = dx / ln, dy / ln
            x, y = x + dx, y + dy
            if wrap:
                x, y = x % n, y % n
            to, tw, _, _ = _corners(x, y, n, wrap)
            fall = sum(flat[i] * k for i, k in zip(to, tw)) - here
            can = np.maximum(-fall, 0.01) * speed * water * capacity
            drop = np.where(
                fall > 0, np.minimum(fall, load), np.where(load > can, (load - can) * settle, 0.0)
            )
            take = np.where((fall <= 0) & (load <= can), np.minimum((can - load) * erode, -fall), 0.0)
            for i, k in zip(at, w):
                flat += np.bincount(i, (drop - take) * k * 0.5, n * n)
            load += take - drop
            speed = np.sqrt(np.maximum(speed * speed - fall, 0.01)).clip(0, 4)
            water *= 0.97
            if not wrap:
                gone = (x < 0) | (y < 0) | (x > n - 1) | (y > n - 1)
                water[gone] = 0.0
                x, y = x.clip(0, n - 1), y.clip(0, n - 1)
    return flat.reshape(n, n)

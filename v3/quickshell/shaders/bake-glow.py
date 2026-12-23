#!/usr/bin/env python3
# Halo del workspace enfocado: 38x38 unidades (caja 20 + margen 9 por lado), a 4x.
import os

import numpy as np
from PIL import Image

K, BOX, RADIUS, MARGIN, INTENSITY = 4, 10, 8, 9, 0.55
ACCENT = (0xFE, 0x80, 0x19)  # Colors.accent

n = 2 * (BOX + MARGIN) * K
p = np.abs((np.arange(n) + 0.5) / K - n / K / 2)
x, y = np.meshgrid(p, p)
qx, qy = x - BOX + RADIUS, y - BOX + RADIUS
d = np.minimum(np.maximum(qx, qy), 0) + np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) - RADIUS
d = np.maximum(d, 0)
t = np.clip(d / MARGIN, 0, 1)
a = np.exp(-d / (MARGIN / 2.6)) * (1 - t * t * (3 - 2 * t)) * INTENSITY
img = np.empty((n, n, 4), np.uint8)
img[..., :3] = ACCENT
img[..., 3] = np.round(a * 255)
Image.fromarray(img).save(os.path.join(os.path.dirname(os.path.abspath(__file__)), "glow.png"), optimize=True)

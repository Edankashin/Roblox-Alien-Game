"""True z-buffered splat (min depth per pixel, then colour from the nearest points within tol). Fixes see-through speckle of zap_splat."""
import numpy as np
def zsplat(x, y, z, C, size, box, pt=1, bg=255, tol=0.012):
    cx, cy, s = box
    px = np.round(x * s + cx).astype(int); py = np.round(-y * s + cy).astype(int)
    zb = np.full(size * size, 1e9, np.float32)
    offs = [(dx, dy) for dx in range(-pt, pt + 1) for dy in range(-pt, pt + 1)]
    for dx, dy in offs:
        qx, qy = px + dx, py + dy; ok = (qx >= 0) & (qx < size) & (qy >= 0) & (qy < size)
        np.minimum.at(zb, (qy[ok] * size + qx[ok]), z[ok].astype(np.float32))
    img = np.full((size * size, 3), bg, np.uint8); acc = np.zeros((size * size, 3)); cnt = np.zeros(size * size)
    for dx, dy in offs:
        qx, qy = px + dx, py + dy; ok = (qx >= 0) & (qx < size) & (qy >= 0) & (qy < size)
        idx = qy[ok] * size + qx[ok]; near = z[ok] <= zb[idx] + tol
        np.add.at(acc, idx[near], C[ok][near].astype(float)); np.add.at(cnt, idx[near], 1)
    m = cnt > 0; img[m] = (acc[m] / cnt[m][:, None]).astype(np.uint8)
    return img.reshape(size, size, 3), m.reshape(size, size)

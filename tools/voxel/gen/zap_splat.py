"""Numpy point splatter: z-buffered orthographic or perspective render of coloured points. Used for fitting and quick looks."""
import numpy as np
def cam_basis(az, el):
    A, E = np.radians(az), np.radians(el)
    d = np.array([np.sin(A) * np.cos(E), -np.cos(A) * np.cos(E), np.sin(E)])   # camera position direction from the centre
    f = -d; up = np.array([0, 0, 1.0]); r = np.cross(f, up); r /= np.linalg.norm(r); u = np.cross(r, f)
    return r, u, f
def project(P, az, el, dist=None, roll=0.0):
    r, u, f = cam_basis(az, el)
    x, y, z = P @ r, P @ u, P @ f
    if roll:
        c, s = np.cos(np.radians(roll)), np.sin(np.radians(roll)); x, y = c * x - s * y, s * x + c * y
    if dist is not None:   # perspective: camera at distance dist along -f
        k = dist / (dist + z); x, y = x * k, y * k
    return x, y, z
def splat(x, y, z, C, size, box, pt=1, bg=255):
    """box = (cx, cy, scale) pixels per unit; returns rgb image and bool mask"""
    cx, cy, s = box
    px = np.round(x * s + cx).astype(int); py = np.round(-y * s + cy).astype(int)
    img = np.full((size, size, 3), bg, np.uint8); zb = np.full((size, size), 1e9, np.float32); m = np.zeros((size, size), bool)
    order = np.argsort(-z)  # far first, near overwrites
    for dx in range(-pt, pt + 1):
        for dy in range(-pt, pt + 1):
            qx, qy = px[order] + dx, py[order] + dy
            ok = (qx >= 0) & (qx < size) & (qy >= 0) & (qy < size)
            img[qy[ok], qx[ok]] = C[order][ok]; m[qy[ok], qx[ok]] = True
    return img, m

def unproject(x, y, z, az, el, dist=None, roll=0.0):
    """inverse of project for new screen coordinates (x, y) at the same depth z"""
    r, u, f = cam_basis(az, el)
    if dist is not None:
        k = dist / (dist + z); x, y = x / k, y / k
    if roll:
        c, s = np.cos(np.radians(-roll)), np.sin(np.radians(-roll)); x, y = c * x - s * y, s * x + c * y
    return x[:, None] * r + y[:, None] * u + z[:, None] * f

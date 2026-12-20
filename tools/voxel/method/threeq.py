"""Fit the board's two 3/4 figures to an orthographic camera and use them as two more carving and colouring views (method b+).
The board gives no camera for them and they are drawn in perspective, so the fit is a best guess: search azimuth and elevation so the hull's
projected silhouette overlaps the figure's best, with the scale and offset taken from bounding boxes. The fit IoU is reported."""
import os, numpy as np
from PIL import Image
from scipy import ndimage as ndi
import hullcore as hc

BOXQ = {'q_front': (1030, 265, 1205, 432), 'q_back': (1210, 265, 1440, 432)}


def qview(name):
    B = Image.open(hc.BOARD).convert("RGB")
    a = np.array(B.crop(BOXQ[name])); m = np.load(os.path.join(hc.S, f"refmask_{name}.npy"))
    return a, m


def basis(name, az, el):
    az, el = np.radians(az), np.radians(el)
    sgn = -1 if name == 'q_front' else 1
    d = np.array([np.cos(el) * np.sin(az), sgn * np.cos(el) * np.cos(az), np.sin(el)])
    f = -d; up = np.array([0, 0, 1.0])
    right = np.cross(f, up); right /= np.linalg.norm(right); u2 = np.cross(right, f)
    return d, right, u2


def project(pts, name, az, el):
    d, r, u = basis(name, az, el)
    return pts @ r, -(pts @ u), pts @ d     # image x, image y (down), depth towards camera


def raster(px, py, shape, s, tx, ty, rad=0.6):
    img = np.zeros(shape, bool)
    xs = np.round(px * s + tx).astype(int); ys = np.round(py * s + ty).astype(int)
    ok = (xs >= 0) & (xs < shape[1]) & (ys >= 0) & (ys < shape[0])
    img[ys[ok], xs[ok]] = True
    return ndi.binary_closing(ndi.binary_dilation(img, iterations=2), iterations=1)


def fit(occ, name):
    a, m = qview(name)
    ys, xs = np.where(m); bx0, bx1, by0, by1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    pts = np.argwhere(occ) + 0.5
    best = (0, None)
    for az in range(10, 81, 5):
        for el in range(5, 46, 5):
            px, py, _ = project(pts, name, az, el)
            s = (by1 - by0) / (py.max() - py.min() + 1)
            tx = (bx0 + bx1) / 2 - s * (px.max() + px.min()) / 2; ty = by1 - s * py.max()
            r = raster(px, py, m.shape, s, tx, ty)
            iou = (r & m).sum() / max(1, (r | m).sum())
            if iou > best[0]:
                best = (iou, dict(az=az, el=el, s=float(s), tx=float(tx), ty=float(ty)))
    return best


def carve_with(occ, name, cam, grow=2):
    """drop every cube whose centre projects outside the (grown) figure"""
    a, m = qview(name)
    mg = ndi.binary_dilation(m, iterations=grow)
    pts = np.argwhere(occ) + 0.5
    px, py, _ = project(pts, name, cam['az'], cam['el'])
    xs = np.round(px * cam['s'] + cam['tx']).astype(int); ys = np.round(py * cam['s'] + cam['ty']).astype(int)
    ok = (xs >= 0) & (xs < m.shape[1]) & (ys >= 0) & (ys < m.shape[0])
    inside = np.zeros(len(pts), bool); inside[ok] = mg[ys[ok], xs[ok]]
    out = np.zeros_like(occ)
    idx = np.argwhere(occ)[inside]
    out[tuple(idx.T)] = True
    return out

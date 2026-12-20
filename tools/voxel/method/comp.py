"""Methods (c) independent components and (d) hybrid for the Frostfang study. All sizes are in cubes of the hullcore frame (x 40, y 69, z 48) and
come from measurements on the board's side, front and bottom views (see the numbers in docs/production/reviews/2026-12-20_model_method_study.md);
nothing is placed by eye. Colours are not chosen here: hullcore.paint samples the board for every visible face."""
import numpy as np
import hullcore as hc

NX, NY, NZ = hc.W, hc.L, hc.H
X, Y, Z = np.meshgrid(np.arange(NX) + 0.5, np.arange(NY) + 0.5, np.arange(NZ) + 0.5, indexing="ij")
CX = NX / 2.0


def sup(c, r, p=3.0):
    """superellipsoid, centre c=(x, y, z), radii r"""
    return (np.abs((X - c[0]) / r[0]) ** p + np.abs((Y - c[1]) / r[1]) ** p + np.abs((Z - c[2]) / r[2]) ** p) <= 1.0


def box(x0, x1, y0, y1, z0, z1):
    return (X >= x0) & (X < x1) & (Y >= y0) & (Y < y1) & (Z >= z0) & (Z < z1)


def taper(p0, p1, w0, w1, d0, d1):
    """square-section prism from p0 to p1 (x, y, z); width (x) w0 -> w1, depth (y) d0 -> d1, sampled along the axis"""
    m = np.zeros((NX, NY, NZ), bool)
    n = max(8, int(np.linalg.norm(np.subtract(p1, p0)) * 2))
    for i in range(n + 1):
        t = i / n
        c = [p0[k] + (p1[k] - p0[k]) * t for k in range(3)]
        w = w0 + (w1 - w0) * t; d = d0 + (d1 - d0) * t
        m |= box(c[0] - w / 2, c[0] + w / 2, c[1] - d / 2, c[1] + d / 2, c[2] - 0.5, c[2] + 0.5)
    return m


def measured(V):
    """numbers read off the views. Side: head, torso, legs, tail in y; belly and body top in z. Front: width by height. Bottom: foot pads."""
    S = V.S[::-1, :]                     # (z up, y)
    top = np.array([np.nonzero(S[:, y])[0].max() if S[:, y].any() else -1 for y in range(NY)])
    fw = []
    F = V.F[::-1, :]
    for z in range(NZ):
        xs = np.nonzero(F[z])[0]
        fw.append((xs.min(), xs.max() + 1) if len(xs) else (CX, CX))
    return {"top": top, "fw": fw}


def components(V):
    M = measured(V)
    top = M["top"]
    c = {}
    # --- head (own volume: skull, snout, jaw ruff, ears, fangs)
    c["head"] = (sup((CX, 9.5, 23.0), (11.8, 10.0, 9.6), 4.5) | sup((CX, 4.5, 19.0), (7.2, 5.0, 5.2), 4.5)
                 | sup((CX, 12.5, 13.0), (11.5, 6.5, 4.8), 4.0))
    ears = taper((12.0, 11.0, 29.5), (11.0, 10.0, 37.0), 5.5, 1.5, 5.0, 2.0) | taper((28.0, 11.0, 29.5), (29.0, 10.0, 37.0), 5.5, 1.5, 5.0, 2.0)
    c["head"] |= ears
    fx = 3.7
    c["fangs"] = taper((CX - fx, 6.0, 22.5), (CX - fx, 3.2, 10.0), 3.2, 1.2, 3.4, 1.4) | taper((CX + fx, 6.0, 22.5), (CX + fx, 3.2, 10.0), 3.2, 1.2, 3.4, 1.4)
    # --- torso: between shoulder and hip, belly at z 7.5, top 23 (side view), width 30 (bottom view)
    c["torso"] = sup((CX, 36.5, 15.5), (15.0, 21.5, 8.6), 3.2) | sup((CX, 22.0, 15.5), (14.5, 7.0, 8.0), 3.0)
    # --- legs: foot pads from the bottom view (centres x 9.6 / 30.4, y 16 / 48, 9 x 9.6 cubes), uppers narrower
    legs = {}
    for nm, (lx, ly) in {"legFL": (CX + 10.4, 16.0), "legFR": (CX - 10.4, 16.0), "legBL": (CX + 10.4, 48.0), "legBR": (CX - 10.4, 48.0)}.items():
        m = box(lx - 4.8, lx + 4.8, ly - 4.5, ly + 4.5, 0, 3.5) | box(lx - 4.2, lx + 4.2, ly - 3.8, ly + 4.0, 3.5, 11.5)
        for tx in (-3.2, 0, 3.2):          # toe blocks stepping forward of the pad
            m |= box(lx + tx - 1.3, lx + tx + 1.3, ly - 5.5, ly - 4.0, 0, 2.2)
        legs[nm] = m
    c.update(legs)
    # --- tail: 10 long block sinking from the hips, tip crystal (side view y 59..69, z 5..21)
    c["tail"] = (box(CX - 5.5, CX + 5.5, 56, 62, 6, 17) | box(CX - 5.2, CX + 5.2, 62, 69, 5, 14)
                 | taper((CX, 66.0, 14.0), (CX, 67.0, 21.0), 4.0, 1.2, 3.0, 1.2))
    # --- mane: shards in rows along the crest, tip heights from the side silhouette's top contour, widths from the front view
    mane = np.zeros((NX, NY, NZ), bool)
    rows = list(range(8, 58, int(__import__('os').environ.get('ROWSTEP', 5))))
    mane |= sup((CX, 33.0, 27.0), (10.5, 24.0, 4.6), 3.0) & (Z < top[np.clip((Y).astype(int), 0, NY - 1)] - 1)
    for y in rows:
        zt = top[min(NY - 1, y + 4)] + 1                       # tip height one shard length behind
        zb = 24.0 if y > 15 else 31.0                          # root: the torso's top, or the skull's
        zt = max(zt, zb + 3)
        fwx0, fwx1 = M["fw"][int(min(NZ - 1, (zb + zt) / 2))]
        half = max(3.0, (fwx1 - fwx0) / 2 * 0.42)
        mane |= taper((CX, y, zb - 1), (CX, y + 4, zt), 8.0, 1.2, 5.5, 1.4)
        if zt - zb > 6:
            for sd in (-1, 1):
                mane |= taper((CX + sd * half * 0.55, y + 1, zb - 1), (CX + sd * half * 1.0, y + 4, zb + (zt - zb) * 0.66), 6.5, 1.2, 5.0, 1.4)
    c["mane"] = mane
    return c


def union(ds, names):
    m = np.zeros((NX, NY, NZ), bool)
    for n in names:
        m |= ds[n]
    return m


def parts_for(ds):
    """part masks for the rig: head (with fangs and ears), four legs, tail, body (torso + mane)"""
    return [("body", ds["torso"] | ds["mane"]), ("head", ds["head"] | ds["fangs"]), ("legFR", ds["legFR"]), ("legFL", ds["legFL"]),
            ("legBR", ds["legBR"]), ("legBL", ds["legBL"]), ("tailR", ds["tail"])]


def rounded_hull(V, occ, y0=14, y1=60, floor=0.45):
    """the visual hull of the torso and mane, rounded: every cross-section's half-width is the front view's half-width at that height times a
    superellipse over the height of the side silhouette at that y (floor keeps the board's widest flare)"""
    S = V.S[::-1, :]
    out = np.zeros_like(occ)
    for y in range(NY):
        zs = np.nonzero(S[:, y])[0]
        if not len(zs):
            continue
        zlo, zhi = zs.min(), zs.max() + 1
        for z in range(zlo, zhi):
            xs = np.nonzero(occ[:, y, z])[0]
            if not len(xs):
                continue
            t = abs((z + 0.5 - (zlo + zhi) / 2) / ((zhi - zlo) / 2))
            f = floor + (1 - floor) * max(0.0, 1 - t ** 3) ** (1 / 3)
            e = abs((y + 0.5 - (y0 + y1) / 2) / ((y1 - y0) / 2))
            f *= (0.7 + 0.3 * max(0.0, 1 - e ** 3) ** (1 / 3)) if y0 <= y < y1 else 1
            half = (xs.max() + 1 - xs.min()) / 2.0 * f
            cx = (xs.max() + 1 + xs.min()) / 2.0
            out[:, y, z] = np.abs(X[:, y, z] - cx) <= half
    return out

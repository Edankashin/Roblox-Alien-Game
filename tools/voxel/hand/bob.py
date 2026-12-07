"""Bob, built by hand as cubes, part by part (board: media/alien-production-v4/aliens/Bob/candidate_board.png; no pedestal,
no aura, belt kept: B71, B73). About 26 cubes across, the board's own cube size.
Plain Python prints stats; in Blender: import bob, kit; kit.to_blender(bob.build(), "Bob", glow=bob.GLOW)."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) if "__file__" in globals() else "tools/voxel/hand")
import numpy as np
import kit

PAL = {
    "orange": "#FF8A00", "orange_lit": "#FF9E1F", "orange_shade": "#F57C00", "orange_deep": "#F26212", "amber": "#FFB338",
    "cream": "#FFF1E0", "stem": "#E87A0C",
    "red": "#E23A44", "red_lit": "#F2545A", "maroon": "#8A1F2B",
    "purple": "#5321B7", "purple_dark": "#3D1790",
    "gold": "#FFC81E", "gold_lit": "#FFE14A", "gold_dark": "#E0A21E",
    "white": "#F6F6FF", "white_shade": "#D9D6EC", "lime": "#88FF3C", "charcoal": "#1A1A24", "glow": "#FF4DFF",
}
GLOW = ("glow", "lime")
NX, NY, NZ = 36, 46, 36
CX, CY = 18.0, 19.0
ZB = 6.0  # the belt's top: the dome starts here


def _noise(g, cell, seed):
    """coherent value noise in 0..1, one value per cube, features about `cell` cubes wide"""
    rng = np.random.default_rng(seed)
    n = [s // cell + 3 for s in g.n]
    lat = rng.random(n)
    fx, fy, fz = g.x / cell, g.y / cell, g.z / cell
    i, j, k = fx.astype(int), fy.astype(int), fz.astype(int)
    u, v, w = fx - i, fy - j, fz - k
    out = 0
    for di in (0, 1):
        for dj in (0, 1):
            for dk in (0, 1):
                out = out + lat[i + di, j + dj, k + dk] * (u if di else 1 - u) * (v if dj else 1 - v) * (w if dk else 1 - w)
    return out


def build():
    g = kit.Grid(NX, NY, NZ, PAL)
    x, y, z = g.x, g.y, g.z
    iCX, iZB = int(CX), int(ZB)

    # --- feet ---
    g.begin("legL"); g.put(g.ellipsoid((CX - 6, CY - 1, 1.0), (3.3, 4.0, 1.9), 3) & (z < 2), "amber")
    g.begin("legR"); g.put(g.ellipsoid((CX + 6, CY - 1, 1.0), (3.3, 4.0, 1.9), 3) & (z < 2), "amber")

    # --- lower shell and dome ---
    g.begin("body")
    lower = g.ellipsoid((CX, CY, ZB), (13.2, 12.8, 5.8), 2.4) & (z < ZB) & (z >= 1)
    g.put(lower, "orange")
    dome = g.bell((CX, CY, ZB), (13.2, 12.8), 16.4, a=3.2, b=2.3)
    g.put(dome, "orange")
    body = g.part == g.cur
    # cube-to-cube tone: patches a shade lighter or deeper, lighter toward the top
    n = _noise(g, 3, 7) + (z - ZB) / 60.0
    g.paint(body & (n > 0.72), "orange_lit")
    g.paint(body & (n < 0.30), "orange_shade")

    surf = g.surface()
    # cheek plates and low patches (deep orange, surface only)
    for (px, py, pz, rx, rz, on_x) in ((CX - 8, 0, ZB + 2.3, 3.6, 1.5, True), (CX + 9, 0, ZB + 2.0, 2.6, 1.3, True),
                                       (CX - 1.5, 99, ZB + 2.6, 4.6, 1.6, True), (99, CY + 1.5, ZB + 2.3, 3.4, 1.4, False),
                                       (0, CY + 2, ZB + 2.4, 3.4, 1.4, False)):
        if on_x:
            m = (((x - px) / rx) ** 2 + ((z - pz) / rz) ** 2 <= 1) & ((y < CY) if py == 0 else (y > CY))
        else:
            m = (((y - py) / rx) ** 2 + ((z - pz) / rz) ** 2 <= 1) & ((x > CX) if px == 99 else (x < CX))
        g.paint(surf & body & m, "orange_deep")
    # the highlight: a broken diagonal streak, upper left, front side
    for (x0, x1, zc, slope) in ((CX - 10.5, CX - 7.5, ZB + 9.0, 0.9), (CX - 6.5, CX - 1.5, ZB + 12.6, 0.42), (CX + 0.5, CX + 2.5, ZB + 14.6, 0.0)):
        m = (x >= x0) & (x < x1) & (np.abs(z - (zc + slope * (x - x0))) < 0.85) & (y < CY - 1)
        g.paint(surf & body & m, "cream")

    # --- arm stubs ---
    for side, nm in ((-1, "armL"), (1, "armR")):
        g.begin(nm)
        g.put(g.ellipsoid((CX + side * 7.5, CY - 10.8, 3.2), (2.1, 2.0, 1.7), 3) & ~g.filled(), "amber")

    # --- belt: one cube proud of the body, two cubes tall ---
    g.begin("belt")
    ring = g.ellipsoid((CX, CY, ZB - 1), (14.3, 13.9, 40), 2.0) & (z >= ZB - 2) & (z < ZB) & ~g.filled()
    g.put(ring, "purple")
    belt_body = body & (z >= ZB - 2) & (z < ZB) & g.surface()
    g.v[belt_body] = g.idx["purple"]; g.part[belt_body] = g.cur
    g.paint((g.part == g.cur) & (z < ZB - 1), "purple_dark")
    for i in (iCX - 6, iCX + 6):  # gold clasps, three cubes tall, a cube proud
        j = g.front_y(i, iZB - 1)
        for k in (iZB - 3, iZB - 2, iZB - 1, iZB):
            g.cubes([(i, j - 1, k), (i, j, k)], "gold_lit" if k == iZB else ("gold_dark" if k == iZB - 3 else "gold"))

    # --- emblem ---
    g.begin("emblem")
    EMB = ["..LLL..",
           ".LGwGG.",
           "GGPWPGG",
           "GwWWWwG",
           "GGPWPGG",
           ".DGwGD.",
           "..DDD.."]
    j = g.front_y(iCX, iZB - 1)
    g.sprite(EMB, {"G": "gold", "L": "gold_lit", "D": "gold_dark", "P": "purple", "W": "white", "w": "glow"},
             (iCX - 3, j - 2, iZB - 5), thick=3, depth=(0, 1, 0))

    # --- eye: a puck on the front, right of centre ---
    g.begin("eye")
    ei, ek = iCX + 5, iZB + 8  # centre cube
    ex, ez = ei + 0.5, ek + 0.5
    jf = min(g.front_y(ei + d, ek) for d in (-5, 0, 5))
    yf = jf - 2
    disc = g.cyl((ex, 0, ez), 6.6, 1, yf + 1, yf + 4)
    socket = g.cyl((ex, 0, ez), 5.6, 1, yf + 4, yf + 12) & ~g.filled()
    g.put(disc, "white_shade")
    g.paint((g.part == g.cur) & (y >= yf + 3), "maroon")
    EYE = ["....MMMMM....",
           "..MMWWWWWMM..",
           ".MWWWWWWWWWM.",
           ".MWWWKKKWWWM.",
           "MWWWKGGGKWWWM",
           "MWWKGGKGGKWWM",
           "MWWKGKGKGKWWM",
           "MWWKGGKGGKWWM",
           "MWWWKGGGKWWWM",
           ".MWWWKKKWWWM.",
           ".MWWWWWWWWWM.",
           "..MMWWWWWMM..",
           "....MMMMM...."]
    g.sprite(EYE, {"M": "maroon", "W": "white", "K": "charcoal", "G": "lime"}, (ei - 6, yf, ek - 6), thick=1)
    g.begin("body"); g.put(socket, "orange"); g.begin("eye")
    g.begin("lashes")
    for (dk, up) in ((4, 1), (0, 0), (-4, -1)):
        g.cubes([(ei + 7, yf + 1, ek + dk), (ei + 8, yf + 1, ek + dk + up)], "charcoal")

    # --- mouth: a small red beak left of the eye, two cubes proud ---
    g.begin("mouth")
    BEAK = ["..mRRm.",
            ".mRRRRm",
            "mRRRRm.",
            ".mmmmm.",
            "rrrrm..",
            ".rrm...",
            "..m...."]
    mi, mk = iCX - 9, iZB + 4
    mj = g.front_y(mi + 3, mk + 2)
    g.sprite(BEAK, {"R": "red", "r": "red_lit", "m": "maroon"}, (mi, mj - 1, mk), thick=3, depth=(0, 1, 0))
    g.sprite(["..RRR..", ".RRRR..", ".......", "rrrr...", ".rr...."], {"R": "red", "r": "red_lit"}, (mi, mj - 2, mk + 1), thick=1)

    # --- antenna nubs ---
    for side, nm in ((-1, "antL"), (1, "antR")):
        g.begin(nm)
        base = (CX + side * 3.4, CY - 0.5, ZB + 14.0)
        tip = (CX + side * 5.0, CY - 0.5, ZB + 20.0)
        g.put(g.capsule(base, tip, 1.2) & ~g.filled(), "stem")
        oc = (int(tip[0]) + 0.5, int(tip[1]) + 0.5, int(tip[2]) + 2.5)
        orb = g.box((oc[0] - 1.5, oc[1] - 1.5, oc[2] - 1.5), (oc[0] + 1.5, oc[1] + 1.5, oc[2] + 1.5)) | g.ellipsoid(oc, (2.6, 2.6, 2.6), 1.0)
        g.put(orb, "gold")
        g.paint(orb & (z >= tip[2] + 2.4), "gold_lit")
        g.paint(orb & (z < tip[2] + 0.4), "gold_dark")

    # --- tail nub: a purple ring standing at the back ---
    g.begin("tail")
    ty, tz = CY + 16.0, ZB + 0.5
    rr = np.sqrt((y - ty) ** 2 + (z - tz) ** 2)
    g.put((np.abs(rr - 3.0) <= 1.4) & (np.abs(x - CX) < 1.5) & ~g.filled(), "purple")
    g.paint((g.part == g.cur) & (z < tz - 1.0), "purple_dark")
    return g


if __name__ == "__main__":
    print(build().stats())

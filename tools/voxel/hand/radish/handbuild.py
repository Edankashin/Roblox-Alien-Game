"""Radish Round 7: hullpaint builds the radish body (recipe.py), this script adds the hand-built parts the reference draws:
sun halo (gold ring, purple star disc, rays), leaf crown with pink veins and flowers, orbit beads and chain, chest collar with
moon medallion and hanging charms, root legs. Run:  python3 -I tools/voxel/hand/radish/handbuild.py   (from the repo root)
Back and sides of the halo, crown and collar are unseen in the reference's large views (the turnaround strip shows a gold disc back
with a gem); they are kept plain and consistent."""
import os, sys, json
import numpy as np
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.dirname(here)); sys.path.insert(0, here)
import hullpaint
from hand import Canvas, sphere, tube, bez, M

CX = 38.5
GOLD, GOLD_L, GOLD_D, YEL = "#F5C518", "#FFE066", "#E9A400", "#FFD633"


def halo(cv, cc=39.0, cr=28.0, cd=22.0):
    dxf, dzf = cv.CC - cc, cv.CR - cr          # fine coordinates (star, crescents, sparkles)
    dx, dz = cv.SC - cc, cv.SR - cr            # shapes on 2x2 blocks like the board's big blocks
    r = np.sqrt(dx ** 2 + dz ** 2)
    th = np.arctan2(dx, -dz)  # 0 = up
    front = (cv.CD >= cd - 1) & (cv.CD < cd + 3)   # 4 deep: cd 21..24
    ring = front & (r >= 14.5) & (r < 18.5)
    ang = (np.floor((th + np.pi) / (2 * np.pi) * 24).astype(int)) % 2
    cv.put(ring & (r < 15.7), YEL, "halo", back=GOLD)
    cv.put(ring & (r >= 15.7) & (r < 17.5) & (ang == 0), GOLD, "halo")
    cv.put(ring & (r >= 15.7) & (r < 17.5) & (ang == 1), GOLD_L, "halo", back=GOLD)
    cv.put(ring & (r >= 17.5), GOLD_D, "halo", back=GOLD_D)
    # rays: 16, long and short alternating
    rays = np.zeros(cv.v.shape, bool)
    rf = (cv.CD >= cd) & (cv.CD < cd + 3)
    for k in range(12):
        a0 = k * np.pi / 6
        tip = 29.0 if k % 2 == 0 else 24.5
        w0 = 4.2 if k % 2 == 0 else 3.4
        dth = np.abs(((th - a0 + np.pi) % (2 * np.pi)) - np.pi)
        lat = r * np.sin(np.minimum(dth, np.pi / 2))
        ok = (dth < np.pi / 2) & (r >= 17.8) & (r <= tip) & (lat <= w0 * (1 - (r - 17.8) / (tip - 17.8)) + 0.3)
        rays |= ok & rf
        cv.put(ok & rf & (r < tip - 3.5), GOLD, "halo", back=GOLD_D)
        cv.put(ok & rf & (r >= tip - 3.5), GOLD_L, "halo", back=GOLD)
    # disc
    disc = (cv.CD >= cd + 2) & (cv.CD < cd + 4) & (r < 14.5)
    t = np.clip((dzf + 14.5) / 29.0, 0, 1)   # 0 top, 1 bottom
    for lo, hi, h in [(0, .25, "#6A2FB0"), (.25, .5, "#8A3FC8"), (.5, .75, "#A24CCB"), (.75, 1.01, "#BC5CCB")]:
        cv.put(disc & (t >= lo) & (t < hi), h, "halo", back=GOLD)
    # centre star (relief one cube) with glow, crescents and small sparkles
    star_cd = (cv.CD >= cd + 1) & (cv.CD < cd + 2)
    ax, az = np.abs(dxf), np.abs(dzf)
    rf_ = np.sqrt(dxf ** 2 + dzf ** 2)
    glow = disc & (rf_ < 6.5)
    cv.put(glow & (rf_ >= 4), "#C879D8", "halo", back=GOLD)
    st = star_cd & (np.sqrt(ax / 10.5) + np.sqrt(az / 11.5) <= 1.0) & (rf_ < 12)
    cv.put(st, YEL, "halo", back=GOLD)
    core = star_cd & (ax + az <= 3.2)
    cv.put(core, "#FFF8D8", "halo", back=GOLD)
    for sx, sz in [(-8.5, -6.5), (8, -8), (10, 3.5), (-10.5, 5.5), (4.5, 9.5), (-3.5, -10.5)]:   # small plus sparkles
        sp = (disc | star_cd) & (cv.CD >= cd + 1.5) & (cv.CD < cd + 3) & (((np.abs(dxf - sx) < 0.6) & (np.abs(dzf - sz) < 1.6)) | ((np.abs(dzf - sz) < 0.6) & (np.abs(dxf - sx) < 1.6)))
        cv.put(sp & (r < 14), "#FFE9A8", "halo", back=GOLD)
    for sx, sz, flip in [(-8.5, 2, 1), (8.5, -1, -1)]:   # crescents
        m1 = (dxf - sx) ** 2 + (dzf - sz) ** 2 <= 3.4 ** 2
        m2 = (dxf - sx - flip * 1.6) ** 2 + (dzf - sz + 0.4) ** 2 <= 2.9 ** 2
        cv.put(m1 & ~m2 & (cv.CD >= cd + 1) & (cv.CD < cd + 3), YEL, "halo", back=GOLD)
    # gem bar at the ring's foot
    gem = (cv.CD >= cd - 1) & (cv.CD < cd + 1) & (np.abs(dxf) <= 1.7) & (np.abs(dzf - 17.5) <= 2.6)
    cv.put(gem, "#E0A020", "halo", back=GOLD)
    cv.put(gem & (np.abs(dxf) <= 0.8) & (np.abs(dzf - 17.5) <= 1.4), "#F8D858", "halo", back=GOLD)


LEAVES = [
    # base (col,row), tip (col,row), half width, depth, lean (cd per cell along), dark tone, light tone
    # ((34, 47), (15, 37), 4.5, 27, 0.10, "#2E8B45", "#4CB848"),
    ((36.5, 47), (26, 28), 5.0, 27, 0.10, "#2E8B45", "#55BE4A"),
    ((40.5, 47), (51, 28), 5.0, 27, 0.10, "#2E8B45", "#55BE4A"),
    # ((43, 47), (62, 37), 4.5, 27, 0.10, "#2E8B45", "#4CB848"),
    ((33, 48), (13, 42), 4.2, 21, 0.0, "#3A9A48", "#6AC443"),
    ((36, 48), (32.5, 34), 5.6, 21, 0.05, "#3A9A48", "#7CCB3C"),
    ((41, 48), (45, 34), 5.6, 21, 0.05, "#3A9A48", "#7CCB3C"),
    ((44, 48), (64, 42), 4.2, 21, 0.0, "#3A9A48", "#6AC443"),
    # ((33, 49.5), (21, 43), 3.6, 14, -0.08, "#4CB848", "#8AD44A"),
    ((38.5, 49.5), (38.5, 38.5), 4.8, 13, -0.10, "#4CB848", "#9AD84C"),
    # ((44, 49.5), (56, 43), 3.6, 14, -0.08, "#4CB848", "#8AD44A"),
    ((20, 48), (4, 36), 4.2, 36, 0.0, "#2E8B45", "#5CC24A", 1),
    ((20, 48), (36, 36), 4.2, 41, 0.0, "#2E8B45", "#5CC24A", 1),
    ((20, 48), (9, 30), 4.0, 39.5, 0.0, "#3A9A48", "#7CCB3C", 1),
    ((20, 48), (31, 30), 4.0, 37.5, 0.0, "#3A9A48", "#7CCB3C", 1),
]


def leaves(cv):
    for lf in LEAVES:
        (b, tp, w, dc, lean, dark, light) = lf[:7]; side = len(lf) > 7
        bx, bz = b; tx, tz = tp
        HC, TH = (cv.CD, cv.CC) if side else (cv.CC, cv.CD)
        L = np.hypot(tx - bx, tz - bz)
        ux, uz = (tx - bx) / L, (tz - bz) / L
        sc, sr = 2 * np.floor(HC / 2) + 1, 2 * np.floor(cv.CR / 2) + 1   # shape on 2x2 blocks like the board's big blocks
        a = (sc - bx) * ux + (sr - bz) * uz         # along
        u = -(sc - bx) * uz + (sr - bz) * ux         # across
        a1 = (HC - bx) * ux + (cv.CR - bz) * uz; u1 = -(HC - bx) * uz + (cv.CR - bz) * ux
        tt = np.clip(a / L, 0, 1)
        half = 1.0 * w * np.sin(np.pi * np.clip(tt, 0, 1) ** 0.75) * (1.0 - 0.12 * tt) + 0.6
        cd = dc + lean * a
        m = (a >= -1) & (a <= L) & (np.abs(u) <= half) & (np.abs(TH - cd) <= 1.0)
        tone = np.floor(tt * 3.99).astype(int)
        # colours by along
        mid1 = "#%02X%02X%02X" % tuple((np.array([int(dark[i:i+2], 16) for i in (1, 3, 5)]) * .5 + np.array([int(light[i:i+2], 16) for i in (1, 3, 5)]) * .5).astype(int))
        cv.put(m & (tone == 0), dark, "body")
        cv.put(m & (tone == 1), mid1, "body")
        cv.put(m & (tone >= 2), light, "body")
        edge = m & (np.abs(u) >= half - 1.0) & (tt > 0.15)
        cv.put(edge, dark, "body")
        # veins: centre rib and two branch pairs, pink
        rib = m & (np.abs(u1) < 0.6) & (a1 > 2) & (a1 < L * 0.82)
        br = np.zeros_like(m)
        for a0 in ():
            for sgn in (-1, 1):
                br |= (np.abs(u1 - sgn * (a1 - a0) * 0.75) < 0.5) & (a1 > a0) & (a1 < a0 + w * 0.9) & (np.abs(u1) < half - 1.3)
        cv.put((rib | br) & m, "#F0679E", "body", front="#F0679E")


def surface_y(cv):
    return cv.front_y()


def cap(cv):
    """the board's cells above the face were leaf and halo: the crown end of the radish is plain magenta, a shade lighter toward the top"""
    body = (cv.part == 1) & (cv.v > 0) & ~cv.touched & (cv.CR < 49.0)
    cv.put(body & (cv.CR < 46.5), "#E0268A", "body")
    cv.put(body & (cv.CR >= 46.5), "#D81E7E", "body")


def backpaint(cv):
    """sides and back of the body (unseen in reference apart from the small turnaround): a clean gradient, gold belt, no smears"""
    th = np.arctan2(cv.CC - CX, -(cv.CD - 20))
    m = (cv.part == 1) & (cv.v > 0) & ~cv.touched & (np.abs(th) > 1.2) & (cv.CR > 45)
    for lo, hi, hx in [(45, 57.0, "#D81E7E"), (57.0, 59.4, GOLD), (59.4, 68, "#D8307F"), (68, 74, "#E872B2"), (74, 79, "#F2A8C8"), (79, 99, "#F6CDBC")]:
        cv.put(m & (cv.CR >= lo) & (cv.CR < hi), hx, "body")


def flowers(cv):
    fy = cv.front_y()
    for (c, r) in [(26, 51), (32, 49), (38, 48), (44, 49), (50, 51)]:
        x = int(M + c); z = int(M + N_ROWS - r - 1)
        y0 = fy[x, z] if fy[x, z] >= 0 else M + 12
        y0 = min(y0, M + 14)
        for (ox, oz, colr) in [(0, 0, "#F0679E"), (-1, 0, "#FFF4E6"), (1, 0, "#FFF4E6"), (0, 1, "#FFF4E6"), (0, -1, "#FFF4E6"),
                               (-1, 1, "#FFD0E0"), (1, 1, "#FFD0E0"), (-1, -1, "#FFD0E0"), (1, -1, "#FFD0E0")]:
            m = np.zeros(cv.v.shape, bool); m[x + ox, y0 - 1:y0 + 1, z + oz] = True
            cv.put(m, colr, "body")


N_ROWS = 88


def collar(cv):
    """lavender scalloped collar draped under the gold belt all the way round, with a gold edge"""
    solid = cv.solid() & (cv.part == 1)
    cx, cy = CX + M, 20 + M
    th = np.arctan2(cv.CC - CX, -(cv.CD - 20))
    scal = 2.6 * np.abs(np.cos(th * 5.5))
    edge_row = 62.2 + 0.8 * scal
    from scipy import ndimage as ndi
    band = (cv.CR >= 59.8) & (cv.CR < edge_row + 0.5)
    grown = ndi.binary_dilation(solid, iterations=1) & ~solid & band & (np.abs(th) < 0.75)   # relief only on the front 85 degrees
    shell = solid & band
    inside = (cv.CR < edge_row - 0.6)
    cv.put((grown | shell) & inside, "#D6A3F2", "body")
    cv.put((grown | shell) & ~inside, GOLD, "body")
    cv.put((grown | shell) & inside & (cv.CR < 61.2), "#E7C4F8", "body")
    # medallion at the front centre
    fy = cv.front_y()
    dx, dz = cv.CC - CX, cv.CR - 64.2
    r = np.sqrt(dx ** 2 + dz ** 2)
    # follow the (now collared) surface: cubes within 2 of each column's front
    y_front = np.where(fy >= 0, fy, 0)
    plate = (cv.CD + M >= 0)
    ymask = (np.arange(cv.n[1])[None, :, None] >= y_front[:, None, :] - 2) & (np.arange(cv.n[1])[None, :, None] < y_front[:, None, :])
    valid = (fy >= 0)[:, None, :]
    mm = ymask & valid
    cv.put(mm & (r < 5.4) & (r >= 3.6), GOLD, "body")
    cv.put(mm & (r < 3.6), "#8A3FC8", "body")
    cres = ((dx + 0.3) ** 2 + (dz - 0.2) ** 2 <= 2.6 ** 2) & ~(((dx - 1.0) ** 2 + (dz + 0.3) ** 2) <= 2.1 ** 2)
    cv.put(mm & (r < 3.6) & cres, YEL, "body")
    cv.put(mm & (r >= 4.6) & (r < 5.4) & (np.abs(dx) < 0.8), GOLD_D, "body")


def charms(cv):
    """gold diamonds with a pink gem on thin chains: at both sides of the collar and two small ones either side of the medallion"""
    for (cc, r0, hd) in [(18.5, 62, 3.4), (58.5, 62, 3.4)]:
        cd = 20
        chain = (np.abs(cv.CC - cc) < 0.6) & (np.abs(cv.CD - cd) < 0.9) & (cv.CR >= r0) & (cv.CR < r0 + 4.5)
        cv.put(chain, GOLD, "body")
        dz = cv.CR - (r0 + 4.5 + hd)
        d = (np.abs(cv.CC - cc) / 2.4 + np.abs(dz) / hd <= 1.0) & (np.abs(cv.CD - cd) < 1.0)
        cv.put(d, GOLD, "body")
        cv.put(d & (np.abs(cv.CC - cc) / 1.2 + np.abs(dz) / 1.7 <= 1.0), "#F0679E", "body")
    for (cc, r0) in [(26.5, 64), (50.5, 64)]:
        chain = (np.abs(cv.CC - cc) < 0.6) & (np.abs(cv.CD - 8.5) < 0.9) & (cv.CR >= r0 + 3) & (cv.CR < r0 + 5)
        # skip: the front of the body here is covered by the collar; keep the small charms off


def orbit(cv):
    """orbit beads: purple orbs with a gold band, cream beads and a thin gold chain; left ones are the 'pendant' part, right ones go with the halo"""
    def bead(c, r, part, col="#A83CD0"):
        s = sphere(cv, c, r + 0.6, snap=True)
        cv.put(s, col, part)
        cv.put(s & (np.abs(cv.CR - c[2]) < 0.8), GOLD, part)
        cv.put(s & (cv.CR - c[2] > r - 1.3) & (cv.CC - c[0] < 0), "#D07CE8", part)
    def chain(p0, p1, p2, part):
        pts = bez(p0, p1, p2, 60)
        m, _ = tube(cv, pts, [0.95] * len(pts))
        cv.put(m, GOLD, part)
    def cream(c, part):
        s = sphere(cv, c, 1.5); cv.put(s, "#FFF4E6", part)
    # left (alien's right): from near the halo, around the body's side
    chain((12, 20, 36), (1, 20, 46), (9, 20, 56), "pendant")
    bead((6.0, 20, 41.0), 3.0, "pendant")
    bead((9.5, 20, 55.0), 3.2, "pendant")
    cream((10.0, 20, 31.0), "pendant"); chain((10.0, 20, 31.0), (7.5, 20, 35), (6.0, 20, 39), "pendant")
    # right
    chain((65.5, 20, 33), (68, 20, 40), (64.5, 20, 47), "halo")
    bead((66.5, 20, 36.5), 3.0, "halo")
    bead((63.0, 20, 46.5), 2.8, "halo")
    cream((62.5, 20, 29.5), "halo"); chain((62.5, 20, 29.5), (65, 20, 32), (66.5, 20, 35), "halo")


def legs(cv):
    for name, sgn in (("legR", -1), ("legL", 1)):
        x0 = CX + sgn * 8.0
        pts = bez((x0, 20, 72), (x0 + sgn * 1.0, 19, 80), (x0 + sgn * 6.5, 15, 85.0), 36)
        rad = np.linspace(4.6, 2.4, 36)
        m, t = tube(cv, pts, rad, snap=True)
        cv.put(m & (t < 0.3), "#D49AEA", name)
        cv.put(m & (t >= 0.3), "#E5B4F0", name)
        cv.put(m & (t >= 0.75), "#F4CDEB", name)
        cv.put(m & (t >= 0.38) & (t < 0.5), GOLD, name)
        p = pts[-1]
        for (dx_, dy_, dz_) in [(sgn * 5.0, -3.0, 2.0), (sgn * 2.0, -6.5, 1.0)]:
            tp = bez(p, (p[0] + dx_ * .7, p[1] + dy_ * .3, p[2] + 1.0), (p[0] + dx_, p[1] + dy_, p[2] - dz_), 16)
            mt, tt = tube(cv, tp, np.linspace(2.4, 1.0, 16), snap=False)
            cv.put(mt, "#F4CDEB", name)
            cv.put(mt & (tt > 0.7), "#FBE3F1", name)


def main():
    hullpaint.main("Radish")
    cv = Canvas(os.path.join(here, "grid.npz"))
    cap(cv); backpaint(cv); halo(cv); leaves(cv); flowers(cv); collar(cv); charms(cv); orbit(cv); legs(cv)
    cv.finish(os.path.join(here, "grid.npz"))
    json.dump({"halo": "centre", "legR": "top", "legL": "top", "pendant": "top"}, open(os.path.join(here, "pivots.json"), "w"))
    print("parts", cv.parts, "cubes", int((cv.v > 0).sum()))


if __name__ == "__main__":
    main()

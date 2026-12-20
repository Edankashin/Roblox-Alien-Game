"""Wisplet Round 7: built part by part from the board (no hullpaint body): bail handle, lantern roof with teal panels and gem, a big
pale-blue flame body with its face sprite, side frames with teal windows, lower ring with gem, flame wisp, tail, float wisps.
Run from the repo root:  python3 -I tools/voxel/hand/wisplet/handbuild.py
Reference scale: 8.4 board pixels (approved_source.png hero) per cube, 78 rows tall, centre column 25.
The back is unseen in the reference's hero; the turnaround's back view shows the same frame, so back faces repeat the front's frame,
plain (no gem, no face)."""
import os, sys, json
import numpy as np
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
from hand import Canvas, sphere, tube, bez, M

CX, CD0 = 25.0, 14.0
GOLD, GOLD_L, GOLD_D = "#E8B020", "#F8D24A", "#C8901A"
TEAL, TEAL_L, TEAL_D = "#19B2B8", "#34D4D4", "#0E8E98"
NAVY = "#1B2552"


def hashn(cv, salt=0):
    return ((cv.SC.astype(int) * 73856093) ^ (cv.SR.astype(int) * 19349663) ^ (cv.SD.astype(int) * 83492791) ^ salt) % 100 / 100.0


def handle(cv):
    dx, dz = cv.CC - CX, cv.CR - 23.0
    dep = (cv.CD >= CD0 - 1) & (cv.CD < CD0 + 1)
    def se(rx, ry, p=3.6):
        return (np.abs(dx) / rx) ** p + (np.abs(dz) / ry) ** p <= 1.0
    arch_o = se(11.8, 22.0) & (dz <= 0)
    arch_i = se(9.6, 19.8) & (dz <= 0)
    band = dep & arch_o & ~arch_i
    post = dep & (np.abs(dx) >= 9.6) & (np.abs(dx) < 11.8) & (dz > 0) & (dz < 4)
    m = band | post
    cv.put(m, GOLD, "body")
    cv.put(m & (cv.CD < CD0), GOLD_L, "body")
    cv.put(m & (np.abs(dx) >= 10.6) & (dz < 0) & (cv.CD >= CD0), GOLD_D, "body")
    for s in (-1, 1):
        mb = (np.abs(dx - s * 10.7) < 2.6) & (cv.CR >= 25) & (cv.CR < 30) & (cv.CD >= CD0 - 2) & (cv.CD < CD0 + 2)
        cv.put(mb, GOLD, "body")
        cv.put(mb & (cv.CR >= 26.6) & (cv.CR < 28.4), TEAL, "body")
        cv.put(mb & (np.abs(dx - s * 10.7) < 1.1) & (cv.CR >= 26) & (cv.CR < 29), TEAL_D, "body")
    g = (np.abs(dx) + np.abs(cv.CR - 2.0) <= 3.4) & (cv.CD >= CD0 - 2) & (cv.CD < CD0 + 2)
    cv.put(g, GOLD, "body")
    cv.put(g & (np.abs(dx) + np.abs(cv.CR - 2.0) <= 1.9), TEAL_L, "body")


def front_slab(cv, mask2d, thick):
    """cubes 'thick' deep in front of the current front surface wherever mask2d (x, z) is true"""
    fy = cv.front_y()
    y0 = np.where(fy >= 0, fy, 0)
    ar = np.arange(cv.n[1])[None, :, None]
    return mask2d & (ar >= y0[:, None, :] - thick) & (ar < y0[:, None, :]) & (fy >= 0)[:, None, :]


def roof(cv):
    dx, dd = cv.SC - CX, cv.SD - CD0
    t = np.clip((cv.SR - 27.0) / 9.0, 0, 1)
    rx, rd = 7.0 + 9.5 * t, 6.0 + 8.0 * t
    q = np.sqrt((dx / rx) ** 2 + (dd / rd) ** 2)
    m = (q <= 1.0) & (cv.CR >= 27) & (cv.CR < 36)
    th = np.arctan2(cv.CC - CX, -(cv.CD - CD0))
    rib = (np.abs(((th / (np.pi / 4)) + 0.5) % 1.0 - 0.5) < 0.12)
    cv.put(m, TEAL, "body")
    cv.put(m & (cv.CR < 31.5), TEAL_L, "body")
    cv.put(m & rib, GOLD, "body")
    cv.put(m & (cv.CR >= 33.6), GOLD, "body")
    cv.put(m & (cv.CR >= 33.6) & (q > 0.8), GOLD_D, "body")
    cv.put(m & (cv.CR < 28.6), GOLD, "body")
    cv.put(m & (cv.CR < 28.6) & (cv.CD < CD0), GOLD_L, "body")
    gem2 = (np.abs(cv.CC - CX) / 3.6 + np.abs(cv.CR - 32.0) / 3.4 <= 1.0)
    ym = front_slab(cv, gem2, 1)
    cv.put(ym, GOLD, "body", back=GOLD)
    cv.put(ym & (np.abs(cv.CC - CX) / 1.9 + np.abs(cv.CR - 32.0) / 1.8 <= 1.0), TEAL_L, "body")


def body(cv):
    dz = cv.SR - 48.0
    f = 1.0 - 0.5 * np.clip(-dz / 14.0, 0, 1) ** 1.1
    dx, dd = cv.SC - CX, cv.SD - CD0
    m = (dx / (15.5 * f)) ** 2 + (dd / (13.0 * f)) ** 2 + (dz / 14.0) ** 2 <= 1.0
    m &= cv.CR >= 34
    dz, dx = cv.CR - 48.0, cv.CC - CX
    tn = np.clip((dz / 12.8 + 1) / 2 + 0.16 * dx / 14.5, 0, 1) + (hashn(cv, 5) - 0.5) * 0.3
    for lo, hi, hx in [(-1, .24, "#E8F3FE"), (.24, .5, "#D0E5F9"), (.5, .74, "#B9D7F4"), (.74, 2, "#9FC8EF")]:
        cv.put(m & (tn >= lo) & (tn < hi), hx, "body")
    return m


def face(cv):
    fy = cv.front_y()
    ysurf = np.where(fy >= 0, fy, 0)
    onfront = (np.arange(cv.n[1])[None, :, None] == ysurf[:, None, :]) & (fy >= 0)[:, None, :] & (cv.part == 1)
    def px(c0, c1, r0, r1, hx):
        mm = (cv.CC >= c0) & (cv.CC < c1) & (cv.CR >= r0) & (cv.CR < r1) & onfront
        ci = cv.col(hx)
        cv.v[mm] = ci; cv.face[2][mm] = ci; cv.touched |= mm
    for s in (-1, 1):
        c = CX + s * 5.0
        px(c - 2.5, c + 2.5, 48, 53, NAVY)
        px(c - 2 if s < 0 else c, c if s < 0 else c + 2, 48, 50, "#FFFFFF") if False else None
        px(c - 1.5 if s < 0 else c - 0.5, c + 0.5 if s < 0 else c + 1.5, 49, 51, "#FFFFFF")      # catch-light
        px(c - 2.5, c + 2.5, 53, 54, "#4C5FA0")                                                       # lower lid glow
        if s < 0:   # sad brow: inner end (toward the middle) is the high end
            px(c - 2.5, c, 46, 47, NAVY); px(c, c + 2.5, 45, 46, NAVY)
        else:
            px(c, c + 2.5, 46, 47, NAVY); px(c - 2.5, c, 45, 46, NAVY)
        px(c + s * 4 - 1.5, c + s * 4 + 1.5, 54, 56, "#F7B1D2")
    px(CX - 1, CX + 1, 56, 57, "#6A78B8")


def ring(cv):
    dx, dd = cv.SC - CX, cv.SD - CD0
    q_o = np.sqrt((dx / 15.0) ** 2 + (dd / 12.5) ** 2)
    q_i = np.sqrt((dx / 11.5) ** 2 + (dd / 9.5) ** 2)
    m = (q_o <= 1.0) & (q_i > 1.0) & (cv.CR >= 56) & (cv.CR < 62)
    cv.put(m, GOLD, "body")
    cv.put(m & (cv.CR < 57.5), GOLD_L, "body")
    cv.put(m & (cv.CR >= 60.5), GOLD_D, "body")
    cv.put(m & (q_i < 1.3) & (cv.CR >= 58) & (cv.CR < 60.5), TEAL, "body")
    gem2 = (np.abs(cv.CC - CX) / 4.8 + np.abs(cv.CR - 59.0) / 4.6 <= 1.0)
    ym = front_slab(cv, gem2, 2)
    cv.put(ym, GOLD, "body", back=GOLD)
    cv.put(ym & (np.abs(cv.CC - CX) / 2.4 + np.abs(cv.CR - 59.0) / 2.3 <= 1.0), TEAL_L, "body")


def sideframes(cv):
    dx, dd = cv.SC - CX, cv.SD - CD0
    dz = cv.SR - 48.0
    f = 1.0 - 0.5 * np.clip(-dz / 14.0, 0, 1) ** 1.1
    f = np.maximum(f, 0.8)
    q = np.sqrt((dx / (15.5 * f)) ** 2 + (dd / (13.0 * f)) ** 2)
    shell = (q > 1.0) & (q <= 1.2) & (np.abs(dd) <= 5.0)
    br = shell & (cv.CR >= 40) & (cv.CR < 57)
    border = br & ((cv.CR < 42) | (cv.CR >= 55) | (np.abs(dd) > 4.2))
    dd = cv.CD - CD0
    cv.put(br, TEAL, "body")
    cv.put(br & (np.abs(dd) < 3.0) & (cv.CR < 52) & (cv.CR > 43), TEAL_L, "body")
    cv.put(border, GOLD, "body")
    cv.put(border & (cv.CD < CD0), GOLD_L, "body")
    xx = cv.CC - CX
    cp = (q > 0.98) & (q <= 1.26) & (np.abs(np.abs(xx) - 12.6) < 1.7) & (cv.CR >= 36) & (cv.CR < 58) & ((cv.CD - CD0) > 5.5)
    cv.put(cp, GOLD, "body"); cv.put(cp & (cv.CR >= 43) & (cv.CR < 52) & (np.abs(np.abs(xx) - 12.6) < 0.8), TEAL, "body"); cv.put(cp & (cv.CD < CD0), GOLD_L, "body")
    post = (q > 0.98) & (q <= 1.2) & (np.abs(dd) <= 2.0) & (((cv.CR >= 35) & (cv.CR < 40)) | ((cv.CR >= 56) & (cv.CR < 60)))
    cv.put(post, GOLD, "body")


def wisps(cv):
    def sv(pts, r0, r1, part, tone=("#A9D2F2", "#CFE4F8", "#EEF6FE"), snap=True):
        pts = np.array(pts); rad = np.linspace(r0, r1, len(pts))
        m, t = tube(cv, pts, rad, snap=snap)
        h = hashn(cv, 9)
        cv.put(m & (t < 0.34), tone[0], part)
        cv.put(m & (t >= 0.34) & (t < 0.7), tone[1], part)
        cv.put(m & (t >= 0.7), tone[2], part)
        cv.put(m & (h > 0.82), tone[2], part)
    sv(np.vstack([bez((25, 14, 30), (22, 14, 21), (27, 14, 17), 30), bez((27, 14, 17), (31, 14, 13), (27.5, 14, 11.5), 14)]), 3.3, 1.2, "body", ("#9FC8EF", "#BCD9F5", "#E4F0FC"))
    cv.put(sphere(cv, (25.0, 14, 28.5), 1.8) & ~cv.touched, "#FFFFFF", "body")
    sv(np.vstack([bez((25, 14, 59), (31, 14, 67), (24, 14, 70), 30), bez((24, 14, 70), (19, 14, 73), (24, 14, 77), 20)]), 5.0, 0.9, "body")
    left = np.vstack([bez((5.5, 13, 46.5), (-1, 13, 43.5), (3.2, 13, 40.2), 22), bez((3.2, 13, 40.2), (6.5, 13, 37), (1.5, 13, 34.5), 22)])
    sv(left, 3.0, 1.6, "floatR", snap=False)
    right = left.copy(); right[:, 0] = 2 * CX - right[:, 0]
    right[:, 2] += 2.0
    sv(right, 3.0, 1.6, "floatL", snap=False)
    low = np.vstack([bez((9.5, 13, 55.5), (-3, 13, 58), (2, 13, 63), 28), bez((2, 13, 63), (6, 13, 66.5), (10.5, 13, 64.5), 18)])
    sv(low, 3.4, 1.6, "tipR", snap=False)
    for c in [(42.5, 14, 63.5)]:
        cv.put(sphere(cv, c, 1.5, snap=True), "#CFE4F8", "body")


def main():
    cv = Canvas(blank=(70, 40, 88))
    body(cv); handle(cv); roof(cv); sideframes(cv); ring(cv); face(cv); wisps(cv)
    cv.finish(os.path.join(here, "grid.npz"))
    json.dump({"floatR": "centre", "floatL": "centre", "tipR": "top"}, open(os.path.join(here, "pivots.json"), "w"))
    print("parts", cv.parts, "cubes", int((cv.v > 0).sum()))


if __name__ == "__main__":
    main()

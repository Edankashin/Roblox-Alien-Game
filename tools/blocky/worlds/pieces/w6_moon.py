"""Dreamdrift's big sky crescent, after 06_Dreamdrift.jpg (centre top of the AFTER hero): a thin sweeping voxel crescent open to the right, thick at the
left and curling to a top and a bottom horn; pale glowing gold body, darker gold outer rim, white-hot neon inner edge; two big gold stars hang from it on
chains, with two sparkle crosses beside it."""
import math
import os
from shape import box

BODY, RIM, HOT, STAR, STAR2, CH = "FFE98A", "E8A93A", "FFFBE6", "FFD93A", "FFE680", "F2B43C"
LIFT = float(os.environ.get("MOONLIFT", "0"))  # render-only lift; 0 in the world
RO, A0, A1, U = 10.0, 52.0, 308.0, 1.3


def star(x, y, s, c=STAR):
    return [box([w * s, h * s, 0.8 * s], [x + dx * s, y + dy * s, 0], c, "Neon") for dx, dy, w, h in
            ((0, 1.0, 0.8, 0.9), (0, 0.3, 2.8, 0.8), (0, -0.55, 1.7, 1.1))]


def sparkle(x, y, s, c=HOT):
    return [box([0.5 * s, 2.4 * s, 0.6], [x, y, 0], c, "Neon"), box([2.4 * s, 0.5 * s, 0.6], [x, y, 0], c, "Neon")]


def kind(x, y):
    r = math.hypot(x, y)
    a = math.degrees(math.atan2(y, x)) % 360
    f = (a - A0) / (A1 - A0)
    if not 0 <= f <= 1:
        return None
    t = 2.0 + 2.0 * math.sin(math.pi * f) ** 1.5
    if r > RO or r < RO - t:
        return None
    if r > RO - 1.0 and abs(y) < 5.5:
        return "rim"
    if r < RO - t + 1.0:
        return "hot"
    return "body"


def sky_crescent():
    out = []
    for j in range(-10, 10):
        y = j + 0.5
        row = [(i, kind(i + 0.5, y)) for i in range(-11, 12)]
        row = [(i, k) for i, k in row if k]
        n = 0
        while n < len(row):
            m = n
            while m + 1 < len(row) and row[m + 1][0] == row[m][0] + 1 and row[m + 1][1] == row[n][1]:
                m += 1
            a, b, k = row[n][0], row[m][0], row[n][1]
            out.append(box([(b - a + 1) * U, U, 2.0], [(a + b + 1) / 2 * U, y * U, 0], {"rim": RIM, "hot": HOT, "body": BODY}[k], "Neon" if k == "hot" else "SmoothPlastic"))
            n = m + 1
    # chains of three links and the stars
    for x, y0, link in ((6.5, 8.6, 3), (1.0, 10.4, 2)):
        for q in range(link):
            out.append(box([0.5, 0.9, 0.5], [x, y0 - 1.2 * q, 0], CH, "Metal"))
    out += star(6.5, 3.0, 2.6, STAR) + star(1.0, 6.6, 1.2, STAR2)
    out += sparkle(-15.5, 9.0, 1.2) + sparkle(16.0, 12.5, 0.8)
    for b in out:
        b["at"][1] = round(b["at"][1] + LIFT, 3)
    return out


RECIPES = {"SkyCrescent": {"boxes": sky_crescent()}}

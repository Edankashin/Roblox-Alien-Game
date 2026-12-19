"""Eclipse ring gate after board 07 (hero picture): a big black eclipse disc with a thin pink-white neon rim and violet rays, round it two broken
arcs of chunky lavender stone blocks with gold inlay on the inner face, a short arc fragment above the disc, drifting blocks. Centre 36 up."""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(__file__))
from shape import box

LAV = ["A494CC", "8E80B8", "B8AADC", "756894"]   # lavender stone, four tones
GOLD, GOLD2 = "F8D24A", "D8A030"
MAG, PNK, WHT = "D884FF", "F8A4F4", "FFE4FF"
SLATE = "Slate"
CY, RD = 36.0, 15.0


def stone_arc(rm, a0, a1, n, th, dp, seed, z=0.0, gold=True):
    """Blocks along an arc, each a little different in size and radius so the ring reads built of cubes."""
    out = []
    for k in range(n):
        t = (k + 0.5) / n
        a = math.radians(a0 + (a1 - a0) * t)
        j = (seed * 7 + k * 5) % 7
        r = rm + (j % 3 - 1) * 0.9
        w = th * (0.8 + 0.1 * (j % 4))
        along = abs(a1 - a0) / n * math.pi / 180 * rm * 1.12
        d = dp * (0.75 + 0.12 * ((j + k) % 3))
        out.append(box([along, w, d], [r * math.cos(a), CY + r * math.sin(a), z + (j % 3 - 1) * 0.5], LAV[(k + seed) % 4], SLATE, collide=True,
                       roll=(math.degrees(a) + 90) % 360))
        if gold and k % 3 != 2:
            ri = rm - th / 2 + 0.6
            out.append(box([along * 0.95, 1.7, 0.8], [ri * math.cos(a), CY + ri * math.sin(a), z + dp / 2 - 0.2 + (0 if k % 2 else 0.2)], GOLD if k % 2 else GOLD2,
                           neon=(k % 2 == 0), roll=(math.degrees(a) + 90) % 360))
    return out


def eclipse_ring():
    out = [box([22, 2.0, 9], [0, 1.0, 0], "5A5072", SLATE, collide=True), box([12, 1.4, 6], [0, 2.7, 0], "746A8A", SLATE, collide=True),
           box([6, 3.0, 5], [-15, 1.5, 1], "8E80B8", SLATE, collide=True), box([5, 2.2, 4], [16, 1.1, 0], "756894", SLATE, collide=True)]
    # the disc: stacked rows of black, deep violet behind
    y = -RD
    while y < RD:
        hw = math.sqrt(max(0.0, RD * RD - (y + 1) ** 2))
        out.append(box([hw * 2, 2.0, 1.2], [0, CY + y + 1, -1.0], "05020A"))
        y += 2.0
    # halo behind the rim, a violet-magenta glow
    for k in range(4):
        out.append(box([RD * 2 + 3.4, RD * 2 + 3.4, 0.6], [0, CY, -2.0 - 0.05 * k], "7A2CB0", neon=True, roll=22.5 * k))
    # the rim: thin neon pink-white
    n = 40
    for k in range(n):
        a = 2 * math.pi * (k + 0.5) / n
        out.append(box([2.5, 1.0, 1.0], [(RD + 0.6) * math.cos(a), CY + (RD + 0.6) * math.sin(a), 0.3], (WHT, PNK, WHT, MAG)[k % 4], neon=True, roll=(math.degrees(a) + 90) % 360))
    # rays behind the ring, longest to the right and left
    for k in range(32):
        a, ln = 2 * math.pi * k / 32, (7.0, 3.6, 5.4, 3.0)[k % 4]
        out.append(box([ln, 1.1, 0.5], [(RD + 1.4 + ln / 2) * math.cos(a), CY + (RD + 1.4 + ln / 2) * math.sin(a), -1.8], ("C070F0", "9A48E8", MAG, "7A38D0")[k % 4], neon=True, roll=math.degrees(a) % 360))
    # the broken ring of stone
    out += stone_arc(33.0, 108, 202, 11, 8.0, 7.0, 0)
    out += stone_arc(33.0, -28, 80, 13, 8.0, 7.0, 1)
    out += stone_arc(24.5, 86, 126, 5, 4.6, 4.4, 2, z=-0.5)
    # drifting blocks
    for x, yy, s, c, ro in ((-41, 62, 4.2, 0, 20), (-26, 66, 3.0, 2, 35), (40, 70, 4.0, 1, 12), (45, 54, 3.0, 3, 40), (-45, 30, 3.4, 1, 25), (44, 22, 2.8, 0, 10), (-2, 66, 2.4, 3, 30)):
        out.append(box([s, s * 0.8, s], [x, yy, 0.2], LAV[c], SLATE, roll=float(ro)))
    return out


RECIPES = {"EclipseRing": {"boxes": eclipse_ring(), "light": {"color": "D060FF", "range": 70, "brightness": 1.6, "at": [0, 35, 12]}}}

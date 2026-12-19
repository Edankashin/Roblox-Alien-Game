"""Pearlreef's pearl temple, after the hero picture of 05_Pearlreef.jpg: pale blue-lilac columns under a gold-trimmed crown with turquoise corner
pylons, a great pink scallop shell glowing with a pearl on a lavender dais with a stair, two spire-capped pavilions either side, a small
domed arch pavilion to the left and a low gold-lit colonnade to the right. Faces +Z."""
import math

from shape import box
from w5 import shell_fan

C1, C2, C3 = "C4D8F2", "A4C0E8", "8AA8DC"      # column stone: pale blue to lilac blue
L1, L2 = "C8B4F0", "A890DC"                     # lavender dais
G1, G2 = "F5C04A", "D09A30"
T1, T2, T3 = "6FD8E8", "3FB8D8", "2E8CB8"       # turquoise caps
W1, W2 = "F2EEF8", "D8D4EE"
INK, GLOW = "2C5C9C", "BFF8FF"


def colonnade(x, z, h, xs, w=2.2):
    out = []
    for dx in xs:
        out += [box([w + 1.2, 0.9, w + 1.2], [x + dx, 0.45, z], G2), box([w, h, w], [x + dx, 0.9 + h / 2, z], C1, collide=True),
                box([w + 1.2, 0.9, w + 1.2], [x + dx, 0.9 + h + 0.45, z], G1)]
    return out


def spire_pavilion(x, z, h, half):
    out = colonnade(x, z, h, (-half, half), 2.0)
    y = h + 1.8
    out += [box([2 * half + 4.4, 1.1, 4.4], [x, y + 0.55, z], G1), box([2 * half + 3.2, 0.9, 3.4], [x, y + 1.55, z], C1)]
    for k, (w, c) in enumerate(((half * 1.7, T2), (half * 1.2, T1), (half * 0.7, W1))):
        out.append(box([w, 1.3, 2.8 - k * 0.5], [x, y + 2.6 + 1.3 * k, z], c))
    out += [box([1.0, 2.0, 1.0], [x, y + 7.0, z], G1), box([0.8, 0.8, 0.8], [x, y + 8.4, z], GLOW, "Neon", neon=True)]
    out += [box([2 * half - 1.4, h * 0.8, 0.6], [x, 1.4 + h * 0.4, z - 0.9], INK)]
    return out


def temple_front():
    out = []
    out += [box([64, 1.4, 28], [0, 0.7, 0], L2, collide=True), box([60, 1.2, 25], [0, 2.0, -0.5], L1, collide=True), box([60.6, 0.5, 25.6], [0, 1.0, -0.5], G2), box([56, 0.6, 22], [0, 3.0, -1.5], W2, collide=True)]
    # wide five-step stair
    for k in range(5):
        out.append(box([26 - 2.2 * k, 0.8, 2.4], [0, 0.5 + 0.8 * k, 15.4 - 2.2 * k], (W1, "F6C8DC")[k % 2], collide=True))
    # back wall with a glowing cyan core
    out += [box([34, 36, 2.4], [0, 22, -10], C3, collide=True), box([22, 30, 0.5], [0, 19.5, -8.6], INK), box([12, 26, 0.4], [0, 18.5, -8.3], T1, "Neon", neon=True)]
    # clustered slim columns, three each side of the shell
    for sx in (-1, 1):
        for i, (dx, z, w, h) in enumerate(((8.0, 0.0, 2.2, 30), (12.2, -1.6, 2.4, 33), (16.4, -3.2, 2.6, 30))):
            x = sx * dx
            top = 4.4 + h
            out += [box([w + 1.4, 1.0, w + 1.4], [x, 3.9, z], G2), box([w, h, w], [x, 4.4 + h / 2, z], C1, collide=True), box([w * 0.3, h, 0.3], [x - w * 0.3, 4.4 + h / 2, z + w * 0.52], W1),
                    box([w + 1.8, 1.4, w + 1.8], [x, top + 0.7, z], G1), box([w + 0.6, 1.0, w + 0.6], [x, top + 1.9, z], T2), box([w * 0.7, 1.4, w * 0.7], [x, top + 3.1, z], T1, "Neon", neon=True)]
    # lintel and gold-trimmed arch crown
    out += [box([40, 1.8, 8], [0, 37.6, -3.0], C1), box([40.8, 0.6, 8.8], [0, 36.5, -3.0], G2), box([40.8, 0.6, 8.8], [0, 38.7, -3.0], G1)]
    for k, (w, c) in enumerate(((34, G1), (28, C1), (22, G1), (16, W2), (10, G1))):
        out.append(box([w, 1.6, 6.0 - k * 0.7], [0, 40.2 + 1.6 * k, -3.4], c))
    out += [box([2.4, 1.6, 2.4], [0, 48.4, -3.6], T1, "Neon", neon=True)]
    for sx in (-1, 1):
        out += [box([4.4, 3.0, 4.4], [sx * 18.5, 40.6, -3.2], G1), box([3.2, 3.0, 3.2], [sx * 18.5, 43.6, -3.2], T2), box([1.8, 1.8, 1.8], [sx * 18.5, 45.8, -3.2], GLOW, "Neon", neon=True)]
    # the round shell dais and a big shell fan with a white frilled rim
    out += [box([30, 1.0, 12], [0, 4.2, 2.5], L2, collide=True), box([25, 1.0, 10], [0, 5.2, 2.5], L1, collide=True), box([26, 0.5, 10.6], [0, 4.7, 2.5], G1), box([19, 1.0, 7.6], [0, 6.2, 2.5], W2)]
    out += [box([15, 1.4, 6], [0, 7.3, 2.2], "E6B8E8"), box([12, 1.0, 5], [0, 8.4, 2.2], SH_PEACH)]
    out += shell_fan(23.0, 8.4, 0.4, 9)
    out += [box([4, 3, 2], [0, 10.5, 2.6], "FFFFFF", "Neon", neon=True), box([3.4, 3.4, 3.4], [0, 11.5, 4.2], GLOW, "Neon", neon=True)]
    # low side spire pavilions, doorways in bright pale-cyan neon
    for sx in (-1, 1):
        x = sx * 30
        out += spire_pavilion(x, 0, 8, 3.4)
        out.append(box([4.4, 6.4, 0.5], [x, 5.4, 0.4], "BFF8FF", "Neon", neon=True))
    out += [box([14, 1.0, 9], [-47, 2.5, 1], L1, collide=True)]
    out += colonnade(-47, 1, 7, (-4.6, 4.6), 2.2)
    out += [box([13.4, 1.2, 4.2], [-47, 10.2, 1], G1), box([10.4, 1.3, 3.6], [-47, 11.4, 1], T2), box([6.6, 1.2, 3.0], [-47, 12.6, 1], T1), box([3.0, 1.0, 2.4], [-47, 13.6, 1], W1), box([5, 5, 0.5], [-47, 5.5, 1], "BFF8FF", "Neon", neon=True)]
    out += [box([16, 1.0, 10], [47, 2.5, 1], L1, collide=True)]
    out += colonnade(47, 1, 5, (-5.4, 0, 5.4), 1.8)
    out += [box([16, 1.0, 5], [47, 8.8, 1], G1), box([14, 1.2, 4], [47, 9.9, 1], W2), box([9, 1.0, 3.2], [47, 11.0, 1], T2), box([2.6, 3.0, 1.2], [47, 5.5, 1], "FFD070", "Neon", neon=True)]
    return out


SH_PEACH = "FFD9C9"

RECIPES = {"TempleFront": {"boxes": temple_front(), "light": {"color": "FFC8D8", "range": 40, "brightness": 2.0, "at": [0, 10, 2]}}}

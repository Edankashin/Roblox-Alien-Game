"""Pearlreef's pearl clam, shell arch and trench pearl lantern, after 05_Pearlreef.jpg: the clam in the temple (a low lilac-cream lower valve with a gold rim,
a scalloped fan of pink ribs fading to white round a glowing pearl), the Shell Arch (chunky lilac, peach and pink blocks with gold bits, a lopsided round arch)
and the Trench Beacon (a dark navy stepped spire with magenta glowing slits and flat pink-violet rings)."""
import math

from shape import arc, box

LIL1, LIL2, LIL3 = "D8CCF0", "B8A8E0", "9C8CCB"
CRM, CRM2 = "F7EFF2", "E4D8E8"
PEA, PEA2 = "F8D0C0", "EDB8A8"
PNK1, PNK2, PNK3 = "F9B4CC", "F58CB4", "E8689C"
GLD, GLD2 = "F5C04A", "D69A30"
GLOW = "FFF4FA"


def ring_h(radius, y, count, size, color, material="Neon", **kw):
    out = []
    for k in range(count):
        t = 2 * math.pi * k / count
        out.append(box(size, [radius * math.cos(t), y, radius * math.sin(t)], color, material, yaw=(-(math.degrees(t) + 90)) % 360, **kw))
    return out


def giant_clam():
    CO1, CO2, CO3 = "F2548F", "FF7AA8", "FF9DC0"
    out = [box([23.0, 2.0, 15.0], [0, 1.0, 0], LIL2, collide=True), box([21.0, 1.8, 13.4], [0, 2.9, 0.3], LIL1, collide=True), box([18.0, 1.2, 11.0], [0, 4.4, 0.4], CRM),
           box([15.0, 0.8, 8.8], [0, 5.4, 0.6], CO3), box([23.6, 0.9, 1.6], [0, 4.0, 7.4], GLD, "Metal"),
           box([3.4, 2.4, 2.8], [-10.4, 1.6, 8.2], LIL3), box([3.4, 2.4, 2.8], [10.4, 1.6, 8.2], LIL3), box([2.6, 1.8, 2.4], [-6.6, 1.2, 8.8], PEA2), box([2.8, 2.0, 2.4], [7.0, 1.2, 8.8], LIL2)]
    ribs = ((-10.0, 6.0), (-7.4, 9.0), (-4.9, 11.6), (-2.5, 13.2), (0, 13.8), (2.5, 13.2), (4.9, 11.6), (7.4, 9.0), (10.0, 6.0))
    for k, (x, top) in enumerate(ribs):
        c = (CO1, CO2)[k % 2]
        h1 = top * 0.55
        out += [box([2.5, h1, 2.6], [x, 5.8 + h1 / 2, -3.6], c), box([2.5, top - h1, 2.6], [x, 5.8 + h1 + (top - h1) / 2, -3.6], CO3 if k % 2 else CO2),
                box([2.7, 1.0, 2.9], [x, 5.8 + top + 0.5, -3.6], GLD, "Metal")]
    out += [box([21.0, 3.0, 1.4], [0, 7.3, -5.2], CO1), box([15.0, 3.0, 0.8], [0, 6.6, -2.1], "FFD0E2", "Neon", neon=True)]
    out += [box([7.0, 7.0, 7.0], [0, 9.4, 2.4], "9FE6F4"), box([5.0, 5.0, 5.0], [0, 9.4, 3.0], "C4F4FC"), box([3.0, 3.0, 3.0], [0, 9.6, 5.6], "FFFFFF", "Neon", neon=True), box([2.0, 2.0, 2.0], [-7.0, 6.6, 4.6], "7FE8F8", "Neon", neon=True), box([1.8, 1.8, 1.8], [7.4, 6.5, 5.0], "FFE9A0", "Neon", neon=True)]
    return out


def shell_arch():
    out = []
    cols = ((LIL1, "F6C0A0"), (PNK2, LIL1), (CRM, LIL2), ("F6C0A0", PNK2), (LIL1, CRM))
    ys, hs = (0.0, 2.0, 4.6, 7.4, 10.0), (2.0, 2.6, 2.8, 2.6, 2.2)
    for s in (-1, 1):
        for k in range(5):
            ox = (0.5, -0.4, 0.7, -0.6, 0.3)[k] * s
            out.append(box([5.0 - 0.25 * k + (0.6 if k % 2 else 0), hs[k], 4.4], [6.7 * s + ox, ys[k] + hs[k] / 2, 0.2 * (k % 3 - 1)], cols[k][0 if s < 0 else 1], collide=(k < 4)))
        out += [box([1.2, 1.4, 0.6], [6.7 * s, 3.0, 2.4], GLD, "Metal"), box([1.2, 1.2, 0.6], [6.7 * s - 1.0, 8.4, 2.4], "5FE0F0", "Neon", neon=True)]
    out += arc(6.7, (0, 12.2, 0), 0, 180, 11, [3.0, 4.2, 4.4], [PNK2, CRM, LIL1, "F6C0A0", CRM, LIL2], "SmoothPlastic")
    out += [box([3.4, 2.6, 4.0], [0, 20.4, 0], CRM), box([4.6, 1.2, 4.4], [0, 22.0, 0], GLD, "Metal"), box([1.6, 1.6, 1.6], [0, 19.0, 2.4], "5FE0F0", "Neon", neon=True),
            box([5.0, 1.2, 4.6], [-6.7, 13.4, 0], GLD, "Metal"), box([4.0, 1.0, 4.0], [7.0, 13.4, 0.2], LIL3), box([1.4, 1.4, 1.4], [3.4, 17.6, 2.4], "FF9A3C"), box([1.2, 1.2, 1.2], [-3.8, 18.2, 2.4], "FF9A3C")]
    out += [box([1.4, 2.8, 1.4], [-9.6, 1.4, 1.6], PNK2, roll=10.0), box([1.2, 1.2, 1.2], [-9.9, 3.1, 1.6], "FF9A3C"), box([1.2, 2.4, 1.2], [9.6, 1.2, -1.2], "5FE0F0", roll=-12.0)]
    return out


def pearl_lantern():
    N1, N2, N3, N4 = "1A2358", "262E78", "36418C", "11163C"
    MG, MG2, PK = "D040F0", "F070FF", "FFC0FF"
    VI = "9A5CFF"
    out = [box([11.0, 2.4, 11.0], [0, 1.2, 0], N4, "Slate", collide=True), box([8.4, 3.0, 8.4], [0, 3.9, 0], N1, "Slate", collide=True), box([6.0, 4.0, 6.0], [0, 7.4, 0], N2, "Slate", collide=True)]
    segs = ((9.6, 4.2, N1), (13.4, 3.4, N2), (17.2, 2.8, N1), (21.0, 2.4, N2), (24.6, 2.0, N1), (28.0, 1.6, N3), (31.0, 1.2, N2))
    for y, w, c in segs:
        out.append(box([w, 3.8, w], [0, y + 0.9, 0], c, "Slate"))
    out.append(box([0.8, 2.6, 0.8], [0, 33.4, 0], N3, "Slate"))
    for y, w in ((8.0, 6.0), (13.0, 3.8), (18.0, 3.0), (23.0, 2.4), (28.0, 1.8)):
        out += [box([w * 0.55, w * 1.1 + 1, 0.5], [0, y, w / 2 + 0.2], MG, "Neon", neon=True), box([0.5, w * 1.1 + 1, w * 0.55], [w / 2 + 0.2, y, 0], MG2, "Neon", neon=True)]
    for s in (-1, 1):
        for y, h, d in ((6.0, 4.6, 4.2), (11.0, 3.6, 3.4), (16.0, 3.0, 2.8)):
            out += [box([1.0, h, 1.0], [s * d, y + h / 2 - 1.5, 0.6], VI, "Neon", neon=True, roll=(s * -14) % 360), box([1.6, 2.0, 1.6], [s * (d + 0.4), y - 1.2, 0.6], N3, "Slate")]
    out.append(box([1.0, 1.0, 1.0], [0, 34.8, 0], PK, "Neon", neon=True))
    out += ring_h(8.0, 8.0, 12, [3.4, 0.7, 0.9], MG2) + ring_h(8.0, 19.0, 12, [3.4, 0.7, 0.9], MG2) + ring_h(8.0, 30.0, 12, [3.4, 0.7, 0.9], MG2)
    return out


RECIPES = {
    "GiantClam": {"boxes": giant_clam(), "light": {"color": "FFD6F0", "range": 30, "brightness": 1.8, "at": [0, 9, 4]}},
    "ShellArch": {"boxes": shell_arch(), "light": {"color": "FFD6F0", "range": 14, "brightness": 0.9, "at": [0, 14, 3]}},
    "PearlLantern": {"boxes": pearl_lantern(), "light": {"color": "C77DFF", "range": 60, "brightness": 2.6, "at": [0, 18, 0]}},
}

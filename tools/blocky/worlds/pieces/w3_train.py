"""Neon Nexus hover train, after the yellow monorail in the hero picture of 03_Neon_Nexus.jpg: two articulated cars with a rounded white roof, a lilac-white
skirt over a dark undercarriage, an orange belt, a big dark windshield with cyan glow and lit cyan side windows, brown joints between the cars. Nose at -X."""
from shape import box

YEL, YEL2, ORA = "F2B418", "E39A1E", "D98A1A"
WH, LIL, LIL2 = "F7F2F8", "CFC2EA", "A99BDD"
INK, NAVY, BRN = "2A2D40", "1B2A55", "6A3A2A"
CY, CY2 = "2BC4D6", "12899F"
W = 3.4


def car(cx, L):
    o = [box([L - 0.4, 0.5, 2.4], [cx, 0.25, 0], INK, "Metal"),
         box([L, 0.9, W], [cx, 0.95, 0], LIL, "SmoothPlastic"), box([L, 0.5, W + 0.05], [cx, 1.65, 0], ORA, "SmoothPlastic"),
         box([L, 2.0, W], [cx, 2.9, 0], YEL, "SmoothPlastic"), box([L, 0.3, W + 0.05], [cx, 4.05, 0], YEL2, "SmoothPlastic"),
         box([L - 0.3, 0.55, W - 0.5], [cx, 4.45, 0], WH, "SmoothPlastic"), box([L - 1.0, 0.5, W - 1.4], [cx, 4.95, 0], WH, "SmoothPlastic")]
    for sgn in (1, -1):
        z = sgn * (W / 2 + 0.03)
        o += [box([L - 1.2, 1.6, 0.1], [cx, 3.1, z], NAVY, "SmoothPlastic")]
        for i in range(4):
            o += [box([1.27, 1.2, 0.12], [cx - L / 2 + 1.5 + i * 1.8, 3.15, z + sgn * 0.02], CY, "Neon", neon=True)]
    return o


def shift(bs, dx):
    return [dict(b, at=[round(b["at"][0] + dx, 3), b["at"][1], b["at"][2]]) for b in bs]


def train():
    out = car(-4.6, 8.8) + car(4.7, 8.6)
    out += [box([0.6, 3.2, W - 0.6], [0.05, 2.6, 0], INK, "Metal"), box([0.14, 3.7, W - 0.3], [-0.3, 2.7, 0], NAVY, "Metal"), box([0.14, 3.7, W - 0.3], [0.4, 2.7, 0], NAVY, "Metal")]
    # nose at -X: three stepped stages, roof stepping down over the front, wrapped dark glass
    out += [box([1.4, 2.0, W - 0.2], [-9.7, 2.9, 0], YEL, "SmoothPlastic"), box([1.2, 1.7, W - 0.8], [-10.9, 2.8, 0], YEL, "SmoothPlastic"), box([0.9, 1.2, W - 1.6], [-11.9, 2.6, 0], YEL, "SmoothPlastic"),
            box([1.4, 0.9, W], [-9.7, 0.95, 0], LIL, "SmoothPlastic"), box([2.1, 0.8, W - 0.7], [-11.4, 0.9, 0], LIL, "SmoothPlastic"),
            box([3.5, 0.5, W + 0.05], [-10.3, 1.65, 0], ORA, "SmoothPlastic"),
            box([1.4, 0.55, W - 0.5], [-9.7, 4.45, 0], WH, "SmoothPlastic"), box([1.2, 0.5, W - 1.2], [-10.9, 4.3, 0], WH, "SmoothPlastic"), box([1.0, 0.4, W - 2.0], [-11.9, 3.95, 0], WH, "SmoothPlastic"),
            box([0.3, 1.5, W - 1.4], [-12.6, 2.7, 0], NAVY, "SmoothPlastic"), box([0.2, 0.9, 1.4], [-12.8, 2.8, 0.3], CY2, "Neon", neon=True),
            box([0.9, 0.35, W - 2.4], [-12.4, 3.75, 0], WH, "SmoothPlastic"), box([1.2, 0.9, W - 1.5], [-12.0, 3.4, 0], NAVY, "SmoothPlastic"),
            box([2.6, 1.5, 0.1], [-10.9, 3.2, W / 2 - 0.1], NAVY, "SmoothPlastic"), box([2.6, 1.5, 0.1], [-10.9, 3.2, -W / 2 + 0.1], NAVY, "SmoothPlastic"),
            box([0.4, 0.3, 1.2], [-12.5, 1.0, 0], CY, "Neon", neon=True)]
    # tail at +X
    out += [box([1.0, 2.0, W - 0.4], [9.5, 2.9, 0], YEL, "SmoothPlastic"), box([0.8, 1.6, W - 1.2], [10.4, 2.8, 0], YEL, "SmoothPlastic"),
            box([1.8, 0.8, W - 0.4], [9.9, 0.9, 0], LIL, "SmoothPlastic"), box([1.0, 0.45, W - 0.5], [9.5, 4.45, 0], WH, "SmoothPlastic"), box([0.8, 0.4, W - 1.6], [10.3, 4.2, 0], WH, "SmoothPlastic"),
            box([0.15, 1.1, W - 1.4], [10.85, 3.0, 0], NAVY, "SmoothPlastic")]
    # cars about 15% taller
    return [dict(b, size=[b["size"][0], round(b["size"][1] * 1.15, 3), b["size"][2]], at=[round(b["at"][0] + 0.9, 3), round(b["at"][1] * 1.15, 3), b["at"][2]]) for b in out]


RECIPES = {"HoverTrain": {"boxes": train()}}

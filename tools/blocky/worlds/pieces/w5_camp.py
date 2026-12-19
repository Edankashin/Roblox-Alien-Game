"""Pearlreef's Reef Camp tent and the glass observation dome, after the camp panel of 05_Pearlreef.jpg: a gold-walled lit hall under a barrel vault
of lavender-blue and gold bands, a taller vault behind an open dark lit porch, a blue skull banner, a teal-and-gold chest, a wood deck and a lantern
gazebo; the dome is a stepped hemisphere of cyan and blue glass with white ribs, a pale ring and pink crystals inside. Tent faces +Z."""
import math

from shape import box, turn

GOLD, GOLD2, GOLD3 = "F5C04A", "E0A030", "FFE08A"
LAV, LAV2, LAV3 = "B8B4E8", "8C8CD0", "DCD8F6"
NAVY, NAVY2 = "4A4E9C", "343A78"
WOOD, WOOD2, WOOD3 = "8A5A34", "6A4028", "5A3A2E"
PLANK, PLANK2 = "D9B07C", "C09460"
TEAL = "3FA8D8"


def vault(x0, x1, z, y0, w, step_h, cols, slices, ribs=True):
    """A barrel vault along X: `slices` slices, each a stack of narrowing boxes (width w, then 0.82, 0.58, 0.3 of it), banded in `cols`."""
    out, n = [], slices
    dx = (x1 - x0) / n
    for k in range(n):
        x = x0 + dx * (k + 0.5)
        c = cols[k % len(cols)]
        for j, f in enumerate((1.0, 0.82, 0.58, 0.3)):
            out.append(box([dx * 1.02, step_h, w * f], [x, y0 + step_h * (j + 0.5), z], c, collide=(j == 0)))
    if ribs:
        for x in (x0,):
            for j, f in enumerate((1.04, 0.86, 0.62, 0.34)):
                out.append(box([0.5, step_h, w * f], [x, y0 + step_h * (j + 0.5), z], NAVY))
    return out


def tent():
    out = [box([22, 0.8, 20], [0, 1.0, 0], PLANK, "WoodPlanks", collide=True), box([22.4, 0.7, 0.8], [0, 0.9, 10.2], PLANK2, "WoodPlanks"), box([8, 0.7, 8], [0, 0.45, 12.5], PLANK2, "WoodPlanks", collide=True),
           box([6, 0.5, 2.6], [-1, 0.25, 17.0], LAV, collide=True), box([4, 0.5, 2.0], [-1, 0.25, 15.0], LAV3)]
    for x in (-10, 0, 10):
        for z in (-9, 0, 9):
            out.append(box([0.9, 1.2, 0.9], [x, 0.4, z], WOOD2, "Wood"))
    # hall A: gold lit walls and a vault, front left
    out += [box([10.0, 3.8, 0.8], [-5.5, 3.3, 6.0], GOLD, collide=True), box([10.0, 3.8, 0.8], [-5.5, 3.3, -3.0], GOLD2, collide=True), box([0.8, 3.8, 9.0], [-10.4, 3.3, 1.5], GOLD2, collide=True), box([0.8, 3.8, 9.0], [-0.6, 3.3, 1.5], GOLD, collide=True)]
    for x in (-8.5, -5.5, -2.5):
        out += [box([2.0, 2.2, 0.4], [x, 3.6, 6.35], GOLD3, "Neon", neon=True)]
    for z in (-0.5, 3.5):
        out.append(box([0.4, 2.2, 2.0], [-10.8, 3.6, z], GOLD3, "Neon", neon=True))
    out += [box([10.4, 0.6, 0.9], [-5.5, 1.7, 6.0], NAVY), box([10.4, 0.6, 0.9], [-5.5, 5.4, 6.0], NAVY)]
    out += vault(-10.6, -0.4, 1.5, 5.2, 10.4, 1.4, (LAV, GOLD, LAV2, GOLD), 4)
    # hall B: taller vault behind, over an open dark porch with lit windows
    out += [box([10.0, 5.2, 0.8], [4.8, 4.0, -4.6], WOOD3, collide=True), box([0.8, 5.2, 8.0], [9.6, 4.0, -0.6], WOOD2, collide=True), box([0.8, 5.2, 8.0], [-0.2, 4.0, -0.6], WOOD3), box([9.0, 0.3, 8.0], [4.8, 1.55, -0.6], WOOD2, "WoodPlanks"), box([8.6, 5.0, 0.3], [4.8, 4.2, -4.0], GOLD3, "Neon", neon=True), box([0.3, 4.4, 7.0], [9.1, 4.0, -0.6], GOLD3, "Neon", neon=True), box([8.0, 0.3, 6.0], [4.8, 6.4, -1.0], GOLD3, "Neon", neon=True)]
    for x in (1.5, 4.8, 8.0):
        out.append(box([2.2, 2.4, 0.4], [x, 4.2, -4.1], GOLD3, "Neon", neon=True))
    out += [box([2.4, 2.4, 1.6], [6.8, 2.8, -2.6], "9C5C3C", "Wood"), box([2.0, 1.4, 1.4], [2.0, 2.4, -3.0], "7A9CB8"), box([2.6, 0.9, 1.6], [2.0, 3.4, -3.0], TEAL)]
    for x in (-0.2, 4.8, 9.6):
        out.append(box([0.9, 5.4, 0.9], [x, 4.1, 3.4], WOOD2, "Wood"))
    out += [box([10.8, 0.8, 1.0], [4.7, 6.9, 3.4], NAVY, "Wood")]
    out += vault(-0.6, 10.0, -0.6, 7.0, 9.8, 1.6, (LAV, GOLD, LAV3, GOLD2), 4)
    out += [box([10.4, 0.5, 0.5], [4.7, 13.4, -0.6], GOLD2)]
    # banner on two posts at the porch edge
    out += [box([0.5, 7.2, 0.5], [-0.6, 4.6, 7.6], WOOD2, "Wood"), box([0.5, 7.2, 0.5], [4.0, 4.6, 7.6], WOOD2, "Wood"), box([4.6, 0.5, 0.5], [1.7, 8.0, 7.6], WOOD3, "Wood"), box([3.4, 5.0, 0.3], [1.7, 5.3, 7.7], "3A4AB0"), box([3.4, 0.9, 0.35], [1.7, 7.4, 7.7], NAVY2),
            box([1.6, 1.4, 0.2], [1.7, 5.9, 7.9], "FFFFFF"), box([0.8, 0.8, 0.2], [1.7, 4.9, 7.9], "FFFFFF"), box([1.0, 0.4, 0.22], [1.7, 5.6, 8.0], "3A4AB0")]
    # chest by the porch
    out += [box([3.0, 1.6, 2.0], [4.5, 2.2, 8.8], TEAL, collide=True), box([3.2, 0.8, 2.2], [4.5, 3.3, 8.8], "7CD4F0"), box([0.7, 1.5, 0.3], [4.5, 2.2, 9.9], GOLD), box([1.0, 1.0, 1.0], [8.0, 1.9, 8.0], WOOD), box([1.4, 0.9, 1.0], [-3.0, 1.85, 8.8], GOLD2)]
    # lantern gazebo on a raised tan deck on four legs, wide
    out += [box([15.0, 0.8, 9.0], [21.0, 5.6, 4.0], "E0A868", "WoodPlanks", collide=True), box([15.4, 0.5, 0.7], [21.0, 5.2, 8.6], WOOD2, "Wood"), box([15.4, 0.5, 0.7], [21.0, 5.2, -0.6], WOOD2, "Wood"), box([4.0, 0.5, 4.0], [18.0, 0.3, 11.0], PLANK2, collide=True), box([4.0, 1.5, 3.0], [18.0, 1.0, 9.8], "E0A868", collide=True), box([4.0, 3.0, 2.0], [18.0, 2.5, 8.8], "E0A868", collide=True)]
    for x, z in ((14.2, 0.2), (27.8, 0.2), (14.2, 7.8), (27.8, 7.8)):
        out.append(box([1.1, 5.2, 1.1], [x, 2.6, z], WOOD2, "Wood", collide=True))
    for x in (19.0, 23.0):
        for z in (2.6, 5.4):
            out.append(box([0.5, 4.4, 0.5], [x, 8.2, z], GOLD2, "Wood"))
    out += [box([6.0, 0.5, 4.6], [21.0, 10.6, 4.0], GOLD2), box([4.4, 0.5, 3.4], [21.0, 11.2, 4.0], GOLD), box([2.2, 2.8, 2.2], [21.0, 8.4, 4.0], GOLD3, "Neon", neon=True), box([2.8, 0.5, 2.8], [21.0, 6.6, 4.0], WOOD3, "Wood"), box([1.0, 0.8, 1.0], [21.0, 12.0, 4.0], GOLD2)]
    # crates, a barrel, a second chest on the deck
    out += [box([2.2, 2.2, 2.2], [25.0, 7.1, 6.4], "C07A40", "Wood", collide=True), box([1.8, 1.8, 1.8], [14.8, 6.9, 6.8], "9C5C3C", "Wood"), box([1.8, 2.2, 1.8], [-6.0, 3.0, 8.8], WOOD, "Wood", collide=True), box([2.0, 0.4, 2.0], [-6.0, 4.2, 8.8], GOLD2), box([2.4, 1.6, 1.6], [24.0, 6.8, 2.4], TEAL)]
    return turn(out, scale=1.6)


def dome():
    """A smooth glass hemisphere of ten rings of ten-sided steps, pale cyan with white rib strips, pink and violet crystals in a lilac glow, an arched door."""
    out = [box([14.0, 0.7, 14.0], [0, 0.35, 0], "C8C4E8", "Slate", collide=True), box([12.6, 0.8, 12.6], [0, 1.1, 0], LAV3, collide=True), box([8.0, 0.3, 8.0], [0, 1.6, 0], "D8A8FF", "Neon", neon=True)]
    R, n, hh = 6.2, 8, 0.85
    for k in range(7):
        y = 1.5 + hh * (k + 0.5)
        r = math.sqrt(max(R * R - (hh * (k + 0.5)) ** 2, 0.6)) - 0.2
        c = ("6CCCF0", "8FE0F8")[k % 2]
        chord = 2 * r * math.tan(math.pi / n) + 0.3
        for i in range(n):
            a = 2 * math.pi * i / n
            if k < 4 and i == 2:
                continue  # the doorway
            out.append(box([chord, hh, 0.9], [r * math.cos(a), y, r * math.sin(a)], "EAFBFF" if i % 4 == 0 else c, "Glass", yaw=round((-(math.degrees(a) + 90)) % 360, 1), collide=(k < 2)))
    out += [box([2.4, 0.9, 2.4], [0, 7.7, 0], "8FE0F8", "Glass"), box([3.2, 3.6, 0.4], [0, 3.3, 5.2], "D8A8FF", "Neon", neon=True), box([4.4, 0.9, 1.0], [0, 5.6, 5.6], "B8ECFF", "Glass"), box([3.4, 0.7, 1.0], [0, 6.3, 5.0], "B8ECFF", "Glass"), box([0.8, 4.4, 1.0], [-2.2, 3.7, 5.6], "B8ECFF", "Glass"), box([0.8, 4.4, 1.0], [2.2, 3.7, 5.6], "B8ECFF", "Glass")]
    for x, z, h, c in ((-1.8, 0.8, 3.4, "F08AD0"), (0.8, -1.2, 4.4, "FFB4E8"), (1.8, 1.6, 2.8, "B070F0"), (-0.6, -2.2, 2.4, "C888FF"), (-2.8, -1.0, 2.0, "FFB4E8"), (2.8, -0.6, 1.8, "9A60E8")):
        out.append(box([1.0, h, 1.0], [x, 1.5 + h / 2, z], c, "Neon", neon=True))
    out += [box([1.6, 1.6, 1.6], [0.2, 3.6, 0.2], "FFF4FF", "Neon", neon=True)]
    return out


RECIPES = {
    "ReefCampTent": {"boxes": tent(), "light": {"color": "FFC46B", "range": 24, "brightness": 1.3, "at": [0, 5.0, 8.0]}},
    "ObservationDome": {"boxes": dome(), "light": {"color": "BFF4FF", "range": 16, "brightness": 1.0, "at": [0, 4, 0]}},
}
RECIPES["ReefCampDome"] = RECIPES["ReefCampTent"]

"""Neon Nexus street shop, after the lower-left shop of 03_Neon_Nexus.jpg: a wide one-storey stall of dark violet stone, a slate lintel band with cyan
slits, a big pink and white striped awning, an open warm-lit front with a wooden counter and shelves of goods, a lit side doorway and crates.
ShopPink, ShopTeal and ShopGold share the build in their own awning colours. Door side +Z, 10 wide, 6 deep."""
from shape import box, turn
from w3 import awning, LIME, LIME2, LIME3, NAVY, INK, VIO, VIO2, VIO3, LIL, GOLD, GOLD2, CY, CY2, MAG, MAG2, PINK, CRY, WARM, WHITE

WOOD1, WOOD2, WOOD3 = "C48A4A", "8A5A32", "6A4020"
GLOW1, GLOW2 = "FFE9A8", "FFB24A"


def shop(c1, c2, sign):
    """12 wide, 6 deep, opening 9.4 wide and 7.5 tall (1.5 players), door side +Z."""
    AMB, BRN, BRN2, PBR = "F0A040", "5A3418", "8A5A32", "4A2F46"
    out = [box([12.6, 0.5, 6.6], [0, 0.25, 0], INK, "Concrete", collide=True)]
    out += [box([12, 10.2, 0.8], [0, 5.6, -2.6], VIO2, "Brick", collide=True), box([0.8, 10.2, 6], [-5.6, 5.6, 0], VIO, "Brick", collide=True), box([0.8, 10.2, 6], [5.6, 5.6, 0], VIO, "Brick", collide=True)]
    out += [box([0.9, 0.5, 6.2], [x, 1.4, 0], NAVY, "Concrete") for x in (-5.6, 5.6)] + [box([0.9, 0.4, 6.2], [x, 6.0, 0], VIO3, "Concrete") for x in (-5.6, 5.6)]
    # warm amber interior
    out += [box([10.4, 0.12, 5.6], [0, 0.56, 0], BRN2, "Wood"), box([10.0, 0.1, 5.2], [0, 0.65, 0], "D8862A", "SmoothPlastic")]
    out += [box([10.4, 7.6, 0.2], [0, 4.4, -1.95], "E8902C", "SmoothPlastic"), box([8.6, 2.6, 0.2], [0, 5.0, -1.8], AMB, "SmoothPlastic")]
    for y in (3.2, 5.0):
        out += [box([9.0, 0.25, 0.7], [0, y, -1.45], BRN, "Wood")]
    for i, (x, c) in enumerate(((-3.6, PINK), (-2.4, CY), (-1.2, GOLD), (0.4, MAG2), (1.6, CRY), (2.8, CY), (4.0, GOLD))):
        out += [box([0.7, 0.7 + 0.2 * (i % 2), 0.5], [x, 3.6 + 0.1 * (i % 2), -1.45], c, "SmoothPlastic")]
        if i % 3 != 1:
            out += [box([0.8, 0.8 + 0.2 * (i % 2), 0.5], [x + 0.3, 5.5, -1.45], c, "SmoothPlastic")]
    # front: dark purple-brown pillars, the wide opening, a dark brown counter with a wooden top
    out += [box([1.4, 8.6, 1.0], [-4.9, 4.8, 2.7], PBR, "Brick", collide=True), box([1.0, 8.6, 1.0], [5.1, 4.8, 2.7], PBR, "Brick", collide=True)]
    out += [box([1.2, 5.6, 0.1], [-4.9, 3.6, 3.25], "6A4560", "Brick"), box([0.9, 1.2, 0.1], [-4.9, 5.6, 3.3], AMB, "Neon", neon=True)]
    out += [box([7.4, 1.9, 1.2], [0.9, 1.45, 2.2], BRN, "Wood", collide=True), box([7.6, 0.25, 1.5], [0.9, 2.5, 2.2], WOOD2, "Wood", collide=True)]
    out += [box([7.0, 1.2, 0.1], [0.9, 1.5, 2.85], "40240F", "Wood")]
    # stone upper band above the awning, neon strips and the sign in it
    out += [box([11.6, 2.0, 0.9], [0, 9.2, 2.6], VIO3, "Slate", collide=True), box([12.2, 0.35, 1.2], [0, 8.1, 2.6], NAVY, "Concrete"), box([12.2, 0.35, 1.2], [0, 10.35, 2.6], NAVY, "Concrete")]
    out += [box([1.8, 0.2, 0.1], [x, 9.2, 3.08], CY, "Neon", neon=True) for x in (-4.6, 5.0)] + [box([3.8, 0.9, 0.12], [0.4, 9.2, 3.1], NAVY, "Metal"), box([3.4, 0.6, 0.14], [0.4, 9.2, 3.2], sign, "Neon", neon=True), box([2.4, 0.2, 0.16], [0.4, 9.2, 3.3], WHITE, "Neon", neon=True)]
    out += [box([12.6, 0.35, 6.6], [0, 10.7, 0], "3C3858", "Concrete", collide=True)]
    # shallow awning with a scalloped edge
    aw = [b for b in awning(12, 1.6, c1, c2, drop=0.9) if abs(b["size"][1] - 0.55) > 0.01]
    out += turn(aw, at=(0, 6.9, 3.2))
    out += [box([1.0, 0.45 + 0.3 * (i % 2), 0.2], [-5.5 + i, 5.85 - 0.15 * (i % 2), 4.85], c1 if i % 2 == 0 else c2, "Fabric") for i in range(12)]
    # side banner, lantern, crates, planter
    out += [box([0.15, 4.0, 2.2], [6.1, 6.6, 1.2], MAG2, "Fabric"), box([0.2, 0.9, 1.3], [6.2, 7.4, 1.2], WHITE, "Neon", neon=True), box([0.2, 0.6, 0.35], [6.2, 7.5, 0.9], MAG, "SmoothPlastic"), box([0.2, 0.6, 0.35], [6.2, 7.5, 1.5], MAG, "SmoothPlastic"), box([0.2, 0.9, 0.5], [6.2, 6.4, 1.2], WHITE, "Neon", neon=True)]
    out += [box([0.5, 4.0, 0.5], [-6.2, 7.0, 3.4], LIME3, "Fabric"), box([0.5, 3.0, 0.5], [-6.2, 5.5, 3.4], LIME3, "Fabric"), box([0.6, 1.6, 0.5], [-5.9, 5.2, 4.0], LIME2, "Fabric"), box([0.6, 2.4, 0.5], [-6.1, 8.2, 3.2], LIME2, "Fabric"), box([0.5, 1.2, 0.5], [-5.2, 7.3, 3.4], LIME, "Fabric")]
    out += [box([1.2, 1.2, 1.2], [-6.2, 0.9, 3.8], WOOD1, "Wood", collide=True), box([0.9, 0.9, 0.9], [-6.2, 2.0, 3.8], WOOD2, "Wood")]
    return out


RECIPES = {"ShopPink": {"light": {"color": "FFC45A", "range": 14, "brightness": 1.0, "at": [0, 3.5, 3.5]}, "boxes": shop("FF1F9E", "FFF4FA", "FF9AE8")}, "ShopTeal": {"light": {"color": "FFC45A", "range": 14, "brightness": 1.0, "at": [0, 3.5, 3.5]}, "boxes": shop("00B8B0", "F2FFFD", "9FF4FF")}, "ShopGold": {"light": {"color": "FFC45A", "range": 14, "brightness": 1.0, "at": [0, 3.5, 3.5]}, "boxes": shop("F0A800", "FFF8E0", "FFE08A")}}

"""Neon Nexus' set pieces, after media/redesign-2026-12/design/concepts/preferred/03_Neon_Nexus.jpg: navy-violet stacked towers with gold ledges and
lit windows, striped shop awnings, the holographic alien fountain, planters and glass garden pods with neon plants, banners, dishes, pipes,
gold railings, the stepped cyan Data Spire with its magenta ring and the yellow hover train. Redefines the old prop names (TowerSkin*, CityBlock,
GardenPod, ...) so every place that uses them improves; the collide boxes of the old gameplay props (parkour roofs, stops, pylons, lifts) are kept."""
import math
from shape import arc, box, turn

NAVY, INK, VIO, VIO2, VIO3 = "3E4258", "2A2D40", "565B75", "4A4F6A", "6C7290"
LIL, LIL2, PALE = "A99BDD", "C9BDF0", "E4DCFA"
GOLD, GOLD2, CY, CY2 = "F5C23A", "D9A01E", "5FE3F5", "1BA9D8"
MAG, MAG2, PINK, CRY = "C04CE8", "FF4FD8", "FF7ACB", "F29BFF"
LIME, LIME2, LIME3, WARM = "8CCB3A", "5FAF3A", "3E8F36", "FFC45A"
YEL, YEL2, WHITE = "F5C21F", "D9A012", "F2EEF8"

KINDS = {
    "street": {"top": "CityDeck", "side": "CityDeck", "body": "CityDeck", "color": "5B5880", "sideColor": "45426A", "bodyColor": "34324F", "material": "Concrete", "spawn": True},
    "streetB": {"top": "CityWalk", "side": "CityDeck", "body": "CityDeck", "color": "6A658F", "sideColor": "45426A", "bodyColor": "34324F", "material": "Concrete", "spawn": True},
    "cityDeck": {"top": "CityDeck", "side": "CityDeck", "body": "CityDeck", "color": "5B5880", "sideColor": "45426A", "bodyColor": "34324F", "material": "Concrete", "spawn": True},
    "cityPlaza": {"top": "CityWalk", "side": "CityDeck", "body": "CityDeck", "color": "9A8DB8", "sideColor": "5F5886", "bodyColor": "45426A", "material": "Concrete", "spawn": True},
    "plazaEdge": {"top": "CityWalk", "side": "CityDeck", "body": "CityDeck", "color": "F2B632", "sideColor": "B07F1E", "bodyColor": "4F4A8C", "material": "SmoothPlastic", "spawn": True},
    "plazaGlow": {"top": "CityWalk", "side": "CityDeck", "body": "CityDeck", "color": "00E5FF", "sideColor": "1A8FB0", "bodyColor": "4F4A8C", "material": "Neon", "spawn": True, "tint": False},
    "rooftop": {"top": "CityRoof", "side": "CityDeck", "body": "CityDeck", "color": "7F78A4", "sideColor": "4E4C70", "bodyColor": "34324F", "material": "Slate", "spawn": True},
    "undercity": {"top": "CityUnder", "side": "CityDeck", "body": "CityDeck", "color": "5B4D9C", "sideColor": "463C80", "bodyColor": "322C66", "material": "Asphalt", "spawn": True},
    "underFloor": {"top": "CityUnder", "side": "CityDeck", "body": "CityDeck", "color": "6657A8", "sideColor": "4B3F8A", "bodyColor": "342C6A", "material": "Asphalt", "spawn": True},
    "cityCliff": {"top": "CityRoof", "side": "CityDeck", "body": "CityDeck", "color": "565B75", "sideColor": "434862", "bodyColor": "3E4258", "material": "Concrete", "spawn": False},
    "tower0": {"top": "CityRoof", "side": "CityDeck", "body": "CityDeck", "color": "4A4F6A", "sideColor": "4A4F6A", "bodyColor": "4A4F6A", "material": "Concrete", "spawn": False},
    "tower1": {"top": "CityRoof", "side": "CityDeck", "body": "CityDeck", "color": "434862", "sideColor": "434862", "bodyColor": "434862", "material": "Concrete", "spawn": False},
    "tower2": {"top": "CityRoof", "side": "CityDeck", "body": "CityDeck", "color": "565B75", "sideColor": "565B75", "bodyColor": "565B75", "material": "Concrete", "spawn": False},
    "tower3": {"top": "CityRoof", "side": "CityDeck", "body": "CityDeck", "color": "3E4258", "sideColor": "3E4258", "bodyColor": "3E4258", "material": "Concrete", "spawn": False},
}


def crystal(x, y, z, h, w, c, roll=0.0):
    """A glowing crystal: a fat shaft and a smaller tip, both lit, leaning by `roll` degrees."""
    return turn([box([w, h * 0.62, w], [0, h * 0.31, 0], c, neon=True), box([w * 0.62, h * 0.4, w * 0.62], [0, h * 0.8, 0], c, neon=True)], roll=roll, at=(x, y, z))


def cluster(x, y, z, scale=1.0, cols=(CRY, CY, CRY)):
    s = scale
    return (crystal(x, y, z, 2.6 * s, 0.7 * s, cols[0]) + crystal(x + 0.7 * s, y, z + 0.2 * s, 1.7 * s, 0.55 * s, cols[1], -14) +
            crystal(x - 0.6 * s, y, z - 0.2 * s, 1.9 * s, 0.55 * s, cols[2], 16))


def shrub(x, y, z, s=1.0):
    """Lime foliage: three stacked tones."""
    return [box([1.6 * s, 0.7 * s, 1.5 * s], [x, y + 0.35 * s, z], LIME3), box([1.2 * s, 0.7 * s, 1.1 * s], [x + 0.1 * s, y + 0.95 * s, z - 0.05 * s], LIME2),
            box([0.7 * s, 0.5 * s, 0.7 * s], [x - 0.1 * s, y + 1.45 * s, z + 0.05 * s], LIME)]


def ring(radius, y, count, size, colour, material="SmoothPlastic", **kw):
    """A flat ring of blocks in the XZ plane, each turned along the circle."""
    out = []
    for k in range(count):
        a = 2 * math.pi * k / count
        out.append(box(size, [radius * math.cos(a), y, radius * math.sin(a)], colour, material, yaw=round((-math.degrees(a) - 90) % 360, 2), **kw))
    return out


def face(w, h, lit_every=1, y0=8.0, step=7.0, seed=0, top_gap=4.0):
    """Lit windows on the +Z face of a tower of half width w: wide panes between the gold ledges, warm, cyan or magenta, a few dark."""
    out, rows, k = [], 0, 0
    y = y0 + 2.4
    n = 3 if w > 3 else 2
    ww = 1.6 if w > 3 else 1.5
    while y < h - top_gap:
        for i in range(n):
            if (i + rows) % lit_every:
                continue
            x = (i - (n - 1) / 2) * (2 * w - 2.4) / max(1, n - 1)
            k += 1
            r = (k * 7 + seed * 3 + rows * 5) % 12
            c = (WARM, WARM, "FFE29A", CY, WARM, PINK, WARM, MAG2, WARM, "FFE29A", INK, CY)[r]
            out.append(box([ww, 1.6, 0.16], [x, y, w + 0.08], c, "Neon" if c != INK else "Concrete", neon=(c != INK)))
        y += step
        rows += 1
    return out


def tower(w, h, variant):
    """A navy-violet skyscraper skin round the plain collider: plinth with a gold ledge, violet corner pilasters, gold ledges every six studs with
    lit windows between them (front and sides full, back sparse), a stepped shoulder and balconies, a stepped crown with a lit band and a top that
    varies (dish, glass cube, twin spires, magenta ring)."""
    out = []
    W = 2 * w
    out += [box([W + 1.8, 2.2, W + 1.8], [0, 1.1, 0], INK, "Concrete"), box([W + 2.4, 0.45, W + 2.4], [0, 2.4, 0], GOLD, "SmoothPlastic")]
    for sx in (-1, 1):
        for sz in (-1, 1):
            out.append(box([0.9, h - 5.5, 0.9], [sx * w, 2.6 + (h - 5.5) / 2, sz * w], VIO3, "Concrete"))
    for sx, c in ((-1, CY), (1, MAG2)):
        out.append(box([0.3, h - 7, 0.3], [sx * (w + 0.35), 2.6 + (h - 5.5) / 2, w + 0.35], c, "Neon", neon=True))
    y = 8.0
    while y < h - 3:
        out.append(box([W + 0.9, 0.4, W + 0.9], [0, y, 0], GOLD, "SmoothPlastic"))
        if int(y) % 12 == 8:
            out.append(box([W + 0.5, 0.25, W + 0.5], [0, y - 0.35, 0], MAG, "Neon", neon=True))
        y += 7.0
    out += face(w, h, 1, seed=variant)
    out += turn(face(w, h, 2, seed=variant + 1, step=14.0), yaw=90)
    out += turn(face(w, h, 3, seed=variant + 2, step=14.0), yaw=270)
    # the shoulder: a wider stepped block a little over half way up, with a gold rim and planter balconies on the front
    ys = round(h * 0.56 / 6) * 6 + 4.0
    out += [box([W + 1.6, 1.8, W + 1.6], [0, ys, 0], VIO2, "Concrete"), box([W + 2.0, 0.4, W + 2.0], [0, ys + 1.1, 0], GOLD, "SmoothPlastic"),
            box([W + 1.0, 0.3, W + 1.0], [0, ys - 1.0, 0], MAG2, "Neon", neon=True)]
    for bx in ((-w * 0.5,) if w < 4 else (-w * 0.5, w * 0.5)):
        out += [box([2.6, 0.3, 1.5], [bx, ys + 2.0 - 0.4, w + 1.5], LIL, "Metal"), box([2.6, 0.5, 0.15], [bx, ys + 1.9, w + 2.2], GOLD, "SmoothPlastic")]
        out += shrub(bx, ys + 1.75, w + 1.5, 0.7) + [box([0.5, 0.8, 0.5], [bx + 0.7, ys + 2.1, w + 1.5], CRY, "Neon", neon=True)]
    # crown
    out += [box([W + 1.2, 0.5, W + 1.2], [0, h + 0.25, 0], GOLD, "SmoothPlastic"), box([W - 0.8, 3.0, W - 0.8], [0, h + 2.0, 0], VIO2, "Concrete"),
            box([W - 0.5, 0.35, W - 0.5], [0, h + 3.7, 0], CY, "Neon", neon=True), box([W - 1.8, 2.6, W - 1.8], [0, h + 5.2, 0], VIO3, "Concrete"),
            box([W - 1.4, 0.4, W - 1.4], [0, h + 6.7, 0], GOLD, "SmoothPlastic")]
    for sx in (-1, 1):
        out.append(box([0.5, 1.2, 0.16], [sx * 0.9, h + 5.2, w - 0.9], GOLD, "Neon", neon=True))
    t = h + 6.9
    v = variant % 4
    if v == 0:    # dish
        out += [box([0.7, 1.6, 0.7], [0, t + 0.8, 0], LIL, "Metal")] + turn([box([2.4, 0.3, 2.4], [0, 0, 0], PALE, "Metal"), box([1.8, 0.3, 1.8], [0.25, 0.4, 0], LIL2, "Metal"),
                                                                          box([0.2, 1.4, 0.2], [0.5, 0.9, 0], CY, "Neon", neon=True)], roll=-30, at=(0, t + 2.2, 0))
    elif v == 1:  # glass cube with a lit core
        out += [box([W - 2.4, 2.2, W - 2.4], [0, t + 1.1, 0], "BFEFFF", "Glass"), box([W - 3.4, 1.4, W - 3.4], [0, t + 1.1, 0], CY, "Neon", neon=True),
                box([W - 2.0, 0.3, W - 2.0], [0, t + 2.35, 0], GOLD, "SmoothPlastic"), box([0.3, 4.0, 0.3], [0, t + 4.4, 0], MAG2, "Neon", neon=True)]
    elif v == 2:  # twin spires
        out += [box([0.8, 5.0, 0.8], [-w * 0.45, t + 2.5, 0], LIL, "Metal"), box([0.8, 8.0, 0.8], [w * 0.45, t + 4.0, 0], LIL, "Metal"),
                box([0.3, 3.0, 0.3], [-w * 0.45, t + 6.5, 0], CY, "Neon", neon=True), box([0.3, 3.0, 0.3], [w * 0.45, t + 9.5, 0], MAG2, "Neon", neon=True)]
    else:         # a magenta ring round a lit mast
        out += [box([0.8, 6.0, 0.8], [0, t + 3.0, 0], LIL, "Metal"), box([0.4, 3.0, 0.4], [0, t + 7.5, 0], CY, "Neon", neon=True)]
        out += ring(w * 1.1 + 0.8, t + 3.6, 8, [max(1.6, w * 0.7), 0.4, 0.5], MAG2, "Neon", neon=True)
    return out


def _tower_recipe(w, h, variant):
    return {"light": {"color": (CY, MAG2, "FFD86B")[variant % 3], "range": 32, "brightness": 1.5, "at": [0, 6, 0]}, "boxes": tower(w, h, variant)}


RECIPES = {}
for _i, (_w, _h) in enumerate([(3, 34), (4, 48), (2, 24), (5, 62), (3, 40), (4, 52), (3, 30), (4, 44), (2, 26), (3, 36), (3, 46), (2, 28), (3, 32), (4, 42),
                               (4, 60), (5, 70), (3, 56), (3, 64)]):
    RECIPES[f"TowerSkin{_w}c{_h}"] = _tower_recipe(_w, _h, _i)


# ---------------------------------------------------------------- street furniture, shops and the fountain
def awning(width, depth, c1, c2, drop=1.6):
    """A striped shop awning sloping down away from the wall (+Z), a scalloped valance along its front edge."""
    n = int(width)
    strips = []
    for i in range(n):
        x = -width / 2 + 0.5 + i
        strips.append(box([depth, 0.3, 1.0], [depth / 2, 0, x], c1 if i % 2 == 0 else c2, "Fabric"))
    ang = math.degrees(math.atan2(drop, depth))
    out = turn(strips, roll=-ang, at=(0, 0, 0))
    out = [dict(b, at=[b["at"][0], b["at"][1], b["at"][2]]) for b in out]
    # the strips run along local x (depth), so turn the group to run along +Z
    out = turn(out, yaw=270)
    for i in range(n):
        x = -width / 2 + 0.5 + i
        out.append(box([1.0, 0.55, 0.25], [x, -drop - 0.3, depth + 0.05], c1 if i % 2 == 0 else c2, "Fabric"))
    return out


def shopfront(c1, c2, sign):
    """A little shop (8 wide, 6 deep, 8 high), door side +Z: lit window and counter under a striped awning, a hanging lantern, a sign board and a
    planter, a rooftop crystal garden."""
    out = [box([8, 7.4, 6], [0, 3.7, 0], VIO, "Brick", collide=True), box([8.6, 0.5, 6.6], [0, 7.65, 0], GOLD, "SmoothPlastic", collide=True),
           box([8.3, 1.0, 6.3], [0, 0.5, 0], INK, "Concrete", collide=True), box([8.2, 0.3, 6.4], [0, 4.3, 0], GOLD2, "SmoothPlastic")]
    out += [box([5.2, 2.6, 0.2], [-0.6, 2.7, 3.05], WARM, "Neon", neon=True), box([5.6, 0.3, 0.3], [-0.6, 4.1, 3.1], GOLD, "SmoothPlastic"), box([5.6, 0.3, 0.3], [-0.6, 1.3, 3.1], GOLD, "SmoothPlastic"),
            box([0.3, 2.9, 0.3], [-3.3, 2.7, 3.1], GOLD, "SmoothPlastic"), box([0.3, 2.9, 0.3], [2.1, 2.7, 3.1], GOLD, "SmoothPlastic"), box([0.3, 2.6, 0.3], [-0.6, 2.7, 3.1], GOLD2, "SmoothPlastic")]
    out += [box([1.6, 3.4, 0.2], [3.1, 2.0, 3.05], "8A4A2A", "Wood"), box([1.9, 3.7, 0.15], [3.1, 2.1, 3.0], GOLD, "SmoothPlastic"), box([0.3, 0.3, 0.3], [2.5, 2.0, 3.25], GOLD, "Neon", neon=True)]
    out += [box([5.0, 1.0, 1.0], [-0.6, 0.9, 3.6], "8A5A32", "Wood", collide=True), box([5.2, 0.2, 1.2], [-0.6, 1.5, 3.6], "C48A4A", "Wood")]
    out += [box([0.5, 0.5, 0.5], [x, 1.95, 3.6], c, "SmoothPlastic") for x, c in ((-2.4, PINK), (-1.2, CY), (0.3, GOLD), (1.2, MAG2))]
    out += turn([{**b, "neon": True, "material": "Neon"} if b["color"] == c1 else b for b in awning(8, 3.0, c1, c2)], at=(0, 5.6, 3.0))   # lit cloth: the front faces away from the sun
    out += [box([0.2, 1.4, 0.2], [-3.8, 6.0, 5.3], GOLD2, "Metal"), box([0.2, 1.4, 0.2], [3.8, 6.0, 5.3], GOLD2, "Metal")]
    # sign: a lit panel over the awning
    out += [box([4.6, 1.3, 0.3], [0, 6.7, 3.15], NAVY, "Metal"), box([3.8, 0.7, 0.16], [0, 6.7, 3.35], sign, "Neon", neon=True), box([0.7, 0.7, 0.16], [-2.0, 6.7, 3.38], WHITE, "Neon", neon=True)]
    # hanging lantern
    out += [box([0.15, 0.8, 0.15], [-4.6, 5.6, 3.4], GOLD2, "Metal"), box([0.8, 0.8, 0.8], [-4.6, 4.9, 3.4], WARM, "Neon", neon=True), box([1.0, 0.25, 1.0], [-4.6, 5.45, 3.4], GOLD, "SmoothPlastic")]
    # roof garden
    out += [box([2.6, 0.7, 1.6], [-2.4, 8.3, -0.5], NAVY, "Metal"), box([2.7, 0.2, 1.7], [-2.4, 8.7, -0.5], GOLD, "SmoothPlastic")] + shrub(-2.4, 8.65, -0.5, 0.8) + cluster(2.4, 8.0, -0.8, 0.8, (PINK, CY, CRY))
    out += [box([0.9, 1.4, 0.9], [3.2, 8.7, 1.4], LIL, "Metal"), box([0.9, 0.9, 0.2], [3.2, 9.2, 1.9], CY, "Neon", neon=True)]
    return out


def holo_head(c=CY):
    """The alien skull hologram: lit cranium and jaw, dark eye sockets, antennae."""
    return [box([3.4, 2.4, 2.4], [0, 1.2, 0], c, "Neon", neon=True), box([2.4, 1.4, 2.2], [0, -0.5, 0], c, "Neon", neon=True), box([1.2, 0.6, 2.0], [0, -1.5, 0], c, "Neon", neon=True),
            box([0.9, 0.9, 0.3], [-0.9, 0.7, 1.25], INK), box([0.9, 0.9, 0.3], [0.9, 0.7, 1.25], INK), box([0.4, 0.5, 0.3], [0, -0.2, 1.25], INK),
            box([0.3, 1.0, 0.3], [-1.0, 2.9, 0], c, "Neon", neon=True), box([0.3, 1.0, 0.3], [1.0, 2.9, 0], c, "Neon", neon=True),
            box([0.55, 0.55, 0.55], [-1.0, 3.6, 0], WHITE, "Neon", neon=True), box([0.55, 0.55, 0.55], [1.0, 3.6, 0], WHITE, "Neon", neon=True)]


def holo_fountain():
    out = [box([10, 0.7, 10], [0, 0.35, 0], NAVY, "Concrete", collide=True), box([10.5, 0.3, 10.5], [0, 0.75, 0], GOLD, "SmoothPlastic", collide=True),
           box([8.4, 0.8, 8.4], [0, 1.1, 0], VIO2, "Concrete", collide=True), box([7.4, 0.3, 7.4], [0, 1.6, 0], CY2, "Neon", neon=True), box([5.0, 1.0, 5.0], [0, 2.0, 0], NAVY, "Concrete", collide=True),
           box([5.4, 0.3, 5.4], [0, 2.65, 0], GOLD, "SmoothPlastic"), box([3.2, 1.0, 3.2], [0, 3.1, 0], LIL, "Metal"), box([2.4, 0.3, 2.4], [0, 3.75, 0], CY, "Neon", neon=True)]
    for sx in (-1, 1):
        for sz in (-1, 1):
            out += [box([0.9, 1.6, 0.9], [sx * 4.8, 1.5, sz * 4.8], LIL, "Metal"), box([0.5, 0.5, 0.5], [sx * 4.8, 2.5, sz * 4.8], CY, "Neon", neon=True)]
            out += cluster(sx * 3.6, 1.2, sz * 3.6, 0.55, (CRY, CY, CRY)) if sx * sz > 0 else shrub(sx * 3.6, 1.2, sz * 3.6, 0.7)
    out += [box([0.35, 1.8, 0.35], [x, 4.7, z], CY, "Neon", neon=True) for x, z in ((0.9, 0.9), (-0.9, 0.9), (0.9, -0.9), (-0.9, -0.9))]
    out += turn(holo_head(), at=(0, 8.0, 0))
    out += [box([3.4, 0.25, 3.4], [0, 5.0, 0], CY, "Neon", neon=True)]
    return {"light": {"color": CY, "range": 26, "brightness": 1.4, "at": [0, 7, 0]}, "boxes": out}


def planter(long=4.0):
    n = int(long / 2)
    out = [box([long, 1.2, 2.2], [0, 0.6, 0], NAVY, "Concrete", collide=True), box([long + 0.4, 0.3, 2.6], [0, 1.3, 0], GOLD, "SmoothPlastic", collide=True),
           box([long - 0.8, 0.12, 0.12], [0, 0.7, 1.12], CY, "Neon", neon=True)]
    for i in range(n):
        x = (i - (n - 1) / 2) * 2.0
        out += shrub(x, 1.45, 0, 0.95) if i % 2 == 0 else cluster(x, 1.45, 0, 0.8, (PINK, CY, CRY))
    return out


def pod_plants():
    out = []
    for x, z, k in ((-1.6, -0.8, 0), (1.5, 0.7, 1), (0.2, 1.1, 2), (-1.4, 1.2, 3)):
        out += cluster(x, 1.25, z, 0.95, (CRY, CY, PINK) if k % 2 else (PINK, CRY, CY)) if k < 2 else shrub(x, 1.25, z, 1.0)
    return out


def garden_pod():
    """A glass garden pod: navy planter base (collides as before), neon crystals and lime plants, a gabled gold frame with two sloped glass panes."""
    out = [box([6, 1, 5], [0, 0.5, 0], NAVY, "Metal", collide=True), box([6.4, 0.25, 5.4], [0, 1.1, 0], GOLD, "SmoothPlastic"), box([5.5, 0.25, 4.5], [0, 1.3, 0], LIME3, "Grass"),
           box([5.0, 0.12, 0.12], [0, 0.5, 2.55], CY, "Neon", neon=True)] + pod_plants()
    for sx in (-1, 1):
        for sz in (-1, 1):
            out.append(box([0.3, 3.0, 0.3], [sx * 2.8, 2.8, sz * 2.3], GOLD, "SmoothPlastic"))
    out += [box([6.1, 0.3, 0.3], [0, 4.3, 2.3], GOLD, "SmoothPlastic"), box([6.1, 0.3, 0.3], [0, 4.3, -2.3], GOLD, "SmoothPlastic"), box([0.3, 0.3, 5.0], [0, 6.0, 0], GOLD, "SmoothPlastic")]
    for sx in (-1, 1):
        out += [box([3.5, 0.2, 5.0], [sx * 1.5, 5.1, 0], "BFEFFF", "Glass", roll=-sx * 26.0), box([3.6, 0.2, 0.25], [sx * 1.5, 5.1, 2.4], GOLD, "SmoothPlastic", roll=-sx * 26.0)]
    out += [box([0.3, 1.9, 0.3], [0, 5.0, 2.4], GOLD, "SmoothPlastic"), box([0.3, 0.3, 0.3], [0, 6.4, 0], CY, "Neon", neon=True)]
    return out


def holo_plant():
    """A small planter with a holographic fern: a cyan stem and crossed lit fronds, a pink crystal bud."""
    out = [box([1.8, 0.8, 1.8], [0, 0.4, 0], NAVY, "Metal"), box([2.0, 0.2, 2.0], [0, 0.85, 0], GOLD, "SmoothPlastic"), box([0.25, 1.5, 0.25], [0, 1.7, 0], CY, "Neon", neon=True)]
    out += [box([1.9, 0.2, 0.5], [0, 2.1, 0], LIME, "Neon", neon=True, roll=-12), box([0.5, 0.2, 1.9], [0, 2.5, 0], LIME2, "Neon", neon=True), box([1.4, 0.2, 0.4], [0, 2.9, 0], CY, "Neon", neon=True, roll=14)]
    out += crystal(0, 2.9, 0, 1.2, 0.45, PINK) + shrub(0.6, 0.95, 0.5, 0.45)
    return out


def crystal_rock():
    out = [box([3.0, 0.9, 2.6], [0, 0.45, 0], VIO, "Slate"), box([2.2, 0.8, 1.8], [0.1, 1.2, 0], VIO2, "Slate")] + cluster(0, 1.5, 0, 1.2, (CRY, CY, MAG2))
    return out


def lamp():
    return [box([0.8, 0.5, 0.8], [0, 0.25, 0], NAVY, "Metal", collide=True), box([0.3, 4.6, 0.3], [0, 2.7, 0], GOLD2, "Metal"), box([0.9, 0.2, 0.9], [0, 5.0, 0], GOLD, "SmoothPlastic"), box([0.8, 0.9, 0.8], [0, 5.55, 0], WARM, "Neon", neon=True),
            box([1.1, 0.25, 1.1], [0, 6.1, 0], GOLD, "SmoothPlastic"), box([1.6, 0.2, 0.2], [0.8, 4.2, 0], GOLD2, "Metal")]


def banner(c=MAG):
    """A pole with a gold crossbar and a magenta banner carrying the pale alien face."""
    out = [box([0.35, 8.2, 0.35], [0, 4.1, 0], GOLD2, "Metal", collide=True), box([2.6, 0.3, 0.35], [0, 7.9, 0], GOLD, "SmoothPlastic"), 
           box([2.2, 4.4, 0.2], [0, 5.5, 0.05], c, "Fabric"), box([2.2, 0.35, 0.22], [0, 7.55, 0.05], GOLD, "SmoothPlastic"), box([0.9, 0.7, 0.22], [0, 3.1, 0.05], c, "Fabric")]
    out += [box([1.3, 1.1, 0.12], [0, 6.0, 0.2], "FFD8F6", "Neon", neon=True), box([0.9, 0.5, 0.12], [0, 5.2, 0.2], "FFD8F6", "Neon", neon=True), box([0.3, 0.3, 0.1], [-0.35, 6.1, 0.28], INK), box([0.3, 0.3, 0.1], [0.35, 6.1, 0.28], INK)]
    return out


def billboard():
    """A big magenta screen on two legs showing a pixel alien face, gold frame, crystals at its foot."""
    out = [box([0.9, 6.0, 0.9], [-4.2, 3.0, 0], NAVY, "Metal", collide=True), box([0.9, 6.0, 0.9], [4.2, 3.0, 0], NAVY, "Metal", collide=True),
           box([10.4, 0.5, 1.2], [0, 6.2, 0], GOLD, "SmoothPlastic"), box([10.4, 0.5, 1.2], [0, 11.3, 0], GOLD, "SmoothPlastic"), box([0.5, 5.0, 1.2], [-5.1, 8.75, 0], GOLD, "SmoothPlastic"), box([0.5, 5.0, 1.2], [5.1, 8.75, 0], GOLD, "SmoothPlastic"),
           box([9.8, 4.6, 0.4], [0, 8.75, 0], MAG2, "Neon", neon=True), box([5.6, 3.2, 0.2], [0, 8.9, 0.3], "FFB8F2", "Neon", neon=True), box([4.4, 0.6, 0.2], [0, 7.0, 0.3], "FFB8F2", "Neon", neon=True),
           box([1.2, 0.9, 0.22], [-1.5, 9.1, 0.42], INK), box([1.2, 0.9, 0.22], [1.5, 9.1, 0.42], INK), box([0.7, 0.5, 0.22], [0, 8.2, 0.42], INK), box([0.5, 1.0, 0.2], [-2.0, 10.8, 0.3], "FFB8F2", "Neon", neon=True), box([0.5, 1.0, 0.2], [2.0, 10.8, 0.3], "FFB8F2", "Neon", neon=True),
           box([9.0, 0.35, 0.3], [-0.0, 6.7, 0.5], CY, "Neon", neon=True)]
    out += cluster(-3.6, 0, 1.6, 0.9, (CY, CRY, CY)) + cluster(3.6, 0, 1.6, 0.9, (PINK, CRY, PINK))
    return out


def dish():
    out = [box([2.4, 0.6, 2.4], [0, 0.3, 0], NAVY, "Metal", collide=True), box([0.9, 2.0, 0.9], [0, 1.6, 0], LIL, "Metal"), box([1.5, 0.5, 1.5], [0, 2.8, 0], GOLD, "SmoothPlastic")]
    out += turn([box([5.0, 0.35, 5.0], [0, 0, 0], PALE, "Metal"), box([4.0, 0.35, 4.0], [0.3, 0.45, 0], LIL2, "Metal"), box([2.8, 0.35, 2.8], [0.6, 0.85, 0], LIL, "Metal"),
                 box([0.25, 2.8, 0.25], [1.3, 1.8, 0], GOLD, "SmoothPlastic"), box([0.7, 0.7, 0.7], [1.3, 3.3, 0], CY, "Neon", neon=True)], roll=-35, at=(0, 4.3, 0))
    return out


def pipes():
    """Two vertical pipes, magenta and gold, tied by elbows, valves and clamps (the undercity's plumbing), a lit gauge."""
    out = [box([3.2, 0.6, 1.8], [0, 0.3, 0], NAVY, "Concrete", collide=True)]
    out += [box([0.9, 7.0, 0.9], [-0.7, 4.1, 0], MAG, "Metal", collide=True), box([0.8, 6.0, 0.8], [0.8, 3.6, 0], GOLD, "Metal", collide=True), box([2.6, 0.8, 0.8], [0, 7.6, 0], MAG, "Metal"), box([1.1, 1.1, 1.1], [-0.7, 7.6, 0], MAG2, "Metal"),
            box([1.0, 1.0, 1.0], [0.8, 6.6, 0], GOLD2, "Metal"), box([1.3, 0.3, 0.3], [0.1, 5.0, 0.8], GOLD, "SmoothPlastic"), box([0.3, 0.9, 0.9], [-0.7, 3.0, 0], GOLD, "SmoothPlastic"), box([0.3, 0.9, 0.9], [0.8, 4.4, 0], MAG2, "SmoothPlastic"),
            box([1.0, 1.0, 0.3], [-0.7, 5.5, 0.55], GOLD, "SmoothPlastic"), box([0.6, 0.6, 0.12], [-0.7, 5.5, 0.75], CY, "Neon", neon=True), box([2.0, 0.3, 0.3], [-0.2, 1.4, 0.55], MAG2, "Neon", neon=True)]
    return out


def goldrail():
    """A six stud yellow railing: three posts and two rails."""
    out = [box([0.25, 1.4, 0.25], [x, 0.7, 0], GOLD, "SmoothPlastic") for x in (-2.8, 0, 2.8)]
    out += [box([6.0, 0.25, 0.25], [0, 1.3, 0], GOLD, "SmoothPlastic"), box([6.0, 0.2, 0.2], [0, 0.65, 0], GOLD, "SmoothPlastic")]
    return out


def bench():
    return [box([3.0, 0.3, 1.0], [0, 0.8, 0], LIL, "Wood"), box([3.0, 0.9, 0.2], [0, 1.4, -0.5], LIL2, "Wood"), box([0.3, 0.8, 0.9], [-1.3, 0.4, 0], GOLD2, "Metal"), box([0.3, 0.8, 0.9], [1.3, 0.4, 0], GOLD2, "Metal"),
            box([0.5, 0.35, 0.1], [-0.6, 1.5, -0.38], GOLD, "Neon", neon=True), box([0.5, 0.35, 0.1], [0.3, 1.5, -0.38], GOLD, "Neon", neon=True), box([0.5, 0.35, 0.1], [1.0, 1.5, -0.38], GOLD, "Neon", neon=True)]


RECIPES.update({
    "ShopPink": shopfront(PINK, WHITE, MAG2), "ShopTeal": shopfront("2FC9C0", WHITE, CY), "ShopGold": shopfront(GOLD, "F2EEF8", GOLD),
    "HoloFountain": holo_fountain(), "Planter": planter(4.0), "PlanterLong": planter(6.0), "CrystalRock": crystal_rock(), "StreetLamp": {"light": {"color": WARM, "range": 14, "brightness": 1.0, "at": [0, 5.6, 0]}, "boxes": lamp()},
    "CityBanner": banner(MAG), "CityBannerCyan": banner("1F9CC8"), "Billboard": billboard(), "SatDish": dish(), "PipeStack": pipes(), "GoldRail": goldrail(), "CityBench": bench(),
    "GardenPod": garden_pod(), "HoloPlant": holo_plant(),
})


# ---------------------------------------------------------------- the old gameplay props, restyled (their colliding boxes are unchanged)
def city_block():
    """A violet block with gold parapet and lit windows (the parkour steps: the body and roof slab collide exactly as before, roof top at y 6)."""
    out = [box([8, 5.5, 8], [0, 2.75, 0], "4A4F6A", "Concrete", collide=True), box([8.5, 0.5, 8.5], [0, 5.75, 0], LIL, "Concrete", collide=True),
           box([8.6, 0.35, 8.6], [0, 4.7, 0], GOLD, "SmoothPlastic"), box([8.3, 0.25, 8.3], [0, 4.45, 0], MAG, "Neon", neon=True)]
    out += [box([8.7, 0.5, 0.25], [0, 6.25, -4.2], GOLD, "SmoothPlastic"), box([8.7, 0.5, 0.25], [0, 6.25, 4.2], GOLD, "SmoothPlastic"), box([0.25, 0.5, 8.7], [-4.2, 6.25, 0], GOLD, "SmoothPlastic"), box([0.25, 0.5, 8.7], [4.2, 6.25, 0], GOLD, "SmoothPlastic")]
    out += [box([1.5, 2.4, 0.25], [0, 1.2, -4.12], GOLD, "SmoothPlastic"), box([1.1, 2.0, 0.2], [0, 1.1, -4.2], WARM, "Neon", neon=True)]
    for i, x in enumerate((-3, -1.7, 1.7, 3)):
        out.append(box([0.9, 1.1, 0.2], [x, 3.0, -4.1], (WARM, CY, PINK, WARM)[i], "Neon", neon=True))
    out += [box([2.6, 0.9, 0.2], [-2.4, 1.4, -4.1], CY, "Neon", neon=True), box([1.6, 0.9, 0.2], [2.5, 1.4, -4.1], PINK, "Neon", neon=True)]
    out += [box([0.2, 1.1, 0.9], [-4.1, 3.0, 0], WARM, "Neon", neon=True), box([0.2, 1.1, 0.9], [4.1, 3.0, 0], CY, "Neon", neon=True), box([0.25, 5.0, 0.25], [4.15, 2.8, -4.15], CY, "Neon", neon=True)]
    out += [box([2.0, 0.7, 1.0], [-3.0, 6.9, 3.0], NAVY, "Metal"), box([0.7, 1.4, 0.7], [3.3, 7.0, 3.2], LIL2, "Metal"), box([0.5, 0.5, 0.2], [3.3, 7.3, 2.8], MAG2, "Neon", neon=True)]
    return out


def neon_vine():
    """Hangs over a tier's lip: lime leaves on the edge, cyan strands with a pink bloom."""
    return [box([3.4, 0.9, 1.4], [0, 0.3, 0], LIME2), box([2.0, 0.7, 1.1], [0.5, 0.9, -0.1], LIME), box([0.5, 5.0, 0.4], [-1.1, -2.4, 0.4], "3FBFD6"), box([0.5, 3.4, 0.4], [0.1, -1.6, 0.4], LIME3),
            box([0.5, 6.2, 0.4], [1.1, -3.0, 0.4], CY, "Neon", neon=True), box([0.7, 0.7, 0.5], [-1.1, -5.0, 0.4], CRY, "Neon", neon=True)]


def tier_face():
    """A storey on a tier's wall: gold cornice, lit panes, a magenta tube under them."""
    return [box([7.2, 0.5, 0.9], [0, 0.1, 0.2], GOLD), box([6.4, 3.6, 0.4], [0, -3.2, 0.15], INK), box([1.7, 2.6, 0.3], [-2.0, -3.1, 0.4], WARM, "Neon", neon=True), box([1.7, 2.6, 0.3], [0, -3.1, 0.4], CY, "Neon", neon=True),
            box([1.7, 2.6, 0.3], [2.0, -3.1, 0.4], WARM, "Neon", neon=True), box([7.0, 0.3, 0.5], [0, -5.4, 0.3], MAG2, "Neon", neon=True)]


def garden_dome():
    """The board's glass garden on the roofs: an open gold-ribbed vault over lime beds and pink crystals."""
    out = [box([15, 1.4, 10], [0, 0.7, 0], VIO2, collide=True), box([15.6, 0.4, 10.6], [0, 1.5, 0], GOLD), box([15.4, 0.25, 10.4], [0, 0.5, 0], CY, "Neon", neon=True),
           box([14, 1.6, 0.25], [0, 2.5, 4.5], "8FD8EA"), box([14, 1.6, 0.25], [0, 2.5, -4.5], "8FD8EA"), box([14.6, 0.4, 0.4], [0, 9.6, 0], GOLD), box([14.6, 0.35, 0.35], [0, 6.0, 4.6], GOLD), box([14.6, 0.35, 0.35], [0, 6.0, -4.6], GOLD)]
    for x in (-7, -2.4, 2.4, 7):
        out += [box([0.5, 4.6, 0.5], [x, 3.8, 4.6], GOLD), box([0.5, 4.6, 0.5], [x, 3.8, -4.6], GOLD)]
        for s in (-1, 1):  # two rafters a side, stepped to the ridge
            out += [box([0.5, 1.8, 0.9], [x, 6.9, s * 3.9], GOLD), box([0.5, 1.5, 1.8], [x, 8.3, s * 2.6], GOLD), box([0.5, 0.8, 2.0], [x, 9.3, s * 0.9], GOLD)]
    return out + shrub(-5, 1.6, 1.5, 1.6) + shrub(4.6, 1.6, -1.2, 1.7) + shrub(0.2, 1.6, 2, 1.3) + cluster(-1.8, 1.6, -1, 1.9, (CRY, PINK, CRY)) + cluster(5.4, 1.6, 2, 1.4)


def rooftop_ledge():
    return [box([4, 2.25, 4], [0, 1.125, 0], VIO2, "Concrete", collide=True), box([4.25, 0.25, 4.25], [0, 2.375, 0], LIL2, "Concrete", collide=True), box([4.4, 0.25, 4.4], [0, 2.0, 0], GOLD, "SmoothPlastic"),
            box([3, 0.3, 0.25], [0, 0.6, -2.1], MAG2, "Neon", neon=True), box([1.0, 0.8, 0.2], [-1.0, 1.4, -2.05], CY, "Neon", neon=True), box([1.0, 0.8, 0.2], [1.0, 1.4, -2.05], GOLD, "Neon", neon=True)]


def server_tower():
    """Server rack (body and base collide as before): navy-violet cabinet with rows of cyan and magenta blade lights behind gold corner posts."""
    out = [box([4.5, 1, 4.5], [0, 0.5, 0], INK, "Concrete", collide=True), box([4, 9.5, 4], [0, 5.75, 0], INK, "Metal", collide=True), box([4.4, 0.3, 4.4], [0, 1.1, 0], GOLD, "SmoothPlastic")]
    for sx in (-1, 1):
        for sz in (-1, 1):
            out.append(box([0.35, 9.6, 0.35], [sx * 2.0, 5.8, sz * 2.0], GOLD2, "Metal"))
    for k in range(5):
        y = 2.5 + k * 1.6
        out.append(box([3.4, 0.9, 0.16], [0, y, -2.08], (CY, CY2, CY, CY, CY2)[k], "Neon", neon=True))
    out += [box([3.6, 0.5, 3.6], [0, 10.75, 0], VIO3, "Metal"), box([2.4, 0.25, 2.4], [0, 11.1, 0], MAG, "Neon", neon=True)]
    return out


def hover_stop():
    out = [box([12, 0.5, 6], [0, 0.25, 0], VIO2, "Metal", collide=True), box([12.2, 0.25, 0.25], [0, 0.375, -3.125], CY, "Neon", neon=True), box([12.4, 0.3, 0.3], [0, 0.55, 3.1], GOLD, "SmoothPlastic"),
           box([3, 0.5, 1], [0, 0.75, -1.75], GOLD, "SmoothPlastic")]
    for x in (-4.5, 4.5):
        out += [box([0.5, 3.5, 0.5], [x, 2.25, 0], GOLD, "Metal"), box([0.5, 3.5, 0.5], [x, 2.25, -2.6], GOLD, "Metal")]
    out += [box([11.5, 0.5, 4.6], [0, 4.25, -1.3], NAVY, "Metal"), box([12, 0.3, 5.0], [0, 4.6, -1.3], GOLD, "SmoothPlastic"), box([9.5, 0.3, 3.4], [0, 4.95, -1.3], "BFEFFF", "Glass"),
            box([3, 1, 0.25], [0, 3.25, -2], MAG, "Neon", neon=True), box([2.0, 0.6, 0.16], [0, 3.25, -2.2], WHITE, "Neon", neon=True)]
    out += [box([0.3, 3.2, 0.12], [x, 2.2, 3.0], "BFEFFF", "Glass") for x in (-5.5, 5.5)] + [box([2.6, 1.4, 0.15], [x, 1.5, 2.9], CY, "Neon", neon=True) for x in (-3.0, 3.0)]
    out += planter(3.0)[:0] + [box([2.2, 0.8, 1.2], [-5.0, 0.9, 2.2], NAVY, "Metal"), box([2.2, 0.8, 1.2], [5.0, 0.9, 2.2], NAVY, "Metal")] + shrub(-5.0, 1.3, 2.2, 0.8) + cluster(5.0, 1.3, 2.2, 0.55)
    out += [box([2.6, 0.3, 0.8], [-1.6, 0.9, -1.5], LIL, "Wood"), box([0.3, 0.5, 0.8], [-0.5, 0.65, -1.5], GOLD2, "Metal")]
    return out


def data_spire():
    """The Data Spire: a stepped cyan-and-navy tower (the four collide tiers as before) with extra stepped shoulders, gold ledges, cyan veins, an alien
    emblem on its south face and a magenta ring round the top. Needs the collide boxes of the old spire."""
    out = [box([12, 2, 12], [0, 1, 0], INK, "Concrete", collide=True), box([12.6, 0.4, 12.6], [0, 2.2, 0], GOLD, "SmoothPlastic"), box([10, 14, 10], [0, 9, 0], "2C62BC", "Metal", collide=True),
           box([6.5, 16, 6.5], [0, 24, 0], "2A86CC", "Metal", collide=True), box([3.5, 10, 3.5], [0, 37, 0], "3AB0E4", "Metal", collide=True)]
    out += [box([10.8, 0.5, 10.8], [0, 16.2, 0], GOLD, "SmoothPlastic"), box([8.4, 2.2, 8.4], [0, 17.5, 0], "3A74C8", "Concrete"), box([8.8, 0.35, 8.8], [0, 18.7, 0], CY, "Neon", neon=True),
            box([7.2, 0.5, 7.2], [0, 32.2, 0], GOLD, "SmoothPlastic"), box([5.2, 2.2, 5.2], [0, 33.4, 0], "46A0DC", "Concrete"), box([5.6, 0.35, 5.6], [0, 34.6, 0], CY, "Neon", neon=True),
            box([4.2, 0.5, 4.2], [0, 42.2, 0], GOLD, "SmoothPlastic"), box([2.6, 3.0, 2.6], [0, 43.7, 0], CY2, "Neon", neon=True), box([1.8, 4.0, 1.8], [0, 47.0, 0], CY, "Neon", neon=True),
            box([0.9, 9.0, 0.9], [0, 53.5, 0], WHITE, "Neon", neon=True), box([0.5, 0.5, 0.5], [0, 58.3, 0], MAG2, "Neon", neon=True)]
    for y, w in ((7, 10.4), (11.5, 10.4), (22, 6.9), (27.5, 6.9)):
        out.append(box([w, 0.35, w], [0, y, 0], GOLD, "SmoothPlastic"))
    for sx in (-1, 1):
        for sz in (-1, 1):
            out += [box([0.8, 13.0, 0.8], [sx * 5.0, 9.0, sz * 5.0], CY, "Neon", neon=True), box([0.5, 15.0, 0.5], [sx * 3.25, 24.0, sz * 3.25], CY2, "Neon", neon=True)]
    for k in range(5):
        y = 5 + k * 2.4
        out += [box([0.9, 1.0, 0.16], [x, y, -5.08], GOLD if (k + i) % 2 else CY, "Neon", neon=True) for i, x in enumerate((-3.4, -1.7, 1.7, 3.4))]
    out += [box([1.4, 10.0, 0.2], [0, 11, -5.1], CY, "Neon", neon=True), box([2.4, 2.4, 0.2], [0, 24, -3.35], CY, "Neon", neon=True), box([1.4, 1.4, 0.2], [0, 24, -3.45], INK), box([0.4, 0.4, 0.2], [-0.3, 24.1, -3.55], CY, "Neon", neon=True), box([0.4, 0.4, 0.2], [0.3, 24.1, -3.55], CY, "Neon", neon=True)]
    out += ring(8.6, 38, 20, [3.4, 0.6, 1.0], MAG2, "Neon", neon=True) + ring(7.7, 38, 20, [3.0, 0.3, 0.5], PINK, "Neon", neon=True)
    for ang in (0, 90, 180, 270):
        out += turn([box([3.8, 0.35, 0.4], [4.6, 38, 0], LIL, "Metal")], yaw=ang)
    out += cluster(-5.5, 2.4, -4.5, 1.0, (CY, CRY, CY)) + cluster(5.5, 2.4, -4.5, 1.0, (CRY, CY, CRY))
    return {"light": {"color": "9FF4FF", "range": 40, "brightness": 1.2, "at": [0, 40, 0]}, "boxes": out}


def power_node():
    out = [box([3.5, 1, 3.5], [0, 0.5, 0], INK, "Concrete", collide=True), box([3.9, 0.25, 3.9], [0, 1.05, 0], GOLD, "SmoothPlastic"), box([1.25, 2.5, 1.25], [0, 2.25, 0], VIO2, "Metal", collide=True),
           box([0.25, 1.5, 1], [-0.875, 2, 0], MAG, "Neon", neon=True), box([0.25, 1.5, 1], [0.875, 2, 0], MAG, "Neon", neon=True), box([1.5, 1.5, 1.5], [0, 4.25, 0], GOLD, "Neon", neon=True)]
    out += ring(1.5, 4.25, 8, [1.2, 0.2, 0.3], WHITE, "Neon", neon=True)
    out += cluster(1.5, 1.2, 1.5, 0.5, (CRY, CY, CRY))
    return {"light": {"color": "FFD36B", "range": 10, "brightness": 0.9, "at": [0, 4.25, 0]}, "boxes": out}


RECIPES.update({
    "NeonVine": {"hang": True, "boxes": neon_vine()}, "TierFace": {"hang": True, "boxes": tier_face()}, "GardenDome": {"light": {"color": "FF9AE8", "range": 22, "brightness": 1.2, "at": [0, 4, 0]}, "boxes": garden_dome()},
    "CityBlock": city_block(), "RooftopLedge": rooftop_ledge(), "ServerTower": server_tower(), "HoverStop": {"light": {"color": "5FF0FF", "range": 24, "brightness": 1.6, "at": [0, 3.5, 0]}, "boxes": hover_stop()},
    "DataSpire": data_spire(), "PowerNode": power_node(),
    "HoverRail": {"boxes": [box([10, 0.5, 2.5], [0, 0.25, 0], VIO2, "Metal"), box([10, 0.25, 0.25], [0, 0.625, 0.875], GOLD, "SmoothPlastic"), box([10, 0.25, 0.25], [0, 0.625, -0.875], GOLD, "SmoothPlastic"),
                           box([9.5, 0.25, 0.5], [0, 0.625, 0], CY, "Neon", neon=True)]},
    "HoverPylon": {"boxes": [box([2, 1, 2], [0, 0.5, 0], INK, "Concrete", collide=True), box([1, 10, 1.25], [0, 6, 0], VIO, "Metal", collide=True),
                             box([0.25, 6, 0.25], [0, 6, -0.75], CY, "Neon", neon=True), box([2.5, 1, 3], [0, 11.5, 0], VIO3, "Metal")]},
    "NeonConduit": {"boxes": [box([6, 0.8, 0.8], [0, 0.4, 0], MAG, "Metal"), box([5.5, 0.25, 0.25], [0, 0.9, 0], PINK, "Neon", neon=True), box([0.5, 1.1, 1.1], [-2.5, 0.55, 0], GOLD, "Metal"), box([0.5, 1.1, 1.1], [2.5, 0.55, 0], GOLD, "Metal"),
                              box([0.9, 1.3, 0.9], [3.125, 0.65, 0], VIO2, "Metal"), box([0.3, 0.3, 0.3], [-3.0, 1.0, 0], CY, "Neon", neon=True)]},
    "LiftPad": {"boxes": [box([4, 0.5, 4], [0, 0.25, 0], VIO2, "Metal", collide=True), box([4, 0.25, 0.5], [0, 0.625, 1.75], CY, "Neon", neon=True), box([4, 0.25, 0.5], [0, 0.625, -1.75], CY, "Neon", neon=True),
                          box([0.5, 0.25, 3], [1.75, 0.625, 0], CY, "Neon", neon=True), box([0.5, 0.25, 3], [-1.75, 0.625, 0], CY, "Neon", neon=True), box([0.5, 3, 0.5], [0, 2, 0], GOLD, "Metal"), box([1.2, 0.6, 1.2], [0, 3.8, 0], MAG2, "Neon", neon=True)]},
    "PowerBridge": {"boxes": [box([12, 0.5, 4], [0, 0.25, 0], VIO2, "Metal", collide=True), box([12, 0.5, 0.25], [0, 0.75, 1.875], GOLD, "SmoothPlastic"), box([12, 0.5, 0.25], [0, 0.75, -1.875], GOLD, "SmoothPlastic"),
                            box([11, 0.25, 0.5], [0, 0.625, 0], CY, "Neon", neon=True), box([12.2, 0.2, 0.3], [0, 0.1, 2.05], MAG2, "Neon", neon=True), box([12.2, 0.2, 0.3], [0, 0.1, -2.05], MAG2, "Neon", neon=True)] +
                           [box([0.3, 1.2, 0.3], [x, 1.1, z], GOLD, "SmoothPlastic") for x in (-5.8, 0, 5.8) for z in (-1.875, 1.875)]},
})


def train():
    """The hover train: three yellow cars with white roofs and a navy skirt, lit cyan windows, a nose with a magenta strip (rides the beam, 3 wide)."""
    out = []
    for k in range(3):
        x = k * 9.4
        out += [box([9.0, 2.4, 3.0], [x, 1.9, 0], YEL, "SmoothPlastic"), box([9.0, 0.7, 3.1], [x, 0.9, 0], NAVY, "Metal"), box([8.6, 0.4, 2.6], [x, 3.3, 0], WHITE, "SmoothPlastic"), box([8.8, 0.25, 3.15], [x, 2.7, 0], YEL2, "SmoothPlastic"),
                box([8.6, 0.2, 3.2], [x, 1.5, 0], MAG2, "Neon", neon=True)]
        for i in range(4):
            xx = x - 3.3 + i * 2.2
            out += [box([1.6, 1.0, 0.1], [xx, 2.2, 1.52], CY, "Neon", neon=True), box([1.6, 1.0, 0.1], [xx, 2.2, -1.52], CY, "Neon", neon=True)]
    out += [box([2.4, 2.0, 2.8], [-5.8, 1.8, 0], YEL, "SmoothPlastic"), box([1.0, 1.2, 2.4], [-7.0, 1.6, 0], YEL2, "SmoothPlastic"), box([0.2, 0.8, 1.8], [-7.55, 2.0, 0], CY, "Neon", neon=True)]
    out = [dict(b, at=[round(b["at"][0] - 9.4, 3), b["at"][1], b["at"][2]]) for b in out]
    return out


RECIPES["HoverTrain"] = {"boxes": train()}

def tenement(w, d, h, c1, c2, tall_crown=True):
    """A chunky stacked city block (collides): navy-violet body on an ink plinth, gold ledges, lit windows on the front, a stepped upper storey, a shop
    awning at street level, balconies with planters, a rooftop garden and a crown of crystals or a dish."""
    hw, hd = w / 2, d / 2
    out = [box([w, h, d], [0, h / 2, 0], c1, "Concrete", collide=True), box([w + 0.8, 1.6, d + 0.8], [0, 0.8, 0], INK, "Concrete", collide=True), box([w + 1.2, 0.4, d + 1.2], [0, 1.8, 0], GOLD, "SmoothPlastic")]
    ys = h * 0.55
    out += [box([w + 1.0, 1.4, d + 1.0], [0, ys, 0], c2, "Concrete", collide=True), box([w + 1.4, 0.4, d + 1.4], [0, ys + 0.9, 0], GOLD, "SmoothPlastic"), box([w + 0.8, 0.25, d + 0.8], [0, ys - 0.8, 0], MAG, "Neon", neon=True)]
    out += [box([w - 3, h * 0.22, d - 3], [0, h + h * 0.11, 0], c2, "Concrete", collide=True), box([w - 2.4, 0.4, d - 2.4], [0, h + h * 0.22 + 0.2, 0], GOLD, "SmoothPlastic"), box([w - 2.6, 0.3, d - 2.6], [0, h + 0.2, 0], CY, "Neon", neon=True)]
    n = max(3, int(w // 3))
    for row, y in enumerate((5.0, ys + 3.2)):
        if y > h - 1.5:
            continue
        for i in range(n):
            x = (i - (n - 1) / 2) * (w - 2.0) / max(1, n - 1)
            out.append(box([1.1, 1.5, 0.18], [x, y, hd + 0.09], (WARM, "FFE29A", CY, PINK, WARM)[(i * 2 + row) % 5], "Neon", neon=True))
    out += turn(awning(int(w - 2) // 2 * 2, 2.0, PINK if w < 12 else "2FC9C0", WHITE, 1.0), at=(0, 3.8, hd))
    out += [box([2.0, 2.4, 0.2], [-hw + 2.0, 1.2 + 1.6, hd + 0.08], WARM, "Neon", neon=True), box([2.6, 2.8, 0.15], [hw - 2.4, 2.6, hd + 0.05], GOLD2, "SmoothPlastic"), box([2.0, 2.2, 0.2], [hw - 2.4, 2.4, hd + 0.12], WARM, "Neon", neon=True)]
    # balcony with planter and gold railing
    by = ys + 1.8
    out += [box([4.2, 0.3, 1.6], [0, by - 0.4, hd + 0.8], LIL, "Metal"), box([4.2, 0.25, 0.2], [0, by + 0.5, hd + 1.55], GOLD, "SmoothPlastic")]
    out += shrub(-1.0, by - 0.25, hd + 0.9, 0.7) + crystal(1.0, by - 0.25, hd + 0.9, 1.1, 0.4, CRY)
    # roof
    top = h + h * 0.22 + 0.4
    out += shrub(-hw * 0.3, top, 0, 0.9) + cluster(hw * 0.2, top, 0.4, 0.8, (CRY, CY, PINK))
    if tall_crown:
        out += [box([0.4, 3.6, 0.4], [hw * 0.35, top + 1.8, -hd * 0.3], LIL, "Metal"), box([0.5, 0.5, 0.5], [hw * 0.35, top + 3.8, -hd * 0.3], MAG2, "Neon", neon=True)]
    out += [box([0.9, 8.0, 0.35], [-hw - 0.2, h * 0.5 + 2, hd - 1.2], MAG2, "Neon", neon=True), box([1.2, 0.35, 0.5], [-hw - 0.2, h * 0.5 + 6.2, hd - 1.2], GOLD, "SmoothPlastic")]
    return out


RECIPES.update({
    "TenementA": tenement(14, 11, 18, "434862", VIO), "TenementB": tenement(11, 11, 28, "3E4258", VIO2), "TenementC": tenement(18, 10, 13, "565B75", VIO3, False),
})


# ---------------------------------------------------------------- second pass: the twin spire, the whale, cars, cables, the core column
def vine_hang(x, y, z, n=3):
    c = (LIME, LIME2, LIME3)
    return [box([0.5, 1.4 - 0.2 * k, 0.4], [x + (0.1 if k % 2 else -0.1), y - 0.7 - 1.1 * k, z], c[k % 3]) for k in range(n)]


def spire_twin():
    """The Data Spire's twin on the -Z skyline (collides at the foot, about 94 studs): stepped dark slate tiers round a glowing cyan shaft, a big magenta
    ring, the alien emblem, a magenta neon fall down the front and two lower turrets. Face +Z toward the spawn."""
    out = [box([18, 10, 18], [0, 5, 0], "3E4258", "Concrete", collide=True), box([19, 0.6, 19], [0, 10.3, 0], GOLD, "SmoothPlastic"), box([13, 20, 13], [0, 20, 0], "4A4F6A", "Concrete", collide=True),
           box([14, 0.6, 14], [0, 30.3, 0], GOLD, "SmoothPlastic"), box([9.5, 24, 9.5], [0, 42, 0], "565B75", "Concrete", collide=True), box([10.4, 0.6, 10.4], [0, 54.3, 0], GOLD, "SmoothPlastic"),
           box([6.5, 20, 6.5], [0, 64.5, 0], "4A4F6A", "Concrete"), box([7.4, 0.6, 7.4], [0, 74.6, 0], GOLD, "SmoothPlastic"), box([4.2, 12, 4.2], [0, 81, 0], "565B75", "Concrete"),
           box([5.0, 0.5, 5.0], [0, 87.2, 0], GOLD, "SmoothPlastic"), box([2.6, 6, 2.6], [0, 90.5, 0], CY, "Neon", neon=True), box([0.8, 8, 0.8], [0, 97.5, 0], "FFFFFF", "Neon", neon=True)]
    # glowing cyan shaft: slots up each tier's front and corners
    for hw, y0, y1 in ((9.0, 1, 10), (6.5, 10.6, 30), (4.75, 30.6, 54), (3.25, 54.6, 74)):
        out += [box([1.8, y1 - y0, 0.3], [0, (y0 + y1) / 2, hw + 0.1], CY, "Neon", neon=True)]
        out += [box([0.35, y1 - y0, 0.35], [sx * hw, (y0 + y1) / 2, hw], CY2, "Neon", neon=True) for sx in (-1, 1)]
    # warm windows
    for k, (hw, y) in enumerate(((9.0, 5), (6.5, 15), (6.5, 24), (4.75, 38), (4.75, 48), (3.25, 62), (3.25, 70))):
        for xx in ((-hw * 0.6, hw * 0.6) if hw > 4 else (-hw * 0.55, hw * 0.55)):
            out.append(box([1.6, 2.0, 0.2], [xx, y, hw + 0.1], WARM if (k + (xx > 0)) % 3 else CY, "Neon", neon=True))
    # magenta ring and the emblem
    out += ring(13, 66, 22, [4.0, 0.9, 1.3], MAG2, "Neon", neon=True) + ring(11.8, 66, 22, [3.6, 0.4, 0.6], PINK, "Neon", neon=True)
    for ang in (0, 90, 180, 270):
        out += turn([box([6.0, 0.4, 0.5], [6.0, 66, 0], LIL, "Metal")], yaw=ang)
    out += [box([4.0, 4.0, 0.3], [0, 44, 4.85], CY, "Neon", neon=True), box([2.6, 2.6, 0.3], [0, 44, 4.95], INK), box([0.7, 0.7, 0.3], [-0.6, 44.2, 5.05], CY, "Neon", neon=True), box([0.7, 0.7, 0.3], [0.6, 44.2, 5.05], CY, "Neon", neon=True),
            box([0.3, 1.2, 0.3], [-1.2, 46.4, 4.95], CY, "Neon", neon=True), box([0.3, 1.2, 0.3], [1.2, 46.4, 4.95], CY, "Neon", neon=True)]
    # magenta neon fall down the front of the base and second tier
    out += [box([2.2, 18, 0.35], [0, 20.5, 6.75], MAG2, "Neon", neon=True), box([1.2, 8, 0.35], [-2.2, 15, 6.8], MAG, "Neon", neon=True), box([1.2, 10, 0.35], [2.4, 14, 6.8], MAG, "Neon", neon=True),
            box([2.6, 8, 0.35], [0, 6, 9.2], MAG2, "Neon", neon=True), box([4.0, 0.7, 0.8], [0, 1.2, 9.5], PINK, "Neon", neon=True)]
    # lower turrets either side with gold crowns, lit slits and crystals
    for sx in (-1, 1):
        x = sx * 12.5
        out += [box([5.5, 30, 5.5], [x, 15, 1], "4A4F6A", "Concrete", collide=True), box([6.4, 0.7, 6.4], [x, 30.3, 1], GOLD, "SmoothPlastic"), box([3.6, 5, 3.6], [x, 33, 1], "565B75", "Concrete"),
                box([0.8, 24, 0.3], [x, 15, 3.85], CY, "Neon", neon=True), box([1.4, 1.6, 0.2], [x, 8, 3.8], WARM, "Neon", neon=True), box([1.4, 1.6, 0.2], [x, 18, 3.8], WARM, "Neon", neon=True),
                box([0.4, 5, 0.4], [x, 38.5, 1], LIL, "Metal"), box([0.6, 0.6, 0.6], [x, 41.4, 1], MAG2, "Neon", neon=True)]
        out += cluster(sx * 7, 10.6, 8, 0.9, (CY, CRY, CY))
    return {"light": {"color": "9FF4FF", "range": 60, "brightness": 1.6, "at": [0, 50, 6]}, "boxes": out}


def whale():
    """A holographic cyan whale about 24 studs long: stepped body, lit belly, tail flukes, fins, an eye, a plume (all neon, nothing collides)."""
    out = [box([10, 5, 6], [0, 0, 0], CY2, "Neon", neon=True), box([7, 5.6, 5], [-6, 0.4, 0], CY, "Neon", neon=True), box([6, 4.2, 4], [5.5, -0.3, 0], CY, "Neon", neon=True), box([5, 3, 3], [10, 0.2, 0], CY2, "Neon", neon=True),
           box([4, 2.2, 2.2], [13.5, 1.0, 0], CY, "Neon", neon=True), box([2.6, 1.0, 7.5], [15.5, 2.2, 0], CY, "Neon", neon=True), box([2.0, 1.0, 5.5], [14.5, 1.4, 0], CRY, "Neon", neon=True),
           box([9, 1.4, 4.6], [-1, -2.6, 0], "E4FBFF", "Neon", neon=True), box([3.5, 0.8, 2.6], [-1, -1.8, 3.2], CY2, "Neon", neon=True, roll=-25), box([1.0, 1.0, 0.4], [-9.5, 1.3, 2.7], INK),
           box([0.6, 2.5, 0.6], [-3, 3.9, 0], CRY, "Neon", neon=True), box([2.5, 0.4, 0.4], [-3, 5.2, 0], CRY, "Neon", neon=True)]
    for k in range(5):
        out.append(box([0.5, 0.5, 0.5], [-10 + k * 4.5, -5.2 - 0.5 * (k % 2), 0], "E4FBFF", "Neon", neon=True))
    return out


def hover_car():
    return [box([3.6, 0.9, 1.7], [0, 0.6, 0], YEL, "SmoothPlastic"), box([2.0, 0.8, 1.5], [-0.2, 1.4, 0], WHITE, "SmoothPlastic"), box([1.8, 0.5, 1.55], [-0.2, 1.45, 0], CY, "Neon", neon=True),
            box([3.2, 0.18, 1.5], [0, 0.0, 0], MAG2, "Neon", neon=True), box([0.2, 0.3, 1.2], [1.8, 0.7, 0], WARM, "Neon", neon=True)]


def garland(length=16):
    """A cyan cable garland: a sagging run of lit cable between two gold-capped posts, lime and pink bulbs on it."""
    out = [box([0.4, 7.0, 0.4], [-length / 2, 3.5, 0], GOLD2, "Metal"), box([0.4, 7.0, 0.4], [length / 2, 3.5, 0], GOLD2, "Metal")]
    n = 8
    for k in range(n):
        t = (k + 0.5) / n
        x = -length / 2 + t * length
        y = 6.4 - 2.4 * 4 * t * (1 - t)
        out.append(box([length / n * 1.05, 0.25, 0.25], [x, y, 0], CY, "Neon", neon=True))
        if k % 2 == 0:
            out.append(box([0.5, 0.5, 0.5], [x, y - 0.5, 0], (LIME, PINK, CRY, WARM)[k // 2], "Neon", neon=True))
    return out


def core_beam():
    """The Server Farm core: a glowing cyan column in a gold-ringed floor plate (does not collide, so the spot stays open)."""
    out = [box([5, 0.25, 5], [0, 0.12, 0], INK, "Metal"), box([5.4, 0.2, 5.4], [0, 0.3, 0], GOLD, "SmoothPlastic"), box([2.0, 16, 2.0], [0, 8.3, 0], CY, "Neon", neon=True), box([0.8, 18, 0.8], [0, 9.3, 0], "E4FBFF", "Neon", neon=True)]
    out += [box([3.4, 0.3, 3.4], [0, y, 0], GOLD, "SmoothPlastic") for y in (3.0, 9.0, 15.0)]
    return {"light": {"color": CY, "range": 26, "brightness": 1.4, "at": [0, 8, 0]}, "boxes": out}


def magenta_fall():
    """A magenta neon fall down a slate wall, a gold lamp each side and a pink splash plate."""
    out = [box([7, 9, 0.8], [0, 4.5, 0], "3E4258", "Concrete", collide=True), box([7.6, 0.5, 1.2], [0, 9.2, 0], GOLD, "SmoothPlastic"), box([2.2, 8, 0.3], [0, 4.5, 0.55], MAG2, "Neon", neon=True),
           box([0.9, 6.5, 0.3], [-1.9, 5.5, 0.55], MAG, "Neon", neon=True), box([0.9, 5.5, 0.3], [1.9, 5.0, 0.55], MAG, "Neon", neon=True), box([5.0, 0.4, 1.8], [0, 0.4, 1.2], PINK, "Neon", neon=True)]
    for sx in (-1, 1):
        out += [box([0.3, 2.4, 0.3], [sx * 3.2, 5.0, 0.9], GOLD2, "Metal"), box([0.7, 0.7, 0.7], [sx * 3.2, 6.5, 0.9], WARM, "Neon", neon=True)]
    return out


RECIPES.update({"SpireTwin": spire_twin(), "HoloWhale": whale(), "HoverCar": hover_car(), "CableGarland": garland(16), "CableGarlandShort": garland(10), "CoreBeam": core_beam(), "MagentaFall": magenta_fall()})
# vines over balconies and roof edges: tenements and tower shoulders get hanging lime vines
_T = RECIPES["TenementA"]["boxes"] if isinstance(RECIPES["TenementA"], dict) else RECIPES["TenementA"]
for _n, (_w, _d, _h) in (("TenementA", (14, 11, 18)), ("TenementB", (11, 11, 28)), ("TenementC", (18, 10, 13))):
    _b = RECIPES[_n]["boxes"] if isinstance(RECIPES[_n], dict) else RECIPES[_n]
    _top = _h + _h * 0.22 + 0.4
    _b += vine_hang(-_w * 0.3, 0.6 + _h * 0.55 + 1.0, _d / 2 + 1.0, 3) + vine_hang(_w * 0.3, _h * 0.55 + 1.0, _d / 2 + 1.2, 4)
    _b += vine_hang(_w / 2 - 1.5, _h, _d / 2 + 0.2, 3)
    RECIPES[_n] = {"boxes": _b}
RECIPES["TenementB"]["boxes"] += turn([box([0.5, 1.2, 0.5], [0, 0.6, 0], LIL, "Metal"), box([2.2, 0.3, 2.2], [0, 1.5, 0], PALE, "Metal"), box([1.6, 0.3, 1.6], [0.2, 1.9, 0], LIL2, "Metal"), box([0.2, 0.9, 0.2], [0.7, 2.4, 0], CY, "Neon", neon=True)], roll=-30, at=(-2.6, 28 + 6.2 + 0.4, -1))
RECIPES = {k: (v if isinstance(v, dict) else {"boxes": v}) for k, v in RECIPES.items()}
RECIPES["SkyRail"] = RECIPES["HoverRail"]  # the second line, above the shops; its own name because the ring counts its rails

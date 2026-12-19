"""Starhaven main hub, after the top-centre building of 00_Starhaven.jpg: the biggest building of the world, a wide cream-stone hall (about 4 players tall,
1.8x as wide as high) with gold bands, four gold-capped timber pillars with lanterns, a stepped front gable with gold trim, a raised portico holding an
arched gold door frame filled with glowing cyan, fat blue banners with a white skull either side, and on the roof a round grey-white stone dome with a
cyan round window, a gold halo ring and a spire. Door side +Z, 38 wide, 16 deep, 26 high to the roof top, 37 to the spire tip."""
import math

from shape import arc, box

T1, T2, T3 = "F6EBD0", "E4D3AA", "B39268"
GOLD, GOLD2 = "F5B83A", "D9952A"
BLUE, BLUE2 = "3D6FD6", "2C4FA6"
CYAN, LAMP, WHITE = "5FE3F5", "FFD98A", "FFF6EA"
WOOD, WOOD2 = "8A5530", "4E3020"
ST1, ST2, ST3 = "F6F2FA", "D9CFEE", "BFB2DE"
ORG = "E8892A"


def hub():
    out = [box([42, 1.2, 20], [0, 0.6, 0], T3, collide=True)]
    # the hall: cream walls in courses, gold base and cornice bands
    out += [box([36, 19, 16], [0, 10.7, 0], T1, collide=True)]
    out += [box([36.8, 1.2, 16.8], [0, 1.8, 0], GOLD2), box([37, 1.0, 17], [0, 19.6, 0], GOLD), box([37.4, 0.5, 17.4], [0, 20.35, 0], T2)]
    for y in (6.0, 13.0):
        out.append(box([36.6, 0.8, 16.6], [0, y, 0], T2))
    for x in (-18.2, 18.2):
        out.append(box([1.2, 19, 17], [x, 10.7, 0], T2, collide=True))
    # raised central portico with the deep brown arched door, 8 studs tall
    out += [box([18, 16, 3.6], [0, 9.2, 9.8], T1, collide=True), box([18.6, 0.8, 4.2], [0, 17.4, 9.8], GOLD), box([19, 0.6, 4.6], [0, 18.0, 9.8], T2)]
    out += [box([9.6, 4.6, 0.7], [0, 3.5, 11.8], WOOD2, "Wood"), box([7, 4.6, 0.6], [0, 3.5, 12.1], CYAN, neon=True), box([0.5, 4.6, 0.7], [0, 3.5, 12.25], WHITE, neon=True)]
    out += arc(4.4, (0, 5.8, 11.8), 0, 180, 9, [1.7, 1.8, 0.7], [WOOD2, "6A4428"], "Wood") + arc(3.0, (0, 5.8, 12.1), 0, 180, 7, [1.5, 2.2, 0.6], [CYAN], neon=True)
    out += arc(5.4, (0, 5.8, 12.0), 0, 180, 9, [1.6, 0.6, 0.6], [GOLD, GOLD2]) + [box([3.4, 1.2, 0.6], [0, 6.2, 12.1], CYAN, neon=True)]
    for s in (-1, 1):
        out += [box([1.4, 1.8, 1.4], [5.9 * s, 4.2, 12.4], LAMP, neon=True), box([1.8, 0.4, 1.8], [5.9 * s, 5.3, 12.4], GOLD2)]
    for i in range(1, 4):  # steps up to the door
        out.append(box([13, 0.4 * i + 0.6, 2.0], [0, (0.4 * i + 0.6) / 2 + 1.2, 12.6 + 2.0 * (3 - i) + 1.0], (T1, T2)[i % 2], collide=True))
    # four deep-brown gold-capped pillars
    for x in (-7.6, 7.6, -19.0, 19.0):
        out += [box([1.8, 11.4, 1.8], [x, 6.9, 12.3], WOOD2, "Wood", collide=True), box([2.4, 0.9, 2.4], [x, 12.9, 12.3], GOLD), box([2.8, 0.5, 2.8], [x, 13.6, 12.3], GOLD2)]
    # fat blue banners, 20% bigger
    for s in (-1, 1):
        x = 13.2 * s
        out += [box([5.6, 0.7, 0.8], [x, 19.2, 8.9], WOOD, "Wood"), box([4.8, 12.2, 0.4], [x, 13.0, 8.9], BLUE), box([4.8, 0.6, 0.5], [x, 18.6, 8.9], GOLD)]
        out += [box([1.3, 1.2, 0.45], [x - 1.4, 7.4, 8.9], BLUE2), box([1.3, 1.2, 0.45], [x + 1.4, 7.4, 8.9], BLUE2)]
        out += [box([2.6, 2.3, 0.2], [x, 14.4, 9.2], WHITE), box([1.4, 1.0, 0.2], [x, 12.7, 9.2], WHITE), box([0.6, 1.1, 0.2], [x - 0.95, 16.1, 9.2], WHITE), box([0.6, 1.1, 0.2], [x + 0.95, 16.1, 9.2], WHITE),
                box([0.6, 0.65, 0.3], [x - 0.6, 14.3, 9.2], BLUE2), box([0.6, 0.65, 0.3], [x + 0.6, 14.3, 9.2], BLUE2)]
    # two low roof tiers with an orange rail along the edge
    out += [box([39, 1.2, 18.4], [0, 21.9, 0], T1, collide=True), box([39.4, 0.4, 0.8], [0, 22.5, 9.4], GOLD), box([31, 1.2, 15], [0, 23.1, 0], T2, collide=True), box([31.4, 0.4, 0.8], [0, 23.7, 7.6], GOLD)]
    out += [box([39, 0.4, 0.5], [0, 23.0, 9.2], ORG)] + [box([0.6, 1.0, 0.6], [x, 22.5, 9.2], ORG) for x in (-19, -12.7, -6.3, 6.3, 12.7, 19)]
    # big white dome with lavender shading, a large glowing cyan round window, a halo ring and a spire
    r, zc, y0 = 10.5, -1.5, 23.7
    for k, ((a0, a1), col) in enumerate(zip(((0, 30), (30, 55), (55, 76)), (ST2, ST1, ST2))):
        ra, rb = r * math.cos(math.radians(a0)), r * math.cos(math.radians(a1))
        h = r * (math.sin(math.radians(a1)) - math.sin(math.radians(a0)))
        mid = (ra + rb) / 2
        for s in range(10):
            yaw = 36.0 * s
            t = math.radians(yaw)
            c = ST3 if k == 0 and s % 2 else (col if (s + k) % 2 == 0 else ST1)
            out.append(box([max(1.2, ra - rb + 1.0), h * 1.06, 2 * mid * math.tan(math.pi / 10) * 1.08], [mid * math.cos(t), y0 + r * math.sin(math.radians(a0)) + h / 2, zc - mid * math.sin(t)], c, yaw=yaw))
    out += [box([16, 5, 16], [0, y0 + 2.5, zc], ST1), box([12, 3, 12], [0, y0 + 6.3, zc], ST1), box([7.6, 2.4, 7.6], [0, y0 + 8.9, zc], ST1)]
    out += [box([6.4, 1.6, 6.4], [0, y0 + r * math.sin(math.radians(76)) + 0.4, zc], ST1), box([13.0, 0.5, 13.0], [0, y0 - 0.1, zc], GOLD2)]
    out += [box([6.6, 6.6, 0.8], [0, 29.2, zc + 8.9], GOLD), box([5.4, 5.4, 0.9], [0, 29.2, zc + 9.0], CYAN, neon=True), box([0.7, 4.6, 1.0], [0, 29.2, zc + 9.1], WHITE, neon=True), box([4.6, 0.7, 1.0], [0, 29.2, zc + 9.1], WHITE, neon=True)]
    out += [box([0.8, 8.0, 0.8], [0, 38.0, zc], GOLD2), box([1.6, 1.6, 1.6], [0, 42.4, zc], GOLD, neon=True)]
    for s in range(12):
        t = math.radians(30 * s)
        out.append(box([1.0, 0.9, 7.2], [13.6 * math.cos(t), 37.0, zc - 13.6 * math.sin(t)], (GOLD, GOLD2)[s % 2], yaw=30.0 * s))
    return out


RECIPES = {"HavenHub": {"boxes": hub(), "light": {"color": "7FE8F5", "range": 26, "brightness": 1.2, "at": [0, 6, 14]}}}

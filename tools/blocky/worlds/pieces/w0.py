"""Starhaven's set pieces, after media/redesign-2026-12/design/concepts/preferred/00_Starhaven.jpg: the ship hangar's vault, the main hub, glass
habitat domes, the trophy star, garden beds, blossom trees, lamps, banners and the pavilion. Cream stone, warm wood, gold and blue."""
import math
import re

from shape import arc, blade, box, turn

CREAM, CREAM2, CREAM3 = "EFD3A2", "D8B580", "B39268"
GOLD, GOLD2, BLUE, BLUE2 = "F5B83A", "D9952A", "3D6FD6", "2C4FA6"
GLASS, CYAN, VIOLET = "7FA0F2", "5FE3F5", "A06BE8"
WOOD, WOOD2, G1, G2, G3 = "A56B3C", "774A2A", "4B7A30", "76A03A", "A9C44E"
PINK, PINK2, WHITE = "F48FC0", "FFB9DA", "FFF6EA"
LAMP = "FFD98A"
ST1, ST2, ST3 = "E4DDD8", "CFC8CE", "B9B2C2"


def hangar():
    """A squat deep barrel vault over the trophy row (three pads 14 studs apart on X): a stepped cream rim with a continuous gold band and keystone, dark blue-grey stone inside with rib rings and a violet floor glow, and a long gold ship on a raised stone pad."""
    out, cy = [], -4
    inner, outer = ("4A4F6E", "434868", "4F5478"), ("E6D3AC", "D6C19A", "C4AE86")
    for z in (-17.5, -10.5, -3.5, 3.5):
        out += arc(23.7, (0, cy, z), 8, 172, 13, [5.4, 1.9, 7.2], list(inner)) + arc(25.4, (0, cy, z), 8, 172, 13, [6.0, 1.4, 7.2], list(outer))
    out += arc(24.8, (0, cy, 8.3), 8, 172, 15, [5.8, 3.2, 2.4], list(outer)) + arc(24.2, (0, cy, 6.3), 8, 172, 15, [5.6, 2.2, 2.0], [outer[1], outer[2]])
    out += arc(22.6, (0, cy, 8.5), 8, 172, 19, [3.9, 1.2, 2.8], [GOLD, GOLD2])
    out += [box([3.8, 4.2, 3.2], [0, cy + 24.8, 8.4], GOLD), box([2, 1.6, 3.5], [0, cy + 25.6, 8.4], LAMP, neon=True), box([5.6, 1, 3.6], [0, cy + 27.2, 8.4], GOLD2)]
    for z in (-14.5, -7, 0.5):  # rib rings inside
        out += arc(22.2, (0, cy, z), 8, 172, 13, [4.6, 0.9, 1.0], ["6D74A8", "5F6598"])
    for x in (-21, -15, -9, -3, 3, 9, 15, 21):
        h = (23.4 ** 2 - x * x) ** 0.5 - 4
        out.append(box([6.2, h, 1], [x, h / 2, -21.4], ("3F4466", "474C70")[int(abs(x) / 6) % 2], collide=True))
    for x in (-12, 0, 12):
        out += [box([6, 0.6, 0.5], [x, 11, -20.7], CYAN, neon=True), box([4.4, 5.5, 0.4], [x, 5.5, -20.7], "5C6292")]
    for x in (-20.4, 20.4):
        out += [box([1.2, 0.2, 26], [x, 0.3, -8], "9A7BFF", neon=True), box([0.6, 3, 0.6], [x * 0.93, 1.5, 7.6], LAMP, neon=True)]
    out.append(box([16, 0.2, 24.6], [0, 0.25, -12], "8E6CF0", neon=True))  # the raised stone pad's violet glow
    out += [box([14.4, 1.6, 22], [0, 0.8, -12], "8B87A0"), box([13, 0.5, 20.6], [0, 1.85, -12], "A39EB8")]
    out += [box([7.6, 2.2, 17.6], [0, 3.2, -12], "E8B830"), box([7.8, 0.5, 17.8], [0, 2.3, -12], "F5D460"), box([6.4, 1.3, 7.4], [0, 4.9, -13.2], WHITE), box([6.2, 0.3, 2.4], [0, 5.65, -9.6], "F2F2F8"), box([6.2, 0.3, 2.4], [0, 5.65, -17], "F2F2F8"),
            box([5.2, 1.2, 3.4], [0, 4.7, -6.4], "9FD0F5"), box([0.3, 0.9, 6], [3.9, 4.6, -13.2], "1E3A8A"), box([0.3, 0.9, 6], [-3.9, 4.6, -13.2], "1E3A8A"), box([6.6, 1.2, 1.2], [0, 2.9, -3.0], "F5D460"),
            box([1.4, 0.9, 0.5], [-2.4, 3.4, -2.8], LAMP, neon=True), box([1.4, 0.9, 0.5], [2.4, 3.4, -2.8], LAMP, neon=True)]
    out += [box([1.1, 2.4, 2.8], [x, 2.7, z], "2E2A3C") for x in (-4.3, 4.3) for z in (-18, -7.5)]
    return out


def dome(r, y, colours, glass=None, steps=4, sides=8):
    """A stepped faceted dome: rings of `sides` blocks leaning in, each ring narrower."""
    out = []
    for k in range(steps):
        a0, a1 = math.pi / 2 * k / steps, math.pi / 2 * (k + 1) / steps
        ra, rb = r * math.cos(a0), r * math.cos(a1)
        h = r * (math.sin(a1) - math.sin(a0))
        mid = (ra + rb) / 2
        if k == steps - 1:
            out.append(box([ra * 1.5, h, ra * 1.5], [0, y + r * math.sin(a0) + h / 2, 0], colours[k % len(colours)]))
            break
        for s in range(sides):
            yaw = 360 / sides * s
            t = math.radians(yaw)
            lit = glass and k < 3 and s % 2 == 0
            out.append(box([max(0.9, ra - rb + 1.0), h * 1.08, 2 * mid * math.tan(math.pi / sides) * 1.04], [mid * math.cos(t), y + r * math.sin(a0) + h / 2, -mid * math.sin(t)],
                           glass if lit else colours[(k + s) % len(colours)], yaw=float(yaw)))
    return out


def emblem(y, z, c=WHITE):
    return [box([0.9, 0.8, 0.1], [0, y, z], c), box([0.5, 0.35, 0.1], [0, y - 0.55, z], c), box([0.25, 0.5, 0.1], [-0.5, y + 0.5, z], c), box([0.25, 0.5, 0.1], [0.5, y + 0.5, z], c),
            box([0.2, 0.25, 0.14], [-0.22, y, z], BLUE2), box([0.2, 0.25, 0.14], [0.22, y, z], BLUE2)]


def banner():
    return [box([0.4, 6.4, 0.4], [0, 3.2, -0.2], WOOD2, "Wood", collide=True), box([2.6, 0.35, 0.35], [0, 6, 0], WOOD, "Wood"), box([2.0, 3.2, 0.2], [0, 4.2, 0.1], BLUE),
            box([0.7, 0.6, 0.2], [-0.6, 2.4, 0.1], BLUE2), box([0.7, 0.6, 0.2], [0.6, 2.4, 0.1], BLUE2), box([2.0, 0.2, 0.24], [0, 5.7, 0.1], GOLD), box([0.6, 0.5, 0.6], [0, 6.5, -0.2], GOLD)] + emblem(4.4, 0.25)


def banner_tall():
    """A tall plaza banner on a timber post with a gold crossbar and a lantern at the foot."""
    return [box([0.5, 15, 0.5], [0, 7.5, -0.2], WOOD2, "Wood", collide=True), box([4.2, 0.45, 0.45], [0, 14.4, 0], WOOD, "Wood"), box([3.4, 9.4, 0.25], [0, 9.4, 0.1], BLUE), box([3.4, 0.3, 0.3], [0, 13.9, 0.1], GOLD), box([1.1, 1, 0.3], [-0.8, 4.2, 0.1], BLUE2), box([1.1, 1, 0.3], [0.8, 4.2, 0.1], BLUE2),
            box([1.2, 0.4, 1.2], [0, 0.2, 0], CREAM3)] + [dict(b, at=[b["at"][0] * 2, b["at"][1], b["at"][2]], size=[v * 2 for v in b["size"]]) for b in emblem(9.4, 0.3)]


def hub():
    """The main hub, wide and low: a tan-cream stone hall on a stepped base, dark timber columns, gold trim, an arched gold-framed door with a cyan glow, a wooden pergola along the roofline, banners and lanterns, and a round stone dome with a cyan oculus, a thin gold halo and a spire."""
    T1, T2, T3 = "EAD7AE", "D9C294", "C2A878"
    out = [box([42, 2.4, 20], [0, 1.2, 0], T3, collide=True), box([40, 6.4, 13], [0, 5.6, -2], T1, collide=True), box([41, 0.8, 14], [0, 9.8, -2], T2, collide=True), box([40.4, 0.6, 13.4], [0, 9.1, -2], GOLD2), box([42, 0.5, 15], [0, 10.4, -2], T1)]
    for y in (4.0, 6.0, 8.0):
        out.append(box([40.4, 0.4, 13.4], [0, y, -2], T2))
    out += [box([12, 0.48 * i, 1.3], [0, 0.24 * i, 10 + 1.3 * (5 - i) + 0.65], (T1, T2)[i % 2], collide=True) for i in range(1, 6)]
    out += [box([7, 4.4, 0.5], [0, 4.6, 4.8], GOLD), box([4.6, 4.4, 0.5], [0, 4.6, 5.1], CYAN, neon=True)] + arc(3.3, (0, 6.8, 4.8), 0, 180, 9, [1.4, 1.2, 0.6], [GOLD, GOLD2]) + arc(2.3, (0, 6.8, 5.1), 0, 180, 7, [1.2, 1.0, 0.5], [CYAN], neon=True)
    for x in (-5.6, 5.6, -10.5, 10.5, -15, 15, -19, 19):
        out.append(box([1.2, 6.4, 1.2], [x, 5.6, 5.2], "5A3A22", "Wood", collide=True))
    for x in (-15.5, 15.5):
        out += [box([2.4, 3.2, 0.4], [x * 0.78, 5.8, 4.8], CYAN, neon=True), box([4.8, 0.6, 1.4], [x, 8.9, 5.2], WOOD, "Wood")]
    for s in (-1, 1):
        out += [box([1.1, 1.5, 1.1], [6.7 * s, 5.2, 6.0], LAMP, neon=True), box([1.4, 0.35, 1.4], [6.7 * s, 6.1, 6.0], GOLD2), box([1.1, 1.5, 1.1], [19.5 * s, 11.2, 5.8], LAMP, neon=True), box([1.4, 0.35, 1.4], [19.5 * s, 12.1, 5.8], GOLD2)]
        out += [box([3.2, 6, 0.3], [11.8 * s, 5.8, 5.0], BLUE), box([3.6, 0.4, 0.5], [11.8 * s, 8.9, 5.0], GOLD), box([0.9, 0.8, 0.35], [11.2 * s, 3.4, 5.0], BLUE2), box([0.9, 0.8, 0.35], [12.4 * s, 3.4, 5.0], BLUE2)]
        out += turn(emblem(6.6, 0.0), at=(11.8 * s, 0, 5.3))
    for x in (-19, -14.25, -9.5, 9.5, 14.25, 19):  # the pergola along the roofline
        out += [box([0.6, 2.4, 0.6], [x, 11.9, 5.0], WOOD2, "Wood"), box([0.5, 0.4, 13.6], [x, 13.2, -1.6], WOOD, "Wood")]
    out += [box([14, 0.5, 0.6], [14.4, 13.2, 5.0], WOOD, "Wood"), box([14, 0.5, 0.6], [-14.4, 13.2, 5.0], WOOD, "Wood")]
    out += turn(dome(6.2, 10.7, [T1, T2], None), at=(0, 0, -2)) + [box([3.4, 3.4, 0.6], [0, 13.0, 3.6], GOLD), box([2.2, 2.2, 0.7], [0, 13.0, 3.8], CYAN, neon=True), box([0.6, 5.4, 0.6], [0, 19.2, -2], GOLD2), box([1.1, 1.1, 1.1], [0, 22.2, -2], GOLD, neon=True)]
    for s in range(14):
        t = math.radians(360 / 14 * s)
        out.append(box([0.6, 0.5, 1.6], [3.4 * math.cos(t), 18.6, -2 - 3.4 * math.sin(t)], GOLD, yaw=360 / 14 * s))
    return out


def habitat():
    """A habitat dome: a mossy rock base, a gold ring, a clean stepped hemisphere of cream-white stone ribs and bands holding blue glass that glows, a gold cap, a wood door in a gold arch, flower clusters at its foot."""
    out = [box([22, 5, 22], [0, -1.1, 0], "8E889A", collide=True), box([18, 3.4, 24], [0, -0.3, 0], "A39DAE", collide=True), box([21, 0.5, 21], [0, 1.15, 0], "6FA03C"), box([16, 0.5, 23.2], [0, 1.15, 0], "8CB84A"), box([4, 3, 0.7], [-10.8, 0, 4], "5E9030"), box([3, 3.6, 0.7], [10.8, -0.4, -3], "5E9030"), box([0.7, 3, 4], [-4, -0.2, 11.8], "5E9030")]
    rows = ((1.4, 4.8, 9.4, 9.0), (4.8, 8.0, 9.0, 7.2), (8.0, 10.8, 7.2, 4.8), (10.8, 13.0, 4.8, 2.0))
    for ri, (y0, y1, ra, rb) in enumerate(rows):
        mid, h = (ra + rb) / 2, y1 - y0
        w = 2 * mid * math.tan(math.pi / 8)
        for s in range(8):
            a = 45.0 * s
            t, c = math.radians(a), math.radians(a + 22.5)
            if s != 6 or y0 > 5:
                lit = (s + ri) % 3 == 0
                out.append(box([0.8, h, w], [mid * math.cos(t), (y0 + y1) / 2, -mid * math.sin(t)], "6FE3F5" if lit else ("86B0F0", "7AA6EC")[s % 2], yaw=a, neon=lit))
            m = mid / math.cos(math.pi / 8)
            out.append(box([1.3, h + 0.3, 1.0], [m * math.cos(c), (y0 + y1) / 2, -m * math.sin(c)], ST1, yaw=a + 22.5))
        rb_ = rb * 1.03 / math.cos(math.pi / 8)
        for s in range(8):
            a = 45.0 * s
            t = math.radians(a)
            if not (s == 6 and y1 < 8):
                out.append(box([1.0, 0.7, 2 * rb_ * math.tan(math.pi / 8) * 1.02], [rb_ * math.cos(t), y1, -rb_ * math.sin(t)], ST2, yaw=a))
    for s in range(8):
        a = 45.0 * s
        t = math.radians(a)
        if s != 6:
            out.append(box([1.3, 0.9, 7.4], [9.5 * math.cos(t), 1.8, -9.5 * math.sin(t)], GOLD, yaw=a))
    out += [box([4.4, 1.0, 4.4], [0, 13.5, 0], GOLD), box([2, 1.2, 2], [0, 14.5, 0], LAMP, neon=True), box([1, 1, 1], [0, 15.4, 0], GOLD2)]
    out += [box([5.4, 5.6, 0.5], [0, 4.4, 9.3], GOLD), box([3.8, 4.6, 0.6], [0, 3.9, 9.5], WOOD2, "WoodPlanks"), box([0.8, 0.8, 0.3], [1.2, 4, 9.9], LAMP, neon=True), box([6.2, 2.4, 1.4], [0, 8.0, 8.4], ST2)]
    out += arc(2.5, (0, 5.8, 9.5), 0, 180, 5, [1.1, 1.0, 0.7], [GOLD, GOLD2])
    for x, z, c in ((-11.5, 9, VIOLET), (11.5, 7, PINK), (-11, -8, CYAN), (11, -9, "FFD84A"), (-6, 13, PINK), (6.5, 13, "C08BFF")):
        out += [box([3.2, 1.3, 2.6], [x, 1.9, z], G2), box([1.8, 0.8, 1.6], [x + 0.5, 2.7, z], G3), box([0.9, 0.9, 0.9], [x - 0.9, 3.0, z], c, neon=True), box([0.7, 0.7, 0.7], [x + 0.8, 3.5, z + 0.3], "FFFFFF"), box([0.8, 0.8, 0.8], [x + 0.2, 3.1, z - 0.8], PINK2)]
    return out


def tilted_ring(r, tilt, yaw, centre, n, size, colour, **kw):
    """A ring of cubes in a plane tipped by `tilt` degrees and turned by `yaw`: stepped like everything else."""
    out = []
    tl, yw = math.radians(tilt), math.radians(yaw)
    for k in range(n):
        t = 2 * math.pi * k / n
        x, y, z = r * math.cos(t), r * math.sin(t) * math.cos(tl), r * math.sin(t) * math.sin(tl)
        out.append(box([size] * 3, [centre[0] + x * math.cos(yw) + z * math.sin(yw), centre[1] + y, centre[2] - x * math.sin(yw) + z * math.cos(yw)], colour, **kw))
    return out


def trophy():
    """The trophy plaza's star: three round stepped tiers of dark stone and wood with a glowing yellow band, a chunky gold star and three tilted gold orbit rings held tight about it."""
    dk, dk2, wd = "6B5E57", "5A4C46", "8A5A32"
    out = []
    for w, y, h, c1, c2, col in ((12.4, 0.5, 1.0, dk, dk2, True), (10.4, 1.3, 0.5, wd, wd, False), (8.8, 2.0, 1.1, dk2, dk, True), (6.4, 3.7, 1.2, dk, dk2, True)):
        out += [box([w, h, w], [0, y, 0], c1, "Wood" if c1 == wd else "SmoothPlastic", collide=col), box([w, h, w], [0, y, 0], c2, "Wood" if c2 == wd else "SmoothPlastic", yaw=45.0)]
    out += [box([7.6, 0.45, 7.6], [0, 2.8, 0], LAMP, neon=True), box([7.6, 0.45, 7.6], [0, 2.8, 0], "FFC820", neon=True, yaw=45.0), box([3.2, 1.6, 3.2], [0, 4.9, 0], "FFC820", neon=True), box([2.4, 1.6, 2.4], [0, 6.2, 0], GOLD2)]
    star = (".....#.....", "....###....", "....###....", "###########", ".#########.", "...#####...", "..#######..", "..###.###..", ".##.....##.")
    c = 0.62
    for grow, z, cols in ((0.24, 0.9, ("B87412", "B87412")), (0.0, 1.6, ("FFC820", "FFD23A"))):
        for r, row in enumerate(star):
            for run in re.finditer("#+", row):
                n = run.end() - run.start()
                out.append(box([n * c + grow, c + grow, z], [(run.start() + n / 2 - 5.5) * c, 9.2 + (4 - r) * c, 0], cols[r % 2]))
    out += tilted_ring(4.5, 62, 0, (0, 9.2, 0), 22, 0.75, "E0A020") + tilted_ring(4.9, 62, 120, (0, 9.2, 0), 22, 0.75, "FFC820") + tilted_ring(5.3, 62, 240, (0, 9.2, 0), 24, 0.75, "C98A22")
    return out


def clouds(rows, colours, cut=0.62):
    """Foliage in stepped cells: each clump is a core, a narrower crown, a lighter cap and lobes on its four sides."""
    out = []
    dark, mid, light = colours
    for x, y, z, w, h in rows:
        out += [box([w, h, w * cut], [x, y, z], mid), box([w * cut, h * 0.96, w], [x, y - 0.06, z], dark), box([w * 0.66, h * 0.5, w * 0.66], [x + 0.2, y + h * 0.62, z - 0.1], light),
                box([w * 0.34, h * 0.5, w * 0.34], [x + w * 0.42, y + h * 0.36, z + w * 0.3], light), box([w * 0.36, h * 0.5, w * 0.36], [x - w * 0.4, y - h * 0.3, z + w * 0.36], dark)]
    return out


def blossom():
    """The cultivated blossom tree: a bent forked trunk and many stepped clumps of petals, with petals fallen round it."""
    out = [box([2.6, 1.2, 2.6], [0, 0.5, 0], WOOD2, "Wood", collide=True), box([1.8, 4, 1.8], [0, 2.6, 0], WOOD2, "Wood", collide=True), box([1.5, 3.4, 1.5], [0.6, 6, 0.2], WOOD2, "Wood", collide=True, roll=350.0),
           box([4.4, 0.9, 0.9], [2.6, 7, 0.4], WOOD2, "Wood", roll=28.0), box([4, 0.9, 0.9], [-1.6, 7, 0.2], WOOD2, "Wood", roll=325.0), box([0.9, 0.9, 4], [0.2, 7.4, -1.8], WOOD2, "Wood")]
    out += clouds(((0.6, 10.4, 0, 6, 2.8), (4.8, 9, 1.2, 4.6, 2.2), (-3.8, 9.2, 0.4, 4.6, 2.2), (0.2, 9, -4, 4.4, 2), (1, 8.8, 4, 4.2, 1.9), (2.8, 12, -1.4, 3.6, 1.8), (-1.4, 12.4, 1, 3.4, 1.7)), ("E56FAA", PINK, PINK2))
    for x, z in ((3, 3), (-2.6, 2), (1, -3.4), (-3, -2.6), (4.4, -1)):
        out.append(box([0.7, 0.12, 0.7], [x, 0.1, z], PINK2))
    return out


def garden_tree():
    return [box([1.6, 5.4, 1.6], [0, 2.7, 0], WOOD2, "Wood", collide=True), box([3, 0.8, 0.8], [1.2, 5, 0.2], WOOD2, "Wood", roll=26.0)] + \
        clouds(((0, 7, 0, 5.6, 2.4), (2.8, 6.4, 1.6, 3.6, 1.8), (-2.6, 6.8, -1.2, 3.6, 1.8), (0.4, 9.4, -0.2, 4, 2)), (G1, G2, G3))


def lamp():
    return [box([1.4, 0.6, 1.4], [0, 0.3, 0], CREAM3), box([0.6, 6.4, 0.6], [0, 3.2, 0], WOOD2, "Wood", collide=True), box([2.2, 0.5, 0.5], [0.7, 6.4, 0], WOOD, "Wood"),
            box([1.1, 1.4, 1.1], [1.4, 5.2, 0], LAMP, neon=True), box([1.4, 0.35, 1.4], [1.4, 6, 0], GOLD2), box([1.3, 0.25, 1.3], [1.4, 4.4, 0], GOLD2)]


def bed(c1, c2, c3):
    """A planter of collectible flowers: wood sides, earth, three tall blooms and low ones between."""
    out = [box([6, 1.2, 3], [0, 0.6, 0], WOOD, "WoodPlanks", collide=True), box([6.4, 0.35, 3.4], [0, 1.2, 0], WOOD2, "Wood"), box([5.4, 0.3, 2.4], [0, 1.4, 0], "5A3A26")]
    for k, (x, z, h) in enumerate(((-2, 0.3, 2.4), (0, -0.4, 3.2), (2, 0.2, 2.6))):
        c = (c1, c2, c3)[k]
        out += [box([0.25, h, 0.25], [x, 1.4 + h / 2, z], G1), box([1.3, 0.8, 1.3], [x, 1.6 + h, z], c), box([0.6, 1.3, 0.6], [x, 1.8 + h, z], c, neon=k == 1)]
    for x, z in ((-1.1, -0.6), (1, 0.7), (-2.4, -0.7), (2.5, -0.7)):
        out += [box([0.9, 0.7, 0.9], [x, 1.8, z], G2), box([0.4, 0.4, 0.4], [x, 2.3, z], WHITE)]
    return out


def border(cols, crystal):
    """A flower border along a path: two low clumps of leaves thick with blooms and one small crystal. Nothing collides, so it never stops a walk."""
    out = [box([4.4, 1.0, 1.8], [0, 0.5, 0], G1), box([3.0, 0.8, 2.3], [0.5, 0.9, -0.1], G2), box([1.7, 1.5, 1.5], [-1.5, 0.75, -0.2], G2)]
    for k, (x, z, h) in enumerate(((-1.9, 0.5, 1.9), (-1.1, -0.4, 2.6), (-0.2, 0.6, 1.8), (0.6, -0.3, 2.4), (1.3, 0.6, 1.7), (1.9, -0.4, 2.1))):
        out += [box([0.8, 0.5, 0.8], [x, h, z], cols[k % len(cols)]), box([0.35, 0.65, 0.35], [x, h, z], (WHITE, "FFE27A")[k % 2])]
    return out + [box([0.2, 1.4, 0.2], [-1.1, 1.6, -0.4], G1), box([0.5, 2.2, 0.5], [2.5, 1.1, 0.2], crystal, neon=True, roll=-12.0), box([0.4, 1.4, 0.4], [2.9, 0.7, 0.5], crystal, neon=True, roll=-24.0)]


def crystal_flower(c, d):
    out = [box([1.8, 0.8, 1.8], [0, 0.4, 0], G1)]
    for yaw in (0, 90, 180, 270):
        out += blade(yaw + 20, (0, 0.6, 0), [(1.5, 0.7, 66), (1.2, 0.9, 40)], [d, c], 0.6)
    return out + [box([0.8, 2.8, 0.8], [0, 2, 0], c, neon=True)]


def pavilion():
    out = [box([11, 1, 9], [0, 0.5, 0], CREAM3, collide=True), box([7, 1.6, 1.6], [0, 1.8, -2.6], WOOD, "WoodPlanks", collide=True), box([2.6, 1.2, 2], [0, 1.6, 1], WOOD2, "Wood", collide=True)]
    for x in (-4.4, 4.4):
        for z in (-3.4, 3.4):
            out += [box([1.3, 6.4, 1.3], [x, 4, z], CREAM, collide=True), box([1.6, 0.8, 1.6], [x, 1.4, z], GOLD2)]
    return out + [box([12, 1.2, 10], [0, 7.8, 0], CREAM), box([9, 1.2, 7.4], [0, 9, 0], CREAM2), box([5.6, 1.2, 4.6], [0, 10.2, 0], CREAM), box([3, 1, 2.4], [0, 11.3, 0], GOLD), box([1, 1.2, 1], [0, 6.4, 0], LAMP, neon=True)]


def bench():
    return [box([5, 0.4, 1.6], [0, 1.5, 0], WOOD, "WoodPlanks", collide=True), box([5, 1.4, 0.35], [0, 2.7, -0.8], WOOD, "WoodPlanks"), box([0.5, 1.5, 1.4], [-2, 0.75, 0], WOOD2, "Wood", collide=True), box([0.5, 1.5, 1.4], [2, 0.75, 0], WOOD2, "Wood", collide=True)]


def hedge():
    return [box([6, 2.2, 1.8], [0, 1.1, 0], G1, collide=True), box([5.2, 0.6, 1.4], [0, 2.4, 0], G2), box([0.5, 0.5, 0.3], [-1.8, 1.4, 0.95], PINK2), box([0.5, 0.5, 0.3], [0.4, 0.9, 0.95], WHITE), box([0.5, 0.5, 0.3], [2, 1.6, 0.95], PINK)]


def fringe(c1, c2):
    """Leaves and blooms that spill over a terrace's edge, hanging down the stone: what the board grows on every retaining wall."""
    return [box([4.6, 0.8, 1.6], [0, 0.2, -0.2], G2), box([2.2, 2.0, 0.6], [-1, -0.8, 0.5], G1), box([1.2, 3.0, 0.5], [1.2, -1.3, 0.45], G2), box([0.8, 1.2, 0.6], [2.0, -0.4, 0.5], G3),
            box([0.8, 0.6, 0.8], [-1.6, 0.8, -0.1], c1), box([0.8, 0.6, 0.8], [0.2, 0.9, -0.4], c2), box([0.8, 0.6, 0.8], [1.7, 0.7, 0.1], c1)]


def kiosk():
    """The gift wheel's stall (stands at data/Home Kiosk, over the server's plain block): a wood counter, a striped roof, a prize wheel."""
    out = [box([6.4, 0.6, 5], [0, 0.3, 0], CREAM3, collide=True), box([5.6, 2.4, 2], [0, 1.8, 0.8], WOOD, "WoodPlanks", collide=True), box([6, 0.4, 2.6], [0, 3.1, 0.8], CREAM), box([0.5, 7, 0.5], [-2.7, 3.8, -1.4], WOOD2, "Wood", collide=True), box([0.5, 7, 0.5], [2.7, 3.8, -1.4], WOOD2, "Wood", collide=True)]
    for k in range(6):
        out.append(box([1.15, 0.5, 4.6], [-2.9 + 1.16 * k, 7.4, 0], (GOLD, CREAM)[k % 2]))
        out.append(box([1.15, 0.8, 0.4], [-2.9 + 1.16 * k, 6.9, 2.3], (GOLD, CREAM)[k % 2]))
    for k in range(12):
        t = math.radians(30 * k)
        out.append(box([1.1, 0.95, 0.4], [1.5 * math.cos(t), 5 + 1.5 * math.sin(t), -0.6], (GOLD, VIOLET, CYAN, PINK)[k % 4], roll=30.0 * k))
    return out + [box([1.2, 1.2, 0.7], [0, 5, -0.5], WHITE), box([0.5, 0.9, 0.5], [0, 6.9, -0.4], "E5484D"), box([1.6, 1.2, 1.2], [0, 8.3, 0], LAMP, neon=True)]


def mailbox():
    return [box([1.8, 0.5, 1.8], [0, 0.25, 0], CREAM3), box([0.7, 3, 0.7], [0, 1.8, 0], WOOD2, "Wood", collide=True), box([2.2, 1.8, 3.2], [0, 4, 0], BLUE, collide=True), box([1.6, 0.5, 3.2], [0, 5.1, 0], BLUE), box([2.4, 0.4, 0.5], [0, 4.6, 1.5], GOLD), box([1.4, 1, 0.3], [0, 4, 1.7], WOOD2),
            box([1, 0.7, 0.3], [0, 4, 1.8], WHITE), box([0.3, 1.6, 0.4], [1.25, 5, -0.4], GOLD2), box([0.3, 0.7, 1], [1.25, 5.6, -0.1], "E5484D")] + [box([0.1, 0.9, 0.9], [-1.15, 4, 0], WHITE)]


def visitor_book():
    return [box([2.2, 0.6, 2], [0, 0.3, 0], WOOD2, "Wood", collide=True), box([1, 2.2, 1], [0, 1.6, 0], WOOD, "Wood", collide=True), box([0.8, 0.5, 0.3], [0, 1.8, 0.6], LAMP, neon=True), box([4, 0.4, 2.6], [0, 2.9, 0], WOOD, "WoodPlanks"),
            box([1.8, 0.3, 2.2], [-0.95, 3.25, 0], WHITE, roll=352.0), box([1.8, 0.3, 2.2], [0.95, 3.25, 0], WHITE, roll=8.0), box([1.2, 0.1, 1.5], [-0.95, 3.45, 0], "E3D3B4", roll=352.0), box([1.2, 0.1, 1.5], [0.95, 3.45, 0], "E3D3B4", roll=8.0)]


def upgrade_station():
    return [box([3.6, 0.8, 3], [0, 0.4, 0], CREAM3, collide=True), box([2.8, 3, 2.2], [0, 2.2, 0], CREAM, collide=True), box([3.2, 0.5, 2.6], [0, 3.9, 0], GOLD), box([3, 2.8, 1.8], [0, 5.5, -0.2], CREAM2), box([2.3, 2, 0.3], [0, 5.5, 0.8], "1E3A8A"), box([1.2, 1, 0.2], [0, 5.5, 1], CYAN, neon=True),
            box([3.4, 0.6, 2.2], [0, 7.2, -0.2], GOLD2), box([1, 0.8, 1], [0, 7.9, -0.2], CYAN, neon=True), box([1.6, 0.5, 0.3], [0, 2.4, 1.2], CYAN, neon=True)]


KINDS = {
    "havenGrass": {"top": "HavenGrass", "side": "HavenGrassSide", "body": "EclipseStone", "color": "A9C23A", "sideColor": "9A8A3A", "bodyColor": "B4A096", "material": "Grass", "spawn": False},
    "havenGrassB": {"top": "HavenGrass", "side": "HavenGrassSide", "body": "EclipseStone", "color": "C6D84A", "sideColor": "9A8A3A", "bodyColor": "B4A096", "material": "Grass", "spawn": False},
    "havenGrassC": {"top": "HavenGrass", "side": "HavenGrassSide", "body": "EclipseStone", "color": "8FB432", "sideColor": "8A7C34", "bodyColor": "B4A096", "material": "Grass", "spawn": False},
    "havenStone": {"top": "EmberStone", "side": "EclipseStone", "body": "EclipseStone", "color": "D8C3A0", "sideColor": "CDBFA6", "bodyColor": "B4A096", "material": "Limestone", "spawn": False},
    "havenPlaza": {"top": "EmberStone", "side": "EclipseStone", "body": "EclipseStone", "color": "CFAE94", "sideColor": "CDBFA6", "bodyColor": "B4A096", "material": "Limestone", "spawn": False},
    "havenGold": {"top": "EmberStone", "side": "EclipseStone", "body": "EclipseStone", "color": "F2C14A", "sideColor": "CDBFA6", "bodyColor": "B4A096", "material": "Limestone", "spawn": False},
    "havenBed": {"top": "Sand", "side": "EclipseStone", "body": "EclipseStone", "color": "D9C8A0", "sideColor": "B9AFC4", "bodyColor": "B4A096", "material": "Sand", "spawn": False},
}
RECIPES = {
    "HavenHangar": {"boxes": hangar()},
    "HavenHub": {"boxes": hub(), "light": {"color": "7FE8F5", "range": 26, "brightness": 1.2, "at": [0, 6, 10]}},
    "HavenHabitat": {"boxes": habitat(), "light": {"color": "BFD8FF", "range": 18, "brightness": 1, "at": [0, 5, 0]}},
    "HavenTrophy": {"boxes": trophy(), "light": {"color": "FFE08A", "range": 24, "brightness": 1.3, "at": [0, 10, 3]}},
    "HavenBlossom": {"boxes": blossom()},
    "HavenTree": {"boxes": garden_tree()},
    "HavenLamp": {"boxes": lamp(), "light": {"color": LAMP, "range": 16, "brightness": 1, "at": [1.4, 5.2, 0]}},
    "HavenBedA": {"boxes": bed(VIOLET, CYAN, PINK)},
    "HavenBedB": {"boxes": bed(PINK, GOLD, "7FA8F5")},
    "HavenBloomCyan": {"boxes": crystal_flower(CYAN, "3FA8D8")},
    "HavenBloomViolet": {"boxes": crystal_flower("C08BFF", VIOLET)},
    "HavenBorderA": {"boxes": border([PINK, VIOLET, WHITE], CYAN)},
    "HavenBorderB": {"boxes": border([VIOLET, GOLD, PINK2], "C08BFF")},
    "HavenPavilion": {"boxes": pavilion(), "light": {"color": LAMP, "range": 14, "brightness": 1, "at": [0, 6, 0]}},
    "HavenBench": {"boxes": bench()},
    "HavenFringe": {"boxes": fringe(PINK, VIOLET)},
    "HavenHedge": {"boxes": hedge()},
    "HavenBanner": {"boxes": banner()},
    "HavenBannerTall": {"boxes": banner_tall()},
    "HavenKiosk": {"boxes": kiosk()},
    "HavenMailbox": {"boxes": mailbox()},
    "HavenBook": {"boxes": visitor_book()},
    "HavenUpgrade": {"boxes": upgrade_station()},
}

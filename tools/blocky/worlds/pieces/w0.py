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


def hangar():
    """The vault over the trophy row (three pads 14 studs apart on X): open to +Z and to the sky's light, ribs of gold, a lit back wall."""
    out = []
    for z, w, c in ((-9, 4, (CREAM, CREAM2)), (-4.6, 4.6, (CREAM2, CREAM)), (0, 4.6, (CREAM, CREAM2)), (4.6, 4.6, (CREAM2, CREAM))):
        out += arc(26, (0, 0, z), 0, 180, 15, [5.9, 2.2, w], list(c))
    out += arc(27.2, (0, 0, 7.6), 0, 180, 15, [6.2, 3.2, 1.8], [GOLD, GOLD2]) + arc(26.6, (0, 0, -2.3), 14, 166, 9, [2.2, 2.8, 1.4], [GOLD])
    for s in (-1, 1):
        out += [box([5, 5, 20], [26 * s, 2.5, -0.6], CREAM3, collide=True), box([5.6, 1, 20.6], [26 * s, 5.4, -0.6], GOLD2), box([1.4, 2, 1.4], [23 * s, 6.6, 8], LAMP, neon=True)]
    for x, h in ((-20, 18), (-13.4, 23.4), (-6.7, 26), (0, 26.4), (6.7, 26), (13.4, 23.4), (20, 18)):
        out.append(box([6.8, h, 1], [x, h / 2, -11.4], ("5E6496", "50568A")[int(abs(x)) % 2], collide=True))
    for x in (-14, 0, 14):
        out += [box([6, 0.6, 0.5], [x, 12, -10.7], CYAN, neon=True), box([0.6, 9, 0.5], [x - 4, 6, -10.7], "7F8CC8"), box([4, 5, 0.4], [x, 6, -10.7], "7F8CC8")]
    out += [box([8, 5, 4], [0, 28.6, 6.6], GOLD), box([5, 3, 4.4], [0, 28.6, 6.8], LAMP, neon=True), box([10, 1, 5], [0, 31.4, 6.6], GOLD2), box([4, 2, 4], [0, 32.6, 6.4], CREAM)]
    for x in (-9, 9):
        out.append(box([1.2, 0.6, 14], [x, 23, -2], CYAN, neon=True))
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


def hub():
    """The main hub: steps, a wood hall with a gold door that glows, cream wings, a balcony and the domed observatory with its halo."""
    out = [box([30, 2, 20], [0, 1, 0], CREAM3, collide=True), box([12, 1.4, 2.4], [0, 0.7, 11], CREAM, collide=True), box([13, 0.7, 2.4], [0, 0.35, 13.2], CREAM2, collide=True),
           box([24, 10, 14], [0, 7, -1], WOOD, "WoodPlanks", collide=True), box([26, 1.4, 16], [0, 12.6, -1], CREAM, collide=True), box([20, 1, 13], [0, 13.8, -1], CREAM2)]
    for s in (-1, 1):
        out += [box([5, 12, 5], [11.5 * s, 8, 5.5], CREAM, collide=True), box([5.8, 1.2, 5.8], [11.5 * s, 14.4, 5.5], CREAM3), box([5.8, 1.2, 5.8], [11.5 * s, 2.6, 5.5], CREAM3), box([1.6, 3.4, 0.4], [11.5 * s, 8, 8.1], CYAN, neon=True),
                box([1.4, 1.6, 1.4], [11.5 * s, 15.8, 5.5], LAMP, neon=True), box([1.8, 0.5, 1.8], [11.5 * s, 16.8, 5.5], GOLD2)]
        out += turn(banner()[2:6] + emblem(4.4, 0.25), at=(7.1 * s, 4.2, 6.4))
        out += [box([3, 7.6, 1.2], [4 * s, 5.8, 6.5], CREAM2), box([2.4, 2, 1.6], [3.2 * s, 10, 6.7], CREAM), box([7, 1, 0.6], [7.5 * s, 15, 6.4], WOOD, "Wood"), box([0.6, 2, 0.6], [4.5 * s, 14.6, 6.4], WOOD2, "Wood")]
    for s in (-1, 1):
        out += [box([1, 9.4, 0.8], [8.6 * s, 7, 6.5], WOOD2, "Wood"), box([1, 9.4, 0.8], [5.4 * s, 7, 6.5], WOOD2, "Wood"), box([6.4, 0.9, 1.2], [11.5 * s, 13.3, 7.7], WOOD, "Wood"), box([6.4, 0.9, 1.2], [11.5 * s, 4, 7.9], WOOD, "Wood"),
                box([4.4, 1, 4.2], [4.7 * s, 13.6, 6.2], GOLD2, roll=-32.0 * s), box([5.6, 0.5, 14.6], [12.4 * s, 12, -1], WOOD, "Wood")]
    out += [box([5.2, 8, 0.6], [0, 6, 6.4], GOLD), box([3.8, 7, 0.6], [0, 5.5, 6.7], CYAN, neon=True), box([6, 1.6, 2], [0, 11, 6.8], CREAM), box([2, 2, 2.2], [0, 12.6, 6.9], GOLD)]
    for k, (w, y) in enumerate(((14, 14), (10, 15.4), (6, 16.8))):
        out.append(box([w, 1.4, 3], [0, y, 6], (CREAM, CREAM2, CREAM)[k]))
    out += turn(dome(7.2, 14.4, [CREAM, CREAM2], None), at=(0, 0, -2)) + [box([3, 4, 0.6], [0, 18, 4.9], GOLD), box([2, 3, 0.8], [0, 18, 5.1], CYAN, neon=True), box([0.7, 6, 0.7], [0, 24, -2], GOLD2), box([1.6, 1.6, 1.6], [0, 27.4, -2], GOLD, neon=True)]
    for s in range(10):
        t = math.radians(36 * s)
        out.append(box([0.8, 0.7, 3.6], [5 * math.cos(t), 25, -2 - 5 * math.sin(t)], GOLD, yaw=36.0 * s))
    return out


def habitat():
    """A habitat dome: a stone footing, violet glass held by cream ribs and bands, small aliens glowing behind it, a wood door, hedges and crystals."""
    out = [box([15, 1.4, 15], [0, 0.7, 0], CREAM3, collide=True), box([11, 1.4, 18], [0, 0.6, 0], CREAM2, collide=True), box([9.4, 5.4, 9.4], [0, 4, 0], "5668C8")]
    rows = ((1.4, 4.2, 7.0, 6.6), (4.2, 6.6, 6.3, 5.2), (6.6, 8.2, 4.8, 3.2))
    for y0, y1, ra, rb in rows:
        mid, h = (ra + rb) / 2, y1 - y0
        for s in range(8):
            a = 45.0 * s
            t, c = math.radians(a), math.radians(a + 22.5)
            w = 2 * mid * math.tan(math.pi / 8)
            if s != 6 or y0 > 5:
                out.append(box([0.8, h, w], [mid * math.cos(t), (y0 + y1) / 2, -mid * math.sin(t)], (GLASS, "8F8CF0")[s % 2], yaw=a))
            m = mid / math.cos(math.pi / 8)
            out.append(box([1.2, h + 0.3, 0.9], [m * math.cos(c), (y0 + y1) / 2, -m * math.sin(c)], CREAM, yaw=a + 22.5))
    for s in range(8):
        a = 45.0 * s
        t = math.radians(a)
        if s != 6:
            out.append(box([1.1, 0.9, 5.6], [6.7 * math.cos(t), 1.8, -6.7 * math.sin(t)], CREAM2, yaw=a))
        out.append(box([0.9, 0.6, 4.9], [5.8 * math.cos(t), 4.3, -5.8 * math.sin(t)], CREAM, yaw=a))
    for a, c in ((225, CYAN), (315, "B79CFF"), (180, CYAN), (0, "B79CFF")):  # a small alien behind the glass: body, head, two ears
        t = math.radians(a)
        for dy, w, h, off in ((2.5, 1.4, 1.3, 0), (3.4, 1.0, 0.7, 0)):
            out.append(box([0.5, h, w], [7.1 * math.cos(t), dy, -7.1 * math.sin(t)], c, yaw=float(a), neon=True))
    out += [box([6.4, 0.8, 6.4], [0, 8.4, 0], CREAM), box([4, 0.8, 4], [0, 9.1, 0], GOLD), box([1.6, 1, 1.6], [0, 9.9, 0], LAMP, neon=True)]
    out += [box([3.6, 5.2, 2.4], [0, 3.9, 6.4], WOOD2, "Wood", collide=True), box([4.2, 0.7, 2.8], [0, 6.8, 6.4], CREAM2), box([2.6, 4.4, 0.4], [0, 3.6, 7.7], WOOD, "WoodPlanks"), box([1, 1, 0.3], [0, 4.8, 8], LAMP, neon=True)]
    for x, z, c in ((-6.6, 5.8, VIOLET), (6.6, 5.6, CYAN), (-6.8, -5.4, PINK), (6.6, -5.6, VIOLET)):
        out += [box([3.4, 1.4, 2.4], [x, 1.9, z], G2), box([1.8, 0.8, 1.6], [x + 0.6, 2.8, z], G3), box([0.6, 1.8, 0.6], [x - 0.6, 3.2, z], c, neon=True, roll=10.0)]
    return out


def trophy():
    """The trophy plaza's star: a stepped plinth, a gold star with a dark edge and two thin tilted rings that cross about it."""
    out = [box([13, 0.8, 13], [0, 0.4, 0], CREAM2, collide=True), box([10, 1, 10], [0, 1.3, 0], "9A8FA6", collide=True), box([7, 1.2, 7], [0, 2.4, 0], CREAM3, collide=True), box([4.6, 1.6, 4.6], [0, 3.8, 0], "9A8FA6", collide=True),
           box([1.8, 1.2, 0.4], [0, 3.8, 2.4], LAMP, neon=True), box([3.4, 0.7, 3.4], [0, 4.9, 0], GOLD2), box([0.9, 2.2, 0.9], [0, 6, 0], GOLD2)]
    star = (".....#.....", "....###....", "....###....", "###########", ".#########.", "...#####...", "..#######..", "..###.###..", ".##.....##.")
    c = 1.0
    for grow, z, cols in ((0.36, 1.2, ("B87412", "B87412")), (0.0, 1.9, ("FFC52E", "FFD34A"))):  # the wider dark layer is the star's outline
        for r, row in enumerate(star):
            for run in re.finditer("#+", row):
                n = run.end() - run.start()
                out.append(box([n * c + grow, c + grow, z], [(run.start() + n / 2 - 5.5) * c, 12 + (4 - r) * c, 0], cols[r % 2]))
    # one clean ring that faces the plaza, one thin flat ring about the star's waist
    out += arc(7.9, (0, 11.6, 0), 0, 360, 20, [2.7, 0.7, 0.8], ["C98A22", "B5761A"])
    out += [box([0.5, 0.5, 3.0], [8.8 * math.cos(math.radians(18 * s)), 11.2, -8.8 * math.sin(math.radians(18 * s))], GOLD2, yaw=18.0 * s) for s in range(20)]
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
    "havenGrass": {"top": "HavenGrass", "side": "HavenGrassSide", "body": "EclipseStone", "color": "7FA240", "sideColor": "8C7F3B", "bodyColor": "B4A096", "material": "Grass", "spawn": False},
    "havenGrassB": {"top": "HavenGrass", "side": "HavenGrassSide", "body": "EclipseStone", "color": "9DB44C", "sideColor": "8C7F3B", "bodyColor": "B4A096", "material": "Grass", "spawn": False},
    "havenGrassC": {"top": "HavenGrass", "side": "HavenGrassSide", "body": "EclipseStone", "color": "628A36", "sideColor": "7A7234", "bodyColor": "B4A096", "material": "Grass", "spawn": False},
    "havenStone": {"top": "EmberStone", "side": "EclipseStone", "body": "EclipseStone", "color": "D8C3A0", "sideColor": "CDBFA6", "bodyColor": "B4A096", "material": "Limestone", "spawn": False},
    "havenPlaza": {"top": "EmberStone", "side": "EclipseStone", "body": "EclipseStone", "color": "CFAE94", "sideColor": "CDBFA6", "bodyColor": "B4A096", "material": "Limestone", "spawn": False},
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
    "HavenKiosk": {"boxes": kiosk()},
    "HavenMailbox": {"boxes": mailbox()},
    "HavenBook": {"boxes": visitor_book()},
    "HavenUpgrade": {"boxes": upgrade_station()},
}

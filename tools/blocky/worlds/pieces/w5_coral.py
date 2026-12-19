"""Pearlreef giant coral trees after the board's pink mushroom coral and orange coral: one thick saturated trunk with a flared foot and two short
side branches, and a deep lumpy cloud of offset cubes taller than wide (hot core, warm salmon tops, no flat tops), small clumps at the base."""
from shape import box

# canopy lumps: x, y, z, size, tone (0 low, 1 core, 2 mid, 3 top)
LUMPS = ((0.0, 9.6, 0.0, 5.2, 1), (-2.2, 10.4, 0.8, 3.8, 0), (2.4, 10.2, -0.6, 4.0, 0), (-0.6, 12.4, -0.8, 5.0, 1), (2.6, 13.0, 0.8, 3.8, 2), (-2.8, 13.2, 0.0, 4.0, 2),
         (0.4, 15.2, 0.6, 4.8, 2), (-2.0, 16.4, -0.4, 3.4, 3), (2.2, 16.0, -0.2, 3.4, 3), (0.2, 17.8, 0.2, 4.0, 3), (-1.2, 19.4, 0.4, 2.8, 3), (1.4, 19.6, -0.4, 2.6, 3))


def giant(trunk, core, low, mid, top, b1, b2, base):
    out = [box([5.4, 1.0, 5.4], [0, 0.5, 0], base, "Slate"), box([4.2, 2.0, 4.0], [0, 2.0, 0], trunk, collide=True), box([2.8, 6.6, 2.8], [0, 6.2, 0], trunk, collide=True)]
    out += [box([1.4, 3.4, 1.4], [-2.6, 7.2, 0.2], trunk, roll=28.0), box([1.4, 3.0, 1.4], [2.6, 6.8, -0.2], trunk, roll=-26.0),
            box([1.5, 1.5, 1.5], [-4.0, 9.0, 0.2], top), box([1.1, 1.1, 1.1], [-4.8, 10.0, -0.4], mid), box([1.5, 1.5, 1.5], [4.0, 8.4, -0.2], top), box([1.1, 1.1, 1.1], [4.8, 9.4, 0.4], mid)]
    cols = (low, core, mid, top)
    for x, y, z, s, t in LUMPS:
        out.append(box([s, s * 0.95, s * 0.9], [x, y, z], cols[t]))
    out += [box([1.8, 1.6, 1.8], [3.6, 1.8, 2.0], "FF8A3C"), box([1.4, 1.4, 1.4], [-3.4, 1.4, 2.2], "FFE15A"), box([2.0, 1.8, 1.8], [-3.6, 2.4, -1.6], b1),
            box([1.5, 1.5, 1.5], [2.6, 3.0, -2.2], b2), box([1.2, 1.2, 1.2], [-1.0, 1.1, 3.0], b2)]
    return out


RECIPES = {
    "CoralGiantPink": {"boxes": giant("C040C0", "FF3C8C", "D8407F", "F0609F", "FF9078", "B070E8", "DDB0FF", "6A4A8C")},
    "CoralGiantViolet": {"boxes": giant("6A3AD0", "B040E8", "7A45C0", "A868E4", "F09AD8", "E8609F", "FFB4C4", "4A3A8C")},
    "CoralGiantOrange": {"boxes": giant("C03860", "F0502C", "D0484F", "F27A50", "FFC060", "B070E8", "DDB0FF", "8C5A3C")},
}

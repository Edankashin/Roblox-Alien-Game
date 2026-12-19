"""Neon Nexus billboard after the board's hero picture: a big thin-framed magenta neon screen (1.4:1) jutting from a dark stone wall, a light-pink
pixel cat with stepped ears, outline, smile and whiskers, a boxy amber lantern on a post, a bushy yellow-lime ivy bed along the base, cyan accents."""
from shape import box

WALL, WALL2, WALL3 = "3E4258", "4A4F6A", "2F3248"
MAG, PINK, FACE, LINE, FR =  "5A2A8A", "F060F0", "F4B4F4", "D070E0", "FFC8FA"
LIME, LIME2, LIME3 = "C8E040", "A8CC34", "86B030"
CY, CY2, AMB, GOLD, INK = "5FE3F5", "2BC0E0", "FF7A18", "B8782A", "4A2070"

C, N = 0.58, 15                    # cat cell size and grid width
SY, ZF = 7.6, 0.85                 # screen centre height and its front face z
TOP = SY + 3.2                     # top edge of the cat


def cell(x0, x1, r0, r1, col, neon=False, dz=0.0, pad=0.0):
    return box([(x1 - x0) * C + 2 * pad, (r1 - r0) * C + 2 * pad, 0.2], [(x0 + x1) / 2 * C - N * C / 2, TOP - (r0 + r1) / 2 * C, ZF + 0.12 + dz],
               col, "Neon" if neon else "SmoothPlastic", neon=neon)


def cat():
    p = 0.2
    out = [cell(0, 15, 2, 9, LINE, True, pad=p), cell(2, 13, 9, 10.2, LINE, True, pad=p), cell(0, 4, 1, 2, LINE, True, pad=p), cell(11, 15, 1, 2, LINE, True, pad=p),
           cell(1, 3, 0, 1, LINE, True, pad=p), cell(12, 14, 0, 1, LINE, True, pad=p)]
    out += [cell(0, 15, 2, 9, FACE, True, 0.05), cell(2, 13, 9, 10.2, FACE, True, 0.05), cell(0, 4, 1, 2, FACE, True, 0.05), cell(11, 15, 1, 2, FACE, True, 0.05),
            cell(1, 3, 0, 1, FACE, True, 0.05), cell(12, 14, 0, 1, FACE, True, 0.05)]
    out += [cell(3, 5, 4, 6, INK, dz=0.1), cell(10, 12, 4, 6, INK, dz=0.1), cell(7, 8, 6, 7, INK, dz=0.1),
            cell(4.5, 5.5, 7, 8, INK, dz=0.1), cell(5.5, 9.5, 8, 9, INK, dz=0.1), cell(9.5, 10.5, 7, 8, INK, dz=0.1),
            cell(0, 2.4, 6.9, 7.3, LINE, dz=0.1), cell(12.6, 15, 6.9, 7.3, LINE, dz=0.1)]
    return out


def billboard():
    out = [box([30.0, 2.4, 1.4], [0, 1.2, 0], WALL3, "Concrete", collide=True), box([30.0, 3.6, 1.0], [0, 4.2, -0.2], WALL, "Concrete", collide=True),
           box([30.0, 3.4, 1.0], [0, 7.7, -0.2], WALL2, "Concrete", collide=True), box([30.0, 3.8, 1.0], [0, 11.3, -0.2], WALL, "Concrete", collide=True),
           box([31.0, 0.7, 1.6], [0, 13.5, 0], WALL3, "Concrete"), box([4.0, 1.7, 0.3], [-11.5, 8.2, 0.4], WALL3, "Concrete"),
           box([0.4, 1.8, 0.2], [-10.5, 11.8, 0.5], CY, "Neon", neon=True), box([0.3, 2.0, 0.2], [10.6, 11.2, 0.5], CY2, "Neon", neon=True),
           box([10.9, 7.9, 0.5], [0, SY, 0.55], FR, "Neon", neon=True), box([10.3, 7.3, 0.3], [0, SY, ZF - 0.1], MAG, "SmoothPlastic")]
    out += cat()
    out += [box([1.0, 3.2, 1.0], [-7.2, 1.6, 1.0], WALL3, "Metal"), box([1.9, 0.4, 1.9], [-7.2, 3.4, 1.0], GOLD, "Metal"), box([1.5, 1.8, 1.5], [-7.2, 4.5, 1.0], AMB, "Neon", neon=True), box([1.9, 0.5, 1.9], [-7.2, 5.6, 1.0], GOLD, "Metal")]
    out += [box([4.0, 1.7, 2.2], [-5.4, 0.85, 1.2], LIME, "Grass"), box([3.4, 1.2, 2.0], [-1.9, 0.6, 1.3], LIME2, "Grass"), box([3.6, 2.2, 2.0], [1.8, 1.1, 1.2], LIME, "Grass"),
            box([3.6, 1.4, 2.2], [5.4, 0.7, 1.2], LIME2, "Grass"), box([1.8, 1.0, 1.2], [-3.4, 2.1, 1.3], LIME3, "Grass"), box([1.6, 0.9, 1.0], [3.6, 2.6, 1.3], LIME, "Grass"),
            box([0.5, 2.0, 0.5], [6.9, 0.6, 2.4], CY, "Neon", neon=True)]
    return out


RECIPES = {"Billboard": {"boxes": billboard()}}

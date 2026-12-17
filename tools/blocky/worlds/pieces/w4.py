"""Emberfall's set pieces, after media/redesign-2026-12/design/concepts/preferred/04_Emberfall.jpg: plum-grey basalt columns, lava pools, the
ember trees and glowing shrubs, red and purple crystals, bronze and sandstone ruins with orange glyphs, the great ring gate, the domed camp
hut with its cyan door, the cyan cooling towers with blue flames, red banners, chain-railed bridges and lanterns, the eruption plume."""
import math
from shape import arc, box, turn

P1, P2, P3, P4 = "6A5A78", "544662", "3E324C", "2C2338"        # basalt, light to dark
BZ1, BZ2, BZ3 = "D49A3A", "B8863E", "8F6428"                     # bronze
SA1, SA2, SA3 = "E0C089", "C9A56E", "A8844F"                     # sandstone
OR, OR2, YEL, RED, RED2, PINK = "FFB52E", "FF8C34", "FFD65A", "D8403A", "FF8058", "FFB49A"
CY, CY2, CY3, FLAME = "3FE0F0", "1F93AE", "9FF4FF", "4FA8FF"
OB1, OB2, OB3, PU1, PU2, PU3 = "4A3A6A", "2E2250", "1E1638", "8A4FE0", "B77DFF", "E3C4FF"
WOOD, WOOD2, DARK, TRUNK, TRUNK2 = "8A5A34", "5E3B22", "2A2028", "3E2A2E", "2C1D22"
SLATE, SLATE2 = "46566E", "34425A"


def limb(x, y, ang, ln, w, c, z=0.0, mat="Wood"):
    """A branch leaving (x, y) at `ang` degrees from +X: returns the box and its end point."""
    t = math.radians(ang)
    ex, ey = x + math.cos(t) * ln, y + math.sin(t) * ln
    return box([ln * 1.08, w, w], [(x + ex) / 2, (y + ey) / 2, z], c, mat, roll=ang % 360), ex, ey


def leaf_clump(x, y, z, s=1.0, tones=(OR, OR2, YEL)):
    """A few small lit leaf cells round a twig tip (none bigger than 1.2 studs)."""
    return [box([1.1 * s, 0.8 * s, 1.1 * s], [x, y, z], tones[0], neon=True), box([0.8 * s, 0.8 * s, 0.8 * s], [x - 0.7 * s, y + 0.7 * s, z + 0.3 * s], tones[1], neon=True)]


def ember_tree(variant=0):
    """Sparse skeletal tree: a dark forked trunk, thin bare limbs and twigs ending in 12 to 14 small lit orange cells (never green)."""
    out = [box([2.0, 2.0, 2.0], [0, 1.0, 0], TRUNK2, "Wood", collide=True), box([1.4, 3.4, 1.4], [0, 3.7, 0], TRUNK, "Wood", collide=True),
           box([1.0, 3.0, 1.0], [0.2, 6.9, 0], TRUNK, "Wood", collide=True), box([2.6, 0.5, 2.6], [0, 0.25, 0], "5A5470", "Slate")]
    mir = -1 if variant % 2 else 1
    tips = []
    for ang, ln, y0, x0, z in ((38, 3.8, 4.2, 0.4, 0), (142, 3.6, 5.4, -0.4, 0.2), (62, 3.2, 7.4, 0.5, 0), (118, 3.4, 8.2, -0.2, -0.3)):
        a0 = ang if mir > 0 else 180 - ang
        b, ex, ey = limb(x0 * mir, y0, a0, ln, 0.45, TRUNK, z)
        out.append(b)
        tips.append((ex, ey, z))
        b2, ex2, ey2 = limb(ex, ey, (a0 + 45) % 360, 1.6, 0.3, TRUNK2, z)
        out.append(b2)
        tips.append((ex2, ey2, z))
    for k, (x, y, z) in enumerate(tips):
        out += leaf_clump(x, y + 0.5, z + (0.3 if k % 2 else -0.3), 1.0, ((OR, OR2, YEL), (OR2, RED2, OR), (YEL, OR, OR2))[(k + variant) % 3])[: (2 if k % 2 == 0 else 1)]
    return out


def shrub():
    """Glowing ember shrub: a low branching bundle of dark stems with small orange cells (none bigger than 1 stud)."""
    out = [box([1.2, 0.4, 1.2], [0, 0.2, 0], "5A5470", "Slate"), box([0.3, 1.2, 0.3], [0, 1.0, 0], TRUNK, "Wood")]
    for k, ang in enumerate((35, 145)):
        b, ex, ey = limb(0, 1.2, ang, 1.2, 0.2, TRUNK)
        out += [b, box([0.9, 0.9, 0.9], [ex, ey + 0.4, 0.1], (OR, OR2)[k], neon=True)]
    out += [box([0.7, 0.7, 0.7], [0, 2.3, 0.2], YEL, neon=True), box([0.6, 0.6, 0.6], [-0.2, 1.7, -0.5], OR, neon=True)]
    return out


def basalt(heights, seed=0, crack=True, glow_at=None):
    """A bundle of basalt columns (plum-grey, stepped caps, a lava crack down one face and ember light at the foot)."""
    out, k = [box([8.4, 0.8, 7.6], [0, 0.4, 0], P3, "Slate", collide=True)], seed
    spots = [(0, 0), (2.9, 0.6), (-2.8, 0.2), (1.1, -2.7), (-1.3, 2.6), (3.6, -2.4), (-3.5, -2.2), (2.2, 3.0)]
    for i, h in enumerate(heights[:8]):
        x, z = spots[i]
        w = 2.5 + 0.4 * ((k + i) % 3)
        c = (P2, P3, P1)[(k + i) % 3]
        out.append(box([w, h, w * 0.92], [x, 0.8 + h / 2, z], c, "Slate", collide=True))
        out.append(box([w + 0.5, 0.7, w * 0.92 + 0.5], [x + 0.1, 0.8 + h + 0.35, z], P1, "Slate"))
        if h > 7:
            out.append(box([w * 0.6, 1.2, w * 0.6], [x - 0.2, 0.8 + h + 1.3, z + 0.1], P2, "Slate"))
        if crack and i % 2 == 0:
            out.append(box([0.3, h * 0.6, 0.12], [x + 0.3, 0.8 + h * 0.5, z + w * 0.46 + 0.06], OR, neon=True))
    if glow_at is not False:
        out += [box([1.2, 0.3, 1.0], [-1.7, 0.95, 4.0], OR2, neon=True), box([0.8, 0.3, 0.8], [3.6, 0.95, 3.3], YEL, neon=True)]
    return out


def crystal_cluster(main, lite, hi, big=1.0, count=5):
    """Faceted crystals: dark base and shoulders (not lit), side shards, and only the hearts and tips neon."""
    dark = "7A1A24" if main == RED else ("4A2A8A" if main == PU1 else "9A3A12")
    out = [box([5.4 * big, 0.8, 4.6 * big], [0, 0.4, 0], P3, "Slate", collide=True), box([3.6 * big, 0.5, 3.2 * big], [0.3, 0.95, -0.2], P2, "Slate")]
    for k, (x, z, h, w, tilt) in enumerate(((0, 0, 8.0, 2.0, 0), (1.9, 0.9, 5.0, 1.5, -14), (-1.9, 0.6, 5.6, 1.6, 12), (0.6, -1.8, 4.2, 1.3, 7), (-0.9, 1.9, 3.2, 1.1, -9), (2.4, -1.3, 2.8, 1.0, -18))[:count]):
        h, w, x, z = h * big, w * big, x * big, z * big
        sn = -math.sin(math.radians(tilt))
        out.append(box([w, h * 0.4, w], [x + sn * h * 0.1, 0.8 + h * 0.2, z], dark, "Glass", roll=tilt % 360))
        out.append(box([w * 0.8, h * 0.3, w * 0.8], [x + sn * h * 0.32, 0.8 + h * 0.52, z], main, "Glass", roll=tilt % 360))
        out.append(box([w * 0.55, h * 0.26, w * 0.55], [x + sn * h * 0.58, 0.8 + h * 0.78, z], lite, neon=True, roll=tilt % 360))
        out.append(box([w * 0.3, h * 0.14, w * 0.3], [x + sn * h * 0.8, 0.8 + h * 0.97, z], hi, neon=True, roll=tilt % 360))
    return out


def lantern():
    """Lantern post: bronze base, iron post, a cage of gold round a lit orange block, a hook arm."""
    return [box([1.4, 0.6, 1.4], [0, 0.3, 0], P3, "Slate", collide=True), box([0.9, 0.5, 0.9], [0, 0.85, 0], BZ3, "Metal"), box([0.45, 3.6, 0.45], [0, 2.8, 0], DARK, "Metal", collide=True),
            box([0.9, 0.3, 0.9], [0, 4.7, 0], BZ2, "Metal"), box([0.8, 1.2, 0.8], [0, 5.4, 0], OR, neon=True),
            box([1.2, 0.3, 1.2], [0, 6.15, 0], BZ2, "Metal"), box([0.5, 0.4, 0.5], [0, 6.5, 0], YEL, neon=True),
            box([0.18, 1.3, 0.18], [0.5, 5.4, 0.5], BZ1, "Metal"), box([0.18, 1.3, 0.18], [-0.5, 5.4, -0.5], BZ1, "Metal"),
            box([0.18, 1.3, 0.18], [-0.5, 5.4, 0.5], BZ1, "Metal"), box([0.18, 1.3, 0.18], [0.5, 5.4, -0.5], BZ1, "Metal"),
            box([1.1, 0.25, 0.25], [0.6, 3.6, 0], DARK, "Metal")]


def banner():
    """A red banner with a pale alien skull, on a dark pole with gold finial."""
    cream = "F4EBD6"
    return [box([0.5, 7.0, 0.5], [0, 3.5, -0.2], DARK, "Wood", collide=True), box([3.0, 0.4, 0.4], [0, 6.3, 0], BZ2, "Wood"),
            box([2.4, 4.0, 0.2], [0, 4.2, 0.1], RED), box([2.0, 0.5, 0.24], [0, 2.4, 0.1], RED2), box([0.7, 0.7, 0.24], [-0.7, 2.0, 0.1], RED), box([0.7, 0.7, 0.24], [0.7, 2.0, 0.1], RED),
            box([2.6, 0.2, 0.26], [0, 6.0, 0.1], YEL), box([0.7, 0.7, 0.7], [0, 7.3, -0.2], YEL, neon=True),
            box([1.1, 0.9, 0.1], [0, 4.7, 0.25], cream), box([0.7, 0.5, 0.1], [0, 4.0, 0.25], cream), box([0.3, 0.3, 0.12], [-0.28, 4.7, 0.27], DARK), box([0.3, 0.3, 0.12], [0.28, 4.7, 0.27], DARK),
            box([0.3, 0.55, 0.1], [-0.55, 5.35, 0.25], cream), box([0.3, 0.55, 0.1], [0.55, 5.35, 0.25], cream)]


def chain_rail(n=3):
    """A chain-railed fence run 6 studs long per section: dark posts, two sagging chain bars, a lit post cap."""
    out = []
    for k in range(n + 1):
        out += [box([0.5, 2.6, 0.5], [k * 3 - 1.5 * n, 1.3, 0], DARK, "Metal", collide=True), box([0.7, 0.4, 0.7], [k * 3 - 1.5 * n, 2.7, 0], BZ2, "Metal")]
    for k in range(n):
        x = k * 3 + 1.5 - 1.5 * n
        out += [box([3.0, 0.2, 0.2], [x, 2.2, 0], BZ3, "Metal"), box([2.6, 0.2, 0.2], [x, 1.5, 0], BZ3, "Metal"), box([0.5, 0.5, 0.5], [x, 2.0 - 0.2, 0], OR, neon=True)]
    return out


def bridge():
    """The magma bridge: stepped plum-grey abutments, a plank deck with chain rails and lit lanterns. Same walkable steps as before (20 x 6 studs)."""
    out = []
    for x, h in ((-8, 1), (8, 1), (-6, 2), (6, 2), (-4, 3), (4, 3), (-2, 4), (2, 4), (0, 5)):
        out.append(box([2.0, h, 5.0], [x, h / 2, 0], (P2, P1)[abs(int(x)) % 4 == 2], "Slate", collide=True))
    out += [box([6.0, 2.5, 5.0], [0, 3.75, 0], P3, "Slate", collide=True), box([6.5, 0.5, 5.5], [0, 5.0, 0], WOOD, "Wood", collide=True),
            box([1.0, 1.0, 5.5], [-9.5, 0.5, 0], P1, "Slate", collide=True), box([1.0, 1.0, 5.5], [9.5, 0.5, 0], P1, "Slate", collide=True)]
    for x, h in ((-8, 1), (-6, 2), (-4, 3), (-2, 4), (0, 5), (2, 4), (4, 3), (6, 2), (8, 1)):
        out.append(box([1.9, 0.12, 5.1], [x, h + 0.06, 0], WOOD if (x // 2) % 2 else WOOD2, "Wood"))
    for s in (-2.5, 2.5):
        for x, h in ((-8, 1), (-4, 3), (0, 5), (4, 3), (8, 1)):
            out += [box([0.4, 2.0, 0.4], [x, h + 1.0, s], DARK, "Metal"), box([0.6, 0.3, 0.6], [x, h + 2.1, s], BZ2, "Metal")]
        for x0, x1, ya, yb in ((-8, -4, 2.6, 4.6), (-4, 0, 4.6, 6.6), (0, 4, 6.6, 4.6), (4, 8, 4.6, 2.6)):
            xm, ym, ln = (x0 + x1) / 2, (ya + yb) / 2, math.hypot(x1 - x0, yb - ya)
            ang = math.degrees(math.atan2(yb - ya, x1 - x0))
            out.append(box([ln, 0.2, 0.2], [xm, ym, s], BZ3, "Metal", roll=ang % 360))
    for x in (-3.25, 3.25):
        for z in (-2.7, 2.7):
            out += [box([0.45, 1.6, 0.45], [x, 6.4, z], DARK, "Metal"), box([0.9, 0.9, 0.9], [x, 7.6, z], YEL, neon=True)]
    out += [box([19, 0.25, 0.25], [0, 0.125, -2.7], OR, neon=True), box([19, 0.25, 0.25], [0, 0.125, 2.7], OR, neon=True), box([1.4, 0.8, 0.25], [0, 4.2, -2.7], YEL, neon=True)]
    return out


def lava_pool():
    """A rimmed lava pool: plum-grey rim blocks round a bright glowing pool with a hot centre and a crust island."""
    out = [box([7.6, 0.3, 7.6], [0, 0.15, 0], OR2, neon=True), box([5.6, 0.34, 5.6], [0, 0.2, 0], OR, neon=True), box([3.0, 0.38, 3.0], [0.4, 0.22, -0.3], YEL, neon=True),
           box([1.6, 0.7, 1.6], [-1.6, 0.35, 1.4], P3, "Slate", collide=True)]
    for k, (x, z, w, d, h) in enumerate(((0, -4.2, 6, 1.4, 0.9), (0, 4.2, 5.4, 1.4, 0.7), (-4.2, 0, 1.4, 5.6, 0.8), (4.2, 0, 1.4, 6.0, 1.0), (-3.6, -3.6, 1.6, 1.6, 1.2),
                                          (3.6, 3.6, 1.6, 1.6, 1.0), (3.6, -3.6, 1.4, 1.4, 0.7), (-3.6, 3.6, 1.4, 1.4, 0.9))):
        out.append(box([w, h, d], [x, h / 2, z], (P2, P3, P1)[k % 3], "Slate", collide=True))
    out += [box([0.5, 0.5, 0.5], [-1.5, 0.9, -1.0], OR, neon=True), box([0.4, 0.4, 0.4], [1.5, 1.1, 1.0], YEL, neon=True)]
    return out


def obsidian_spire():
    """An obsidian spire: dark violet stacked blocks with purple crystals breaking out of it."""
    out = [box([5, 0.8, 5], [0, 0.4, 0], OB2, "Slate", collide=True), box([3.6, 4.0, 3.4], [0, 2.8, 0], OB1, "Slate", collide=True), box([2.8, 3.6, 2.6], [0.2, 6.6, 0], OB2, "Slate", collide=True),
           box([2.0, 3.0, 2.0], [0.1, 9.9, 0], OB1, "Slate", collide=True), box([1.2, 2.0, 1.2], [0, 12.4, 0], OB3, "Slate")]
    for x, y, z, w, h, c, t in ((1.9, 3.4, 0.5, 0.9, 3.2, PU1, -16), (-1.9, 4.6, -0.3, 0.8, 2.6, PU2, 14), (1.2, 7.4, 1.0, 0.7, 2.2, PU2, -10), (-1.2, 8.8, 0.8, 0.6, 1.8, PU3, 12), (0.3, 5.6, -1.5, 0.8, 2.4, PU1, 4)):
        out.append(box([w, h, w], [x, y, z], c, neon=True, roll=t % 360))
    return out


def ruin_gate():
    """The ruins' modular gate: two bronze-banded sandstone piers, a carved lintel with an orange glyph, red banners, gold caps."""
    out = []
    for s in (-1, 1):
        x = 5.0 * s
        out += [box([4.6, 1.2, 4.8], [x, 0.6, 0], SA3, "Slate", collide=True), box([3.6, 4.0, 3.8], [x, 3.2, 0], SA2, "Slate", collide=True), box([3.8, 0.7, 4.0], [x, 5.5, 0], BZ2, "Metal"),
                box([3.4, 3.6, 3.6], [x, 7.6, 0], SA1, "Slate", collide=True), box([4.0, 0.8, 4.2], [x, 9.8, 0], BZ2, "Metal"), box([1.2, 1.6, 0.3], [x, 3.4, 1.95], OR, neon=True),
                box([0.5, 2.0, 0.3], [x, 3.4, 2.0], OR, neon=True), box([1.0, 1.0, 1.0], [x, 10.7, 0], OR, neon=True),
                box([1.6, 4.6, 0.2], [x - 0.0, 6.4, -2.2], RED), box([0.7, 0.6, 0.12], [x, 6.4, -2.35], YEL, neon=True)]
    out += [box([14.4, 1.6, 4.6], [0, 10.6, 0], SA2, "Slate", collide=True), box([12.0, 1.4, 4.2], [0, 12.0, 0], SA1, "Slate"), box([8.0, 1.2, 3.8], [0, 13.2, 0], SA3, "Slate"),
            box([2.4, 2.4, 3.6], [0, 14.6, 0], BZ2, "Metal"), box([14.6, 0.5, 4.8], [0, 9.7, 0], BZ2, "Metal"),
            box([3.0, 1.2, 0.3], [0, 11.0, -2.4], OR, neon=True), box([0.9, 2.4, 0.3], [0, 11.0, -2.4], OR, neon=True), box([1.0, 1.0, 0.3], [-3.2, 11.0, -2.4], OR2, neon=True),
            box([1.0, 1.0, 0.3], [3.2, 11.0, -2.4], OR2, neon=True), box([1.0, 1.0, 0.3], [0, 14.6, -1.9], YEL, neon=True)]
    return out


def ring_gate():
    """The great ring gate on the skyline: a bronze and obsidian ring 30 studs tall with orange glyph plates, set on a stepped plinth between two broken sandstone piers."""
    out = [box([22, 2, 9], [0, 1, 0], P3, "Slate", collide=True), box([18, 2, 8], [0, 3, 0], P2, "Slate", collide=True), box([14, 1.2, 7], [0, 4.6, 0], SA3, "Slate", collide=True)]
    out += arc(11.5, (0, 17, 0), -70, 250, 20, [4.6, 3.4, 4.2], [BZ2, BZ3, BZ1, OB1], "Metal")
    out += arc(11.5, (0, 17, 1.9), -70, 250, 10, [1.8, 0.9, 0.4], [OR], neon=True)
    for s in (-1, 1):
        out += [box([5, 9, 5], [14.5 * s, 4.5, 0], SA2, "Slate", collide=True), box([4, 7, 4], [14.8 * s, 12.5, 0], SA1, "Slate", collide=True), box([5.4, 0.8, 5.4], [14.5 * s, 9.4, 0], BZ2, "Metal"),
                box([1.0, 3.0, 0.3], [14.5 * s, 5, -2.6], OR, neon=True), box([3.4, 3.0, 3.4], [14.8 * s, 16.5, 0], SA3, "Slate"), box([1.2, 1.2, 1.2], [14.8 * s, 18.6, 0], OR, neon=True)]
    out += [box([2.6, 3.0, 2.6], [0, 8.6, 0], OB2, "Slate"), box([1.6, 1.6, 1.6], [0, 11.0, 0], YEL, neon=True, roll=45.0)]
    return out


def ruin_hall():
    """Ruins of Pyra: a stepped sandstone and bronze hall, four piers, a lit glyph window and a gold roof crest."""
    out = [box([26, 1.6, 14], [0, 0.8, 0], SA3, "Slate", collide=True), box([20, 1.6, 11], [0, 2.4, 0.5], SA2, "Slate", collide=True), box([16, 9, 7], [0, 7.7, -1.5], SA2, "Slate", collide=True),
           box([17, 1.0, 8], [0, 12.7, -1.5], BZ2, "Metal"), box([13, 2.0, 6], [0, 14.2, -1.5], SA1, "Slate"), box([8, 2.0, 5], [0, 16.2, -1.5], SA3, "Slate"), box([3, 2.2, 3], [0, 18.3, -1.5], BZ1, "Metal"),
           box([2.0, 2.0, 2.0], [0, 20.4, -1.5], OR, neon=True, roll=45.0), box([5.0, 5.4, 0.5], [0, 6.2, 2.0], DARK, "Slate"), box([4.0, 4.6, 0.4], [0, 6.2, 2.2], OR2, neon=True),
           box([1.2, 3.0, 0.4], [0, 6.2, 2.3], YEL, neon=True), box([3.0, 0.8, 0.4], [0, 6.6, 2.3], YEL, neon=True)]
    for x in (-8, -3, 3, 8):
        out += [box([2.2, 9.4, 2.2], [x, 7.1, 4.4], (SA1, SA2)[abs(x) % 2], "Slate", collide=True), box([2.8, 0.7, 2.8], [x, 2.65, 4.4], BZ2, "Metal"), box([2.8, 0.8, 2.8], [x, 11.9, 4.4], BZ2, "Metal"),
                box([0.5, 2.0, 0.3], [x, 6.0, 5.6], OR, neon=True)]
    out += [box([18, 1.2, 3.0], [0, 12.9, 4.4], SA2, "Slate"), box([14, 0.9, 2.8], [-2, 13.9, 4.4], SA3, "Slate"), box([3.4, 3.4, 3.4], [-11.5, 4.2, -3], SA3, "Slate", collide=True),
            box([3.0, 1.8, 3.0], [12, 3.2, -4], SA2, "Slate", collide=True), box([1.8, 4, 0.3], [-9, 6.0, 7.9], RED), box([1.8, 4, 0.3], [9, 6.0, 7.9], RED)]
    return out


def ruin_pillar(h=9, seed=0):
    out, y, k = [box([4.0, 1.0, 4.0], [0, 0.5, 0], SA3, "Slate", collide=True)], 1.0, seed
    while y < h - 1:
        s = min(2.0, h - 1 - y)
        w = 2.6 + (0.3 if k % 2 else 0)
        out.append(box([w, s, w], [0, y + s / 2, 0], (SA1, SA2, SA3)[k % 3], "Slate", collide=True))
        if k % 2 == 0:
            out.append(box([w + 0.4, 0.35, w + 0.4], [0, y + s, 0], BZ2, "Metal"))
        y, k = y + s, k + 1
    out += [box([3.6, 1.0, 3.6], [0, h - 0.5, 0], BZ3, "Metal"), box([0.5, 2.0, 0.3], [0, 4.5, 1.4], OR, neon=True), box([1.2, 0.5, 0.3], [0, 5.2, 1.4], OR, neon=True)]
    return out


def ruin_wall():
    out = []
    for k, (x, h) in enumerate(((-4.5, 6), (-1.5, 3.8), (1.5, 5), (4.5, 2.4))):
        out += [box([2.8, h, 2.2], [x, h / 2, 0.2 * (k % 2)], (SA2, SA1, SA3, SA2)[k], "Slate", collide=True), box([3.0, 0.4, 2.4], [x, h + 0.2, 0.2 * (k % 2)], BZ2, "Metal")]
    return out + [box([1.4, 0.4, 0.3], [-1.5, 2.8, 1.2], OR, neon=True), box([0.4, 1.4, 0.3], [1.5, 3.4, 1.4], OR, neon=True), box([2.6, 1.2, 2.2], [7.0, 0.6, 1], SA3, "Slate", collide=True)]


def cooling_tower():
    """Cyan cooling vent tower (12 x 12 footprint): slate shaft with glowing cyan slots and a gold emblem, bronze bands, blue flames on top and a lower twin tower with vent pipes."""
    out = [box([12, 0.8, 12], [0, 0.4, 0], P2, "Slate", collide=True), box([10, 0.8, 10], [0, 1.2, 0], P1, "Slate", collide=True), box([10.4, 0.25, 10.4], [0, 1.7, 0], BZ2, "Metal")]
    out += [box([4.8, 10, 4.8], [0, 6.8, 0], SLATE, "Metal", collide=True), box([5.4, 0.8, 5.4], [0, 3.0, 0], BZ2, "Metal"), box([5.4, 0.8, 5.4], [0, 10.6, 0], BZ2, "Metal"),
            box([3.0, 7.0, 0.3], [0, 7.4, -2.5], CY, neon=True), box([1.0, 6.0, 0.3], [0, 7.4, -2.6], CY3, neon=True), box([3.0, 7.0, 0.3], [0, 7.4, 2.5], CY, neon=True),
            box([5.8, 1.6, 5.8], [0, 11.9, 0], SLATE2, "Metal", collide=True), box([6.4, 0.6, 6.4], [0, 12.9, 0], BZ1, "Metal"), box([1.2, 1.2, 0.3], [0, 9.4, -2.6], YEL, neon=True)]
    for sx, sz in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        out += [box([1.2, 1.4, 1.2], [2.8 * sx, 13.8, 2.8 * sz], SLATE2, "Metal"), box([0.8, 0.5, 0.8], [2.8 * sx, 14.7, 2.8 * sz], CY, neon=True)]
    out += [box([3.2, 2.2, 3.2], [0, 14.4, 0], FLAME, neon=True), box([2.2, 2.4, 2.2], [0.2, 16.4, 0], CY, neon=True), box([1.4, 2.2, 1.4], [-0.1, 18.4, 0.1], CY3, neon=True), box([0.8, 1.6, 0.8], [0.1, 20.2, 0], "FFFFFF", neon=True)]
    out += [box([3.2, 6.0, 3.2], [-4.6, 4.8, 3.4], SLATE, "Metal", collide=True), box([3.6, 0.6, 3.6], [-4.6, 7.9, 3.4], BZ2, "Metal"), box([2.0, 4.0, 0.3], [-4.6, 4.8, 1.7], CY, neon=True), box([2.4, 1.4, 2.4], [-4.6, 8.9, 3.4], FLAME, neon=True),
            box([1.4, 1.4, 1.4], [-4.6, 10.2, 3.4], CY3, neon=True), box([0.5, 0.5, 4.0], [-2.6, 2.6, 1.0], BZ3, "Metal"), box([4.0, 0.5, 0.5], [3.2, 2.2, -3.4], BZ3, "Metal"), box([1.4, 2.6, 1.4], [4.6, 3.0, -3.6], SLATE2, "Metal", collide=True),
            box([1.0, 0.6, 1.0], [4.6, 4.5, -3.6], CY, neon=True)]
    return out


def camp_hut():
    """The domed camp hut: stepped plum-grey dome roof with gold ribs, gold-framed arched cyan door and steps, cyan coolers with vent caps on the roof, crates and lanterns."""
    out = [box([18, 1.0, 14], [0, 0.5, 0], P3, "Slate", collide=True), box([16, 4.0, 12], [0, 3.0, -0.5], SA2, "Slate", collide=True), box([16.4, 0.5, 12.4], [0, 5.2, -0.5], BZ2, "Metal")]
    for y, w, d, c in ((5.9, 15.4, 11.4, P2), (7.0, 14.0, 10.4, P1), (8.1, 12.2, 9.2, P2), (9.2, 10.2, 7.8, P1), (10.2, 7.8, 6.2, P2), (11.1, 5.2, 4.6, P1), (11.9, 3.0, 3.0, P2)):
        out.append(box([w, 1.1, d], [0, y, -0.5], c, "Slate", collide=True))
    for x in (-5.6, -2.0, 2.0, 5.6):                   # gold ribs over the dome
        out += [box([0.5, 1.0, 11.8], [x, 6.4, -0.5], BZ1, "Metal"), box([0.5, 1.0, 9.0], [x * 0.78, 8.0, -0.5], BZ1, "Metal")]
    out += [box([16.2, 0.5, 0.5], [0, 5.8, 5.4], BZ1, "Metal"), box([3.0, 0.9, 3.0], [0, 12.6, -0.5], BZ1, "Metal"), box([1.0, 1.0, 1.0], [0, 13.5, -0.5], OR, neon=True)]
    # the door and its steps
    out += [box([5.6, 5.8, 0.5], [0, 3.6, 5.8], BZ2, "Metal"), box([4.4, 4.8, 0.4], [0, 3.6, 6.0], CY2, neon=True), box([3.0, 3.6, 0.4], [0, 3.8, 6.1], CY, neon=True), box([1.2, 1.2, 0.4], [0, 4.2, 6.2], CY3, neon=True),
            box([6.0, 0.5, 0.5], [0, 6.4, 6.0], BZ1, "Metal"), box([6.2, 0.6, 2.0], [0, 0.3, 7.2], P2, "Slate", collide=True), box([5.0, 0.6, 2.0], [0, 0.0, 9.0], P1, "Slate", collide=True),
            box([4.4, 0.25, 1.8], [0, 0.85, 7.2], CY, neon=True)]
    # coolers on the roof
    for x, z in ((-3.8, -0.8), (3.8, -0.8)):
        out += [box([2.6, 1.6, 2.6], [x, 9.6, z], SLATE, "Metal"), box([2.0, 2.4, 2.0], [x, 11.4, z], SLATE2, "Metal"), box([1.4, 1.4, 0.3], [x, 11.4, z + 1.1], CY, neon=True), box([2.4, 0.5, 2.4], [x, 12.8, z], BZ2, "Metal"),
                box([1.4, 0.9, 1.4], [x, 13.5, z], CY3, neon=True), box([0.8, 1.2, 0.8], [x, 14.4, z], "FFFFFF", neon=True)]
    out += [box([3.4, 0.4, 0.4], [0, 10.0, -3.4], BZ3, "Metal"), box([0.5, 1.6, 0.5], [-8.6, 6.6, 4.2], DARK, "Metal"), box([0.9, 0.9, 0.9], [-8.6, 7.7, 4.2], OR, neon=True), box([0.5, 1.6, 0.5], [8.6, 6.6, 4.2], DARK, "Metal"),
            box([0.9, 0.9, 0.9], [8.6, 7.7, 4.2], OR, neon=True), box([2.2, 1.8, 2.2], [-8.2, 1.9, 3.0], WOOD, "Wood", collide=True), box([1.8, 1.4, 1.8], [-8.0, 3.5, 3.0], WOOD2, "Wood"), box([2.0, 1.6, 2.0], [8.2, 1.8, 3.0], WOOD2, "Wood", collide=True),
            box([1.4, 0.5, 0.2], [8.2, 1.8, 4.1], YEL, neon=True)]
    return out


def plume():
    """A short fountain of separate lit cubes out of the crater: a column core and arcs of falling sparks."""
    out = [box([5, 0.8, 5], [0, 0.4, 0], OR2, neon=True), box([2.2, 3, 2.2], [0, 2.3, 0], YEL, neon=True), box([1.4, 3, 1.4], [0.1, 5.5, 0], YEL, neon=True)]
    for x, y, z, w, c in ((0.2, 9, 0, 1.2, OR), (-1.4, 8, 0.4, 1.0, OR2), (1.6, 8.4, -0.3, 1.0, OR), (-2.8, 6.4, 0.6, 1.0, OR2), (3.0, 6.8, -0.5, 0.9, OR2), (-4.0, 3.6, 0, 0.9, OR),
                          (4.2, 4.0, 0.8, 0.9, OR), (0.4, 11, 0.2, 0.9, YEL), (-0.8, 10, -0.6, 0.8, OR), (1.0, 9.6, 0.7, 0.8, OR2), (-3.4, 8.4, -0.4, 0.8, OR), (3.4, 9, 0.2, 0.8, OR2), (-5.0, 1.8, 0.5, 0.8, OR2), (5.2, 2.0, -0.4, 0.8, OR)):
        out.append(box([w, w, w], [x, y, z], c, neon=True))
    return out


def volcano_far():
    """The Caldera: a round cone about 104 studs wide and 60 high (each tier is three crossed slabs, so it never reads as a pyramid), slopes that
    steepen toward a wide open crater, five lava rivers that fan out down the camp side (+Z), a lava fountain and a bank of red-lit smoke."""
    out, y = [], 0.0
    tiers = [(104, 4), (92, 4), (81, 4), (71, 4), (63, 4), (56, 5), (49, 5), (43, 5), (38, 5), (33, 5), (29, 5), (26, 5), (24, 5)]
    rivers = ((-0.40, OR2), (-0.21, OR), (-0.02, YEL), (0.18, OR), (0.37, OR2))
    for k, (w, h) in enumerate(tiers):
        c = (P3, "43364F", P4)[k % 3]
        for j, (fx, fz) in enumerate(((1.0, 0.5), (0.8, 0.8), (0.5, 1.0))):
            out.append(box([w * fx, h + 0.02 * j, w * fz], [0, y + h / 2, 0], c, "Slate"))
        nxt = tiers[k + 1][0] if k + 1 < len(tiers) else w
        for r, (f, col) in enumerate(rivers):
            if k < (3, 1, 0, 1, 2)[r]:   # the outer rivers die out before the foot
                continue
            f += (0.018, -0.018, 0.0)[(k + r) % 3]
            depth = lambda ww: ww * (0.5 if abs(f) < 0.25 else 0.4 if abs(f) < 0.4 else 0.25)
            rw = 2.6 + 0.035 * (w - 24) + (1.2 if r == 2 else 0)
            out.append(box([rw, h + 0.4, 0.8], [f * w, y + h / 2, depth(w) + 0.3], col, neon=True))
            if k + 1 < len(tiers) and (k + r) % 2 == 0:   # it runs over the tread to the next step now and then
                run = depth(w) - depth(nxt)
                out.append(box([rw, 0.5, run + 0.6], [f * w, y + h + 0.1, depth(w) - run / 2], OR2, neon=True))
        y += h
    # the crater: a broken rim round a lit pool
    for x, z, w, h, d in ((-10, 0, 4, 4, 10), (10, 1, 4, 3, 9), (-6, -9, 8, 5, 4), (5, -9, 9, 3.5, 4), (-7.5, 8, 5, 2.4, 4), (8, 8, 4, 2, 4)):
        out.append(box([w, h, d], [x, y + h / 2, z], P4, "Slate"))
    out += [box([16, 1.0, 16], [0, y + 0.5, 0], OR2, neon=True), box([11, 1.2, 11], [0, y + 1.0, 0], YEL, neon=True), box([4.5, 7, 4.5], [0, y + 4.5, 0], OR, neon=True), box([2.6, 6, 2.6], [0.4, y + 10, 0], YEL, neon=True)]
    for x, yy, z, w, c in ((-4, 9, 1, 1.8, OR), (4.5, 10, 0, 1.6, OR2), (-7.5, 7, 2, 1.5, OR2), (8, 6, 2, 1.5, OR), (-2.4, 15, 0, 1.4, YEL), (3, 16, 1, 1.3, OR), (-10, 11, 1, 1.2, OR), (10.5, 12, 0, 1.2, OR2), (0.4, 19, 0, 1.3, OR)):
        out.append(box([w, w, w], [x, y + yy, z], c, neon=True))
    # smoke, lit red from below
    for x, yy, z, w, h, d, c in ((0, 23, -5, 16, 6, 10, "A8484E"), (-8, 28, -6, 18, 7, 11, "8A3E56"), (7, 30, -7, 20, 8, 12, "7A3A58"), (-3, 36, -7, 24, 7, 13, "64345A"), (13, 38, -8, 18, 7, 11, "56305A"), (-16, 35, -7, 14, 5, 9, "6E385A"),
                                 (4, 43, -8, 22, 5, 12, "4C2C56")):
        out.append(box([w, h, d], [x, y + yy, z], c))
    return out


def lava_fall(h):
    """A lit lava fall sheet: bright yellow core, orange sides, a few dark crust cells, a wide splash at the foot (10 studs wide)."""
    out = [box([3.6, h, 0.5], [0, h / 2, 0], "FFD23A", neon=True), box([2.2, h, 0.2], [0, h / 2, 0.3], "FFF0A0", neon=True), box([2.2, h, 0.5], [-2.9, h / 2, 0], OR, neon=True), box([2.2, h, 0.5], [2.9, h / 2, 0], OR, neon=True),
           box([0.9, h, 0.4], [-4.5, h / 2, 0], OR2, neon=True), box([0.9, h, 0.4], [4.5, h / 2, 0], OR2, neon=True)]
    y = 2.0
    k = 0
    while y < h - 1:
        x = (-3.0, 2.2, -1.0, 3.4)[k % 4]
        out.append(box([1.4, 1.2, 0.7], [x, y, 0.1], "7A2A16"))
        y += 3.1
        k += 1
    out += [box([10, 0.8, 3.4], [0, 0.4, 1.4], OR, neon=True), box([6, 1.0, 2.4], [0, 0.6, 1.8], YEL, neon=True), box([1.6, 0.9, 1.4], [-3.6, 0.5, 2.6], "7A2A16"), box([1.4, 0.8, 1.2], [3.8, 0.5, 2.4], "7A2A16")]
    return out


def basalt_face():
    """Breaks a tall wall into columns: six pillars of uneven length and depth under a pale cap, one lava seam."""
    out = [box([8.6, 0.8, 2.6], [0, 0.2, -0.2], P1)]
    for x, ln, d, c in ((-3.5, 9, 1.4, P2), (-2.1, 12, 2.0, P3), (-0.6, 7.5, 1.5, P1), (0.9, 11, 2.2, P2), (2.3, 8.5, 1.3, P3), (3.6, 12.5, 1.8, P2)):
        out.append(box([1.45, ln, d], [x, -ln / 2, d / 2 - 0.3], c))
    return out + [box([0.35, 6.5, 0.3], [-0.6, -3.8, 1.35], OR, neon=True)]


def great_gate():
    """The board's golden gate over the camp: two stepped piers of gilded stone, notched shoulders, a broken lintel, orange glyphs."""
    out = []
    for s in (-1, 1):
        x = 10 * s
        out += [box([9, 2.4, 9], [x, 1.2, 0], SA3, collide=True), box([6.6, 9, 6.6], [x, 6.9, 0], BZ1, collide=True), box([7.6, 1.6, 7.6], [x, 12.2, 0], BZ3), box([5.8, 8, 5.8], [x, 17, 0], SA1, collide=True), box([7.2, 1.8, 7.2], [x, 21.8, 0], BZ1),
                box([2.2, 5, 2.2], [x + 3.9 * s, 8.5, 1.5], SA2), box([2, 3.4, 2], [x + 3.4 * s, 18, -1], BZ2), box([2.6, 2.6, 0.4], [x, 7.6, 3.4], DARK), box([1.5, 1.5, 0.4], [x, 7.6, 3.6], OR, neon=True),
                box([0.7, 4, 0.4], [x, 17, 3.0], OR, neon=True), box([4.4, 2.6, 4.4], [x + 0.6 * s, 28.2, 0], SA2)]
    return out + [box([25, 4, 6.4], [0, 24.6, 0], BZ1, collide=True), box([26.4, 0.9, 7.2], [0, 22.9, 0], BZ3), box([9, 2.6, 5.6], [-5, 27.9, 0], SA1), box([5, 2, 5], [5.4, 27.6, 0], BZ2), box([4, 3.4, 5], [-6, 30.6, 0], BZ1),
                  box([3.4, 3.4, 0.5], [0, 24.6, 3.3], DARK), box([2, 2, 0.5], [0, 24.6, 3.5], YEL, neon=True), box([1.4, 1.4, 0.4], [-6, 24.6, 3.3], OR, neon=True), box([1.4, 1.4, 0.4], [6, 24.6, 3.3], OR, neon=True),
                  box([2, 3, 2], [4, 21.2, 0.6], SA3), box([1.6, 2, 1.6], [-5.4, 21.6, -0.4], BZ2)]


def lava_fall_rim():
    """A lit rim for a lava fall's lip: bronze slab, ember blocks and two basalt stubs."""
    return [box([7, 0.8, 2.4], [0, 0.4, 0], P2, "Slate", collide=True), box([5, 0.4, 1.6], [0, 0.9, 0.2], OR2, neon=True), box([1.6, 1.8, 1.6], [-3.6, 0.9, 0], P1, "Slate", collide=True), box([1.4, 2.8, 1.4], [3.6, 1.4, 0], P3, "Slate", collide=True)]


def glow_rock():
    """Plum-grey boulder cluster with an orange seam."""
    return [box([4.2, 1.6, 3.6], [0, 0.8, 0], P2, "Slate", collide=True), box([3.0, 1.4, 2.6], [0.4, 2.2, 0], P1, "Slate", collide=True), box([2.4, 1.0, 2.0], [-1.6, 0.5, 2.4], P3, "Slate", collide=True),
            box([1.6, 0.9, 1.4], [2.4, 0.45, -2.2], P1, "Slate", collide=True), box([3.4, 0.2, 0.2], [0, 1.2, 1.85], OR, neon=True), box([0.2, 1.0, 0.2], [0.9, 2.2, 1.35], OR2, neon=True)]


_NEW = {
    "emberBasalt": {"color": "54444F", "sideColor": "41333E", "bodyColor": "3A2E42"},
    "emberCliff": {"color": "54444F", "sideColor": "41333E", "bodyColor": "3A2E42"},
    "volcanoRock": {"color": "584250", "sideColor": "503A48", "bodyColor": "3A2834"},
    "emberAsh": {"color": "66525A", "sideColor": "4E3D46", "bodyColor": "463844"},
    "emberCrust": {"color": "B8562C", "sideColor": "8A3E22", "bodyColor": "5E2A18"},
    "emberScorch": {"color": "A04428", "sideColor": "7A3220", "bodyColor": "4E2014"},
    "emberObsidian": {"color": "6A56A0", "sideColor": "4A3A78", "bodyColor": "2E2250"},
    "emberCaveFloor": {"color": "7A66B0", "sideColor": "5A4A88", "bodyColor": "3A2E5C"},
    "emberPath": {"color": "E0B484", "sideColor": "C09462", "bodyColor": "8A6440"},
    "emberBrick": {"top": "EmberPath", "side": "EmberPath", "body": "EmberPath", "color": "C79A6A", "sideColor": "A47C50", "bodyColor": "6E4E32", "material": "SmoothPlastic", "spawn": True},
    "emberRuinFloor": {"top": "EmberStone", "side": "EmberStone", "body": "EmberStone", "color": "BF9A6A", "sideColor": "9A7A4E", "bodyColor": "6A5034", "material": "Slate", "spawn": True},
    "emberGlowCrack": {"top": "EmberBasalt", "side": "EmberBasalt", "body": "EmberBasalt", "color": "E86A24", "sideColor": "B84A1C", "bodyColor": "6E2A12", "material": "Slate", "spawn": True},
}

import json
import pathlib
_BASE = json.loads((pathlib.Path(__file__).resolve().parent.parent / "kit.json").read_text())["kinds"]
KINDS = {k: ({**_BASE[k], **v} if k in _BASE else v) for k, v in _NEW.items()}

RECIPES = {
    "AshTree": {"boxes": ember_tree(0)},
    "EmberTreeB": {"boxes": ember_tree(1)},
    "EmberShrub": {"boxes": shrub()},
    "BasaltColumns": {"boxes": basalt((8, 11, 6, 9, 5), 0)},
    "BasaltSpires": {"boxes": basalt((22, 28, 17, 24, 14, 19, 11, 16), 1)},
    "BasaltLow": {"boxes": basalt((4, 5, 3, 6, 3), 2, True)},
    "CrystalRed": {"boxes": crystal_cluster(RED, RED2, PINK, 1.0)},
    "CrystalRedBig": {"boxes": crystal_cluster(RED, RED2, PINK, 1.9, 6), "light": {"color": "FF6A4A", "range": 26, "brightness": 1.4, "at": [0, 8, 0]}},
    "CrystalOrange": {"boxes": crystal_cluster(OR2, OR, YEL, 1.2, 5)},
    "CrystalPurple": {"boxes": crystal_cluster(PU1, PU2, PU3, 1.3, 6), "light": {"color": "B070FF", "range": 18, "brightness": 1.1, "at": [0, 4, 0]}},
    "EmberLantern": {"boxes": lantern(), "light": {"color": "FF9A40", "range": 24, "brightness": 1.6, "at": [0, 5.4, 0]}},
    "RedBanner": {"boxes": banner()},
    "ChainRail": {"boxes": chain_rail(3)},
    "MagmaBridge": {"boxes": bridge()},
    "LavaPool": {"boxes": lava_pool(), "light": {"color": "FF8A33", "range": 26, "brightness": 1.6, "at": [0, 1.4, 0]}},
    "ObsidianColumn": {"boxes": obsidian_spire(), "light": {"color": "B070FF", "range": 16, "brightness": 1.2, "at": [0, 3, 0]}},
    "RuinGate": {"boxes": ruin_gate()},
    "RingGate": {"boxes": ring_gate(), "light": {"color": "FF9A40", "range": 36, "brightness": 1.6, "at": [0, 17, 3]}},
    "RuinHall": {"boxes": ruin_hall(), "light": {"color": "FF8A33", "range": 30, "brightness": 1.5, "at": [0, 6, 5]}},
    "RuinPillar": {"boxes": ruin_pillar(9, 0)},
    "RuinPillarLow": {"boxes": ruin_pillar(5, 1)},
    "RuinWall": {"boxes": ruin_wall()},
    "CoolingVentStation": {"boxes": cooling_tower(), "light": {"color": "7FE8F0", "range": 40, "brightness": 2.0, "at": [0, 10, 0]}},
    "CampHut": {"boxes": camp_hut(), "light": {"color": "7FE8F0", "range": 24, "brightness": 1.4, "at": [0, 4, 9]}},
    "EruptionPlume": {"boxes": plume(), "light": {"color": "FF7A2A", "range": 40, "brightness": 2.0, "at": [0, 6, 0]}},
    "VolcanoFar": {"boxes": volcano_far()},
    "LavaFallS": {"boxes": lava_fall(9)},
    "LavaFallM": {"boxes": lava_fall(14)},
    "LavaFallL": {"boxes": lava_fall(16)},
    "LavaFallDown": {"boxes": lava_fall(21)},
    "LavaFallBack": {"boxes": lava_fall(22)},
    "LavaRim": {"boxes": lava_fall_rim()},
    "GlowRock": {"boxes": glow_rock()},
    "BasaltFace": {"hang": True, "boxes": basalt_face()},
    "GreatGate": {"boxes": great_gate(), "light": {"color": "FFB347", "range": 34, "brightness": 1.2, "at": [0, 14, 6]}},
}

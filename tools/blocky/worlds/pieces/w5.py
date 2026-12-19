"""Pearlreef's set pieces, after media/redesign-2026-12/design/concepts/preferred/05_Pearlreef.jpg: branching coral trees with lit tips, sea fans,
anemones, kelp ribbons, reef spires, shell arches, the pearl shell and the temple's crown, the round Reef Camp dome, glass observation domes,
coiled current tubes, bubble columns, jellyfish and the floating rings of the Trench Beacon. No land trees. Small scatter props are kept
cheap (7 to 14 boxes) so the parts go to the landmarks."""
import math

from shape import arc, box, turn

PINK, PINK2, PINK3 = "E8609F", "C4387F", "FFB4C4"
VIO, VIO2, VIO3 = "B070E8", "8250C8", "DDB0FF"
ORA, ORA2, ORA3 = "F27A50", "D0484F", "FFC48C"
GOLD, GOLD2 = "F5C04A", "D09A30"
CREAM, CREAM2, CREAM3 = "F2EEF4", "D9D4EA", "BFB8D0"
TEAL, TEAL2, TEAL3 = "3FC4B8", "2E9CB0", "7FE8E0"
BLUE, BLUE2, BLUE3 = "5FB4F0", "3F8AD0", "2E62B0"
DEEP, CYAN, WHITE = "245A8A", "7FF0E8", "FFFFFF"
K1, K2, K3, K4 = "3F7A2E", "5E9A34", "93B83A", "DCC83A"


def grow(x, y, ang, length, w, depth, cols, tip, out, spread=32.0, shrink=0.72, tilt=1.0):
    """One limb of a coral tree from (x, y) leaning `ang` degrees, then two children; the last limbs end in a lit tip."""
    a = math.radians(ang)
    cx, cy = x - math.sin(a) * length / 2, y + math.cos(a) * length / 2
    out.append(box([w, length, w], [cx, cy, 0], cols[min(depth, len(cols) - 1)], roll=round(ang % 360, 1)))
    tx, ty = x - math.sin(a) * length, y + math.cos(a) * length
    if depth > 0:
        grow(tx, ty, ang + spread * tilt, length * shrink, w * 0.76, depth - 1, cols, tip, out, spread, shrink, tilt)
        grow(tx, ty, ang - spread * 0.85 * tilt, length * shrink * 1.05, w * 0.76, depth - 1, cols, tip, out, spread, shrink, tilt)
    else:
        tz = min(w * 1.2, 0.9)
        out.append(box([tz, tz, tz], [tx, ty + tz * 0.3, 0], tip))


def coral_tree(cols, tip, h=9.0, depth=2, w=1.3, second=True, base="6A4A8C", spread=32.0):
    """A branching coral tree: a slate foot, a trunk, limbs that fork, a second plane turned across the first, lit tips."""
    out = [box([w * 2.4, 1.0, w * 2.4], [0, 0.5, 0], base, "Slate")]
    grow(0, 0.8, 0, h * 0.42, w, depth, cols, tip, out, spread)
    if second:
        side = []
        grow(0, 0.8 + h * 0.2, 14, h * 0.3, w * 0.8, max(0, depth - 1), cols, tip, side, spread + 6)
        out += turn(side, yaw=78)
    return out


def sea_fan(c1, c2, tip, h=4.6):
    """A fan: a stalk and five slats opening like a hand, the tips lit."""
    out = [box([1.6, 0.8, 1.2], [0, 0.4, 0], "4A3A8C", "Slate"), box([0.7, 1.4, 0.6], [0, 1.4, 0], c1)]
    for k, ang in enumerate((-44, -22, 0, 22, 44)):
        a = math.radians(ang)
        ln = h * (1.0 if k == 2 else 0.88)
        bx, by = 0.0, 1.9
        out.append(box([0.9, ln, 0.5], [bx - math.sin(a) * ln / 2, by + math.cos(a) * ln / 2, 0], (c1, c2, c1, c2, c1)[k], roll=ang % 360))
        out.append(box([0.6, 0.6, 0.6], [bx - math.sin(a) * ln, by + math.cos(a) * ln + 0.2, 0], tip))
    return out


def anemone(c1, c2, tip):
    out = [box([2.2, 0.9, 2.2], [0, 0.45, 0], "6A4AA8", "Slate"), box([1.4, 0.8, 1.4], [0, 1.2, 0], c1)]
    for k, ang in enumerate((0, 72, 144, 216, 288)):
        r, y = 0.55, 1.6
        leanr = 24
        t = math.radians(ang)
        part = [box([0.5, 2.6, 0.5], [0, 1.3, 0], (c1, c2)[k % 2], roll=leanr), box([0.6, 0.6, 0.6], [-math.sin(math.radians(leanr)) * 2.6, math.cos(math.radians(leanr)) * 2.6 + 0.1, 0], c2)]
        out += turn(part, yaw=ang, at=(math.cos(t) * r, y, -math.sin(t) * r))
    out.append(box([1.0, 1.2, 1.0], [0, 2.1, 0], "FFC24A", "Neon", neon=True))
    return out


def kelp(h_seg=2.4, n=6):
    """A kelp ribbon: wide flat segments that sway left and right, three greens, a yellow tip."""
    out = [box([2.4, 0.8, 1.8], [0, 0.4, 0], "2E5C6A", "Slate")]
    for k in range(n):
        out.append(box([2.1 - 0.2 * k, h_seg * 1.12, 0.7], [(0.22 if k % 2 else -0.22), 0.8 + h_seg * (k + 0.5), 0], (K1, K2, K3, K2, K3, K4)[k], roll=(4 if k % 2 else -4)))
    out.append(box([0.95, h_seg * 1.5, 0.45], [1.5, 0.8 + h_seg * 2.3, 0.1], K3, roll=-34.0))  # a side leaf, so it reads as a plant and not a stick
    return out


def ring_h(radius, y, count, size, color, material="Neon", **kw):
    """Blocks round a flat ring (in the XZ plane), each turned to the tangent."""
    out = []
    for k in range(count):
        t = 2 * math.pi * k / count
        out.append(box(size, [radius * math.cos(t), y, radius * math.sin(t)], color, material, yaw=(-(math.degrees(t) + 90)) % 360, **kw))
    return out


def giant(cols, tip, base):
    """The board's big branching coral tree (about 24 studs): a fat forked trunk, four forks deep, lit tips."""
    return coral_tree(cols, tip, h=20.0, depth=3, w=3.0, second=True, base=base, spread=30.0)


def spire(c1, c2, c3, crown, tip, h=14.0):
    """A reef spire: stacked, leaning blocks in three tones, a coral cap and a lit tip."""
    out, y = [box([7.0, 1.6, 6.0], [0, 0.8, 0], c3, "Slate", collide=True)], 1.6
    widths = ((5.6, 5.0), (4.8, 4.4), (4.2, 3.8), (3.4, 3.2), (2.6, 2.4))
    for k, (w, d) in enumerate(widths):
        hh = (h - 1.6) / len(widths)
        out.append(box([w, hh, d], [0.35 * (k % 2) - 0.2, y + hh / 2, 0.25 * (k % 3 - 1)], (c1, c2, c1, c2, c1)[k], "Slate", collide=True))
        y += hh
    out += [box([3.2, 0.8, 3.0], [0, y + 0.4, 0], crown), box([1.6, 2.2, 1.6], [0.2, y + 1.9, 0], crown), box([0.9, 0.9, 0.9], [0.2, y + 3.3, 0], tip, "Neon", neon=True)]
    out += [box([1.4, 3.6, 1.2], [-3.0, 2.4, 0.4], crown, roll=18.0), box([0.8, 0.8, 0.8], [-3.6, 4.4, 0.4], tip, "Neon", neon=True)]
    return out


def shell_arch():
    """A gateway of pale shell blocks banded pink and lilac, an arched lintel, a lit pearl keystone and coral on its feet."""
    out = []
    for s in (-1, 1):
        for k, (w, c) in enumerate(((2.6, CREAM3), (2.2, CREAM), (2.4, PINK3), (2.2, CREAM), (2.0, CREAM2))):
            y0 = (0.0, 1.0, 2.6, 4.6, 6.0)[k]
            h = (1.0, 1.6, 2.0, 1.4, 1.0)[k]
            out.append(box([w, h, 2.4], [5.0 * s, y0 + h / 2, 0], c, "SmoothPlastic", collide=(k < 4)))
    out += arc(5.0, (0, 6.6, 0), 0, 180, 9, [2.0, 2.0, 2.4], [CREAM, PINK3, CREAM2, "F2C6E8", CREAM], "SmoothPlastic")
    out += [box([1.4, 1.4, 1.4], [0, 12.0, 0], CREAM3), box([1.0, 1.0, 1.0], [0, 13.1, 0], WHITE, "Neon", neon=True), box([2.4, 0.8, 2.8], [-5.2, 7.0, 0], GOLD), box([2.4, 0.8, 2.8], [5.2, 7.0, 0], GOLD)]
    out += [box([1.0, 2.4, 1.0], [-6.8, 1.2, 1.0], PINK, roll=10.0), box([0.8, 0.8, 0.8], [-7.1, 2.6, 1.0], ORA3, "Neon", neon=True), box([1.0, 2.0, 1.0], [6.8, 1.0, -1.0], VIO, roll=-12.0), box([0.8, 0.8, 0.8], [7.1, 2.2, -1.0], CYAN, "Neon", neon=True)]
    return out


def giant_shell():
    """The pearl shell: a deep lower valve, a pink glowing inside, a fan of nine ribs rising behind, gold rim lights and the great pearl."""
    out = [box([7.0, 1.2, 5.6], [0, 0.6, 0], CREAM2, collide=True), box([6.2, 1.0, 5.0], [0, 1.7, 0.1], CREAM), box([5.0, 0.8, 4.2], [0, 2.5, 0.1], PINK3),
           box([4.6, 0.5, 3.8], [0, 2.9, 0.3], "FF8FC8", "Neon", neon=True), box([7.4, 0.5, 1.0], [0, 2.4, 2.6], GOLD), box([1.2, 1.2, 1.2], [-3.4, 0.6, 3.0], CREAM3), box([1.2, 1.2, 1.2], [3.4, 0.6, 3.0], CREAM3)]
    for k, ang in enumerate((-64, -48, -32, -16, 0, 16, 32, 48, 64)):
        a = math.radians(ang)
        ln = 4.6 - 0.5 * (abs(ang) // 30)
        bx, by = 0.0, 2.6
        out.append(box([1.5, ln, 0.9], [bx - math.sin(a) * (ln / 2 + 0.6), by + math.cos(a) * (ln / 2 + 0.6), -1.6], (CREAM, PINK3, CREAM2, "F2C6E8")[k % 4], roll=ang % 360))
        out.append(box([0.9, 0.5, 1.0], [bx - math.sin(a) * (ln + 0.8), by + math.cos(a) * (ln + 0.8), -1.6], GOLD, "Neon", neon=True))
    out += [box([2.0, 2.0, 2.0], [0, 3.8, 0.3], WHITE, "Neon", neon=True), box([1.0, 1.0, 1.0], [-2.0, 3.2, 0.9], "FFE9F6", "Neon", neon=True), box([0.8, 0.8, 0.8], [2.1, 3.1, 1.0], "FFE9F6", "Neon", neon=True)]
    return out


def temple_crown():
    """The Pearl Temple's crown, standing on its roof: a ring of eight slim pillars round the pearl, a gold beam and a stepped blue-and-cream dome with gold ribs and a lit finial."""
    out = []
    for k in range(8):
        t = math.radians(45 * k + 22.5)
        out += [box([1.0, 5.2, 1.0], [3.6 * math.cos(t), 2.6, 3.6 * math.sin(t)], (CREAM, CREAM2)[k % 2]), box([1.4, 0.6, 1.4], [3.6 * math.cos(t), 5.5, 3.6 * math.sin(t)], GOLD)]
    out += [box([9.6, 0.8, 9.6], [0, 6.1, 0], GOLD), box([8.8, 0.8, 8.8], [0, 6.9, 0], CREAM)]
    for k, (w, c) in enumerate(((8.4, BLUE), (7.2, CREAM), (6.0, BLUE2), (4.8, CREAM), (3.6, BLUE), (2.4, GOLD))):
        out.append(box([w, 1.1, w], [0, 7.8 + 1.1 * k, 0], c))
    out += [box([1.0, 1.8, 1.0], [0, 15.0, 0], GOLD), box([0.8, 0.8, 0.8], [0, 16.2, 0], WHITE, "Neon", neon=True)]
    for x, z in ((4.3, 0), (-4.3, 0), (0, 4.3), (0, -4.3)):
        out.append(box([0.5 if x else 5.4, 2.0, 5.4 if x else 0.5], [x * 1.04, 8.4, z * 1.04], GOLD))
        out.append(box([0.9, 0.9, 0.9], [x * 1.08, 10.0, z * 1.08], CYAN, "Neon", neon=True))
    return out


def temple_spire():
    out = [box([3.2, 1.0, 3.2], [0, 0.5, 0], CREAM3), box([2.2, 6.0, 2.2], [0, 4.0, 0], CREAM), box([2.6, 0.7, 2.6], [0, 3.2, 0], GOLD), box([2.6, 0.7, 2.6], [0, 6.8, 0], GOLD),
           box([3.0, 1.2, 3.0], [0, 7.6, 0], TEAL), box([2.0, 1.2, 2.0], [0, 8.8, 0], BLUE), box([1.2, 1.8, 1.2], [0, 10.3, 0], GOLD), box([0.8, 0.8, 0.8], [0, 11.6, 0], WHITE, "Neon", neon=True)]
    out += [box([0.4, 1.6, 0.6], [1.15, 4.5, 0], CYAN, "Neon", neon=True), box([0.4, 1.6, 0.6], [-1.15, 4.5, 0], CYAN, "Neon", neon=True)]
    return out


def pavilion():
    """A small shell pavilion: four slim columns, a gold-trimmed floor and a stepped aqua dome with a pearl."""
    out = [box([6.4, 0.6, 6.4], [0, 0.3, 0], CREAM3, collide=True), box([5.6, 0.5, 5.6], [0, 0.85, 0], CREAM)]
    for x in (-2.2, 2.2):
        for z in (-2.2, 2.2):
            out += [box([0.9, 4.4, 0.9], [x, 3.3, z], CREAM, collide=True), box([1.3, 0.5, 1.3], [x, 5.7, z], GOLD)]
    out += [box([6.4, 0.7, 6.4], [0, 6.2, 0], GOLD), box([5.2, 1.0, 5.2], [0, 7.0, 0], TEAL), box([3.8, 1.0, 3.8], [0, 8.0, 0], BLUE), box([2.4, 1.0, 2.4], [0, 9.0, 0], CREAM), box([1.0, 1.0, 1.0], [0, 10.1, 0], "FFE9F6", "Neon", neon=True)]
    out.append(box([1.4, 1.4, 1.4], [0, 2.0, 0], PINK3, "Neon", neon=True))
    return out


def camp_dome():
    """Reef Camp's round hall: a cream drum banded in blue and gold, ringed portholes lit cyan, a gold-and-cream stepped dome, a door, lamps."""
    out = [box([17, 0.8, 17], [0, 0.4, 0], CREAM3, "Slate", collide=True)]
    for z in (-7.0, 7.0):
        for dx in ((-4.5, 4.5) if z > 0 else (0.0,)):
            out.append(box([5.0 if z > 0 else 14.0, 6.0, 1.6], [dx, 3.8, z], CREAM, collide=True))
    for x in (-7.0, 7.0):
        out.append(box([1.6, 6.0, 14.0], [x, 3.8, 0], CREAM, collide=True))
    for x in (-6.4, 6.4):
        for z in (-6.4, 6.4):
            out.append(box([3.0, 6.6, 3.0], [x, 3.9, z], CREAM2, collide=True))
    out += [box([15.4, 0.7, 1.9], [0, 1.2, -7.0], BLUE), box([15.4, 0.7, 1.9], [0, 6.4, -7.0], GOLD), box([1.9, 0.7, 15.4], [-7.0, 1.2, 0], BLUE), box([1.9, 0.7, 15.4], [7.0, 1.2, 0], BLUE),
            box([1.9, 0.7, 15.4], [-7.0, 6.4, 0], GOLD), box([1.9, 0.7, 15.4], [7.0, 6.4, 0], GOLD), box([2.0, 0.6, 2.0], [0, 1.0, 7.0], GOLD), box([4.0, 0.7, 2.0], [0, 6.4, 7.0], GOLD),
            box([1.2, 5.4, 0.5], [-2.2, 3.5, 7.5], GOLD2), box([1.2, 5.4, 0.5], [2.2, 3.5, 7.5], GOLD2)]
    for x in (-3.6, 0.0, 3.6):
        out += [box([1.9, 1.9, 0.3], [x, 4.0, -7.9], GOLD), box([1.4, 1.4, 0.4], [x, 4.0, -7.9], CYAN, "Neon", neon=True)]
    for z in (-3.4, 3.4):
        for x in (-7.9, 7.9):
            out += [box([0.3, 1.9, 1.9], [x, 4.0, z], GOLD), box([0.4, 1.4, 1.4], [x, 4.0, z], CYAN, "Neon", neon=True)]
    for k, (w, c) in enumerate(((15.4, GOLD), (14.0, CREAM), (12.4, BLUE2), (10.8, GOLD), (9.0, CREAM), (7.2, BLUE), (5.2, GOLD), (3.2, CREAM))):
        out.append(box([w, 1.1, w], [0, 7.5 + 1.1 * k, 0], c))
    out += [box([1.0, 2.0, 1.0], [0, 17.0, 0], GOLD), box([1.0, 1.0, 1.0], [0, 18.5, 0], WHITE, "Neon", neon=True)]
    for x, z in ((0, 6.8), (0, -6.8), (6.8, 0), (-6.8, 0)):
        out.append(box([0.7 if x == 0 else 0.5, 1.2, 0.5 if x == 0 else 0.7], [x * 0.5, 9.0, z * 0.5], GOLD2))
    for x in (-5.5, 5.5):
        out += [box([0.4, 3.6, 0.4], [x, 2.6, 8.8], "7C4D2C", "Wood"), box([1.1, 1.1, 1.1], [x, 4.8, 8.8], "FFD36B", "Neon", neon=True)]
    out += [box([0.4, 6.0, 0.4], [-8.9, 3.8, 6.0], "7C4D2C", "Wood"), box([2.2, 3.0, 0.2], [-8.9, 5.3, 7.3], "5B3FA8"), box([0.7, 0.7, 0.3], [-8.9, 5.5, 7.5], CREAM)]
    return out


def obs_dome():
    """A glass observation dome: a cream ring, stepped glass shells, gold ribs, a lit core and a lamp."""
    out = [box([11.0, 0.8, 11.0], [0, 0.4, 0], CREAM3, "Slate", collide=True), box([9.6, 0.8, 9.6], [0, 1.2, 0], GOLD)]
    for k, (w, c) in enumerate(((9.0, "BFF4FF"), (8.2, "A6EEFA"), (7.0, "BFF4FF"), (5.6, "A6EEFA"), (4.0, "BFF4FF"), (2.4, "A6EEFA"))):
        out.append(box([w, 1.2, w], [0, 2.2 + 1.2 * k, 0], c, "Glass", collide=(k < 2)))
    for x, z, sx, sz in ((4.6, 0, 0.35, 8.0), (-4.6, 0, 0.35, 8.0), (0, 4.6, 8.0, 0.35), (0, -4.6, 8.0, 0.35)):
        out.append(box([sx, 4.2, sz], [x, 4.0, z], GOLD))
    out += [box([2.0, 2.0, 2.0], [0, 3.6, 0], PINK3, "Neon", neon=True), box([1.0, 1.4, 1.0], [0, 9.8, 0], GOLD), box([0.7, 0.7, 0.7], [0, 10.9, 0], WHITE, "Neon", neon=True)]
    out += [box([3.0, 2.6, 0.6], [0, 1.6, 5.6], CREAM, collide=True), box([1.6, 1.8, 0.7], [0, 1.4, 5.7], TEAL)]
    return out


def current_tube():
    """A current tube: eight-sided see-through-blue rings swept along a low S over the reef, cream flanges between them."""
    out = []
    pts = [(-12, 4.2, 3.2, 62), (-8, 4.4, 1.2, 70), (-4, 5.0, 0, 84), (0, 5.8, -0.2, 96), (4, 6.6, 0.4, 104), (8, 7.4, 1.8, 112), (12, 8.2, 3.8, 120)]
    for k, (x, y, z, yaw) in enumerate(pts):
        c, hi = (("3FC4E8", "8FEAF6"), ("5AD4F0", "B4F2FA"))[k % 2]
        seg = [box([3.0, 5.4, 3.6], [0, 0, 0], c), box([5.4, 3.0, 3.6], [0, 0, 0], c), box([4.4, 4.4, 3.5], [0, 0, 0], hi), box([2.6, 0.3, 3.0], [0, 2.75, 0], "E8FCFF", "Neon", neon=True)]
        seg += [box([3.4, 6.0, 0.6], [0, 0, 1.9], CREAM2), box([6.0, 3.4, 0.6], [0, 0, 1.9], CREAM)]
        out += turn(seg, yaw=yaw, at=(x, y, z))
    return out + [box([2.6, 3, 2.6], [-8, 1.2, 1.2], BLUE2, collide=True), box([2.6, 5, 2.6], [8, 2.2, 1.8], BLUE2, collide=True), box([4, 1, 4], [-8, 0.4, 1.2], "3A4A8C"), box([4, 1, 4], [8, 0.4, 1.8], "3A4A8C")]


def giant_anemone(dark, mid, light, core):
    """The board's foreground bloom: two rings of stepped petals opening from a lit heart."""
    out = [box([5, 1.2, 5], [0, 0.6, 0], "4A3A8C"), box([3.6, 1.2, 3.6], [0, 1.6, 0], dark), box([1.8, 3.4, 1.8], [0, 3.4, 0], core, "Neon", neon=True)]
    for k in range(8):
        a, ln = k * 45, (5.4 if k % 2 else 6.8)
        petal = [box([1.5, ln * 0.6, 1.0], [0, ln * 0.3, 0], dark if k % 2 else mid, roll=0), box([1.3, ln * 0.4, 0.9], [0, ln * 0.78, 0], mid if k % 2 else light), box([1.0, 0.9, 0.8], [0, ln + 0.3, 0], light)]
        out += turn(turn(petal, roll=38 if k % 2 else 22), yaw=a, at=(-0.9 * math.cos(math.radians(a)), 1.6, 0.9 * math.sin(math.radians(a))))
    return out


def reef_drape(kind=0):
    """Hangs from a shelf's lip: a thick moss roll, coral sprouting on it, weed strands down the navy rock."""
    a, b, c = ((PINK2, PINK, PINK3), (ORA2, ORA, ORA3), (VIO2, VIO, VIO3))[kind]
    return [box([4.6, 0.9, 1.5], [0, 0.2, -0.3], "2FA89A"), box([2.6, 1.1, 0.9], [0.7, -0.7, -0.2], "1F8A86"), box([0.8, 5.4, 0.4], [-1.7, -2.8, -0.3], K2), box([0.7, 3.6, 0.4], [-0.6, -2.0, -0.3], "2FA89A"), box([0.7, 6.8, 0.4], [1.7, -3.6, -0.3], K1),
            box([0.9, 1.8, 0.9], [-1.2, 1.5, -0.6], a), box([1.9, 1.0, 1.4], [-1.2, 2.6, -0.6], b), box([1.1, 0.8, 1.1], [-1.1, 3.5, -0.6], c), box([1.3, 1.1, 1.1], [1.2, 1.2, -0.5], b), box([0.9, 0.8, 0.9], [1.2, 2.1, -0.5], c)]


def bubble_vent():
    out = [box([4.4, 0.8, 4.4], [0, 0.4, 0], "3A4A8C", "Slate"), box([3.0, 0.9, 3.0], [0, 1.2, 0], "5C6CB0", "Slate"), box([1.8, 0.4, 1.8], [0, 1.8, 0], CYAN, "Neon", neon=True),
           box([1.2, 1.4, 0.4], [1.9, 1.2, 0], VIO3, collide=False, roll=-30.0), box([1.2, 1.4, 0.4], [-1.9, 1.1, 0], PINK3, roll=30.0)]
    for k, (x, y, z, s) in enumerate(((0.2, 2.8, 0.1, 0.9), (-0.5, 4.4, -0.2, 0.6), (0.5, 6.2, 0.2, 1.0), (-0.3, 8.1, -0.1, 0.65), (0.4, 10.2, 0.1, 1.1), (-0.5, 12.4, 0.2, 0.7), (0.2, 14.8, -0.2, 1.2), (-0.1, 17.4, 0.1, 0.8))):
        out.append(box([s, s, s], [x, y, z], (WHITE, "BFF4FF")[k % 2], "Neon", neon=True))
    return out


def jelly(c1, c2):
    out = [box([4.0, 0.8, 4.0], [0, 0.4, 0], c1, "Neon", neon=True), box([3.2, 1.0, 3.2], [0, 1.3, 0], c2, "Neon", neon=True), box([2.0, 0.8, 2.0], [0, 2.2, 0], c1, "Neon", neon=True)]
    for x, z, ln in ((-1.2, -1.2, 3.4), (1.2, -1.2, 2.6), (-1.2, 1.2, 2.8), (1.2, 1.2, 3.6), (0, 0, 2.2)):
        out.append(box([0.35, ln, 0.35], [x, -ln / 2, z], c2, "Neon", neon=True))
    return out


def fish(c):
    out = []
    for x, y, z in ((0, 0, 0), (3, 1.2, 2), (-2.5, -0.8, 3), (1.5, 2, -3), (-3, 1.5, -1.5)):
        out += [box([1.4, 0.8, 0.5], [x, y, z], c), box([0.6, 0.9, 0.3], [x - 0.9, y, z], ORA3), box([0.35, 0.35, 0.55], [x + 0.45, y + 0.15, z], WHITE)]
    return out


def trench_rings():
    """The Trench Beacon's floating runes: three flat rings of violet light at different heights and a few drifting sparks."""
    out = ring_h(6.4, 6.0, 12, [2.6, 0.5, 0.7], "C77DFF") + ring_h(5.2, 15.0, 12, [2.2, 0.45, 0.6], "E0A8FF") + ring_h(4.0, 24.0, 10, [2.0, 0.4, 0.55], "C77DFF")
    out += ring_h(7.6, 10.5, 6, [0.8, 0.8, 0.8], "FFFFFF") + ring_h(6.2, 19.5, 5, [0.7, 0.7, 0.7], "E0A8FF")
    return out


def bloom_tree(cols, h=16.0, base="6A4A8C"):
    """The board's coral tower: a thick forked trunk that ends in stepped clumps of blocks, dark under, light on top."""
    dark, mid, light = cols
    out = [box([5.2, 1.0, 5.2], [0, 0.5, 0], base, "Slate"), box([2.4, h * 0.45, 2.4], [0, h * 0.225, 0], dark, collide=True), box([1.8, h * 0.42, 1.8], [2.2, h * 0.55, 0.4], dark, roll=-28.0),
           box([1.8, h * 0.4, 1.8], [-2.2, h * 0.54, -0.4], dark, roll=28.0), box([1.6, h * 0.34, 1.6], [0.2, h * 0.58, 0], mid)]
    for x, y, z, w in ((4.6, 0.74, 0.9, 4.6), (-4.6, 0.72, -0.9, 4.8), (0.2, 0.86, 0, 5.4), (1.2, 0.64, 3.6, 3.4), (-1.4, 0.62, -3.6, 3.4)):
        out += [box([w, w * 0.42, w * 0.72], [x, h * y, z], dark), box([w * 0.72, w * 0.42, w], [x, h * y + 0.4, z], mid), box([w * 0.6, w * 0.3, w * 0.6], [x + 0.2, h * y + w * 0.36, z], light)]
    return out


RECIPES = {
    "CoralFanPink": {"boxes": coral_tree((PINK2, PINK, PINK, PINK3), ORA3, h=8.0, w=1.8, base="6A4A8C")},
    "CoralFanViolet": {"boxes": coral_tree((VIO2, VIO, VIO, VIO3), PINK3, h=8.6, w=1.8, base="4A3A8C")},
    "CoralFanGold": {"boxes": coral_tree((ORA2, ORA, ORA, ORA3), "FFF3A0", h=7.6, w=1.8, base="8C5A3C")},
    "SeaFan": {"boxes": sea_fan(VIO, VIO3, CYAN)},
    "SeaFanPink": {"boxes": sea_fan(PINK, PINK3, "FFE15A", 5.4)},
    "Anemone": {"boxes": anemone(PINK, PINK3, "FFE15A")},
    "KelpStalk": {"boxes": kelp()},
    "KelpTall": {"boxes": kelp(3.0, 6)},
    "CoralGiantPink": {"boxes": giant((PINK2, PINK2, PINK, PINK), ORA3, "6A4A8C")},
    "CoralGiantViolet": {"boxes": giant((VIO2, VIO2, VIO, VIO), PINK3, "4A3A8C")},
    "CoralGiantOrange": {"boxes": giant((ORA2, ORA2, ORA, ORA), "FFF3A0", "8C5A3C")},
    "ReefSpireTeal": {"boxes": spire(TEAL, TEAL2, BLUE2, PINK, ORA3, 15.0)},
    "ReefSpireBlue": {"boxes": spire(BLUE, BLUE2, BLUE3, VIO, PINK3, 19.0)},
    "ShellArch": {"boxes": shell_arch(), "light": {"color": "FFD6F0", "range": 14, "brightness": 0.9, "at": [0, 11.5, 2]}},
    "GiantClam": {"boxes": giant_shell(), "light": {"color": "FFD6F0", "range": 20, "brightness": 1.8, "at": [0, 3.8, 1.5]}},
    "PearlCrown": {"boxes": temple_crown(), "light": {"color": "BFF4FF", "range": 30, "brightness": 1.4, "at": [0, 8, 0]}},
    "TempleSpire": {"boxes": temple_spire()},
    "ShellPavilion": {"boxes": pavilion()},
    "ReefCampDome": {"boxes": camp_dome(), "light": {"color": "FFC46B", "range": 22, "brightness": 1.3, "at": [0, 5.0, 8.0]}},
    "ObservationDome": {"boxes": obs_dome(), "light": {"color": "BFF4FF", "range": 16, "brightness": 1.0, "at": [0, 4, 0]}},
    "CurrentTube": {"boxes": current_tube()},
    "BubbleVent": {"boxes": bubble_vent(), "light": {"color": "7FE8FF", "range": 14, "brightness": 1.0, "at": [0, 4.0, 0]}},
    "JellyViolet": {"boxes": jelly("C77DFF", "F0C8FF")},
    "JellyPink": {"boxes": jelly("FF8FD0", "FFD0EC")},
    "FishShoal": {"boxes": fish("FFB03C")},
    "FishShoalBlue": {"boxes": fish("5FD8FF")},
    "PearlLantern": {"boxes": trench_rings(), "light": {"color": "C77DFF", "range": 60, "brightness": 2.6, "at": [0, 14, 0]}},
}

KINDS = {
    "coralRock": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "3A8CD0", "sideColor": "2C68B4", "bodyColor": "234C96", "material": "Slate", "spawn": True},
    "coralTop": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "3FD4C4", "sideColor": "2A92B8", "bodyColor": "225C9C", "material": "Slate", "spawn": True},
    "beaconDark": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "30286A", "sideColor": "261F54", "bodyColor": "1C1740", "material": "Slate", "spawn": False},
    "beaconRune": {"top": "ReefPearl", "side": "ReefPearl", "body": "ReefPearl", "color": "C77DFF", "sideColor": "C77DFF", "bodyColor": "C77DFF", "material": "Neon", "spawn": False, "tint": False},
    "domeBlue": {"top": "ReefPearl", "side": "ReefPearl", "body": "ReefPearl", "color": "4F8CE0", "sideColor": "3C6CC0", "bodyColor": "3C6CC0", "material": "SmoothPlastic", "spawn": False},
}


# --- second pass: true colours, a pearl temple front, a canvas tent, small coral clumps, tiny bubbles ---------------------------------------

SH1, SH2 = "FF9DB8", "FFD9C9"   # shell fan: pink to peach


def shell_fan(r, base_y, z, ribs=11):
    """A big scallop fan of `ribs` ribs rising from (0, base_y) with radius r, pink at the edges to peach in the middle."""
    out = []
    for k in range(ribs):
        ang = -66 + 132 * k / (ribs - 1)
        a = math.radians(ang)
        ln = r * (0.78 + 0.22 * math.cos(math.radians(ang * 1.3)))
        c = SH1 if abs(ang) > 40 else (SH2 if abs(ang) < 14 else "FFBDC0")
        out.append(box([r * 0.2, ln, 1.0], [-math.sin(a) * (ln / 2 + 0.6), base_y + math.cos(a) * (ln / 2 + 0.6), z], c, roll=ang % 360))
        out.append(box([r * 0.17, 0.7, 1.1], [-math.sin(a) * (ln + 0.9), base_y + math.cos(a) * (ln + 0.9), z], GOLD))
    return out


def temple_front():
    """The Pearl Temple's second front, seen from the spawn: stepped pearl stairs, a gold-trimmed colonnade, two sky-capped towers, a stepped
    pediment under a great blue-capped dome and, in the middle, a pink pearl shell fan about 16 studs wide lit from inside."""
    out = []
    for k in range(4):
        out.append(box([30 - 2 * k, 0.8, 2.0], [0, 0.4 + 0.8 * k, 14 - 2 * k], (CREAM, CREAM2)[k % 2], collide=True))
    out += [box([50, 0.8, 16], [0, 3.2, -1], CREAM, collide=True), box([50.6, 0.5, 16.6], [0, 2.8, -1], GOLD)]
    out += [box([42, 17, 2.4], [0, 12.1, -8.4], CREAM2, collide=True), box([42.4, 0.7, 2.8], [0, 5.0, -8.4], GOLD), box([42.4, 0.7, 2.8], [0, 14.5, -8.4], GOLD), box([42.4, 0.7, 2.8], [0, 19.5, -8.4], GOLD)]
    for sx in (-1, 1):
        for x in (12.5, 17.5, 22.5):
            out += [box([3.6, 0.9, 3.6], [sx * x, 4.05, 4], GOLD2), box([2.6, 11.4, 2.6], [sx * x, 10.2, 4], (CREAM, CREAM2)[int(x) % 2], collide=True), box([3.6, 1.0, 3.6], [sx * x, 16.4, 4], GOLD)]
    out += [box([52, 1.8, 10], [0, 17.9, 0], CREAM), box([52.6, 0.5, 10.6], [0, 16.9, 0], GOLD), box([52.6, 0.5, 10.6], [0, 19.0, 0], GOLD)]
    for k, (w, c) in enumerate(((34, CREAM2), (27, GOLD), (21, CREAM), (15, GOLD), (9, CREAM2))):
        out.append(box([w, 1.5, 7.0 - k * 0.8], [0, 20.5 + 1.5 * k, 0], c))
    out += [box([11, 3.4, 11], [0, 29.7, -2], CREAM), box([12, 0.7, 12], [0, 27.8, -2], GOLD)]
    for k, (w, c) in enumerate(((10, BLUE), (8.4, CREAM), (6.8, BLUE), (5.2, CREAM), (3.6, BLUE))):
        out.append(box([w, 1.2, w], [0, 32.0 + 1.2 * k, -2], c))
    out += [box([1.2, 2.4, 1.2], [0, 38.6, -2], GOLD), box([0.8, 0.8, 0.8], [0, 40.2, -2], "FFF6D0", "Neon", neon=True)]
    for sx in (-1, 1):
        x = sx * 28
        out += [box([7, 1.2, 7], [x, 1.8, -2], CREAM3, collide=True), box([6, 22, 6], [x, 13.0, -2], CREAM, collide=True), box([6.6, 0.8, 6.6], [x, 6.0, -2], GOLD), box([6.6, 0.8, 6.6], [x, 14.0, -2], GOLD),
                box([6.6, 0.8, 6.6], [x, 22.0, -2], GOLD), box([1.4, 2.4, 0.5], [x, 10.0, 1.2], "FFD36B", "Neon", neon=True), box([1.4, 2.4, 0.5], [x, 18.0, 1.2], "FFD36B", "Neon", neon=True)]
        for k, (w, c) in enumerate(((7.4, BLUE), (6.0, CREAM), (4.6, BLUE), (3.2, BLUE2))):
            out.append(box([w, 1.1, w], [x, 24.0 + 1.1 * k, -2], c))
        out += [box([1.0, 2.2, 1.0], [x, 28.5, -2], GOLD), box([0.7, 0.7, 0.7], [x, 29.9, -2], "FFF6D0", "Neon", neon=True)]
    for sx in (-1, 1):
        out += [box([0.5, 3.4, 0.5], [sx * 9.5, 5.4, 8.5], "7C4D2C", "Wood"), box([1.2, 1.2, 1.2], [sx * 9.5, 7.6, 8.5], "FFD36B", "Neon", neon=True)]
    # the shell on its own pearl dais
    out += [box([21, 0.9, 9], [0, 4.0, -1.5], CREAM2, collide=True), box([18, 0.9, 7.6], [0, 4.9, -1.5], CREAM), box([14, 0.9, 6.2], [0, 5.8, -1.6], CREAM2)]
    out += [box([11.5, 1.4, 5.0], [0, 7.0, -1.8], "F2C6D2"), box([9.5, 1.0, 4.2], [0, 8.2, -1.8], SH2), box([8.0, 0.5, 3.4], [0, 8.9, -1.4], "FF9DB8", "Neon", neon=True), box([2.4, 2.4, 2.4], [0, 10.3, -1.0], "FFF0F6", "Neon", neon=True)]
    out += shell_fan(7.6, 8.4, -3.8)
    return out


def tent():
    """Reef Camp's canvas tent: wood decking on posts, a barrel-vaulted tent of cream and gold panels over a wood frame, a rounded back, lit
    windows and a lantern at the door. Faces +Z."""
    out = [box([16, 0.8, 18], [0, 1.4, 0], "A8703F", "WoodPlanks", collide=True), box([16.4, 0.5, 0.6], [0, 1.0, 9.1], "7C4D2C", "Wood"), box([16.4, 0.5, 0.6], [0, 1.0, -9.1], "7C4D2C", "Wood")]
    for x in (-7, 0, 7):
        for z in (-8, 0, 8):
            out.append(box([0.8, 1.2, 0.8], [x, 0.6, z], "7C4D2C", "Wood"))
    for k in range(5):
        z = -5.6 + 2.8 * k
        c = (CREAM, GOLD)[k % 2]
        out += [box([10.0, 3.6, 2.7], [0, 3.6, z], c, collide=True), box([8.2, 1.6, 2.7], [0, 6.2, z], c), box([5.4, 1.4, 2.7], [0, 7.7, z], (GOLD, CREAM)[k % 2]), box([2.6, 1.0, 2.7], [0, 8.9, z], c)]
    for z in (-7.0, -4.2, -1.4, 1.4, 4.2, 7.0):
        out += [box([10.4, 0.4, 0.35], [0, 5.5, z], "7C4D2C", "Wood"), box([0.4, 3.9, 0.35], [-5.1, 3.6, z], "7C4D2C", "Wood"), box([0.4, 3.9, 0.35], [5.1, 3.6, z], "7C4D2C", "Wood")]
    out += [box([8.6, 3.2, 1.8], [0, 3.4, -8.2], CREAM, collide=True), box([6.2, 1.6, 1.4], [0, 5.8, -8.6], GOLD), box([3.6, 1.2, 1.2], [0, 7.2, -8.9], CREAM)]
    for x in (-5.1, 5.1):
        for z in (-3.0, 3.0):
            out += [box([0.3, 1.8, 1.6], [x, 3.8, z], "7C4D2C", "Wood"), box([0.4, 1.4, 1.2], [x * 1.01, 3.8, z], "FFD36B", "Neon", neon=True)]
    out += [box([0.5, 4.2, 0.5], [-1.8, 3.5, 9.0], "7C4D2C", "Wood"), box([0.5, 4.2, 0.5], [1.8, 3.5, 9.0], "7C4D2C", "Wood"), box([5.0, 0.5, 0.5], [0, 5.8, 9.0], "7C4D2C", "Wood"),
            box([1.0, 1.0, 1.0], [0, 5.0, 9.0], "FFD36B", "Neon", neon=True), box([2.2, 3.0, 0.2], [-8.0, 4.6, 7.0], "5B3FA8"), box([0.5, 6.4, 0.5], [-8.0, 4.0, 7.0], "7C4D2C", "Wood"), box([0.7, 0.7, 0.3], [-8.0, 5.0, 7.15], CREAM)]
    return out


def clump(c1, c2, c3, h=5.5, w=0.9, base="6A4A8C"):
    """A coral clump: three small stepped trees of one colour that fork twice, each limb capped with a lighter block."""
    out = [box([3.4, 0.8, 2.8], [0, 0.4, 0], base, "Slate")]
    for dx, dz, k in ((-0.8, 0.1, 1.0), (1.0, -0.3, 0.7)):
        hh = h * k
        t = [box([w, hh * 0.5, w], [0, 0.8 + hh * 0.25, 0], c1)]
        for ang in (-28, 28):
            a = math.radians(ang)
            ln = hh * 0.5
            tx, ty = 0.0, 0.8 + hh * 0.5
            t.append(box([w * 0.8, ln, w * 0.8], [tx - math.sin(a) * ln / 2, ty + math.cos(a) * ln / 2, 0], c2, roll=ang % 360))
            t.append(box([w * 1.9, 1.1, w * 1.7], [tx - math.sin(a) * ln, ty + math.cos(a) * ln + 0.25, 0], c3))
        out += turn(t, yaw=dz * 70, at=(dx, 0, dz))
    return out


def bubble_column(kind=0):
    out = [box([4.2, 0.8, 4.2], [0, 0.4, 0], "3A5AA0", "Slate"), box([2.8, 0.9, 2.8], [0, 1.2, 0], "5C7CC0", "Slate"), box([1.6, 0.4, 1.6], [0, 1.8, 0], "BFF4FF", "Neon", neon=True)]
    pts = ((0.2, 2.9, 0.1, 0.6), (-0.6, 3.8, 0.3, 0.45), (0.5, 4.9, -0.2, 0.8), (-0.3, 6.2, 0.2, 0.5), (0.7, 7.3, 0.0, 0.7), (-0.5, 8.7, -0.3, 0.9), (0.3, 10.1, 0.3, 0.5), (-0.2, 11.6, 0.0, 0.8),
           (0.6, 13.0, -0.2, 0.45), (-0.4, 14.6, 0.3, 0.7), (0.2, 16.4, 0.0, 0.55), (0.0, 18.2, 0.2, 0.4))
    for x, y, z, s in pts:
        out.append(box([s, s, s], [x, y, z], "BFF4FF"))
    return out


def jelly2(body, body2):
    out = [box([4.0, 0.8, 4.0], [0, 0.4, 0], body), box([3.2, 1.0, 3.2], [0, 1.3, 0], body2), box([2.0, 0.8, 2.0], [0, 2.2, 0], body), box([0.9, 0.9, 0.9], [0, 1.2, 0], "FFC8F0", "Neon", neon=True)]
    for x, z, ln in ((-1.2, -1.2, 3.4), (1.2, -1.2, 2.6), (-1.2, 1.2, 2.8), (1.2, 1.2, 3.6), (0, 0, 2.2)):
        out.append(box([0.3, ln, 0.3], [x, -ln / 2, z], body2))
    return out


def shell_arch2():
    """Pink and cream shell blocks, about 14 studs high: banded pillars, a round arch, a pearl keystone, coral on the feet."""
    out = []
    ys = (0.0, 1.2, 3.2, 5.4, 7.2)
    hs = (1.2, 2.0, 2.2, 1.8, 1.8)
    for s in (-1, 1):
        for k in range(5):
            out.append(box([2.8 - 0.1 * k, hs[k], 2.6], [5.0 * s, ys[k] + hs[k] / 2, 0], ("F2EEF4", "FF9DB8", "FFD9C9", "FF9DB8", "F2EEF4")[k], collide=(k < 4)))
    out += arc(5.0, (0, 9.0, 0), 0, 180, 9, [2.3, 2.3, 2.6], ["FF9DB8", "F2EEF4", "FFD9C9", "F2EEF4", "FF9DB8"])
    out += [box([2.0, 1.6, 2.2], [0, 14.5, 0], "F2EEF4"), box([1.1, 1.1, 1.1], [0, 15.8, 0], "FFF0F6", "Neon", neon=True), box([3.2, 0.8, 3.0], [-5.0, 9.4, 0], GOLD), box([3.2, 0.8, 3.0], [5.0, 9.4, 0], GOLD)]
    out += [box([1.0, 2.2, 1.0], [-7.0, 1.1, 1.0], "F06BB8", roll=10.0), box([0.8, 0.8, 0.8], [-7.3, 2.4, 1.0], "FF9DD0"), box([1.0, 1.8, 1.0], [7.0, 0.9, -1.0], "FF8A3C", roll=-12.0), box([0.8, 0.8, 0.8], [7.3, 2.0, -1.0], ORA3)]
    return out


RECIPES.update({
    "GiantAnemonePink": {"boxes": giant_anemone("8A3CC0", "D05CD8", "FF9AE0", "FFC4F0")}, "GiantAnemoneGold": {"boxes": giant_anemone("C05A30", "F0903C", "FFC860", "FFE9A0")},
    "ReefDrape": {"hang": True, "boxes": reef_drape(0)}, "ReefDrapeB": {"hang": True, "boxes": reef_drape(1)}, "ReefDrapeC": {"hang": True, "boxes": reef_drape(2)},
    "TempleFront": {"boxes": temple_front(), "light": {"color": "FFC8D8", "range": 40, "brightness": 2.0, "at": [0, 10, 2]}},
    "ReefCampTent": {"boxes": tent(), "light": {"color": "FFC46B", "range": 22, "brightness": 1.3, "at": [0, 5.0, 9.5]}},
    "CoralFanPink": {"boxes": clump(PINK2, PINK, PINK3, 5.5, 0.9, "6A4A8C")},
    "CoralFanViolet": {"boxes": clump(VIO2, VIO, VIO3, 6.0, 0.9, "4A3A8C")},
    "CoralFanGold": {"boxes": clump(ORA2, ORA, "FFD890", 5.0, 0.9, "8C5A3C")},
    "CoralFanYellow": {"boxes": clump("D9A530", GOLD, "FFE890", 5.2, 0.9, "8C6A3C")},
    "BubbleVent": {"boxes": bubble_column(), "light": {"color": "7FE8FF", "range": 14, "brightness": 1.0, "at": [0, 4.0, 0]}},
    "JellyViolet": {"boxes": jelly2("B9A0F0", "D8C8FA")},
    "JellyPink": {"boxes": jelly2("D8A0E8", "EDD0F6")},
    "ShellArch": {"boxes": shell_arch2(), "light": {"color": "FFD6F0", "range": 14, "brightness": 0.9, "at": [0, 11.5, 2]}},
    "CoralGiantPink": {"boxes": bloom_tree(("C4387F", "E8609F", "FFB4C4"), base="6A4A8C")},
    "CoralGiantViolet": {"boxes": bloom_tree(("7A45C0", "A868E4", "DCB4FF"), base="4A3A8C")},
    "CoralGiantOrange": {"boxes": bloom_tree(("D0484F", "F27A50", "FFC48C"), base="8C5A3C")},
    "SeaFan": {"boxes": sea_fan(VIO, VIO3, VIO3)},
    "SeaFanPink": {"boxes": sea_fan(PINK, PINK3, PINK3, 5.4)},
})
for _k in ("ReefCampDome",):
    RECIPES.pop(_k, None)
KINDS.update({
    # pale shell sand in patches, so the teal floor is broken up as on the board
    "shellSand": {"top": "ReefSand", "side": "ReefSand", "body": "ReefRock", "color": "D9C39A", "sideColor": "B8A07E", "bodyColor": "46487E", "material": "Sand", "spawn": True},
    "reefSand": {"top": "ReefSand", "side": "ReefSand", "body": "ReefRock", "color": "2F8F8C", "sideColor": "2E7F98", "bodyColor": "2A6C98", "material": "Sand", "spawn": True},
    "coralRock": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "3FA890", "sideColor": "5E5A94", "bodyColor": "46487E", "material": "Slate", "spawn": True},
    "coralTop": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "44B49A", "sideColor": "5A5E96", "bodyColor": "40457A", "material": "Slate", "spawn": True},
    "reefMoss": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "5FC46A", "sideColor": "645F9A", "bodyColor": "484A82", "material": "Slate", "spawn": True},
    "templeAqua": {"top": "ReefPearl", "side": "ReefPearl", "body": "ReefPearl", "color": "5FB4F0", "sideColor": "3F8AD0", "bodyColor": "3F8AD0", "material": "SmoothPlastic", "spawn": False},
    "templeGold": {"top": "ReefPearl", "side": "ReefPearl", "body": "ReefPearl", "color": "F5C04A", "sideColor": "D09A30", "bodyColor": "D09A30", "material": "SmoothPlastic", "spawn": False},
    "templePearl": {"top": "ReefPearl", "side": "ReefPearl", "body": "ReefPearl", "color": "F2EEF4", "sideColor": "D9D4EA", "bodyColor": "D9D4EA", "material": "SmoothPlastic", "spawn": False},
    "reefBlue": {"top": "ReefPearl", "side": "ReefPearl", "body": "ReefPearl", "color": "F2EEF4", "sideColor": "D9D4EA", "bodyColor": "D9D4EA", "material": "SmoothPlastic", "spawn": False},
    "reefHutWall": {"top": "ReefPearl", "side": "ReefPearl", "body": "ReefPearl", "color": "F0E2C0", "sideColor": "D8C898", "bodyColor": "D8C898", "material": "SmoothPlastic", "spawn": False},
})


# --- round 14: kelp forest fronds with leaf nubs, trench crystals, darker trench stone with violet edges ------------------------------------

def kelp_frond(h_seg=2.6, n=7, lean=1):
    """A kelp frond for the forest: a stack of wide blades in four greens that sway, with serrated leaf nubs on alternate sides and a yellow tip."""
    out = [box([2.6, 0.8, 2.0], [0, 0.4, 0], "2E5C6A", "Slate")]
    cols = (K1, K2, K3, K2, K3, K2, K4)
    x = 0.0
    for k in range(n):
        s = 1 if k % 2 else -1
        x += 0.25 * s * lean
        y = 0.8 + h_seg * (k + 0.5)
        out.append(box([2.0 - 0.15 * k, h_seg * 1.1, 0.8], [x, y, 0], cols[k % len(cols)], roll=4.0 * s))
        if k in (1, 3, 5):
            out.append(box([1.5, 0.9, 0.5], [x + 1.5 * s, y + 0.3, 0.1], K3 if k != 3 else K4, roll=-30.0 * s))
            out.append(box([0.9, 0.7, 0.45], [x - 1.2 * s, y - 0.5, 0], K2, roll=24.0 * s))
    return out


def trench_crystal(h=7.0):
    """A cluster of violet trench crystals with a dark base: glowing shards of three heights."""
    out = [box([3.4, 1.0, 3.4], [0, 0.5, 0], "241A5C", "Slate")]
    for x, z, hh, w, c in ((0, 0, 1.0, 1.3, "C77DFF"), (1.6, 0.8, 0.62, 1.0, "9A5CE0"), (-1.5, -0.6, 0.7, 1.0, "E0A8FF"), (0.4, -1.6, 0.5, 0.8, "9A5CE0")):
        out += [box([w, h * hh, w], [x, 1.0 + h * hh / 2, z], c, "Neon", neon=True), box([w * 0.6, h * hh * 0.4, w * 0.6], [x + 0.2, 1.0 + h * hh + h * hh * 0.2, z], "F3D6FF", "Neon", neon=True)]
    return out


RECIPES.update({
    "KelpStalk": {"boxes": kelp_frond(2.4, 6, 1)},
    "KelpTall": {"boxes": kelp_frond(3.0, 8, -1)},
    "TrenchCrystal": {"boxes": trench_crystal(7.0), "light": {"color": "C77DFF", "range": 26, "brightness": 1.4, "at": [0, 4, 0]}},
    "TrenchCrystalS": {"boxes": trench_crystal(4.0)},
})
KINDS.update({
    "trenchRim": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "6A58C8", "sideColor": "4A3C9C", "bodyColor": "30286E", "material": "Slate", "spawn": True},
    "trenchStone": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "4A3C9C", "sideColor": "382E80", "bodyColor": "262058", "material": "Slate", "spawn": False},
    "trenchFloor": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "2A2262", "sideColor": "201A4C", "bodyColor": "181440", "material": "Slate", "spawn": False},
    "beaconDark": {"top": "ReefRock", "side": "ReefRock", "body": "ReefRock", "color": "1E1650", "sideColor": "160F3E", "bodyColor": "100B2E", "material": "Slate", "spawn": False},
})

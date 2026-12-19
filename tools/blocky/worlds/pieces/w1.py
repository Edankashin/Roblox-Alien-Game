"""Verdant's set pieces, after media/redesign-2026-12/design/concepts/preferred/01_Verdant.jpg: the plants of its flora row, the camp's
awnings and banners, the crashed ship, the overgrown ruins and the Shrine of Gaira's temple."""
from shape import arc, blade, box, turn

G1, G2, G3, G4 = "3A5A26", "55792C", "7C9E34", "B2CC42"   # dark to lime
TEAL, MINT, PINK, GOLD, CYAN = "1F8F7A", "5FD8B0", "F06AB8", "FFC93C", "3FE0F0"
BARK, BARK2 = "6A4530", "543522"
CREAM, CREAM2, CREAM3, SLATE = "D9CDB4", "C2B49C", "A89A88", "6B5A78"
HULL, HULL2, YEL, YEL2, DARK = "E9E6DC", "C9CAD0", "F5B52E", "D98F1E", "39424F"
WOOD, WOOD2 = "A8703F", "7C4D2C"


def vine(x, y, z, length, c=(G2, G3, G4)):
    out, left, k = [], length, 0
    while left > 0.2:
        ln = min(left, 1.3 - 0.15 * (k % 3))
        out.append(box([0.55 - 0.1 * (k % 2), ln, 0.4], [x + (0.12 if k % 2 else -0.1), y - ln / 2, z], c[k % 3]))
        y, left, k = y - ln, left - ln, k + 1
    return out


def broad_leaf():
    """The board's first plant: wide striped leaves arching out of one crown, teal and green with pink ribs."""
    out = [box([0.9, 1.0, 0.9], [0, 0.5, 0], G1)]
    for k, yaw in enumerate((10, 82, 154, 226, 298)):
        big = 1.0 if k % 2 == 0 else 0.82
        c = [(TEAL, TEAL, G2), (G2, G3, G3), (TEAL, G2, TEAL)][k % 3]
        out += blade(yaw, (0, 0.9, 0), [(1.7 * big, 1.5, 58), (2.1 * big, 2.9, 22), (1.9 * big, 2.1, -28)], c, 0.3, PINK if k % 2 else MINT)
    return turn(out, scale=1.25)


def palm():
    """The broad-leaf tree: a leaning trunk and six long striped leaves falling all round, a lantern under them."""
    out = [box([1.7, 3.6, 1.7], [0, 1.8, 0], BARK2, "Wood", collide=True), box([1.4, 3.4, 1.4], [0.3, 5.2, 0], BARK, "Wood", collide=True),
           box([1.2, 3.0, 1.2], [0.7, 8.2, 0], BARK, "Wood", collide=True), box([2.2, 1.0, 2.2], [0.8, 9.8, 0], G1)]
    for k, yaw in enumerate(range(0, 360, 60)):
        c = [(TEAL, TEAL, G2), (G2, G3, G4)][k % 2]
        out += blade(yaw + 12, (0.8, 10.0, 0), [(2.6, 2.2, 30), (3.0, 3.4, -4), (2.6, 2.3, -42)], c, 0.35, PINK if k % 3 == 0 else MINT)
    return out


def clover():
    """Giant clover: four stepped heart-green lobes on a short trunk."""
    out = [box([0.8, 3.0, 0.8], [0, 1.5, 0], BARK, "Wood", collide=True)]
    for k, (x, z) in enumerate(((1.35, 1.35), (-1.35, 1.35), (-1.35, -1.35), (1.35, -1.35))):
        out += [box([2.5, 1.1, 2.5], [x, 3.4 + 0.25 * (k % 2), z], (G2, G3)[k % 2]), box([1.5, 0.5, 1.5], [x * 1.05, 4.15 + 0.25 * (k % 2), z * 1.05], G4)]
    return out


def spiral(scale=1.0, n=13):
    """A fiddlehead: a stem that rises and curls in on itself, thinning as it goes."""
    import math
    out, x, y, a = [], 0.0, 0.0, 94.0
    for k in range(n):
        ln = 1.15 * (1 - 0.045 * k)
        w = 0.62 * (1 - 0.045 * k)
        t = math.radians(a)
        out.append(box([ln * 1.18, w, w], [x + math.cos(t) * ln / 2, y + math.sin(t) * ln / 2, 0], (G2, G3, G4)[min(2, k // 5)], roll=a % 360))
        x, y = x + math.cos(t) * ln, y + math.sin(t) * ln
        a -= 2 if k < 3 else 24 + 4.2 * (k - 3)
    return turn(out, scale=scale)


def glow_flower(core, petal):
    """Round 16b, the board's glow bulb: a brown stalk about 2.5 times the bulb's height with two leaves, and a rounded cluster of lit petal blocks round a white core, one pink bud beside it."""
    out = [box([0.5, 3.0, 0.5], [0, 1.5, 0], BARK), box([0.5, 2.6, 0.5], [0.1, 4.2, 0], BARK2)] + blade(25, (0, 0.8, 0), [(1.6, 1.1, 38), (1.4, 1.2, -6)], [G3, G2]) + blade(205, (0, 1.6, 0), [(1.5, 1.0, 34), (1.2, 1.1, -8)], [G4, G3])
    cy = 7.8
    out += [box([1.6, 1.6, 1.6], [0.1, cy, 0], "FFFFFF", neon=True)]
    for x, y, z in ((1.5, 0, 0), (-1.5, 0, 0), (0, 0, 1.5), (0, 0, -1.5), (0, 1.5, 0), (0, -1.4, 0)):
        out.append(box([1.7, 1.7, 1.7], [0.1 + x, cy + y, z], petal))
    for x, z in ((1.2, 1.2), (-1.2, 1.2), (1.2, -1.2), (-1.2, -1.2)):
        out.append(box([1.2, 1.2, 1.2], [0.1 + x, cy + 1.0, z], core))
    out += [box([0.4, 1.6, 0.4], [2.6, 5.2, 0], BARK2), box([1.0, 1.0, 1.0], [2.6, 6.4, 0], "FF7AC8", neon=True)]
    return turn(out, scale=1.0)


def wild_tree(a, b, c, tall=0.0):
    """The board's tree: a forked trunk under three broad flat clumps, dark below, warm green, lime on top. Few boxes, so many can stand."""
    out = [box([2.0, 6.0 + tall, 2.0], [0, 3.0 + tall / 2, 0], BARK2, "Wood", collide=True), box([4.6, 1.0, 1.0], [1.6, 5.4 + tall, 0.2], BARK, "Wood", roll=24.0), box([1.0, 1.0, 4.2], [-0.2, 5.6 + tall, -1.6], BARK, "Wood")]
    for x, y, z, w, d in ((0, 7.6, 0, 8.4, 6.6), (3.6, 6.6, 1.8, 5.2, 4.8), (-3.2, 7.0, -1.8, 5.4, 5.6)):
        out += [box([w, 2.4, d], [x, y + tall, z], a), box([w * 0.8, 2.6, d * 1.16], [x + 0.2, y + 0.9 + tall, z], b)]
    return out + [box([5.6, 1.4, 5.0], [0.3, 10.0 + tall, -0.2], b), box([3.8, 0.9, 3.6], [0.5, 11.0 + tall, 0.1], c), box([2.8, 0.7, 2.6], [3.8, 8.3 + tall, 1.8], c), box([2.8, 0.7, 2.8], [-3.2, 8.7 + tall, -1.8], c)]


def canopy_tree():
    """The forest giant that frames the board: a buttressed trunk, a layered crown hung with vines and two lanterns."""
    out = [box([5, 9, 5], [0, 4.5, 0], BARK2, "Wood", collide=True), box([4, 9, 4], [0.4, 13.5, 0.2], BARK, "Wood", collide=True)]
    for x, z, w, d in ((3.2, 0.6, 2.4, 2.2), (-3.1, -0.8, 2.2, 2.4), (0.6, 3.2, 2.2, 2.2), (-0.8, -3.1, 2.4, 2.0)):
        out.append(box([w, 2.6, d], [x, 1.3, z], BARK, "Wood", collide=True))
    out += [box([7, 1.6, 1.6], [4.6, 14, 1], BARK, "Wood", roll=14.0), box([1.6, 1.6, 7], [0, 15.2, -4.4], BARK, "Wood")]
    for x, y, z, w, h, d, c in ((0, 19.5, 0, 15, 4, 14, G2), (7, 16.8, 2, 9, 3.4, 9, G1), (-6.5, 17.4, -2, 9, 3.6, 10, G2), (0.5, 18, -7.5, 10, 3.4, 8, G1),
                                (-1, 17, 7.5, 9, 3, 8, G3), (1, 22.8, -1, 10, 3, 9, G3), (-1, 25, 0.5, 6, 2, 5, G4), (7.5, 18.9, 2.5, 5.5, 1.2, 5.5, G3),
                                (-7, 19.7, -2.5, 5.5, 1.2, 6, G3)):
        out.append(box([w, h, d], [x, y, z], c))
    for x, y, z, w, h, d, c in ((10, 14.6, 4, 4, 2.6, 4, G2), (-9.6, 15, 1, 4, 2.8, 5, G3), (4, 14.6, 10, 5, 2.6, 4, G2), (-4, 15, 10.4, 4, 2.4, 3.6, G1), (2, 15.4, -11, 5, 2.6, 4, G3), (5.6, 21.2, 4.6, 5, 2.4, 5, G2), (-5.4, 21.6, 4.2, 5, 2.4, 5, G3)):
        out.append(box([w, h, d], [x, y, z], c))  # drooping clumps round the rim, so the crown is a dome and not a table
    for x, z, ln in ((9.5, 4, 5), (6, -2, 3.5), (-9, 1, 6), (-5, -6, 4), (3, 10, 5), (-4, 10, 3.6), (2, -10.5, 5)):
        out += vine(x, 16.2, z, ln)
    for x, z in ((5.5, 1), (-0.1, -6)):
        out += [box([0.15, 3, 0.15], [x, 12.6, z], DARK), box([1.2, 1.4, 1.2], [x, 10.6, z], GOLD, neon=True), box([1.5, 0.35, 1.5], [x, 11.4, z], BARK2)]
    return out


def cliff_vine():
    """Hangs from a cliff's lip: a moss lip and four long strands with a lighter leaf near the end of each."""
    out = [box([5.0, 0.5, 1.6], [0, 0.2, 0], G3), box([3.4, 1.1, 0.9], [0.3, -0.4, 0.3], G2)]
    for k, (x, ln) in enumerate(((-1.9, 4.8), (-0.5, 7.0), (0.9, 4.0), (2.0, 6.0))):
        out += [box([0.6, ln, 0.4], [x, -ln / 2, 0.45], (G2, G1)[k % 2]), box([0.9, 0.9, 0.55], [x + (0.15 if k % 2 else -0.15), -ln * 0.72, 0.5], (G3, G4)[k % 2])]
    return out


def moss_drape(bloom=PINK):
    """A broad sheet of moss and leaves over a tall cliff's lip: what turns the board's purple walls green from the top down."""
    return [box([7.2, 0.9, 2.2], [0, 0.35, -0.2], G3), box([6.4, 3.4, 0.8], [0, -1.6, 0.4], G2), box([2.6, 8.4, 0.7], [-1.7, -4.2, 0.45], G1), box([2.0, 6.0, 0.8], [1.4, -3.4, 0.5], G3), box([1.2, 10.0, 0.6], [2.9, -5.0, 0.4], G2),
            box([1.2, 1.4, 1.0], [-1.9, -6.6, 0.55], G4), box([1.0, 0.9, 1.0], [1.2, 1.0, 0.2], bloom), box([0.9, 0.8, 0.9], [-2.4, 0.9, -0.1], "C9A0FF")]


def root_ledge():
    """A step of roots and earth with a moss top (the hop-up ledges)."""
    return [box([4, 3.5, 3.5], [0, 1.75, 0], "54402F", collide=True), box([4.4, 0.5, 3.9], [0, 3.6, 0], G2, collide=True), box([2.4, 0.4, 2.2], [0.5, 3.95, 0.3], G3),
            box([1.2, 1.4, 4.4], [1.9, 0.7, 0], "43322A", collide=True, roll=-12.0), box([1.0, 1.0, 4], [-2.0, 0.5, 0.2], "65503C", collide=True, roll=14.0)]


def undergrowth(kind=0):
    """The board's mossy mounds that close up the meadow: stepped leaf blocks in three greens with a lit bud or two."""
    out = [box([4.2, 1.2, 3.4], [0, 0.6, 0], G1), box([2.8, 1.2, 2.6], [-0.4, 1.6, 0.2], G2), box([1.6, 0.8, 1.5], [-0.6, 2.5, 0.1], G3), box([1.8, 1.0, 1.6], [1.7, 1.3, 0.6], G3)]
    if kind == 0:
        return out + [box([0.6, 0.6, 0.6], [1.5, 2.1, 0.7], PINK), box([0.5, 0.5, 0.5], [-1.7, 1.5, 1.4], "C9A0FF")]
    return out + [box([0.5, 2.4, 0.5], [0.6, 2.6, -0.6], G2), box([1.1, 1.1, 1.1], [0.6, 4.1, -0.6], "FFC24A", neon=True), box([1.5, 0.45, 1.5], [0.6, 3.5, -0.6], PINK)]


def emblem(y, z, c="F4EBD6"):
    """The expedition's mark: a pale horned alien face."""
    return [box([0.9, 0.8, 0.1], [0, y, z], c), box([0.5, 0.35, 0.1], [0, y - 0.55, z], c), box([0.25, 0.5, 0.1], [-0.5, y + 0.5, z], c),
            box([0.25, 0.5, 0.1], [0.5, y + 0.5, z], c), box([0.2, 0.25, 0.14], [-0.22, y, z], "4A2F86"), box([0.2, 0.25, 0.14], [0.22, y, z], "4A2F86")]


def banner(cloth="5B3FA8", dark="4A2F86"):
    out = [box([0.4, 6.4, 0.4], [0, 3.2, -0.2], WOOD2, "Wood", collide=True), box([2.6, 0.35, 0.35], [0, 6, 0], WOOD, "Wood"),
           box([2.0, 3.2, 0.2], [0, 4.2, 0.1], cloth), box([0.7, 0.6, 0.2], [-0.6, 2.4, 0.1], dark), box([0.7, 0.6, 0.2], [0.6, 2.4, 0.1], dark),
           box([2.0, 0.2, 0.24], [0, 5.7, 0.1], GOLD), box([0.6, 0.5, 0.6], [0, 6.5, -0.2], GOLD)]
    return out + emblem(4.4, 0.25)


def awning():
    """The camp's tent roof: four posts, a stepped gold cloth with striped edge and scallops, a lantern. Walk under it."""
    out = []
    for x in (-4.6, 4.6):
        for z in (-3.6, 3.6):
            out += [box([0.6, 7.2, 0.6], [x, 3.6, z], WOOD2, "Wood", collide=True), box([0.9, 0.5, 0.9], [x, 0.25, z], WOOD, "Wood")]
    out += [box([11, 0.5, 9], [0, 7.4, 0], YEL), box([8.4, 0.6, 6.6], [0, 7.9, 0], "FFD061"), box([5.4, 0.6, 4.2], [0, 8.5, 0], YEL), box([2.4, 0.6, 2], [0, 9.1, 0], "FFD061"),
            box([0.5, 1.2, 0.5], [0, 9.9, 0], WOOD2, "Wood"), box([11.2, 0.3, 0.3], [0, 7.1, 4.4], HULL), box([11.2, 0.3, 0.3], [0, 7.1, -4.4], HULL)]
    for z in (-4.45, 4.45):
        for k in range(6):
            out.append(box([1.5, 0.8, 0.22], [-4.6 + 1.84 * k, 6.75, z], (YEL, HULL)[k % 2]))
    for x in (-5.5, 5.5):
        for k in range(4):
            out.append(box([0.22, 0.8, 1.6], [x, 6.75, -3.2 + 2.13 * k], (HULL, YEL)[k % 2]))
    out += [box([0.12, 0.9, 0.12], [0, 6.7, 0], DARK), box([0.9, 1.0, 0.9], [0, 5.9, 0], GOLD, neon=True), box([1.1, 0.25, 1.1], [0, 6.5, 0], WOOD2)]
    return out


def ship():
    """Round 16, after the board's crash site: a grey-white stone-block wedge hull sunk into the grass, a yellow cockpit drum on the high nose with a cyan eye,
    a lit hatch with glowing steps on the +Z flank, moss blankets, bushes and long vines over it all."""
    W1, W2, W3, W4 = "E4DCD0", "CFC4B8", "A99BB8", "D8CCC0"
    GY, GY2 = "F2B01E", "D99A18"
    L = [box([38, 3.4, 14], [0, 1.7, 0], W2, "Slate", collide=True), box([34, 3.2, 13], [-1, 5, 0], W1, "Slate", collide=True), box([30, 3, 11.6], [-2, 8.1, 0], W4, "Slate", collide=True),
         box([26, 2.6, 10], [-3, 10.9, 0], W3, "Slate", collide=True)]
    for x, y, c in ((-12, 3.4, W3), (-5, 6.6, W2), (3, 3.6, W3), (9, 6.8, W1), (-9, 9.6, W1), (1, 9.8, W2)):   # patched blocks along the flank
        L.append(box([5.4, 1.5, 0.4], [x, y, 6.55 - 0.45 * (y > 8)], c, "Slate"))
    for x in (-16, -9, 2, 8, 14, 18):   # block joints: dark strips down the stone layers
        L += [box([0.35, 3.2, 0.3], [x, 5, 6.6], "7E7A86", "Slate"), box([0.35, 3.0, 0.3], [x + 2.4, 8.1, 5.9], "7E7A86", "Slate"), box([0.35, 3.4, 0.3], [x + 3.3, 1.7, 7.1], "7E7A86", "Slate")]
    L += [box([17, 4.5, 9.4], [12, 16.3, 0], GY, "Metal", collide=True), box([17, 6.6, 6.4], [12, 16.3, 0], GY, "Metal", collide=True), box([2, 1.0, 2], [6, 12.7, 3], DARK, "Metal"), box([2, 1.0, 2], [6, 12.7, -3], DARK, "Metal"), box([2, 1.0, 2], [16, 12.7, 0], DARK, "Metal"),    # the cockpit drum: two crossed boxes read round
          box([14, 3.5, 10.0], [12.5, 16.3, 0], GY2, "Metal"), box([14, 7.0, 5.0], [12.5, 16.3, 0], GY2, "Metal"),
          box([1.6, 5.2, 5.2], [20.8, 16.3, 0], DARK, "Metal"), box([1.8, 3.6, 3.6], [21.3, 16.3, 0], CYAN, neon=True), box([2, 1.4, 1.4], [21.5, 16.3, 0], "E8FFFF", neon=True),
          box([2.4, 7.2, 7.2], [3.6, 16.3, 0], DARK, "Metal"), box([3, 6, 6], [-8.4, 13.8, 0], GY2, "Metal", collide=True), box([2.4, 4.4, 4.4], [-10.6, 13.8, 0], DARK, "Metal")]
    for k in range(4):
        L += [box([2.6, 1.2, 9.6], [6.4 + 3.6 * k, 17.0, 0], "1E5C78"), box([2.0, 0.4, 9.8], [6.4 + 3.6 * k, 17.3, 0], CYAN, neon=True)]
    for k in range(3):
        L.append(box([0.5, 1.3, 2.6], [8 + 4.4 * k, 16.3, 4.9], "7FF0FF", neon=True))
    for k in range(4):   # small cyan blocks on the cabin rim
        L += [box([0.8, 0.5, 0.8], [7 + 3.6 * k, 19.0, 2.6], CYAN, neon=True), box([0.8, 0.5, 0.8], [7 + 3.6 * k, 19.0, -2.6], "3FD8C0", neon=True)]
    L += [box([2, 0.9, 6], [8, 19.4, 0], G2), box([2, 0.9, 6], [14, 19.4, 0], G3), box([2.4, 1.0, 5], [19.4, 19.0, 0], G2)] + vine(19.4, 18.5, 2.7, 4, ("A8D030", "4C9A2A", "7FB82A")) + vine(8, 19.0, 3.1, 3.4, ("A8D030", "4C9A2A", "7FB82A")) + vine(14, 19.0, -3.1, 3.4, ("A8D030", "4C9A2A", "7FB82A"))
    L += [box([6, 1, 4], [-14, 0.5, 8.5], W3, "Slate", collide=True), box([4, 0.7, 3], [-15, 1.3, 12], W2, "Slate", collide=True)]
    out = turn(L, roll=14.0, at=(0, 2.0, 0))
    # the hatch: a yellow doorframe round a dark, glowing opening in the flank, and cyan-edged steps down onto the grass
    out += [box([11, 8.6, 3.2], [-4, 4.8, 6.2], W3, "Slate", collide=True), box([8, 9, 0.6], [-4, 4.6, 8.0], "0B3F4C", "Metal", roll=18.0), box([6.6, 7.4, 0.4], [-4, 4.6, 8.4], "0E8FA0", neon=True, roll=18.0),
            box([3.6, 4.6, 0.4], [-4, 4.4, 8.7], "7FF0FF", neon=True, roll=18.0),
            box([0.9, 10.4, 0.8], [-4 - 4.5, 4.6 - 1.5, 8.3], GY, "Metal", roll=18.0), box([0.9, 10.4, 0.8], [-4 + 4.5, 4.6 + 1.5, 8.3], GY, "Metal", roll=18.0),
            box([9.4, 0.9, 0.8], [-4 + 1.6, 4.6 + 4.9, 8.3], GY2, "Metal", roll=18.0), box([9.4, 0.9, 0.8], [-4 - 1.6, 4.6 - 4.9, 8.3], GY2, "Metal", roll=18.0)]
    for k in range(5):
        h = 0.8 + (4 - k) * 0.5
        out.append(box([5.2 + 0.4 * k, h, 2.2], [-4, h / 2, 8.9 + 2.2 * k], (W1, W2)[k % 2], "Slate", collide=True))
        out.append(box([0.35, 0.25, 2.2], [-4 - 2.6 - 0.2 * k, h + 0.05, 8.9 + 2.2 * k], CYAN, neon=True))
        out.append(box([0.35, 0.25, 2.2], [-4 + 2.6 + 0.2 * k, h + 0.05, 8.9 + 2.2 * k], CYAN, neon=True))
    # buried: mounds of grass and earth up the hull, moss blankets on top, bushes and blooms
    for x, y, z, w, h, d, c in ((-15, 1.1, -4, 14, 2.8, 12, "7A4A38"), (-15, 2.7, -4, 11, 0.7, 9, G2), (-17, 3.8, -1, 12, 7.6, 15, "7A4A38"), (-17, 7.9, -1, 10, 0.9, 13, G3), (-17, 8.6, -1, 5, 1.0, 6, G4), (12, 1.2, 0, 14, 2.8, 14, "7A4A38"), (12, 2.8, 0, 11, 0.7, 11, G3), (-18, 1.4, 6, 8, 2.8, 8, G1), (-16, 3.2, 6, 5, 0.9, 5, G3),
                                (-4, 0.9, -9, 20, 1.8, 6, G2), (22, 2.2, 5, 7, 2.4, 7, G1), (22, 3.6, 5, 4.6, 0.6, 4.6, G4), (-26, 1.0, 0, 8, 2.0, 12, G2),
                                (-8, 12.8, 1, 12, 1.2, 8, G2), (-6, 13.8, 1, 7, 1, 5, G3), (0, 14.4, -2, 5, 0.8, 4, G4), (12, 19.2, -1, 8, 1.2, 6, G2), (13, 20.2, -1, 4.6, 1.0, 4, G3),
                                (-2, 11.4, 5.4, 6, 1.4, 2.6, G2), (14, 16.8, 5.2, 4, 1.2, 2.2, G3)):
        out.append(box([w, h, d], [x, y, z], c))
    for x, y, z, w, h, d, c in ((-8, 15.6, 0, 3.6, 2.4, 3.6, G1), (-6.4, 16.4, 0.6, 2.4, 1.6, 2.4, G3), (7, 19.4, -1, 3, 2, 3, G1), (-19, 5.2, 6, 3.4, 2.2, 3.4, G2), (23, 5.4, 6, 2.6, 2, 2.6, G2)):
        out.append(box([w, h, d], [x, y, z], c))
    for x, y, z, c in ((-9, 14.2, 3, PINK), (-4, 15.2, 2, "C9A0FF"), (12, 21, 2, PINK), (-17, 4.6, 8, GOLD), (-13, 3.7, 8.5, PINK), (13, 3.6, 7.4, "C9A0FF")):
        out += [box([0.9, 0.9, 0.9], [x, y, z], c), box([0.4, 0.4, 0.4], [x, y + 0.6, z], "FFF1A8", neon=True)]
    for x, y, z, ln in ((-13, 9.6, 6.9, 6.5), (-9, 10, 7.0, 4.5), (-1, 12.4, 6.9, 7), (3, 12.8, 7.0, 5), (6, 14.2, 6.8, 6.5), (11, 15.4, 6.4, 5), (14, 16.8, 6.2, 5), (-6, 11.4, -6.4, 6), (6, 15, -4.6, 5),
                       (-8.6, 7.4, 9.4, 4), (-0.4, 7.4, 9.4, 4.4), (20, 13.6, 4.8, 5)):
        out += vine(x, y, z, ln, ("A8D030", "4C9A2A", "7FB82A"))
    return out


def pillar(h, seed=0, moss=True):
    """A ruin column: stacked cream blocks of uneven width, a lit glyph, moss on top."""
    out, y, k = [box([3.6, 1, 3.6], [0, 0.5, 0], CREAM3, "Slate", collide=True)], 1.0, seed
    while y < h:
        s = min(2.2, h - y)
        w = 2.5 + (0.35 if k % 3 == 0 else 0)
        out.append(box([w, s, w], [0.1 * (k % 2), y + s / 2, 0], (CREAM, CREAM2, CREAM)[k % 3], "Slate", collide=True))
        y, k = y + s, k + 1
    out += [box([3.4, 0.8, 3.4], [0, h + 0.4, 0], CREAM3, "Slate", collide=True), box([0.8, 1.3, 2.9], [0.1, min(h - 1.5, 4.2), 0], "5BB8F0", neon=True)]
    return out + ([box([2.8, 0.5, 2.6], [-0.2, h + 1, 0.2], G3)] if moss else [])


def ruin_arch():
    """Two columns and a broken lintel hung with vines: the modular ruin."""
    out = turn(pillar(9, 0, False), at=(-5, 0, 0)) + turn(pillar(9, 1, False), at=(5, 0, 0))
    out += [box([6, 2, 3], [-3.2, 10.8, 0], CREAM, "Slate"), box([6.4, 2, 3], [3.2, 10.8, 0], CREAM2, "Slate"), box([3, 1.4, 2.4], [0.2, 12.4, 0], CREAM3, "Slate"),
            box([9, 0.8, 3.4], [-1.4, 12.1, 0], G2), box([4, 0.7, 2.6], [3.6, 12.2, 0.3], G4), box([3, 0.6, 2], [-3, 12.8, 0], G3)]
    for x, ln in ((-3.6, 4.5), (-1.6, 2.6), (1.2, 3.6), (3, 5)):
        out += vine(x, 10, 1.7 if x > 0 else -1.7, ln)
    return out


def ruin_wall():
    out = []
    for k, (x, h) in enumerate(((-4, 5), (-1.4, 3.4), (1.2, 4.4), (3.8, 2))):
        out.append(box([2.6, h, 2], [x, h / 2, 0.15 * (k % 2)], (CREAM, CREAM2, CREAM3, CREAM)[k], "Slate", collide=True))
    return out + [box([2.8, 0.5, 2.2], [-4, 5.2, 0], G3), box([2.4, 0.5, 2.2], [1.2, 4.6, 0], G2), box([2, 1.2, 1.8], [5.6, 0.6, 1.2], CREAM2, "Slate", collide=True)] + vine(-2.9, 4.6, 1.2, 3)


def temple():
    """The Shrine of Gaira: wide steps, two banded towers, a stepped gable and the gold sun disc glowing in its arch."""
    out = [box([22, 2, 12], [0, 1, -2], CREAM3, "Slate", collide=True), box([12, 0.7, 2.4], [0, 1.65, 5.2], CREAM2, "Slate", collide=True), box([13, 0.7, 2.4], [0, 1.0, 7.2], CREAM, "Slate", collide=True),
           box([14, 0.7, 2.4], [0, 0.35, 9.2], CREAM2, "Slate", collide=True), box([18, 10, 5], [0, 7, -4.6], CREAM2, "Slate", collide=True)]
    for s in (-1, 1):
        out += [box([4, 9, 4], [6.6 * s, 6.5, -0.6], CREAM, "Slate", collide=True), box([4.8, 1.2, 4.8], [6.6 * s, 2.6, -0.6], CREAM3, "Slate", collide=True), box([4.8, 1.2, 4.8], [6.6 * s, 11.4, -0.6], CREAM3, "Slate"),
                box([2.6, 2, 2.6], [6.6 * s, 13, -0.6], CREAM2, "Slate"), box([1.2, 1.4, 1.2], [6.6 * s, 14.6, -0.6], GOLD, neon=True), box([1, 4, 4.3], [6.6 * s, 7, -0.6], "5BB8F0"),
                box([2, 5, 3], [4.2 * s, 5, -1], CREAM3, "Slate"), box([2.2, 2, 3], [3.6 * s, 8.4, -1], CREAM2, "Slate"), box([2.4, 2, 3], [2.2 * s, 10.2, -1], CREAM, "Slate")]
    out += [box([4, 2, 3.2], [0, 11.6, -1], CREAM2, "Slate"), box([13, 1.6, 5.4], [0, 12.8, -3], CREAM, "Slate"), box([10, 1.6, 5], [0, 14.4, -3], CREAM2, "Slate"), box([7, 1.6, 4.6], [0, 16, -3], CREAM, "Slate"),
            box([4, 1.6, 4.2], [0, 17.6, -3], CREAM3, "Slate"), box([1.6, 2.2, 1.6], [0, 19.5, -3], GOLD, "Metal"), box([6.6, 8, 0.6], [0, 6, -2], "B5701C"), box([6, 7, 0.6], [0, 6, -1.8], "E8A52C")]
    out += arc(2.3, (0, 7, -1.3), 0, 360, 10, [1.6, 0.7, 0.5], ["FFE27A"], neon=True) + [box([1.5, 1.5, 0.6], [0, 7, -1.3], "FFF3B0", neon=True, roll=45.0), box([0.5, 2.4, 0.5], [0, 3.2, -1.3], "FFE27A", neon=True)]
    for x, y, z, w, d in ((-5, 13.8, -2.6, 3, 4), (4.4, 15.4, -2.8, 2.4, 4), (9, 2.3, -3, 3, 6), (-9.4, 2.3, 0, 2.6, 5), (0.6, 18.6, -3, 2.6, 3)):
        out.append(box([w, 0.6, d], [x, y, z], (G2, G3, G4)[int(y) % 3]))
    for x, y, ln in ((-8.2, 12.4, 6), (8.4, 12, 4), (-5.4, 13.4, 2.6), (3.4, 14.6, 2.2)):
        out += vine(x, y, 1.6, ln)
    return out


def star_cap(cap="B45BE0", cap2="D07CF0", glow="C65CD8"):
    """Starhollow's tall mushroom: a slim two-step stem, an eight-sided domed cap, soft gills in shade and only a small lit heart below, so it never burns white."""
    out = [box([3, 1.4, 3], [0, 0.7, 0], "7D66B4", collide=True), box([1.9, 8, 1.9], [0, 5, 0], "A78FD4", collide=True), box([3, 0.6, 3], [0, 7.6, 0], cap2), box([3.4, 0.4, 3.4], [0, 8.75, 0], glow, neon=True)]
    for yaw in (0.0, 45.0):
        out += [box([8, 0.9, 8], [0, 9.3, 0], "6A4AA6", yaw=yaw), box([8.8, 1.2, 8.8], [0, 10.2, 0], cap, yaw=yaw), box([6.6, 1.1, 6.6], [0, 11.3, 0], cap2, yaw=yaw)]
    out += [box([3.8, 0.8, 3.8], [0, 12.2, 0], cap)]
    for x, y, z, w in ((3, 10.9, 3, 1.4), (-3.4, 10.9, 1.4, 1.2), (0.6, 12.0, -2.2, 1.2)):
        out.append(box([w, 0.3, w], [x, y, z], "F2DDFB"))
    return out


def giant_cap(cap, cap2, under, glow):
    """Starhollow's colossal mushroom, round from every side: a tapering stem with a skirt, an eight-sided stepped cap with pale spots, deep glowing gills."""
    out = [box([5.6, 2.4, 5.6], [0, 1.2, 0], "8E74C4", collide=True), box([4, 12, 4], [0, 8, 0], "B49ADC", collide=True), box([3.2, 10, 3.2], [0, 18, 0], "C7B0E8", collide=True), box([6, 0.9, 6], [0, 17.4, 0], cap2), box([4.6, 1, 4.6], [0, 16.5, 0], "B49ADC")]
    for yaw in (0.0, 45.0):  # two turned squares a layer make the cap eight-sided
        out += [box([17, 0.7, 17], [0, 22.2, 0], "6A4AA6", yaw=yaw), box([21, 2.2, 21], [0, 23.6, 0], under, yaw=yaw), box([18, 2.2, 18], [0, 25.6, 0], cap, yaw=yaw), box([13, 2, 13], [0, 27.5, 0], cap2, yaw=yaw)]
    out += [box([7.4, 1.6, 7.4], [0, 29.1, 0], cap), box([6.4, 0.5, 6.4], [0, 21.7, 0], glow, neon=True)]
    for x, y, z, w in ((6, 26.9, 5, 3), (-6.4, 26.9, 3, 2.4), (1, 26.9, -7.4, 2.8), (-2.4, 28.7, -2.6, 2.4), (3, 28.7, 4, 1.8)):
        out.append(box([w, 0.5, w], [x, y, z], "F2DDFB"))
    for x, y, z, sx, sz in ((5, 23.8, 10.6, 2.6, 0.4), (-4, 23.6, 10.6, 1.8, 0.4), (10.6, 23.8, -3, 0.4, 2.4), (-10.6, 23.6, 4, 0.4, 2.6), (0, 23.8, -10.6, 2.4, 0.4)):
        out.append(box([sx, 1.4, sz], [x, y, z], "F2DDFB"))
    return out


def cave_crystal(a="A9B8FF", b="CBA8FF", c="F6B8E4"):
    """The Hidden Cave's crystals: tall blue, violet and pink spires out of one dark rock."""
    return [box([5.4, 1.2, 4.4], [0, 0.6, 0], "4A3F63", "Slate", collide=True), box([1.8, 8, 1.8], [0, 4.6, 0], a, neon=True, roll=5.0), box([1.4, 5.6, 1.4], [1.7, 3.4, 0.4], b, neon=True, roll=-17.0),
            box([1.3, 4.6, 1.3], [-1.7, 2.9, 0.5], c, neon=True, roll=19.0), box([1, 3.2, 1], [0.5, 2.2, 1.6], "A8E4F4", neon=True, roll=-8.0), box([0.9, 2.6, 0.9], [-0.6, 1.9, -1.5], b, neon=True, roll=12.0)]


def shrine_gate_base():
    """Round 16, the board's Shrine of Gaira: a broad stair with low side walls up to a stepped, pointed stone arch (three tones, moss on the edges) round a gold
    door with a glowing target disc; two purple banners on posts; yellow bloom at the foot."""
    S1, S2, S3, S4 = "CFC4D8", "B3A8C4", "EFE6E0", "9C90B2"
    out = [box([20, 1.2, 8], [0, 0.6, -1], S2, "Slate", collide=True)]
    for k in range(4):   # stairs: the lowest step is the farthest out
        out.append(box([13 - 0.5 * k, 0.9 * (k + 1) + 0.3, 2.1], [0, (0.9 * (k + 1) + 0.3) / 2, 9.3 - 2.1 * k], (S3, S1)[k % 2], "Slate", collide=True))
    for s_ in (-1, 1):
        out += [box([1.6, 2.2, 8.6], [7.4 * s_, 1.1, 5.2], S4, "Slate", collide=True), box([1.8, 0.5, 8.8], [7.4 * s_, 2.4, 5.2], G3), box([1.4, 1.4, 1.4], [7.4 * s_, 3.0, 9.2], S1, "Slate")]
    # the arch wall: three stepped frames round the door
    out += [box([16, 9, 3.4], [0, 5.5, -1.2], S1, "Slate", collide=True), box([13.4, 11.6, 3], [0, 6.8, -0.4], S2, "Slate", collide=True), box([10.6, 13.4, 2.6], [0, 7.7, 0.2], S3, "Slate", collide=True),
            box([8.4, 15, 2.2], [0, 8.5, 0.6], S1, "Slate"), box([5.4, 16.4, 2], [0, 9.2, 0.8], S2, "Slate"), box([2.6, 17.8, 1.8], [0, 9.9, 1.0], S3, "Slate"),
            box([5.6, 6.8, 0.5], [0, 4.5, 1.9], "E8801A"), box([5.0, 6.2, 0.4], [0, 4.2, 2.2], "FFB020"), box([4.4, 0.4, 0.5], [0, 1.4, 2.3], "7A4A12"),
            box([2.7, 2.7, 0.4], [0, 5.2, 2.55], "FFE27A", neon=True, roll=45.0), box([1.5, 1.5, 0.4], [0, 5.2, 2.8], "FFFFFF", neon=True), box([0.5, 2.6, 0.4], [0, 2.9, 2.5], "FFE27A", neon=True),
            box([0.5, 0.5, 0.4], [-2.2, 5.2, 2.5], "FFE27A", neon=True), box([0.5, 0.5, 0.4], [2.2, 5.2, 2.5], "FFE27A", neon=True)]
    for s_ in (-1, 1):   # stone jambs, banded, and a lit rune each
        out += [box([2.2, 9.6, 2.8], [3.7 * s_, 5.8, 1.6], S4, "Slate", collide=True), box([2.6, 1.0, 3.2], [3.7 * s_, 10.8, 1.6], S1, "Slate"), box([2.6, 1.0, 3.2], [3.7 * s_, 2.4, 1.6], S1, "Slate"), box([0.5, 1.6, 0.4], [3.7 * s_, 6.8, 3.1], "5BB8F0", neon=True)]
    out += [box([5, 1.2, 2.4], [0, 11.6, 1.5], S1, "Slate"), box([0.9, 0.9, 0.5], [0, 12.2, 2.8], GOLD, neon=True)]
    for s_ in (-1, 1):   # banners flat on the jamb faces, each with a white skull
        bx = 3.7 * s_
        out += [box([1.9, 5.4, 0.25], [bx, 6.4, 3.15], ("6A4CC8", "F2B01E")[s_ > 0]), box([1.9, 0.5, 0.3], [bx, 3.5, 3.15], GOLD), box([1.0, 0.8, 0.3], [bx, 7.6, 3.3], "FFFFFF"), box([0.6, 0.4, 0.3], [bx, 6.9, 3.3], "FFFFFF"),
                box([0.2, 0.25, 0.32], [bx - 0.25, 7.65, 3.35], "2A2040"), box([0.2, 0.25, 0.32], [bx + 0.25, 7.65, 3.35], "2A2040")]
    # moss on the arch edges, vines, blooms and a gold flower bed at the foot
    for x, y, z, w, d, c in ((-6.8, 9.2, -1, 3.2, 3.6, G2), (6.6, 9.4, -1, 3, 3.4, G3), (-4.4, 12.6, -0.4, 3, 3, G3), (4.6, 12.8, -0.4, 2.6, 3, G2), (-2.2, 14.8, 0.2, 2.6, 2.6, G4), (1.6, 15.6, 0.4, 2.2, 2.2, G3), (0, 18.9, 1, 1.8, 1.8, G3)):
        out.append(box([w, 0.6, d], [x, y, z], c))
    for x, y, ln in ((-7.4, 9, 6), (6.2, 9, 5), (-4.6, 12.4, 3.6), (4.2, 12.6, 3), (-2.4, 14.6, 2.4)):
        out += vine(x, y, 1.6, ln)
    for x, z, c in ((-9, 7, GOLD), (-10.4, 5, "FFE27A"), (9.6, 6.4, GOLD), (10.4, 9, PINK)):
        out += [box([0.35, 2.0, 0.35], [x, 1.0, z], G2), box([1.3, 1.3, 1.3], [x, 2.4, z], c, neon=c != PINK), box([0.8, 0.5, 0.8], [x, 3.2, z], "FFF1A8")]
    return out


def shrine_gate():
    """Round 16b: the gate squashed low and wide (x 1.4, y 0.65, stairs z 0.75) with a rounded arch of pale stones over a bigger gold door."""
    out = []
    for b in shrine_gate_base():
        c = dict(b)
        wide = 1.3 if b["color"] in ("E8801A", "FFB020", "7A4A12") else 1.0
        jx = 1.3 if abs(abs(b["at"][0]) - 3.7) < 0.01 else 1.0
        if b.get("roll"):
            c["size"] = [round(v * 1.0, 3) for v in b["size"]]
            c["at"] = [round(b["at"][0] * 1.4 * jx, 3), round(b["at"][1] * 0.65, 3), round(b["at"][2] * 0.75, 3)]
        else:
            c["size"] = [round(b["size"][0] * 1.4 * wide, 3), round(b["size"][1] * 0.65, 3), round(b["size"][2] * 0.75, 3)]
            c["at"] = [round(b["at"][0] * 1.4 * jx, 3), round(b["at"][1] * 0.65, 3), round(b["at"][2] * 0.75, 3)]
        out.append(c)
    out += arc(6.4, (0, 5.1, 1.7), 0, 180, 11, [2.0, 1.4, 1.6], ["CFC4D8", "EFE6E0", "B3A8C4"], "Slate") + arc(7.5, (0, 5.1, 1.5), 8, 172, 11, [1.8, 1.2, 1.2], ["B3A8C4", "CFC4D8"], "Slate")
    out += [box([2.2, 0.6, 2.2], [-5.4, 7.6, 1.5], G3), box([2.0, 0.6, 2.0], [5.8, 7.2, 1.5], G2), box([1.2, 1.0, 1.0], [0, 11.0, 1.5], "FFB020", neon=True)]
    return out


def sky_ring():
    """The far landmark on the northern cliffs: a broken stone ring with a lit heart."""
    out = arc(13, (0, 14, 0), -62, 242, 17, [5.0, 3.0, 4], [CREAM2, CREAM, CREAM3], "Slate")
    out += [box([9, 5, 7], [-8, 1.5, 0], CREAM3, "Slate"), box([9, 4, 7], [8, 1, 0], CREAM2, "Slate"), box([5, 0.8, 4.4], [-4, 28.6, 0], G3), box([4, 0.7, 4.4], [6, 27.4, 0], G2),
            box([3, 7, 3], [0, 4, 0], CREAM, "Slate"), box([2.2, 2.2, 2.2], [0, 9, 0], "FFE27A", neon=True, roll=45.0)]
    return out + vine(-5, 26, 2.2, 6) + vine(7, 24, 2.2, 5) + vine(-11, 18, 2.2, 5)


VIO, VIO2, VIO3, VIO4 = "8E7FA6", "7A6B94", "A596BC", "5E5078"   # violet-grey stone, mid to dark to light


def violet_rock(kind=0):
    """Round 15: a violet-grey outcrop of stepped slabs with a moss cap, a pink bloom and a lit gold bud; walkable-high but short."""
    out = [box([5.2, 1.8, 4.4], [0, 0.9, 0], VIO2, "Slate", collide=True), box([3.8, 1.6, 3.4], [-0.4, 2.5, 0.2], VIO, "Slate", collide=True),
           box([2.4, 1.2, 2.2], [-0.6, 3.9, 0.1], VIO3, "Slate"), box([4.6, 0.5, 3.8], [0.1, 1.95, 0], G3), box([3.2, 0.45, 2.8], [-0.4, 3.35, 0.2], G2),
           box([1.8, 0.4, 1.6], [-0.6, 4.7, 0.1], G4), box([1.6, 1.3, 1.4], [2.7, 0.65, 1.3], VIO4, "Slate"), box([0.7, 0.7, 0.7], [0.6, 4.6, 0.7], PINK)]
    if kind:
        out += [box([0.8, 1.6, 0.8], [-2.9, 0.8, -1.0], VIO3, "Slate"), box([0.7, 0.7, 0.7], [-2.9, 1.9, -1.0], "C9A0FF", neon=True)]
    else:
        out += [box([0.8, 1.2, 0.8], [2.9, 2.2, -0.8], CYAN, neon=True), box([0.6, 0.8, 0.6], [2.2, 2.0, -1.6], "7FF0FF", neon=True)]
    return out


def cyan_crystals():
    """A cluster of cyan and violet crystal spikes with a moss rim: the board's alien crystals at a cliff foot."""
    out = [box([3.2, 0.6, 3.0], [0, 0.3, 0], G2), box([2.2, 0.5, 2.0], [0.2, 0.75, 0], VIO3, "Slate")]
    for x, z, h, c in ((0, 0, 3.4, CYAN), (1.0, 0.7, 2.2, "7FF0FF"), (-1.0, 0.5, 2.6, "B58CFF"), (0.4, -0.9, 1.8, CYAN), (-0.7, -0.8, 1.4, "E79BFF")):
        out += [box([0.8, h, 0.8], [x, 0.9 + h / 2, z], c, neon=True), box([0.5, 0.7, 0.5], [x, 0.9 + h + 0.3, z], "E8FFFF" if c == CYAN else "F4E0FF", neon=True)]
    return out


def bloom_bed(a=PINK, b="C9A0FF"):
    """A low bed of leaves with magenta, pink and violet blooms and one golden bulb: colour for the lawn's edges."""
    out = [box([4.0, 0.9, 3.2], [0, 0.45, 0], G1), box([2.8, 0.8, 2.4], [0.2, 1.1, 0], G2), box([1.4, 0.5, 1.2], [-0.2, 1.65, 0], G3)]
    for x, y, z, c in ((1.2, 1.9, 0.6, a), (-1.0, 1.7, 0.8, b), (0.2, 2.2, -0.7, "FF4FC8"), (-1.4, 1.5, -0.6, a), (1.6, 1.4, -0.8, b)):
        out += [box([0.8, 0.8, 0.8], [x, y, z], c), box([0.45, 0.45, 0.45], [x, y + 0.55, z], "FFC93C", neon=True) if c == "FF4FC8" else box([0.35, 0.35, 0.35], [x, y + 0.5, z], "FFF1A8")]
    return out


def jungle_fern():
    """A broad cluster of arching fronds, cheap: lets the canopy overlap with few boxes."""
    out = [box([1.2, 1.2, 1.2], [0, 0.6, 0], G1)]
    for k, yaw in enumerate(range(0, 360, 90)):
        out += blade(yaw + 20, (0, 0.9, 0), [(2.2, 2.0, 40), (2.6, 2.6, 4), (1.7, 1.8, -34)], [(G2, G3, TEAL), (TEAL, G2, G3)][k % 2], 0.3)
    return out


def wall_moss(bloom=PINK):
    """A moss lip with vines and flowers laid on a cliff face: hangs from the lip, wider than a CliffVine."""
    return [box([8.0, 0.8, 2.0], [0, 0.3, 0], G3), box([7.0, 1.4, 1.2], [0, -0.7, 0.4], G2)] + [
        box([0.9, ln, 0.5], [x, -ln / 2 - 0.5, 0.7], (G2, G1, G3)[k % 3]) for k, (x, ln) in enumerate(((-3.2, 6.5), (-1.6, 9.5), (0.2, 5.0), (1.7, 11.0), (3.1, 7.0)))
    ] + [box([0.9, 0.9, 0.7], [-1.6, -7.5, 0.8], bloom), box([0.8, 0.8, 0.7], [1.7, -8.5, 0.8], "C9A0FF"), box([0.7, 0.7, 0.7], [0.2, -3.6, 0.8], "FFC24A", neon=True)]


RECIPES = {
    "VioletRock": {"boxes": violet_rock(0)}, "VioletRockB": {"boxes": violet_rock(1)}, "CyanCrystals": {"boxes": cyan_crystals()},
    "BloomBed": {"boxes": bloom_bed()}, "BloomBedViolet": {"boxes": bloom_bed("C9A0FF", PINK)}, "JungleFern": {"boxes": jungle_fern()}, "WallMoss": {"boxes": wall_moss()},
    "BroadLeaf": {"boxes": broad_leaf()},
    "BroadleafTree": {"boxes": palm()},
    "GiantClover": {"boxes": clover()},
    "SpiralFernBig": {"boxes": spiral(1.7)},
    "GlowFlower": {"boxes": glow_flower("FFD060", "FFA828")},
    "GlowFlowerViolet": {"boxes": glow_flower("F0A0F0", "D860E0")},
    "WildTree": {"boxes": wild_tree("3F5E28", "66872F", "A8BE42")}, "WildTreeB": {"boxes": wild_tree("344F26", "4F7229", "8BA63A", 2.0)},
    "CanopyTree": {"boxes": canopy_tree(), "light": {"color": "FFC46B", "range": 24, "brightness": 1.2, "at": [5.5, 10.6, 1]}},
    "MossDrape": {"boxes": moss_drape()}, "RootLedge": {"boxes": root_ledge()},
    "CliffVine": {"boxes": cliff_vine()}, "Undergrowth": {"boxes": undergrowth(0)}, "UndergrowthGlow": {"boxes": undergrowth(1)},
    "CampBanner": {"boxes": banner()},
    "CampAwning": {"boxes": awning(), "light": {"color": "FFC46B", "range": 18, "brightness": 1.1, "at": [0, 5.6, 0]}},
    "CrashShip": {"boxes": ship(), "light": {"color": "5FE6F5", "range": 26, "brightness": 1.4, "at": [-2, 5, 9.5]}},
    "RuinColumn": {"boxes": pillar(8)},
    "RuinColumnLow": {"boxes": pillar(4, 1)},
    "RuinArch": {"boxes": ruin_arch()},
    "RuinWall": {"boxes": ruin_wall()},
    "ShrineTemple": {"boxes": temple(), "light": {"color": "FFD36B", "range": 34, "brightness": 1.8, "at": [0, 7, 2]}},
    "SkyRing": {"boxes": sky_ring()},
    "StarCap": {"boxes": star_cap()},
    "GiantCap": {"boxes": giant_cap("B45BE0", "D07CF0", "8A3FC0", "D860C8"), "light": {"color": "E8B0FF", "range": 26, "brightness": 1.2, "at": [0, 16, 0]}},
    "GiantCapB": {"boxes": giant_cap("6A5BE6", "8E86F5", "4A3FC0", "4AB8E0"), "light": {"color": "B0D8FF", "range": 26, "brightness": 1.2, "at": [0, 16, 0]}},
    "StarCapB": {"boxes": star_cap("6A5BE6", "8E86F5", "4AB0D8")},
    "CaveCrystal": {"boxes": cave_crystal()}, "CaveCrystalB": {"boxes": cave_crystal("CBA8FF", "F6B8E4", "A9B8FF")},
    "ShrineGate": {"boxes": shrine_gate(), "light": {"color": "FFD36B", "range": 30, "brightness": 2.2, "at": [0, 6, 4]}},
}


KINDS = {
    # round 14: broad second floor kinds that break the plain lawn, and a moss-green cliff wall
    "mossGrass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "2A7A34", "sideColor": "6A8A38", "bodyColor": "6E4232", "material": "Grass", "spawn": True},
    "cloverGrass": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantDirt", "color": "B4D448", "sideColor": "B0B045", "bodyColor": "7A4A38", "material": "Grass", "spawn": True},
    "mossCliff": {"top": "VerdantGrass", "side": "VerdantGrassSide", "body": "VerdantRock", "color": "5E8A34", "sideColor": "7C9440", "bodyColor": "A18DAE", "material": "Grass", "spawn": True},
    # round 15: violet-grey stone walls with a moss lip, a rock outcrop floor and a plain earth floor for patches
    "outcrop": {"top": "VerdantRock", "side": "VerdantRock", "body": "VerdantRock", "color": "A898C0", "sideColor": "8E7EA8", "bodyColor": "8E7EA8", "material": "Slate", "spawn": True},
    "earth": {"top": "VerdantDirt", "side": "VerdantDirt", "body": "VerdantDirt", "color": "9A6A48", "sideColor": "7A4E36", "bodyColor": "6A4230", "material": "Ground", "spawn": True},
}

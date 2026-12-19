"""Frostbyte's set pieces, after media/redesign-2026-12/design/concepts/preferred/02_Frostbyte.jpg: the snow-domed lodge with its dish, wooden
bridges with lanterns, blue banners, big violet and cyan crystal clusters, crystal pines, lavender boulders, frozen reeds, geysers and the
lit lanterns. Names the old kit already had (SnowPine, IceLantern, CrystalCluster ...) are redefined here so every place that uses them improves."""
from shape import arc, box, turn

SNOW, SNOW2, SNOW3 = "F4F8FF", "EAEAFB", "D8DCF4"
ICE, ICE2, ICE3, DEEP = "6FDCF0", "4FC4E6", "A8EEFA", "3F6FD0"
PINE1, PINE2, PINE3 = "27557F", "336E98", "5596B8"
ROCK1, ROCK2, ROCK3 = "5C63A8", "7C86C8", "9A96D0"
WOOD, WOOD2, WOOD3 = "C9843A", "8A5428", "DE9C50"
AMBER, AMBER2 = "FFC65E", "FFD27A"
CLOTH, CLOTH2 = "3A5CC8", "27409A"
BRASS, BRASS2 = "D9A441", "A8742C"
# crystal colour sets: body, mid, tip. Lit violet drifts to magenta on the paler blocks, so mids and tips sit nearer blue than the board shows
VIO = ("8B5CF6", "9A8CFF", "D0CAFF")
VIOB = ("9F86F8", "B4A0FA", "D2C4FC")  # the big clusters: at their size the deep violet glowed like a sign
VIO2 = ("A894F8", "BCACFA", "D8CCFC")
CYA = ("7CC8F2", "96D8F6", "B8E8FA")
CYA2 = ("8CD4F6", "7FE3FF", "BCEBFC")
PNK = ("E0A4EE", "EAB6F2", "F2CCF6")  # the board's orchid


def prism(h, w, cs, neon=True):
    """A faceted crystal standing on y = 0: a solid body and shoulder that take the light, one lit facet through both, a lit tip."""
    if w < 1.5:  # small chips stay simple
        return [box([w, h * 0.6, w], [0, h * 0.3, 0], cs[0], neon=neon), box([w * 0.6, h * 0.4, w * 0.6], [0, h * 0.8, 0], cs[2], neon=neon)]
    body, mid = {VIO: ("8A58DC", "A67CEC"), VIOB: ("9B62DE", "BC8CF0"), VIO2: ("A070E0", "C49AF2"), CYA: ("4FA8E0", "7ECDF2"), CYA2: ("5CB8E8", "92DAF6"), PNK: ("CF78DC", "E6A4EE")}[cs]
    return [box([w, h * 0.56, w], [0, h * 0.28, 0], body), box([w * 0.74, h * 0.26, w * 0.74], [0, h * 0.56 + h * 0.13, 0], mid),
            box([w * 0.3, h * 0.7, w * 1.04], [w * 0.16, h * 0.36, 0], cs[1], neon=neon), box([w * 0.46, h * 0.18, w * 0.46], [0, h * 0.91, 0], cs[2], neon=neon)]


def cluster(rows, base=True, rock=ROCK1):
    """rows = (x, z, height, width, roll, yaw, colours): crystals leaning out of a rock foot with snow on it."""
    out = []
    for x, z, h, w, roll, yaw, cs in rows:
        out += turn(prism(h, w, cs), yaw=yaw, roll=roll, at=(x, 0, z))
    if base:
        r = max(abs(x) + w for x, z, h, w, *_ in rows)
        out += [box([r * 1.5, 1.0, r * 1.3], [0, 0.5, 0], rock, "Slate", collide=True), box([r * 1.0, 0.8, r * 1.0], [r * 0.15, 1.3, 0], ROCK2, "Slate"),
                box([r * 1.1, 0.35, r * 0.8], [-r * 0.1, 1.55, 0.2], SNOW, "Snow")]
    return out


def crystal_big():
    return cluster([(0, 0, 16, 3.6, 4, 0, VIOB), (3.6, 1.2, 11, 2.8, -18, 30, CYA), (-3.4, -0.8, 12, 2.8, 20, 60, PNK), (1.6, -3.2, 8, 2.2, 8, 120, VIO2),
                    (-1.4, 3.4, 7, 2.2, -14, 200, CYA2), (5.4, -1.8, 5.5, 1.8, -28, 10, VIOB), (-5.6, 1.6, 6, 1.9, 30, 80, CYA)])


def crystal_small():
    return cluster([(0, 0, 8, 2.2, 5, 0, VIO), (2.1, 0.6, 5.2, 1.7, -20, 40, CYA), (-2, -0.4, 5.6, 1.7, 22, 90, VIO2), (0.4, -2, 3.6, 1.4, 6, 140, CYA2)])


def crystal_cyan():
    return cluster([(0, 0, 11, 2.8, -3, 0, CYA), (2.8, 0.8, 7.5, 2.2, -20, 50, CYA2), (-2.7, -0.6, 8, 2.2, 22, 100, CYA), (0.2, 2.8, 5.5, 1.8, -10, 160, VIO),
                    (-0.6, -2.8, 4.5, 1.6, 14, 220, CYA2)])


def spire(h=40):
    """The aurora ridge's crown: a tall violet crystal with a pink and a cyan one leaning at its foot, on stepped rock."""
    out = [box([14, 2.0, 12], [0, 1.0, 0], ROCK1, "Slate", collide=True), box([10, 2.0, 9], [0.4, 3.0, 0], ROCK2, "Slate", collide=True), box([6.5, 1.2, 6], [0, 4.6, 0], ROCK3, "Slate"),
           box([9, 0.5, 8], [0.2, 4.1, 0], SNOW, "Snow")]
    out += turn(prism(h * 0.8, 5.2, VIOB), yaw=10, roll=2, at=(0, 5, 0)) + turn(prism(h * 0.5, 3.6, PNK), yaw=40, roll=-17, at=(3.2, 4.5, 1))
    out += turn(prism(h * 0.42, 3.2, CYA), yaw=80, roll=19, at=(-3.2, 4.5, -0.6)) + turn(prism(h * 0.25, 2.4, VIO2), yaw=0, roll=-30, at=(1.5, 4, -3.4))
    return out


def ice_cliff_spires():
    """Vertical ice: a bundle of pale blue columns of uneven height, frozen at the foot of a fall."""
    out = [box([9, 1.2, 6], [0, 0.6, 0], SNOW2, "Snow", collide=True)]
    for x, z, h, w, c in ((-2.6, 0, 9, 2.4, ICE2), (0.2, 0.6, 13, 2.8, ICE), (2.9, -0.4, 8, 2.2, ICE3), (-0.6, -1.8, 6, 2.0, ICE3), (1.4, 1.9, 5, 1.8, ICE2)):
        out += [box([w, h, w], [x, 1.2 + h / 2, z], c, "Ice"), box([w * 0.7, 1.5, w * 0.7], [x, 1.2 + h + 0.75, z], SNOW3, "Ice"), box([w * 0.14, h * 0.8, w * 1.04], [x, 1.2 + h * 0.5, z], "7FE3FF", neon=True)]
    return out + [box([5, 0.5, 3.4], [0, 1.4, 0], SNOW, "Snow")]


def pine(tiers, base_w, tint, tip=SNOW):
    """A crystal pine: a stub trunk, notched tiers (two crossed slabs each) narrowing upward, snow lying on every tier, a snowy tip."""
    out = [box([1.5, 3, 1.5], [0, 1.5, 0], "5A4536", "Wood", collide=True)]
    y = 2.6
    for k in range(tiers):
        w, h = base_w * (1 - k / (tiers + 0.5)), 2.3
        a, b = (1.0, 0.58) if k % 2 else (0.58, 1.0)
        out += [box([w * a, h, w * b], [0, y + h / 2, 0], tint[k % 3]), box([w * b, h * 0.8, w * a], [0, y + h * 0.4, 0], tint[(k + 1) % 3]),
                box([w * 0.82, 0.55, w * 0.74], [0, y + h + 0.1, 0], SNOW, "Snow")]
        y += h
    return out + [box([0.9, 1.8, 0.9], [0, y + 0.8, 0], tip)]


def bush():
    return [box([3.2, 1.4, 3.2], [0, 0.7, 0], PINE1, "SmoothPlastic"), box([2.2, 1.2, 2.2], [0.3, 1.9, 0.2], PINE2, "SmoothPlastic"), box([3.6, 0.4, 3.4], [0, 1.45, 0], SNOW, "Snow"),
            box([1.6, 0.4, 1.6], [0.3, 2.65, 0.2], SNOW, "Snow"), box([0.5, 0.5, 0.5], [-1.1, 2.2, 0.8], "E79BFF", neon=True)]


def boulder(w, h, d, seed=0):
    """A lavender-blue rock: stacked blocks with a snow cap and a crystal chip."""
    return [box([w, h * 0.55, d], [0, h * 0.275, 0], ROCK1, "Slate", collide=True), box([w * 0.72, h * 0.4, d * 0.8], [0.1 * w, h * 0.55 + h * 0.2, 0.05 * d], ROCK2, "Slate", collide=True),
            box([w * 0.5, h * 0.25, d * 0.5], [-0.12 * w, h * 0.95 + h * 0.1, 0.1 * d], ROCK3, "Slate"), box([w * 0.78, 0.45, d * 0.86], [0.1 * w, h * 0.95, 0.05 * d], SNOW, "Snow"),
            box([w * 0.3, 0.8, d * 0.3], [-w * 0.3, h * 0.55 + 0.3, d * 0.3], "9AD8FF" if seed else "B48CFF", neon=True)]


def lantern(stone=True):
    """The camp's lantern: a stone foot, a wood post, a lit amber glass box under a snowy hat."""
    return [box([1.9, 1.1, 1.9], [0, 0.55, 0], ROCK1, "Slate", collide=True), box([0.7, 2.2, 0.7], [0, 2.2, 0], WOOD2, "Wood", collide=True), box([1.8, 0.35, 1.8], [0, 3.3, 0], WOOD2, "Wood"),
            box([1.3, 1.5, 1.3], [0, 4.2, 0], AMBER, neon=True), box([1.6, 0.35, 1.6], [0, 5.1, 0], WOOD2, "Wood"), box([1.2, 0.55, 1.2], [0, 5.5, 0], WOOD, "Wood"), box([1.9, 0.5, 1.9], [0, 5.95, 0], SNOW, "Snow"),
            box([0.15, 1.5, 1.4], [0, 4.2, 0], WOOD2, "Wood"), box([1.4, 1.5, 0.15], [0, 4.2, 0], WOOD2, "Wood")]


def banner():
    """A blue camp banner on a wood frame: a swallow-tailed cloth, a pale alien-cat face, a snowy top."""
    out = [box([0.5, 8.4, 0.5], [-2.2, 4.2, 0], WOOD2, "Wood", collide=True), box([0.5, 8.4, 0.5], [2.2, 4.2, 0], WOOD2, "Wood", collide=True), box([5.6, 0.5, 0.6], [0, 8.2, 0], WOOD, "Wood"),
           box([1.0, 0.7, 1.0], [-2.2, 8.8, 0], WOOD3, "Wood"), box([1.0, 0.7, 1.0], [2.2, 8.8, 0], WOOD3, "Wood"), box([5.6, 0.4, 0.9], [0, 9.2, 0], SNOW, "Snow"),
           box([3.8, 5.2, 0.25], [0, 5.3, 0.1], CLOTH, "Fabric"), box([1.8, 1.0, 0.25], [-0.95, 2.2, 0.1], CLOTH, "Fabric"), box([1.8, 1.0, 0.25], [0.95, 2.2, 0.1], CLOTH, "Fabric"),
           box([3.8, 0.4, 0.3], [0, 7.7, 0.12], CLOTH2, "Fabric"), box([0.4, 5.2, 0.3], [-1.7, 5.3, 0.12], CLOTH2, "Fabric"), box([0.4, 5.2, 0.3], [1.7, 5.3, 0.12], CLOTH2, "Fabric"),
           box([1.6, 1.3, 0.3], [0, 5.9, 0.15], SNOW), box([0.5, 0.7, 0.3], [-0.55, 6.9, 0.15], SNOW), box([0.5, 0.7, 0.3], [0.55, 6.9, 0.15], SNOW),
           box([0.3, 0.35, 0.34], [-0.4, 6.0, 0.15], "6FE3FF", neon=True), box([0.3, 0.35, 0.34], [0.4, 6.0, 0.15], "6FE3FF", neon=True), box([0.7, 0.35, 0.3], [0, 4.5, 0.15], SNOW)]
    return out


def camp_flag():
    return [box([1.6, 0.6, 1.6], [0, 0.3, 0], ROCK1, "Slate", collide=True), box([0.4, 8.6, 0.4], [0, 4.6, 0], WOOD2, "Wood", collide=True), box([0.8, 0.6, 0.8], [0, 9.2, 0], WOOD3, "Wood"),
            box([3.2, 2.6, 0.2], [1.8, 7.4, 0], CLOTH, "Fabric"), box([3.2, 0.4, 0.26], [1.8, 8.5, 0], CLOTH2, "Fabric"), box([1.4, 1.0, 0.24], [1.0, 5.7, 0], CLOTH, "Fabric"),
            box([1.0, 0.8, 0.26], [1.8, 7.4, 0], SNOW), box([0.4, 0.5, 0.28], [1.6, 8.0, 0], SNOW), box([0.4, 0.5, 0.28], [2.0, 8.0, 0], SNOW)]


def heater():
    """The heater station: stone plinth, a dark iron stove with four glowing vents, a flue and a lamp on top."""
    out = [box([4, 0.8, 4], [0, 0.4, 0], ROCK1, "Slate", collide=True), box([3.4, 0.6, 3.4], [0, 1.1, 0], ROCK2, "Slate", collide=True), box([2.6, 2.6, 2.6], [0, 2.7, 0], "4A3A4E", "Metal", collide=True)]
    for x, z, sx, sz in ((1.35, 0, 0.12, 1.7), (-1.35, 0, 0.12, 1.7), (0, 1.35, 1.7, 0.12), (0, -1.35, 1.7, 0.12)):
        out.append(box([sx, 1.3, sz], [x, 2.6, z], AMBER, neon=True))
    out += [box([3.0, 0.5, 3.0], [0, 4.2, 0], WOOD2, "Wood"), box([0.9, 1.6, 0.9], [0, 5.2, 0], "4A3A4E", "Metal"), box([1.5, 1.5, 1.5], [0, 6.6, 0], AMBER2, neon=True), box([2.0, 0.4, 2.0], [0, 7.55, 0], WOOD2, "Wood"),
            box([2.4, 0.5, 2.4], [0, 8.0, 0], SNOW, "Snow"), box([2.6, 0.4, 3.4], [0, 4.6, 0], SNOW, "Snow")]
    return out


def fence():
    return [box([0.5, 2.5, 0.5], [-2, 1.25, 0], WOOD2, "Wood", collide=True), box([0.5, 2.5, 0.5], [2, 1.25, 0], WOOD2, "Wood", collide=True), box([0.8, 0.35, 0.8], [-2, 2.7, 0], SNOW, "Snow"),
            box([0.8, 0.35, 0.8], [2, 2.7, 0], SNOW, "Snow"), box([4.4, 0.35, 0.3], [0, 2.0, 0], WOOD3, "WoodPlanks", collide=True), box([4.4, 0.35, 0.3], [0, 1.1, 0], WOOD3, "WoodPlanks", collide=True),
            box([3.2, 0.25, 0.5], [0, 2.3, 0], SNOW, "Snow")]


def reeds():
    """Frozen reeds: a clump of thin pale-blue stalks of different heights with glassy heads."""
    out = [box([3.4, 0.5, 3.0], [0, 0.25, 0], SNOW2, "Snow")]
    for x, z, h, c in ((0, 0, 6.5, ICE2), (1.0, 0.7, 4.8, ICE), (-1.0, 0.5, 5.4, ICE3), (0.5, -0.9, 3.6, ICE), (-0.7, -0.8, 4.2, ICE2), (1.3, -0.4, 5.8, ICE3)):
        out.append(box([0.5, h, 0.5], [x, 0.5 + h / 2, z], c, "Ice"))
    return out


def icicles():
    out = [box([4.6, 0.6, 0.9], [0, -0.3, 0], SNOW2, "Ice")]
    for x, ln, c in ((-1.8, 3.0, ICE3), (-0.6, 5.2, ICE), (0.8, 3.6, ICE3), (1.9, 2.2, ICE)):
        out.append(box([0.6, ln, 0.6], [x, -0.6 - ln / 2, 0], c, "Ice"))
    return out


def ice_shelf():
    """What breaks a tall wall up: a thick snow lip over the edge, blue ice sheets layered down the rock, icicles and one lit vein."""
    return [box([8.4, 1.3, 2.6], [0, 0.3, -0.3], SNOW, "Snow"), box([7.6, 2.4, 1.2], [0.3, -1.4, 0.3], ICE3), box([3.2, 7.4, 1.0], [-2, -4.2, 0.4], ICE), box([2.4, 10.4, 0.8], [1.0, -5.8, 0.35], ICE2), box([1.6, 5.2, 1.1], [3.2, -3.4, 0.4], ICE),
            box([4.4, 0.7, 1.8], [-1.7, -7.6, 0.6], SNOW2, "Snow"), box([0.7, 2.6, 0.7], [-3.0, -9.0, 0.6], ICE3), box([0.7, 3.4, 0.7], [-1.2, -9.4, 0.6], ICE), box([0.35, 8, 0.3], [1.1, -5.2, 0.8], "A8ECFF", neon=True)]


def drift():
    return [box([6, 0.9, 4], [0, 0.45, 0], SNOW, "Snow"), box([3.6, 0.7, 2.6], [0.8, 1.2, 0.2], SNOW, "Snow"), box([2.0, 0.5, 1.6], [-1.6, 1.0, -0.4], SNOW2, "Snow")]


def geyser():
    """After the board's geyser panel: a low ring of grey-blue rocks with snow caps round an orange lava disc, a puffy white steam column with a wide mushroom cap, and a turquoise melt pool of thin ice slabs."""
    out = []
    for k, (x, z, w, d, h) in enumerate(((4.8, 0, 2.6, 3.6, 1.8), (-4.8, 0.4, 2.6, 3.4, 2.0), (0.3, 4.8, 3.6, 2.6, 1.6), (-0.3, -4.8, 3.4, 2.6, 1.9), (3.4, 3.4, 2.8, 2.8, 1.4), (-3.5, -3.4, 2.8, 2.8, 1.6),
                                         (3.5, -3.3, 2.6, 2.6, 1.3), (-3.4, 3.5, 2.6, 2.6, 1.5))):
        out += [box([w, h, d], [x, h / 2, z], ("7A86B8", "6C78AC", "8892C2")[k % 3], "Slate", collide=True), box([w * 0.9, 0.4, d * 0.9], [x, h + 0.1, z], SNOW, "Snow")]
    out += [box([6.0, 0.4, 6.0], [0, 0.2, 0], "B4601A", "Slate"), box([5.0, 0.5, 5.0], [0, 0.45, 0], "FF9A20", neon=True), box([2.2, 0.6, 2.2], [0, 0.8, 0], "FFB347", neon=True)]
    for y, w in ((2.2, 2.2), (3.6, 2.8), (5.0, 2.4), (6.2, 3.0)):
        out.append(box([w, 1.5, w * 0.9], [0.15 * (y % 2), y, 0], "FFFFFF", "SmoothPlastic"))
    out += [box([7.2, 1.6, 6.4], [0, 7.7, 0], "F6F8FF", "SmoothPlastic"), box([5.2, 1.4, 4.8], [0.3, 8.9, 0.2], "FFFFFF", "SmoothPlastic"), box([3.0, 1.0, 3.0], [-0.4, 9.8, 0], "F0F4FF", "SmoothPlastic")]
    for x, z, w, d in ((-6.4, 6.6, 3.2, 2.4), (-3.0, 7.8, 2.8, 2.2), (0.6, 7.6, 3.2, 2.4), (3.6, 6.6, 2.6, 2.2), (-5.4, 9.4, 2.6, 2.0), (-1.4, 9.8, 3.0, 2.2)):
        out.append(box([w, 0.3, d], [x, 0.15, z], "30D0E0", "Ice"))
    out += [box([3.4, 0.45, 2.6], [-1.6, 0.1, 8.4], SNOW2, "Snow")]
    return out


def ice_arch():
    """The ice cave's gate, after the board's cave panel: a stepped blue-violet stone arch round a dark hollow, a huge cyan and violet crystal
    cluster glowing inside, stalactites hanging from the lintel, snow on top, a lit rim. The opening (x -4.4..4.4) is clear to walk through."""
    out = []
    TONE = ("4E5FB8", "6878CC", "8294DC")
    # courses of the arch: (inner edge, outer edge, y0, y1); each course steps in as it rises
    for k, (xi, xo, y0, y1) in enumerate(((4.4, 9.6, 0, 5.2), (4.4, 8.8, 5.2, 9.0), (3.8, 8.0, 9.0, 12.2), (2.6, 7.0, 12.2, 14.8), (1.2, 5.6, 14.8, 16.6))):
        for s in (-1, 1):
            out.append(box([xo - xi, y1 - y0, 4.0 - 0.3 * k], [s * (xi + xo) / 2, (y0 + y1) / 2, 0], TONE[(k + (s > 0)) % 3], "Slate", collide=(k < 3)))
            out.append(box([0.5, y1 - y0 - 0.4, 0.6], [s * (xi + 0.2), (y0 + y1) / 2, 1.6 - 0.15 * k], "7FE3FF", neon=True))
    out += [box([3.2, 1.8, 3.4], [0, 15.7, 0], TONE[2], "Slate"), box([11.4, 0.7, 4.0], [0, 17.0, 0], SNOW, "Snow"), box([7.6, 0.6, 3.4], [0, 17.6, 0], SNOW2, "Snow")]
    for s in (-1, 1):
        out += [box([5.6, 0.6, 4.4], [s * 7.0, 5.4, 0], SNOW, "Snow"), box([4.2, 0.5, 3.6], [s * 7.8, 9.2, 0], SNOW2, "Snow"), box([3.6, 0.5, 3.2], [s * 6.2, 12.5, 0], SNOW, "Snow")]
    # the hollow and what glows in it
    out += [box([9.0, 13.6, 0.5], [0, 6.8, -1.6], "070C26", "SmoothPlastic"), box([7.6, 10.0, 0.4], [0, 5.4, -1.3], "0C1A4A", "SmoothPlastic"), box([3.6, 5.0, 0.3], [0, 3.4, -1.05], "30C8D8", neon=True),
            box([8.8, 0.3, 3.0], [0, 0.2, -0.4], "3FA8FF", neon=True)]
    out += turn(prism(8, 2.4, CYA2), yaw=10, roll=-4, at=(-0.6, 0, -0.8)) + turn(prism(6, 2.0, CYA), yaw=60, roll=-12, at=(1.4, 0, -0.6)) + turn(prism(5, 1.8, CYA2), yaw=70, roll=14, at=(-2.2, 0, -0.5))
    for s in (-1, 1):
        out += turn(prism(8.5, 2.6, CYA), yaw=20, roll=-14 * s, at=(10.8 * s, 0, 1.4)) + turn(prism(5.6, 2.0, VIO), yaw=70, roll=15 * s, at=(12.0 * s, 0, -0.6))
        out += [box([1.4, 1.0, 1.4], [10.8 * s, 0.5, 1.4], ROCK1, "Slate", collide=True)]
    for x, ln in ((-4.0, 3.2), (-2.8, 4.8), (-1.4, 3.4), (0, 5.4), (1.4, 3.6), (2.8, 4.6), (4.0, 3.0)):
        out.append(box([0.7, ln, 0.7], [x, 12.4 - ln / 2, 1.2], "F4FAFF", "Ice"))
    MAG = ("B070E8", "C890F4", "F0D0FF")
    out += turn(cluster([(0, 0, 14, 4.2, 3, 0, VIOB), (-4.6, 1.4, 11, 3.4, 14, 30, VIOB), (4.2, 1.0, 12, 3.6, -12, 60, VIOB), (-2.4, 3.6, 5.5, 2.2, 10, 120, PNK)], rock=ROCK2), at=(-14.5, 0, 6.0))
    return out


def fall_curtain():
    """The board's frozen cascade, built over the face of a cliff the river runs down (face at z = 0, facing +Z, feet on the lower level): a broad sheet of
    pale cyan ice ribs of uneven length, deep blue shadow between them, lit rims, a snow lip on top and a heap of ice blocks at the foot."""
    out = [box([17, 1.6, 2.4], [0, 25.8, 0.8], SNOW, "Snow"), box([13, 0.7, 1.8], [0, 26.8, 0.9], SNOW2, "Snow")]
    V1, V2, V3 = "4FD8F5", "6FE6FA", "8FEEFF"
    cols = ((-7.2, 2.0, 24, V1), (-5.2, 2.2, 21, V2), (-3.0, 2.2, 25, V3), (-0.8, 2.4, 22, V1), (1.5, 2.2, 25, V2), (3.7, 2.2, 20, V3), (5.8, 2.2, 23, V1), (7.6, 1.8, 18, V2))
    for k, (x, w, h, c) in enumerate(cols):
        z = 0.5 + 0.4 * (k % 3)
        out += [box([w, h, 0.9], [x, 25.2 - h / 2, z], c, "Ice"), box([w * 0.5, 1.4, 1.2], [x + 0.2, 25.2 - h - 0.5, z + 0.1], SNOW3, "Ice"), box([0.28, h * 0.84, 0.3], [x - w * 0.28, 24.8 - h * 0.45, z + 0.55], "9AF0FF", neon=True)]
    out += [box([14, 20, 0.5], [0, 14.6, 0.1], "2FB4E8", "Ice"), box([4, 22, 0.4], [-1.6, 14, 0.4], "6FEAFF", neon=True)]
    for x, z, w, h in ((-5.6, 2.2, 3.6, 2.2), (-1.0, 2.8, 4.2, 2.8), (3.6, 2.4, 3.8, 2.4), (6.6, 2.0, 2.8, 1.8), (1.4, 4.2, 3.0, 1.6)):
        out += [box([w, h, w * 0.8], [x, h / 2, z], ICE3, "Ice", collide=True), box([w * 0.7, 0.4, w * 0.6], [x, h + 0.2, z], SNOW, "Snow")]
    return out


def ice_spire():
    return [box([3.4, 0.9, 3.4], [0, 0.45, 0], SNOW2, "Snow", collide=True), box([2.4, 4.4, 2.4], [0, 3.1, 0], ICE2, "Ice", collide=True), box([1.7, 3.6, 1.7], [0.1, 7.1, 0], ICE, "Ice"), box([1.0, 2.6, 1.0], [0.1, 10.2, 0], ICE3, "Ice"),
            box([0.5, 1.4, 0.5], [0.1, 12.2, 0], "BFF0FF", neon=True), box([0.3, 3.8, 0.9], [1.25, 3.4, 0], "7FE3FF", neon=True)]


def snow_log():
    return [box([5, 1.4, 1.4], [0, 0.7, 0], WOOD2, "Wood", collide=True), box([3.4, 1.2, 1.2], [0.4, 1.9, 0.3], WOOD, "Wood"), box([5.2, 0.4, 1.0], [0, 1.45, 0], SNOW, "Snow"), box([0.3, 1.0, 1.0], [2.55, 0.7, 0], "D9B58A")]


# --- the lodge -------------------------------------------------------------------------------------------------------------------

def lodge():
    """The snow-domed lodge: a stone foot with steps, wood walls round an amber window, a stepped snow dome on a wood band, a chimney and
    a brass satellite dish on the back of the roof. Faces +Z."""
    out = [box([21, 1.2, 19], [0, 0.6, 0], ROCK1, "Slate", collide=True), box([19.5, 0.9, 17.5], [0, 1.65, 0], ROCK2, "Slate", collide=True)]
    for k, (w, y) in enumerate(((9, 0.5), (8, 1.0), (7, 1.5))):
        out.append(box([w, 0.6, 1.6], [0, y - 0.2, 9.6 + 1.5 * (2 - k) * 0.0 + (2 - k) * 1.5 - 0.7], (ROCK2, ROCK3, ROCK2)[k], "Slate", collide=True))
    out += [box([16.4, 7.4, 14.4], [0, 6.2, 0], WOOD, "WoodPlanks", collide=True), box([17.0, 3.6, 15.0], [0, 3.9, 0], "B9AEE0", "Slate", collide=True, tile="VerdantRock"), box([17.6, 0.6, 15.6], [0, 5.9, 0], SNOW, "Snow"),
            box([17, 0.7, 15], [0, 9.9, 0], WOOD2, "Wood")]

    for x in (-8.3, 8.3):
        for z in (-7.3, 7.3):
            out.append(box([1.3, 6.8, 1.3], [x, 5.6, z], WOOD2, "Wood", collide=True))
    # chamfers at the corners so the walls read round
    for x in (-8.2, 8.2):
        for z in (-7.2, 7.2):
            out.append(box([2.6, 6.0, 2.6], [x * 0.93, 5.6, z * 0.93], WOOD3, "Wood", yaw=45.0))
    # the big arched window and door at the front
    out += [box([7.6, 5.2, 0.5], [0, 5.2, 7.5], WOOD2, "Wood"), box([6.2, 4.2, 0.55], [0, 5.0, 7.6], AMBER, neon=True), box([5.0, 0.8, 0.6], [0, 7.6, 7.55], WOOD2, "Wood"),
            box([0.4, 4.4, 0.65], [-1.5, 5.0, 7.65], WOOD2, "Wood"), box([0.4, 4.4, 0.65], [1.5, 5.0, 7.65], WOOD2, "Wood"), box([6.4, 0.4, 0.65], [0, 5.4, 7.65], WOOD2, "Wood"),
            box([4.4, 0.7, 0.6], [0, 7.8, 7.7], AMBER2, neon=True), box([2.6, 0.5, 0.55], [0, 8.2, 7.65], AMBER, neon=True)]
    for sx in (-1, 1):
        out += [box([0.5, 3.0, 2.6], [8.45 * sx, 5.6, 0.2], WOOD2, "Wood"), box([0.55, 2.3, 1.9], [8.5 * sx, 5.6, 0.2], AMBER, neon=True), box([0.6, 0.3, 2.3], [8.55 * sx, 5.6, 0.2], WOOD2, "Wood"),
                box([2.4, 2.4, 0.5], [4.6 * sx, 5.4, -7.5], WOOD2, "Wood"), box([1.8, 1.8, 0.55], [4.6 * sx, 5.4, -7.5], AMBER, neon=True)]
    # snow dome: each layer is a box and the same box turned a quarter (an octagon from above)
    def layer(w, h, y, c):
        return [box([w, h, w * 0.88], [0, y, 0], c, "Snow"), box([w * 0.8, h, w * 0.8], [0, y, 0], c, "Snow", yaw=45.0)]
    out += layer(19, 1.0, 9.2, SNOW2) + layer(17.4, 1.6, 10.3, SNOW) + [box([15.2, 0.6, 13.2], [0, 11.3, 0], WOOD2, "Wood")] + layer(14.6, 1.6, 12.2, SNOW) + layer(12.4, 1.6, 13.8, SNOW2) + \
        layer(9.8, 1.6, 15.4, SNOW) + layer(7.2, 1.5, 17.0, SNOW2) + layer(4.6, 1.4, 18.4, SNOW) + layer(2.2, 1.0, 19.5, SNOW2)
    for x in (-5, 0, 5):
        out.append(box([0.7, 1.4, 15.4], [x * 1.6, 12.2, 0], WOOD3, "Wood"))
    for x, ln in ((-8, 1.8), (-5.5, 1.1), (-2.5, 2.0), (1, 1.2), (4, 2.2), (7, 1.4)):
        out.append(box([1.1, ln, 0.9], [x, 8.6 - ln / 2 - 0.35, 8.4], ICE3, "Ice"))
    # chimney
    out += [box([2.8, 6, 2.8], [5.4, 14.0, -3.4], ROCK2, "Slate"), box([3.2, 0.7, 3.2], [5.4, 17.3, -3.4], ROCK1, "Slate"), box([3.0, 0.5, 3.0], [5.4, 17.8, -3.4], SNOW, "Snow"), box([1.2, 0.5, 1.2], [5.4, 17.7, -3.4], AMBER, neon=True)]
    # dish: a pole, a tilted brass bowl with a rim and a feed arm
    out += [box([0.9, 3.4, 0.9], [-3.4, 20.2, -3.2], WOOD2, "Wood"), box([1.6, 0.5, 1.6], [-3.4, 18.4, -3.2], BRASS2, "Metal")]
    bowl = [box([7.2, 0.5, 7.2], [0, 0, 0], BRASS, "Metal"), box([5.0, 0.5, 5.0], [0, 0.4, 0], "E8C46A", "Metal"), box([2.4, 0.5, 2.4], [0, 0.8, 0], BRASS, "Metal"),
            box([7.6, 0.7, 0.8], [0, 0.35, 3.5], BRASS2, "Metal"), box([7.6, 0.7, 0.8], [0, 0.35, -3.5], BRASS2, "Metal"), box([0.8, 0.7, 6.2], [3.5, 0.35, 0], BRASS2, "Metal"), box([0.8, 0.7, 6.2], [-3.5, 0.35, 0], BRASS2, "Metal"),
            box([0.3, 3.6, 0.3], [0, 2.4, 0], BRASS2, "Metal"), box([0.9, 0.9, 0.9], [0, 4.4, 0], "6FE3FF", neon=True)]
    out += turn(bowl, yaw=-35, roll=-38, at=(-3.4, 22.2, -3.2))
    # porch: two posts, a snowy hood, lanterns
    for x in (-4.6, 4.6):
        out += [box([0.8, 6.2, 0.8], [x, 4.6, 11.4], WOOD2, "Wood", collide=True), box([1.3, 0.5, 1.3], [x, 1.8, 11.4], WOOD3, "Wood"), box([1.0, 1.0, 1.0], [x, 6.4, 11.8], AMBER, neon=True), box([1.4, 0.4, 1.4], [x, 7.0, 11.8], WOOD2, "Wood")]
    out += [box([11, 0.6, 5], [0, 7.8, 9.6], WOOD2, "Wood"), box([11.6, 0.6, 5.4], [0, 8.4, 9.6], SNOW, "Snow"), box([7, 0.5, 3.4], [0, 8.9, 9.8], SNOW2, "Snow")]
    # firewood stack and a crate beside the door
    out += [box([4, 1.0, 1.4], [-10.2, 1.7, 3], WOOD2, "Wood", collide=True), box([3.4, 1.0, 1.2], [-10.2, 2.7, 3], WOOD, "Wood"), box([4.2, 0.4, 1.6], [-10.2, 3.3, 3], SNOW, "Snow")]
    return out


def bridge(length, dp, rails=True):
    """A wooden bridge along X, deck top at y = 0.2, legs down by `dp`: plank bays, beams, rail posts, two lamp posts with amber lanterns and snow caps."""
    n = int(length // 4)
    L = n * 4.0
    out = [box([L, 0.7, 0.8], [0, -0.7, 2.1], WOOD2, "Wood", collide=True), box([L, 0.7, 0.8], [0, -0.7, -2.1], WOOD2, "Wood", collide=True)]
    for i in range(n):
        x = -L / 2 + 2 + 4 * i
        out += [box([3.9, 0.5, 5.4], [x, -0.05, 0], (WOOD3, WOOD)[i % 2], "WoodPlanks", collide=True)]
        for z in (-2.4, 2.4):
            out += [box([0.5, 2.4, 0.5], [x - 2 + (0 if i else 0), 1.4, z], WOOD2, "Wood")]
        out += [box([3.3, 0.3, 1.8], [x + 0.2, 0.3, 0.5 * (-1) ** i], SNOW, "Snow")]
    for z in (-2.4, 2.4):
        out += [box([0.5, 2.4, 0.5], [L / 2, 1.4, z], WOOD2, "Wood")]
        out += [box([L, 0.35, 0.35], [0, 2.3, z], WOOD3, "Wood"), box([L, 0.3, 0.3], [0, 1.2, z], WOOD3, "Wood"), box([L, 0.25, 0.5], [0, 2.55, z], SNOW, "Snow")]
    for x in (-L / 2, L / 2):
        for z in (-2.7, 2.7):
            out += [box([0.8, 4.2, 0.8], [x, 2.1, z], WOOD2, "Wood", collide=True), box([1.1, 1.1, 1.1], [x, 4.7, z], AMBER, neon=True), box([1.5, 0.4, 1.5], [x, 5.4, z], WOOD2, "Wood"), box([1.8, 0.45, 1.8], [x, 5.8, z], SNOW, "Snow")]
    out += [box([2, 0.5, 5.8], [-L / 2 - 1.1, -0.2, 0], SNOW2, "Snow"), box([2, 0.5, 5.8], [L / 2 + 1.1, -0.2, 0], SNOW2, "Snow")]
    if dp > 1:
        for x in range(-int(L // 8) * 4, int(L // 8) * 4 + 1, 8) if n >= 3 else (-L / 4, L / 4):
            for z in (-2.1, 2.1):
                out += [box([0.9, dp, 0.9], [x, -1.0 - dp / 2, z], WOOD2, "Wood", collide=True)]
            out += [box([0.35, dp * 0.9, 0.35], [x, -1.0 - dp * 0.5, 0], WOOD3, "Wood", roll=0.0), box([0.4, 0.4, 4.8], [x, -1.0 - dp * 0.45, 0], WOOD3, "Wood")]
    return out


def aurora_arc():
    """A pink-violet neon ring on two rock feet: the board's aurora-ridge arc."""
    out = [box([6, 1.6, 5], [-9, 0.8, 0], ROCK1, "Slate", collide=True), box([6, 1.6, 5], [9, 0.8, 0], ROCK1, "Slate", collide=True), box([4, 0.4, 3.4], [-9, 1.8, 0], SNOW, "Snow"), box([4, 0.4, 3.4], [9, 1.8, 0], SNOW, "Snow")]
    out += arc(9.5, (0, 2, 0), 0, 180, 13, [3.0, 1.5, 1.8], ["EE98FF", "B48CFF", "7FE3FF"], neon=True)
    out += turn(prism(8, 2.2, PNK), yaw=0, roll=10, at=(-9.5, 1.6, 0.4)) + turn(prism(6, 1.8, CYA), yaw=60, roll=-12, at=(10, 1.6, 0.6))
    return out


def shrine_crystals():
    return cluster([(0, 0, 14, 3.2, 3, 0, VIO), (3.2, 0.6, 9, 2.4, -16, 30, PNK), (-3.2, 0, 10, 2.4, 18, 70, CYA), (1.2, -3, 6, 2, 8, 110, VIO2)])


def vent():
    """The geyser's mouth: a few grey-blue rim stones and the lit core (the ring and its plume come from GeyserRing)."""
    return [box([2.0, 0.3, 2.0], [0, 0.15, 0], "FFB347", "Neon"), box([1.4, 0.8, 1.4], [3.2, 0.4, 0], "7A86B8", "Slate"), box([1.4, 0.8, 1.4], [-3.2, 0.4, 0], "6C78AC", "Slate")]


def cone():
    return [box([5, 1.4, 5], [0, 0.7, 0], "7A86B8", "Slate", collide=True), box([3.4, 1.2, 3.4], [0.2, 2.0, 0], "6C78AC", "Slate", collide=True), box([3.9, 0.4, 3.9], [0, 1.5, 0], SNOW, "Snow"), box([2.4, 0.4, 2.4], [0.2, 2.8, 0], SNOW, "Snow")]


RECIPES = {
    "GeyserVent": {"boxes": vent(), "light": {"color": "FFA23B", "range": 16, "brightness": 1.3, "at": [0, 2, 0]}},
    "FrostCone": {"boxes": cone()},
    "SnowLodge": {"boxes": lodge(), "light": {"color": "FFC46B", "range": 34, "brightness": 1.8, "at": [0, 5, 10]}},
    "WoodBridge": {"boxes": bridge(16, 3)},
    "WoodBridgeLong": {"boxes": bridge(24, 2)},
    "WoodBridgeHigh": {"boxes": bridge(16, 14)},
    "FrostBanner": {"boxes": banner()},
    "CrystalBig": {"boxes": crystal_big(), "light": {"color": "A878FF", "range": 26, "brightness": 1.6, "at": [0, 8, 0]}},
    "CrystalBigCyan": {"boxes": crystal_cyan()},
    "CrystalCluster": {"boxes": crystal_small(), "light": {"color": "8B5CF6", "range": 18, "brightness": 1.5, "at": [0, 3.5, 0]}},
    "CrystalClusterS": {"boxes": cluster([(0, 0, 5.4, 1.8, 6, 0, VIO), (1.6, 0.4, 3.4, 1.3, -22, 40, CYA2), (-1.5, -0.3, 3.8, 1.4, 20, 90, PNK)])},
    "ShrineCrystals": {"boxes": shrine_crystals()},
    "RidgeSpire": {"boxes": spire(40), "light": {"color": "C890FF", "range": 40, "brightness": 1.8, "at": [0, 14, 0]}},
    "FallCurtain": {"boxes": fall_curtain(), "light": {"color": "7FE3FF", "range": 30, "brightness": 1.4, "at": [0, 12, 4]}},
    "IceFallColumns": {"boxes": ice_cliff_spires()},
    "AuroraArc": {"boxes": aurora_arc()},
    "FrostPine": {"boxes": pine(5, 8.0, ("2FA4C0", "48BED4", "3AAFC8"))},
    "FrostPineB": {"boxes": pine(4, 6.6, ("3AAFC8", "5FCBDE", "48BED4"))},
    "CrystalPine": {"boxes": pine(5, 8.0, ("4EB8D0", "6AD0E2", "8EE0EE"))},
    "FrostBush": {"boxes": bush()},
    "LavenderRock": {"boxes": boulder(4.6, 3.2, 4.0)},
    "LavenderRockB": {"boxes": boulder(6.4, 4.4, 5.2, 1)},
    "AmberLantern": {"boxes": lantern(), "light": {"color": "FFC46B", "range": 16, "brightness": 1.2, "at": [0, 4.2, 0]}},
    "HeaterStation": {"boxes": heater(), "light": {"color": "FFB347", "range": 22, "brightness": 2, "at": [0, 5, 0]}},
    "SnowFence": {"boxes": fence()},
    "FrozenReeds": {"boxes": reeds()},
    "CliffIcicles": {"hang": True, "boxes": icicles()},
    "IceShelf": {"hang": True, "boxes": ice_shelf()},
    "FrostDrift": {"boxes": drift()},
    "GeyserRing": {"boxes": geyser()},
    "CaveSpire": {"boxes": cluster([(0, 0, 9, 2.4, 4, 0, CYA), (2.4, 0.4, 6, 1.9, -19, 40, PNK), (-2.2, -0.4, 6.6, 1.9, 20, 90, VIOB)])},
    "IceArch": {"boxes": ice_arch(), "light": {"color": "7FE3FF", "range": 22, "brightness": 1.5, "at": [0, 6, 2]}},
}

KINDS = {
    "geo": {"top": "Snow", "side": "SnowSide", "body": "PackedSnow", "color": "ECEEFF", "sideColor": "D8DCF4", "bodyColor": "C8CEEE", "material": "Snow", "spawn": True},
    "geoRock": {"top": "VerdantRock", "side": "VerdantRock", "body": "VerdantRock", "color": "9AA6D8", "sideColor": "7A86B8", "bodyColor": "6C78AC", "material": "Slate", "spawn": True},
    # snow on top, a lavender-blue rock face (the VerdantRock tile, tinted), for the hero cliffs and the world's rim
    "iceCliff": {"top": "Snow", "side": "VerdantRock", "body": "VerdantRock", "color": "F4F8FF", "sideColor": "7A78C8", "bodyColor": "5A58B0", "material": "Slate", "spawn": False},
    # the same for mid-distance shelves where wild aliens may spawn
    "snowShelf": {"top": "Snow", "side": "VerdantRock", "body": "VerdantRock", "color": "EEF4FF", "sideColor": "B09EAC", "bodyColor": "887892", "material": "Slate", "spawn": True},
    # snow in shade, the board's lavender drifts: breaks up the white plain
    "snowShade": {"top": "FrostShade", "side": "SnowSide", "body": "PackedSnow", "color": "E6E8FA", "sideColor": "D8DCF4", "bodyColor": "C8CEEE", "material": "Snow", "spawn": True},
    # the cave's ring wall: indigo-purple rock with a snow top
    "caveRock": {"top": "Snow", "side": "VerdantRock", "body": "VerdantRock", "color": "F4F4FF", "sideColor": "6A68C0", "bodyColor": "504EA8", "material": "Slate", "spawn": False},
    # the frozen falls: a bright cyan sheet that glows
    "iceFall": {"top": "FrozenWater", "side": "Ice", "body": "Ice", "color": "4FD2FF", "sideColor": "4FD2FF", "bodyColor": "4FD2FF", "material": "Neon", "spawn": False},
}

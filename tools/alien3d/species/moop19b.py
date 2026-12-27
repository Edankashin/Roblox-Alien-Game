"""Moop (species id Mossbop), after the approved source (media/alien-production-v4/aliens/Moop/approved_source.png) and the
Round 19B brief: a plump clover creature with a readable face and little grounded feet. Identity kept: moss ball, big dark
eyes in cream frames, a two-leaf sprout, white, pink and yellow flowers, four stub feet. New: the mass is a few large
chamfered volumes (no microcube shell), the face sits under a moss brow so it reads from the side, and the back has its own
hump, tuft and flowers so it is never a flat green wall."""
import math
from core import Spec, deg, mat_mul, mat_vec

MID, LIGHT, DARK, DEEP = "5FA82E", "9BD23C", "468A2A", "3A7426"
LIME, FOOT = "B4DE4A", "4F9630"
CREAM, NAVY, MOUTH, BLUSH = "FFF6E0", "1B1440", "8A5A2B", "FF9DB5"
LEAF, RIB, STEM = "7CCB3A", "B9EA6C", "4E9A2E"
WHITE, PINK, YELLOW, CORE = "FFFFFF", "FFB7D0", "FFD24A", "FF9A1F"


def flower(s, at, rot, petal, size=1.0, group="Body"):
    """A five-block flower lying in its local x-z plane, its face along local -y."""
    def put(name, local, dims, col, bevel, glow=False):
        off = mat_vec(rot, tuple(v * size for v in local))
        s.block(name, tuple(at[i] + off[i] for i in range(3)), tuple(d * size for d in dims), col, bevel * size, rot, group, shadow=False)
    put("FlowerCore", (0, -.05, 0), (.17, .14, .17), CORE, .04)
    for dx, dz in ((-.17, 0), (.17, 0), (0, .17), (0, -.17)):
        put("Petal", (dx, 0, dz), (.2, .09, .2), petal, .05)


def build():
    s = Spec("Mossbop", scale=0.86)  # about 3.3 units tall with the sprout: 2.87 studs, the height of the model it replaces
    B = s.block
    # primary volumes: one plump body, a lighter crown, a darker belly, a rear hump
    B("Body", (0, 0, 1.12), (2.2, 1.96, 1.62), MID, .44)
    B("Crown", (0, -.02, 1.9), (1.72, 1.52, .4), LIGHT, .19)
    B("CrownTop", (0, 0, 2.14), (1.2, 1.06, .3), LIME, .14)
    B("Belly", (0, .02, .62), (1.92, 1.72, .52), DARK, .22)
    B("Hump", (0, .92, 1.12), (1.5, .5, 1.08), DARK, .22)
    B("TailTuft", (0, 1.22, .74), (.56, .36, .46), LIME, .14)
    B("TailTuftTip", (0, 1.4, .86), (.3, .24, .26), LIGHT, .09)
    # stepped moss accents: cheeks, a brow over the face, two side tufts set back
    for j in (-1, 1):
        B("Cheek", (j * 1.08, -.38, .92), (.24, .46, .4), LIGHT, .11, deg(0, 0, j * 8))
        B("SideTuftA", (j * 1.1, .1, 1.52), (.26, .44, .36), LIME, .11, deg(10, 0, j * -6))
        B("SideTuftB", (j * 1.06, .58, 1.06), (.3, .5, .46), DARK, .12, deg(-8, 0, j * 10))
        B("SideTuftC", (j * 1.02, .2, .62), (.26, .4, .3), LIGHT, .1)
        B("TopTuft", (j * .58, .42, 2.08), (.46, .5, .3), MID, .12)
    B("Brow", (0, -.93, 1.63), (1.5, .3, .24), LIGHT, .11)
    for j in (-1, 1):
        B("BrowTuft", (j * .5, -.99, 1.72), (.5, .26, .22), MID, .09)
        # face: cream frames, dark eyes with a glint, a small mouth, blush
    for j, tag in ((-1, "R"), (1, "L")):
        x = j * .5
        B("Eye" + tag, (x, -1.0, 1.14), (.58, .12, .68), CREAM, .08)
        B("Pupil", (x, -1.06, 1.13), (.5, .07, .6), NAVY, .07, shadow=False)
        B("Glint", (x - .11, -1.1, 1.29), (.19, .03, .19), WHITE, 0, shadow=False)
        B("GlintSmall", (x + .1, -1.105, .98), (.08, .03, .08), "6F63C8", 0, shadow=False)
        B("Blush", (j * .9, -.96, .82), (.2, .08, .12), BLUSH, .03, shadow=False)
    B("Mouth", (0, -1.0, .7), (.26, .06, .07), "2A4A1C", 0, shadow=False)
    for j in (-1, 1):
        B("MouthEnd", (j * .15, -1.0, .75), (.07, .06, .07), "2A4A1C", 0, shadow=False)
    # four stub feet, planted, the front pair showing under the chin
    for fx, tagx in ((-1, "R"), (1, "L")):
        for fy, tagy in ((-1, "F"), (1, "B")):
            g = "leg" + tagy + tagx
            B("Foot", (fx * .5, fy * .46 - .06, .2), (.56, .6, .4), FOOT, .13, group=g)
            B("Toe", (fx * .5, fy * .46 - .06 + fy * .3 * (1 if fy < 0 else .6), .11), (.46, .2, .22), DEEP, .07, group=g, shadow=False)
            s.pivot(g, (fx * .5, fy * .46, .42), '{ { kind = "sway", amp = 3, period = 2.6, phase = %s, axis = "x" } }' % ("0" if fx * fy > 0 else "0.5"))
    # the sprout: a stem and two leaves with a rib, the big one to the alien's left
    B("Stem", (0, 0, 2.42), (.2, .2, .5), STEM, .06)
    big = deg(0, -38, 0)
    def leaf(prefix, base, rot, size, group):
        ux = mat_vec(rot, (1, 0, 0))
        def at(t):
            return tuple(base[k] + ux[k] * t * size for k in range(3))
        B(prefix + "Root", at(.16), (.3 * size, .12, .26 * size), LEAF, .05, rot, group=group)
        B(prefix + "Mid", at(.5), (.5 * size, .15, .52 * size), LEAF, .07, rot, group=group)
        B(prefix + "Tip", at(.84), (.3 * size, .12, .3 * size), LIME, .06, rot, group=group)
        B(prefix + "Rib", at(.5), (.8 * size, .18, .07 * size), RIB, 0, rot, group=group, shadow=False)
    leaf("LeafBig", (.06, 0, 2.6), big, .95, "leafL")
    leaf("LeafSmall", (-.06, 0, 2.58), deg(0, 180 + 32, 0), .66, "leafR")
    s.pivot("leafL", (.06, 0, 2.52), '{ { kind = "sway", amp = 6, period = 2.8, phase = 0.5, axis = "z" } }')
    s.pivot("leafR", (-.06, 0, 2.5), '{ { kind = "sway", amp = 6, period = 2.8, phase = 0, axis = "z" } }')
    # flowers: front crown, both sides and two on the back, so every view carries the identity
    flower(s, (-.62, -.98, 1.86), deg(-24, 0, 10), WHITE, 1.3)
    flower(s, (.74, -.92, 1.9), deg(-26, 0, -12), PINK, 1.15)
    flower(s, (-1.2, .1, 1.5), deg(0, 0, -90), YELLOW, 1.0)
    flower(s, (1.2, .3, 1.36), deg(0, 0, 90), WHITE, .9)
    flower(s, (-.4, 1.2, 1.36), deg(0, 0, 180), PINK, 1.1)
    flower(s, (.46, 1.19, .98), deg(0, 0, 180), YELLOW, .9)
    flower(s, (.1, .72, 2.12), deg(-80, 0, 180), WHITE, .9)
    s.lids = [("EyeR", MID), ("EyeL", MID)]
    return s

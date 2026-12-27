"""Round 19C revision, pass 4 (19B kept in moop19b.py): the calm 19B face with eyes 20% bigger and a one-block closed smile on a muzzle, a lower
rounded cap, fewer larger flowers with yellow centres, a bent leaf pair with veins on a short thick stem, a lighter yellow-green body with moss
bumps, readable feet, a grounded squash root. Moop (species id Mossbop), after the approved source (media/alien-production-v4/aliens/Moop/approved_source.png) and the
Round 19B brief: a plump clover creature with a readable face and little grounded feet. Identity kept: moss ball, big dark
eyes in cream frames, a two-leaf sprout, white, pink and yellow flowers, four stub feet. New: the mass is a few large
chamfered volumes (no microcube shell), the face sits under a moss brow so it reads from the side, and the back has its own
hump, tuft and flowers so it is never a flat green wall."""
import math
from core import Spec, deg, mat_mul, mat_vec, axis_angle

MID, LIGHT, DARK, DEEP = "72B534", "A8DA48", "559A32", "3F7A24"
LIME, FOOT = "C2E455", "5E9E36"
CREAM, NAVY, MOUTH, BLUSH = "FFF6E0", "1B1440", "8A5A2B", "FF9DB5"
LEAF, RIB, STEM = "7CCB3A", "B9EA6C", "4E9A2E"
WHITE, PINK, YELLOW, CORE = "FFFFFF", "FFB7D0", "FFD24A", "FFD93B"


def flower(s, at, rot, petal, size=1.0, group="Body", core=CORE):
    """A five-block flower lying in its local x-z plane, its face along local -y."""
    def put(name, local, dims, col, bevel, glow=False):
        off = mat_vec(rot, tuple(v * size for v in local))
        s.block(name, tuple(at[i] + off[i] for i in range(3)), tuple(d * size for d in dims), col, bevel * size, rot, group, shadow=False)
    put("FlowerCore", (0, -.05, 0), (.17, .14, .17), core, .04)
    for dx, dz in ((-.17, 0), (.17, 0), (0, .17), (0, -.17)):
        put("Petal", (dx, 0, dz), (.2, .09, .2), petal, .05)


def build():
    s = Spec("Mossbop", scale=0.86)  # about 3.3 units tall with the sprout: 2.87 studs, the height of the model it replaces
    B = s.block
    # primary volumes: one plump body, a lighter crown, a darker belly, a rear hump
    B("Body", (0, 0, 1.12), (2.2, 1.96, 1.62), MID, .44)
    B("Crown", (0, -.02, 1.82), (1.78, 1.58, .3), LIGHT, .15)
    B("CapRound", (0, 0, 1.7), (2.0, 1.76, .3), LIGHT, .14)
    B("CrownTop", (0, 0, 2.0), (1.2, 1.06, .22), LIME, .1)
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
        B("TopTuft", (j * .58, .42, 1.96), (.46, .5, .28), MID, .12)
        B("MossCubeA", (j * 1.12, -.2, 1.2), (.22, .3, .26), LIGHT, .07)
        B("MossCubeB", (j * 1.1, .4, 1.78), (.2, .28, .22), DARK, .06)
        B("MossCubeC", (j * 1.06, -.55, 1.5), (.2, .26, .2), LIME, .06)
        B("MossCubeD", (j * .7, .9, 1.9), (.26, .24, .22), LIGHT, .07)
    B("Brow", (0, -.93, 1.63), (1.5, .3, .24), LIGHT, .11)
    for j in (-1, 1):
        B("BrowTuft", (j * .5, -.99, 1.72), (.5, .26, .22), MID, .09)
    for j, tag in ((-1, "R"), (1, "L")):
        x = j * .5
        B("Eye" + tag, (x, -1.0, 1.13), (.66, .12, .8), CREAM, .08)
        B("Pupil", (x, -1.06, 1.12), (.57, .07, .71), NAVY, .07, shadow=False)
        B("Glint", (x - .13, -1.1, 1.32), (.22, .03, .22), WHITE, 0, shadow=False)
        B("GlintSmall", (x + .12, -1.105, .9), (.09, .03, .09), "6F63C8", 0, shadow=False)
        B("Blush", (j * .98, -.95, .74), (.22, .08, .16), BLUSH, .04, shadow=False)
    # a lighter muzzle carries a clear closed smile, one block thick
    B("Muzzle", (0, -.97, .5), (1.0, .22, .36), LIGHT, .1)
    for i in range(-3, 4):
        B("Smile", (i * .1, -1.1, .47 + .12 * (i / 3) ** 2), (.12, .07, .1), "3B1F14", 0, shadow=False)
    # four stub feet, planted, the front pair showing under the chin
    for fx, tagx in ((-1, "R"), (1, "L")):
        for fy, tagy in ((-1, "F"), (1, "B")):
            g = "leg" + tagy + tagx
            B("Foot", (fx * .5, fy * .46 - .06, .2), (.56, .6, .4), FOOT, .13, group=g)
            B("Toe", (fx * .5, fy * .46 - .06 + fy * .3 * (1 if fy < 0 else .6), .11), (.46, .2, .22), DEEP, .07, group=g, shadow=False)
            s.pivot(g, (fx * .5, fy * .46, .42), '{ { kind = "sway", amp = 3, period = 2.6, phase = %s, axis = "x" } }' % ("0" if fx * fy > 0 else "0.5"))
    # the sprout: a short thick stem and a pair of broad leaves, each bent in two steps with a vein
    B("Stem", (0, 0, 2.26), (.28, .28, .36), STEM, .08)
    top = (0, 0, 2.42)

    def leaf(prefix, start, side, elev, curl, yaw, size, group):
        cur = start
        for i, (ln, wd, col) in enumerate(((.3, .34, LEAF), (.52, .66, LEAF), (.46, .62, LEAF), (.3, .36, LIME))):
            e = elev - curl * i
            ry = -e if side > 0 else 180 + e
            rot = mat_mul(axis_angle((0, 0, 1), math.radians(yaw)), axis_angle((0, 1, 0), math.radians(ry)))
            d = mat_vec(rot, (1, 0, 0))
            L = ln * size
            c = tuple(cur[k] + d[k] * L / 2 for k in range(3))
            B(prefix + str(i), c, (L, .16, wd * size), col, .07, rot, group=group)
            B(prefix + "Vein" + str(i), c, (L * 1.02, .2, .07 * size), RIB, 0, rot, group=group, shadow=False)
            cur = tuple(cur[k] + d[k] * L for k in range(3))
    leaf("LeafBig", (.08, 0, top[2] + .1), 1, 34, 11, -8, 1.0, "leafL")
    leaf("LeafSmall", (-.08, 0, top[2] + .08), -1, 44, 9, 8, .74, "leafR")
    s.pivot("leafL", (.08, 0, top[2] + .05), '{ { kind = "sway", amp = 6, period = 2.8, phase = 0.5, axis = "z" } }')
    s.pivot("leafR", (-.08, 0, top[2] + .03), '{ { kind = "sway", amp = 6, period = 2.8, phase = 0, axis = "z" } }')
    # three larger flowers with yellow centres, off the face: a white one and a yellow one on the sides, a white one on the back
    flower(s, (-1.18, .02, 1.55), deg(0, 0, -90), WHITE, 1.7)
    flower(s, (1.16, .12, 1.45), deg(0, 0, 90), YELLOW, 1.7, core="FF9A1F")
    flower(s, (-.3, 1.2, 1.4), deg(0, 0, 180), WHITE, 1.6)
    # grounded idle: the whole body squashes and stretches about its feet; nothing lifts off the ground
    s.root = '{ { kind = "squash", amp = 0.04, period = 2.4, phase = 0, axis = "y" } }'
    s.lids = [("EyeR", MID), ("EyeL", MID)]
    return s

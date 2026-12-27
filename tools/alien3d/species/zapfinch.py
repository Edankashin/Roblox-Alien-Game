"""Round 19C revision, pass 4 (19B kept in zapfinch19b.py): the 19B face and fan, with the blind reviewers' fixes: eye blocks 25% larger with an
upper-left highlight, light cheeks, a raised longer beak over a darker lower mandible, a green eye edge and a beak tip step in the side view,
tapered wings with a yellow tip, thicker antennae, feet 30% larger. The feather fan is exactly the owner-approved one. Zapfinch, from the owner's Round 19B study (reference/round19b/Verdant19B/Zapfinch/build.py), block for block, with the
blocks sorted into the animated groups of the game's rig: Body, legR, legL, wingR, wingL, tail. Changes from the study: groups,
and a slightly deeper rear (rump and train) so the back view never reads as a flat card."""
import math
from core import Spec, axis_angle, mat_mul, mat_vec

C = dict(t="00B3BF", c="39EBEF", w="FFFCF4", n="102447", b="1349BC", g="76CC28", a="168FFC", y="FFD327", o="FF8521", l="00959F", p="401432")


def build():
    s = Spec("Zapfinch", scale=0.92)  # 3.77 units tall with the beacons: about 3.47 studs, the height of the model it replaces
    B = s.block
    B("Body", (0, 0, 1.09), (1.34, 1.24, 1.32), C["t"], .3)
    B("Bib", (0, -.54, 1.08), (.89, .43, 1.14), C["w"], .19)
    B("Head", (0, -.34, 2.13), (1.61, 1.36, 1.35), C["c"], .27)
    B("Mask", (0, -.91, 2.15), (1.56, .48, .91), C["w"], .19)
    B("Chin", (0, -.88, 1.78), (.91, .37, .48), C["t"], .11)
    for j, tag in ((-1, "R"), (1, "L")):
        x = j * .44
        B("Eye" + tag, (x, -1.155, 2.16), (.59, .17, .71), C["n"], .07)
        B("Iris", (x - j * .03, -1.24, 2.1), (.4, .06, .46), "7DFF42", .025, shadow=False)
        B("EyeEdge", (j * .775, -.92, 2.16), (.07, .24, .42), "7DFF42", .02, shadow=False)
        B("Pupil", (x - j * .05, -1.275, 2.12), (.21, .045, .3), C["n"], 0, shadow=False)
        B("Glint", (x - .13, -1.31, 2.33), (.17, .04, .17), C["w"], 0, shadow=False)
        B("Cheek", (j * .66, -1.14, 1.86), (.26, .09, .16), "BFFAFF", .02, shadow=False)
        B("Temple", (j * .77, -.46, 2.24), (.18, .72, .31), C["w"], .07, (.24, 0, 0))
        B("Ear", (j * .8, -.18, 2.37), (.155, .4, .23), C["b"], .065, (.37, 0, 0))
        B("Antenna", (j * .39, -.32, 3.11), (.27, .28, .97), C["l"], .04, (.2, j * .36, 0))
        B("Beacon", (j * .565, -.406, 3.58), (.54, .53, .54), C["y"], .15, glow=True)
        B("Spark", (j * .565 - .07, -.614, 3.61), (.12, .04, .1), C["w"], 0, shadow=False)
        wing, leg = "wing" + tag, "leg" + tag
        B("Wing", (j * .71, -.06, 1.11), (.48, .94, .77), C["l"], .18, (.32, 0, 0), group=wing)
        B("WingCovert", (j * .87, -.18, 1.23), (.26, .73, .55), C["c"], .115, (.32, 0, 0), group=wing)
        B("WingTaper", (j * .78, .2, .93), (.3, .6, .34), C["b"], .08, (.4, 0, 0), group=wing)
        B("WingTip", (j * .78, .56, .78), (.2, .3, .24), C["y"], .06, (.4, 0, 0), group=wing)
        B("Leg", (j * .36, 0, .39), (.26, .28, .51), C["o"], .04, group=leg)
        B("Foot", (j * .36, -.22, .15), (.78, 1.04, .3), C["y"], .1, group=leg)
        for k in (-1, 1):
            B("Toe", (j * .36 + .2 * k, -.7, .12), (.28, .35, .22), C["o"], .05, group=leg, shadow=False)
        s.pivot(wing, (j * .62, -.1, 1.45), '{ { kind = "flap", amp = %d, period = 1.2, phase = 0, axis = "z" } }' % (15 * -j))
        s.pivot(leg, (j * .36, 0, .62), '{ { kind = "sway", amp = 3, period = 2.6, phase = %s, axis = "x" } }' % ("0" if j < 0 else "0.5"))
    B("Mouth", (0, -1.25, 1.95), (.52, .5, .2), C["p"])
    B("Beak", (0, -1.35, 2.1), (.62, .66, .24), C["y"], .09, (.2, 0, 0))
    B("BeakTip", (0, -1.62, 2.07), (.3, .14, .13), C["y"], .04, (.2, 0, 0))
    B("Mandible", (0, -1.27, 1.78), (.5, .5, .15), "C9560F", .05, (-.28, 0, 0))
    # Concave fan: nine solid feather shafts, each with two-sided markings, raked back so the fan has depth from the side
    origin = (0, .54, .99)
    for i in range(-4, 5):
        a = math.radians(i * 25)
        d = (math.sin(a), .41 + .23 * math.cos(a), math.cos(a))
        n = math.sqrt(sum(v * v for v in d))
        d = tuple(v / n for v in d)
        q = mat_mul(axis_angle((0, 1, 0), a), axis_angle((1, 0, 0), -math.asin(d[1])))

        def plume(t, w, h, depth, col, offset=0.0, bevel=.125):
            off = mat_vec(q, (0, offset, 0))
            B("Fan%+d" % i, tuple(origin[k] + d[k] * t + off[k] for k in range(3)), (w, depth, h), col, bevel, q, group="tail",
              shadow=(offset == 0.0))

        plume(1.07, .54, 1.71, .34, C["b"], bevel=0)
        plume(1.88, .79, 1.04, .39, C["y"])
        for side in (-1, 1):
            plume(1.4, .54, 1.05, .19, C["a"], side * .192)
            plume(1.69, .34, .59, .14, C["b"], side * .276)
    for i in range(-2, 3):
        a2 = math.radians(i * 30)
        q2 = mat_mul(axis_angle((0, 1, 0), a2), axis_angle((1, 0, 0), math.radians(-8)))
        up = mat_vec(q2, (0, 0, 1))
        B("FanInner%+d" % i, (up[0] * .95, .36 + up[1] * .95, 1.0 + up[2] * .95), (.4, .22, 1.1), C["a"], .1, q2, group="tail")
        B("FanInnerTip%+d" % i, (up[0] * 1.5, .36 + up[1] * 1.5, 1.0 + up[2] * 1.5), (.3, .2, .3), C["w"], .08, q2, group="tail", shadow=False)
    B("Rump", (0, .84, .94), (1.12, .78, .92), C["l"], .24, group="tail")
    B("RumpCap", (0, 1.02, 1.3), (.8, .5, .36), C["c"], .12, group="tail")
    for j in (-1, 0, 1):
        B("Train", (j * .32, 1.42, .8 - abs(j) * .11), (.38, 1.4, .5), C["a"] if j else C["c"], .14, (-.29, 0, -j * .26), group="tail")
        B("TrainBand", (j * .47, 2.02, .62 - abs(j) * .11), (.34, .39, .42), C["y"], .11, (-.29, 0, -j * .26), group="tail")
    s.pivot("tail", (0, .6, .95), '{ { kind = "wag", amp = 10, period = 2.6, phase = 0, axis = "y" } }')
    s.root = '{ { kind = "bob", amp = 0.05, period = 1.1, phase = 0, axis = "y" } }'
    s.flourish = '''{
			every = 7, length = 2.2,
			moves = {
				{ part = "root", kind = "hop", amp = 0.35, axis = "y", at = 0, length = 0.6 },
				{ part = "wingL", kind = "flare", amp = -35, axis = "z", at = 0, length = 0.8 },
				{ part = "wingR", kind = "flare", amp = 35, axis = "z", at = 0, length = 0.8 },
				{ part = "tail", kind = "swish", amp = 18, axis = "y", at = 0.6, length = 0.9 },
				{ part = "root", kind = "squash", amp = 0.1, axis = "y", at = 1.6, length = 0.6 },
			},
		}'''
    s.lids = [("EyeR", C["w"]), ("EyeL", C["w"])]
    return s

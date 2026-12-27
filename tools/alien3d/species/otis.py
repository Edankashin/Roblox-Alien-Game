"""Round 19C revision (19B kept in otis19b.py). Otis, after the approved source (media/alien-production-v4/aliens/Otis/approved_source.png)
and the Round 11 geometry (a round helmet ball with a ring rim and tentacles that curl). Changes from 19B: a dome built from six
thinner chamfered steps that follow an ellipsoid in all three axes (semi-transparent glass), a ring of rim blocks and an arch that
follow the dome, a darker interior backdrop with a lighter face plate and a gap to the glass, larger glowing eyes, eight tentacles that
arc and taper from hip to a curled tip, proper five-point stars, and small emissive lights on the collar, pack and hips.

Spec axes are Blender's: x the viewer's right, -y the face, z up."""
import math
from core import Spec, deg, axis_angle, mat_mul, euler

CREAM, CREAMD, ORANGE, ORANGED = "F2E3C6", "D8C4A0", "F08A24", "C96A14"
METAL, DARK = "8A8798", "3B3A4C"
PURPLE, ACCENT, DEEP = "8A3FE0", "B07CF5", "6A2FC0"
HEAD, HEADTOP = "7425CC", "9552E0"  # a richer purple for the octopus so it does not wash out behind the glass
CYAN, YELLOW, GLASS, BLUE = "47E6F2", "FFD84A", "CDBEFF", "2F6FD6"
FACE, BACKDROP, GREEN, RED = "EBD6FF", "261B52", "6CFF8A", "FF5A4A"

DOME_ALPHA = .8  # Studio Transparency of the glass (Glass material); the render uses a near-clear material
SPH_Z, SPH_R, SPH_STEPS, SPH_TOP = 2.0, 1.19, 5, 80  # the glass sphere: centre height, radius, height steps, elevation of the last ring (degrees)
DOME_BASE, DOME_A, DOME_C, DOME_LAYERS = 1.9, 1.2, 1.15, 6


def star(s, name, centre, side, radius, colour):
    """A five-point star on a plate facing +x (side 1) or -x (side -1): five tapered spokes and a core, glowing."""
    cx, cy, cz = centre
    for k in range(5):
        a = math.radians(90 + 72 * k)  # spoke direction in the plate's (y, z) plane, one pointing up
        for r0, r1, w in ((0.0, .5, .3), (.5, 1.0, .15)):
            rm = (r0 + r1) / 2 * radius
            ln = (r1 - r0) * radius * 1.12
            py, pz = math.cos(a) * rm, math.sin(a) * rm
            rot = euler(a - math.pi / 2, 0, 0)  # a box long along local z, turned about x to the spoke angle
            s.block(name, (cx + .02 * side, cy + py, cz + pz), (.05, w * radius * .7, ln), colour, 0, rot, glow=True, shadow=False)
    s.block(name, (cx + .02 * side, cy, cz), (.05, .3 * radius, .3 * radius), colour, 0, glow=True, shadow=False)


def build():
    s = Spec("Otis", scale=0.86)
    B = s.block
    # chassis: a dark metal core, a cream collar, orange armour at the four diagonals
    B("Core", (0, 0, 1.12), (1.9, 1.9, .62), DARK, .22)
    B("Collar", (0, 0, 1.5), (2.3, 2.3, .4), CREAM, .16)
    B("Skirt", (0, 0, .86), (1.5, 1.5, .3), METAL, .12)
    for a in (45, 135, 225, 315):
        r = math.radians(a)
        B("Armour", (math.sin(r) * 1.06, math.cos(r) * 1.06, 1.36), (.74, .42, .56), ORANGE, .12, deg(0, 0, -a))
    # emissive collar lights: a row on the front, one on each side
    for x, col in ((-.82, CYAN), (-.58, YELLOW), (.58, YELLOW), (.82, CYAN)):
        B("CollarLed", (x, -1.18, 1.52), (.11, .06, .09), col, 0, glow=True, shadow=False)
    for j in (-1, 1):
        for y, col in ((-.5, GREEN), (.5, CYAN)):
            B("CollarLed", (j * 1.18, y, 1.52), (.06, .11, .09), col, 0, glow=True, shadow=False)
    # chest plate with two cyan bars
    B("Chest", (0, -1.2, 1.24), (1.3, .3, .86), CREAM, .1)
    B("ChestInset", (0, -1.36, 1.24), (.98, .06, .56), DARK, .02, shadow=False)
    for z in (1.36, 1.14):
        B("ChestBar", (0, -1.39, z), (.76, .05, .13), CYAN, 0, glow=True, shadow=False)
    for x in (-.58, .58):
        for z in (1.62, .88):
            B("ChestLed", (x, -1.37, z), (.08, .05, .07), CYAN, 0, glow=True, shadow=False)
    # eight tentacle legs, each an arc: a hip ring, four tapering segments along a curve, a lit strip, a curled tip
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        dx, dy = math.sin(a), math.cos(a)
        yaw = euler(0, 0, -a)
        P0, P1, P2 = (1.1, .98), (2.12, 1.18), (2.14, .2)
        pts = []
        for n in range(5):
            u = n / 4
            pts.append(((1 - u) ** 2 * P0[0] + 2 * u * (1 - u) * P1[0] + u * u * P2[0],
                        (1 - u) ** 2 * P0[1] + 2 * u * (1 - u) * P1[1] + u * u * P2[1]))
        for n in range(4):
            (u0, z0), (u1, z1) = pts[n], pts[n + 1]
            ln = math.hypot(u1 - u0, z1 - z0)
            ang = math.atan2(z1 - z0, u1 - u0)
            w = .55 - .06 * n  # tapering, 25% thicker than pass 3
            rot = mat_mul(yaw, axis_angle((1, 0, 0), ang))
            cu, cz = (u0 + u1) / 2, (z0 + z1) / 2
            B("Tentacle", (dx * cu, dy * cu, cz), (w, ln + .1, w), PURPLE if n % 2 == 0 else DEEP, .1, rot)
            if n == 1:  # one lit strip per leg joint
                nu, nz = -(z1 - z0) / ln, (u1 - u0) / ln  # outward normal of the arc
                off = w / 2 + .02
                B("TentacleStrip", (dx * (cu + nu * off), dy * (cu + nu * off), cz + nz * off), (.12, ln * .8, .1), CYAN, 0, rot, glow=True, shadow=False)
        B("Hip", (dx * 1.12, dy * 1.12, .98), (.52, .48, .52), ORANGE, .12, yaw)
        B("Joint", (dx * pts[2][0], dy * pts[2][0], pts[2][1]), (.42, .3, .42), ORANGED, .1,
          mat_mul(yaw, axis_angle((1, 0, 0), math.atan2(pts[3][1] - pts[1][1], pts[3][0] - pts[1][0]))))
        # the curled tip: the arc turns outward and up
        tu, tz = pts[4]
        B("TipA", (dx * (tu + .16), dy * (tu + .16), tz + .02), (.26, .34, .24), ACCENT, .08, mat_mul(yaw, axis_angle((1, 0, 0), math.radians(18))))
        B("TipB", (dx * (tu + .36), dy * (tu + .36), tz + .12), (.26, .3, .26), ACCENT, .1, mat_mul(yaw, axis_angle((1, 0, 0), math.radians(55))))
        B("TipPad", (dx * (tu + .56), dy * (tu + .56), tz + .3), (.3, .3, .26), "D9B8FF", .12, mat_mul(yaw, axis_angle((1, 0, 0), math.radians(70))))
    # helmet: the 19B frame (cream ring at the collar, cream arch with diagonal ribs over the top, orange side hubs, the yellow light on its
    # orange cap) around a true glass sphere of 5 height steps, each an octagonal ring of thin flush panes (round from every side)
    B("Ring", (0, 0, 1.8), (2.22, 2.22, .36), CREAM, .12)
    for j in (-1, 1):
        B("FrameDiag", (j * .78, 0, 3.08), (.62, .4, .24), CREAM, .09, deg(0, j * 45, 0))
        B("FrameDiagLow", (j * .98, 0, 1.98), (.3, .4, .34), ORANGE, .1)
        B("FrameSeg", (j * .5, 0, 3.32), (.3, .42, .2), ORANGE, .07)
    B("ArchTop", (0, 0, 3.3), (1.1, .36, .22), CREAM, .09)
    for j in (-1, 1):
        B("ArchPost", (j * 1.02, 0, 2.5), (.22, .36, .9), CREAM, .08)
        B("EarBolt", (j * 1.16, 0, 2.5), (.3, .56, .56), ORANGE, .12)
        B("EarCap", (j * 1.33, 0, 2.5), (.1, .3, .3), DARK, .04, shadow=False)
        B("EarLed", (j * 1.37, -.16, 2.62), (.06, .09, .09), CYAN, 0, glow=True, shadow=False)
    B("LightBase", (0, 0, 3.48), (.78, .56, .2), ORANGE, .08)
    B("Light", (0, 0, 3.66), (.58, .42, .26), YELLOW, .09, glow=True)
    B("LightCap", (0, 0, 3.82), (.36, .3, .08), CREAM, .03, shadow=False)
    # the glass sphere: centre (0, 0, SPH_Z), radius SPH_R; ring i spans elevation STEP*i .. STEP*(i+1); 8 panes a ring, each tangent to the sphere
    for i in range(SPH_STEPS):
        phi = math.radians(SPH_TOP / SPH_STEPS * (i + .5))
        dphi = math.radians(SPH_TOP / SPH_STEPS)
        r = SPH_R * math.cos(phi)
        width = 2 * r * math.tan(math.pi / 8) * 1.03
        height = SPH_R * dphi * 1.03
        for k in range(8):
            th = math.radians(45 * k + 22.5)
            n = (math.cos(phi) * math.sin(th), math.cos(phi) * math.cos(th), math.sin(phi))
            t = (math.cos(th), -math.sin(th), 0.0)
            zv = (t[1] * n[2] - t[2] * n[1], t[2] * n[0] - t[0] * n[2], t[0] * n[1] - t[1] * n[0])
            rot = tuple(tuple((t, n, zv)[c][rr] for c in range(3)) for rr in range(3))
            pos = tuple(c + SPH_R * v for c, v in zip((0, 0, SPH_Z), n))
            B("Dome", pos, (width, .05, height), GLASS, .015, rot, alpha=DOME_ALPHA)
    B("Dome", (0, 0, SPH_Z + SPH_R * math.sin(math.radians(SPH_TOP)) + .02), (SPH_R * .42, SPH_R * .42, .05), GLASS, .015, alpha=DOME_ALPHA)
    # one small crack stroke and one highlight sliver on the front of the glass
    def glass_front(x, z):
        return -math.sqrt(max(.01, SPH_R ** 2 - x * x - (z - SPH_Z) ** 2)) - .03
    B("Crack", (.38, glass_front(.38, 2.78), 2.78), (.04, .03, .3), "FFFFFF", 0, deg(0, 34, 0), shadow=False)
    B("GlassGlint", (-.62, glass_front(-.62, 2.68), 2.68), (.07, .03, .5), "FFFFFF", 0, deg(0, 20, 0), shadow=False)
    # interior: a dark backdrop behind the face, so the lighter face stands clear of the glass
    B("Backdrop", (0, .62, 2.3), (1.4, .14, .96), BACKDROP, .34, shadow=False)
    # the octopus: a round head with a lighter face plate, big glowing eyes, curled face tentacles
    B("Head", (0, -.22, 2.36), (1.5, 1.3, 1.16), HEAD, .4)
    B("HeadTop", (0, -.18, 2.9), (.8, .7, .18), HEADTOP, .09)
    B("FacePlate", (0, -.8, 2.38), (1.34, .1, .82), FACE, .12, shadow=False)
    for j, tag in ((-1, "R"), (1, "L")):
        B("Eye" + tag, (j * .36, -.86, 2.4), (.6, .12, .7), "1A1030", .07)
        B("EyeGlow", (j * .36, -.925, 2.4), (.46, .06, .54), "FFF07A", .04, glow=True, shadow=False)
        B("EyePupil", (j * .36 + j * .02, -.985, 2.36), (.2, .07, .36), "120A28", .02, shadow=False)
        B("EyeGlint", (j * .36 - .1, -.975, 2.57), (.14, .04, .14), "FFFFFF", 0, shadow=False)
        B("Spot", (j * .42, -.45, 2.88), (.16, .16, .08), ACCENT, .03, shadow=False)
        for n in range(2):
            B("FaceArm", (j * (.36 + .12 * n), -.72 - .08 * n, 1.98 - .06 * n), (.24 - .04 * n, .26, .3 - .04 * n), DEEP if n == 0 else ACCENT, .08)
    B("FaceArm", (0, -.78, 1.96), (.26, .28, .3), PURPLE, .08)
    # side plates: blue with a yellow five-point star on each side
    for j in (-1, 1):
        B("SidePlate", (j * 1.26, -.1, 1.3), (.16, .78, .7), BLUE, .06)
        star(s, "Star", (j * 1.35, -.1, 1.3), j, .27, YELLOW)
    for j in (-1, 1):
        B("Shoulder", (j * .98, -.62, 1.74), (.5, .5, .3), ORANGE, .1, deg(0, 0, j * 40))
    # reactor backpack: a dark block, three cyan cells with cream caps and orange bands, two feed pipes, status lights
    B("Pack", (0, 1.28, 1.72), (1.5, .6, 1.16), DARK, .16)
    for z in (2.2, 1.24):
        B("PackStrap", (0, 1.46, z), (1.62, .36, .12), ORANGE, .04)
    B("PackTop", (0, 1.22, 2.36), (1.1, .44, .2), METAL, .08)
    for x in (-.46, 0, .46):
        B("Cell", (x, 1.62, 1.72), (.34, .3, .78), CYAN, .1, glow=True)
        B("CellCap", (x, 1.62, 2.16), (.4, .36, .14), CREAM, .05, shadow=False)
        B("CellBase", (x, 1.62, 1.28), (.4, .36, .14), CREAM, .05, shadow=False)
        B("CellBand", (x, 1.66, 1.72), (.38, .3, .12), ORANGE, .03, shadow=False)
    for x, col in ((-.62, GREEN), (0, YELLOW), (.62, RED)):
        B("PackLed", (x, 1.5, 2.34), (.12, .08, .1), col, 0, glow=True, shadow=False)
    for j in (-1, 1):
        B("Pipe", (j * .82, 1.12, 2.06), (.16, .5, .16), METAL, .05, deg(24, 0, 0))
        B("PipeElbow", (j * .82, .82, 1.94), (.2, .2, .34), DARK, .06)
    # dish antenna on the left shoulder, behind the dome (the moving part)
    mast = deg(-14, 18, 0)
    B("Mast", (1.02, .86, 2.5), (.13, .13, 1.5), DARK, .03, mast, group="antenna")
    B("MastJoint", (.93, .78, 1.86), (.3, .3, .26), ORANGE, .08, group="antenna")
    dish = deg(-52, 26, 0)
    B("Dish", (1.3, .98, 3.4), (1.08, .66, .18), CREAMD, .08, dish, group="antenna")
    B("DishCross", (1.3, .98, 3.4), (.66, 1.08, .18), CREAMD, .08, dish, group="antenna")
    B("DishRim", (1.3, .98, 3.4), (.9, .9, .22), CREAMD, .09, dish, group="antenna")
    B("DishMount", (1.17, .9, 3.12), (.26, .26, .34), METAL, .06, mast, group="antenna")
    B("DishInner", (1.31, .93, 3.46), (.62, .62, .12), CREAMD, .05, dish, group="antenna", shadow=False)
    B("DishPin", (1.34, .84, 3.56), (.1, .1, .36), METAL, .02, dish, group="antenna", shadow=False)
    B("DishTip", (1.37, .72, 3.7), (.16, .16, .16), CYAN, .04, dish, group="antenna", glow=True, shadow=False)
    s.pivot("antenna", (.93, .78, 1.86), '{ { kind = "sway", amp = 6, period = 2.8, phase = 0, axis = "z" } }')
    s.flourish = '''{
			every = 10, length = 2,
			moves = {
				{ part = "root", kind = "hop", amp = 0.25, axis = "y", at = 0, length = 0.5 },
				{ part = "antenna", kind = "swish", amp = 18, axis = "z", at = 0.3, length = 1.2 },
			},
		}'''
    s.lids = [("EyeR", PURPLE), ("EyeL", PURPLE)]
    return s

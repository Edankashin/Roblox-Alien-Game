"""Emberfall's Caldera, after media/redesign-2026-12/design/concepts/preferred/04_Emberfall.jpg (the big volcano, centre top): a broad
ragged stepped cone about 2 to 1 wide to tall with ridged shoulders either side, a wide glowing crater with a bright eruption core,
branching lava rivers down the camp side (+Z) that pool at the foot, and a big billowing plume."""
import math
from shape import box

OR, OR2, YEL, PALE = "FF6A1A", "FF7A24", "FFC83A", "FFF0A0"
ROCK = ("7A6A98", "6A5A88", "5A4B78", "4E4068")
HI = "9A8AB6"


def rad(s, th):
    """Surface radius of a tier made of a square of side s and the same square turned 45 degrees, at azimuth th (radians)."""
    def sq(p):
        return 0.5 * s / max(abs(math.cos(p)), abs(math.sin(p)))
    return max(sq(th), sq(th - math.pi / 4))


JIT = (1.0, 0.93, 1.04, 0.9, 1.0, 0.95, 1.06, 0.92)


def cone(cx, cz, R, H, th, rtop, tones, seed=0):
    """Ragged stepped cone: each tier's two slabs differ in size so the ledges are uneven. Returns (boxes, tiers[(y, h, side)])."""
    out, tiers, n = [], [], int(H / th)
    for k in range(n):
        t = (k + 1) / n
        r = rtop + (R - rtop) * (1 - t) ** 1.2
        s = r * 1.55
        yb = k * th
        tiers.append((yb, th, s))
        out.append(box([s * JIT[(k + seed) % 8], th, s * JIT[(k + seed + 3) % 8]], [cx, yb + th / 2, cz], tones[k % len(tones)], "Slate"))
        out.append(box([s * JIT[(k + seed + 5) % 8], th + 0.04, s * JIT[(k + seed + 1) % 8]], [cx, yb + th / 2, cz], tones[(k + 1) % len(tones)], "Slate", yaw=45))
    return out, tiers


def spurs(cx, cz, tiers, azs, tones):
    """Dark ridge ribs splaying down the slope: a stack of shrinking blocks along each azimuth."""
    out, n = [], len(tiers)
    for a, lo, hi in azs:
        th = math.radians(a)
        for k in range(lo, hi):
            yb, h, s = tiers[k]
            r = rad(s, th) + 0.5 + (n - k) * 0.5 + (2.5 if k % 2 else 0)
            w = 5.0 + 7.0 * (1 - k / n)
            out.append(box([w, h, 7.0 + (k % 3) * 2], [cx + r * math.cos(th), yb + h / 2, cz + r * math.sin(th)], tones[(k + int(a)) % len(tones)], "Slate", yaw=round(90 - a)))
    return out


def stream(cx, cz, tiers, th0, k_from, steps, width0, wob, col, core=False):
    """A lava river down the slope: one lit block per tier at a wandering azimuth, widening to the foot. Returns (boxes, {tier: azimuth})."""
    out, th, n, at = [], math.radians(th0), len(tiers), {}
    for i, k in enumerate(range(k_from, -1, -1)):
        if i >= steps:
            break
        yb, h, s = tiers[k]
        th += math.radians(wob[i % len(wob)])
        at[k] = math.degrees(th)
        r = rad(s, th) + 0.7
        w = width0 + 7.0 * (1 - k / n)
        yawv = round(90 - math.degrees(th))
        out.append(box([w, h + 0.5, 1.6], [cx + r * math.cos(th), yb + h / 2, cz + r * math.sin(th)], col, neon=True, yaw=yawv))
        if core is True or (core == 2 and i % 2 == 0):
            r2 = r + 0.5
            out.append(box([max(2.0, w * 0.45), h + 0.5, 0.8], [cx + r2 * math.cos(th), yb + h / 2 + 0.1, cz + r2 * math.sin(th)], YEL, neon=True, yaw=yawv))
    return out, at


def caldera():
    out = []
    body, tiers = cone(0, 0, 122, 108, 6, 25, ROCK)
    out += body
    n = len(tiers)
    out += spurs(0, 0, tiers, ((18, 0, 14), (162, 0, 14), (-55, 0, 13), (-125, 0, 13), (52, 4, 14), (128, 4, 14)), (ROCK[3], HI, ROCK[2]))
    # ridged shoulders about half the main height
    lb, lt = cone(-110, -26, 66, 56, 7, 12, ROCK, 2)
    rb, rt = cone(108, -22, 62, 54, 7, 12, ROCK, 5)
    out += lb + rb
    out += spurs(-110, -26, lt, ((20, 0, 7), (100, 0, 7), (160, 0, 7)), (ROCK[3], HI))
    out += spurs(108, -22, rt, ((30, 0, 7), (85, 0, 7), (160, 0, 7)), (ROCK[3], HI))
    # branching rivers: each fork starts where its parent was
    k0 = n - 1
    jobs = [(80, k0, 17, 4.0, (-2.5, 1.5, 3, -2, 2.5, -3, 2, -1.5), YEL, True, None),
            (104, k0, 17, 3.6, (2, -2.5, 1.5, 3, -2, 2.5, -3, 1.5), OR, 2, None),
            (60, k0 - 1, 16, 3.4, (2.5, -2, 3, -1.5, 2, -3, 2.5, -2), OR2, False, None),
            (126, k0 - 1, 16, 3.4, (-2, 2.5, -3, 2, -2, 3, -2.5, 2), OR2, False, None)]
    ats = []
    for th0, kf, st, w0, wb, col, core, _ in jobs:
        b, at = stream(0, 0, tiers, th0, kf, st, w0, wb, col, core)
        out += b
        ats.append(at)
    # forks: (parent index, tier it splits at, drift, colour)
    for par, kf, wb, col in ((0, 11, (-5, 3, -4, 2, -4, 3), OR), (0, 9, (4, -2, 5, -3, 3, -3), OR2), (1, 10, (5, -3, 4, -2, 4, -3), OR), (2, 8, (-5, 3, -4, 3, -3, 2), OR2), (3, 9, (5, -3, 4, -3, 3, -2), OR2)):
        th0 = ats[par][kf]
        b, at = stream(0, 0, tiers, th0, kf - 1, kf, 3.0, wb, col)
        out += b
    out += stream(-110, -26, lt, 80, len(lt) - 1, 8, 3.2, (2, -3, 2, -2), OR)[0]
    out += stream(108, -22, rt, 100, len(rt) - 1, 8, 3.2, (-2, 3, -2, 2), OR)[0]
    # pools at the foot
    for x, z, w, d, c in ((-4, 88, 40, 12, OR2), (10, 96, 26, 9, OR)):
        out.append(box([w, 0.8, d], [x, 0.4, z], c, neon=True))
    # crater: ragged dark rim ringed with glow, a lit pool and a bright eruption core
    yt = tiers[-1][0] + tiers[-1][1]
    for a in range(0, 360, 30):
        t = math.radians(a)
        rr = 27 + (3 if a % 60 == 0 else 0)
        h = 5 + (a % 3) * 2
        out.append(box([11, h, 9], [rr * math.cos(t), yt + h / 2, rr * math.sin(t)], (ROCK[3], HI, ROCK[2])[(a // 30) % 3], "Slate", yaw=round(90 - a)))
    for a in range(15, 360, 60):
        t = math.radians(a)
        out.append(box([8, 1.4, 5], [24 * math.cos(t), yt + 0.8, 24 * math.sin(t)], PALE, neon=True, yaw=round(90 - a)))
    out += [box([42, 1.0, 42], [0, yt + 0.5, 0], OR2, neon=True, yaw=45), box([32, 1.3, 32], [0, yt + 1.1, 0], OR, neon=True), box([20, 3, 20], [0, yt + 2.5, 0], YEL, neon=True),
            box([11, 16, 11], [0, yt + 10, 0], YEL, neon=True), box([6, 14, 6], [0.5, yt + 25, 0], PALE, neon=True)]
    for x, yy, z, w, c in ((-9, 14, 0, 4, OR), (10, 17, 1, 4, OR2), (-15, 10, 2, 3.4, OR2), (16, 9, 2, 3.4, OR), (-5, 30, 0, 3.4, YEL), (7, 33, 1, 3, OR)):
        out.append(box([w, w, w], [x, yt + yy, z], c, neon=True))
    out += [box([10, 5, 4], [0, yt - 1, 28], YEL, neon=True), box([6, 5, 4], [-14, yt - 1, 25], OR, neon=True), box([6, 5, 4], [14, yt - 1, 25], OR, neon=True)]
    # plume: about twice the crater wide, 1.3x the cone tall; lumpy tiers of big offset blocks, orange-red root to purple-pink top
    tp = ((6, 18, 4, ("DC5028", "E0602C")), (30, 32, 7, ("DC5028", "D8482C")), (56, 48, 9, ("CC403A", "C8483C")), (84, 58, 10, ("BC3C44", "B84450")), (114, 52, 8, ("8E5A78", "9A5A78")), (140, 36, 4, ("6E5C7C", "625474")))
    for yy, hw, nb, cs in tp:
        for i in range(nb):
            u = ((i * 0.618) + yy * 0.013) % 1.0
            x = (u * 2 - 1) * hw
            z = -6 - 5 * ((i * 7) % 4)
            sz = 15 + (i * 5) % 8 + hw * 0.2
            y = yt + yy + ((i * 3) % 5) * 3.0 - 4
            out.append(box([sz, sz * 1.15, sz * 0.9], [x, y, z], cs[i % 2]))
    for x, yy, z, w, c in ((-20, 34, 4, 5, OR2), (22, 40, 3, 5, OR), (-36, 62, 0, 4, OR2), (34, 66, 0, 4, OR), (-8, 90, 0, 3.6, OR2), (12, 120, -2, 3, OR)):
        out.append(box([w, w, w], [x, yt + yy, z], c, neon=True))
    return out


RECIPES = {"VolcanoFar": {"boxes": caldera()}}

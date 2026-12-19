"""Dreamdrift's candy-cliff islands, after the 'AFTER' hero picture and the Candy Cliffs panel of 06_Dreamdrift.jpg: coral-rose cliff faces with dark
vertical streaks, thick pink frosting caps with long drips, terraces, violet rock underneath, glowing aqua falls into cloud puffs, swirl lollipops
and cherry-blossom trees on top. Local colours only (the piece stands alone)."""
import math
from shape import box, turn

FROST, FROST2, FROST3 = "F59AD6", "FFB8E4", "FFD4F0"
ROSE, ROSE2, ROSE3 = "D86A78", "A8405A", "F08C94"
VIO, VIO2, VIO3 = "9A66C8", "7A4CA8", "B98AE0"
AQUA, FOAM = "6FF2FF", "E4FCFF"
CLOUD, CLOUD2, CLOUD3 = "FFFFFF", "F6E6FC", "E8D2F6"
TRUNK = "A8645A"


def disc(c1, c2, cell, at, yaw=0.0):
    """A swirl lollipop head: a stepped round body and a square spiral on both faces."""
    out = [box([7 * cell, 3 * cell, cell], [0, 0, 0], c1), box([5 * cell, 5 * cell, cell], [0, 0, 0], c1), box([3 * cell, 7 * cell, cell], [0, 0, 0], c1)]
    for zz in (cell * 0.55, -cell * 0.55):
        for w, h, x, y in ((5, 1, 0, 2), (1, 5, 2, 0), (3, 1, -0.5, -1)):
            out.append(box([w * cell, h * cell, cell * 0.2], [x * cell, y * cell, zz], c2))
    return turn(out, yaw=yaw, at=at)


def lolly(x, y, z, c1, c2, cell=1.0, h=5.0, yaw=0.0):
    out = [box([0.7, h, 0.7], [x, y + h / 2, z], "FFF3F8"), box([0.76, 0.8, 0.76], [x, y + h * 0.4, z], c1)][:1]
    return out + disc(c1, c2, cell, (x, y + h + 3.0 * cell, z), yaw)


def blossom(x, y, z, s=1.0, c=("F27CC0", "FFA8D6", "FFD0E8")):
    out = [box([0.9 * s, 2.6 * s, 0.9 * s], [x, y + 1.3 * s, z], TRUNK)]
    out += [box([4.4 * s, 1.4 * s, 4.4 * s], [x, y + 3.2 * s, z], c[0]), box([3.4 * s, 1.4 * s, 3.4 * s], [x + 0.2 * s, y + 4.5 * s, z], c[1]), box([2.0 * s, 1.0 * s, 2.0 * s], [x, y + 5.5 * s, z], c[2]),
            box([1.2 * s, 1.0 * s, 1.2 * s], [x + 2.3 * s, y + 3.4 * s, z + 0.5 * s], "FFC96A")]
    return out


def cloud(x, y, z, w=7.0):
    return [box([w, w * 0.32, w * 0.7], [x, y, z], CLOUD3), box([w * 0.75, w * 0.34, w * 0.6], [x + w * 0.08, y + w * 0.24, z], CLOUD2), box([w * 0.45, w * 0.3, w * 0.45], [x - w * 0.05, y + w * 0.46, z], CLOUD)]


def cliff(cx, cz, w, d, top, h, pat=0, sides=True, collide=True):
    """A rose cliff block under its frosting cap: vertical streaks and long drips down the front and sides."""
    out = [box([w, h - 1.0, d], [cx, top - 1.0 - (h - 1.0) / 2, cz], ROSE, collide=collide),
           box([w + 0.9, 1.0, d + 0.9], [cx, top - 0.5, cz], FROST, collide=collide), box([w * 0.82, 0.4, d * 0.82], [cx, top + 0.1, cz], FROST2, collide=collide)]
    n = max(2, int(w / 2.2))
    for i in range(n):
        x = cx - w / 2 + (i + 0.5) * w / n
        ln = (3.0, 6.0, 4.0, 7.0, 4.8)[(i + pat) % 5]
        L = (h - 1.2) * (0.72, 0.95, 0.8, 1.0, 0.86)[(i + pat) % 5]
        out += [box([w / n * 0.86, L, 0.8], [x, top - 1.0 - L / 2, cz + d / 2 + 0.3], (ROSE2, ROSE3, ROSE2, ROSE)[(i + pat) % 4]),
                box([w / n * 0.5, ln, 0.6], [x, top - 1.0 - ln / 2, cz + d / 2 + 0.95], (FROST2, FROST, FROST2, FROST3)[(i + pat) % 4])]
    if sides:
        m = max(2, int(d / 3.0))
        for sgn in ((-1, 1) if sides is True else sides):
            for i in range(m):
                z = cz - d / 2 + (i + 0.5) * d / m
                ln = (4.4, 2.6, 6.0, 3.4)[(i + pat + (sgn > 0)) % 4]
                out += [box([0.3, min(ln + 1.2, h - 1.2), d / m * 0.7], [cx + sgn * (w / 2 + 0.1), top - 1.0 - min(ln + 1.2, h - 1.2) / 2, z], (ROSE2, ROSE3, ROSE)[(i + pat) % 3]),
                        box([0.6, ln, d / m * 0.62], [cx + sgn * (w / 2 + 0.55), top - 1.0 - ln / 2, z], (FROST3, FROST2)[i % 2])]
    return out


def point(cx, cz, top, w, d, n=4, step=3.0):
    """Violet rock tapering to a point below `top`."""
    return [box([w * (1 - 0.24 * k), step, d * (1 - 0.24 * k)], [cx + (0.5 if k % 2 else -0.4), top - step * (k + 0.5), cz], (VIO3, VIO, VIO2, VIO)[k % 4]) for k in range(n)]


def fall(x, z, top, bottom, w=3.4):
    """A lit aqua sheet with white streaks, a foam lip on top and a foam puff at the foot."""
    ln = top - bottom
    return [box([w + 1.2, 0.9, 2.0], [x, top + 0.1, z], FOAM), box([w, ln, 0.6], [x, top - ln / 2, z], AQUA, "Neon"), box([0.5, ln, 0.7], [x - w * 0.3, top - ln / 2, z + 0.1], FOAM, "Neon"),
            box([0.4, ln * 0.7, 0.7], [x + w * 0.15, top - ln * 0.35, z + 0.1], FOAM, "Neon"), box([0.4, ln * 0.85, 0.7], [x + w * 0.36, top - ln * 0.43, z + 0.1], FOAM, "Neon"),
            box([w + 3.4, 1.4, 3.6], [x, bottom, z + 0.6], CLOUD), box([w + 1.5, 1.2, 3.8], [x - 0.8, bottom + 1.0, z + 1.0], FOAM)]


def isle(w, tops, depths, bottom, notch, stair, lollies, trees, clouds, pat=0):
    """One solid cliff: stepped tiers (front lowest, back highest) on a shared violet point; the fall drops through a notch in the front tier from the next tier's lip."""
    out, n = [], len(tops)
    zc, zs = [], 0.0
    for i in range(n):
        zs = 4.0 - sum(depths[:i]) * 0.8 - depths[i] / 2 if i else 4.0
        zc.append(zs)
    for i in range(n):
        tw, cx = w * (1 - 0.27 * i), -w * 0.12 * i
        h = tops[i] - bottom
        if i == 0 and notch is not None:
            nx, nw = notch, 6.4
            l0, r1 = cx - tw / 2, cx + tw / 2
            lw, rw = nx - nw / 2 - l0, r1 - (nx + nw / 2)
            out += cliff(l0 + lw / 2, zc[0], lw, depths[0], tops[0], h, pat, sides=(-1,)) + cliff(r1 - rw / 2, zc[0], rw, depths[0], tops[0], h, pat + 2, sides=(1,))
        else:
            out += cliff(cx, zc[i], tw, depths[i], tops[i], h, pat + i, sides=False)
    out += point(-w * 0.06, zc[0] - 2.0, bottom, w * 0.78, depths[0] + 2.0, 4, 3.0)
    if notch is not None:
        zf = zc[1] + depths[1] / 2 + 0.4
        out += [box([6.0, 0.9, 1.6], [notch, tops[1] + 0.1, zf - 0.2], "9ED84A", collide=True)] + fall(notch, zf, tops[1] - 0.2, bottom - 3.0, 4.6)
    if stair is not None:
        x0, z0 = stair
        for k in range(4):
            out.append(box([1.8, 1.8 + k, 3.0], [x0 - k * 1.5, tops[0] + 0.9 + k * 0.5, z0], ("FFF8E8", "FFE0A8")[k % 2], collide=True))
    for (i, dx, dz, c1, c2, cell, hh, yaw) in lollies:
        out += lolly(-w * 0.12 * i + dx, tops[i], zc[i] + dz, c1, c2, cell, hh, yaw)
    for (i, dx, dz, sc) in trees:
        out += blossom(-w * 0.12 * i + dx, tops[i], zc[i] + dz, sc)
    for x, y, z, cw in clouds:
        out += cloud(x, y, z, cw)
    return out


def dream_isle(kind=0):
    if kind == 0:
        return isle(32, (-3.0, 1.0, 5.0), (9, 8, 7), -10.0, -6.0, (14.0, 3.0),
                    [(2, 1, 0, "F060B8", "FFF0F8", 1.1, 4.5, 12), (1, -9, 0, "FFD84A", "FFF6C8", 0.9, 3.5, -8)], [(0, 9, 1, 0.9), (2, 4, 0, 0.8)],
                    [(-16, -18, 5, 9), (4, -22.5, 6, 10)])
    if kind == 1:
        return isle(22, (-2.0, 3.0), (8, 7), -9.0, -3.5, (9.0, 3.0),
                    [(1, 2, 0, "FFD84A", "FFF6C8", 1.1, 4.5, 8)], [(0, 5, 1, 0.8), (1, -3, 0, 0.7)], [(-10, -16, 5, 8), (3, -19.5, 6, 8)], 1)
    return isle(30, (-3.0, 1.0), (9, 8), -8.0, 3.0, (13.0, 3.0),
                [(1, 0, 0, "B88AF0", "F6EEFF", 1.0, 4.0, 8), (0, -7, 0, "F060B8", "FFF0F8", 0.8, 3.0, -8)], [(0, 8, 1, 0.8)], [(-13, -15, 5, 8), (5, -18.5, 6, 8)], 2)


RECIPES = {"DreamIsle": {"boxes": dream_isle(0)}, "DreamIsleB": {"boxes": dream_isle(1)}, "DreamIsleC": {"boxes": dream_isle(2)}}
if __name__ == "__main__":
    print({k: len(v["boxes"]) for k, v in RECIPES.items()})

"""Dreamdrift's winding sky staircase, after the board's hero picture: a wide S-curve ribbon of pink-lilac treads with lavender risers, solid
lilac side walls, a continuous gold rail on chunky posts, three tall lamp posts, a grass start slab and a flat five-point star on the top landing.
Same names as the old recipes. Treads are collide boxes, rise 0.9 a step so they walk as one-stud steps."""
import math
from shape import box

GOLD, GOLD2, GLOW = "FFC83A", "DE9A28", "FFA040"
TREAD = ("F2B6F0", "F2B6F0", "F2B6F0", "FFE9BE")
RISER, WALL = "B79CF2", ("C9A8F6", "A98AEA")
N, RISE, RUN, W, L, AMP = 22, 0.9, 1.7, 16.0, 44.0, 6.5


def centre(t):
    z = -L / 2 + L * t
    return AMP * math.sin(2 * math.pi * t), z, AMP * 2 * math.pi * math.cos(2 * math.pi * t) / L


def stair(pink=False):
    sz = -L / 2 - 3.0
    out = [box([13, 1.4, 6.5], [0, 0.7, sz], "7BB83A", collide=True), box([11, 1.6, 5.5], [0, -0.7, sz], "7A5A78"), box([7, 1.6, 4], [0, -2.3, sz], "5A3E6A"),
           box([13.4, 0.5, 6.9], [0, 1.45, sz], "8FCB4A")]
    top = None
    for k in range(N):
        t = (k + 0.5) / N
        x, z, dx = centre(t)
        y = 0.9 + k * RISE
        yaw = round(math.degrees(math.atan2(dx, 1.0)) % 360, 2)
        nx, nz = math.cos(math.radians(yaw)), -math.sin(math.radians(yaw))
        col = TREAD[(k // 2) % 4] if not pink else ("FF8FC8", "F2B6F0", "FFC2DC", "FFE9BE")[(k // 2) % 4]
        out.append(box([W, 0.55, RUN + 0.3], [x, y, z], col, collide=True, yaw=yaw))
        if k % 2 == 0:
            out.append(box([W - 0.4, 1.6, RUN * 2 + 0.4], [x, y - 1.1, z], "8A64DC", yaw=yaw))
            for s in (-1, 1):
                out.append(box([1.2, 3.6, RUN * 2 + 0.4], [x + s * (W / 2 + 0.6) * nx, y - 1.0, z + s * (W / 2 + 0.6) * nz], WALL[(k // 4) % 2], yaw=yaw))
        for s in (-1, 1):
            px, pz = x + s * (W / 2 + 0.5) * nx, z + s * (W / 2 + 0.5) * nz
            if k % 2 == 0:
                out.append(box([0.6, 0.6, RUN * 2 + 0.4], [px, y + 1.9, pz], GOLD, yaw=yaw))
            if k % 8 == 0:
                out += [box([0.9, 1.9, 0.9], [px, y + 1.2, pz], GOLD2, yaw=yaw), box([1.1, 0.5, 1.1], [px, y + 2.35, pz], GOLD, yaw=yaw)]
        if k in (1, 8, 15):
            s = -1 if k != 8 else 1
            px, pz = x + s * (W / 2 + 1.4) * nx, z + s * (W / 2 + 1.4) * nz
            out += [box([0.6, 6.0, 0.6], [px, y + 2.7, pz], "8A5A2A"), box([1.5, 1.5, 1.5], [px, y + 6.3, pz], "FFE45A", "Neon", yaw=45.0)]
        top = (x, z, y)
    x, z, y = top
    lz = z + RUN + 2.6
    out.append(box([12, 0.8, 6.5], [x, y + 0.4, lz], "E6D0F6", collide=True))
    st = 1.2
    for dx_, dz_, w, d in ((0, 1.1, 0.7, 0.8), (0, 0.35, 2.8, 0.75), (0, -0.3, 1.7, 0.6), (-0.75, -0.95, 0.7, 0.75), (0.75, -0.95, 0.7, 0.75)):
        out.append(box([w * st * 1.5, 0.15, d * st * 1.5], [x + dx_ * st * 1.5, y + 0.85, lz + dz_ * st * 1.5], "FFE45A", "Neon"))
    return out


RECIPES = {"StairSpiral": {"boxes": stair()}, "PinkStair": {"boxes": stair(True)}}

"""World 0 trophy monument rebuilt after the board's plaza picture: three stacked round discs of tiered grey stone narrowing upward with a glowing gold band, a neck, a chunky neon-faced gold 5-point star and two tilted gold orbit rings close about it, and a bright base lamp."""
import math
import re

from shape import box

GOLD, GOLD2, GOLD3 = "FFC820", "FFD84A", "B87412"
S1, S2, S3 = ("7E6E84", "8F7F95"), ("8F7F95", "A090A6"), ("A090A6", "B3A5B8")
AMB = "F5B83A"


def ring(r, tilt, yaw, centre, n, size, colour, **kw):
    out = []
    tl, yw = math.radians(tilt), math.radians(yaw)
    for k in range(n):
        t = 2 * math.pi * k / n
        x, y, z = r * math.cos(t), r * math.sin(t) * math.cos(tl), r * math.sin(t) * math.sin(tl)
        out.append(box([size] * 3, [centre[0] + x * math.cos(yw) + z * math.sin(yw), centre[1] + y, centre[2] - x * math.sin(yw) + z * math.cos(yw)], colour, **kw))
    return out


def trophy():
    out = []
    for w, y, h, (a, b) in ((13.0, 0.85, 1.7, S1), (10.6, 2.55, 1.7, S2), (8.2, 4.25, 1.7, S3)):
        out += [box([w, h, w], [0, y, 0], a, "SmoothPlastic", collide=True), box([w, h, w], [0, y, 0], b, "SmoothPlastic", yaw=45.0)]
    out += [box([11.2, 0.5, 11.2], [0, 1.9, 0], AMB, neon=True), box([11.2, 0.5, 11.2], [0, 1.9, 0], "FFD060", neon=True, yaw=45.0),
            box([4.4, 1.3, 0.7], [0, 0.9, 6.6], AMB, neon=True), box([2.6, 0.5, 0.5], [0, 1.9, 6.9], "FFE9A0", neon=True),
            box([3.4, 0.9, 3.4], [0, 5.6, 0], "C98A22", "Metal"), box([2.6, 0.5, 2.6], [0, 6.25, 0], GOLD)]
    star = ("......#......", "......#......", ".....###.....", ".....###.....", "#############", "..#########..", "...#######...", "....#####....", "....#####....", "...###.###...", "..###...###..", "..##.....##..", ".##.......##.")
    c, cy = 0.56, 9.6
    for grow, z, zo, cols, nn in ((0.2, 1.1, -0.5, (GOLD3, GOLD3), False), (0.0, 1.2, 0.6, (GOLD, GOLD2), True)):
        for r, row in enumerate(star):
            for run in re.finditer("#+", row):
                n = run.end() - run.start()
                out.append(box([n * c + grow, c + grow, z], [(run.start() + n / 2 - 6.5) * c, cy + (6 - r) * c, zo], cols[r % 2], neon=nn))
    out += ring(5.4, 28, 35, (0, cy, 0), 24, 1.0, "E8A81C") + ring(5.4, 28, -35, (0, cy, 0), 24, 1.0, GOLD)
    return out


RECIPES = {"HavenTrophy": {"boxes": trophy(), "light": {"color": "FFE08A", "range": 26, "brightness": 1.4, "at": [0, 11, 4]}}}

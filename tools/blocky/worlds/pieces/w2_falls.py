"""Frostbyte's frozen waterfall cliff (board 02_Frostbyte.jpg, hero picture centre): FallCurtain, the two-tier vivid aqua cascade with lit rims,
snow lips and icicle fringes (face at z = 0, facing +Z, feet on the lower level), and FallCliff, the staggered violet stone ledges with
snow lips round a central notch and an arched ice bridge (stand it at the same x, z as a FallCurtain; the curtain fills the notch)."""
from shape import arc, box

SNOW, SNOW2, SNOW3 = "F4F8FF", "EAEAFB", "D8DCF4"
V1, V2, V3, VD = "4FD8F5", "6FE6FA", "8FEEFF", "2FB4E8"
ROCK1, ROCK2, ROCK3, ROCK4 = "4E5498", "5C63A8", "7C86C8", "9A96D0"


WOODB, WOODB2 = "8A5428", "C9843A"
LSNOW, LVEIN = "E4E0F8", "C8B8F8"


def fall_curtain():
    """Three narrow falls (about 9 studs, 2 players, each) with ragged tops, pale ice-blue ribs, white and lilac lit edges, a lilac snow lip and a foot block."""
    out = [box([44, 1.4, 3.2], [0, 29.9, 0.6], LSNOW, "Snow")]
    for x, top, rag in ((-14, 29.2, (0, 2.6, 1.2)), (0, 28.6, (1.8, 0, 3.0)), (14, 29.2, (2.2, 0.8, 0))):
        out += [box([9.4, top - 1, 0.5], [x, (top + 1) / 2, 0.2], "3FB4E4", "Ice"), box([4.2, top - 4, 0.9], [x - 2.4, (top - 4) / 2 + 2, 0.8], "9FE4F8", "Ice"), box([3.8, top - 7, 0.9], [x + 2.4, (top - 7) / 2 + 3.5, 1.0], "6FDCF8", "Ice")]
        for k, r in enumerate(rag):
            out.append(box([2.2, 2.2 + r, 0.9], [x - 3.1 + 3.1 * k, top - 0.8 - r / 2, 1.2], ("C8F2FF", "F4FCFF", LVEIN)[k], "Ice", neon=k == 1))
        out += [box([0.5, top - 6, 0.4], [x - 4.2, (top - 6) / 2 + 2, 1.4], "F4FCFF", neon=True), box([0.4, top - 10, 0.4], [x + 4.2, (top - 10) / 2 + 3, 1.4], LVEIN, neon=True),
                box([5.4, 2.2, 3.0], [x, 1.1, 2.0], "A8EEFA", "Ice", collide=True), box([4.4, 0.5, 2.4], [x, 2.4, 2.0], LSNOW, "Snow")]
    return out


def fall_cliff():
    """About 150 studs across: a central notch wall for FallCurtain, then four irregular snow-capped tiers a side of dark blue-purple stone stepping up and back,
    and a long arched ice bridge with brown timber rails across the notch."""
    out = [box([46, 31, 4], [0, 15.5, -2.2], "4A4F8F", "Slate", collide=True), box([47, 1.0, 5], [0, 31.4, -1.9], LSNOW, "Snow")]
    stone = ("3B4078", "444A88", "4E559A", "5A62A8")
    for s, tiers in ((-1, ((43, 11, 0.0), (58, 18, -3.0), (68, 25, -5.5), (76, 32, -9.0))), (1, ((40, 10, 0.8), (55, 17, -1.6), (70, 24, -6.2), (75, 30, -8.2)))):
        xs = 23
        for k, (xe, h, z) in enumerate(tiers):
            w, deep = xe - 22, 9.0
            cx = s * (22 + w / 2)
            out += [box([w, h, deep], [cx, h / 2, z - deep / 2], stone[k], "Slate", collide=True), box([w * 0.62, h * 0.5, 0.7], [cx + s * w * 0.12, h * 0.46, z + 0.1], stone[(k + 1) % 4], "Slate"),
                    box([w + 0.8, 1.0, deep + 0.8], [cx, h + 0.5, z - deep / 2], LSNOW, "Snow"), box([w * 0.7, 0.6, 1.6], [cx, h + 1.2, z - 0.6], "F4F0FF", "Snow"),
                    box([w * 0.5, 2.0, 0.7], [cx - s * w * 0.1, h - 1.4, z + 0.5], "8FEEFF", "Ice", neon=True)]
    # arched ice bridge, tops of the lowest ledges at y 11.5, with timber rails
    R, cy = 36.3, 11.5 + 6 - 36.3
    out += arc(R, (0, cy, 4.0), 56.6, 123.4, 11, [4.6, 2.4, 6.0], ["8FEEFF", "A8EEFA", "C8F2FF"], "Ice", collide=True)
    for zz in (1.2, 6.8):
        out += arc(R + 2.2, (0, cy, zz), 56.6, 123.4, 8, [6.2, 0.5, 0.5], [WOODB2], "Wood")
        for a in (58, 72, 90, 108, 122):
            import math
            t = math.radians(a)
            out.append(box([0.6, 2.2, 0.6], [(R + 1.2) * math.cos(t), cy + (R + 1.2) * math.sin(t), zz], WOODB, "Wood"))
    return out


RECIPES = {
    "FallCurtain": {"boxes": fall_curtain(), "light": {"color": "7FE3FF", "range": 30, "brightness": 1.4, "at": [0, 12, 4]}},
    "FallCliff": {"boxes": fall_cliff()},
}

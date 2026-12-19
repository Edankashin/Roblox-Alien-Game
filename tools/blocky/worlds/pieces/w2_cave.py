"""Frostbyte's ice cave mouth, after the cave panel and the hero picture of 02_Frostbyte.jpg: a wide indigo rock face stepped round a near-black
hollow, a deep cyan glow and tall cyan crystals far inside, a thick snow lip hung with fat white icicles, and a big magenta-violet crystal cluster
standing at the front. The opening (x -4.4..4.4) is clear to walk through. Faces +Z."""
from shape import box, turn
from w2 import prism, SNOW, SNOW2, CYA, CYA2, VIOB, PNK

SIDE, BODY, DARKB = "7A78C8", "5A58B0", "4A48A0"
MAGC = ("C070F0", "D890F8", "F4D4FF")


def ice_arch():
    out = []
    TONE = ("4E4CA0", "625EB2", "5A58B0", "6C6ABE")
    W = 6.2  # half width of the mouth, 40% wider
    # left side lower and stepped, right side a taller layered cliff; each course steps in as it rises
    L = ((W, 14.0, 0, 5.0), (W, 12.4, 5.0, 8.6), (W - 0.6, 10.4, 8.6, 11.4), (W - 1.8, 8.0, 11.4, 13.4))
    R = ((W, 15.0, 0, 5.4), (W, 14.0, 5.4, 9.4), (W - 0.6, 12.6, 9.4, 13.2), (W - 1.6, 10.6, 13.2, 16.4), (W - 3.0, 8.4, 16.4, 19.2))
    for s, courses in ((-1, L), (1, R)):
        for k, (xi, xo, y0, y1) in enumerate(courses):
            out.append(box([xo - xi, y1 - y0, 4.4 - 0.3 * k], [s * (xi + xo) / 2, (y0 + y1) / 2, 0], TONE[(k + (s > 0) * 2) % 4], "Slate", collide=(k < 3)))
            out.append(box([(xo - xi) * 0.4, 0.7, 4.6 - 0.3 * k], [s * (xo - (xo - xi) * 0.2), y1 - 0.35, 0.1], "7A78C8", "Slate"))
            if k < 3:
                out.append(box([0.4, y1 - y0 - 0.6, 0.5], [s * (xi + 0.15), (y0 + y1) / 2, 1.8 - 0.15 * k], "7FE3FF", neon=True))
    # rounded mouth: stepped lintel blocks that cut the corners
    out += [box([3.0, 2.0, 4.0], [-4.6, 13.0, 0], "5A58B0", "Slate"), box([3.0, 2.0, 4.0], [4.6, 14.2, 0], "5A58B0", "Slate"), box([6.0, 2.4, 4.0], [0, 15.4, 0], "6A68BC", "Slate"),
            box([2.2, 1.6, 3.8], [-3.0, 11.6, 0], "4E4CA0", "Slate"), box([2.2, 1.6, 3.8], [3.0, 11.6, 0], "4E4CA0", "Slate")]
    out += [box([15.0, 0.8, 4.8], [-3.0, 14.2, 0], SNOW, "Snow"), box([14.0, 0.9, 4.8], [4.0, 19.5, 0], SNOW, "Snow"), box([8.0, 0.6, 4.0], [5.0, 20.2, 0], SNOW2, "Snow"),
            box([6.0, 0.6, 4.0], [-5.0, 14.8, 0], SNOW2, "Snow"), box([6.8, 0.6, 4.6], [-10.5, 9.0, 0], SNOW, "Snow"), box([5.0, 0.6, 4.2], [12.0, 14.0, 0], SNOW2, "Snow")]
    # hollow: near black, cyan glow deep inside
    out += [box([12.0, 14.0, 0.5], [0, 7.0, -1.8], "04061A", "SmoothPlastic"), box([10.0, 10.6, 0.4], [0, 5.4, -1.4], "070C2E", "SmoothPlastic"), box([5.4, 6.0, 0.3], [0, 3.6, -1.15], "1AA8C8", neon=True),
            box([2.8, 3.4, 0.3], [0, 3.0, -0.95], "7FE3FF", neon=True), box([11.0, 0.3, 3.0], [0, 0.2, -0.4], "2FA0E8", neon=True)]
    out += turn(prism(5.4, 2.4, CYA2), yaw=10, roll=-5, at=(-0.2, 0, -0.8)) + turn(prism(3.8, 2.0, CYA), yaw=60, roll=-14, at=(-3.0, 0, -0.5)) + turn(prism(3.6, 1.9, CYA2), yaw=70, roll=14, at=(2.8, 0, -0.5))
    # icicles: uneven, pale blue tinted
    ICI = ("E6F6FF", "D4F0FF", "EAF8FF")
    for k, (x, top, ln, w) in enumerate(((-13.0, 12.6, 2.4, 1.2), (-10.6, 12.8, 4.6, 1.4), (-8.4, 13.0, 2.6, 1.1), (-6.0, 14.0, 3.8, 1.3), (-2.8, 15.0, 5.6, 1.5), (-0.8, 14.2, 2.0, 1.0),
                                          (1.4, 14.2, 3.0, 1.2), (3.6, 14.2, 4.2, 1.2), (6.4, 18.6, 3.4, 1.3), (9.0, 18.6, 5.8, 1.5), (11.8, 18.6, 2.8, 1.2), (13.6, 14.0, 3.6, 1.2))):
        out.append(box([w, ln, w], [x, top - ln / 2, 1.8], ICI[k % 3], "Ice"))
        out.append(box([w * 0.5, ln * 0.4, w * 0.5], [x, top - ln - ln * 0.2, 1.8], "A8DCF8", "Ice"))
    for s in (-1, 1):
        out += turn(prism(6.0, 2.4, CYA), yaw=20, roll=-14 * s, at=(15.4 * s, 0, 1.4))
        out += [box([1.6, 1.0, 1.6], [15.4 * s, 0.5, 1.4], "6A68BC", "Slate", collide=True)]
    # the front cluster, toned down, shorter, with pink-lilac tips
    rows = ((0, 0, 12, 4.4, 4, 0), (-4.6, 1.4, 8.6, 3.4, -14, 30), (4.2, 1.6, 7.6, 3.2, 14, 60), (-2.2, 3.8, 4.6, 2.2, 10, 120), (2.6, 4.0, 3.8, 2.0, -10, 80))
    cl = []
    for x, z, h, w, roll, yaw in rows:
        cl += turn([box([w, h * 0.56, w], [0, h * 0.28, 0], "8A5CD0"), box([w * 0.74, h * 0.26, w * 0.74], [0, h * 0.69, 0], "A47CE4"),
                    box([w * 0.3, h * 0.7, w * 1.04], [w * 0.16, h * 0.36, 0], "B898F0", neon=True), box([w * 0.46, h * 0.18, w * 0.46], [0, h * 0.91, 0], "F2C4F4", neon=True)], yaw=yaw, roll=roll, at=(x, 0, z))
    cl += [box([12, 1.2, 9], [0, 0.6, 1.5], "6A68BC", "Slate", collide=True), box([8, 0.9, 6], [0.6, 1.6, 1.5], "4E4CA0", "Slate"), box([9, 0.4, 6], [-0.4, 2.0, 1.8], SNOW, "Snow")]
    out += turn(cl, at=(18.5, 0, 7.5))
    return out


RECIPES = {"IceArch": {"boxes": ice_arch(), "light": {"color": "7FE3FF", "range": 22, "brightness": 1.5, "at": [0, 6, 2]}}}

"""Frostbyte camp lodge, after the base-camp hero of 02_Frostbyte.jpg: a lavender stone foot, amber plank walls, a round-topped four-pane lit door-window
in a wood arch, a thick half-dome snow roof with icicles and a wood crown, a brass dish, a stair with sloped railings and a fence. Faces +Z."""
from shape import box, turn
from w2 import SNOW, SNOW2, SNOW3, ROCK1, ROCK2, ROCK3, WOOD, WOOD2, WOOD3, AMBER, AMBER2, BRASS, BRASS2, ICE3

STONE, STONE2 = "8A86B4", "6F6C9C"
DOME, SHADE, ICE4 = "DCD0F0", "B4BCE6", "E4F4FF"


def window(x, y, z, w, h, nx=2, ny=2, face=0):
    """A lit pane block with a wood frame and cross mullions, on the front (+Z) wall."""
    out = [box([w + 0.8, h + 0.8, 0.5], [x, y, z], WOOD2, "Wood"), box([w, h, 0.6], [x, y, z + 0.05], AMBER, neon=True)]
    out += [box([0.3, h, 0.7], [x, y, z + 0.1], WOOD2, "Wood"), box([w, 0.3, 0.7], [x, y, z + 0.1], WOOD2, "Wood")]
    out += [box([w + 1.2, 0.35, 0.8], [x, y - h / 2 - 0.55, z + 0.1], WOOD3, "Wood"), box([w + 1.4, 0.3, 0.8], [x, y + h / 2 + 0.55, z + 0.1], SNOW, "Snow")]
    return out


def lodge():
    out = [box([17, 1.2, 14.6], [0, 0.6, 0], STONE2, "Slate", collide=True), box([15.8, 0.5, 13.4], [0, 1.45, 0], STONE, "Slate", collide=True)]
    # amber plank walls with darker plank bands, corner posts and a stone course
    out += [box([14, 7.2, 12], [0, 5.0, 0], WOOD, "WoodPlanks", collide=True), box([14.4, 1.4, 12.4], [0, 2.4, 0], ROCK2, "Slate", collide=True)]
    for y in (4.2, 7.0):
        out.append(box([14.5, 0.35, 12.5], [0, y, 0], WOOD2, "Wood"))
    for x in (-7.1, 7.1):
        for z in (-6.1, 6.1):
            out.append(box([1.0, 7.6, 1.0], [x, 5.0, z], WOOD2, "Wood", collide=True))
    # round-topped door-window: wood arch ring, four lit panes, stepped top
    RIM = "7A4624"
    out += [box([4.2, 3.4, 0.5], [0, 4.5, 6.1], RIM, "Wood"), box([3.8, 0.6, 0.5], [0, 6.5, 6.1], RIM, "Wood"), box([3.0, 0.6, 0.5], [0, 7.05, 6.1], RIM, "Wood"), box([2.0, 0.6, 0.5], [0, 7.6, 6.1], RIM, "Wood"),
            box([3.2, 3.2, 0.6], [0, 4.4, 6.35], AMBER, neon=True), box([2.8, 0.5, 0.6], [0, 6.25, 6.35], AMBER2, neon=True), box([2.0, 0.5, 0.6], [0, 6.75, 6.35], AMBER2, neon=True), box([1.0, 0.5, 0.6], [0, 7.25, 6.35], AMBER2, neon=True),
            box([0.3, 4.9, 0.75], [0, 4.9, 6.45], RIM, "Wood"), box([3.4, 0.3, 0.75], [0, 4.7, 6.45], RIM, "Wood"), box([3.8, 0.3, 0.75], [0, 2.8, 6.4], RIM, "Wood")]
    # smaller four-pane windows: front-left, front-right, both sides
    out += window(-4.6, 5.2, 6.1, 1.6, 1.8) + window(4.6, 5.2, 6.1, 1.6, 1.8)
    for sx in (-1, 1):
        out += [box([0.5, 2.6, 2.6], [7.2 * sx, 5.0, 0.2], WOOD2, "Wood"), box([0.6, 1.9, 1.9], [7.3 * sx, 5.0, 0.2], AMBER, neon=True), box([0.7, 0.3, 1.9], [7.35 * sx, 5.0, 0.2], WOOD2, "Wood"), box([0.7, 1.9, 0.3], [7.35 * sx, 5.0, 0.2], WOOD2, "Wood")]
    # stair: four lavender steps, sloped railings with posts
    for k in range(4):
        out.append(box([5.0, 0.6, 1.0], [0, 0.6 * (k + 1) - 0.3 + 0.1, 9.6 - 1.0 * k], (STONE, STONE2)[k % 2], "Slate", collide=True))
    for sx in (-2.8, 2.8):
        out += turn([box([4.6, 0.3, 0.3], [0, 0, 0], WOOD3, "Wood")], yaw=90, roll=-31 if False else 31, at=(sx, 2.6, 8.1))
        out += [box([0.45, 1.8 + 0.6 * k, 0.45], [sx, (1.8 + 0.6 * k) / 2 + 0.2, 9.6 - 1.0 * k], WOOD2, "Wood") for k in (0, 3)]
    for sx in (-4.2, 4.2):
        out += [box([1.1, 1.6, 1.1], [sx, 0.8, 9.6], STONE2, "Slate", collide=True), box([0.8, 1.1, 0.8], [sx, 2.15, 9.6], AMBER, neon=True), box([1.2, 0.3, 1.2], [sx, 2.85, 9.6], WOOD2, "Wood"), box([1.1, 0.25, 1.1], [sx, 3.1, 9.6], SNOW, "Snow")]
    # fence along the foot, left of the stair, snow on the rail
    for x in (-8.2, -6.2, -4.2):
        out.append(box([0.5, 1.8, 0.5], [x, 2.3, 7.6], WOOD2, "Wood"))
    out += [box([4.9, 0.3, 0.3], [-6.2, 2.7, 7.6], WOOD3, "Wood"), box([4.9, 0.25, 0.4], [-6.2, 3.0, 7.6], SNOW, "Snow")]
    # half-dome snow roof: thick overhanging eave first, then tiers, each tier a box plus a quarter-turned one so the plan reads round
    def tier(w, h, y, c):
        return [box([w, h, w * 0.88], [0, y, 0], c, "Snow"), box([w * 0.8, h, w * 0.8], [0, y, 0], c, "Snow", yaw=45.0)]
    n0 = len(out)
    out += [box([17.4, 1.5, 12.6], [0, 8.1, -0.9], DOME, "Snow"), box([17.8, 0.5, 13.0], [0, 7.5, -1.1], SHADE, "Snow")]
    out += tier(15.8, 0.8, 9.0, SHADE) + tier(14.4, 0.8, 9.8, DOME) + tier(12.8, 0.8, 10.6, SHADE) + tier(11.0, 0.8, 11.4, DOME) + tier(8.8, 0.8, 12.2, SHADE) + tier(6.4, 0.8, 13.0, DOME)
    out += [box([4.4, 0.5, 3.8], [0, 13.7, 0], WOOD2, "Wood"), box([2.8, 0.4, 2.8], [0, 14.1, 0], DOME, "Snow")]
    # icicles under the front eave and the sides
    for x, ln in ((-7.8, 1.8), (-5.8, 1.1), (-3.8, 2.0), (-1.6, 1.2), (1.6, 1.5), (3.8, 2.1), (5.8, 1.2), (7.8, 1.8)):
        out.append(box([0.8, ln, 0.7], [x, 7.3 - ln / 2, 7.2], ICE4, "Ice"))
    for z in (-3, 0, 3):
        out += [box([0.7, 1.4, 0.8], [-8.5, 7.3 - 0.7, z], ICE4, "Ice"), box([0.7, 1.4, 0.8], [8.5, 7.3 - 0.7, z], ICE4, "Ice")]
    # dish on the back of the roof
    out += [box([0.8, 2.8, 0.8], [-2.4, 14.4, -2.4], WOOD2, "Wood")]
    bowl = [box([5.6, 0.4, 5.6], [0, 0, 0], BRASS, "Metal"), box([3.8, 0.4, 3.8], [0, 0.32, 0], "E8C46A", "Metal"), box([1.6, 0.4, 1.6], [0, 0.62, 0], BRASS, "Metal"),
            box([6.0, 0.5, 0.6], [0, 0.28, 2.7], BRASS2, "Metal"), box([6.0, 0.5, 0.6], [0, 0.28, -2.7], BRASS2, "Metal"), box([0.6, 0.5, 4.8], [2.7, 0.28, 0], BRASS2, "Metal"), box([0.6, 0.5, 4.8], [-2.7, 0.28, 0], BRASS2, "Metal"),
            box([0.25, 2.2, 0.25], [0, 1.6, 0], BRASS2, "Metal"), box([0.7, 0.7, 0.7], [0, 2.8, 0], "6FE3FF", neon=True)]
    out += turn(bowl, yaw=-35, roll=-40, at=(-2.4, 17.2, -2.4), scale=1.5)
    for bx in out[n0:]:
        bx["at"][1] = round(bx["at"][1] + 1.0, 3)
    return out


# built at 1/1.9 of true size, then scaled, so the door stands 1.6 players tall at world scale 1.0
RECIPES = {"SnowLodge": {"boxes": turn(lodge(), scale=1.9), "light": {"color": "FFC46B", "range": 40, "brightness": 1.8, "at": [0, 9, 19]}}}

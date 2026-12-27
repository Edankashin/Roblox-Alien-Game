"""Verdant set pieces, Round 19B (the owner after playing 19A: "Redesign the poorly constructed entrance and audit every other landmark and
repeated environmental asset"; "more natural mossy stone"). New names only, so the Round 19A ground (worlds/world1_r19.json) is untouched;
only worlds/world1_r19b.json places them. Built in the helpers of shape.py, each beside a 5 stud avatar. Stone here is weathered green-grey
(three tones) with moss, never the yellow or the periwinkle of earlier rounds."""
from shape import box

ROCK, ROCK2, ROCK3, ROCK4 = "8F988A", "7A8378", "A4AA9A", "69726A"
MOSS, MOSS2, MOSS3, FERN = "4E7A3A", "6FA82C", "86B82C", "3F8A4A"
BARK, BARK2, DARK = "6A4530", "543522", "241812"
GOLD, CREAM, GLOW, GLOW2 = "FFC93C", "F6EBCB", "7FE8E0", "F06AB8"


def boulder(x, y, z, w, h, d, c, yaw=0.0, roll=0.0):
    """One rock: a main block and a smaller cap offset on it, so no face is a plain slab."""
    return [box([w, h, d], [x, y + h / 2, z], c, yaw=yaw, roll=roll),
            box([w * 0.62, h * 0.4, d * 0.7], [x + w * 0.12, y + h * 1.08, z - d * 0.05], c, yaw=yaw + 14.0, roll=roll)]


def fern(x, z, y=0.0, c=(FERN, MOSS2)):
    return [box([0.3, 1.5, 1.3], [x, y + 0.7, z], c[0], roll=24.0), box([0.3, 1.5, 1.3], [x + 0.5, y + 0.7, z], c[0], roll=-24.0),
            box([1.3, 1.3, 0.3], [x + 0.25, y + 0.6, z + 0.4], c[1], yaw=20.0), box([0.5, 0.5, 0.5], [x + 0.25, y + 0.25, z], c[1])]


def glowcap(x, z, y=0.0, c=GLOW):
    return [box([0.3, 0.7, 0.3], [x, y + 0.35, z], CREAM), box([0.9, 0.35, 0.9], [x, y + 0.85, z], c, neon=True)]


def lamp_post(x, z, lean=4.0):
    """A crooked wooden post with an arm and a hung lantern (the light itself is the recipe's)."""
    return [box([0.45, 4.6, 0.45], [x, 2.3, z], BARK2, roll=lean), box([1.5, 0.3, 0.3], [x + 0.55, 4.4, z], BARK),
            box([0.12, 0.7, 0.12], [x + 1.15, 3.95, z], DARK), box([0.75, 0.85, 0.75], [x + 1.15, 3.3, z], GOLD, neon=True),
            box([0.95, 0.2, 0.95], [x + 1.15, 3.8, z], BARK2), box([0.9, 0.5, 0.9], [x, 0.25, z], ROCK2)]


def glade_gate():
    """The way into the Hidden Glade, facing +Z: a cave mouth of piled rock round a doorway 6 studs wide and 6.6 high (the tunnel behind it is
    6 wide, ceiling 7). Uneven jambs of three boulders each, a tilted lintel slab with rocks piled on it, a thick moss brow that overhangs, a
    root that runs down the left jamb, vines at the edges of the opening only (the middle stays open), two crooked lamp posts in front,
    stepping stones, ferns and glowcaps at the feet. Nothing is a plain pillar: every rock carries a second block."""
    out = []
    # jambs: left leans in, right is stouter; the inner faces stay at |x| >= 3.05 so the doorway is clear
    out += boulder(-5.1, 0.0, 0.2, 4.0, 2.6, 4.4, ROCK2, yaw=6.0) + boulder(-4.8, 2.5, 0.0, 3.4, 2.4, 3.8, ROCK, yaw=-5.0) + boulder(-4.6, 4.8, 0.1, 3.0, 2.0, 3.6, ROCK3, yaw=9.0)
    out += boulder(5.3, 0.0, 0.1, 4.4, 3.0, 4.6, ROCK, yaw=-8.0) + boulder(5.0, 2.9, 0.0, 3.6, 2.2, 4.0, ROCK4, yaw=4.0) + boulder(4.7, 5.0, 0.2, 3.2, 1.9, 3.6, ROCK2, yaw=-10.0)
    # lintel and the pile on it
    out += [box([11.6, 2.2, 4.4], [0.1, 7.75, 0.1], ROCK, roll=3.0), box([5.0, 1.5, 3.8], [-2.6, 9.5, 0.0], ROCK2, roll=-4.0, yaw=8.0), box([4.2, 1.8, 3.6], [2.9, 9.7, 0.1], ROCK3, yaw=-9.0),
            box([2.6, 1.3, 2.8], [0.3, 10.7, -0.2], ROCK4, yaw=20.0)]
    # buttress rocks either side, stepping the pile down into the hill
    out += boulder(-8.4, 0.0, -0.4, 3.4, 4.2, 3.8, ROCK4, yaw=-12.0) + boulder(8.9, 0.0, -0.5, 3.6, 3.6, 3.8, ROCK2, yaw=14.0) + boulder(-7.6, 4.0, -0.8, 2.6, 2.2, 3.0, ROCK, yaw=10.0)
    out += boulder(-7.2, 0.0, 2.9, 2.0, 1.2, 1.8, ROCK3, yaw=25.0) + boulder(7.6, 0.0, 3.1, 1.7, 1.0, 1.6, ROCK, yaw=-30.0)
    # moss: a brow that overhangs the opening, caps on the pile and the jamb shoulders
    out += [box([9.4, 0.7, 2.2], [0.0, 8.95, 2.0], MOSS2, roll=3.0), box([5.6, 0.6, 4.2], [-2.6, 10.5, 0.0], MOSS, roll=-4.0, yaw=8.0), box([4.6, 0.6, 4.0], [3.0, 10.9, 0.1], MOSS2, yaw=-9.0),
            box([3.0, 0.5, 3.0], [0.3, 11.55, -0.2], MOSS3, yaw=20.0), box([3.6, 0.5, 3.6], [-8.4, 4.75, -0.4], MOSS, yaw=-12.0), box([3.8, 0.5, 3.8], [8.9, 4.2, -0.5], MOSS2, yaw=14.0),
            box([1.6, 0.9, 0.5], [-3.4, 6.2, 2.0], MOSS), box([1.2, 1.4, 0.5], [3.5, 5.9, 2.1], MOSS2)]
    # vines hang from the brow at the two edges of the doorway
    for vx, ln, c in ((-3.5, 3.4, MOSS), (-2.9, 2.0, MOSS2), (-4.2, 4.4, FERN), (3.3, 2.6, MOSS2), (3.9, 3.8, MOSS), (2.7, 1.4, FERN)):
        out += [box([0.32, ln, 0.32], [vx, 8.7 - ln / 2, 2.35], c), box([0.7, 0.5, 0.4], [vx, 8.7 - ln * 0.55, 2.45], MOSS3)]
    # a root down the left jamb and across the top
    out += [box([0.9, 4.6, 0.9], [-6.6, 4.9, 1.9], BARK, roll=-14.0), box([0.8, 3.0, 0.8], [-7.4, 1.5, 2.3], BARK2, roll=-24.0), box([4.6, 0.8, 0.8], [-4.2, 9.2, 1.9], BARK, roll=10.0),
            box([2.6, 0.7, 0.7], [-8.6, 0.35, 3.2], BARK2, yaw=30.0)]
    # the dark of the tunnel just inside, so the opening reads as depth from far off
    out += [box([6.1, 0.3, 2.0], [0, 6.75, -0.6], DARK)]
    out += lamp_post(-4.4, 5.6, 5.0) + [dict(b, at=[-b["at"][0] + 0.0, b["at"][1], b["at"][2] + 1.2]) for b in lamp_post(-4.9, 5.2, -5.0)]
    # stepping stones to the door, ferns and glowcaps at the feet
    out += [box([2.4, 0.3, 1.8], [0.3, 0.15, 4.0], ROCK3, yaw=12.0), box([2.0, 0.3, 1.6], [-0.5, 0.15, 6.6], ROCK, yaw=-18.0), box([2.2, 0.3, 1.7], [0.4, 0.15, 9.2], ROCK2, yaw=8.0)]
    out += fern(-6.2, 4.2) + fern(6.6, 4.6, 0, (MOSS, MOSS3)) + fern(-9.6, 2.4, 0, (FERN, MOSS3)) + fern(9.8, 2.0)
    out += glowcap(-7.4, 5.0) + glowcap(-6.7, 5.7, 0, GLOW2) + glowcap(7.9, 4.2, 0, GLOW2) + glowcap(3.4, 3.2)
    return out


def crown(x, y, z, r, cols, yaw):
    """One clump of a tree's crown as a stepped dome: a broad dark tier, a mid tier and a small light cap, each turned a little, with two
    drooping blocks at the rim so the underside is not a ruled slab."""
    a, b, c = cols
    return [box([2.0 * r, 1.7, 1.7 * r], [x, y, z], a, yaw=yaw), box([1.55 * r, 1.6, 1.4 * r], [x + 0.1 * r, y + 1.35, z - 0.05 * r], b, yaw=yaw + 18.0),
            box([0.95 * r, 1.1, 0.9 * r], [x + 0.15 * r, y + 2.5, z], c, yaw=yaw + 40.0),
            box([0.7 * r, 1.3, 0.6 * r], [x - 0.8 * r, y - 1.1, z + 0.3 * r], a, yaw=yaw + 12.0), box([0.6 * r, 1.0, 0.7 * r], [x + 0.75 * r, y - 0.9, z - 0.45 * r], b, yaw=yaw - 20.0)]


def wild_tree19(cols, tall=0.0, lean=1.0):
    """The Round 19B wild tree (the 19A one was "rectangular": three flat slabs on a post). A flared foot with three roots, a trunk in two
    tapering lengths that leans a little, two boughs, and a crown of three stepped domes at different heights, none square to the axes."""
    out = [box([2.6, 1.6, 2.6], [0, 0.8, 0], BARK2, "Wood", collide=True, yaw=12.0), box([1.9, 4.2 + tall, 1.9], [0.15 * lean, 3.6 + tall / 2, 0], BARK2, "Wood", collide=True, roll=-3.0 * lean),
           box([1.5, 2.6, 1.5], [0.4 * lean, 6.8 + tall, 0.1], BARK, "Wood", roll=-6.0 * lean)]
    out += [box([2.6, 0.7, 0.9], [1.7, 0.35, 0.5], BARK, "Wood", yaw=20.0, roll=-12.0), box([2.4, 0.7, 0.9], [-1.5, 0.35, -0.9], BARK, "Wood", yaw=-35.0, roll=12.0), box([0.9, 0.6, 2.2], [-0.3, 0.3, 1.7], BARK2, "Wood", yaw=10.0)]
    out += [box([4.2, 0.9, 0.9], [2.0, 6.6 + tall, 0.4], BARK, "Wood", roll=28.0, yaw=10.0), box([3.6, 0.8, 0.8], [-1.7, 6.9 + tall, -0.9], BARK, "Wood", roll=-32.0, yaw=-25.0)]
    out += crown(0.4, 9.2 + tall, 0.0, 4.3, cols, 24.0) + crown(3.9, 7.6 + tall, 1.9, 2.9, cols, -18.0) + crown(-3.5, 8.1 + tall, -2.0, 3.1, cols, 52.0)
    return out


RECIPES = {
    "WildTree19": {"boxes": wild_tree19(("3F5E28", "66872F", "A8BE42"))},
    "WildTree19B": {"boxes": wild_tree19(("344F26", "4F7229", "8BA63A"), 2.0, -1.0)},
    "GladeGate": {"boxes": glade_gate(), "light": {"color": "FFC46B", "range": 18, "brightness": 1.1, "at": [-3.2, 3.4, 5.6]}},
}

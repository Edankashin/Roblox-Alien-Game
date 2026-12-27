"""Verdant set pieces, Round 19B (the owner after playing 19A: "Redesign the poorly constructed entrance and audit every other landmark and
repeated environmental asset"; "more natural mossy stone"). New names only, so the Round 19A ground (worlds/world1_r19.json) is untouched;
only worlds/world1_r19b.json places them. Built in the helpers of shape.py, each beside a 5 stud avatar. Stone here is weathered green-grey
(three tones) with moss, never the yellow or the periwinkle of earlier rounds."""
import copy
import math
import json
import pathlib
from shape import arc, blade, box
from w1 import RECIPES as _W1
from w1_r19 import RECIPES as _W19

_KIT = json.loads((pathlib.Path(__file__).resolve().parent.parent / 'kit.json').read_text())['recipes']

ROCK, ROCK2, ROCK3, ROCK4 = "8F988A", "7A8378", "A4AA9A", "69726A"
MOSS, MOSS2, MOSS3, FERN = "4E7A3A", "6FA82C", "86B82C", "3F8A4A"
BARK, BARK2, DARK = "6A4530", "543522", "241812"
GOLD, CREAM, GLOW, GLOW2 = "FFC93C", "F6EBCB", "7FE8E0", "F06AB8"


ROOT_C = "6B5A40"


def root(x, y, z, dirs, lens, moss=(1,), th=(0.7, 0.45)):
    """A root that hugs a stone face: chained short segments (each at most 2.2 studs) that turn 20 to 35 degrees at every joint, thinning
    from th[0] to th[1], a mossy grey-brown, with a moss block on the segments named in `moss`. (x, y) is the start, z the face it touches."""
    out, n = [], len(dirs)
    for k, (d, ln) in enumerate(zip(dirs, lens)):
        a = math.radians(d)
        t = th[0] + (th[1] - th[0]) * k / max(1, n - 1)
        out.append(box([ln + 0.12, t, 0.6], [x + math.cos(a) * ln / 2, y + math.sin(a) * ln / 2, z], ROOT_C if k % 2 == 0 else "5E4E38", roll=d % 360))
        if k in moss:
            out.append(box([0.7, 0.3, 0.7], [x + math.cos(a) * ln / 2, y + math.sin(a) * ln / 2 + t / 2 + 0.1, z], MOSS3))
        x, y = x + math.cos(a) * ln, y + math.sin(a) * ln
    return out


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
    """A crooked post of three short stacked stones (each 1.5 high, none a long beam) with an arm and a hung lantern (the light itself is the recipe's)."""
    return [box([0.7, 1.5, 0.7], [x, 0.75, z], ROCK2, yaw=10.0), box([0.55, 1.5, 0.55], [x + 0.08, 2.2, z], ROCK3, yaw=-12.0), box([0.45, 1.5, 0.45], [x + 0.15, 3.65, z], ROCK2, yaw=20.0),
            box([1.5, 0.3, 0.3], [x + 0.7, 4.45, z], ROOT_C), box([0.12, 0.7, 0.12], [x + 1.25, 3.95, z], DARK), box([0.75, 0.85, 0.75], [x + 1.25, 3.3, z], GOLD, neon=True),
            box([0.95, 0.2, 0.95], [x + 1.25, 3.8, z], ROCK4)]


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
    # roots as short curving segments that hug the stone: across the lintel face, down the left jamb, one down the right
    out += root(-5.5, 8.3, 2.45, (20, -5, -30), (1.9, 1.9, 1.3), moss=(1,)) + root(-5.3, 7.2, 2.0, (-72, -100, -128), (1.9, 1.9, 1.8), moss=(0,))
    out += root(5.4, 8.0, 2.4, (200, 225, 250), (1.8, 1.8, 1.6), moss=(1,), th=(0.65, 0.45))
    # the keystone over the door and the cyan diamond carved on it and on both jambs (the same mark as the Creek gates)
    out += [box([2.1, 1.9, 0.9], [0.0, 7.65, 2.75], ROCK3), box([1.0, 1.0, 0.2], [0.0, 7.65, 3.25], GLOW, neon=True, roll=45.0), box([0.4, 0.4, 0.22], [0.0, 7.65, 3.27], ROCK3, roll=45.0)]
    out += [box([0.8, 0.8, 0.2], [-4.9, 3.4, 2.15], GLOW, neon=True, roll=45.0), box([0.8, 0.8, 0.2], [5.1, 3.5, 2.2], GLOW, neon=True, roll=45.0)]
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


def diamond(x, y, z, s=1.0, c=GLOW):
    """The cyan diamond carving: a lit rhombus with a stone lozenge cut into its middle."""
    return [box([s, s, 0.22], [x, y, z], c, neon=True, roll=45.0), box([s * 0.42, s * 0.42, 0.26], [x, y, z + 0.02], ROCK3, roll=45.0)]


def creek_gate(water=True, deep=False, rear=False):
    """The owner's "tan black doorway with dangling planks, cyan pillars and a stream" was a false door (FallsRecess / TunnelMouth: a slab
    niche in a cliff with nothing behind). This one is honest about it: a sealed relief, facing +Z, built to the Creek reference. Supported
    plinth that sinks into the ground, a niche 6 wide and 7 high with deep side jambs, a voussoir arch under a keystone with the cyan diamond,
    a spring (water=True) or a carved medallion (False) on the back wall, a small warm lantern, three steps that run from the left pillar to
    the right, two carved pillars with moss caps, short curving roots on the arch, berry bushes, stepping stones. No opening: nothing here
    pretends to be a door. deep=True sinks the plinth, steps and pillar feet 2.5 studs more (a gate set on a bank that falls away in front)
    and plugs the back into the rock; rear=True builds a stepped rock outcrop behind and beside it (3 uneven tiers, grass caps) so the gate
    reads as a carved outcrop where no cliff stands behind."""
    dp = 2.5 if deep else 0.0
    out = [box([21.0, 2.0 + dp, 7.0], [0, -dp / 2, 1.0], ROCK4, collide=True)]
    out += [box([8.0, 9.2, 3.6], [-7.0, 4.6, -0.6], ROCK2, collide=True), box([8.0, 9.6, 3.6], [7.0, 4.8, -0.6], ROCK, collide=True), box([20.0, 2.4, 3.6], [0.0, 10.6, -0.6], ROCK3, collide=True),
            box([6.8, 6.6, 0.8], [0.0, 4.9, -1.9], ROCK4, collide=True), box([1.2, 6.4, 3.0], [-3.6, 4.8, 0.2], ROCK2, collide=True), box([1.2, 6.4, 3.0], [3.6, 4.8, 0.2], ROCK3, collide=True)]
    if deep:
        out += [box([20.0, 9.0, 3.4], [0.0, 4.0, -4.1], ROCK4, collide=True)]
    out += arc(4.0, (0, 5.2, 0.4), 0, 180, 7, [1.3, 1.5, 2.8], [ROCK, ROCK3, ROCK2], collide=True)
    out += [box([2.3, 2.3, 3.0], [0, 9.4, 0.5], ROCK3, collide=True)] + diamond(0, 9.4, 2.05, 1.3)
    out += [box([6.0, 1.6, 3.2], [0, 1.4, 0.3], ROCK2, collide=True), box([4.2, 0.4, 1.4], [0, 2.4, 0.3], ROCK3)]
    # steps tied to both pillars (footed down to the ground in front when deep)
    out += [box([19.0, 0.6 + dp, 2.4], [0, 0.3 - dp / 2, 6.6], ROCK3, collide=True), box([13.6, 1.1 + dp, 2.4], [0.2, 0.55 - dp / 2, 4.6], ROCK, collide=True, yaw=2.0),
            box([8.0, 1.6 + dp, 2.0], [0, 0.8 - dp / 2, 2.8], ROCK2, collide=True)]
    for sx in (-1, 1):
        x = 8.4 * sx
        out += [box([3.8, 1.4 + dp, 3.8], [x, 0.4 - dp / 2, 3.4], ROCK4, collide=True, yaw=4.0 * sx), box([2.8, 4.8, 2.8], [x, 3.4, 3.4], ROCK, collide=True), box([3.3, 0.7, 3.3], [x, 6.2, 3.4], ROCK3),
                box([2.8, 2.0, 2.8], [x, 7.6, 3.4], ROCK2, collide=True), box([4.2, 1.1, 4.2], [x, 9.1, 3.4], ROCK3), box([3.8, 0.5, 3.8], [x, 9.8, 3.4], MOSS2),
                box([1.1, 1.0, 0.7], [x - 1.2, 9.0, 5.5], MOSS3), box([0.8, 1.2, 0.7], [x + 1.3, 8.9, 5.4], MOSS)]
        out += diamond(x, 4.4, 4.9, 1.1)
    # short curving roots hugging the arch and the jambs: 4 segments along the arch ring, 3 down the jamb, a shorter pair on the right
    out += _arc_root(-1, 2.1)
    out += root(-5.2, 5.2, 1.55, (-80, -105, -130), (1.8, 1.8, 1.7), moss=(1,))
    out += root(3.0, 9.3, 2.1, (-30, -55, -80), (1.9, 1.9, 1.7), moss=(0,), th=(0.65, 0.45)) + root(5.0, 6.0, 1.55, (-95, -120, -145), (1.7, 1.7, 1.5), moss=(1,), th=(0.6, 0.45))
    out += [box([1.4, 0.6, 0.8], [-6.2, 0.55, 2.3], ROOT_C, yaw=28.0)]
    # moss: caps on the wall mass and three uneven stepped caps on the header, all inside the stone below; hanging drips
    out += [box([7.4, 0.6, 3.0], [-7.0, 9.5, -0.2], MOSS2), box([7.4, 0.6, 3.0], [7.0, 9.7, -0.2], MOSS),
            box([7.2, 0.6, 3.2], [-6.3, 12.1, -0.5], MOSS2), box([6.0, 0.8, 2.8], [0.2, 12.2, -0.7], MOSS), box([5.4, 0.55, 3.1], [7.0, 11.95, -0.4], MOSS3)]
    for vx, ln, c in ((-3.1, 2.4, MOSS), (-2.0, 1.4, MOSS2), (2.6, 2.0, MOSS2), (3.2, 3.0, MOSS), (-9.0, 2.6, MOSS2), (9.6, 2.0, MOSS)):
        out += [box([0.34, ln, 0.34], [vx, 11.7 - ln / 2, 1.4], c), box([0.7, 0.5, 0.4], [vx, 11.7 - ln * 0.6, 1.5], MOSS3)]
    if water:
        out += [box([1.4, 0.9, 1.6], [0, 6.6, -0.8], ROCK, collide=True), box([0.7, 4.2, 0.3], [0, 4.4, 0.2], "8FE0F6"), box([0.3, 3.4, 0.2], [0.35, 4.2, 0.4], "BFF1FF"),
                box([3.6, 0.5, 2.2], [0, 2.7, 0.9], ROCK3, collide=True), box([2.9, 0.12, 1.6], [0, 3.0, 0.95], "6FD0F0"), box([0.8, 0.4, 1.4], [0.2, 2.6, 2.1], "8FE0F6")]
    else:
        out += diamond(0, 4.9, -1.4, 2.2)
    out += [box([1.2, 0.22, 0.22], [2.9, 7.0, 1.2], ROCK2), box([0.1, 0.6, 0.1], [2.4, 6.6, 1.2], DARK), box([0.6, 0.75, 0.6], [2.4, 6.0, 1.2], GOLD, neon=True), box([0.8, 0.18, 0.8], [2.4, 6.45, 1.2], ROCK2)]
    for bx, bz in ((-4.6, 3.8), (5.0, 3.6)):
        out += [box([2.6, 1.7, 2.2], [bx, 1.4, bz], FERN, yaw=14.0 * (1 if bx < 0 else -1)), box([1.8, 1.0, 1.6], [bx + 0.2, 2.5, bz - 0.1], MOSS2)]
        out += [box([0.45, 0.45, 0.45], [bx + dx, 1.5 + dy, bz + 1.1 + dz], "E8445A") for dx, dy, dz in ((-0.7, 0.2, 0.0), (0.6, 0.5, -0.1), (0.0, 1.0, -0.3))]
    out += [box([2.4, 0.45, 1.8], [-2.0, 0.1, 9.4], ROCK3, yaw=14.0), box([2.0, 0.45, 1.6], [1.2, 0.1, 11.2], ROCK, yaw=-20.0), box([2.2, 0.45, 1.7], [-0.4, 0.1, 13.2], ROCK2, yaw=6.0)]
    out += fern(-11.4, 4.6) + fern(11.8, 5.0, 0, (MOSS, MOSS3)) + fern(-2.8, 8.0, 0, (FERN, MOSS3))
    if rear:
        # three uneven tiers behind and beside, grass caps set in from the edge, a boulder or two at each flank and a stone back
        out += [box([25.0, 6.4, 6.0], [0.6, 2.2, -5.6], ROCK2, collide=True, yaw=0.0), box([19.0, 4.6, 5.0], [-1.6, 7.6, -5.4], ROCK, collide=True, yaw=3.0), box([12.0, 3.8, 4.2], [1.8, 11.8, -5.0], ROCK3, collide=True, yaw=-5.0),
                box([24.0, 0.5, 5.4], [0.6, 5.65, -5.6], MOSS2), box([18.0, 0.5, 4.4], [-1.6, 10.15, -5.4], MOSS), box([11.0, 0.5, 3.6], [1.8, 13.95, -5.0], MOSS3)]
        out += boulder(-12.6, -0.5, -3.2, 4.6, 5.0, 5.0, ROCK4, yaw=-14.0) + boulder(12.8, -0.5, -3.0, 4.2, 4.4, 5.0, ROCK2, yaw=12.0) + boulder(-0.6, 0.0, -10.2, 6.0, 5.0, 3.0, ROCK4, yaw=6.0)
        out += [box([0.34, 2.2, 0.34], [-7.0, 8.7, -2.7], MOSS), box([0.34, 1.6, 0.34], [6.0, 8.9, -2.9], MOSS2)]
    return out


def _arc_root(sx, z):
    """Four short segments laid along the outside of the arch ring (radius 5 about the arch centre), each turning 22 degrees at the joint."""
    pts, out = [], []
    r, cy = 5.0, 5.2
    angs = (112, 134, 156, 178, 200)
    xy = [(sx * r * math.cos(math.radians(a)) * -1 if sx > 0 else r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a))) for a in angs]
    for k in range(4):
        (x0, y0), (x1, y1) = xy[k], xy[k + 1]
        ln = math.hypot(x1 - x0, y1 - y0)
        d = math.degrees(math.atan2(y1 - y0, x1 - x0))
        t = 0.7 - 0.25 * k / 3
        out.append(box([ln + 0.1, t, 0.6], [(x0 + x1) / 2, (y0 + y1) / 2, z], ROOT_C if k % 2 == 0 else "5E4E38", roll=d % 360))
        if k == 1:
            out.append(box([0.7, 0.3, 0.7], [(x0 + x1) / 2, (y0 + y1) / 2 + 0.4, z], MOSS3))
    return out


def finish(boxes):
    """The common fix for the older arches and gates (their recipes stay as they are for the earlier islands): every column gets a foot that
    sinks a stud so none floats on a slope; each slab wider than 7 studs is split into two uneven pieces (no ruled slab walls); every hanging
    vine on the front gets a shorter twin on the back (the pieces were modelled from the front only)."""
    out = []
    for b in boxes:
        sx, sy, sz = b["size"]
        x, y, z = b["at"]
        plain = not b.get("roll") and not b.get("yaw")
        if plain and max(sx, sz) > 7.0 and sy >= 1.4 and sy < 6:
            long_x = sx >= sz
            a = (sx if long_x else sz) * 0.58
            c = (sx if long_x else sz) - a
            o = (a - (sx if long_x else sz)) / 2
            for n, (ln, off, dh) in enumerate(((a, o, 0.0), (c, o + a / 2 + c / 2, 0.4))):
                piece = dict(b, size=[round(ln, 3), round(sy + dh, 3), sz] if long_x else [sx, round(sy + dh, 3), round(ln, 3)],
                             at=[round(x + off, 3), round(y + dh / 2, 3), z] if long_x else [x, round(y + dh / 2, 3), round(z + off, 3)])
                if n:
                    piece["color"] = ROCK3 if b["color"] in (ROCK, ROCK2, "B7A58A", "9A8A72", "A3A6B8", "868AA0", "CFC4D8", "EFE6E0") else b["color"]
                out.append(piece)
            continue
        out.append(b)
        if sy >= 3.0 and y - sy / 2 <= 0.8 and max(sx, sz) >= 1.6 and b.get("material") in ("Slate", "SmoothPlastic") and not b.get("neon"):
            out.append(box([sx + 0.7, 1.8, sz + 0.7], [x, 0.0, z], ROCK4))
        if sx <= 0.7 and sz <= 0.7 and 1.0 <= sy <= 6.0 and z > 0.5 and not b.get("roll"):
            out.append(dict(b, at=[x, round(y + 0.2, 3), round(-z * 0.9, 3)], size=[sx, round(sy * 0.8, 3), sz]))
    return out


def petal_bloom(a, b, c, core):
    """A drooping bell flower: a bent three-part stem, two leaves, and five curved petals that hang round a dim lit core (no cube on a stick)."""
    out = [box([0.3, 1.8, 0.3], [0, 0.9, 0], FERN), box([0.3, 1.6, 0.3], [0.1, 2.5, 0], FERN, roll=-8.0), box([0.3, 1.4, 0.3], [0.45, 3.9, 0], MOSS2, roll=-22.0)]
    out += blade(25, (0.1, 0.7, 0), [(1.3, 0.9, 35), (1.1, 1.0, -8)], [MOSS2, FERN]) + blade(205, (0.1, 1.3, 0), [(1.1, 0.8, 30)], [FERN])
    hx, hy = 0.9, 4.7
    out.append(box([0.8, 0.7, 0.8], [hx, hy, 0], core, neon=True))
    for k, cc in enumerate((a, b, c, a, b)):
        out += blade(k * 72.0 + 10.0, (hx, hy + 0.2, 0), [(0.8, 0.85, 12), (0.8, 0.7, -52)], [cc, cc if k % 2 else c], 0.22)
    out.append(box([0.4, 0.5, 0.4], [hx, hy + 0.55, 0], c))
    return out


def petal_bed(a, b, c):
    """A low leaf bed with four small drooping bells on short stems (bell, skirt, a lit bead): the lawn-edge version of the petal bloom."""
    out = [box([4.0, 0.9, 3.2], [0, 0.45, 0], "2F6E3A", yaw=10.0), box([2.8, 0.8, 2.4], [0.2, 1.1, 0], FERN, yaw=-12.0), box([1.4, 0.5, 1.2], [-0.2, 1.65, 0], MOSS2)]
    for (x, z), cc in zip(((1.2, 0.6), (-1.1, 0.7), (0.2, -0.8), (-0.4, -0.2)), (a, b, c, a)):
        out += [box([0.2, 1.2, 0.2], [x, 2.1, z], FERN), box([0.8, 0.6, 0.8], [x + 0.1, 2.9, z], cc), box([1.1, 0.2, 1.1], [x + 0.1, 2.55, z], b)]
    out.append(box([0.4, 0.4, 0.4], [0.1, 2.35, 0.0], core_bead(a), neon=True))
    return out


def core_bead(a):
    return "FFB8D8" if a != "B89CF0" else "D8C4FF"



RECIPES = {
    "WildTree19": {"boxes": wild_tree19(("3F5E28", "66872F", "A8BE42"))},
    "WildTree19B": {"boxes": wild_tree19(("344F26", "4F7229", "8BA63A"), 2.0, -1.0)},
    "GladeGate": {"boxes": glade_gate(), "light": {"color": "FFC46B", "range": 18, "brightness": 1.1, "at": [-3.2, 3.4, 5.6]}},
    "CreekSpring": {"boxes": creek_gate(True, deep=True), "light": {"color": "FFC46B", "range": 16, "brightness": 1.0, "at": [2.4, 6.0, 2.2]}},
    "CreekRelief": {"boxes": creek_gate(False, rear=True), "light": {"color": "FFC46B", "range": 16, "brightness": 1.0, "at": [2.4, 6.0, 2.2]}},
    "PetalBloom": {"boxes": petal_bloom("F58FBE", "FFB6D6", "D96AA8", "E86AA8")},
    "PetalBloomViolet": {"boxes": petal_bloom("B89CF0", "D8C4FF", "8E6FD0", "A07AE0")},
    "PetalBed": {"boxes": petal_bed("F58FBE", "FFB6D6", "D96AA8")},
    "PetalBedViolet": {"boxes": petal_bed("B89CF0", "D8C4FF", "8E6FD0")},
}
for _old, _src in (("RuinArch", _W1), ("VineArch", _KIT), ("RockArch", _W19), ("RootArch", _W19), ("ShrineGate", _W1)):
    RECIPES[_old + "19B"] = dict(_src[_old], boxes=finish(copy.deepcopy(_src[_old]["boxes"])))


def _no_small_shadows(boxes, limit=2.5):
    """Round 19B shadow cost: a detail box (largest side under `limit` studs, never a colliding one) casts no shadow (box key `nocast`; Services/Meadow
    reads it under Flags.Round19B). Masses (pillars, lintels, wall tiers, steps) keep theirs."""
    n = 0
    for b in boxes:
        if not b.get("collide") and max(b["size"]) < limit:
            b["nocast"] = True
            n += 1
    return n


NOCAST_COUNT = 0
for _name, _rec in RECIPES.items():
    if _name != "WildTree19":  # the 19A recipe name, shared with the older islands: left as it is
        NOCAST_COUNT += _no_small_shadows(_rec["boxes"])

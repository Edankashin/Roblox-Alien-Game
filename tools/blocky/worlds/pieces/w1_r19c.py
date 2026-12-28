"""Verdant environment art system, Round 19C (owner: "Stop treating isolated additional decorations as a complete solution ... establish a reusable
Verdant environment art system"). Two halves.

KIT (module level): named, parameterised recipe families, each with 3+ variants. Every name starts with "R19C" so load_kit puts them in
their own generated module (data/WorldKitVerdant19C). Families: trees (broad stepped canopy, slim conifer, leaning old tree with exposed roots),
rock clusters and outcrops, cliff-foot transitions (buttress, twin columns with a recessed band, rubble pile), ground cover and path edges,
wildflower drifts (drooping petals, no cube on a stick), water banks (reed clumps, wet stones), foundations and finished backs for the
landmarks, and the waterfall destination (framed amphitheatre, tiers, foam, blue-stone approach, twin cyan pillars).

RULES (apply(world), run by world_gen after the island is built, only for descriptions with "post": "w1_r19c"): the terrain is never
touched, so heights, routes, habitats and landmarks are exactly the 19B island's. apply() only swaps and adds props, by deterministic position
hash, island-wide: it replaces the uniform trees, rocks, legacy FlowerPatch (a mesh prop of pink cubes on sticks) and some of the CliffVine,
then adds cliff-foot transitions along every cliff face that looks at walkable ground, path-edge cover, water banks, landmark footings and
the waterfall set. The counts are tuned to the kit budgets, which are not raised."""
import copy
import math
import sys
from shape import box, blade
from w1_r19b import RECIPES as _B, _no_small_shadows, ROCK, ROCK2, ROCK3, ROCK4, BARK, BARK2, GLOW, DARK

# --- palette -------------------------------------------------------------------------------------------------------------------------------
LEAF = {"A": ("2E5A2E", "466F34", "73983C"), "B": ("3A6A3C", "5A8A44", "8DAE4C"), "C": ("2C5A4C", "3F7A66", "6EA98C"), "D": ("4A7A3A", "6C9A48", "F0A8C4")}
MS = ("4A7234", "5C8238", "6C9040")           # moss: three calm greens, never lime
FERNC, DIRT, WET = "3F7A44", "8A7358", "5F7468"
FOAM, MIST, BLUE = "F2FAFF", "D5EEF8", "6DA9C8"


def _fin(b, nocast=False):
    return b


# --- trees ---------------------------------------------------------------------------------------------------------------------------------
def _lobe(x, y, z, r, cols, yaw):
    a, b, c = cols
    return [box([2.0 * r, 1.5, 1.7 * r], [x, y, z], a, yaw=yaw), box([1.4 * r, 1.4, 1.2 * r], [x + 0.1 * r, y + 1.3, z], b, yaw=yaw + 20.0),
            box([0.8 * r, 0.9, 0.7 * r], [x + 0.1 * r, y + 2.3, z], c, yaw=yaw + 40.0)]


def tree_broad(T, r, cols, lean=0.0):
    """Broad rounded canopy of stepped lobes: root flare with two fins, a short trunk, a bough, three lobes at three heights, two drips."""
    o = [box([2.4, 1.2, 2.4], [0, 0.6, 0], BARK2, "Wood", collide=True, yaw=14.0), box([2.4, 0.6, 0.8], [1.5, 0.3, 0.4], BARK, "Wood", yaw=20.0, roll=-10.0),
         box([0.8, 0.6, 2.2], [-0.4, 0.3, -1.5], BARK, "Wood", yaw=-10.0, roll=10.0),
         box([1.5, T, 1.5], [0.1 * lean, 1.2 + T / 2, 0], BARK2, "Wood", collide=True, roll=-lean), box([3.2, 0.8, 0.8], [1.6, 1.2 + T * 0.8, 0.2], BARK, "Wood", roll=26.0)]
    y = 1.2 + T
    o += _lobe(0.2 * lean, y + 1.0, 0, r, cols, 24.0) + _lobe(r * 0.85, y - 0.3, r * 0.3, r * 0.62, cols, -18.0) + _lobe(-r * 0.8, y + 0.1, -r * 0.35, r * 0.66, cols, 52.0)
    o += [box([0.6 * r, 1.1, 0.5 * r], [-0.9 * r, y - 1.3, 0.4 * r], cols[0], yaw=12.0), box([0.5 * r, 0.9, 0.6 * r], [0.9 * r, y - 1.0, -0.5 * r], cols[1], yaw=-20.0)]
    return o


def tree_conifer(H, R, cols):
    """Tall slim conifer: foot with two fins, a thin trunk, five turned tiers that shrink, a cap."""
    o = [box([1.8, 1.0, 1.8], [0, 0.5, 0], BARK2, "Wood", collide=True, yaw=10.0), box([1.8, 0.5, 0.6], [1.0, 0.25, 0.3], BARK, "Wood", yaw=25.0),
         box([1.1, H, 1.1], [0, 0.8 + H / 2, 0], BARK2, "Wood", collide=True)]
    for k in range(5):
        w = R * 2.0 * (1.0 - 0.17 * k)
        o.append(box([w, 1.5, w * 0.92], [0.05 * k, 0.8 + H * 0.42 + k * (H * 0.115) + 0.4, 0], cols[k % 2], yaw=k * 31.0))
    o.append(box([R * 0.5, 1.6, R * 0.5], [0.2, 0.8 + H + 0.7, 0], cols[2], yaw=15.0))
    return o


def tree_lean(T, r, cols, lean=9.0):
    """Leaning old tree with exposed roots: a flared foot, three arched roots lifted off the ground, a two-part trunk that leans, a long bough,
    two canopy lobes (one off to the lean side) and a drip."""
    s = math.sin(math.radians(lean))
    o = [box([2.8, 0.9, 2.6], [0, 0.45, 0], BARK2, "Wood", collide=True, yaw=8.0)]
    for ang, ln in ((0, 3.0), (120, 2.6), (240, 2.8)):
        a = math.radians(ang)
        o.append(box([ln, 0.7, 0.8], [math.cos(a) * ln * 0.55, 0.75, -math.sin(a) * ln * 0.55], BARK, "Wood", yaw=ang, roll=14.0))
    o += [box([1.8, T * 0.55, 1.8], [T * 0.55 * s * 0.5, 0.9 + T * 0.275, 0], BARK2, "Wood", collide=True, roll=-lean),
          box([1.4, T * 0.5, 1.4], [T * s * 0.95, 0.9 + T * 0.75, 0], BARK, "Wood", roll=-lean * 1.4), box([4.2, 0.8, 0.8], [T * s + 1.8, 0.9 + T * 0.9, 0.3], BARK, "Wood", roll=22.0)]
    cx, cy = T * s * 1.15, 0.9 + T
    o += _lobe(cx, cy + 0.6, 0, r, cols, 18.0) + _lobe(cx + r * 1.0, cy - 0.5, r * 0.4, r * 0.6, cols, -30.0)
    o.append(box([0.6 * r, 1.0, 0.6 * r], [cx - r * 0.8, cy - 0.8, -0.3 * r], cols[0], yaw=10.0))
    return o


# --- rocks ---------------------------------------------------------------------------------------------------------------------------------
def rock_cluster(v):
    """Large + medium + small stone sunk into the ground (never a floating cube); a moss cap on the big one on two of the variants; pebbles."""
    c = (ROCK, ROCK2, ROCK3, ROCK4)
    s = (1.0, 0.85, 1.15)[v]
    o = [box([4.2 * s, 2.8 * s, 3.6 * s], [0, 0.7 * s, 0], c[v], collide=True, yaw=10.0 + 25.0 * v), box([2.6 * s, 1.8 * s, 2.4 * s], [(3.0 - v * 0.4) * s, 0.2, 0.6 * s], c[(v + 1) % 4], collide=True, yaw=-18.0),
         box([1.4 * s, 1.0 * s, 1.3 * s], [-1.8 * s, 0.1, 2.3 * s], c[(v + 2) % 4], yaw=34.0), box([0.9, 0.5, 0.8], [1.4, 0.1, 2.5], c[v], yaw=-40.0), box([0.7, 0.4, 0.6], [-3.0, 0.05, -1.2], c[(v + 3) % 4], yaw=12.0)]
    if v != 1:
        o.append(box([2.8 * s, 0.45, 2.4 * s], [0.1, 2.1 * s + 0.2, 0], MS[v % 3], yaw=10.0 + 25.0 * v))
    return o


def rock_outcrop(v):
    """A stratified outcrop: three uneven slabs, each turned and set back from the last, a moss cap, a fern at the foot."""
    h = (3.6, 5.2)[v]
    return [box([5.0, h * 0.45, 3.8], [0, h * 0.2, 0], ROCK2, collide=True, yaw=8.0), box([3.8, h * 0.35, 3.0], [0.5, h * 0.55, 0.2], ROCK, collide=True, yaw=-14.0),
            box([2.4, h * 0.28, 2.0], [0.2, h * 0.88, 0], ROCK3, yaw=22.0), box([2.6, 0.4, 2.2], [0.2, h * 1.04, 0], MS[1], yaw=22.0),
            box([1.0, 1.2, 0.3], [-1.8, 0.6, 1.9], FERNC, roll=20.0), box([1.0, 1.0, 0.3], [-1.4, 0.5, 2.0], MS[0], roll=-22.0, yaw=30.0)]


# --- cliff-foot transitions ----------------------------------------------------------------------------------------------------------------
# Local frame: the cliff face is the plane z = -1, local +Z points away from the cliff over the walkable ground.
def cliff_foot(H, shape):
    st = (ROCK, ROCK2, ROCK3)
    if shape == "A":     # stepped buttress
        o = [box([3.4, H * 0.5, 3.4], [0, H * 0.25 - 0.5, -0.1], ROCK2, collide=False), box([2.4, H * 0.5, 2.8], [0.2, H * 0.75 - 0.5, -0.4], ROCK, yaw=4.0),
             box([3.0, 0.6, 3.4], [0.3, H - 0.2, -0.3], MS[1], roll=3.0)]
    elif shape == "B":   # twin columns and a recessed band
        o = [box([1.9, H, 2.6], [-1.6, H / 2 - 0.5, 0], ROCK, yaw=3.0), box([2.4, H * 0.68, 2.6], [1.5, H * 0.34 - 0.5, 0], ROCK3, yaw=-4.0),
             box([1.4, H * 0.4, 0.5], [0, H * 0.45, -0.8], ROCK4), box([2.5, 0.5, 3.0], [-1.6, H - 0.25, 0], MS[0]), box([3.0, 0.5, 3.0], [1.5, H * 0.68 - 0.3, 0], MS[2])]
    else:                # rubble pile that climbs the face
        o = [box([4.6, H * 0.35, 3.0], [0, H * 0.17 - 0.4, 0.2], ROCK3, yaw=6.0), box([3.4, H * 0.35, 2.6], [-0.4, H * 0.5, -0.1], ROCK2, yaw=-9.0),
             box([2.2, H * 0.3, 2.0], [0.2, H * 0.82, -0.4], ROCK, yaw=14.0), box([2.4, 0.5, 2.2], [0.2, H * 0.97 + 0.15, -0.4], MS[1], yaw=14.0)]
    o += [box([1.3, 0.8, 1.2], [-2.6, 0.0, 1.7], st[0], yaw=20.0), box([0.9, 0.55, 0.8], [2.4, -0.05, 1.9], st[1], yaw=-30.0), box([0.6, 0.4, 0.6], [0.4, -0.05, 2.4], st[2], yaw=45.0),
          box([0.3, 1.1, 0.5], [-0.6, 0.5, 1.9], FERNC, roll=18.0), box([0.3, 0.9, 0.5], [0.8, 0.4, 1.8], MS[0], roll=-20.0),
          box([0.9, H * 0.5, 0.2], [1.2, H * 0.55, 1.3], MS[0]), box([0.32, 1.8, 0.32], [-1.2, H - 1.0, 1.25], MS[1])]
    return o


STONE = ("8A8670", "7E7A66", "9A9680")   # the brick body tints of data/GroundR19C, so a rib matches the wall behind it


def rib_stack(x, h, w, d, k, f=1.0, z0=0.7, course=4.2):
    """One chunky rib: courses of at most `course` studs, each a little narrower or shallower than the one below and shifted, in three stone tints,
    so no face is a smooth plane (widest face under 4 studs), then a thick moss cap in three stepped pieces (a 0.45 overhang all round, 0.6 thick,
    a smaller second step, and a drip down the front corner)."""
    n = max(1, math.ceil(h / course))
    ch = h / n
    o = []
    for c in range(n):
        j = (c + k) % 3
        o.append(box([round(w * (1.0 - 0.1 * ((c + k) % 2)), 3), round(ch, 3), round(d * (1.0 - 0.07 * j), 3)], [x + 0.18 * (j - 1) * f, -0.5 + ch * (c + 0.5), z0 + 0.14 * j],
                     STONE[j], yaw=2.5 * (j - 1) * f))
    ytop = -0.5 + h
    o += [box([w + 0.9, 0.6, d + 0.9], [x, ytop + 0.25, z0 + 0.1], MS[k % 3], yaw=3.0 * f), box([w * 0.65, 0.5, d * 0.6], [x + 0.2 * f, ytop + 0.75, z0], MS[(k + 1) % 3], yaw=-8.0 * f),
          box([0.4, 1.7, 0.4], [x + (w / 2 + 0.2) * f, ytop - 0.7, z0 + d / 2 + 0.3], MS[(k + 2) % 3])]
    return o


def cliff_rib(H, v):
    """Relief for a tall cliff face (local frame as cliff_foot: face at z = -1, +Z outward): two chunky stacked ribs 2.4 studs proud of different widths
    and heights (90% and 62% of H) with thick moss caps, a darker recess strip between, one protruding ledge with a tuft, a talus pile at the foot."""
    f = 1.0 if v == 0 else -1.0
    o = rib_stack(-1.9 * f, H * 0.9, 2.6, 2.6, v, f) + rib_stack(1.9 * f, H * 0.62, 2.2, 2.4, v + 1, f)
    o += [box([1.2, H * 0.5, 0.4], [0.05, H * 0.5, -0.8], ROCK4), box([3.2, 0.9, 2.4], [0.1, H * 0.52, 0.4], STONE[1], yaw=8.0), box([2.0, 0.6, 1.6], [0.1, H * 0.52 + 0.7, 0.4], MS[1], yaw=8.0),
          box([3.2, 0.9, 2.4], [-0.4, 0.0, 1.8], STONE[2], yaw=12.0), box([1.8, 0.6, 1.6], [2.4 * f, -0.1, 2.2], STONE[0], yaw=-30.0)]
    return o


def cliff_rib_heavy(H, v):
    """Heavy relief for the waterfall's cliffs: three chunky ribs (2.6, 2.4 and 2.2 wide, 90%, 66% and 78% of H) at three depths, each stacked in
    courses with a thick moss cap, two recess strips, a ledge with a tuft, wet dark stone and talus at the foot, and two hanging vines."""
    f = 1.0 if v == 0 else -1.0
    o = rib_stack(-3.2 * f, H * 0.9, 2.6, 3.0, v, f, z0=0.9) + rib_stack(0.2 * f, H * 0.66, 2.4, 2.8, v + 1, f, z0=0.6) + rib_stack(3.6 * f, H * 0.78, 2.2, 2.6, v + 2, f, z0=0.8)
    o += [box([1.4, H * 0.5, 0.4], [-1.5 * f, H * 0.45, -0.8], ROCK4), box([1.0, H * 0.35, 0.4], [2.0 * f, H * 0.5, -0.8], ROCK4),
          box([3.2, 0.9, 2.6], [-1.4 * f, H * 0.4, 0.5], STONE[1], yaw=8.0), box([2.0, 0.6, 1.6], [-1.4 * f, H * 0.4 + 0.7, 0.5], MS[1], yaw=8.0),
          box([3.2, 0.9, 2.4], [-1.0 * f, 0.0, 3.0], WET, yaw=12.0), box([2.2, 0.6, 1.8], [4.6 * f, -0.1, 3.0], ROCK4, yaw=-30.0), box([1.6, 0.5, 1.4], [-4.8 * f, -0.1, 2.8], WET, yaw=40.0),
          box([0.3, 2.4, 0.3], [-1.6 * f, H * 0.4 - 1.6, 2.0], MS[1])]
    return o


def chunk(boxes, limit=4.2):
    """Wall boxes (at least 1.4 thick or 0.8 thick panels, stone-coloured, not lit, not wood) with a front face over `limit` studs are cut into a
    grid of blocks of at most `limit` on x and y, in the three stone tints, each stepped 0.25 in or out of the one beside it."""
    out = []
    for b in boxes:
        sx, sy, sz = b["size"]
        if b.get("neon") or b.get("material") == "Wood" or _sat_green(b["color"]) or sy < 1.4 or (sx <= limit and sy <= limit):
            out.append(b)
            continue
        nx, ny = max(1, math.ceil(sx / limit - 0.01)), max(1, math.ceil(sy / limit - 0.01))
        for a in range(nx):
            for c in range(ny):
                k = a + 2 * c
                piece = dict(b, size=[round(sx / nx - 0.05, 3), round(sy / ny - 0.05, 3), round(sz - 0.25 * ((a + c) % 2), 3)],
                             at=[round(b["at"][0] - sx / 2 + sx / nx * (a + 0.5), 3), round(b["at"][1] - sy / 2 + sy / ny * (c + 0.5), 3), round(b["at"][2] + 0.12 * ((a + c) % 2), 3)],
                             color=(b["color"], STONE[0], STONE[1], STONE[2])[(k % 4)])
                out.append(piece)
    return out


# --- ground cover, path edges, flowers, water banks ----------------------------------------------------------------------------------------------
def cover_clover(v):
    g = ("4E7F3C", "5E8E44", "6A9A48")
    return [box([1.7, 0.3, 1.5], [0, 0.15, 0], g[v], yaw=12.0 * v), box([1.1, 0.4, 1.0], [0.4, 0.4, 0.2], g[(v + 1) % 3], yaw=-25.0), box([0.7, 0.35, 0.7], [-0.5, 0.5, -0.3], g[(v + 2) % 3], yaw=40.0)]


def cover_fern(v):
    c = (FERNC, "4E8A48", "5B8F3E")[v]
    return [box([0.3, 1.6 + 0.3 * v, 1.2], [0, 0.8, 0], c, roll=26.0), box([0.3, 1.5, 1.2], [0.4, 0.75, 0.1], c, roll=-26.0, yaw=20.0), box([1.2, 1.3, 0.3], [0.2, 0.65, 0.4], MS[v], yaw=24.0)]


def cover_tall(v):
    return [box([0.22, 1.9 + 0.4 * v, 0.22], [dx, (1.9 + 0.4 * v) / 2, dz], ("5E8A40", "6C9444", "4E7C3A")[(k + v) % 3], roll=r)
            for k, (dx, dz, r) in enumerate(((0, 0, 8.0), (0.5, 0.2, -12.0), (-0.4, 0.3, 15.0), (0.2, -0.4, -6.0)))]


def edge_pebbles(v):
    return [box([2.6, 0.12, 1.7], [0, 0.06, 0], "9A8466", yaw=20.0 * v), box([0.7, 0.4, 0.6], [-0.7, 0.2, 0.3], ROCK3, yaw=15.0), box([0.5, 0.3, 0.5], [0.5, 0.15, -0.3], ROCK, yaw=-35.0),
            box([0.4, 0.25, 0.4], [0.9, 0.12, 0.5], ROCK2, yaw=50.0)] + ([box([0.4, 0.7, 0.4], [-1.0, 0.35, -0.5], FERNC, roll=12.0)] if v else [])


def drift(a, b, core):
    """A low wildflower drift: a leaf mat, two bent stems, four drooping petals each side of a lit bead (no cube on a stick)."""
    o = [box([2.6, 0.3, 2.2], [0, 0.15, 0], "3F6E3A", yaw=10.0), box([0.15, 1.2, 0.15], [-0.4, 0.9, 0.2], FERNC, roll=-8.0)]
    for (x, y, z), c, rr in (((-0.65, 1.35, 0.2), a, 28.0), ((-0.35, 1.3, 0.25), b, -30.0), ((0.8, 1.65, -0.2), b, 26.0)):
        o.append(box([0.55, 0.16, 0.4], [x, y, z], c, roll=rr))
    o.append(box([0.22, 0.22, 0.22], [0.1, 1.5, 0.0], core, neon=True))
    return o


def lantern_flower(a, b, core):
    """The glow flower redone (it was a yellow cube on a pink plate on a stick): a stem of four offset segments that curves over, five petals that
    droop round a small lit core (0.7 studs), two leaves at the base. No light object."""
    o = [box([0.28, 1.0, 0.28], [0, 0.5, 0], FERNC), box([0.26, 1.0, 0.26], [0.1, 1.45, 0], FERNC, roll=-8.0), box([0.24, 0.9, 0.24], [0.3, 2.3, 0], MS[1], roll=-18.0), box([0.24, 0.8, 0.24], [0.62, 3.0, 0], MS[1], roll=-34.0)]
    hx, hy = 0.9, 3.25
    o.append(box([0.7, 0.7, 0.7], [hx, hy - 0.2, 0], core, neon=True))
    for k, c in enumerate((a, b, a, b, a)):
        yaw = k * 72.0
        o.append(box([0.9, 0.18, 0.5], [hx + math.cos(math.radians(yaw)) * 0.55, hy - 0.15, -math.sin(math.radians(yaw)) * 0.55], c, yaw=yaw, roll=-38.0))
    o += [box([1.2, 0.2, 0.5], [0.7, 0.55, 0.2], MS[0], yaw=25.0, roll=18.0), box([1.0, 0.2, 0.45], [-0.6, 0.45, -0.1], MS[2], yaw=205.0, roll=16.0)]
    return o


def burrow():
    """The Moop burrow without its brown plinth: a ring of five stones sunk in the ground, a low mound of five stepped leaf blocks (none over 2 studs
    in the recipe, which is placed at 1.8x), and the original dark doorway and frame. The mound and the doorway are solid: the follow camera (which stops only at visible, solid parts) stood inside
    it and showed the doorway's black block across the screen during a catch (2026-12-28)."""
    o = []
    for k, (x, z, w, d, c) in enumerate(((-2.4, 0.3, 1.3, 2.2, ROCK2), (-1.2, 2.0, 1.6, 1.2, ROCK3), (1.2, 2.1, 1.4, 1.2, ROCK), (2.4, 0.2, 1.2, 2.0, ROCK4), (0.0, -2.2, 2.6, 1.0, ROCK2))):
        o.append(box([w, 0.9, d], [x, 0.3, z], c, yaw=14.0 * (k - 2)))
    L = LEAF["B"]
    o += [box([2.0, 0.9, 1.7], [-0.9, 0.8, -0.5], L[0], yaw=10.0, collide=True), box([1.8, 0.9, 1.6], [1.0, 0.9, -0.3], L[1], yaw=-15.0, collide=True), box([1.6, 0.8, 1.5], [0.0, 1.6, -0.4], L[2], yaw=30.0, collide=True),
          box([1.2, 0.6, 1.1], [0.5, 2.2, -0.4], L[0], yaw=-20.0, collide=True), box([1.4, 0.7, 1.2], [-1.4, 1.5, 0.3], L[1], yaw=40.0, collide=True)]
    o += [box([1.9, 1.5, 0.5], [0, 0.8, 1.3], "2A1B14", collide=True), box([2.4, 0.4, 0.7], [0, 1.65, 1.4], "A8764F", collide=True), box([0.45, 1.4, 0.6], [-1.1, 0.7, 1.35], "A8764F"), box([0.45, 1.4, 0.6], [1.1, 0.7, 1.35], "A8764F")]
    return o


def _sat_green(c):
    r, g, b = int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16)
    return g - max(r, b) >= 20 and g > 70


def restyle(boxes, limit=3.4):
    """Pass 3 rule for a legacy recipe: every leaf, moss or grass coloured block takes the calm palette (deep, mid, one lighter, never lime) and
    none keeps a face over `limit` studs: it is cut into 2 to 4 offset pieces of unequal width, height and turn. Stone, wood and lit boxes are left."""
    pal = ("355E32", "4C7836", "6A8F3E")
    out = []
    for i, b in enumerate(boxes):
        if b.get("neon") or not _sat_green(b["color"]):
            out.append(b)
            continue
        g = int(b["color"][2:4], 16)
        base = 0 if g < 110 else 1 if g < 150 else 2
        sx, sy, sz = b["size"]
        x, y, z = b["at"]
        nx, nz = max(1, math.ceil(sx / limit - 0.01)), max(1, math.ceil(sz / limit - 0.01))
        if nx * nz == 1 and max(sx, sz) <= limit:
            out.append(dict(b, color=pal[(base + i) % 3]))
            continue
        for a in range(nx):
            for c in range(nz):
                wx, wz = sx / nx, sz / nz
                k = a * nz + c
                h = sy * (0.8 + 0.14 * ((k * 5 + i) % 4))
                piece = dict(b, color=pal[(base + k + i) % 3], size=[round(wx * (0.84 + 0.08 * ((k + i) % 3)), 3), round(h, 3), round(wz * (0.84 + 0.08 * ((k + 1) % 3)), 3)],
                             at=[round(x - sx / 2 + wx * (a + 0.5) + 0.1 * ((k * 3) % 3 - 1), 3), round(y - sy / 2 + h / 2, 3), round(z - sz / 2 + wz * (c + 0.5), 3)])
                if not b.get("yaw") and not b.get("roll"):
                    piece["yaw"] = round(8.0 * ((k + i) % 5 - 2), 2) or 6.0
                out.append(piece)
    return out


def _bright(b):
    c = b["color"]
    r, g, bl = int(c[0:2], 16), int(c[2:4], 16), int(c[4:6], 16)
    return bool(b.get("neon")) or (max(r, g, bl) > 200 and max(r, g, bl) - min(r, g, bl) > 90)


def find_heads(boxes):
    """The cube-on-a-stick motif by rule: a bright or Neon box over 1.0 stud (and under 2.2) resting on a flat plate (under 0.7 thick, wider than
    the box, under 2.6 wide) that sits on a straight stem (a box under 0.7 thick and over 1.2 tall, beneath the plate, in line with it).
    Returns [(head index, plate index)]."""
    found = []
    for i, b in enumerate(boxes):
        if not (1.0 < max(b["size"]) < 2.2 and _bright(b)):
            continue
        for j, p in enumerate(boxes):
            if j == i or p["size"][1] > 0.7 or max(p["size"][0], p["size"][2]) > 2.6 or p["size"][0] < b["size"][0] - 0.01 or p["size"][2] < b["size"][2] - 0.01:
                continue
            if abs(p["at"][1] + p["size"][1] / 2 - (b["at"][1] - b["size"][1] / 2)) > 0.2 or abs(p["at"][0] - b["at"][0]) > 0.6 or abs(p["at"][2] - b["at"][2]) > 0.6:
                continue
            if any(k not in (i, j) and q["size"][0] < 0.7 and q["size"][2] < 0.7 and q["size"][1] >= 1.2 and abs(q["at"][0] - p["at"][0]) < 0.6 and abs(q["at"][2] - p["at"][2]) < 0.6
                   and q["at"][1] + q["size"][1] / 2 <= p["at"][1] + 0.3 for k, q in enumerate(boxes)):
                found.append((i, j))
                break
    return found


def unplate(boxes):
    """Swaps each found head and its plate for the lantern-flower head: five petals in the plate's colour and the head's neighbours' tones drooping
    round a core of at most 0.7 studs (Neon, the head's own colour)."""
    heads = find_heads(boxes)
    if not heads:
        return boxes
    drop = {k for h in heads for k in h}
    out = [b for k, b in enumerate(boxes) if k not in drop]
    for i, j in heads:
        h, p = boxes[i], boxes[j]
        hx, hy, hz = h["at"]
        py = p["at"][1]
        out.append(box([0.7, 0.7, 0.7], [hx, hy - 0.1, hz], h["color"], neon=True))
        for k in range(5):
            yaw = k * 72.0
            out.append(box([0.9, 0.18, 0.5], [hx + math.cos(math.radians(yaw)) * 0.55, py + 0.05, hz - math.sin(math.radians(yaw)) * 0.55], p["color"] if k % 2 == 0 else "FFC8DC", yaw=yaw, roll=-36.0))
    return out


def reeds(v):
    return [box([0.2, 2.0 + 0.5 * ((k + v) % 3), 0.2], [dx, (2.0 + 0.5 * ((k + v) % 3)) / 2, dz], ("5E8A40", "6C9444", "7A9A4A")[k % 3], roll=r)
            for k, (dx, dz, r) in enumerate(((0, 0, 4.0), (0.4, 0.3, -8.0), (-0.4, 0.2, 10.0), (0.2, -0.4, -3.0), (-0.1, 0.5, 6.0)))]


def wet_stones(v):
    return [box([1.8, 0.5, 1.4], [0, 0.05, 0], WET, yaw=20.0 * v), box([1.2, 0.4, 1.0], [1.5, 0.0, 0.7], ROCK3, yaw=-25.0), box([0.8, 0.3, 0.7], [-1.2, 0.0, 0.9], ROCK, yaw=40.0),
            box([1.2, 0.2, 0.9], [0.1, 0.35, 0.0], MS[v % 3], yaw=20.0 * v)]


# --- footings and finished backs for the landmarks --------------------------------------------------------------------------------------------
def footing(x0, x1, z0, z1, h, key):
    """Sunk plinth round the landmark's footprint (uneven pieces, the lower tier sunk 2 studs), two stones at the sides, and behind it a row
    of up to four irregular stone blocks (none wider than 3.6 studs, none the same height, each with a moss cap and a tilt), so no side is a
    blank slab and nothing floats."""
    w, d, cx, cz = x1 - x0, z1 - z0, (x0 + x1) / 2, (z0 + z1) / 2
    hh = min(max(h * 0.35, 2.4), 5.0)
    o = []
    n = 3 if w > 9 else 2
    seg = (w + 1.6) / n
    for k in range(n):
        o.append(box([seg + 0.3, 2.4, d + 1.6], [x0 - 0.8 + seg * (k + 0.5), -0.9 + 0.12 * (k % 2), cz], (ROCK4, ROCK2, ROCK3)[k % 3], yaw=2.0 * (k - 1)))
    o += [box([min(w + 0.6, 7.0), 0.5, d + 0.6], [cx, 0.55, cz], ROCK3), box([2.4, 1.6, 2.4], [x0 - 0.9, 0.3, cz + 1.0], ROCK2, yaw=20.0), box([2.0, 1.2, 2.2], [x1 + 0.9, 0.2, cz - 0.5], ROCK, yaw=-25.0)]
    m = 4 if w > 12 else 3
    span = min(w * 0.8, 3.4 * m)
    for k in range(m):
        bw = 2.4 + 1.2 * ((k * 7) % 3) / 2
        bh = hh * (0.6 + 0.2 * ((k * 5) % 3))
        bx = cx - span / 2 + span * (k + 0.5) / m
        o += [box([bw, bh, 2.4], [bx, bh / 2 - 0.4, z0 - 1.3 - 0.3 * (k % 2)], (ROCK2, ROCK, ROCK3)[k % 3], yaw=6.0 * (k - 1.5)), box([bw + 0.2, 0.4, 2.6], [bx, bh - 0.15, z0 - 1.3 - 0.3 * (k % 2)], MS[k % 3], yaw=6.0 * (k - 1.5))]
    o.append(box([0.32, 2.0, 0.32], [cx + w * 0.2, hh - 1.0, z0 - 0.1], MS[1]))
    return o


# --- the waterfall destination ---------------------------------------------------------------------------------------------------------------
def fall_frame():
    """Prop placed at the fall's sheet (local z = 0 is the sheet plane, local +Z the open side, local y = the pool's water top; the lip is at
    y = 24). Pass 2: (1) three layers of white-blue water in front of the terrain's own sheet, each in uneven strips of different lengths
    and each wider than the one behind, so the fall reads wide at the base; (2) a foam mound and mist blocks at the plunge; (3) a stone basin
    rim of unequal blocks round the pool with wet stones; (4) rock wings of many irregular mid-size blocks (the cliffs' own stone tile, moss
    caps in calm greens) that step forward and down on both sides and leave the sheet open; (5) two ledges that break the fall into tiers."""
    o = []
    # two offset streams: the wide main fall (to the left of the sheet's centre, over the lip) and a narrow lower one to the right that leaves a
    # ledge halfway down; different widths, heights and blues
    layers = ((13.0, 24.0, 9.0, 0.6, -1.8, ("4F9FD0", "6FB6E0")), (6.0, 18.0, 10.4, 1.2, -1.8, ("6FB6E0", "4F9FD0")), (0.4, 10.5, 12.4, 1.9, -1.2, ("5AA8D8", "7CC2E8")),
              (0.4, 15.0, 3.8, 1.3, 6.4, ("5AA8D8", "7CC2E8")))
    for li, (y0, y1, w, z, cx, c) in enumerate(layers):
        n = max(2, math.ceil(w / 2.6))
        for k in range(n):
            cut = ((k * 5 + li * 3) % 4) * 0.9
            top = y1 - (cut if k % 2 else 0.0)
            bot = y0 + (cut * 0.5 if li else 0.0)
            o.append(box([w / n - 0.12, top - bot, 0.45], [cx - w / 2 + w / n * (k + 0.5), (top + bot) / 2, z + 0.1 * (k % 2)], c[k % 2]))
    o += [box([3.4, 0.9, 2.6], [6.4, 15.3, 0.8], STONE[1], yaw=-6.0), box([3.0, 0.5, 2.4], [6.4, 15.9, 0.8], MS[2], yaw=-6.0)]
    for fxs, fy, fh in ((-4.4, 16.0, 6.0), (-0.8, 9.0, 5.0), (6.4, 8.0, 5.0)):
        o.append(box([0.4, fh, 0.3], [fxs, fy, 2.35], FOAM))
    o += [box([9.0, 1.1, 5.2], [0, 0.45, 3.3], FOAM, yaw=4.0), box([2.4, 1.0, 1.8], [-5.2, 0.35, 4.6], FOAM, yaw=25.0), box([2.2, 0.9, 1.7], [5.0, 0.35, 5.0], FOAM, yaw=-20.0),
          box([1.8, 0.7, 1.4], [-2.0, 0.3, 7.0], FOAM, yaw=40.0), box([1.8, 0.7, 1.4], [2.6, 0.3, 7.4], MIST, yaw=-30.0),
          box([1.8, 1.4, 1.6], [-1.4, 2.0, 2.4], MIST, yaw=20.0), box([1.4, 1.8, 1.4], [1.2, 2.6, 2.0], MIST, yaw=-12.0), box([1.2, 1.2, 1.2], [3.2, 3.6, 1.6], MIST, yaw=30.0),
          box([1.2, 1.0, 1.1], [-3.6, 4.0, 1.4], MIST, yaw=8.0)]
    for k in range(9):
        a = math.radians(14 + k * 19.0 + 7.0 * ((k * 5) % 3))
        rad = 8.4 + 2.2 * ((k * 7) % 4) / 3.0     # a broken shore: every stone at its own distance from the pool's centre
        bw = 2.2 + 0.7 * ((k * 3) % 3)
        if k in (3, 6):
            continue                              # and two gaps where the water reaches the bank
        o += [box([bw, 0.9, 1.7], [math.cos(a) * rad, 0.1, 5.5 + math.sin(a) * rad], (ROCK2, ROCK3, ROCK)[k % 3], yaw=-math.degrees(a) + 90 + 6 * (k % 3), tile="VerdantRock" if k % 4 == 0 else None)]
        if k % 3 == 1:
            o.append(box([bw * 0.8, 0.3, 1.3], [math.cos(a) * rad, 0.65, 5.5 + math.sin(a) * rad], MS[k % 3], yaw=-math.degrees(a) + 90))
    o += [box([1.5, 0.4, 1.2], [-3.0, 0.05, 9.6], WET, yaw=20.0), box([1.2, 0.4, 1.0], [2.2, 0.05, 10.4], WET, yaw=-30.0), box([1.0, 0.35, 0.9], [0.4, 0.05, 8.4], ROCK3, yaw=50.0)]
    wing = ((7.6, 18.0, -0.7, 3.4, 3.4), (8.8, 12.0, 2.0, 3.0, 3.2), (10.9, 9.0, -0.3, 3.4, 3.6), (11.6, 6.0, 3.2, 3.0, 3.2), (13.8, 4.0, 1.0, 3.2, 3.4), (14.2, 2.4, 4.8, 2.8, 2.8),
            (8.2, 3.4, -0.9, 3.0, 3.0), (9.4, 2.8, 2.2, 2.6, 2.6), (12.4, 2.4, -0.4, 2.8, 2.8))
    for s in (-1, 1):
        for k, (x, hh, zc, w, d) in enumerate(wing):
            y0 = 0.0 if k < 6 else (wing[k - 6][1] if k < 9 else 0.0)
            yw = s * (4.0 + 5.0 * ((k * 7) % 4))
            nn = max(1, math.ceil(hh / 4.0))
            ch = hh / nn
            for c in range(nn):
                j = (c + k) % 3
                o.append(box([round(w * (1.0 - 0.08 * j), 3), round(ch, 3), round(d * (1.0 - 0.06 * j), 3)], [s * x + 0.15 * (j - 1), y0 + ch * (c + 0.5) - 0.6, zc + 0.12 * j], STONE[j],
                             tile="VerdantRock" if (k < 5 and c == 0) else None, yaw=yw + 3.0 * (j - 1)))
            o += [box([w + 0.9, 0.55, d + 0.8], [s * x, y0 + hh - 0.3, zc], MS[(k + (s > 0)) % 3], yaw=yw), box([w * 0.6, 0.45, d * 0.6], [s * x + 0.2, y0 + hh + 0.15, zc], MS[(k + 1) % 3], yaw=yw + 12.0)]
            if k < 3:
                o.append(box([0.4, 1.8, 0.4], [s * x - 0.3 * s, y0 + hh - 1.1, zc + d / 2 + 0.3], MS[(k + 2) % 3]))
        o += [box([2.6, 0.7, 2.0], [s * 6.2, 0.1, 1.8], WET, yaw=s * 20.0), box([0.3, 3.4, 0.3], [s * 7.4, 14.0, 2.4], MS[2]), box([0.3, 2.6, 0.3], [s * 10.0, 8.0, 2.2], MS[0]),
              box([0.3, 4.2, 0.3], [s * 6.5, 19.5, 0.9], MS[1]), box([0.3, 2.8, 0.3], [s * 9.0, 12.5, 3.6], MS[0]), box([0.3, 2.2, 0.3], [s * 11.6, 8.0, 5.0], MS[2])]
    o += [box([3.6, 1.0, 2.6], [-4.6, 24.0, 0.2], STONE[0], yaw=6.0), box([3.6, 1.0, 2.6], [4.8, 24.0, 0.2], STONE[2], yaw=-7.0), box([3.4, 0.9, 2.8], [-1.6, 24.5, 0.9], STONE[1], yaw=3.0), box([3.4, 0.9, 2.8], [1.8, 24.5, 0.9], STONE[0], yaw=-3.0),
          box([3.0, 0.6, 2.4], [-4.6, 24.7, 0.2], MS[0], yaw=6.0), box([3.0, 0.6, 2.4], [4.8, 24.7, 0.2], MS[2], yaw=-7.0)]
    for k, (x, z) in enumerate(((-4.4, 8.0), (-1.4, 10.4), (1.8, 9.2), (4.6, 11.6))):
        o.append(box([1.8, 0.4, 1.5], [x, 0.15, z], STONE[k % 3], yaw=25.0 * k))
    o += [box([5.0, 1.1, 3.6], [-1.8, 11.0, 1.2], ROCK2, yaw=6.0), box([4.4, 0.4, 3.2], [-1.8, 11.75, 1.2], MS[1], yaw=6.0),
          box([4.4, 1.0, 3.2], [2.2, 17.0, 1.0], ROCK3, yaw=-8.0), box([3.9, 0.4, 2.9], [2.2, 17.7, 1.0], MS[0], yaw=-8.0)]
    return o


def fall_pillar(side):
    """One of the twin carved pillars above the lip (placed at the clifftop, feet sunk 6 studs): a wide stone base, a tall shaft in the cliffs'
    stone tile with three lit cyan diamonds, a capital that overhangs and a moss cap. The pair reads from across the lake."""
    s = side
    return [box([5.0, 6.0, 5.0], [0, -2.0, 0], ROCK4, tile="VerdantRock"), box([4.0, 3.0, 4.0], [0, 1.5, 0], ROCK3, tile="VerdantRock"), box([3.0, 8.0, 3.0], [0, 7.0, 0], ROCK, tile="VerdantRock", yaw=4.0 * s),
            box([2.6, 6.0, 2.6], [0, 14.0, 0], ROCK2, tile="VerdantRock", yaw=-3.0 * s), box([4.4, 1.2, 4.4], [0, 17.6, 0], ROCK3, yaw=-8.0 * s), box([3.5, 0.6, 3.5], [0, 18.5, 0], MS[1], yaw=-8.0 * s), box([2.2, 0.5, 2.2], [0.2 * s, 19.0, 0], MS[2], yaw=14.0), box([0.4, 1.8, 0.4], [1.9 * s, 17.4, 1.8], MS[0]),
            box([1.3, 1.3, 0.25], [0, 8.0, 1.6], GLOW, neon=True, roll=45.0), box([0.55, 0.55, 0.3], [0, 8.0, 1.62], ROCK3, roll=45.0),
            box([1.0, 1.0, 0.25], [0, 4.0, 2.1], GLOW, neon=True, roll=45.0), box([1.1, 1.1, 0.25], [0, 14.0, 1.4], GLOW, neon=True, roll=45.0), box([1.3, 1.3, 0.25], [1.6 * -s, 8.0, 0], GLOW, neon=True, yaw=90.0, roll=45.0)]



# --- Stream Bend rebuild (closeout): the Lean prototype (supplied study, 75 parts) fitted to the real opening ---------------------------------------
# The terrain's own sheet (world.falls: 12 studs wide, 24 tall, the animated water tile) stays the water. The first pass stacked opaque blue
# panels in front of it; this pass dresses it instead: a divider rock that makes two streams, visible rock lips with a water curl, two ledges,
# pale rill streaks that slide down the sheet (client: data/FallFlow), foam that bobs at the plunge, rune markers that frame the pool from the
# banks, eight stepping stones that form a dry route from the east lawn to the plunge pool, a glint on the first one, shallows, sand and berry bushes.
# FALL_STYLE "stacked" selects the first-pass frame (fall_frame, the stacked panels) again; both are kept.
FALL_STYLE = "bend"
LIPW, RILLC, SANDC = "79E4EA", "89EAF4", ("DCCB9E", "C9B88C")
BEND_STEPS = ((180.9, -177.4, 10.0, "A"), (178.3, -179.1, -8.0, "B"), (175.8, -180.8, 14.0, "A"), (173.5, -182.8, -12.0, "B"),
              (172.2, -185.3, 6.0, "A"), (173.6, -187.6, -14.0, "B"), (176.0, -188.0, 9.0, "A"), (178.5, -187.2, -5.0, "B"))   # world x, z, yaw, tone
STEP_SIZE = (3.6, 3.2)      # stone footprint (the prototype's 5.2 x 5 compressed to fit the 12-stud opening)
STEP_TOP = 0.48             # every stone's top over the pool surface: the joins differ by 0
BEND_MARKERS = ((167.6, -181.0, 8.0), (184.6, -177.2, -9.0))   # world x, z, yaw: the rune markers, one each side, outside the sheet's silhouette from the lane
BUSH_SPOTS = ((194.0, -169.0), (160.0, -172.0), (162.0, -163.0))   # low berry bushes on dry flat ground (3 x 3 cells, none water or path), checked in apply


def _hang(x, ytop, z, ln, k, w=0.26):
    return box([w, ln, w], [x, ytop - ln / 2, z], MS[k % 3], nocast=True)


def bend_frame():
    """Local frame as fall_frame (z = 0 the sheet plane, +Z open side, y = the pool's surface, lip at 24). No water panels: the terrain's sheet
    is the water. Two streams (main x -6..0.4, right x 2.4..6), a divider rock between them, rock lips with a water curl, two ledges."""
    o = [box([6.4, 0.45, 2.1], [-2.8, 24.05, 1.05], LIPW), box([3.6, 0.45, 2.0], [4.2, 24.05, 1.0], LIPW)]
    # the divider: three turned, narrowing blocks, a moss cap, an apron stone at the foot
    o += [box([2.2, 9.7, 2.4], [1.4, 3.85, 1.55], ROCK2, yaw=4.0), box([2.0, 7.8, 2.2], [1.35, 12.6, 1.5], STONE[0], yaw=-5.0), box([1.9, 7.6, 2.0], [1.45, 20.3, 1.4], ROCK3, yaw=7.0),
          box([2.8, 0.5, 2.6], [1.45, 24.35, 1.4], MS[1], yaw=7.0, nocast=True), box([1.5, 0.4, 1.3], [1.6, 24.8, 1.4], MS[2], yaw=-9.0, nocast=True),
          box([3.4, 1.8, 3.0], [1.4, -0.1, 2.5], STONE[1], yaw=10.0)]
    # lip stones either side at the top (they sit against the cliff behind the sheet), with moss caps and hanging moss
    o += [box([2.8, 1.1, 2.4], [-7.0, 24.4, 0.7], STONE[0], yaw=6.0), box([3.2, 0.45, 2.8], [-7.0, 25.15, 0.7], MS[0], yaw=6.0, nocast=True),
          ]
    o += [_hang(-8.0, 23.85, 1.5, 4.2, 0), _hang(-6.1, 23.85, 1.6, 2.8, 1), _hang(0.8, 24.1, 2.45, 2.6, 1), _hang(2.1, 24.1, 2.45, 3.4, 2)]
    # two ledges that break the streams into tiers, each with a moss cap and a drip
    o += [box([3.6, 0.9, 2.4], [-3.2, 11.0, 1.2], STONE[1], yaw=5.0), box([3.0, 0.4, 2.0], [-3.2, 11.65, 1.2], MS[1], yaw=5.0, nocast=True), _hang(-4.4, 10.55, 2.3, 1.8, 0),
          box([3.4, 0.9, 2.2], [4.0, 16.0, 1.2], STONE[2], yaw=-6.0), box([2.9, 0.4, 1.8], [4.0, 16.65, 1.2], MS[0], yaw=-6.0, nocast=True), _hang(3.0, 15.55, 2.3, 2.2, 2)]
    # wet boulders at the foot of the main stream and a low stone beside the divider
    o += [box([2.6, 1.6, 2.2], [-5.4, -0.2, 3.4], STONE[0], yaw=20.0), box([1.6, 0.35, 1.3], [-5.4, 0.65, 3.4], MS[1], yaw=20.0, nocast=True),
          box([1.4, 0.9, 1.3], [4.3, -0.35, 3.9], WET, yaw=35.0)]
    # ripple lines on the pool
    for k, (x, z, w, yw) in enumerate(((-1.5, 8.0, 3.4, 4.0), (2.8, 9.4, 2.6, -8.0), (-4.2, 10.6, 2.8, 10.0), (0.6, 11.8, 3.0, -3.0))):
        o.append(box([w, 0.07, 0.2], [x, 0.04, z], FOAM, yaw=yw, nocast=True))
    return o


def bend_rills():
    """Pale streaks on the face of the sheet (z 0.62, the sheet's front face is at 0.5), authored at staggered heights; the client slides each
    one down the sheet and wraps it (data/FallFlow; at rest they stand as authored). All inside the sheet: x -6..6, y 0..24."""
    o = []
    for k, (x, y, ln, w) in enumerate(((-5.3, 21.0, 5.0, 0.5), (-3.9, 14.5, 4.0, 0.36), (-2.6, 18.5, 5.0, 0.5), (-1.2, 9.5, 4.0, 0.36), (-0.3, 4.5, 3.6, 0.3), (3.3, 17.5, 4.5, 0.4), (5.0, 10.0, 4.0, 0.36))):
        o.append(box([w, ln, 0.16], [x, y, 0.62], RILLC if k % 2 == 0 else FOAM, nocast=True))
    return o


def bend_foam():
    """Foam at the plunge: chunks on the water that the client bobs (data/FallFlow). Pale blocks, the largest 8 studs, none over 0.9 tall."""
    return [box([8.0, 0.9, 2.8], [-2.4, 0.35, 1.7], FOAM, yaw=4.0), box([3.6, 0.8, 2.4], [3.8, 0.3, 2.0], FOAM, yaw=-8.0), box([2.2, 0.7, 1.6], [-6.2, 0.25, 3.0], FOAM, yaw=25.0),
            box([2.0, 0.6, 1.5], [0.9, 0.3, 3.7], MIST, yaw=40.0), box([1.8, 0.6, 1.4], [-3.6, 0.25, 4.1], MIST, yaw=-30.0), box([1.6, 0.5, 1.3], [5.0, 0.25, 3.4], FOAM, yaw=12.0)]


def bend_marker(side):
    """The prototype's rune marker (plinth, stone, crown, moss, carved diamond with a lit rune), compressed 0.85 and with a second diamond on the inner side
    so it reads from the pool as well as from the lane. Stands on the bank; the carved face is local +Z."""
    s = side
    return [box([2.8, 0.8, 2.8], [0, 0.1, 0], "485B68", collide=True), box([2.0, 3.0, 2.0], [0, 2.0, 0], "9DA698", collide=True, yaw=2.0 * s), box([2.6, 0.5, 2.6], [0, 3.75, 0], "556775", yaw=-3.0 * s),
            box([2.8, 0.28, 2.8], [0, 4.1, 0], MS[1], yaw=-3.0 * s, nocast=True), box([1.1, 1.1, 0.16], [0, 2.1, 1.04], "345468", roll=45.0), box([0.7, 0.7, 0.14], [0, 2.1, 1.1], GLOW, neon=True, roll=45.0),
            box([0.16, 1.0, 1.0], [-1.04 * s, 2.0, 0], "345468"), box([0.14, 0.6, 0.6], [-1.1 * s, 2.0, 0], GLOW, neon=True), box([0.9, 0.5, 0.7], [1.3 * s, -0.1, 0.9], MS[0], yaw=25.0, nocast=True)]


def bend_step(tone, glint=False):
    """One stepping stone: a block from 2.5 below the pool surface (the pool bed is 0.75 or 1.75 under it, so the block stands on the bed) up to STEP_TOP
    above it, so every stone's top is level. The first one (`glint`) carries a cluster of cyan crystal shards."""
    w, d = STEP_SIZE
    h = 2.5 + STEP_TOP
    c = "939C90" if tone == "A" else "B9B49A"
    o = [box([w, h, d], [0, -2.5 + h / 2, 0], c, collide=True), box([1.5, 0.1, 1.1], [0.6, STEP_TOP + 0.04, 0.3], MS[0] if tone == "A" else "D9D2B0", nocast=True, yaw=15.0), box([0.5, 0.18, 0.4], [-1.2, STEP_TOP + 0.08, -0.7], ROCK4, nocast=True, yaw=30.0)]
    if glint:
        o += [box([0.55, 1.3, 0.55], [-0.3, STEP_TOP + 0.65, 0.1], GLOW, neon=True, yaw=20.0), box([0.34, 1.9, 0.34], [-0.25, STEP_TOP + 0.95, 0.15], GLOW, neon=True, yaw=40.0), box([0.3, 0.7, 0.3], [0.5, STEP_TOP + 0.35, -0.3], GLOW, neon=True, yaw=10.0)]
    return o


def bend_rib(side):
    """Low relief hugging the walls of the opening (name starts with R19CRib so the cliff-relief rule counts it): the left one rises 7 studs against the cliff
    on the shelf beside the pool, the right one is two low steps at the water's edge. Neither reaches into the sheet (x -6..6): the water stays open."""
    if side < 0:
        return [box([1.7, 4.6, 2.2], [-7.2, 1.3, 2.0], ROCK, yaw=3.0), box([1.5, 3.2, 2.0], [-7.3, 5.2, 2.2], STONE[0], yaw=-4.0), box([2.2, 0.45, 2.4], [-7.25, 7.0, 2.2], MS[0], yaw=-4.0, nocast=True),
                box([2.0, 1.4, 2.2], [-6.6, -0.3, 4.7], STONE[1], yaw=18.0), box([1.5, 0.3, 1.6], [-6.6, 0.6, 4.7], MS[1], yaw=18.0, nocast=True), _hang(-8.0, 6.75, 2.7, 3.2, 1), _hang(-6.8, 6.75, 2.9, 2.2, 2)]
    return [box([1.8, 2.8, 2.2], [5.0, 0.4, 6.0], ROCK2, yaw=-8.0), box([2.2, 0.4, 2.6], [5.0, 1.95, 6.0], MS[2], yaw=-8.0, nocast=True), box([1.6, 1.6, 1.8], [4.5, -0.2, 8.4], STONE[2], yaw=15.0),
            box([1.2, 0.3, 1.4], [4.5, 0.75, 8.4], MS[0], yaw=15.0, nocast=True)]


def berry_bush():
    """A low berry bush that sits on the ground: a wide base, a narrower mid layer, a crown, five berries pressed against the leaves, two root stones."""
    L = LEAF["B"]
    return [box([2.2, 0.9, 1.9], [0, 0.35, 0], L[0], yaw=10.0), box([1.7, 0.8, 1.5], [0.1, 1.15, 0.05], L[1], yaw=-14.0), box([1.1, 0.6, 1.0], [-0.1, 1.8, 0], L[2], yaw=25.0),
            box([0.3, 0.3, 0.3], [0.8, 0.7, 1.0], "D8445C", nocast=True), box([0.3, 0.3, 0.3], [-0.7, 1.3, 0.8], "B8365C", nocast=True), box([0.3, 0.3, 0.3], [0.45, 1.45, 0.78], "D8445C", nocast=True),
            box([0.3, 0.3, 0.3], [-1.1, 0.55, 0.3], "7A3FA0", nocast=True), box([0.3, 0.3, 0.3], [1.0, 1.0, -0.8], "B8365C", nocast=True),
            box([0.9, 0.35, 0.7], [1.2, 0.0, 0.5], ROCK3, yaw=20.0), box([0.6, 0.3, 0.5], [-1.2, 0.0, -0.4], ROCK, yaw=-30.0)]


def shore_sand(v):
    """Where dry bank meets the pool: a pale sand patch, a darker wet edge and pebbles; v varies the shapes."""
    return [box([3.4, 0.2, 2.4], [0, 0.1, 0], SANDC[0], yaw=12.0 * v), box([2.0, 0.22, 1.4], [1.1, 0.11, 1.1], SANDC[1], yaw=-20.0 + 8 * v), box([0.6, 0.3, 0.45], [-1.2, 0.15, 0.6], ROCK3, yaw=30.0),
            box([0.45, 0.25, 0.4], [0.3, 0.14, -0.8], ROCK, yaw=-10.0), box([0.5, 0.25, 0.4], [1.6, 0.14, -0.3], ROCK4, yaw=50.0)]


def shallows(v):
    """A pale sand bar just under the pool surface (the water is translucent, so the shallows brighten toward the bank): its top 0.12 below the surface,
    its foot below the bed (the bed is 0.75 or 1.75 under the surface)."""
    return [box([3.6, 1.9, 2.8], [0, -1.1, 0], "BFCDA0", yaw=15.0 * v), box([2.0, 1.7, 1.6], [1.4, -1.0, 0.9], "A9C29A", yaw=-20.0)]



def vine_arch():
    """The camp-side garden arch rebuilt (the VineArch was two thin posts under one lime bar): two tapering stone posts on sunk footings, a
    stepped lintel, three leaf masses each of three offset blocks in calm greens (no leaf face over 3.4 studs), hanging vines and a few
    petals. Posts at x = +-3.6 so the opening stays 6 studs wide."""
    L = LEAF["B"]
    o = []
    for s in (-1, 1):
        x = 3.6 * s
        o += [box([2.6, 1.2, 2.6], [x, -0.2, 0], ROCK4, tile="VerdantRock", yaw=8.0 * s), box([1.8, 2.8, 1.8], [x, 1.8, 0], ROCK, collide=True, tile="VerdantRock", yaw=-4.0 * s),
              box([1.4, 2.6, 1.4], [x, 4.4, 0], ROCK2, collide=True, tile="VerdantRock", yaw=6.0 * s), box([2.0, 0.5, 2.0], [x, 5.95, 0], ROCK3, yaw=-10.0 * s),
              box([0.9, 0.7, 0.8], [x + 0.9 * s, 0.2, 1.2], MS[0], yaw=25.0)]
    o += [box([8.8, 0.7, 1.5], [0, 6.5, 0], ROCK3, yaw=1.0), box([7.0, 0.6, 1.2], [0.2, 7.1, 0], ROCK2, yaw=-1.5)]
    for k, cx in enumerate((-2.9, 0.1, 2.9)):
        o += [box([3.4, 0.8, 1.9], [cx, 7.7, 0.1], L[k % 3], yaw=8.0 * (k - 1)), box([2.6, 0.7, 1.5], [cx + 0.2, 8.4, 0], L[(k + 1) % 3], yaw=-14.0 + 9 * k), box([1.5, 0.6, 1.0], [cx - 0.1, 9.0, 0.1], L[(k + 2) % 3], yaw=30.0)]
    for vx, ln in ((-3.8, 2.6), (-1.6, 3.2), (0.9, 2.0), (3.2, 2.9)):
        o.append(box([0.2, ln, 0.2], [vx, 6.2 - ln / 2, 0.8], MS[(int(vx * 3)) % 3]))
    o += [box([0.5, 0.2, 0.4], [-2.0, 6.0, 0.9], "F2A0C4", roll=28.0), box([0.5, 0.2, 0.4], [1.8, 5.6, 0.9], "FFC8DC", roll=-30.0)]
    return o


def mushroom(stem, H, cap, stemc, capc, gill, spot):
    """A giant mushroom tree: root collar with two fins, a stem that tapers in three steps, a darker gill underside in two steps, a cap of three
    stepped layers and a knob, cream spots. `cap` is the cap's widest side, `capc` its three colours, `stemc` the stem's two."""
    st = stem
    o = [box([st * 1.9, 1.0, st * 1.9], [0, 0.5, 0], stemc[0], yaw=12.0), box([st * 1.7, 0.6, 0.8], [st * 0.8, 0.3, 0.3], stemc[0], yaw=25.0), box([0.8, 0.6, st * 1.5], [-0.3, 0.3, -st * 0.7], stemc[0], yaw=-8.0),
         box([st * 1.25, H * 0.42, st * 1.25], [0, 1.0 + H * 0.21, 0], stemc[1], collide=True, yaw=4.0), box([st * 1.0, H * 0.32, st * 1.0], [0.05, 1.0 + H * 0.58, 0], stemc[0], yaw=-6.0),
         box([st * 0.8, H * 0.26, st * 0.8], [0.1, 1.0 + H * 0.87, 0], stemc[1], yaw=9.0)]
    y = 1.0 + H
    o += [box([cap * 0.55, 0.5, cap * 0.55], [0, y + 0.25, 0], gill, yaw=15.0), box([cap * 0.82, 0.5, cap * 0.82], [0, y + 0.7, 0], gill, yaw=-8.0)]
    o += [box([cap, 0.9, cap], [0, y + 1.3, 0], capc[0], yaw=0.0), box([cap * 0.8, 1.1, cap * 0.8], [0, y + 2.2, 0], capc[1], yaw=18.0), box([cap * 0.5, 0.9, cap * 0.5], [0, y + 3.1, 0], capc[2], yaw=40.0), box([cap * 0.2, 0.7, cap * 0.2], [0, y + 3.8, 0], capc[1], yaw=10.0)]
    o += [box([cap * 0.12, 0.25, cap * 0.12], [cap * 0.3, y + 2.8, cap * 0.2], spot), box([cap * 0.1, 0.25, cap * 0.1], [-cap * 0.25, y + 2.7, cap * 0.1], spot), box([cap * 0.1, 0.25, cap * 0.1], [cap * 0.05, y + 3.5, -cap * 0.2], spot)]
    return o


def blue_stone():
    return [box([2.6, 0.5, 2.1], [0, 0.15, 0], ROCK2, yaw=10.0), box([0.9, 0.12, 0.9], [0, 0.42, 0], GLOW, neon=True, roll=0.0, yaw=45.0), box([0.4, 0.14, 0.4], [0, 0.43, 0], ROCK3, yaw=45.0)]


# --- recipes -------------------------------------------------------------------------------------------------------------------------------
RECIPES = {}
for _k, (_T, _r, _c, _l) in {"A": (4.6, 4.2, LEAF["A"], 0.0), "B": (3.6, 5.0, LEAF["B"], 4.0), "C": (6.2, 3.6, LEAF["B"], -3.0), "D": (4.2, 4.4, LEAF["D"], 2.0), "E": (5.0, 4.0, LEAF["C"], 0.0)}.items():
    RECIPES["R19CTreeBroad" + _k] = {"boxes": tree_broad(_T, _r, _c, _l)}
for _k, (_H, _R, _c) in {"A": (9.0, 3.3, LEAF["A"]), "B": (12.0, 2.6, LEAF["B"]), "C": (7.0, 3.0, LEAF["C"])}.items():
    RECIPES["R19CTreeConifer" + _k] = {"boxes": tree_conifer(_H, _R, _c)}
for _k, (_T, _r, _c, _l) in {"A": (7.0, 3.8, LEAF["B"], 9.0), "B": (6.0, 3.4, LEAF["A"], -11.0), "C": (8.0, 3.6, LEAF["C"], 7.0), "D": (6.5, 3.6, LEAF["D"], -8.0)}.items():
    RECIPES["R19CTreeLean" + _k] = {"boxes": tree_lean(_T, _r, _c, _l)}
for _v in range(3):
    RECIPES["R19CRockCluster%d" % _v] = {"boxes": rock_cluster(_v)}
for _v in range(2):
    RECIPES["R19CRockOutcrop%d" % _v] = {"boxes": rock_outcrop(_v)}
for _H in (4, 6, 9):
    for _s in "ABC":
        RECIPES["R19CCliffFoot%d%s" % (_H, _s)] = {"boxes": cliff_foot(float(_H), _s)}
for _H in (12, 18, 26):
    for _v in range(2):
        RECIPES["R19CRib%d%s" % (_H, "AB"[_v])] = {"boxes": cliff_rib(float(_H), _v)}
for _H in (10, 14, 20, 28):
    for _v in range(2):
        RECIPES["R19CRibHeavy%d%s" % (_H, "AB"[_v])] = {"boxes": cliff_rib_heavy(float(_H), _v)}
for _v in range(3):
    RECIPES["R19CClover%d" % _v] = {"boxes": cover_clover(_v)}
    RECIPES["R19CFern%d" % _v] = {"boxes": cover_fern(_v)}
    RECIPES["R19CTall%d" % _v] = {"boxes": cover_tall(_v)}
    RECIPES["R19CEdge%d" % _v] = {"boxes": edge_pebbles(_v % 2)}
    RECIPES["R19CWetStones%d" % _v] = {"boxes": wet_stones(_v)}
RECIPES["R19CReeds0"] = {"boxes": reeds(0)}
RECIPES["R19CReeds1"] = {"boxes": reeds(1)}
RECIPES["R19CDriftPink"] = {"boxes": drift("F2A0C4", "FFC8DC", "F08AB8")}
RECIPES["R19CDriftViolet"] = {"boxes": drift("B39CE8", "D6C6FA", "9C80DC")}
RECIPES["R19CDriftGold"] = {"boxes": drift("F6D26A", "FFF0B8", "F2B84A")}
RECIPES["R19CFallFrame"] = {"boxes": fall_frame() if FALL_STYLE == "stacked" else bend_frame()}
if FALL_STYLE == "bend":
    RECIPES["R19CFallRills"] = {"boxes": bend_rills()}
    RECIPES["R19CFallFoam"] = {"boxes": bend_foam()}
    RECIPES["R19CRibBendL"] = {"boxes": bend_rib(-1)}
    RECIPES["R19CRibBendR"] = {"boxes": bend_rib(1)}
    RECIPES["R19CFallMarkerL"] = {"boxes": bend_marker(-1)}
    RECIPES["R19CFallMarkerR"] = {"boxes": bend_marker(1)}
    RECIPES["R19CStepA"] = {"boxes": bend_step("A")}
    RECIPES["R19CStepB"] = {"boxes": bend_step("B")}
    RECIPES["R19CStepGlint"] = {"boxes": bend_step("A", glint=True)}
    RECIPES["R19CBerryBush"] = {"boxes": berry_bush()}
    for _v in range(2):
        RECIPES["R19CShoreSand%d" % _v] = {"boxes": shore_sand(_v)}
        RECIPES["R19CShallows%d" % _v] = {"boxes": shallows(_v)}
RECIPES["R19CFallPillarL"] = {"boxes": fall_pillar(-1)}
RECIPES["R19CFallPillarR"] = {"boxes": fall_pillar(1)}
RECIPES["R19CLanternPink"] = {"boxes": lantern_flower("F2A0C4", "FFC8DC", "FFD27A")}
RECIPES["R19CLanternViolet"] = {"boxes": lantern_flower("B39CE8", "D6C6FA", "FFD27A")}
RECIPES["R19CBurrow"] = {"boxes": burrow()}
RECIPES["R19CVineArch"] = {"boxes": vine_arch()}
RECIPES["R19CMushStarA"] = {"boxes": mushroom(1.9, 8.0, 8.8, ("A78FD4", "B49ADC"), ("8A3FC0", "B45BE0", "D07CF0"), "6A4AA6", "F2DDFB")}
RECIPES["R19CMushStarB"] = {"boxes": mushroom(1.9, 8.0, 8.8, ("A78FD4", "B49ADC"), ("4A4FC0", "6A5BE6", "8E86F5"), "5A4A9A", "F2DDFB")}
RECIPES["R19CMushGiantA"] = {"boxes": mushroom(3.6, 22.0, 21.0, ("B49ADC", "C7B0E8"), ("8A3FC0", "B45BE0", "D07CF0"), "6A4AA6", "F2DDFB")}
RECIPES["R19CMushGiantB"] = {"boxes": mushroom(3.6, 22.0, 21.0, ("B49ADC", "C7B0E8"), ("4A3FC0", "6A5BE6", "8E86F5"), "5A4A9A", "F2DDFB")}
RECIPES["R19CBlueStone"] = {"boxes": blue_stone()}

# footings: one recipe per landmark, sized from that landmark's own recipe
FOOTED = ("RuinArch19B", "VineArch19B", "RockArch19B", "RootArch19B", "ShrineGate19B", "CreekSpring", "CreekRelief", "GladeGate", "FoxDen", "ShrineTemple", "RuinWall", "LookoutRail")


def _sources():
    from w1 import RECIPES as w1
    from w1_r19 import RECIPES as w19
    out = dict(w1)
    out.update(w19)
    try:
        import w1_dress
        out.update(w1_dress.RECIPES)
    except Exception:
        pass
    out.update(_B)
    return out


_SRC = _sources()
FOOT_NAMES = {}
for _n in FOOTED:
    if _n in _SRC:
        _bx = _SRC[_n]["boxes"]
        _x0, _x1 = min(b["at"][0] - b["size"][0] / 2 for b in _bx), max(b["at"][0] + b["size"][0] / 2 for b in _bx)
        _z0, _z1 = min(b["at"][2] - b["size"][2] / 2 for b in _bx), max(b["at"][2] + b["size"][2] / 2 for b in _bx)
        _h = max(b["at"][1] + b["size"][1] / 2 for b in _bx)
        RECIPES["R19CFoot" + _n] = {"boxes": footing(_x0, _x1, _z0, _z1, _h, _n)}
        FOOT_NAMES[_n] = "R19CFoot" + _n

RESTYLE = ("Bramble", "RootLedge", "VioletRock", "VioletRockB", "RootArch19B", "GladeGate", "CreekRelief", "CreekSpring", "RockArch19B", "ShrineGate19B", "RuinArch19B", "Undergrowth",
           "UndergrowthGlow", "MossDrape", "WallMoss", "PetalBed", "PetalBedViolet", "CyanCrystals", "FoxDen", "HollowLog", "Cairn", "TrailSign", "TrailSignGold", "LoopSign")
RESTYLED = {}
HEADED = sorted(n for n, r in _SRC.items() if find_heads(r["boxes"]))   # recipes with a cube-on-a-stick head: all restyled with the lantern head
for _n in tuple(RESTYLE) + tuple(h for h in HEADED if h not in RESTYLE):
    if _n in _SRC:
        _bx = restyle(unplate(copy.deepcopy(_SRC[_n]["boxes"])))
        if _n in ("CreekSpring", "CreekRelief"):
            _bx = chunk(_bx)
        if _bx != _SRC[_n]["boxes"]:
            RECIPES["R19CS" + _n] = dict(_SRC[_n], boxes=_bx)
            RESTYLED[_n] = "R19CS" + _n

def prune_inside(boxes):
    """Hidden-part consolidation: a box that lies wholly inside another upright box (neither turned nor rolled, the outer one at least as solid)
    can never be seen; it is dropped. Returns the kept boxes."""
    def aabb(b):
        return [(b["at"][k] - b["size"][k] / 2, b["at"][k] + b["size"][k] / 2) for k in range(3)]
    keep = []
    for i, b in enumerate(boxes):
        hidden = False
        if not (b.get("yaw") or b.get("roll") or b.get("neon")):
            ab = aabb(b)
            for j, c in enumerate(boxes):
                if i == j or c.get("yaw") or c.get("roll") or c.get("neon") or (b.get("collide") and not c.get("collide")):
                    continue
                ac = aabb(c)
                if all(ac[k][0] <= ab[k][0] + 1e-6 and ab[k][1] <= ac[k][1] + 1e-6 for k in range(3)) and (ab != ac or j < i):
                    hidden = True
                    break
        if not hidden:
            keep.append(b)
    return keep


FREED = 0
for _n, _r in RECIPES.items():
    _k = prune_inside(_r["boxes"])
    FREED += len(_r["boxes"]) - len(_k)
    _r["boxes"] = _k

NOCAST_COUNT = sum(_no_small_shadows(r["boxes"]) for r in RECIPES.values())


# --- rules ---------------------------------------------------------------------------------------------------------------------------------
def hr(x, z, salt=0):
    h = (int(round(x * 7)) * 374761393 + int(round(z * 7)) * 668265263 + salt * 2246822519) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    h ^= h >> 16
    return (h & 0xFFFFFF) / 0x1000000


SITE = (-6.0, -4.0, 36.0)       # the crash site's core circle (data/CrashSite): Meadow skips a fixed list of props there, so new names stay out
FALL = (176.0, -192.0)          # the Stream Bend waterfall's sheet (world.falls)

# tuning (the counts below were set against the kit budgets in kit.json, which are not raised)
TREE_SWAP = 0.08        # share of the imported-mesh MeadowTree/B replaced far from camp and paths
TREE_SWAP_NEAR = 0.32    # ... and within NEAR_CAMP studs of the camp or NEAR_PATH of a path (pass 2: where the player looks)
NEAR_CAMP, NEAR_PATH = 150.0, 14.0
FLOWER_KEEP = 0.36      # share of the legacy FlowerPatch that becomes a petal drift (the rest is dropped)
ROCK_SWAP = 0.5         # share of Boulder/MeadowRock/MeadowRockB that becomes a cluster or outcrop
VINE_KEEP = 0.10        # share of CliffVine kept (the cliff-foot recipes carry their own vines and moss)
FOOT_COUNT = 62         # cliff-foot transitions
EDGE_COUNT = 16         # path-edge pebbles and tufts
BANK_COUNT = 22         # reed clumps and wet stones
THIN_BLOOM = 0.36       # share of the 18-box PetalBloom/Violet dropped to pay for the system (budgets are not raised)
DEST_BOX = (130.0, -200.0, 225.0, -110.0)   # the waterfall approach: faces here get heavy relief first
DEST_GAP = 11.0
LANE = (186.0, -108.0, 177.0, -174.0)   # from the Stream Bend path to the pool's near bank
LANE_HALF = 8.0   # half-width of the open sightline from the Stream Bend path to the falls
FAR_THIN = 0.65
REL_COUNT = 18          # tall-face relief ribs (faces of 12 studs and more)
STEP_COUNT = 24         # tufts and stones at the 2-3 stud steps (the lake terraces first)
THIN = {"PetalBloomViolet": 1.0, "BeeHive": 0.5, "MossDrape": 0.65, "WallMoss": 0.6, "PetalBed": 0.5, "PetalBedViolet": 0.5, "Undergrowth": 0.3}
COVER_COUNT = 12        # clover, fern and tall-grass clumps on open lawn


def _near_site(x, z, extra=0.0):
    return math.hypot(x - SITE[0], z - SITE[1]) < SITE[2] + extra


def _pick_tree(world, x, z, s, yaw):
    """Family by context: slim conifers near high ground, leaning old trees by water, broad canopies elsewhere; variant by hash."""
    n, cell = world.n, world.cell
    here = world.height(x, z)
    high = max(world.height(x + dx, z + dz) for dx in (-8, 0, 8) for dz in (-8, 0, 8)) - here >= 6
    wet = any(world.water[world.index_at(x + dx, z + dz)] is not None for dx in (-10, 0, 10) for dz in (-10, 0, 10))
    r = hr(x, z, 5)
    if wet and r < 0.6:
        fam = "R19CTreeLean" + "ABCD"[int(hr(x, z, 6) * 4)]
    elif high and r < 0.65:
        fam = "R19CTreeConifer" + "ABC"[int(hr(x, z, 6) * 3)]
    elif r < 0.55:
        fam = "R19CTreeBroad" + "ABCDE"[int(hr(x, z, 6) * 5)]
    elif r < 0.8:
        fam = "R19CTreeConifer" + "ABC"[int(hr(x, z, 6) * 3)]
    else:
        fam = "R19CTreeLean" + "ABCD"[int(hr(x, z, 6) * 4)]
    sc = round(min(1.35, max(0.9, s * (0.9 + 0.2 * hr(x, z, 7)))), 2)
    return fam, sc, round((yaw + 360 * hr(x, z, 8)) % 360, 1)


def _land(world, x, z):
    idx = world.index_at(x, z)
    return world.water[idx] is None and idx not in world.path_cells and not world.nospawn[idx]


def _find_land(world, x, z, pool, r=14.0):
    best = None
    for dx in range(-int(r), int(r) + 1, 2):
        for dz in range(-int(r), int(r) + 1, 2):
            px, pz = x + dx, z + dz
            if _land(world, px, pz) and abs(world.height(px, pz) - pool) <= 3:
                d = math.hypot(dx, dz)
                if best is None or d < best[0]:
                    best = (d, px, pz)
    return best


TRAIL = ((20, -22), (190, -104), (150, -146), (176, -168))   # camp-side path junction, the Stream Bend trigger, the stream route, the pool bank
TRAIL_EVERY = 11.0


def _walk_ok(world, a, b):
    ia, ib = world.index_at(*world.centre(*a)), world.index_at(*world.centre(*b))
    return abs(world.h[ia] - world.h[ib]) <= 1   # shallow water is walkable ground here, as the generator's own reach() treats it


def _blue_trail(world, pool):
    """Cyan-carved grey stepping stones every ~11 studs along a real walkable route (a breadth-first search over dry columns, a step of at most
    1 stud) from the camp-side junction through the Stream Bend trigger and (150, -146) to the waterfall pool. Each stone stands on its own
    column's top, so none floats or sinks."""
    from collections import deque
    n = world.n

    def cell(x, z):
        i = min(n - 1, max(0, int((x - world.origin) // world.cell)))
        j = min(n - 1, max(0, int((z - world.origin) // world.cell)))
        return i, j

    def nearest_dry(c):
        best = None
        for dj in range(-8, 9):
            for di in range(-8, 9):
                i, j = c[0] + di, c[1] + dj
                if 0 <= i < n and 0 <= j < n and world.water[j * n + i] is None and (best is None or abs(di) + abs(dj) < best[0]):
                    best = (abs(di) + abs(dj), (i, j))
        return best[1]

    pts = []
    cur = nearest_dry(cell(*TRAIL[0]))
    for target in TRAIL[1:]:
        goal = nearest_dry(cell(*target))
        prev = {cur: None}
        q = deque([cur])
        while q and goal not in prev:
            c = q.popleft()
            for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1), ):
                nx = (c[0] + di, c[1] + dj)
                if 0 <= nx[0] < n and 0 <= nx[1] < n and nx not in prev and _walk_ok(world, c, nx):
                    prev[nx] = c
                    q.append(nx)
        if goal not in prev:
            continue
        seg = []
        c = goal
        while c is not None:
            seg.append(c)
            c = prev[c]
        pts += seg[::-1]
        cur = goal
    out, run, last = [], 0.0, None
    for k, c in enumerate(pts):
        x, z = world.centre(*c)
        if last is not None:
            run += math.hypot(x - last[0], z - last[1])
        last = (x, z)
        if world.water[c[1] * n + c[0]] is not None:
            continue
        if k == 0 or run >= TRAIL_EVERY:
            run = 0.0
            out.append(("R19CBlueStone", round(x, 2), float(world.h[c[1] * n + c[0]]), round(z, 2), round(hr(x, z, 61) * 40 - 20 + 90 * (k % 2), 1), 1.0))
    return out



def _bank_cells(world, x0, z0, x1, z1, pool):
    """Dry, unpathed cells (their centres) in the box that touch the pool's water (not the sea): (x, z, water side dx, dz)."""
    c = world.cell
    out = []
    z = z0 + c / 2
    while z <= z1:
        x = x0 + c / 2
        while x <= x1:
            idx = world.index_at(x, z)
            if world.water[idx] is None and idx not in world.path_cells and abs(world.height(x, z) - pool) <= 1:
                for dx, dz in ((c, 0), (-c, 0), (0, c), (0, -c)):
                    wv = world.water[world.index_at(x + dx, z + dz)]
                    if wv is not None and abs(wv - pool) < 0.01:
                        out.append((float(x), float(z), dx, dz))
                        break
            x += c
        z += c
    return out


def _bend_props(world, out, pool):
    """Stream Bend, props only: markers, eight stepping stones (glint on the first), shallows, sand, bushes, reeds and rock clusters on the real banks.
    Earlier scatter that stands where these go is dropped first (it is counted in the report). The terrain is untouched."""
    new = []
    fx, fz = FALL
    out = [p for p in out if not (p[0].startswith("R19CRibHeavy") and math.hypot(p[1] - fx, p[3] - fz - 4.0) < 10.0)]   # the heavy ribs on both walls of the opening stood in the water
    new += [("R19CRibBendL", fx, pool, fz, 0.0, 1.0), ("R19CRibBendR", fx, pool, fz, 0.0, 1.0)]
    for (x, z, yaw), nm in zip(BEND_MARKERS, ("R19CFallMarkerL", "R19CFallMarkerR")):
        new.append((nm, x, float(world.top(x, z)), z, yaw, 1.0))
    for k, (x, z, yaw, tone) in enumerate(BEND_STEPS):
        new.append(("R19CStepGlint" if k == 0 else "R19CStep" + tone, x, pool, z, yaw, 1.0))
    taken = [(p[1], p[3], 2.2) for p in new]
    taken += [(fx - 4.0, fz + 3.0, 7.0)]       # the plunge: foam, boulders and the divider's apron
    free = lambda x, z, r: all(math.hypot(x - tx, z - tz) >= r + tr for tx, tz, tr in taken)
    bank = [c for c in _bank_cells(world, 160, -190, 192, -162, pool) if free(c[0], c[1], 1.0)]
    bank.sort(key=lambda c: math.hypot(c[0] - 178, c[1] + 180) + 14 * hr(c[0], c[1], 71))
    # shallows: water cells next to the bank, a bar of pale sand under the surface (spaced 6 studs)
    nsh = 0
    for x, z, dx, dz in bank:
        wx, wz = x + dx, z + dz
        if nsh < 5 and free(wx, wz, 2.4) and world.water_bottom[world.index_at(wx, wz)] is None and world.height(wx, wz) <= 3:
            new.append(("R19CShallows%d" % (nsh % 2), wx, pool, wz, round(hr(wx, wz, 72) * 60 - 30, 1), 1.0))
            taken.append((wx, wz, 2.0))
            nsh += 1
    # sand patches where the bank is flat and dry, spaced
    nsa = 0
    for x, z, dx, dz in bank:
        if nsa < 4 and free(x, z, 1.8):
            new.append(("R19CShoreSand%d" % (nsa % 2), x, float(world.height(x, z)), z, round(hr(x, z, 73) * 360, 1), 1.0))
            taken.append((x, z, 1.8))
            nsa += 1
    # reeds and wet stones at the edge, rock clusters a little back, low berry bushes on the lawn
    nre = 0
    for x, z, dx, dz in bank:
        if nre < 5 and free(x, z, 1.2):
            new.append((("R19CReeds%d" % int(hr(x, z, 74) * 2)) if nre % 2 == 0 else ("R19CWetStones%d" % int(hr(x, z, 75) * 3)), x, float(world.height(x, z)), z, round(hr(x, z, 76) * 360, 1), 1.0))
            taken.append((x, z, 1.6))
            nre += 1
    nro = 0
    for x, z, dx, dz in bank:
        bx, bz = x - dx * 1.5, z - dz * 1.5
        if nro < 3 and free(bx, bz, 2.4) and _land(world, bx, bz) and abs(world.height(bx, bz) - pool) <= 1.5:
            new.append(("R19CRockCluster%d" % (nro % 3), bx, float(world.height(bx, bz)), bz, round(hr(bx, bz, 77) * 360, 1), 1.0))
            taken.append((bx, bz, 2.6))
            nro += 1
    for bx, bz in BUSH_SPOTS:
        flat = [(dx, dz) for dx in (-1.5, 0, 1.5) for dz in (-1.5, 0, 1.5)]
        ok = all(world.water[world.index_at(bx + dx, bz + dz)] is None and world.index_at(bx + dx, bz + dz) not in world.path_cells and abs(world.height(bx + dx, bz + dz) - pool) <= 1 for dx, dz in flat)
        if ok and free(bx, bz, 1.0):
            new.append(("R19CBerryBush", bx, float(world.height(bx, bz)), bz, round(hr(bx, bz, 78) * 360, 1), 1.0))
            taken.append((bx, bz, 1.6))
    # clear what the new pieces stand on: scatter (never the blue-stone approach, the fall set or the habitat clues) within 2.6 studs of a new prop
    keep = ("R19CBlueStone", "R19CFall", "PawPrints", "CreekSpring", "R19CSCreekSpring", "R19CFootCreekSpring", "TrailSign", "R19CSTrailSign", "R19CRibHeavy")
    foot = [(p[1], p[3], 2.8 if p[0].startswith(("R19CStep", "R19CFallMarker")) else 2.0) for p in new if not p[0].startswith("R19CShallows")]
    out = [p for p in out if p[0].startswith(keep) or all(math.hypot(p[1] - fx_, p[3] - fz_) > r_ for fx_, fz_, r_ in foot)]
    return out + new


def apply(world):
    """Swap and add props by rule; the terrain is untouched."""
    out = []
    n0 = world.n
    swap_paths = [world.centre(i % n0, i // n0) for i in sorted(world.path_cells)][::4]
    MUSH = {"StarCap": "R19CMushStarA", "StarCapB": "R19CMushStarB", "GiantCap": "R19CMushGiantA", "GiantCapB": "R19CMushGiantB"}
    for p in world.props:
        name, x, y, z, yaw, s = p
        r = hr(x, z, 1)
        near = math.hypot(x, z) < NEAR_CAMP or any(abs(x - px) < NEAR_PATH and abs(z - pz) < NEAR_PATH and math.hypot(x - px, z - pz) < NEAR_PATH for px, pz in swap_paths)
        if name in MUSH:
            out.append((MUSH[name], x, y, z, yaw, s))
        elif name in ("VineArch19B", "VineArch"):
            out.append(("R19CVineArch", x, y, z, yaw, s))
        elif name in THIN and r < THIN[name]:
            continue    # pass 3: a share of the costly 19B undergrowth and wall drapes is dropped; the cliff-foot recipes carry the moss now
        elif name == "GlowBulb":
            out.append(("R19CLantern" + ("Pink", "Violet")[int(hr(x, z, 9) * 2)], x, y, z, yaw, round(1.0 + 0.3 * hr(x, z, 5), 2)))
        elif name == "MoopBurrow":
            out.append(("R19CBurrow", x, y, z, yaw, s))
        elif name == "TealTree":
            out.append(("R19CTreeBroadE", x, y, z, yaw, s))
        elif name == "TealTreeB":
            out.append(("R19CTreeLeanC", x, y, z, yaw, s))
        elif name in RESTYLED:
            out.append((RESTYLED[name], x, y, z, yaw, s))
        elif name == "JungleFern":
            out.append(("R19CFern%d" % int(hr(x, z, 4) * 3), x, y, z, yaw, round(1.0 + 0.5 * hr(x, z, 5), 2)))
        elif name == "GiantClover":
            out.append(("R19CClover%d" % int(hr(x, z, 4) * 3), x, y, z, yaw, round(1.0 + 0.5 * hr(x, z, 5), 2)))
        elif name == "BroadLeaf":
            if r >= 0.5:
                out.append(("R19CFern%d" % int(hr(x, z, 4) * 3), x, y, z, yaw, round(1.3 + 0.5 * hr(x, z, 5), 2)))
        elif name in ("MeadowTree", "MeadowTreeB") and r < (TREE_SWAP_NEAR if near else TREE_SWAP):
            fam, sc, yw = _pick_tree(world, x, z, s, yaw)
            out.append((fam, x, y, z, yw, sc))
        elif name in ("WildTree19", "WildTree19B"):
            fam, sc, yw = _pick_tree(world, x, z, s, yaw)
            out.append((fam, x, y, z, yw, sc))
        elif name == "FlowerPatch":
            if r < FLOWER_KEEP and not _near_site(x, z):
                out.append(("R19CDrift" + ("Pink", "Violet", "Gold")[int(hr(x, z, 2) * 3)], x, y, z, yaw, round(0.9 + 0.3 * hr(x, z, 3), 2)))
        elif name in ("Boulder", "MeadowRock", "MeadowRockB") and r < ROCK_SWAP:
            if hr(x, z, 2) < 0.7:
                out.append(("R19CRockCluster%d" % int(hr(x, z, 3) * 3), x, y, z, yaw, round(max(0.8, min(1.3, s * 0.8)), 2)))
            else:
                out.append(("R19CRockOutcrop%d" % int(hr(x, z, 3) * 2), x, y, z, yaw, round(max(0.8, min(1.3, s * 0.8)), 2)))
        elif name == "CliffVine" and r >= VINE_KEEP:
            continue
        elif name in ("PetalBloom", "PetalBloomViolet") and r < THIN_BLOOM:
            continue    # the costly 18-box 19B blooms thin out: the budget goes to the drifts and the transitions
        elif name == "BroadLeaf" and r < 0.2:
            continue
        else:
            out.append(p)
    n, cell = world.n, world.cell
    props_xz = [(p[1], p[3]) for p in out]
    taken = list(props_xz)
    keep = world.desc.get("keepClear", [])

    def free(x, z, gap):
        if any(math.hypot(x - ax, z - az) < ar for ax, az, ar in keep):
            return False
        return all(math.hypot(x - px, z - pz) >= gap for px, pz in taken)

    # cliff feet: every walkable column that stands against a face of 4 or more studs, nearest the camp, the paths, the water first
    path_pts = [world.centre(i % n, i // n) for i in sorted(world.path_cells)][::3]
    cands = []
    for idx in range(n * n):
        if world.water[idx] is not None or idx in world.path_cells or world.nospawn[idx]:
            continue
        i, j = idx % n, idx // n
        best = None
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ii, jj = i + di, j + dj
            if 0 <= ii < n and 0 <= jj < n:
                nb = jj * n + ii
                d = world.h[nb] - world.h[idx]
                if d >= 4 and world.water[nb] is None and (best is None or d > best[0]):
                    best = (d, di, dj)
        if not best:
            continue
        x, z = world.centre(i, j)
        if abs(x) > world.size / 2 - 14 or abs(z) > world.size / 2 - 14:
            continue
        near_camp = max(0.0, 1.0 - math.hypot(x, z) / 140.0)
        dp = min((math.hypot(x - px, z - pz) for px, pz in path_pts), default=99)
        score = near_camp * 3.2 + (0.8 if dp < 16 else 0.0) + (0.5 if any(world.water[world.index_at(x + dx, z + dz)] is not None for dx in (-10, 10) for dz in (-10, 10)) else 0.0) + hr(x, z, 11) * 0.9
        cands.append((score, x, z, best))
    cands.sort(key=lambda c: -c[0])
    placed = 0
    feet: list[tuple[float, float]] = []
    for score, x, z, (d, di, dj) in cands:
        if placed >= FOOT_COUNT:
            break
        gap = 7.5 if math.hypot(x, z) < 120 else 11.0     # a long face near the camp gets relief every 7.5 studs
        if any(math.hypot(x - ax, z - az) < ar for ax, az, ar in keep) or any(math.hypot(x - fx_, z - fz_) < gap for fx_, fz_ in feet):
            continue
        if any(math.hypot(x - px, z - pz) < 2.2 for px, pz in props_xz):
            continue
        H = 9 if d >= 10 else 6 if d >= 7 else 4
        shape = "ABC"[int(hr(x, z, 12) * 3)]
        yaw = round(math.degrees(math.atan2(-di, -dj)) % 360, 1)
        out.append(("R19CCliffFoot%d%s" % (H, shape), round(x, 2), float(world.h[world.index_at(x, z)]), round(z, 2), yaw, 1.0))
        feet.append((x, z))
        placed += 1
    taken += feet

    # destination first (pass 5): every face of 10+ studs inside the waterfall box gets a heavy relief prop, one at most every DEST_GAP studs
    ribs = []
    dest = []
    for idx in range(n * n):
        if world.water[idx] is not None or world.nospawn[idx]:
            continue
        i, j = idx % n, idx // n
        x, z = world.centre(i, j)
        if not (DEST_BOX[0] <= x <= DEST_BOX[2] and DEST_BOX[1] <= z <= DEST_BOX[3]):
            continue
        best = None
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ii, jj = i + di, j + dj
            if 0 <= ii < n and 0 <= jj < n and world.water[jj * n + ii] is None:
                dd = world.h[jj * n + ii] - world.h[idx]
                if dd >= 10 and (best is None or dd > best[0]):
                    best = (dd, di, dj)
        if best:
            dist = math.hypot(x - FALL[0], z - FALL[1] - 8)
            dest.append((-dist + hr(x, z, 81) * 6.0, x, z, best))
    dest.sort(key=lambda c: -c[0])
    for score, x, z, (d, di, dj) in dest:
        if any(math.hypot(x - rx, z - rz) < DEST_GAP for rx, rz in ribs):
            continue
        H = 28 if d >= 28 else 20 if d >= 20 else 14 if d >= 14 else 10
        yaw = round(math.degrees(math.atan2(-di, -dj)) % 360, 1)
        out.append(("R19CRibHeavy%d%s" % (H, "AB"[int(hr(x, z, 82) * 2)]), round(x, 2), float(world.h[world.index_at(x, z)]), round(z, 2), yaw, 1.0))
        ribs.append((x, z))
    taken += ribs
    dest_ribs = list(ribs)

    # tall faces (12+ studs) seen from a path or a landmark: vertical ribs, a recess strip, a ledge with a tuft and talus, one every 12 studs
    big = [(p[1], p[3]) for p in out if p[0].startswith("R19CS") or p[0] in FOOT_NAMES.values() or p[0].startswith("R19CFall")]
    tall = []
    for idx in range(n * n):
        if world.water[idx] is not None or world.nospawn[idx]:
            continue
        i, j = idx % n, idx // n
        best = None
        for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ii, jj = i + di, j + dj
            if 0 <= ii < n and 0 <= jj < n and world.water[jj * n + ii] is None:
                dd = world.h[jj * n + ii] - world.h[idx]
                if dd >= 12 and (best is None or dd > best[0]):
                    best = (dd, di, dj)
        if not best:
            continue
        x, z = world.centre(i, j)
        if abs(x) > world.size / 2 - 14 or abs(z) > world.size / 2 - 14:
            continue
        dp = min([math.hypot(x - px, z - pz) for px, pz in path_pts] + [math.hypot(x - bx, z - bz) for bx, bz in big] + [99])
        if dp > 30:
            continue
        tall.append((max(0.0, 1.0 - math.hypot(x, z) / 200.0) * 2.0 + (1.0 - dp / 30.0) + hr(x, z, 71) * 0.8, x, z, best))
    tall.sort(key=lambda c: -c[0])
    for score, x, z, (d, di, dj) in tall:
        if len(ribs) - len(dest_ribs) >= REL_COUNT:
            break
        if any(math.hypot(x - ax, z - az) < ar for ax, az, ar in keep) or any(math.hypot(x - rx, z - rz) < 12.0 for rx, rz in ribs) or any(math.hypot(x - fx_, z - fz_) < 5.0 for fx_, fz_ in feet):
            continue
        H = 26 if d >= 26 else 18 if d >= 18 else 12
        yaw = round(math.degrees(math.atan2(-di, -dj)) % 360, 1)
        out.append(("R19CRib%d%s" % (H, "AB"[int(hr(x, z, 72) * 2)]), round(x, 2), float(world.h[world.index_at(x, z)]), round(z, 2), yaw, 1.0))
        ribs.append((x, z))
    taken += ribs

    # steps of 2 to 3 studs (the lake terraces, the lawn): tufts and stones where the lower tread meets the riser
    steps = 0
    for idx in range(n * n):
        if steps >= STEP_COUNT:
            break
        if world.water[idx] is not None or idx in world.path_cells:
            continue
        i, j = idx % n, idx // n
        riser = [(di, dj) for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= i + di < n and 0 <= j + dj < n and 2 <= world.h[(j + dj) * n + i + di] - world.h[idx] <= 3]
        if not riser:
            continue
        x, z = world.centre(i, j)
        lake = world.K[idx] in ("moonGrass",)
        if hr(x, z, 51) > (0.12 if lake else 0.025) or _near_site(x, z, 4) or not free(x, z, 5.0):
            continue
        nm = ("R19CEdge%d" % int(hr(x, z, 52) * 3)) if hr(x, z, 53) < 0.5 else ("R19CTall%d" % int(hr(x, z, 54) * 3))
        out.append((nm, round(x, 2), float(world.h[idx]), round(z, 2), round(hr(x, z, 55) * 360, 1), 1.0))
        taken.append((x, z))
        steps += 1

    # path edges: pebbles and worn dirt beside the path, and tufts
    edge = 0
    for k, (px, pz) in enumerate(path_pts):
        if edge >= EDGE_COUNT:
            break
        if hr(px, pz, 21) > 0.35:
            continue
        a = hr(px, pz, 22) * 6.283
        x, z = px + math.cos(a) * 3.4, pz + math.sin(a) * 3.4
        idx = world.index_at(x, z)
        if _land(world, x, z) and not _near_site(x, z, -6) and abs(world.h[idx] - world.height(px, pz)) <= 1 and free(x, z, 5.0):
            nm = ("R19CEdge%d" % int(hr(x, z, 23) * 3)) if hr(x, z, 24) < 0.5 else ("R19CTall%d" % int(hr(x, z, 25) * 3))
            out.append((nm, round(x, 2), float(world.h[idx]), round(z, 2), round(hr(x, z, 26) * 360, 1), 1.0))
            taken.append((x, z))
            edge += 1

    # water banks: reed clumps and wet stones on dry columns that touch water
    bank = 0
    for idx in range(n * n):
        if bank >= BANK_COUNT:
            break
        if world.water[idx] is not None or idx in world.path_cells:
            continue
        i, j = idx % n, idx // n
        if not any(0 <= i + di < n and 0 <= j + dj < n and world.water[(j + dj) * n + i + di] is not None and world.water_kind[(j + dj) * n + i + di] in ("water", "glowWater") for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            continue
        x, z = world.centre(i, j)
        if hr(x, z, 31) > 0.045 or _near_site(x, z) or not free(x, z, 9.0):
            continue
        nm = ("R19CReeds%d" % int(hr(x, z, 32) * 2)) if hr(x, z, 33) < 0.5 else ("R19CWetStones%d" % int(hr(x, z, 34) * 3))
        out.append((nm, round(x, 2), float(world.h[idx]), round(z, 2), round(hr(x, z, 35) * 360, 1), 1.0))
        taken.append((x, z))
        bank += 1

    # open lawn: clover, fern and tall grass clumps where nothing stands
    cover = 0
    rng_i = 0
    while cover < COVER_COUNT and rng_i < 4000:
        rng_i += 1
        x, z = -250 + 500 * hr(rng_i, 3, 41), -250 + 500 * hr(rng_i, 7, 42)
        idx = world.index_at(x, z)
        if not _land(world, x, z) or _near_site(x, z) or world.K[idx] not in ("grass", "meadowB", "lush", "mossGrass", "cloverGrass", "forest") or not free(x, z, 8.0):
            continue
        nm = ("R19CClover", "R19CFern", "R19CTall")[int(hr(x, z, 43) * 3)] + str(int(hr(x, z, 44) * 3))
        out.append((nm, round(x, 2), float(world.h[idx]), round(z, 2), round(hr(x, z, 45) * 360, 1), 1.0))
        taken.append((x, z))
        cover += 1

    # footings and backs for the landmarks (same transform as the landmark)
    foot_of = dict(FOOT_NAMES)
    foot_of.update({RESTYLED[k]: v for k, v in FOOT_NAMES.items() if k in RESTYLED})
    for p in list(out):
        if p[0] in foot_of:
            out.append((foot_of[p[0]], p[1], p[2], p[3], p[4], p[5]))

    # the waterfall: frame, tiers, foam and mist at the sheet; twin pillars on the clifftop; a blue-stone approach; two flanking trees
    fx, fz = FALL
    pool = world.top(fx, fz + 5)
    out.append(("R19CFallFrame", fx, float(pool), fz, 0.0, 1.0))
    if FALL_STYLE == "bend":
        out += [("R19CFallRills", fx, float(pool), fz, 0.0, 1.0), ("R19CFallFoam", fx, float(pool), fz, 0.0, 1.0)]
    for side, name in ((-1, "R19CFallPillarL"), (1, "R19CFallPillarR")):
        best = None
        for dz in range(-12, 4, 2):
            for dx in range(-3, 4, 2):
                px, pz = fx + side * 10 + dx, fz + dz
                idx = world.index_at(px, pz)
                dist = math.hypot(px - (fx + side * 9), pz - (fz - 3))
                if world.water[idx] is None and world.h[idx] >= 20 and (best is None or dist < best[0]):
                    best = (dist, px, pz)
        if best:
            out.append((name, float(best[1]), float(world.height(best[1], best[2])), float(best[2]), 0.0, 1.0))
    out += _blue_trail(world, pool)
    for fam, dx in (("R19CTreeBroadD", -22), ("R19CTreeLeanC", 22)):
        f = _find_land(world, fx + dx, fz + 12, pool, 14)
        if f:
            out.append((fam, f[1], float(world.height(f[1], f[2])), f[2], 20.0, 1.25))
    # open sightline (closeout): nothing stands between the path at Stream Bend and the falls except the blue stones, the fall set and the clue props
    sx0, sz0, sx1, sz1 = LANE
    ddx, ddz = sx1 - sx0, sz1 - sz0
    seg2 = ddx * ddx + ddz * ddz

    def in_lane(px, pz):
        t = max(0.0, min(1.0, ((px - sx0) * ddx + (pz - sz0) * ddz) / seg2))
        return math.hypot(px - (sx0 + t * ddx), pz - (sz0 + t * ddz)) < LANE_HALF

    keepn = ("R19CBlueStone", "R19CFall", "PawPrints", "CreekSpring", "R19CSCreekSpring", "R19CFootCreekSpring", "R19CReeds", "R19CWetStones", "FallMist", "TrailSign", "R19CSTrailSign")
    out = [p for p in out if p[0].startswith(keepn) or not in_lane(p[1], p[3])]
    if FALL_STYLE == "bend":
        out = _bend_props(world, out, float(pool))
    # pass 5: far from the camp and from every path, a share of the decoration is dropped to pay for the heavier relief (budgets are not raised)
    far = ("R19CTree", "R19CDrift", "R19CClover", "R19CFern", "R19CTall", "R19CSUndergrowth", "R19CSPetalBed", "PetalBloom", "R19CSMossDrape", "R19CSWallMoss")
    out = [p for p in out if not (p[0].startswith(far) and hr(p[1], p[3], 91) < FAR_THIN and math.hypot(p[1], p[3]) > 130 and not (DEST_BOX[0] - 20 <= p[1] <= DEST_BOX[2] and DEST_BOX[1] - 20 <= p[3] <= DEST_BOX[3] + 20)
                                                    and all(math.hypot(p[1] - px, p[3] - pz) > 18 for px, pz in path_pts))]
    out = [p for p in out if not (p[0].startswith("R19C") and math.hypot(p[1] + 22.0, p[3]) < 6.5)]   # the tutorial Moop's point stays clear
    world.props = out
    world.camp_cut_late = [p for p in out if p[0].startswith("R19C")]

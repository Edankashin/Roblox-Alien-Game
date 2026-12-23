"""Round 12 ship proposals: one spec per world, pure Python (no bpy), in ROBLOX coordinates.

Units are studs. The origin is the centre of the landing slab's top (CampRenderer `baseTop`), +Y is up, the nose points to -Z
(the camp's spawn faces -Z, the thrusters of the current ship are at +Z). Every primitive belongs to one module (1 to 5, in
data/Modules order) and one colour slot of the prop convention (Body, BodyDark, Accessory, Trim, Glow). `paint=True` marks the
hull's Body slot: the one area the Wardrobe paint recolours and whose bounding box places the decal emblem and the window row.

`python3 tools/ships/specs.py` prints the contract check (no Blender needed). tools/ships/build_ships.py builds and renders.
"""
from __future__ import annotations

import math

# Wardrobe numbers this check mirrors (src/shared/data/Wardrobe.luau; read-only copy, keep in step by hand).
EMBLEM_CELL, EMBLEM_COLS, EMBLEM_ALONG, EMBLEM_HEIGHT_SHARE, EMBLEM_FILL = 0.7, 7, -0.22, 0.5, 0.8
WINDOW_COUNT, WINDOW_W, WINDOW_H, WINDOW_SPACING, WINDOW_HEIGHT_SHARE, WINDOW_ALONG = 3, 1.1, 1.1, 2.2, 0.62, 0.24
PAINT_STRENGTH = 0.55
PAINTS = {"PaintSky": "6EC6FF", "PaintSunset": "FF9A62", "PaintBerry": "C75BD6", "PaintGolden": "FFC83D", "PaintMint": "7FE3B4"}


def box(mod, slot, name, size, at, color, rot=(0, 0, 0), bevel=0.0, taper=None, mat="flat", paint=False):
    """taper = (end, a, b): the face at `end` ('+y', '-z', ...) is scaled by a and b along the two other axes (x before y before z)."""
    return dict(kind="box", mod=mod, slot=slot, name=name, size=size, at=at, color=color, rot=rot, bevel=bevel, taper=taper, mat=mat, paint=paint)


def prism(mod, slot, name, r, h, at, color, axis="y", n=8, r2=None, rot=(0, 0, 0), bevel=0.0, mat="flat", paint=False):
    """An n-sided prism along `axis`: radius r at the - end, r2 at the + end (a frustum when they differ). Radius is to the flats."""
    return dict(kind="prism", mod=mod, slot=slot, name=name, r=r, r2=r if r2 is None else r2, h=h, at=at, color=color, axis=axis, n=n, rot=rot, bevel=bevel, mat=mat, paint=paint)


def ball(mod, slot, name, d, at, color, mat="flat"):
    return dict(kind="ball", mod=mod, slot=slot, name=name, d=d, at=at, color=color, rot=(0, 0, 0), bevel=0.0, mat=mat, paint=False)


def mirror_x(p):
    q = dict(p)
    x, y, z = p["at"]
    rx, ry, rz = p["rot"]
    q["at"] = (-x, y, z)
    q["rot"] = (rx, -ry, -rz)
    q["name"] = p["name"] + "_L"
    p = dict(p)
    p["name"] += "_R"
    return [p, q]


def both(p):
    return mirror_x(p)


# ---------------------------------------------------------------------------------------------------------------- Verdant
def verdant():
    HULL, DARK, TRIM, LEAF = "C8CCD4", "5B6472", "E4E8EE", "6BCB3F"
    P = []
    # 1 Hull Frame: a chubby cream body with a soft snout, a tapered tail and two headlight eyes
    P += [box(1, "Body", "body", (9, 4.5, 14), (0, 2.75, 0), HULL, bevel=0.45, paint=True)]
    P += [box(1, "Body", "nose", (8.2, 3.7, 2.6), (0, 2.6, -8.2), HULL, bevel=0.4, taper=("-z", 0.55, 0.6), paint=True)]
    P += [box(1, "Body", "tail", (8.2, 3.3, 2.6), (0, 3.0, 8.2), HULL, bevel=0.4, taper=("+z", 0.7, 0.6), paint=True)]
    P += [box(1, "Trim", "deck", (7, 0.4, 11.4), (0, 5.15, 0), TRIM)]
    P += [box(1, "Accessory", "tail_leaf", (0.6, 3.4, 3.0), (0, 5.6, 8.3), LEAF, rot=(-24, 0, 0), bevel=0.15, taper=("+y", 1.0, 0.45))]
    P += both(box(1, "Accessory", "deck_stripe", (0.6, 0.46, 11.4), (3.5, 5.15, 0), LEAF))
    for z in (-5, 5):
        P += both(box(1, "BodyDark", f"foot{z}", (1.6, 0.8, 2.2), (3.1, 0.4, z), DARK))
    P += both(box(1, "Glow", "eye", (0.95, 0.95, 0.3), (1.25, 2.75, -9.42), "FFE9A8", mat="glow"))
    P += [box(1, "BodyDark", "grille", (1.2, 0.3, 0.3), (0, 2.1, -9.42), DARK)]
    # 2 Thrusters: two leaf wings low on the rear flanks, an orange pod on each tip (below the window row)
    P += both(box(2, "Accessory", "wing", (3.6, 0.6, 4.4), (6.0, 1.55, 5.2), LEAF, bevel=0.15, taper=("+x", 1.0, 0.7)))
    P += both(prism(2, "Body", "pod", 1.25, 4.4, (7.7, 1.6, 5.3), "FF8C42", axis="z", bevel=0.2))
    P += both(prism(2, "BodyDark", "pod_nozzle", 1.0, 0.9, (7.7, 1.6, 7.9), "3A4049", axis="z", r2=1.35))
    P += both(prism(2, "Glow", "pod_flame", 1.0, 0.16, (7.7, 1.6, 8.36), "FFC86B", axis="z", mat="glow"))
    P += both(prism(2, "BodyDark", "pod_cap", 0.5, 0.7, (7.7, 1.6, 2.8), "3A4049", axis="z", r2=1.1))
    # 3 Life Pod: a stepped glass dome on the fore deck
    P += [prism(3, "BodyDark", "pod_ring", 3.0, 0.5, (0, 5.6, -3.7), DARK)]
    P += [prism(3, "Body", "dome1", 2.6, 1.3, (0, 6.5, -3.7), "68C9FE", bevel=0.3, mat="glass")]
    P += [prism(3, "Body", "dome2", 1.9, 0.9, (0, 7.6, -3.7), "68C9FE", bevel=0.3, mat="glass")]
    P += [prism(3, "Body", "dome3", 1.0, 0.4, (0, 8.25, -3.7), "8FD8FF", mat="glass")]
    P += [box(3, "Trim", "glint", (0.9, 0.5, 0.12), (-1.0, 6.7, -6.26), "FFFFFF", mat="glow")]
    # 4 Nav Array: a mast amidships with a dish and a sprout on top (the hero block of this ship)
    P += [box(4, "BodyDark", "mast_base", (1.6, 0.7, 1.6), (0, 5.7, 0.2), DARK)]
    P += [box(4, "Trim", "mast", (0.6, 5.4, 0.6), (0, 8.7, 0.2), TRIM)]
    P += [prism(4, "Accessory", "dish", 1.9, 0.45, (0, 8.3, 1.1), "FFC83D", axis="z", rot=(-30, 0, 0))]
    P += [box(4, "BodyDark", "dish_knob", (0.6, 0.6, 0.6), (0, 8.6, 1.6), DARK, rot=(-30, 0, 0))]
    P += [box(4, "Accessory", "leaf_f", (1.5, 0.45, 2.6), (0, 11.95, -1.15), LEAF, rot=(-30, 0, 0), taper=("-z", 0.5, 1.0))]
    P += [box(4, "Accessory", "leaf_b", (1.5, 0.45, 2.6), (0, 11.95, 1.55), LEAF, rot=(30, 0, 0), taper=("+z", 0.5, 1.0))]
    P += [box(4, "Glow", "bead", (0.9, 0.9, 0.9), (0, 11.6, 0.2), "FFE066", mat="glow")]
    # 5 Engine Core: a magenta core in a cage on the aft deck, a stern vent and the belly nozzle the trail leaves from
    P += [prism(5, "BodyDark", "core_seat", 2.4, 0.9, (0, 5.75, 4.9), "3A4049", bevel=0.15)]
    P += [prism(5, "Glow", "core1", 1.5, 1.1, (0, 6.7, 4.9), "C026D3", mat="glow")]
    P += [prism(5, "Glow", "core2", 1.0, 0.6, (0, 7.55, 4.9), "D95BE8", mat="glow")]
    P += [prism(5, "Glow", "core3", 0.5, 0.4, (0, 8.05, 4.9), "F0A8F7", mat="glow")]
    P += [box(5, "Glow", "stern_vent", (3.6, 0.7, 0.2), (0, 3.0, 9.5), "C026D3", mat="glow")]
    P += [prism(5, "BodyDark", "belly_nozzle", 1.9, 0.5, (0, 0.25, 0), "3A4049", r2=1.5)]
    P += [prism(5, "Glow", "belly_glow", 1.3, 0.1, (0, 0.04, 0), "C026D3", mat="glow")]
    return P


# -------------------------------------------------------------------------------------------------------------- Frostbyte
def frostbyte():
    HULL, NAVY, STEEL, WARM = "DCEBF5", "2F4A6B", "9FB8D0", "FFB347"
    P = []
    # 1 Heat Shield: an ice-white body on two sled runners, a leaning bow shield and three overlapping roof plates
    P += [box(1, "Body", "body", (8.4, 4.4, 14), (0, 2.9, 0), HULL, bevel=0.45, paint=True)]
    P += [box(1, "BodyDark", "bow_shield", (8.4, 5.2, 1.0), (0, 3.2, -7.7), STEEL, rot=(-14, 0, 0), bevel=0.25)]
    for i, z in enumerate((-4.5, 0, 4.5)):
        P += [box(1, "BodyDark", f"roof_plate{i}", (7.4, 0.35, 4.7), (0, 5.32, z), STEEL, rot=(4, 0, 0))]
    P += both(box(1, "Trim", "runner", (1.0, 0.6, 17), (3.5, 0.3, 0.4), NAVY))
    P += both(box(1, "Trim", "runner_tip", (1.0, 0.6, 2.6), (3.5, 1.0, -9.0), NAVY, rot=(35, 0, 0)))
    P += both(box(1, "Glow", "lamp", (1.1, 0.7, 0.25), (2.5, 4.3, -8.5), WARM, rot=(-14, 0, 0), mat="glow"))
    # 2 Ice Drill: a stepped screw on the nose (the hero block of this ship)
    P += [prism(2, "Trim", "drill_collar", 2.6, 1.0, (0, 2.9, -8.6), NAVY, axis="z", bevel=0.15)]
    z = -9.1
    for i, (rr, rf) in enumerate(((2.3, 1.75), (1.9, 1.3), (1.45, 0.85), (1.0, 0.08))):
        ln = 1.25 if i < 3 else 1.5
        P += [prism(2, "Body", f"drill{i}", rf, ln, (0, 2.9, z - ln / 2), ("7FD3F7", "C9EEFF")[i % 2], axis="z", r2=rr)]
        z -= ln
    # 3 Cryo Pod: a horizontal frost-glass capsule in a cradle on the fore deck
    P += [prism(3, "Body", "capsule", 1.75, 4.2, (0, 7.2, -3.3), "A5F3FC", axis="z", bevel=0.3, mat="glass")]
    for i, z in enumerate((-5.6, -1.0)):
        P += [prism(3, "Trim", f"capsule_cap{i}", 1.95, 0.6, (0, 7.2, z), NAVY, axis="z")]
        P += [box(3, "BodyDark", f"cradle{i}", (3.4, 0.9, 0.8), (0, 5.85, z + (0.9 if i == 0 else -0.9)), STEEL)]
    P += [box(3, "Glow", "frost_band", (0.5, 0.3, 3.0), (0, 8.98, -3.3), "FFFFFF", mat="glow")]
    # 4 Beacon Array: a lighthouse mast amidships with the world's one warm lamp
    P += [box(4, "Trim", "mast_base", (1.6, 0.7, 1.6), (0, 5.85, 0.7), NAVY)]
    P += [box(4, "Body", "mast", (0.7, 5.0, 0.7), (0, 8.6, 0.7), "F7F9FC")]
    P += [box(4, "Body", "yard_z", (0.4, 0.4, 3.2), (0, 9.2, 0.7), "F7F9FC")]
    P += [box(4, "Body", "yard_x", (2.6, 0.4, 0.4), (0, 10.1, 0.7), "F7F9FC")]
    for i, z in enumerate((-0.9, 2.3)):
        P += [box(4, "Trim", f"yard_bob{i}", (0.7, 0.7, 0.7), (0, 9.2, z), NAVY)]
    P += [box(4, "Glow", "lantern", (1.5, 1.4, 1.5), (0, 11.8, 0.7), WARM, mat="glow")]
    P += [box(4, "Trim", "lantern_cap", (2.0, 0.45, 2.0), (0, 12.72, 0.7), NAVY, taper=("+y", 0.6, 0.6))]
    P += [box(4, "Trim", "spike", (0.35, 0.7, 0.35), (0, 13.3, 0.7), NAVY)]
    # 5 Frost Engine: a turbine drum on the stern with a tail fin, and the belly vent the trail leaves from
    P += [prism(5, "Trim", "drum", 2.5, 2.4, (0, 3.2, 8.2), NAVY, axis="z", bevel=0.25)]
    P += [prism(5, "Glow", "drum_glow", 1.9, 0.2, (0, 3.2, 9.45), "60A5FA", axis="z", mat="glow")]
    P += [box(5, "Body", "drum_hub", (0.8, 0.8, 0.5), (0, 3.2, 9.6), "F7F9FC")]
    P += [box(5, "Trim", "tail_fin", (0.5, 3.6, 2.8), (0, 7.2, 7.4), NAVY, rot=(-12, 0, 0), taper=("+y", 1.0, 0.5))]
    P += [box(5, "Glow", "fin_light", (0.56, 0.4, 1.2), (0, 8.5, 7.7), "60A5FA", rot=(-12, 0, 0), mat="glow")]
    P += [box(5, "Trim", "belly_vent", (2.6, 0.5, 2.6), (0, 0.42, 0), NAVY)]
    P += [box(5, "Glow", "belly_glow", (1.9, 0.1, 1.9), (0, 0.14, 0), "60A5FA", mat="glow")]
    return P


# ------------------------------------------------------------------------------------------------------------- Neon Nexus
def neon():
    HULL, NAVY, SLATE, CYAN, PINK, GOLD, VIOLET = "2B2F45", "1E2A4A", "3A4468", "3FE6F5", "FF4FD8", "FFC83D", "A855F7"
    P = []
    # 1 Circuit Hull: a low dark skiff with chamfered ends, hovering on four pads, cyan traces on the deck, a visor light
    P += [box(1, "Body", "body", (9.6, 3.2, 14), (0, 2.2, 0), HULL, bevel=0.45, paint=True)]
    P += [box(1, "Body", "prow", (9.6, 3.2, 2.5), (0, 2.2, -8.25), HULL, bevel=0.4, taper=("-z", 0.45, 0.5), paint=True)]
    P += [box(1, "Body", "stern", (9.6, 3.2, 2.5), (0, 2.2, 8.25), HULL, bevel=0.4, taper=("+z", 0.6, 0.6), paint=True)]
    for z in (-4.6, 4.6):
        P += both(prism(1, "BodyDark", f"pad{z}", 1.2, 0.35, (3.0, 0.45, z), NAVY))
        P += both(prism(1, "Glow", f"pad_glow{z}", 0.85, 0.1, (3.0, 0.24, z), CYAN, mat="glow"))
    T = 3.84  # the traces sit proud of the deck (top at 3.8)
    for i, (sx, sz, x, z) in enumerate(((0.22, 13.0, -4.2, 0), (0.22, 13.0, 4.2, 0), (0.22, 5.0, -2.9, 4.2), (1.5, 0.22, -3.55, 1.7),
                                         (0.22, 4.0, 2.9, -4.6), (1.5, 0.22, 3.55, -2.6), (5.6, 0.22, 0, 2.2), (0.22, 2.4, 2.9, 1.0))):
        P += [box(1, "Glow", f"trace{i}", (sx, 0.1, sz), (x, T, z), CYAN, mat="glow")]
    P += [box(1, "Glow", "visor", (3.4, 0.4, 0.2), (0, 2.3, -9.45), CYAN, mat="glow")]
    # 2 Plasma Thrusters: four upright pods on arms at the corners, clear of the emblem and window zones
    for sz in (-1, 1):
        P += both(box(2, "BodyDark", f"arm{sz}", (2.6, 0.5, 0.9), (5.2, 2.2, 7.95 * sz), SLATE))
        P += both(prism(2, "BodyDark", f"pod{sz}", 1.25, 3.0, (6.8, 2.1, 7.95 * sz), NAVY, bevel=0.2))
        P += both(prism(2, "Glow", f"pod_ring{sz}", 1.36, 0.3, (6.8, 3.2, 7.95 * sz), PINK, mat="glow"))
        P += both(prism(2, "Glow", f"pod_jet{sz}", 0.95, 0.3, (6.8, 0.5, 7.95 * sz), PINK, mat="glow"))
    # 3 Holo Pod: a stepped hologram pyramid over an emitter on the fore deck
    P += [prism(3, "BodyDark", "emitter", 2.5, 0.5, (0, 4.05, -3.8), NAVY)]
    for i, (s, y) in enumerate(((3.3, 4.8), (2.4, 5.8), (1.5, 6.8), (0.6, 7.65))):
        P += [box(3, "Glow", f"holo{i}", (s, 1.0 if i < 3 else 0.7, s), (0, y, -3.8), CYAN, mat="holo", bevel=0.12)]
    # 4 Link Array: a gold halo ring on a mast amidships, turned so it reads from the side and the front (the hero block)
    cy, cz, r = 8.3, 0.3, 2.3
    P += [box(4, "BodyDark", "mast", (0.4, 2.4, 0.4), (0, 5.0, cz), SLATE)]
    P += [box(4, "Glow", "link_node", (0.9, 0.9, 0.9), (0, cy, cz), GOLD, mat="glow")]
    seg = 2 * r * math.tan(math.radians(22.5)) + 0.42
    for k in range(8):
        th = math.radians(45 * k)
        c, sn = r * math.cos(th), r * math.sin(th)
        P += [box(4, "Accessory", f"halo_side{k}", (0.5, 0.5, seg), (0, cy + c, cz + sn), GOLD, rot=(45 * k, 0, 0), mat="soft")]
        if k not in (0, 4):  # the second ring shares the top and bottom blocks of the first
            P += [box(4, "Accessory", f"halo_front{k}", (seg, 0.5, 0.5), (sn, cy + c, cz), GOLD, rot=(0, 0, -45 * k), mat="soft")]
    # 5 Nexus Engine: a violet orb in a housing on the aft deck, twin fins, a stern vent and the belly emitter
    P += [box(5, "BodyDark", "housing", (4.4, 1.2, 3.6), (0, 4.4, 5.0), SLATE, bevel=0.2)]
    P += [prism(5, "Glow", "orb1", 1.5, 1.0, (0, 5.5, 5.0), VIOLET, mat="glow")]
    P += [prism(5, "Glow", "orb2", 1.0, 0.7, (0, 6.35, 5.0), "C084FC", mat="glow")]
    P += both(box(5, "BodyDark", "fin", (0.45, 3.0, 2.6), (3.0, 5.3, 7.0), NAVY, rot=(-15, 0, 0), taper=("+y", 1.0, 0.5)))
    P += both(box(5, "Glow", "fin_light", (0.52, 0.3, 1.2), (3.0, 6.75, 7.4), VIOLET, rot=(-15, 0, 0), mat="glow"))
    P += [box(5, "Glow", "stern_vent", (3.8, 0.5, 0.2), (0, 2.2, 9.45), VIOLET, mat="glow")]
    P += [prism(5, "BodyDark", "belly_emitter", 1.8, 0.3, (0, 0.45, 0), NAVY)]
    P += [prism(5, "Glow", "belly_glow", 1.3, 0.1, (0, 0.26, 0), VIOLET, mat="glow")]
    return P


# ------------------------------------------------------- the ship as CampRenderer builds it today (data/Camp.Modules, to scale)
CURRENT_COLORS = {
    1: ("C8CCD4", "FF8C42", "68C9FE", "FFC83D", "C026D3"),
    2: ("DCEBF5", "7FD3F7", "A5F3FC", "F7F9FC", "60A5FA"),
    3: ("2B2F45", "FF4FD8", "3FE6F5", "FFC83D", "A855F7"),
}


def current(world=1):
    c = CURRENT_COLORS[world]
    return [
        box(0, "Body", "ShipBase", (12, 0.5, 20), (0, -0.25, 0), "5B6472"),
        box(1, "Body", "hull_block", (10, 4, 16), (0, 2, 0), c[0], paint=True),
        box(2, "Body", "thruster_block", (8, 3, 3), (0, 1.5, 9.5), c[1]),
        ball(3, "Body", "pod_ball", 5, (0, 6.5, -2), c[2]),  # Size 6 x 5 x 6 on a Ball part: the smallest side is the diameter
        prism(4, "Body", "array_cylinder", 0.5, 3, (0, 10.5, -5), c[3], axis="x", n=24),
        ball(5, "Body", "core_ball", 4, (0, 2.5, 4.5), c[4]),
    ]


SHIPS = {
    "Verdant": dict(world=1, build=verdant, modules=("Hull Frame", "Thrusters", "Life Pod", "Nav Array", "Engine Core"),
                    ids=("HullFrame", "Thrusters", "LifePod", "NavArray", "EngineCore"), backdrop="8FCB7A", sky="BFE8FF"),
    "Frostbyte": dict(world=2, build=frostbyte, modules=("Heat Shield", "Ice Drill", "Cryo Pod", "Beacon Array", "Frost Engine"),
                      ids=("HeatShield", "IceDrill", "CryoPod", "BeaconArray", "FrostEngine"), backdrop="8FB4D6", sky="CFE6F7"),
    "NeonNexus": dict(world=3, build=neon, modules=("Circuit Hull", "Plasma Thrusters", "Holo Pod", "Link Array", "Nexus Engine"),
                      ids=("CircuitHull", "PlasmaThrusters", "HoloPod", "LinkArray", "NexusEngine"), backdrop="59648F", sky="8C7FC8"),
}


# ------------------------------------------------------------------------------------------------------- contract check
def extents(p):
    """Axis-aligned half extents of a primitive, ignoring its rotation (the check is a guide, not a proof)."""
    if p["kind"] == "box":
        return tuple(s / 2 for s in p["size"])
    if p["kind"] == "ball":
        return (p["d"] / 2,) * 3
    r = max(p["r"], p["r2"])
    h = p["h"] / 2
    return {"x": (h, r, r), "y": (r, h, r), "z": (r, r, h)}[p["axis"]]


def bounds(prims):
    lo, hi = [1e9] * 3, [-1e9] * 3
    for p in prims:
        e = extents(p)
        for i in range(3):
            lo[i] = min(lo[i], p["at"][i] - e[i])
            hi[i] = max(hi[i], p["at"][i] + e[i])
    return lo, hi


def contract(prims):
    """Where WardrobeFx would put the emblem and the windows on this hull, and what gets in their way."""
    hull = [p for p in prims if p["mod"] == 1 and p["paint"]]
    lo, hi = bounds(hull)
    size = [hi[i] - lo[i] for i in range(3)]
    mid = [(hi[i] + lo[i]) / 2 for i in range(3)]
    cell = min(EMBLEM_CELL, size[1] * EMBLEM_FILL / EMBLEM_COLS)
    eh = cell * EMBLEM_COLS
    ey, ez = lo[1] + size[1] * EMBLEM_HEIGHT_SHARE, mid[2] + size[2] * EMBLEM_ALONG
    emblem = (ey - eh / 2, ey + eh / 2, ez - eh / 2, ez + eh / 2)
    wy, wz = lo[1] + size[1] * WINDOW_HEIGHT_SHARE, mid[2] + size[2] * WINDOW_ALONG
    ww = (WINDOW_COUNT - 1) * WINDOW_SPACING + WINDOW_W
    window = (wy - WINDOW_H / 2, wy + WINDOW_H / 2, wz - ww / 2, wz + ww / 2)
    body = next(p for p in hull if p["name"] == "body")
    be = extents(body)
    flat = (body["at"][1] - be[1], body["at"][1] + be[1], body["at"][2] - be[2], body["at"][2] + be[2])
    half = size[0] / 2
    out = dict(hull_size=[round(s, 2) for s in size], hull_centre=[round(m, 2) for m in mid], emblem_cell=round(cell, 3), problems=[])
    for label, rect in (("emblem", emblem), ("windows", window)):
        over = max(flat[0] - rect[0], rect[1] - flat[1], flat[2] - rect[2], rect[3] - flat[3], 0)
        out[label] = [round(v, 2) for v in rect]
        out[label + "_overhang"] = round(over, 2)
        if over > 0.6:
            out["problems"].append(f"{label} overhangs the flat panel by {over:.2f}")
        for p in prims:
            if p["mod"] == 1 and p["paint"]:
                continue
            e = extents(p)
            x0, x1 = abs(p["at"][0]) - e[0], abs(p["at"][0]) + e[0]
            hits_x = x0 < half + 0.5 and x1 > half - 0.05
            hits_y = p["at"][1] - e[1] < rect[1] and p["at"][1] + e[1] > rect[0]
            hits_z = p["at"][2] - e[2] < rect[3] and p["at"][2] + e[2] > rect[2]
            if hits_x and hits_y and hits_z:
                out["problems"].append(f"{p['name']} (module {p['mod']}) stands in the {label} zone")
    if abs(body["at"][0]) > 1e-6 or abs(be[0] - half) > 0.01:
        out["problems"].append("the body's flat sides are not the hull's widest point")
    lo_all, hi_all = bounds(prims)
    out["ship_bounds"] = [[round(v, 2) for v in lo_all], [round(v, 2) for v in hi_all]]
    top = max(prims, key=lambda p: p["at"][1] + extents(p)[1])
    out["top"] = dict(part=top["name"], y=round(top["at"][1] + extents(top)[1], 2), x=top["at"][0], z=top["at"][2])
    return out


if __name__ == "__main__":
    import json

    for name, ship in SHIPS.items():
        prims = ship["build"]()
        per = [sum(1 for p in prims if p["mod"] == m) for m in range(1, 6)]
        print(name, "primitives", len(prims), per)
        print(json.dumps(contract(prims), indent=1))

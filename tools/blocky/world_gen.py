#!/usr/bin/env python3
"""World generator: a hand-authored, seeded world description -> a block-cell height map, greedy-merged into Parts, emitted as Luau data.

    python3 -I tools/blocky/world_gen.py                # the worlds (1, 2, the World 3 pilot district and the World 5 Pearlreef pilot) and the kit, written into src/shared/data/
    python3 -I tools/blocky/world_gen.py --check        # regenerate in memory and fail if the committed files differ
    python3 -I tools/blocky/world_gen.py --report       # counts against the budget, reachability, one line each

Inputs: tools/blocky/worlds/world1.json, world2.json, world3.json (the Neon Nexus pilot district, not a playable place yet: nothing loads WorldGen3) (the description of each world: features applied in order) and kit.json (the
ground kinds, the placeholder recipes of every scatter prop, the budgets). Outputs: src/shared/data/WorldGen1.luau, WorldGen2.luau and
WorldKit.luau. The Luau builder (ServerScriptService.Server.Services.Meadow) reads the generated tables; Shared/WorldGrid answers
"how high is the ground here" from them. Standard library only, deterministic (a hash noise of its own, never Python's `hash`).

The grid: `size` studs a side, a column every `cell` studs (2: one ground block of the B44 world cell, 8 cells across), heights in whole
studs relative to the camp's ground (the floor top the old builder used). A column is a cap (the top stud, the kind's top and side tile)
over a body (the kind's body tile, down to the world's base) only where a neighbour is two or more studs lower, so the side of a cliff
shows dirt or rock under a grass fringe and a 1-stud step shows only the cap. Equal columns are greedy-merged into rectangles inside
chunks of `chunk` cells, so a part never crosses a streaming chunk.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import math
import pathlib
import re
import sys
from collections import deque

ROOT = pathlib.Path(__file__).resolve().parents[2]
WORLDS = ROOT / "tools/blocky/worlds"
OUT = ROOT / "src/shared/data"
FACE_BITS = {"xp": 1, "xn": 2, "zp": 4, "zn": 8}   # +X, -X, +Z, -Z faces of a merged rectangle that show a side (a lower neighbour)
JUMP = 6            # studs an avatar climbs with a jump (Roblox's default jump is about 7.2): no column is a trap deeper than this
WALK = 1            # studs an avatar walks up without a jump: the main places are reachable at this
SEPARATION_TRIES = 30
PARKOUR_GAP = 8     # studs: the widest horizontal gap between two parkour roofs (a jump clears about 12 running; 8 is comfortable on a phone)
PARKOUR_RISE = 5    # studs: the highest climb from one parkour roof to the next (a jump rises about 7 studs)


# --- noise ------------------------------------------------------------------------------------------------------------------------------

def _hash(ix: int, iz: int, seed: int) -> float:
    h = (ix * 374761393 + iz * 668265263 + seed * 2246822519) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    h ^= h >> 16
    return (h & 0xFFFFFF) / 0x1000000


def _smooth(t: float) -> float:
    return t * t * (3 - 2 * t)


def vnoise(x: float, z: float, seed: int) -> float:
    """Value noise in [0, 1) on a unit lattice, smoothstep-interpolated."""
    ix, iz = math.floor(x), math.floor(z)
    fx, fz = _smooth(x - ix), _smooth(z - iz)
    a, b = _hash(ix, iz, seed), _hash(ix + 1, iz, seed)
    c, d = _hash(ix, iz + 1, seed), _hash(ix + 1, iz + 1, seed)
    return (a + (b - a) * fx) * (1 - fz) + (c + (d - c) * fx) * fz


def fbm(x: float, z: float, seed: int, scale: float, octaves: int) -> float:
    """Fractal noise in about [0, 1): `octaves` layers, each twice the frequency and half the weight."""
    total, weight, norm, freq = 0.0, 1.0, 0.0, 1.0 / scale
    for o in range(octaves):
        total += vnoise(x * freq, z * freq, seed + 101 * o) * weight
        norm += weight
        weight *= 0.5
        freq *= 2.0
    return total / norm


class Rng:
    """A small deterministic generator (xorshift64*), so the scatter is the same on every Python."""

    def __init__(self, seed: int):
        self.s = (seed * 0x9E3779B97F4A7C15 + 1) & 0xFFFFFFFFFFFFFFFF or 1

    def next(self) -> float:
        s = self.s
        s ^= (s >> 12)
        s ^= (s << 25) & 0xFFFFFFFFFFFFFFFF
        s ^= (s >> 27)
        self.s = s
        return (((s * 0x2545F4914F6CDD1D) & 0xFFFFFFFFFFFFFFFF) >> 11) / float(1 << 53)

    def uniform(self, a: float, b: float) -> float:
        return a + (b - a) * self.next()

    def choice(self, seq):
        return seq[min(len(seq) - 1, int(self.next() * len(seq)))]


# --- shapes -----------------------------------------------------------------------------------------------------------------------------

def _seg_dist(px, pz, ax, az, bx, bz):
    """Distance from a point to a segment and the segment parameter (0..1) of the nearest point."""
    dx, dz = bx - ax, bz - az
    ll = dx * dx + dz * dz
    t = 0.0 if ll == 0 else max(0.0, min(1.0, ((px - ax) * dx + (pz - az) * dz) / ll))
    qx, qz = ax + dx * t, az + dz * t
    return math.hypot(px - qx, pz - qz), t


def shape_distance(shape: dict, x: float, z: float, seed: int = 0) -> float:
    """Signed distance in studs from a shape's edge (negative inside). circle {x,z,r}, ellipse {x,z,rx,rz,rot}, poly {pts}.
    `wobble` (studs) roughens the edge with noise so a plateau is not a perfect disc."""
    kind = shape.get("type", "circle")
    if kind == "circle":
        d = math.hypot(x - shape["x"], z - shape["z"]) - shape["r"]
    elif kind == "ellipse":
        rot = math.radians(shape.get("rot", 0.0))
        dx, dz = x - shape["x"], z - shape["z"]
        lx = dx * math.cos(rot) + dz * math.sin(rot)
        lz = -dx * math.sin(rot) + dz * math.cos(rot)
        k = math.hypot(lx / shape["rx"], lz / shape["rz"])
        d = (k - 1.0) * min(shape["rx"], shape["rz"])
    elif kind == "poly":
        pts = shape["pts"]
        inside = False
        best = math.inf
        for a, b in zip(pts, pts[1:] + pts[:1]):
            if (a[1] > z) != (b[1] > z):
                cross = a[0] + (z - a[1]) * (b[0] - a[0]) / (b[1] - a[1])
                if x < cross:
                    inside = not inside
            best = min(best, _seg_dist(x, z, a[0], a[1], b[0], b[1])[0])
        d = -best if inside else best
    elif kind == "rect":
        dx = abs(x - (shape["x0"] + shape["x1"]) / 2) - (shape["x1"] - shape["x0"]) / 2
        dz = abs(z - (shape["z0"] + shape["z1"]) / 2) - (shape["z1"] - shape["z0"]) / 2
        d = math.hypot(dx, dz) if (dx > 0 and dz > 0) else max(dx, dz)
    else:
        raise ValueError(f"unknown shape {kind}")
    wobble = shape.get("wobble", 0.0)
    if wobble:
        d += wobble * (vnoise(x / 9.0, z / 9.0, seed + 7) - 0.5) * 2.0
    return d


def shape_bounds(shape: dict, pad: float) -> tuple[float, float, float, float]:
    kind = shape.get("type", "circle")
    w = shape.get("wobble", 0.0) + pad
    if kind == "circle":
        r = shape["r"] + w
        return shape["x"] - r, shape["z"] - r, shape["x"] + r, shape["z"] + r
    if kind == "ellipse":
        r = max(shape["rx"], shape["rz"]) + w
        return shape["x"] - r, shape["z"] - r, shape["x"] + r, shape["z"] + r
    if kind == "poly":
        xs = [p[0] for p in shape["pts"]]
        zs = [p[1] for p in shape["pts"]]
        return min(xs) - w, min(zs) - w, max(xs) + w, max(zs) + w
    return shape["x0"] - w, shape["z0"] - w, shape["x1"] + w, shape["z1"] + w


def polyline_nearest(pts, x, z):
    """(distance, arc length at the nearest point, segment index) of a point to a polyline."""
    best = (math.inf, 0.0, 0)
    run = 0.0
    for k, (a, b) in enumerate(zip(pts, pts[1:])):
        d, t = _seg_dist(x, z, a[0], a[1], b[0], b[1])
        seg = math.hypot(b[0] - a[0], b[1] - a[1])
        if d < best[0]:
            best = (d, run + t * seg, k)
        run += seg
    return best


# --- the world ----------------------------------------------------------------------------------------------------------------------------

class World:
    def __init__(self, desc: dict, kit: dict):
        self.desc, self.kit = desc, kit
        self.seed = desc["seed"]
        self.size = desc["size"]
        self.cell = desc["cell"]
        self.n = self.size // self.cell
        self.origin = -self.size / 2
        self.chunk = desc.get("chunk", 32)
        n2 = self.n * self.n
        self.H = [0.0] * n2
        self.K = [desc["base"]["kind"]] * n2
        self.lock = [False] * n2         # set by a feature that must survive the clean-up (paths, flats, rings)
        self.water: list = [None] * n2   # water top over the column, or None
        self.water_kind: list = [None] * n2
        self.water_bottom: list = [None] * n2   # set where the water runs over a room carved under it (the nook): its bed stays up
        self.nospawn = [False] * n2
        self.path_cells: set[int] = set()
        self.path_sets: dict[str, set[int]] = {}   # a path's own columns by its `name` (the outer loop and its spokes are checked as a set)
        self.solids: list[tuple] = []    # (x0, y0, z0, x1, y1, z1, kind, walk) studs, relative to the camp ground; walk: a deck you stand on
        self.falls: list[tuple] = []     # (x, z, width, y0, y1, yaw, kind): a vertical sheet of water
        self.carve_under: list[tuple] = []
        self.props: list[tuple] = []     # (name, x, y, z, yaw, scale)
        self.spots: list[dict] = []
        self.sights: list[dict] = []
        self.fx: list[dict] = []
        self.floats: list[dict] = []     # floating slabs: {id, x, z, r, top} (the walkable top slab is the solid at `solid`)
        self.h: list[int] = []

    # grid helpers
    def centre(self, i: int, j: int) -> tuple[float, float]:
        return self.origin + (i + 0.5) * self.cell, self.origin + (j + 0.5) * self.cell

    def index_at(self, x: float, z: float) -> int:
        i = min(self.n - 1, max(0, int((x - self.origin) // self.cell)))
        j = min(self.n - 1, max(0, int((z - self.origin) // self.cell)))
        return j * self.n + i

    def cells_in(self, x0, z0, x1, z1):
        i0 = max(0, int((x0 - self.origin) // self.cell))
        i1 = min(self.n - 1, int((x1 - self.origin) // self.cell))
        j0 = max(0, int((z0 - self.origin) // self.cell))
        j1 = min(self.n - 1, int((z1 - self.origin) // self.cell))
        for j in range(j0, j1 + 1):
            for i in range(i0, i1 + 1):
                x, z = self.centre(i, j)
                yield j * self.n + i, x, z

    def shape_cells(self, shape, pad=0.0):
        x0, z0, x1, z1 = shape_bounds(shape, pad)
        for idx, x, z in self.cells_in(x0, z0, x1, z1):
            yield idx, x, z, shape_distance(shape, x, z, self.seed)

    def height(self, x: float, z: float) -> int:
        return self.h[self.index_at(x, z)]

    def top(self, x: float, z: float) -> float:
        idx = self.index_at(x, z)
        w = self.water[idx]
        return w if w is not None and self.water_bottom[idx] is None else float(self.h[idx])

    # --- features on the float field ---------------------------------------------------------------------------------------------------

    def f_base(self, f):
        amp, scale, octaves = f["amp"], f["scale"], f.get("octaves", 3)
        for j in range(self.n):
            for i in range(self.n):
                x, z = self.centre(i, j)
                self.H[j * self.n + i] = f["height"] + amp * (fbm(x, z, self.seed, scale, octaves) - 0.5) * 2.0

    def f_edge(self, f):
        width, height, half = f["width"], f["height"], self.size / 2
        lump = f.get("lump", 11.0)   # studs: how broad the wall's towers are (broad ones merge into fewer parts)
        for j in range(self.n):
            for i in range(self.n):
                x, z = self.centre(i, j)
                inset = min(half - abs(x), half - abs(z))
                ragged = width * (0.7 + 0.6 * vnoise(x / 23.0, z / 23.0, self.seed + 3))
                if inset < ragged:
                    t = 1.0 - inset / ragged
                    idx = j * self.n + i
                    lift = height * _smooth(t) * (0.75 + 0.5 * vnoise(x / lump, z / lump, self.seed + 5))
                    step = f.get("terrace")
                    if step:
                        lift = math.floor(lift / step + 0.5) * step
                    self.H[idx] = (math.floor(self.H[idx] + 0.5) if step else self.H[idx]) + lift
                    if t > f.get("kindFrom", 0.5):
                        self.K[idx] = f["kind"]

    def f_rim(self, f):
        """A boundary that differs by side (Round 19A: one grey wall on every side read as a bowl). `sides` (n, s, e, w; +Z is n) each get
        the lift `profile` [[studs in from the edge, lift], ...] (linear between the rows, 0 past the last), broken by `amp` of lump noise
        and `wobble` studs of ragged inset, rounded to `terrace`. `kinds` [[from inset, kind], ...] re-skins the ground (the entry with the
        largest inset at or under the cell's, so the edge itself wears the first). Where two sides meet the higher lift wins."""
        half, prof = self.size / 2, f["profile"]
        lump, step = f.get("lump", 26.0), f.get("terrace")
        if not hasattr(self, "rim_lift"):
            self.rim_lift = [0.0] * (self.n * self.n)
        for j in range(self.n):
            for i in range(self.n):
                x, z = self.centre(i, j)
                idx = j * self.n + i
                for side in f.get("sides", ["n", "s", "e", "w"]):
                    inset = {"n": half - z, "s": half + z, "e": half - x, "w": half + x}[side]
                    inset += f.get("wobble", 0.0) * (vnoise(x / f.get("wscale", 17.0), z / f.get("wscale", 17.0), self.seed + 3) - 0.5) * 2
                    if f.get("wander"):   # the whole line wanders in and out: headlands and coves, `wander` studs each way over `wave` studs
                        along = x if side in ("n", "s") else z
                        inset += f["wander"] * (vnoise(along / f.get("wave", 90.0), 0.5 + "nsew".index(side), self.seed + 41) - 0.5) * 2
                    if inset >= prof[-1][0]:
                        continue
                    lift = prof[0][1]
                    for (a0, l0), (a1, l1) in zip(prof, prof[1:]):
                        if inset <= a1:
                            lift = l0 + (l1 - l0) * (max(inset, a0) - a0) / (a1 - a0)
                            break
                    lift *= 1.0 + f.get("amp", 0.2) * (vnoise(x / lump, z / lump, self.seed + 5) - 0.5) * 2
                    if step:
                        lift = math.floor(lift / step + 0.5) * step
                    if lift <= self.rim_lift[idx]:
                        continue
                    self.H[idx] += lift - self.rim_lift[idx]
                    self.rim_lift[idx] = lift
                    kind = None
                    for a0, k in f.get("kinds", []):
                        if inset >= a0:
                            kind = k
                    if kind:
                        self.K[idx] = kind

    def f_coast(self, f):
        """The outline of the whole ground: beyond an irregular line `min` to `max` studs in from each edge (noise along the side, `wave`
        studs long) and past a rounded corner of radius `corner`, the ground drops to `bed` under `water` (a sea nobody walks to: the mountains
        of the rim stand between), so the map reads as an island, not a square. Cells already locked are left alone."""
        half = self.size / 2
        for j in range(self.n):
            for i in range(self.n):
                idx = j * self.n + i
                if self.lock[idx]:
                    continue
                x, z = self.centre(i, j)
                c = 1e9
                for side, along, inset in (("n", x, half - z), ("s", x, half + z), ("e", z, half - x), ("w", z, half + x)):
                    k = 0.65 * vnoise(along / f.get("wave", 60.0), 0.5 + "nsew".index(side), self.seed + 71) + 0.35 * vnoise(along / (f.get("wave", 60.0) / 2.3), 7.5 + "nsew".index(side), self.seed + 73)
                    width = f["min"] + (f["max"] - f["min"]) * k + f.get("jag", 0.0) * (vnoise(x / 6.0, z / 6.0, self.seed + 75) - 0.5) * 2
                    c = min(c, inset - width)
                corner = f.get("corner", 0.0)
                if corner:
                    c = min(c, math.hypot(max(0.0, half - abs(x) - 0.0), max(0.0, half - abs(z) - 0.0)) - corner) if (half - abs(x) < corner and half - abs(z) < corner) else c
                if 0 <= c < f.get("berm", 0.0):   # a low bank along the sea is walled off: nobody walks down to the water
                    self.H[idx] = max(self.H[idx], f.get("bermH", 14))
                    continue
                if c < 0:
                    self.H[idx] = f["bed"]
                    self.K[idx] = f.get("kind", "bed")
                    self.lock[idx] = True
                    if f.get("water") is not None:
                        self.water[idx] = f["water"]
                        self.water_kind[idx] = f.get("waterKind", "water")
                        self.nospawn[idx] = True

    def f_massif(self, f):
        """Mountain masses that fill a corner (or any spot): `peaks` [[x, z, r, h], ...], each a rough cone `h` high whose radius is
        broken by `lump` noise, rounded to `terrace`, re-skinned by `kinds` [[from height, kind]] (the highest entry at or under the
        cell's lift). Higher ground wins; shares rim_lift with f_rim so the two never stack."""
        if not hasattr(self, "rim_lift"):
            self.rim_lift = [0.0] * (self.n * self.n)
        step = f.get("terrace")
        for px, pz, pr, ph in f["peaks"]:
            for idx, x, z in self.cells_in(px - pr * 1.4, pz - pr * 1.4, px + pr * 1.4, pz + pr * 1.4):
                if self.lock[idx]:
                    continue
                rough = 1.0 + f.get("amp", 0.3) * (vnoise(x / f.get("lump", 24.0), z / f.get("lump", 24.0), self.seed + 61) - 0.5) * 2
                d = math.hypot(x - px, z - pz) / (pr * rough)
                if d >= 1.0:
                    continue
                lift = ph * (1.0 - d) ** f.get("pow", 0.8) * (0.75 + 0.5 * vnoise(x / 9.0, z / 9.0, self.seed + 63))
                if step:
                    lift = math.floor(lift / step + 0.5) * step
                if lift <= self.rim_lift[idx]:
                    continue
                self.H[idx] += lift - self.rim_lift[idx]
                self.rim_lift[idx] = lift
                kind = None
                for a0, k in f.get("kinds", []):
                    if lift >= a0:
                        kind = k
                if kind:
                    self.K[idx] = kind

    def f_paint(self, f):
        only = f.get("on")
        thresh = f.get("noise")
        for idx, x, z, d in self.shape_cells(f["shape"]):
            if d > 0 or (only and self.K[idx] not in only):
                continue
            if thresh is not None and vnoise(x / f.get("noiseScale", 10.0), z / f.get("noiseScale", 10.0), self.seed + 17) < thresh:
                continue
            self.K[idx] = f["kind"]

    def f_hill(self, f):
        """Adds a hill: dome or cone profile, `h` high at the centre, optionally terraced into ledges every `terrace` studs."""
        shape = f["shape"]
        r = shape.get("r", max(shape.get("rx", 0), shape.get("rz", 0)))
        terrace = f.get("terrace")
        for idx, x, z, d in self.shape_cells(shape):
            if d >= 0:
                continue
            t = min(1.0, -d / r)
            lift = f["h"] * (_smooth(t) if f.get("profile", "dome") == "dome" else t)
            if terrace:
                lift = math.floor(lift / terrace + 0.5) * terrace
            self.H[idx] += lift
            if f.get("kind"):
                self.K[idx] = f["kind"]

    def f_plateau(self, f):
        """Raises a shape to `h` (max with the ground) with a hard cliff edge, and optional `ledges` [[width, h], ...] outside it:
        each ring outside the edge stands at its own height, so the cliff can be climbed ledge by ledge."""
        ledges = f.get("ledges", [])
        reach = sum(w for w, _ in ledges)
        crown, cstep = f.get("crown", 0.0), f.get("crownStep", 3.0)
        for idx, x, z, d in self.shape_cells(f["shape"], reach):
            if d <= 0:
                top = f["h"]
                if crown:   # Round 19B: the top rises and falls in broad steps, so a long cliff has a skyline and not a ruled edge
                    top += math.floor(crown * (vnoise(x / 15.0, z / 15.0, self.seed + 43) - 0.5) * 2 / cstep + 0.5) * cstep
                self.H[idx] = max(self.H[idx], top) if not f.get("set") else top
                if f.get("kind"):
                    self.K[idx] = f["kind"]
                self.lock[idx] = self.lock[idx] or f.get("lock", False)
                continue
            out = 0.0
            for width, height in ledges:
                out += width
                if d <= out:
                    if height > self.H[idx]:
                        self.H[idx] = height
                        if f.get("ledgeKind"):
                            self.K[idx] = f["ledgeKind"]
                    break

    def f_flat(self, f):
        """Sets a shape to `h` and blends the ground towards it over `blend` studs outside."""
        blend = f.get("blend", 0.0)
        for idx, x, z, d in self.shape_cells(f["shape"], blend):
            if d <= 0:
                self.H[idx] = f["h"]
                self.lock[idx] = True
                if f.get("kind"):
                    self.K[idx] = f["kind"]
            elif blend and d < blend:
                t = _smooth(d / blend)
                self.H[idx] = f["h"] + (self.H[idx] - f["h"]) * t

    def f_bumps(self, f):
        """`count` small mounds (snow drifts, hummocks) of radius r and height h at random points inside a shape."""
        rng = Rng(self.seed + f.get("seed", 0))
        x0, z0, x1, z1 = shape_bounds(f["shape"], 0)
        placed = 0
        tries = 0
        while placed < f["count"] and tries < f["count"] * 20:
            tries += 1
            cx, cz = rng.uniform(x0, x1), rng.uniform(z0, z1)
            if shape_distance(f["shape"], cx, cz, self.seed) > 0:
                continue
            r = rng.uniform(*f["r"])
            h = rng.uniform(*f["h"])
            for idx, x, z, d in self.shape_cells({"type": "circle", "x": cx, "z": cz, "r": r}):
                if d < 0 and not self.lock[idx]:
                    lift = h * _smooth(-d / r)
                    if f.get("terrace"):
                        lift = math.floor(lift / f["terrace"] + 0.5) * f["terrace"]
                    self.H[idx] += lift
                    if f.get("kind"):
                        self.K[idx] = f["kind"]
            placed += 1

    def f_ring(self, f):
        """A wall ring (a cave's rock rim): cells between r - thick and r stand at `h`, except inside the `gaps` (degrees, atan2(z, x)
        about the centre), which are left as they are so a path can walk in."""
        cx, cz, r, thick = f["x"], f["z"], f["r"], f["thick"]
        skirt, peaks = f.get("skirt", 0.0), f.get("peaks", 0.0)
        reach = r + 6 + skirt * 1.5

        def crest(x, z):
            # `peaks`: the crest rises and falls in broad lumps (Round 19B: a rocky knoll, not a drum)
            return f["h"] + f.get("jag", 0) * (vnoise(x / 5.0, z / 5.0, self.seed + 31) - 0.5) * 2 + peaks * (vnoise(x / 13.0, z / 13.0, self.seed + 37) - 0.5) * 2

        for idx, x, z in self.cells_in(cx - reach, cz - reach, cx + reach, cz + reach):
            d = math.hypot(x - cx, z - cz) + f.get("wobble", 0) * (vnoise(x / 7.0, z / 7.0, self.seed + 29) - 0.5) * 2
            ang = math.degrees(math.atan2(z - cz, x - cx)) % 360
            if r - thick <= d <= r:
                if any(a0 <= ang <= a1 for a0, a1 in f.get("gaps", [])):
                    continue
                self.H[idx] = max(self.H[idx], crest(x, z))
                self.K[idx] = f["kind"]
                self.lock[idx] = True
            elif skirt and d > r and not self.lock[idx]:
                # `skirt`: terraces step down outside the wall over about `skirt` studs (wider and narrower round the ring), every
                # `skirtStep` studs of height, in `skirtKinds` from the foot up; none inside `skirtGaps` (the side the doorway is on),
                # and they taper to nothing over 30 degrees either side of a gap.
                taper = 1.0
                for a0, a1 in f.get("skirtGaps", []):
                    if a0 <= ang <= a1:
                        taper = 0.0
                    else:
                        off = min(abs(ang - a0), abs(ang - a1), abs(ang - a0 - 360), abs(ang - a1 + 360))
                        taper = min(taper, off / 30.0)
                width = skirt * taper * (0.55 + 0.9 * vnoise(x / 11.0, z / 11.0, self.seed + 41))
                if width <= 0.5 or d - r >= width:
                    continue
                t = (d - r) / width
                step = f.get("skirtStep", 3.0)
                lift = math.floor(crest(x, z) * (1.0 - t) ** f.get("skirtPow", 1.2) / step) * step
                if lift > self.H[idx] + 0.5:
                    self.H[idx] = lift
                    kinds = f.get("skirtKinds", [f["kind"]])
                    self.K[idx] = kinds[min(len(kinds) - 1, int(lift / step) - 1)]

    def f_basin(self, f):
        """A pond or a lake: the shape's floor goes down to `bed` with `water` on top (None: a frozen lake with no water box), a `shore`
        band of `shoreKind` at the waterline, and `kind` on the bed."""
        shore = f.get("shore", 0.0)
        for idx, x, z, d in self.shape_cells(f["shape"], shore):
            if d <= 0:
                self.H[idx] = f["bed"]
                self.K[idx] = f["kind"]
                self.lock[idx] = True
                if f.get("water") is not None:
                    self.water[idx] = f["water"]
                    self.water_kind[idx] = f.get("waterKind", "water")
                    self.nospawn[idx] = True
            elif d <= shore:
                self.H[idx] = min(self.H[idx], f.get("shoreH", 0.0))
                self.K[idx] = f.get("shoreKind", self.K[idx])

    def f_river(self, f):
        """A river along a polyline: segment k carries water at levels[k] (a waterfall sheet where the level drops at a joint), its bed
        `depth` under the water top, its banks `bank` studs wide brought down to the waterline."""
        pts, width, levels, depth, bank = f["pts"], f["width"], f["levels"], f["depth"], f.get("bank", 2.0)
        xs = [p[0] for p in pts]
        zs = [p[1] for p in pts]
        pad = width / 2 + bank + 2
        for idx, x, z in self.cells_in(min(xs) - pad, min(zs) - pad, max(xs) + pad, max(zs) + pad):
            d, _, k = polyline_nearest(pts, x, z)
            level = levels[k]
            if d <= width / 2:
                self.H[idx] = level + 0.25 - depth
                self.K[idx] = f.get("kind", "bed")
                self.water[idx] = level
                self.water_kind[idx] = f.get("waterKind", "water")
                self.nospawn[idx] = True
                self.lock[idx] = True
            elif d <= width / 2 + bank and not self.lock[idx]:
                self.H[idx] = min(self.H[idx], level + 0.25)
                if f.get("bankKind"):
                    self.K[idx] = f["bankKind"]
        for k in range(1, len(levels)):
            if levels[k] < levels[k - 1]:
                (ax, az), (bx, bz) = pts[k - 1], pts[k]
                yaw = math.degrees(math.atan2(bx - ax, bz - az))
                self.falls.append((bx, bz, width + 1.0, levels[k], levels[k - 1], yaw, f.get("waterKind", "water")))

    def f_stones(self, f):
        """Stepping stones: each listed point's cell rises to `h` out of the water, so a river can be crossed by hopping."""
        for x, z in f["pts"]:
            idx = self.index_at(x, z)
            self.H[idx] = f["h"]
            self.K[idx] = f.get("kind", "stone")
            self.water[idx] = None
            self.water_kind[idx] = None
            self.lock[idx] = True

    def f_carve(self, f):
        """Sets a shape to `h` (a nook floor, a cave floor) and locks it."""
        for idx, x, z, d in self.shape_cells(f["shape"]):
            if d <= 0:
                self.H[idx] = f["h"]
                self.lock[idx] = True
                if f.get("kind"):
                    self.K[idx] = f["kind"]
                if f.get("dry"):
                    self.water[idx] = None

    def f_spot(self, f):
        self.spots.append(dict(f))

    def f_sight(self, f):
        """A named sight (B48: the map as a list of named stops): its id, the strings key of its player name, its point (y: the ground
        there plus `lift`, or `y` given)."""
        self.sights.append(dict(f))

    def f_fx(self, f):
        self.fx.append(dict(f))

    # --- after quantising ------------------------------------------------------------------------------------------------------------

    def quantise(self):
        self.h = [int(math.floor(v + 0.5)) for v in self.H]

    def clean(self, passes=2):
        """Removes single-cell spikes and pits: an unlocked cell whose four neighbours (three of four) share a height takes it."""
        n = self.n
        for _ in range(passes):
            new = self.h[:]
            for j in range(1, n - 1):
                for i in range(1, n - 1):
                    idx = j * n + i
                    if self.lock[idx]:
                        continue
                    nb = [self.h[idx - 1], self.h[idx + 1], self.h[idx - n], self.h[idx + n]]
                    for v in sorted(set(nb)):
                        if v != self.h[idx] and nb.count(v) >= 3:
                            new[idx] = v
                            break
                    else:
                        # a one-cell-wide sliver (both neighbours across it agree) joins them
                        if nb[0] == nb[1] != self.h[idx] and abs(nb[0] - self.h[idx]) == 1:
                            new[idx] = nb[0]
                        elif nb[2] == nb[3] != self.h[idx] and abs(nb[2] - self.h[idx]) == 1:
                            new[idx] = nb[2]
            self.h = new

    def f_path(self, f):
        """A walkable path along a polyline, `width` studs wide: its heights follow the ground but rise at most `slope` studs a stud
        (cut into the ground by default: `cut` 1 is all trench, 0 all embankment), then every two touching path cells differ by one stud at most, so the path climbs a
        cliff as stairs cut into it. Cells already under water are left alone (a bridge goes there)."""
        pts, width, slope = f["pts"], f["width"], f.get("slope", 0.4)
        total = sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))
        step = self.cell / 2
        samples = max(2, int(total / step) + 1)
        along: list[float] = []
        ground: list[float] = []
        for s in range(samples):
            dist = total * s / (samples - 1)
            run = 0.0
            for a, b in zip(pts, pts[1:]):
                seg = math.hypot(b[0] - a[0], b[1] - a[1])
                if run + seg >= dist or (a, b) == (pts[-2], pts[-1]):
                    t = 0 if seg == 0 else (dist - run) / seg
                    x, z = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
                    break
                run += seg
            along.append(dist)
            ground.append(self.top(x, z) if self.water[self.index_at(x, z)] is None else self.h[self.index_at(x, z)])
        if "fix" in f:
            for at, value in f["fix"]:
                k = min(range(samples), key=lambda q: abs(along[q] - at * total))
                ground[k] = value
        lo, hi = ground[:], ground[:]
        for k in range(1, samples):
            lo[k] = min(lo[k], lo[k - 1] + slope * step)
            hi[k] = max(hi[k], hi[k - 1] - slope * step)
        for k in range(samples - 2, -1, -1):
            lo[k] = min(lo[k], lo[k + 1] + slope * step)
            hi[k] = max(hi[k], hi[k + 1] - slope * step)
        mix = f.get("cut", 1.0)
        g = [lo[k] * mix + hi[k] * (1 - mix) for k in range(samples)]
        xs = [p[0] for p in pts]
        zs = [p[1] for p in pts]
        pad = width / 2 + 2
        mine: list[int] = []
        for idx, x, z in self.cells_in(min(xs) - pad, min(zs) - pad, max(xs) + pad, max(zs) + pad):
            d, at, _ = polyline_nearest(pts, x, z)
            if d > width / 2 or self.water[idx] is not None:
                continue
            k = min(samples - 1, max(0, int(round(at / step))))
            self.h[idx] = int(math.floor(g[k] + 0.5))
            if not f.get("keepKind"):
                self.K[idx] = f["kind"]
            self.lock[idx] = True
            self.path_cells.add(idx)
            mine.append(idx)
        if f.get("name"):
            self.path_sets[f["name"]] = set(mine)
        self._relax(set(mine))

    def _relax(self, cells: set[int]):
        n = self.n
        changed = True
        while changed:
            changed = False
            for idx in cells:
                i, j = idx % n, idx // n
                for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    ii, jj = i + di, j + dj
                    if 0 <= ii < n and 0 <= jj < n:
                        nb = jj * n + ii
                        if nb in cells and self.h[idx] > self.h[nb] + 1:
                            self.h[idx] = self.h[nb] + 1
                            changed = True

    def f_under(self, f):
        """A room under the ground (a nook behind the waterfall, a grotto): the shape's columns drop to `floor` and a ceiling solid
        fills from `ceiling` up to where the column used to end, so a river can still run over it."""
        rows: dict[tuple, list[int]] = {}
        for idx, x, z, d in self.shape_cells(f["shape"]):
            if d > 0:
                continue
            old = self.h[idx]
            if self.water[idx] is not None:
                self.water_bottom[idx] = float(old)
            self.nospawn[idx] = False
            self.h[idx] = f["floor"]
            self.K[idx] = f.get("kind", self.K[idx])
            if f.get("rimKind") and d > -self.cell:   # the outer cell of the room wears a trim kind (the Undercity's magenta edge)
                self.K[idx] = f["rimKind"]
            self.lock[idx] = True
            if old > f["ceiling"]:
                rows.setdefault((f["ceiling"], old, f.get("roofKind", "stone")), []).append(idx)
        for (y0, y1, kind), cells in sorted(rows.items()):
            for i, j, w, d in merge_cells(set(cells), self.n, self.chunk):
                x0, z0 = self.origin + i * self.cell, self.origin + j * self.cell
                self.solids.append((x0, y0, z0, x0 + w * self.cell, y1, z0 + d * self.cell, kind, 0))

    def f_roof(self, f):
        """A cave roof: solid from `y0` to `y1` over every cell of the circle whose column is lower than y0, except the `holes`."""
        cells = set()
        for idx, x, z, d in self.shape_cells(f["shape"]):
            if d > 0 or self.h[idx] >= f["y0"]:
                continue
            if any(math.hypot(x - hx, z - hz) <= hr for hx, hz, hr in f.get("holes", [])):
                continue
            cells.add(idx)
        for i, j, w, d in merge_cells(cells, self.n, self.chunk):
            x0, z0 = self.origin + i * self.cell, self.origin + j * self.cell
            self.solids.append((x0, f["y0"], z0, x0 + w * self.cell, f["y1"], z0 + d * self.cell, f["kind"], 0))

    def f_solid(self, f):
        """Explicit boxes: a bridge, stepping logs, a lookout deck. y is relative to the ground under the box's centre when `onGround`."""
        for b in f["boxes"]:
            x0, z0, x1, z1 = b["x0"], b["z0"], b["x1"], b["z1"]
            base = 0.0
            if b.get("onGround"):
                base = float(self.h[self.index_at((x0 + x1) / 2, (z0 + z1) / 2)])
            self.solids.append((x0, base + b["y0"], z0, x1, base + b["y1"], z1, b.get("kind", f.get("kind", "wood")), 1 if b.get("walk", True) else 0))
            for idx, x, z in self.cells_in(x0 + 0.01, z0 + 0.01, x1 - 0.01, z1 - 0.01):
                if b.get("blocks", True):
                    self.nospawn[idx] = True

    def f_float(self, f):
        """A floating slab: a walkable top slab `slab` thick (default 1.5) over `r` studs each way of (x, z), its top `top` studs up, and
        `tiers` stacked bands under it, each shrinking and `tier` thick (kinds from `under`, in turn), with nothing under the last: it hangs
        in the air. Reach it with `link` features (a float no link reaches fails the check)."""
        x, z, r, top = f["x"], f["z"], f["r"], f["top"]
        slab, n, step = f.get("slab", 1.5), f.get("tiers", 5), f.get("tier", 2.0)
        boxes = [{"x0": x - r, "z0": z - r, "x1": x + r, "z1": z + r, "y0": top - slab, "y1": top, "kind": f["kind"], "walk": True}]
        y = top - slab
        for i in range(n):
            half = max(1.0, r * (1 - (i + 1) / (n + 1)))
            boxes.append({"x0": x - half, "z0": z - half, "x1": x + half, "z1": z + half, "y0": y - step, "y1": y, "kind": f["under"][i % len(f["under"])], "walk": False})
            y -= step
        self.floats.append({"id": f["id"], "x": x, "z": z, "r": r, "top": top, "solid": len(self.solids)})
        self.f_solid({"boxes": boxes})

    def f_link(self, f):
        """Stairs or a bridge through points [x, z, y]: between two points at one height on a line along an axis, one deck box; otherwise
        a tread every 2 studs, `width` square, the height rounded to whole studs (so a rise of at most half the run is a step of 1 a tread).
        Treads are thin and hang in the air; a link ending at y 0 on the ground starts flush with it."""
        pts, w, kind = f["pts"], f.get("width", 5.0), f.get("kind", "dreamPath")
        boxes = []
        for (ax, az, ay), (bx, bz, by) in zip(pts, pts[1:]):
            if ay == by and (ax == bx or az == bz):
                boxes.append({"x0": min(ax, bx) - w / 2, "z0": min(az, bz) - w / 2, "x1": max(ax, bx) + w / 2, "z1": max(az, bz) + w / 2, "y0": ay - 1, "y1": ay, "kind": kind, "walk": True})
                continue
            n = max(1, math.ceil(math.hypot(bx - ax, bz - az) / 2))
            for k in range(n + 1):
                u = k / n
                y = int(math.floor(ay + (by - ay) * u + 0.5))
                px, pz = ax + (bx - ax) * u, az + (bz - az) * u
                boxes.append({"x0": px - w / 2, "z0": pz - w / 2, "x1": px + w / 2, "z1": pz + w / 2, "y0": y - 1, "y1": y, "kind": kind, "walk": True})
        self.f_solid({"boxes": boxes})

    def f_prop(self, f):
        """Fixed props: [name, x, z, yaw, scale] each, standing on the ground (or the water top for a lily pad), y + `lift`."""
        for row in f["items"]:
            name, x, z = row[0], row[1], row[2]
            yaw = row[3] if len(row) > 3 else 0.0
            scale = row[4] if len(row) > 4 else 1.0
            y = self.top(x, z) + f.get("lift", 0.0)
            if f.get("onSolid") is not None:
                y = f["onSolid"]
            self.props.append((name, x, y, z, yaw, scale))
            self.placed = getattr(self, "placed", set()) | {(name, x, y, z, yaw, scale)}

    def f_scatter(self, f):
        """`count` props of the `names` at random points of a shape (or the whole map), at least `spacing` studs from every other
        scattered prop, on a column whose kind is in `on`, on flat ground (no neighbour more than `slope` studs off), clear of paths,
        water and `avoid` circles; `near` keeps them within studs of water (reeds, lily pads use `onWater`)."""
        rng = Rng(self.seed + f.get("seed", 0) + 7919 * len(self.props))
        shape = f.get("shape", {"type": "rect", "x0": self.origin, "z0": self.origin, "x1": -self.origin, "z1": -self.origin})
        x0, z0, x1, z1 = shape_bounds(shape, 0)
        spacing = f.get("spacing", 6.0)
        placed = 0
        tries = 0
        own: list[tuple[float, float]] = []
        while placed < f["count"] and tries < f["count"] * SEPARATION_TRIES:
            tries += 1
            x, z = rng.uniform(x0, x1), rng.uniform(z0, z1)
            name = rng.choice(f["names"])
            yaw = round(rng.uniform(0, 360) / f.get("yawStep", 1)) * f.get("yawStep", 1)
            scale = rng.uniform(*f.get("scale", [0.9, 1.1]))
            if shape_distance(shape, x, z, self.seed) > 0 or abs(x) > self.size / 2 - 4 or abs(z) > self.size / 2 - 4:
                continue
            if not self._fits(x, z, f, spacing, own):
                continue
            idx = self.index_at(x, z)
            if f.get("onWater"):
                y = self.water[idx]
            else:
                y = float(self.h[idx])
            own.append((x, z))
            self.props.append((name, round(x, 2), y, round(z, 2), round(yaw, 1), round(scale, 2)))
            placed += 1

    def f_groves(self, f):
        """Planting in composed clumps (Round 19B: "intentional placement", not an even sprinkle): up to `count` clumps whose centres stand
        `path` [min, max] studs from a path, so the routes are framed and the lawns between stay open; at least `gap` studs apart, never
        where `dense` or more tall props already stand within `denseR` studs (so the bare ground is what gets planted), clear of the
        habitats, the camp (`camp` studs) and the keepClear circles. Each clump is laid out from `layout` rows
        [names, ring min, ring max, count min, count max, scale min, scale max] round its centre."""
        rng = Rng(self.seed + f.get("seed", 0) + 4421)
        n = self.n
        half = self.size / 2 - 10
        lo, hi = f.get("path", [7.0, 16.0])
        on = set(f["on"])
        tall = [(p[1], p[3]) for p in self.props if any(t in p[0] for t in ("Tree", "Arch", "Rock", "Log", "Bush", "Cap", "Den", "Burrow", "Hive"))]
        paths = [self.centre(i % n, i // n) for i in sorted(self.path_cells)]
        clear = [(h["x"], h["z"], h_r(h) + 5) for h in self.desc.get("habitats", [])] + [tuple(k) for k in self.desc.get("keepClear", [])]
        taken = [(p[1], p[3]) for p in self.props]
        centres: list[tuple[float, float]] = []

        def ground_ok(x, z) -> bool:
            if abs(x) > half or abs(z) > half:
                return False
            idx = self.index_at(x, z)
            if self.water[idx] is not None or self.nospawn[idx] or idx in self.path_cells or self.K[idx] not in on:
                return False
            i, j = idx % n, idx // n
            return all(abs(self.h[(j + dj) * n + i + di] - self.h[idx]) <= 1 for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)) if 0 <= i + di < n and 0 <= j + dj < n)

        tries = 0
        while len(centres) < f["count"] and tries < f["count"] * 400:
            tries += 1
            x, z = rng.uniform(-half, half), rng.uniform(-half, half)
            if math.hypot(x, z) < f.get("camp", 70) or not ground_ok(x, z):
                continue
            if any(math.hypot(x - a, z - b) < r for a, b, r in clear) or any(math.hypot(x - a, z - b) < f.get("gap", 30) for a, b in centres):
                continue
            d = min(math.hypot(x - a, z - b) for a, b in paths)
            if not lo <= d <= hi:
                continue
            if sum(1 for a, b in tall if math.hypot(x - a, z - b) < f.get("denseR", 24)) >= f.get("dense", 4):
                continue
            centres.append((x, z))
            mine: list[tuple[float, float]] = []
            for names, r0, r1, c0, c1, s0, s1 in f["layout"]:
                want = c0 + int(rng.next() * (c1 - c0 + 1))
                made = spins = 0
                while made < want and spins < 24:
                    spins += 1
                    ang, rad = rng.uniform(0, 2 * math.pi), rng.uniform(r0, r1)
                    px, pz = x + math.cos(ang) * rad, z + math.sin(ang) * rad
                    if not ground_ok(px, pz) or any(math.hypot(px - a, pz - b) < 2.4 for a, b in mine) or any(math.hypot(px - a, pz - b) < 3.0 for a, b in taken):
                        continue
                    if min(math.hypot(px - a, pz - b) for a, b in paths) < 3.0:
                        continue
                    mine.append((px, pz))
                    self.props.append((rng.choice(names), round(px, 2), float(self.h[self.index_at(px, pz)]), round(pz, 2), round(rng.uniform(0, 360), 1), round(rng.uniform(s0, s1), 2)))
                    made += 1
            taken += mine
        self.grove_centres = centres

    def _fits(self, x, z, f, spacing, own) -> bool:
        idx = self.index_at(x, z)
        if f.get("onWater"):
            if self.water[idx] is None or self.water_kind[idx] != "water":
                return False
        else:
            if self.water[idx] is not None or self.nospawn[idx]:
                return False
            if idx in self.path_cells and not f.get("onPath"):
                return False
            on = f.get("on")
            if on and self.K[idx] not in on:
                return False
            n = self.n
            i, j = idx % n, idx // n
            for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ii, jj = i + di, j + dj
                if 0 <= ii < n and 0 <= jj < n:
                    nb = jj * n + ii
                    if abs(self.h[nb] - self.h[idx]) > f.get("slope", 0):
                        return False
                    if not f.get("onPath") and nb in self.path_cells and f.get("pathClear", True):
                        return False
        gap = f.get("pathGap")
        if gap:
            # a canopy keeps its crowns off the path: no path column within `pathGap` studs
            n = self.n
            i, j = idx % n, idx // n
            reach_cells = int(math.ceil(gap / self.cell))
            for dj in range(-reach_cells, reach_cells + 1):
                for di in range(-reach_cells, reach_cells + 1):
                    ii, jj = i + di, j + dj
                    if 0 <= ii < n and 0 <= jj < n and (jj * n + ii) in self.path_cells and math.hypot(di, dj) * self.cell <= gap:
                        return False
        near = f.get("nearWater")
        if near:
            if not any(self.water[self.index_at(x + dx, z + dz)] is not None for dx in (-near, 0, near) for dz in (-near, 0, near)):
                return False
        for ax, az, ar in self.desc.get("keepClear", []) + f.get("avoid", []):
            if math.hypot(x - ax, z - az) < ar:
                return False
        for px in self.props:
            if math.hypot(px[1] - x, px[3] - z) < f.get("minFromAll", 2.5):
                return False
        for ox, oz in own:
            if math.hypot(ox - x, oz - z) < spacing:
                return False
        if f.get("underRoof") is False:
            for s in self.solids:
                if s[0] <= x <= s[3] and s[2] <= z <= s[5]:
                    return False
        return True

    def f_along(self, f):
        """Props beside a polyline every `every` studs from `start` to `end` (studs along it), `offset` studs to one side (`side` 1 or
        -1) or alternating (`side` 0); `parallel` turns each so its local X runs along the line (a fence)."""
        pts = f["pts"]
        segs = [(a, b, math.hypot(b[0] - a[0], b[1] - a[1])) for a, b in zip(pts, pts[1:])]
        total = sum(l for _, _, l in segs)
        s, k = f.get("start", 0.0), 0
        end = total - f.get("end", 0.0)
        names = f["names"]
        while s <= end + 1e-6:
            run = 0.0
            for a, b, l in segs:
                if run + l >= s or (a, b, l) == segs[-1]:
                    t = 0 if l == 0 else (s - run) / l
                    px, pz = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
                    dx, dz = (b[0] - a[0]) / (l or 1), (b[1] - a[1]) / (l or 1)
                    break
                run += l
            side = f.get("side", 0) or (1 if k % 2 == 0 else -1)
            x, z = px - dz * f["offset"] * side, pz + dx * f["offset"] * side
            idx = self.index_at(x, z)
            if (self.water[idx] is None or f.get("onSolid") is not None) and (idx not in self.path_cells or f.get("onPath")):
                yaw = math.degrees(math.atan2(-dz, dx)) if f.get("parallel") else f.get("yaw", 0.0)
                y = float(f["onSolid"]) if f.get("onSolid") is not None else float(self.h[idx])   # onSolid: an absolute height (an elevated track)
                self.props.append((names[k % len(names)], round(x, 2), y, round(z, 2), round(yaw, 1), f.get("scaleOne", 1.0)))
            s += f["every"]
            k += 1

    def f_hang(self, f):
        """Icicles and the like hang from cliff tops: up to `count` cliff edges (a drop of at least `drop` studs) inside the shape get one,
        at the edge, turned to face out over the drop. `scale` (default 1) sizes them, for a far wall that needs drapes to read."""
        rng = Rng(self.seed + f.get("seed", 0) + 31)
        n = self.n
        edges = []
        for idx, x, z, d in self.shape_cells(f["shape"]):
            if d > 0 or idx in self.path_cells:
                continue
            i, j = idx % n, idx // n
            for di, dj, yaw in ((1, 0, 90), (-1, 0, 270), (0, 1, 0), (0, -1, 180)):
                ii, jj = i + di, j + dj
                if 0 <= ii < n and 0 <= jj < n and self.h[idx] - self.h[jj * n + ii] >= f["drop"]:
                    edges.append((x + di * self.cell / 2, z + dj * self.cell / 2, self.h[idx], yaw))
                    break
        picked: list[tuple] = []
        while edges and len(picked) < f["count"]:
            e = edges.pop(int(rng.next() * len(edges)))
            if all(math.hypot(e[0] - p[0], e[1] - p[1]) >= f.get("spacing", 8) for p in picked):
                picked.append(e)
        for x, z, h, yaw in picked:
            self.props.append((f["name"], round(x, 2), float(h), round(z, 2), float(yaw), float(f.get("scale", 1.0))))

    def f_crag(self, f):
        """Breaks a flat cliff face into rock: up to `count` blocks stand out of walls at least `drop` studs high inside the shape. `lips` of
        them are ragged overhangs at the very top in the ground's own kind; the rest are ledges, buttresses and foot boulders in `kinds`
        (default: the ground's own). Each is one ground part a cell or more wide, flush with the wall, over ground no path uses."""
        rng = Rng(self.seed + f.get("seed", 0) + 57)
        n, cell = self.n, self.cell
        taken = [(q[1], q[3]) for q in self.props if abs(q[2] - self.height(q[1], q[3])) < 60]
        edges = []
        for idx, x, z, d in self.shape_cells(f["shape"]):
            if d > 0 or idx in self.path_cells or self.water[idx] is not None:
                continue
            i, j = idx % n, idx // n
            for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ii, jj = i + di, j + dj
                if 0 <= ii < n and 0 <= jj < n and self.h[idx] - self.h[jj * n + ii] >= f["drop"]:
                    edges.append((i, j, di, dj))
        used: set[tuple] = set()
        placed = 0
        while edges and placed < f["count"]:
            i, j, di, dj = edges.pop(int(rng.next() * len(edges)))
            top = self.h[j * n + i]
            low = self.h[(j + dj) * n + i + di]
            roll, want = rng.next(), 1 + int(rng.next() * 3)
            lip = roll < f.get("lips", 0.4)
            if lip:
                y1, y0, out = top, top - rng.uniform(1.0, 2.4), rng.uniform(0.6, 1.5)
            elif roll > 0.85:
                y0, out = low - 0.5, rng.uniform(1.0, 1.9)
                y1 = low + rng.uniform(1.2, min(4.0, top - low - 0.5))
            else:
                y1 = low + rng.uniform(0.35, 0.85) * (top - low)
                y0, out = max(low, y1 - rng.uniform(1.6, 5.0)), rng.uniform(0.7, 1.8)
            run = []
            for k in range(want):  # along the wall while it stays this high and the ground outside stays this low
                a, b = i + k * abs(dj), j + k * abs(di)
                if not (0 <= a < n and 0 <= b < n and 0 <= a + di < n and 0 <= b + dj < n):
                    break
                inner, outer = b * n + a, (b + dj) * n + a + di
                if (a, b, di, dj) in used or outer in self.path_cells or self.water[inner] is not None or self.water[outer] is not None:
                    break
                if self.h[inner] < y1 - 0.01 or (lip and self.h[inner] != top) or self.h[outer] > y0 + 0.51:
                    break
                run.append((a, b))
            if not run:
                continue
            x0, z0 = self.origin + run[0][0] * cell, self.origin + run[0][1] * cell
            x1, z1 = self.origin + (run[-1][0] + 1) * cell, self.origin + (run[-1][1] + 1) * cell
            if di:
                x0, x1 = (x1, x1 + out) if di > 0 else (x0 - out, x0)
            else:
                z0, z1 = (z1, z1 + out) if dj > 0 else (z0 - out, z0)
            mx, mz = (x0 + x1) / 2, (z0 + z1) / 2
            if math.hypot(mx, mz) < 30 or any(math.hypot(mx - a, mz - b) < 3.2 for a, b in taken):
                continue
            kinds = f.get("kinds")
            kind = self.K[j * n + i] if lip or not kinds else kinds[int(rng.next() * len(kinds))]
            self.solids.append((round(x0, 2), round(y0, 2), round(z0, 2), round(x1, 2), round(y1 - (0 if not lip else 0.02), 2), round(z1, 2), kind, 0))
            used.update((a, b, di, dj) for a, b in run)
            placed += 1

    def f_sea(self, f):
        """Round 19A: the outline of the whole ground, an irregular polygon `pts` (bays, headlands, any shape): everything outside it is sea
        (`bed` under `water`, locked, no spawns); a `beach` band of studs inside it wears `beachKind` and is brought down to `beachH`.
        Cells outside the polygon's bounding radii are decided without the polygon walk."""
        pts = f["pts"]
        radii = [math.hypot(x, z) for x, z in pts]
        rmin, rmax = min(radii) - f.get("wobble", 0.0), max(radii) + f.get("wobble", 0.0)
        shape = {"type": "poly", "pts": pts, "wobble": f.get("wobble", 0.0)}
        beach = f.get("beach", 0.0)
        for j in range(self.n):
            for i in range(self.n):
                idx = j * self.n + i
                x, z = self.centre(i, j)
                r = math.hypot(x, z)
                if r < rmin - beach - 1:
                    continue
                d = 1.0 if r > rmax + 1 else shape_distance(shape, x, z)
                if d > 0:
                    self.H[idx] = f["bed"]
                    self.K[idx] = f.get("kind", "bed")
                    self.lock[idx] = True
                    self.water[idx] = f["water"]
                    self.water_kind[idx] = f.get("waterKind", "water")
                    self.nospawn[idx] = True
                elif beach and d > -beach and not self.lock[idx]:
                    self.H[idx] = min(self.H[idx], f.get("beachH", 1.0))
                    self.K[idx] = f.get("beachKind", "sand")

    def f_ridge(self, f):
        """Round 19A: a ridge, cliff band or bluff along the polyline `pts`: `h` (a height, or one per point) high over `width` studs, then
        ledges of `ledge` studs each stepping down by `step` studs (terraces 2+ columns wide merge into few parts), the cap of each level
        in the next of `kinds` (two or more rock tones, moss caps: the kinds' tops are grass), the edge roughened by `wobble` studs.
        Only raises ground. `gaps` [[x, z, r], ...] leave a pass open (a path crosses there)."""
        pts, w = f["pts"], f["width"] / 2.0
        hs = f["h"] if isinstance(f["h"], list) else [f["h"]] * len(pts)
        ledge, step, wob = f.get("ledge", 4.0), f.get("step", 3), f.get("wobble", 2.5)
        kinds = f.get("kinds", [f.get("kind", "mossCliff")])
        levels = f.get("levels", 5)
        xs = [p[0] for p in pts]
        zs = [p[1] for p in pts]
        pad = w + ledge * levels + wob + 2
        seg = [math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:])]
        total = sum(seg) or 1.0
        for idx, x, z in self.cells_in(min(xs) - pad, min(zs) - pad, max(xs) + pad, max(zs) + pad):
            if self.lock[idx]:
                continue
            if any(math.hypot(x - gx, z - gz) <= gr for gx, gz, gr in f.get("gaps", [])):
                continue
            d, at, k = polyline_nearest(pts, x, z)
            d += wob * (vnoise(x / 11.0, z / 11.0, self.seed + 9) - 0.5) * 2.0
            run = sum(seg[:k])
            t = 0.0 if seg[k] == 0 else min(1.0, max(0.0, (at - run) / seg[k]))
            hh = hs[k] + (hs[k + 1] - hs[k]) * t
            top = round(hh / step) * step
            level = 0 if d <= w else int((d - w) / ledge) + 1
            if level > levels:
                continue
            top -= level * step
            if top > self.H[idx] + 0.4:
                self.H[idx] = float(top)
                self.K[idx] = kinds[min(level, len(kinds) - 1)] if f.get("kindsByLevel", True) else kinds[0]

    def f_islet(self, f):
        """Round 19A: offshore rocks and sea stacks: `rocks` [[x, z, r, h], ...], each a rough knob of rock `h` over the sea, out of the water."""
        for x0, z0, r, h in f["rocks"]:
            for idx, x, z in self.cells_in(x0 - r - 2, z0 - r - 2, x0 + r + 2, z0 + r + 2):
                rough = r * (0.8 + 0.4 * vnoise(x / 4.0, z / 4.0, self.seed + 13))
                if math.hypot(x - x0, z - z0) <= rough:
                    self.H[idx] = float(h if math.hypot(x - x0, z - z0) <= rough * 0.6 else max(1, h - 2))
                    self.K[idx] = f.get("kind", "mossCliff")
                    self.water[idx] = None
                    self.water_kind[idx] = None
                    self.lock[idx] = True
                    self.nospawn[idx] = True

    def f_coarse(self, f):
        """Round 19A, performance: ground the player can never reach (the far mountains) is rounded to broad terraces of `step` studs and
        re-skinned `kind`, so its columns merge into a few large boxes. Cells within `keep` studs of a path or a habitat, and everything
        within `minR` of the camp, are left alone; walkability is judged from the ground as it stands (paths are cut later)."""
        step, minr, keep = f.get("step", 4), f.get("minR", 120.0), f.get("keep", 12.0)
        n = self.n
        walk = reach(self, (0.0, 0.0), WALK + 1)
        near = [list(c) for c in f.get("near", [])]
        for k, (x, z) in enumerate([(h["x"], h["z"]) for h in self.desc.get("habitats", [])]):
            near.append([x, z, h_r(self.desc["habitats"][k]) + 6])
        paths = [p["pts"] for p in self.desc["features"] if p["type"] == "path"]
        chosen: set[int] = set()
        for idx in range(n * n):
            if walk[idx] or self.lock[idx] or self.water[idx] is not None:
                continue
            x, z = self.centre(idx % n, idx // n)
            if math.hypot(x, z) < minr or any(math.hypot(x - a, z - b) < r for a, b, r in near):
                continue
            if any(polyline_nearest(p, x, z)[0] < keep for p in paths):
                continue
            jit = f.get("jitter", 0.0) * (vnoise(x / 7.0, z / 7.0, self.seed + 91) - 0.5) * 2.0   # wanders the terrace edge so no run is dead straight
            self.h[idx] = int(round((self.h[idx] + jit) / step) * step)
            if f.get("kind"):
                self.K[idx] = f["kind"]
            chosen.add(idx)
        block = f.get("block", 1)
        if block > 1:
            # whole blocks of block x block columns take the block's tallest height and commonest kind, so a diagonal edge steps in
            # `block` columns, not one (half the parts along every slope the player never walks)
            for bj in range(0, n - block + 1, block):
                for bi in range(0, n - block + 1, block):
                    cells = [(bj + dj) * n + bi + di for dj in range(block) for di in range(block)]
                    if not all(c in chosen for c in cells):
                        continue
                    top = max(self.h[c] for c in cells)
                    kinds = [self.K[c] for c in cells]
                    kind = max(set(kinds), key=kinds.count)
                    for c in cells:
                        self.h[c] = top
                        self.K[c] = kind

    # --- the build ---------------------------------------------------------------------------------------------------------------

    def run(self):
        late = {"path", "under", "roof", "solid", "prop", "scatter", "hang", "crag", "spot", "fx", "along", "sight", "float", "link", "groves"}
        post = {"coarse"}   # on the whole-stud ground, before the late features read it
        feats = self.desc["features"]
        for f in feats:
            if f["type"] not in late and f["type"] not in post:
                getattr(self, "f_" + f["type"])(f)
        self.quantise()
        self.clean(self.desc.get("cleanPasses", 3))
        for f in feats:
            if f["type"] in post:
                getattr(self, "f_" + f["type"])(f)
        for f in feats:
            if f["type"] in late:
                getattr(self, "f_" + f["type"])(f)
        self.clear_camp()
        self.base = min(self.h) - 2
        return self

    def clear_camp(self):
        """Nothing stands where the camp works: a prop whose blocks enter a station's row of workers, the ship's pad, the Peddler's spot or
        the view behind the spawn is taken out. What belongs there on purpose is in CAMP_KEEP; a placed prop wants moving in the JSON."""
        self.camp_cut = [p for p in self.props if p[0] not in CAMP_KEEP and camp_hit(self.kit, p)]
        cut = {id(p) for p in self.camp_cut}
        self.props = [p for p in self.props if id(p) not in cut]


# --- merging ------------------------------------------------------------------------------------------------------------------------------

def h_r(hab: dict) -> float:
    return hab.get("r", 10.0)


def merge_cells(cells: set[int], n: int, chunk: int, free: set[int] | None = None, both: bool = False) -> list[tuple[int, int, int, int]]:
    """Greedy rectangles covering a set of cells (all of one key) exactly once, never crossing a chunk border: (i, j, w, d) in cells.
    `free` cells may be covered too, any number of times (a column whose part would be hidden inside the ground there anyway), so a
    rectangle can run under a higher column instead of stopping at it."""
    free = free or set()
    out = []
    done: set[int] = set()

    def ok(c: int) -> bool:
        return (c in cells and c not in done) or (c in free and c not in cells)

    for idx in sorted(cells):
        if idx in done:
            continue
        i, j = idx % n, idx // n
        ci1 = min(n, (i // chunk + 1) * chunk)
        cj1 = min(n, (j // chunk + 1) * chunk)
        w = 1
        while i + w < ci1 and ok(j * n + i + w):
            w += 1
        d = 1
        while j + d < cj1 and all(ok((j + d) * n + i + q) for q in range(w)):
            d += 1
        if both:
            # Round 19A: also grow depth first and keep whichever rectangle covers more of the set (fewer parts on diagonal ribbons and ledges)
            d2 = 1
            while j + d2 < cj1 and ok((j + d2) * n + i):
                d2 += 1
            w2 = 1
            while i + w2 < ci1 and all(ok((j + q) * n + i + w2) for q in range(d2)):
                w2 += 1
            if w2 * d2 > w * d:
                w, d = w2, d2
        # trim free-only rows and columns off the far edges: they add nothing
        while d > 1 and not any(((j + d - 1) * n + i + q) in cells for q in range(w)):
            d -= 1
        while w > 1 and not any(((j + r) * n + i + w - 1) in cells for r in range(d)):
            w -= 1
        for dj in range(d):
            for q in range(w):
                c = (j + dj) * n + i + q
                if c in cells:
                    done.add(c)
        out.append((i, j, w, d))
    return out


def side_mask(world: World, i, j, w, d, level: int) -> int:
    """Which of a rectangle's four sides show: a side shows where any neighbour beyond it is lower than `level` (the top of what
    shows on that side: the cap's bottom for a cap, so a 1-stud step shows the cap's side; the body's top for a body)."""
    n, h = world.n, world.h
    mask = 0
    for side, cells in (("xp", [(i + w, j + q) for q in range(d)]), ("xn", [(i - 1, j + q) for q in range(d)]),
                        ("zp", [(i + q, j + d) for q in range(w)]), ("zn", [(i + q, j - 1) for q in range(w)])):
        for ci, cj in cells:
            if not (0 <= ci < n and 0 <= cj < n) or h[cj * n + ci] < level:
                mask |= FACE_BITS[side]
                break
    return mask


def build_parts(world: World):
    n, h, K = world.n, world.h, world.K
    both = bool(world.desc.get("mergeBoth"))
    kinds = world.kit["kinds"]
    caps: dict[tuple, set] = {}
    bodies: dict[tuple, set] = {}
    for idx in range(n * n):
        caps.setdefault((h[idx], K[idx]), set()).add(idx)
        i, j = idx % n, idx // n
        low = min(h[jj * n + ii] if 0 <= ii < n and 0 <= jj < n else world.base
                  for ii, jj in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)))
        if low < h[idx] - 1:
            bodies.setdefault((h[idx], kinds[K[idx]]["body"], K[idx]), set()).add(idx)
    # the lowest neighbour of every column: a part at level L may run under a column whose four neighbours all reach L (its volume
    # there is inside the ground, below every face anyone can see)
    floor = [0] * (n * n)
    for idx in range(n * n):
        i, j = idx % n, idx // n
        floor[idx] = min(h[jj * n + ii] if 0 <= ii < n and 0 <= jj < n else world.base
                         for ii, jj in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)))
    cap_rows = []
    for (top, kind), cells in sorted(caps.items()):
        free = {c for c in range(n * n) if h[c] > top and floor[c] >= top} if len(cells) > 1 else set()
        for i, j, w, d in merge_cells(cells, n, world.chunk, free, both):
            cap_rows.append((i, j, w, d, top, kind, side_mask(world, i, j, w, d, top)))
    body_rows = []
    for (top, _, kind), cells in sorted(bodies.items()):
        free = {c for c in range(n * n) if h[c] >= top and floor[c] >= top - 1} if len(cells) > 1 else set()
        for i, j, w, d in merge_cells(cells, n, world.chunk, free, both):
            body_rows.append((i, j, w, d, top - 1, kind, side_mask(world, i, j, w, d, top - 1)))
    waters: dict[tuple, set] = {}
    for idx in range(n * n):
        if world.water[idx] is not None:
            bottom = world.water_bottom[idx] if world.water_bottom[idx] is not None else h[idx]
            waters.setdefault((bottom, world.water[idx], world.water_kind[idx]), set()).add(idx)
    water_rows = []
    for (bottom, top, kind), cells in sorted(waters.items(), key=lambda kv: (kv[0][0], kv[0][1], kv[0][2])):
        for i, j, w, d in merge_cells(cells, n, world.chunk, None, both):
            water_rows.append((i, j, w, d, float(bottom), float(top), kind))
    return cap_rows, body_rows, water_rows


# --- checks -----------------------------------------------------------------------------------------------------------------------

def reach(world: World, start: tuple[float, float], climb: int) -> list[bool]:
    """Cells reachable from a point walking over columns, stepping up at most `climb` studs (down any height). Water is wadeable."""
    n, h = world.n, world.h
    seen = [False] * (n * n)
    s = world.index_at(*start)
    seen[s] = True
    q = deque([s])
    while q:
        idx = q.popleft()
        i, j = idx % n, idx // n
        for ii, jj in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
            if 0 <= ii < n and 0 <= jj < n:
                nb = jj * n + ii
                if not seen[nb] and h[nb] - h[idx] <= climb:
                    seen[nb] = True
                    q.append(nb)
    return seen


def float_problems(world: World) -> list[str]:
    """Every floating slab's top must be walkable from the camp: from a reachable ground column (the tread at most WALK above it) up a
    chain of walkable solids whose footprints touch and whose tops differ by at most WALK."""
    walk = reach(world, (0.0, 0.0), WALK)
    decks = [(i, s) for i, s in enumerate(world.solids) if s[7] == 1]
    seen: set[int] = set()
    queue: deque[int] = deque()
    for i, s in decks:
        top = s[4]
        if any(walk[idx] and top - world.h[idx] <= WALK for idx, _, _ in world.cells_in(s[0] - 1.0, s[2] - 1.0, s[3] + 1.0, s[5] + 1.0)):
            seen.add(i)
            queue.append(i)
    while queue:
        a = world.solids[queue.popleft()]
        for i, s in decks:
            if i not in seen and abs(s[4] - a[4]) <= WALK and s[0] <= a[3] + 0.5 and a[0] <= s[3] + 0.5 and s[2] <= a[5] + 0.5 and a[2] <= s[5] + 0.5:
                seen.add(i)
                queue.append(i)
    return [f"floating slab {f['id']} at ({f['x']}, {f['z']}) top {f['top']} is not reachable on foot from the camp" for f in world.floats if f["solid"] not in seen]


def traps(world: World) -> int:
    """Columns from which the camp cannot be reached even with a jump (a pit or a ledge boxed in by walls higher than JUMP)."""
    n, h = world.n, world.h
    back = [False] * (n * n)
    s = world.index_at(0.0, 0.0)
    back[s] = True
    q = deque([s])
    while q:   # walking backwards: a neighbour can come here if this column is at most JUMP above it
        idx = q.popleft()
        i, j = idx % n, idx // n
        for ii, jj in ((i + 1, j), (i - 1, j), (i, j + 1), (i, j - 1)):
            if 0 <= ii < n and 0 <= jj < n:
                nb = jj * n + ii
                if not back[nb] and h[idx] - h[nb] <= JUMP:
                    back[nb] = True
                    q.append(nb)
    edge = world.desc.get("edgeIgnore", 0)
    count = 0
    for idx in range(n * n):
        i, j = idx % n, idx // n
        if min(i, j, n - 1 - i, n - 1 - j) < edge:
            continue
        x, z = world.centre(i, j)
        if any(a <= x <= c and b <= z <= e for a, b, c, e in world.desc.get("trapIgnore", [])):
            continue   # the far mountains: sheer terraces nobody can reach, so nobody can be stuck on them
        if not back[idx] and not (world.desc.get("seaTrapsOk") and world.water[idx] is not None and world.H[idx] <= -2):
            count += 1
    return count


def must_reach(world: World) -> list[tuple[str, float, float]]:
    """The points every player must reach on foot: the shrine, the landmarks, the biome centres and every spot not marked `jump`."""
    pts = [("Shrine", world.desc["shrine"][0], world.desc["shrine"][1])]
    for name, x, z in world.desc.get("landmarks", []):
        pts.append((name, x, z))
    for s in world.spots:
        if not s.get("jump"):
            pts.append((s["id"], s["x"], s["z"]))
    return pts


def prop_roof(world: World, prop: tuple) -> tuple[float, tuple[float, float, float, float]]:
    """(the top of a placed prop's colliding boxes in studs, its footprint x0, z0, x1, z1): what a jump lands on. Yaws of 90 and 270 swap the axes."""
    name, x, y, z, yaw, scale = prop
    boxes = [b for b in world.kit["recipes"][name]["boxes"] if b.get("collide")]
    hx = max(abs(b["at"][0]) + b["size"][0] / 2 for b in boxes) * scale
    hz = max(abs(b["at"][2]) + b["size"][2] / 2 for b in boxes) * scale
    if round(yaw) % 180 == 90:
        hx, hz = hz, hx
    return y + max(b["at"][1] + b["size"][1] / 2 for b in boxes) * scale, (x - hx, z - hz, x + hx, z + hz)


def parkour_problems(world: World) -> list[str]:
    """Each `parkour` route of the description ({id, steps: [[prop, x, z], ...]}): every step is a placed prop with a colliding roof, the
    gap from one roof's footprint to the next is under PARKOUR_GAP studs, and no climb (the first from the ground it stands on) is PARKOUR_RISE or more."""
    problems = []
    for route in world.desc.get("parkour", []):
        prev = None
        for name, sx, sz in route["steps"]:
            found = [p for p in world.props if p[0] == name and abs(p[1] - sx) < 0.01 and abs(p[3] - sz) < 0.01]
            if not found:
                problems.append(f"parkour {route['id']}: no {name} at ({sx}, {sz})")
                prev = None
                continue
            roof, box = prop_roof(world, found[0])
            if prev is None:
                rise = roof - world.top(sx, sz)
            else:
                gx = max(0.0, box[0] - prev[1][2], prev[1][0] - box[2])
                gz = max(0.0, box[1] - prev[1][3], prev[1][1] - box[3])
                gap, rise = math.hypot(gx, gz), roof - prev[0]
                if gap >= PARKOUR_GAP:
                    problems.append(f"parkour {route['id']}: the gap to {name} at ({sx}, {sz}) is {gap:.1f} studs (under {PARKOUR_GAP})")
            if rise >= PARKOUR_RISE:
                problems.append(f"parkour {route['id']}: the climb to {name} at ({sx}, {sz}) is {rise:.1f} studs (under {PARKOUR_RISE})")
            prev = (roof, box)
    return problems


def _near_ring(pts, x0, z0, x1, z1, reach):
    """True when a footprint rectangle comes within  studs of the polyline."""
    for a, b in zip(pts, pts[1:]):
        length = math.hypot(b[0] - a[0], b[1] - a[1])
        for s in range(int(length) + 1):
            px, pz = a[0] + (b[0] - a[0]) * s / length, a[1] + (b[1] - a[1]) * s / length
            if math.hypot(max(0.0, x0 - px, px - x1), max(0.0, z0 - pz, pz - z1)) < reach:
                return True
    return False


def prop_boxes(world: World, prop: tuple):
    """(top, bottom, x0, z0, x1, z1) of each colliding box of a placed prop, in studs (yaws of 90 and 270 swap the axes)."""
    name, x, y, z, yaw, scale = prop
    swap = round(yaw) % 180 == 90
    for b in world.kit["recipes"][name]["boxes"]:
        if b.get("collide"):
            hx, hz = b["size"][0] / 2 * scale, b["size"][2] / 2 * scale
            cx, cz = b["at"][0] * scale, b["at"][2] * scale
            if swap:
                hx, hz, cx, cz = hz, hx, cz, cx
            yield (y + (b["at"][1] + b["size"][1] / 2) * scale, y + (b["at"][1] - b["size"][1] / 2) * scale, x + cx - hx, z + cz - hz, x + cx + hx, z + cz + hz)


def ring_problems(world: World) -> list[str]:
    """The ring key of the description (a raised closed track {pts, height, stops: [[prop, x, z], ...]}): the polyline closes, rail pieces
    and pylons stand at the height and every 10 and 20 studs, there are four stops on ground at that height reached on foot from the camp,
    each beside the track, and nothing under it is blocked: no colliding box reaches the beam, none stands in a pylon, and the ground stays well under it."""
    ring = world.desc.get("ring")
    if not ring:
        return []
    pts, height, problems = ring["pts"], ring["height"], []
    if pts[0] != pts[-1]:
        problems.append("ring: the polyline does not close")
    length = sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))
    rails = [p for p in world.props if p[0] == "HoverRail"]
    pylons = [p for p in world.props if p[0] == "HoverPylon"]
    if len(rails) != round(length / 10):
        problems.append(f"ring: {len(rails)} rail pieces for {length:.0f} studs of track")
    if len(pylons) < length / 20:
        problems.append(f"ring: {len(pylons)} pylons for {length:.0f} studs of track")
    if any(abs(p[2] - height) > 0.01 for p in rails):
        problems.append(f"ring: a rail piece is not {height} studs up")
    if any(abs(p[2]) > 0.01 for p in pylons):
        problems.append("ring: a pylon does not stand at the ground datum")
    if len(ring["stops"]) != 4:
        problems.append(f"ring: {len(ring['stops'])} stops, four wanted")
    walk = reach(world, (0.0, 0.0), WALK)
    for name, sx, sz, *_ in ring["stops"]:   # a stop may carry its id as a fourth entry
        found = [p for p in world.props if p[0] == name and abs(p[1] - sx) < 0.01 and abs(p[3] - sz) < 0.01]
        if not found:
            problems.append(f"ring: no {name} at ({sx}, {sz})")
            continue
        if abs(found[0][2] - height) > 0.01 or world.height(sx, sz) != height:
            problems.append(f"ring: the stop at ({sx}, {sz}) does not stand on ground {height} studs up")
        if not walk[world.index_at(sx, sz)]:
            problems.append(f"ring: the stop at ({sx}, {sz}) is not reachable on foot")
        if not _near_ring(pts, *prop_roof(world, found[0])[1], 3.0):
            problems.append(f"ring: the stop at ({sx}, {sz}) is not beside the track")
    for p in world.props:
        if p[0] in ("HoverRail", "HoverPylon", "HoverStop"):
            continue
        for top, bottom, x0, z0, x1, z1 in prop_boxes(world, p):
            if top > height - 0.5 and _near_ring(pts, x0, z0, x1, z1, 1.25):
                problems.append(f"ring: {p[0]} at ({p[1]}, {p[3]}) reaches the track")
            if any(x0 < q[1] + 1.25 and q[1] - 1.25 < x1 and z0 < q[3] + 1.25 and q[3] - 1.25 < z1 for q in pylons):
                problems.append(f"ring: {p[0]} at ({p[1]}, {p[3]}) stands in a pylon")
    for idx, x, z in world.cells_in(-world.size / 2, -world.size / 2, world.size / 2, world.size / 2):
        if world.h[idx] > height - 6 and idx not in world.path_cells and _near_ring(pts, x - 1, z - 1, x + 1, z + 1, 1.25) \
                and not any(abs(x - s[1]) < 8 and abs(z - s[2]) < 8 for s in ring["stops"]):
            problems.append(f"ring: the ground under the track at ({x}, {z}) is {world.h[idx]} studs up")
            break
    return problems


def quest_point(world: World, quest: dict) -> tuple[float, float, float]:
    """(x, z, the roof top) of the last step of the parkour route a quest step names."""
    route = [r for r in world.desc.get("parkour", []) if r["id"] == quest["route"]][0]
    name, sx, sz = route["steps"][-1]
    found = [p for p in world.props if p[0] == name and abs(p[1] - sx) < 0.01 and abs(p[3] - sz) < 0.01][0]
    return sx, sz, prop_roof(world, found)[0]


def shortcut_problems(world: World) -> list[str]:
    """B67: every PowerNode is paired with exactly one named shortcut, each shortcut's prop has a recipe and is absent (closed), and the
    B68 quest steps sit on the end of their parkour route."""
    problems = []
    nodes = {(p[1], p[3]) for p in world.props if p[0] == "PowerNode"}
    paired = [tuple(s["node"]) for s in world.desc.get("shortcuts", [])]
    if world.desc.get("shortcuts") is not None and (set(paired) != nodes or len(paired) != len(set(paired))):
        problems.append(f"shortcuts: the {len(nodes)} power nodes and the {len(paired)} shortcuts are not paired one to one")
    ids = [s["id"] for s in world.desc.get("shortcuts", [])]
    if len(ids) != len(set(ids)):
        problems.append("shortcuts: an id is used twice")
    for s in world.desc.get("shortcuts", []):
        if s["prop"] not in world.kit["recipes"]:
            problems.append(f"shortcut {s['id']}: {s['prop']} has no recipe")
        if s.get("state", "closed") != "closed" or any(p[0] == s["prop"] and abs(p[1] - s["x"]) < 0.5 and abs(p[3] - s["z"]) < 0.5 for p in world.props):
            problems.append(f"shortcut {s['id']}: its prop must be absent (closed) in the pilot")
    for q in world.desc.get("questSteps", []):
        if not [r for r in world.desc.get("parkour", []) if r["id"] == q["route"]]:
            problems.append(f"quest step {q['id']}: no parkour route {q['route']}")
    return problems


def undercity_problems(world: World) -> list[str]:
    """B66: the Undercity (the `undercity` key {x, z, r, floor, lift, ramps}) is a lower walkable level: its floor is `floor` studs, it has a roof
    deck, and from its lift spot every ramp top and the camp are reached on foot stepping up one stud at a time (no drop-in only)."""
    u = world.desc.get("undercity")
    if not u:
        return []
    problems = []
    if world.height(u["lift"][0], u["lift"][1]) != u["floor"]:
        problems.append("undercity: the lift spot is not on the floor")
    if len(u["ramps"]) < 2:
        problems.append("undercity: fewer than two ramps")
    if not any(s[6] in ("undercity", "street") and s[4] <= 0.01 for s in world.solids):  # the roof deck wears the street above it
        problems.append("undercity: no roof deck")
    out = reach(world, tuple(u["lift"]), WALK)
    for rx, rz in u["ramps"]:
        if world.height(rx, rz) != 0 or not out[world.index_at(rx, rz)]:
            problems.append(f"undercity: the ramp top at ({rx}, {rz}) is not reached up one stud at a time from the lift")
    if not out[world.index_at(0.0, 0.0)]:
        problems.append("undercity: the camp is not reached on foot from the Undercity")
    return problems


# --- the R19 variant's own checks: reachable area, habitats, empty expanses ------------------------------------------------------------------

LOOP_SPOKES = 4
STRAIGHT_LIMIT = 24.0         # studs: the longest dead-straight lake shore or cliff edge a variant may have
BROAD_CELLS = 5              # cells: water this wide (10 studs) is a lake or pond, narrower is a stream
CLIFF_STEP = 3               # studs between touching columns that make a cliff edge
LOOP_GAP = 3                 # cells of water a bridge may span inside the loop ribbon
EMPTY_RADIUS = 16.0          # studs: no walkable circle this wide may hold nothing at all (Round 19A: "the outer map is excessively open")
EMPTY_CAMP_CLEAR = 38.0      # studs from the camp: the camp's own keep-clear lawn is not held to it
HEADROOM = 3.0               # studs of air a habitat point needs above its ground
POINT_SEPARATION = 5.0       # studs between two points of a habitat
POINT_PATH_GAP = 4.0         # studs a habitat point keeps from a path column (a lane stays clear)
HABITAT_KINDS = ("clover", "dandelion", "bloom", "den", "ridge", "stream", "grove", "cave", "glade", "viewpoint")
HABITAT_MIN = {"clover": 3, "dandelion": 2, "bloom": 2, "den": 2, "ridge": 1, "stream": 2, "grove": 3, "cave": 2, "glade": 1, "viewpoint": 2}
MEADOW_KINDS = ("clover", "dandelion", "bloom", "den", "ridge", "stream", "viewpoint")


def reach_area(world: World) -> float:
    """Studs squared of ground reachable on foot from the camp (the generator's own flood, climb WALK; water is wadeable, so it counts)."""
    return sum(reach(world, (0.0, 0.0), WALK)) * world.cell * world.cell


def dry_area(world: World) -> float:
    """The same flood without the water cells (a lake or sea nobody is meant to walk): the land the owner's 30 to 40% is about."""
    walk = reach(world, (0.0, 0.0), WALK)
    return sum(1 for k, w in enumerate(walk) if w and world.water[k] is None) * world.cell * world.cell


def region_of(world: World, x: float, z: float) -> str:
    """The biome a point is in by the description's `regions` circles (name: [x, z, radius]); Meadow outside them all."""
    for name, (rx, rz, rr) in world.desc.get("regions", {}).items():
        if math.hypot(x - rx, z - rz) <= rr:
            return name
    return "Meadow"


def interest_cells(world: World) -> list[bool]:
    """Cells that hold something to look at: a prop's footprint, a path, water, a height change of 2 or more to a neighbour, a landmark."""
    n, h = world.n, world.h
    seen = [False] * (n * n)
    for p in world.props:
        seen[world.index_at(p[1], p[3])] = True
    for idx in world.path_cells:
        seen[idx] = True
    for idx in range(n * n):
        if world.water[idx] is not None:
            seen[idx] = True
        i, j = idx % n, idx // n
        for ii, jj in ((i + 1, j), (i, j + 1)):
            if ii < n and jj < n and abs(h[jj * n + ii] - h[idx]) >= 2:
                seen[idx] = seen[jj * n + ii] = True
    marks = [tuple(world.desc["shrine"] + [12])] + [(x, z, 8) for _, x, z in world.desc.get("landmarks", [])] + [tuple(k) for k in world.desc.get("keepClear", [])[1:]]
    for mx, mz, mr in marks:
        for idx, x, z in world.cells_in(mx - mr, mz - mr, mx + mr, mz + mr):
            if math.hypot(x - mx, z - mz) <= mr:
                seen[idx] = True
    return seen


def empty_expanses(world: World, radius: float = EMPTY_RADIUS, clear: float = EMPTY_CAMP_CLEAR) -> list[tuple[float, float]]:
    """Centres of walkable circles of `radius` studs that hold nothing (no prop, path, water or 2-stud height change, nothing lying in the
    camp's keep-clear): the open lawns the owner named. A circle counts only if every cell in it is reachable ground."""
    n, cell = world.n, world.cell
    walk = reach(world, (0.0, 0.0), WALK)
    interest = interest_cells(world)
    ok = [[(walk[j * n + i] and not interest[j * n + i] and math.hypot(*world.centre(i, j)) >= clear) for i in range(n)] for j in range(n)]
    pre = [[0] * (n + 1) for _ in range(n)]   # row prefix sums of the blocked cells
    for j in range(n):
        for i in range(n):
            pre[j][i + 1] = pre[j][i] + (0 if ok[j][i] else 1)
    r = int(radius // cell)
    rows = [(dj, int(math.sqrt(max(0.0, (radius / cell) ** 2 - dj * dj)))) for dj in range(-r, r + 1)]
    found = []
    for j in range(r, n - r):
        for i in range(r, n - r):
            if not ok[j][i] or math.hypot(*world.centre(i, j)) < clear + radius:
                continue
            if all(pre[j + dj][i + hw + 1] - pre[j + dj][i - hw] == 0 for dj, hw in rows):
                found.append(world.centre(i, j))
    return found


def point_ok(world: World, walk: list[bool], x: float, z: float) -> bool:
    """A habitat point: walkable reachable ground, dry, flat (no neighbour more than a stud off), off every path lane, under open sky, on no deck."""
    n = world.n
    if abs(x) > world.size / 2 - 6 or abs(z) > world.size / 2 - 6:
        return False
    idx = world.index_at(x, z)
    if not walk[idx] or world.water[idx] is not None or world.nospawn[idx] or not world.kit["kinds"][world.K[idx]].get("spawn", True):
        return False
    i, j = idx % n, idx // n
    g = world.h[idx]
    for dj in range(-2, 3):
        for di in range(-2, 3):
            ii, jj = i + di, j + dj
            if 0 <= ii < n and 0 <= jj < n:
                nb = jj * n + ii
                if abs(world.h[nb] - g) > 1 and abs(di) + abs(dj) <= 2:
                    return False
                if nb in world.path_cells and math.hypot(di, dj) * world.cell <= POINT_PATH_GAP:
                    return False
                if world.water[nb] is not None and abs(di) + abs(dj) <= 1:
                    return False
    for s in world.solids:
        if s[0] - 0.5 <= x <= s[3] + 0.5 and s[2] - 0.5 <= z <= s[5] + 0.5 and s[4] > g - 0.01 and s[1] < g + HEADROOM:
            return False
    for p in world.props:
        if math.hypot(p[1] - x, p[3] - z) < 1.6:
            return False
    return True


def habitat_points(world: World, hab: dict, walk: list[bool]) -> list[tuple[float, float]]:
    """6 to 12 spawn points for a habitat: first beside its anchor props (a burrow, a hive, a den: four spots round each, 3 studs out), then
    spaced samples of its circle, every one passing point_ok and at least POINT_SEPARATION studs from the others."""
    want = hab.get("count", 8)
    cx, cz, r = hab["x"], hab["z"], hab["r"]
    names = set(hab.get("anchors", []))
    cand: list[tuple[float, float]] = []
    anchors = [p for p in world.props if p[0] in names and math.hypot(p[1] - cx, p[3] - cz) <= r + 4]
    for p in sorted(anchors, key=lambda q: (round(math.atan2(q[3] - cz, q[1] - cx), 1), q[1])):
        for k in range(4):
            a = math.radians(p[4] + 90 * k + 45)
            cand.append((round(p[1] + math.cos(a) * hab.get("anchorR", 3.2), 2), round(p[3] + math.sin(a) * hab.get("anchorR", 3.2), 2)))
    rng = Rng(world.seed + 7000 + sum(map(ord, hab["id"])))
    for _ in range(400):
        a, d = rng.uniform(0, math.tau), r * math.sqrt(rng.uniform(0.04, 1.0))
        cand.append((round(cx + math.cos(a) * d, 2), round(cz + math.sin(a) * d, 2)))
    out: list[tuple[float, float]] = []
    for x, z in cand:
        if len(out) >= want:
            break
        if math.hypot(x - cx, z - cz) > r + 3 or region_of(world, x, z) != hab.get("region", region_of(world, cx, cz)):
            continue
        if all(math.hypot(x - a, z - b) >= POINT_SEPARATION for a, b in out) and point_ok(world, walk, x, z):
            out.append((x, z))
    return out


def habitats(world: World) -> list[dict]:
    """The habitat rows (`habitats` in the description) with their verified points."""
    walk = reach(world, (0.0, 0.0), WALK)
    rows = []
    for hab in world.desc.get("habitats", []):
        rows.append({"id": hab["id"], "kind": hab["kind"], "ring": hab["ring"], "x": hab["x"], "z": hab["z"], "radius": hab["r"],
                     "points": habitat_points(world, hab, walk), "name": hab.get("name", "")})
    return rows


def habitat_problems(world: World) -> list[str]:
    out = []
    rows = habitats(world)
    if not rows:
        return out
    kinds: dict[str, int] = {}
    seen = set()
    walk = reach(world, (0.0, 0.0), WALK)
    for h in rows:
        kinds[h["kind"]] = kinds.get(h["kind"], 0) + 1
        if h["id"] in seen:
            out.append(f"habitat {h['id']} is listed twice")
        seen.add(h["id"])
        if h["kind"] not in HABITAT_KINDS:
            out.append(f"habitat {h['id']} has the unknown kind {h['kind']}")
        if h["ring"] not in (1, 2, 3, 4):
            out.append(f"habitat {h['id']} has ring {h['ring']}")
        biome = region_of(world, h["x"], h["z"])
        want = {"grove": "Forest", "cave": "Cave"}.get(h["kind"])
        if (want and biome != want) or (h["kind"] in MEADOW_KINDS and biome != "Meadow"):
            out.append(f"habitat {h['id']} ({h['kind']}) centre is in the {biome} biome")
        if not 6 <= len(h["points"]) <= 12:
            out.append(f"habitat {h['id']} has {len(h['points'])} verified points (6 to 12 wanted)")
        for k in range(0, len(h["points"])):
            x, z = h["points"][k]
            if not point_ok(world, walk, x, z):
                out.append(f"habitat {h['id']} point ({x}, {z}) is not walkable reachable open ground")
    for kind, least in HABITAT_MIN.items():
        if kinds.get(kind, 0) < least:
            out.append(f"habitats: {kinds.get(kind, 0)} of kind {kind} (at least {least})")
    return out


def loop_problems(world: World) -> list[str]:
    """The outer loop trail (paths named loop*): one connected ribbon of path cells, reachable on foot, going round the camp at 130 to 200 studs
    (every octant has a stretch of it), with at least LOOP_SPOKES spokes (paths named spoke*) touching it."""
    sets = world.path_sets
    loop = set().union(*[v for k, v in sets.items() if k.startswith("loop")]) if any(k.startswith("loop") for k in sets) else set()
    if not loop:
        return []
    n = world.n
    out: list[str] = []
    walk = reach(world, (0.0, 0.0), WALK)
    seen = {next(iter(loop))}
    q = deque(seen)
    while q:
        idx = q.popleft()
        i, j = idx % n, idx // n
        for di in range(-LOOP_GAP, LOOP_GAP + 1):   # a river cuts the lane: its bridge spans the few cells of water
            for dj in range(-LOOP_GAP, LOOP_GAP + 1):
                nb = (j + dj) * n + i + di
                if nb in loop and nb not in seen and 0 <= i + di < n:
                    seen.add(nb)
                    q.append(nb)
    if len(seen) != len(loop):
        out.append(f"the outer loop is broken into pieces ({len(loop) - len(seen)} cells apart from the main ribbon)")
    if not all(walk[i] for i in loop):
        out.append("part of the outer loop cannot be walked from the camp")
    octants = set()
    for idx in loop:
        x, z = (idx % n + 0.5) * world.cell - world.size / 2, (idx // n + 0.5) * world.cell - world.size / 2
        if world.desc.get("loopBand", [120, 210])[0] <= math.hypot(x, z) <= world.desc.get("loopBand", [120, 210])[1]:
            octants.add(int((math.atan2(z, x) + math.pi) / (math.pi / 4)) % 8)
    if len(octants) < 8:
        out.append(f"the outer loop only covers {len(octants)} of 8 directions round the camp")
    touching = 0
    for name, cells in sets.items():
        if name.startswith("spoke") and any((c + d) in loop for c in cells for d in (-1, 1, -n, n, -n - 1, -n + 1, n - 1, n + 1)):
            touching += 1
    if touching < LOOP_SPOKES:
        out.append(f"only {touching} spokes touch the outer loop ({LOOP_SPOKES} wanted)")
    return out


def in_protected(x: float, z: float) -> bool:
    """The ground Round 19A must keep as it is (the 60 studs round the spawn, the crash-site ground): its edges are not judged."""
    return math.hypot(x + 12, z - 16) <= 66 or (-56 <= x <= 62 and -59 <= z <= 30)


def straight_edges(world: World, limit: float | None = None) -> list[tuple[str, float, float, float, int]]:
    """Runs of cliff edge (a step of CLIFF_STEP studs or more between two touching columns) or shore (water against dry ground) that
    run dead straight along a grid axis for more than `limit` studs, outside the camp and the ground that must stay as it is. Returns
    (kind, x, z, length, axis) of each run. Round 19A: no lake, plateau or boundary may be ruled with a straight edge."""
    n, cell, h = world.n, world.cell, world.h
    wet = [world.water[k] is not None for k in range(n * n)]

    def broad(a: int, step: int, k: int) -> bool:
        """The water at `a` is part of a body wider than 10 studs (a stream is not a lake): water 5 columns further in."""
        far = a + step * (BROAD_CELLS * k)
        return 0 <= far < n * n and wet[far]

    def edge(a: int, b: int, step: int) -> str | None:
        if wet[a] != wet[b]:
            if (wet[a] and not broad(a, -step, 1)) or (wet[b] and not broad(b, step, 1)):
                return None
            return "shore"
        if abs(h[a] - h[b]) >= CLIFF_STEP:
            return "cliff"
        return None

    limit = world.desc.get("straightLimit", STRAIGHT_LIMIT) if limit is None else limit
    out = []
    need = int(limit // cell) + 1
    for axis in (0, 1):
        # axis 0: edges between column `line` and `line` + 1 (a line running along z); axis 1: between rows (running along x)
        for line in range(1, n - 2):
            run, kind, start = 0, None, 0
            for k in range(n + 1):
                e = None
                if k < n:
                    i, j = (line, k) if axis == 0 else (k, line)
                    a = j * n + i
                    x, z = world.centre(i, j)
                    e = None if in_protected(x, z) else edge(a, a + 1 if axis == 0 else a + n, 1 if axis == 0 else n)
                if e and e == kind:
                    run += 1
                    continue
                if kind and run >= need:
                    mid = start + run // 2
                    out.append((kind, *(world.centre(line, mid) if axis == 0 else world.centre(mid, line)), run * cell, axis))
                kind, run, start = (e, 1, k) if e else (None, 0, k)
    return out


# --- Round 19A: scale and exploration measures (path time, loop, landmark gaps, empty expanse) --------------------------------------------

WALK_SPEED = 16.0            # studs a second on foot (Roblox's default); a mount is about twice it
WADE = 1.0                   # studs of water an avatar wades (a stream bed is 0.75 deep, a lake more): deeper water is a barrier unless a deck spans it
LANDMARK_PROPS = {"TrailSign", "TrailSignGold", "LoopSign", "Cairn", "LookoutRail", "TunnelMouth", "WindFlag", "HollowLog", "BeeHive", "FoxDen",
                  "MoopBurrow", "ArchBridge", "VineArch", "RuinArch", "ShrineTemple", "StarIsland", "CrashShip", "SplitTree", "Bramble", "HoneyBloom",
                  "RootArch", "RockArch", "FallsRecess", "SteppingStone", "Lantern", "Fence", "PathLantern", "WoodBridge", "WoodBridgeLong"}
CUE_PROPS = LANDMARK_PROPS - {"Lantern", "Fence", "PathLantern"}   # a lantern or a fence post alone is wayfinding, not a place to stop and look
CUE_REACH = 16.0             # studs: a habitat, sight or landmark this near the loop counts as seen from it


def foot_times(world: World, start=(0.0, 0.0)) -> list[float]:
    """Seconds on foot from `start` to every column (inf where it cannot be walked): 8 directions, climbs of WALK studs at most, water deeper
    than WADE a barrier unless the column is a path, a stone or under a walkable deck. Dijkstra over the grid at WALK_SPEED."""
    import heapq
    n, h, cell = world.n, world.h, world.cell
    deck = set()
    for s in world.solids:
        if s[7] == 1:
            deck.update(idx for idx, _, _ in world.cells_in(s[0], s[2], s[3], s[5]))
    block = [False] * (n * n)
    for k in range(n * n):
        w = world.water[k]
        if w is not None and k not in deck and k not in world.path_cells and w - h[k] > WADE + 1e-9:
            block[k] = True
    dist = [math.inf] * (n * n)
    s0 = world.index_at(*start)
    dist[s0] = 0.0
    heap = [(0.0, s0)]
    diag = cell * math.sqrt(2)
    while heap:
        d, idx = heapq.heappop(heap)
        if d > dist[idx]:
            continue
        i, j = idx % n, idx // n
        for di in (-1, 0, 1):
            for dj in (-1, 0, 1):
                if not di and not dj:
                    continue
                ii, jj = i + di, j + dj
                if not (0 <= ii < n and 0 <= jj < n):
                    continue
                nb = jj * n + ii
                if block[nb] or h[nb] - h[idx] > WALK:
                    continue
                if di and dj and (block[j * n + ii] or block[jj * n + i] or h[j * n + ii] - h[idx] > WALK or h[jj * n + i] - h[idx] > WALK):
                    continue   # no cutting a corner through a cliff or a lake
                nd = d + (diag if di and dj else cell)
                if nd < dist[nb]:
                    dist[nb] = nd
                    heapq.heappush(heap, (nd, nb))
    return [d / WALK_SPEED for d in dist]


def loop_geometry(world: World) -> list[list[tuple[float, float]]]:
    """The loop trail as ordered polylines (the `loop*` paths of the description, in order): the ring, then the detours into the pockets."""
    return [[tuple(p) for p in f["pts"]] for f in world.desc["features"] if f["type"] == "path" and f.get("name", "").startswith("loop")]


def polyline_length(pts) -> float:
    return sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(pts, pts[1:]))


def destinations(world: World) -> list[dict]:
    return world.desc.get("destinations", [])


def time_at(world: World, times: list[float], x: float, z: float, reach_cells: int = 3) -> float:
    """The foot time to the nearest column within a few cells of a point (a habitat centre may be a prop or a pool)."""
    idx = world.index_at(x, z)
    n = world.n
    i0, j0 = idx % n, idx // n
    best = math.inf
    for dj in range(-reach_cells, reach_cells + 1):
        for di in range(-reach_cells, reach_cells + 1):
            ii, jj = i0 + di, j0 + dj
            if 0 <= ii < n and 0 <= jj < n:
                best = min(best, times[jj * n + ii])
    return best


def loop_marks(world: World) -> list[tuple[float, float, str]]:
    """Everything the walker on the loop can stop at: a habitat, a named destination, a sight or spot, a waterfall, a landmark prop, and the
    fork where a spoke, return or side path leaves the loop."""
    marks: list[tuple[float, float, str]] = []
    for hab in world.desc.get("habitats", []):
        marks.append((hab["x"], hab["z"], "habitat " + hab["id"]))
    for d in destinations(world):
        marks.append((d["x"], d["z"], "destination " + d["id"]))
    for s in world.sights + world.spots:
        marks.append((s["x"], s["z"], "sight " + s["id"]))
    for fl in world.falls:
        marks.append((fl[0], fl[1], "waterfall"))
    for p in world.props:
        if p[0] in CUE_PROPS:
            marks.append((p[1], p[3], "prop " + p[0]))
    for f in world.desc["features"]:
        if f["type"] == "path" and f.get("name", "").startswith(("spoke", "return", "side", "trail", "switch", "spur", "branch")):
            for q in (f["pts"][0], f["pts"][-1]):
                marks.append((q[0], q[1], "fork " + f["name"]))
    return marks


def loop_gaps(world: World) -> tuple[float, tuple[float, float], list[float]]:
    """(the longest stretch of the loop between two marks in seconds, where it starts, all the gaps). Each loop polyline is walked alone (a
    detour's two ends are forks); a mark counts for the stretch of the loop within CUE_REACH studs of it (a habitat: its radius too)."""
    marks = loop_marks(world)
    habr = {h["id"]: h["r"] for h in world.desc.get("habitats", [])}
    step = 4.0
    worst, where, gaps = 0.0, (0.0, 0.0), []
    for pts in loop_geometry(world):
        if len(pts) < 2:
            continue
        samples: list[tuple[float, float, float]] = []
        run = 0.0
        for a, b in zip(pts, pts[1:]):
            seg = math.hypot(b[0] - a[0], b[1] - a[1])
            k = 0
            while k * step < seg:
                t = k * step / seg
                samples.append((run + k * step, a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
                k += 1
            run += seg
        seen_at = []
        for at, x, z in samples:
            for mx, mz, label in marks:
                r = CUE_REACH + (habr.get(label[8:], 0.0) if label.startswith("habitat") else 0.0)
                if math.hypot(x - mx, z - mz) <= r:
                    seen_at.append(at)
                    break
        stops = [0.0] + seen_at + [run]
        for a, b in zip(stops, stops[1:]):
            gaps.append((b - a) / WALK_SPEED)
            if (b - a) / WALK_SPEED > worst:
                worst = (b - a) / WALK_SPEED
                where = next(((x, z) for at, x, z in samples if at >= a), pts[0])
    return worst, where, gaps


def clearance_radius(world: World) -> tuple[float, tuple[float, float]]:
    """The largest walkable circle that holds nothing (the same `interest` test as empty_expanses, camp keep-clear excluded): a two-pass
    chamfer distance to the nearest column that is not open, walkable ground, in studs."""
    n, cell = world.n, world.cell
    walk = reach(world, (0.0, 0.0), WALK)
    interest = interest_cells(world)
    big = 10 ** 6
    d = [[big if (walk[j * n + i] and not interest[j * n + i] and world.water[j * n + i] is None and math.hypot(*world.centre(i, j)) >= EMPTY_CAMP_CLEAR) else 0 for i in range(n)] for j in range(n)]
    for j in range(n):
        for i in range(n):
            if d[j][i]:
                if i == 0 or j == 0:
                    d[j][i] = 1
                    continue
                d[j][i] = min(d[j][i], d[j][i - 1] + 3, d[j - 1][i] + 3, d[j - 1][i - 1] + 4, d[j - 1][i + 1] + 4 if i + 1 < n else big)
    for j in range(n - 1, -1, -1):
        for i in range(n - 1, -1, -1):
            if d[j][i]:
                if i == n - 1 or j == n - 1:
                    d[j][i] = min(d[j][i], 1)
                    continue
                d[j][i] = min(d[j][i], d[j][i + 1] + 3, d[j + 1][i] + 3, d[j + 1][i + 1] + 4, d[j + 1][i - 1] + 4 if i else big)
    best, at = 0, (0.0, 0.0)
    for j in range(n):
        for i in range(n):
            if d[j][i] > best and math.hypot(*world.centre(i, j)) >= EMPTY_CAMP_CLEAR:
                best, at = d[j][i], world.centre(i, j)
    return best / 3.0 * cell, at


def explore_metrics(world: World) -> dict:
    """Everything the Round 19A scale review reports: reachable area, foot time to every habitat and named destination, the loop's length
    and walk time, its longest stretch without a stop, the longest straight edge and the largest empty circle."""
    times = foot_times(world)
    out: dict = {"area": reach_area(world), "dry": dry_area(world)}
    hab_t = []
    for hab in habitats(world):
        pts = hab["points"] or [(hab["x"], hab["z"])]
        hab_t.append((hab["id"], hab["ring"], min(time_at(world, times, x, z, 1) for x, z in pts)))
    out["habitats"] = hab_t
    out["destinations"] = [(d["id"], time_at(world, times, d["x"], d["z"])) for d in destinations(world)]
    out["loopLength"] = sum(polyline_length(p) for p in loop_geometry(world))
    out["loopSeconds"] = out["loopLength"] / WALK_SPEED
    out["loopGap"], out["loopGapAt"], _ = loop_gaps(world)
    edges = straight_edges(world, 0.0)
    out["straight"] = max((e[3] for e in edges), default=0.0)
    out["clearance"], out["clearanceAt"] = clearance_radius(world)
    out["farthest"] = max((t for t in times if t != math.inf), default=0.0)
    return out


def explore_problems(world: World) -> list[str]:
    """The description's `targets` held as gates: the foot time of the destinations and rings, the loop, the longest quiet stretch, two ways back."""
    t = world.desc.get("targets")
    if not t:
        return []
    m = explore_metrics(world)
    out: list[str] = []
    lo, hi = t.get("destinationSeconds", [0, 1e9])
    for name, secs in m["destinations"]:
        if not lo <= secs <= hi:
            out.append(f"destination {name} is {secs:.1f} s from the camp on foot (wanted {lo:g} to {hi:g})")
    for name, ring, secs in m["habitats"]:
        a, b = t.get("ringSeconds", {}).get(str(ring), [0, 1e9])
        if not a <= secs <= b:
            out.append(f"habitat {name} (ring {ring}) is {secs:.1f} s from the camp on foot (wanted {a:g} to {b:g})")
    a, b = t.get("loopSeconds", [0, 1e9])
    if not a <= m["loopSeconds"] <= b:
        out.append(f"the outer loop takes {m['loopSeconds']:.0f} s to walk (wanted {a:g} to {b:g})")
    if m["loopLength"] < t.get("loopMinLength", 0):
        out.append(f"the outer loop is {m['loopLength']:.0f} studs long (at least {t['loopMinLength']:g} wanted)")
    if m["loopGap"] > t.get("maxGapSeconds", 1e9):
        out.append(f"{m['loopGap']:.1f} s of the loop near ({m['loopGapAt'][0]:.0f}, {m['loopGapAt'][1]:.0f}) pass no habitat, sight, landmark or fork (at most {t['maxGapSeconds']:g})")
    if m["clearance"] > t.get("maxClearance", 1e9):
        out.append(f"an empty circle of {m['clearance']:.0f} studs radius (at most {t['maxClearance']:g})")
    returns = [f for f in world.desc["features"] if f["type"] == "path" and f.get("name", "").startswith("return")]
    if len(returns) < t.get("returns", 0):
        out.append(f"{len(returns)} return paths (at least {t['returns']} wanted)")
    pockets = {d["id"] for d in destinations(world)}
    for need in t.get("pockets", []):
        if need not in pockets:
            out.append(f"destination {need} is missing")
    return out


def variant_problems(world: World, base_area: float) -> list[str]:
    """What only a variant is held to: the reachable area against the world it grows (`areaRatio`), its habitats, and no empty expanse."""
    out = habitat_problems(world) + loop_problems(world) + explore_problems(world)
    want = world.desc.get("areaRatio")
    area = reach_area(world)
    if want and not want[0] <= area / base_area <= want[1]:
        out.append(f"reachable area {area:.0f} is {area / base_area:.3f} of the base world's {base_area:.0f} (wanted {want[0]} to {want[1]})")
    for kind, x, z, length, _axis in straight_edges(world)[:80]:
        out.append(f"straight {kind} edge: {length:g} studs dead straight near ({x:g}, {z:g}) (at most {world.desc.get('straightLimit', STRAIGHT_LIMIT):g})")
    for x, z in empty_expanses(world)[:6]:
        out.append(f"empty expanse: a walkable circle of {EMPTY_RADIUS:g} studs at ({x:g}, {z:g}) holds no prop, path, water or height change")
    return out


def counts(world: World, caps, bodies, waters) -> dict:
    kit = world.kit
    textures = 0
    for row in caps:
        textures += 1 + bin(row[6]).count("1")
    for row in bodies:
        textures += bin(row[6]).count("1")
    textures += len(waters) + len(world.falls) + 6 * len(world.solids)
    recipes = kit["recipes"]
    built = [recipes[p[0]] for p in world.props if p[0] in recipes and not recipes[p[0]].get("mesh")]
    placeholder = sum(len(r["boxes"]) for r in built)
    textures += sum(6 for r in built for b in r["boxes"] if b.get("tile"))
    lights = sum(1 for p in world.props if p[0] in recipes and recipes[p[0]].get("light"))
    return {
        "caps": len(caps), "bodies": len(bodies), "water": len(waters), "falls": len(world.falls), "solids": len(world.solids),
        "groundParts": len(caps) + len(bodies) + len(waters) + len(world.falls) + len(world.solids) + 1,
        "textures": textures, "scatter": len(world.props), "placeholderParts": placeholder, "lights": lights, "fxEmitters": len(world.fx),
    }


# --- Luau ---------------------------------------------------------------------------------------------------------------------------------

def num(v) -> str:
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, int) or (isinstance(v, float) and v.is_integer()):
        return str(int(v))
    return repr(round(float(v), 3))


def lua_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def flat_rows(rows, per_line=12) -> str:
    """Rows of numbers with no space after the commas: WorldGen1 passed the 180,000-character lint with them (Studio refuses 200,000)."""
    items = [",".join(num(v) if not isinstance(v, str) else lua_str(v) for v in row) for row in rows]
    lines = []
    for k in range(0, len(items), per_line):
        lines.append("\t\t" + ",".join(items[k:k + per_line]) + ",")
    return "\n".join(lines)


def emit_world(world: World, caps, bodies, waters, stats, variant: str | None = None) -> str:
    kinds = sorted({r[5] for r in caps} | {r[5] for r in bodies} | {r[6] for r in waters} | {s[6] for s in world.solids}
                   | {f[6] for f in world.falls})
    kid = {k: i + 1 for i, k in enumerate(kinds)}
    names = sorted({p[0] for p in world.props})
    nid = {k: i + 1 for i, k in enumerate(names)}
    d = world.desc
    var = VARIANTS.get(variant) if variant else None
    source = var["desc"] if var else f"world{d['world']}.json"
    out = []
    out.append("--!strict")
    out.append(f"-- GENERATED by tools/blocky/world_gen.py from tools/blocky/worlds/{source}: do not edit by hand, edit the")
    out.append("-- description and run `python3 -I tools/blocky/world_gen.py`. The ground of World " + str(d["world"]) + " in block cells:")
    out.append("-- every row is flat numbers (see data/WorldKit.luau for the row shapes); the builder is ServerScriptService.Server.Services.Meadow and")
    out.append("-- Shared/WorldGrid answers the ground height at a point from Caps and Water.")
    out.append(f"-- Counts: {stats['caps']} caps, {stats['bodies']} bodies, {stats['water']} water, {stats['falls']} falls, {stats['solids']} solids, "
               f"{stats['scatter']} props ({stats['placeholderParts']} placeholder parts, {stats['lights']} lights), {stats['textures']} textures once the tiles are uploaded.")
    out.append("local Types = require(script.Parent.Parent.types.Types)")
    if var and var.get("rows"):
        out.append(f"local Rows = require(script.Parent.{var['rows']}) -- the Caps rows, in a module of their own (see tools/blocky/world_gen.py VARIANTS)")
        out.append(f"local BodyRows = require(script.Parent.{var['bodies']}) -- the Bodies rows, in another (each stays under the source-size lint)")
    out.append("")
    out.append("local gen: Types.WorldGen = {")
    out.append(f"\tWorld = {d['world']},")
    out.append(f"\tCell = {world.cell}, -- studs a column")
    out.append(f"\tCount = {world.n}, -- columns a side")
    out.append(f"\tOrigin = {num(world.origin)}, -- the x and z of the grid's corner (column 0 starts here)")
    out.append(f"\tBase = {world.base}, -- the bottom of every body, studs relative to the camp ground")
    out.append(f"\tChunk = {world.chunk}, -- columns a streaming chunk side; no part crosses one")
    out.append("\tKinds = { " + ", ".join(lua_str(k) for k in kinds) + " },")
    out.append("\tProps = { " + ", ".join(lua_str(k) for k in names) + " },")
    if var and var.get("rows"):
        out.append("\tCaps = Rows.Caps,")
        out.append("\tBodies = BodyRows.Bodies,")
    else:
        out.append("\t-- i, j, w, d (columns), top (studs), kind, sides (bits: 1 +X, 2 -X, 4 +Z, 8 -Z)")
        out.append("\tCaps = {")
        out.append(flat_rows([(r[0], r[1], r[2], r[3], r[4], kid[r[5]], r[6]) for r in caps]))
        out.append("\t},")
        out.append("\t-- i, j, w, d, top (studs; the body runs from Base up to it), kind, sides")
        out.append("\tBodies = {")
        out.append(flat_rows([(r[0], r[1], r[2], r[3], r[4], kid[r[5]], r[6]) for r in bodies]))
        out.append("\t},")
    out.append("\t-- i, j, w, d, bottom, top (studs), kind")
    out.append("\tWater = {")
    out.append(flat_rows([(r[0], r[1], r[2], r[3], r[4], r[5], kid[r[6]]) for r in waters]))
    out.append("\t},")
    out.append("\t-- x, z (the sheet's centre at the lip), width, bottom, top, yaw (degrees), kind: a waterfall")
    out.append("\tFalls = {")
    out.append(flat_rows([(round(f[0], 2), round(f[1], 2), f[2], f[3], f[4], round(f[5], 1), kid[f[6]]) for f in world.falls]))
    out.append("\t},")
    out.append("\t-- x0, y0, z0, x1, y1, z1 (studs), kind, walk (1: a deck the ground height follows: a bridge, a log, a lookout; 0: a roof)")
    out.append("\tSolids = {")
    out.append(flat_rows([(s[0], s[1], s[2], s[3], s[4], s[5], kid[s[6]], s[7]) for s in world.solids], 8))
    out.append("\t},")
    out.append("\t-- i, j, w, d: dry columns nothing spawns on (under a bridge, a log, a deck)")
    out.append("\tNoSpawn = {")
    dry = {idx for idx in range(world.n * world.n) if world.nospawn[idx] and world.water[idx] is None}
    out.append(flat_rows(merge_cells(dry, world.n, world.chunk), 12))
    out.append("\t},")
    out.append("\t-- prop, x, y (the ground top under it), z, yaw (degrees), scale")
    out.append("\tPlace = {")
    out.append(flat_rows([(nid[p[0]], p[1], p[2], p[3], p[4], p[5]) for p in world.props], 8))
    out.append("\t},")
    out.append("\t-- the beautiful places: rare-alien spots (luck multiplies the tier odds of a spawn that lands inside) and named nooks")
    out.append("\tSpots = {")
    for s in world.spots:
        y = world.top(s["x"], s["z"])
        out.append(f"\t\t{{ id = {lua_str(s['id'])}, x = {num(s['x'])}, y = {num(y)}, z = {num(s['z'])}, radius = {num(s['r'])}, luck = {num(s.get('luck', 1))} }},")
    out.append("\t},")
    out.append("\t-- the named sights (B48): a strings key for the player name and the point the compass or a hint points at")
    out.append("\tSights = {")
    for g in world.sights:
        y = g["y"] if "y" in g else world.top(g["x"], g["z"]) + g.get("lift", 0)
        out.append(f"\t\t{{ id = {lua_str(g['id'])}, name = {lua_str(g['name'])}, area = {lua_str(g['area'])}, x = {num(g['x'])}, y = {num(y)}, z = {num(g['z'])} }},")
    out.append("\t},")
    out.append("\t-- ambient effects at a place (client only; their look is data/WorldFx by kind)")
    out.append("\tFx = {")
    for e in world.fx:
        y = e["y"] if "y" in e else world.top(e["x"], e["z"])
        y += e.get("lift", 0)
        out.append(f"\t\t{{ kind = {lua_str(e['kind'])}, x = {num(e['x'])}, y = {num(y)}, z = {num(e['z'])}, size = {num(e.get('size', 8))} }},")
    out.append("\t},")
    if d.get("ring"):
        r = d["ring"]
        out.append("\t-- the hover ring (B69): the closed track's corners (x, z flat), its height, and the four stops by id (their names are strings HOVER_STOP_<id>); the train reads this")
        out.append("\tRing = {")
        out.append(f"\t\tHeight = {num(r['height'])},")
        out.append("\t\tPoints = { " + ", ".join(f"{num(p[0])}, {num(p[1])}" for p in r["pts"]) + " },")
        out.append("\t\tStops = {")
        for s in r["stops"]:
            out.append(f"\t\t\t{{ id = {lua_str(s[3])}, x = {num(s[1])}, z = {num(s[2])} }},")
        out.append("\t\t},")
        out.append("\t},")
    if d.get("shortcuts"):
        out.append("\t-- the Power Node shortcuts (B67), data only: node, the prop in its closed (absent) state, where it would stand")
        out.append("\tShortcuts = {")
        for s in d["shortcuts"]:
            out.append(f"\t\t{{ id = {lua_str(s['id'])}, kind = {lua_str(s['kind'])}, prop = {lua_str(s['prop'])}, state = {lua_str(s.get('state', 'closed'))}, "
                       f"nodeX = {num(s['node'][0])}, nodeZ = {num(s['node'][1])}, x = {num(s['x'])}, y = {num(s['y'])}, z = {num(s['z'])}, "
                       f"yaw = {num(s.get('yaw', 0))}, span = {num(s.get('span', 0))}, toY = {num(s.get('toY', 0))} }},")
        out.append("\t},")
    if d.get("questSteps"):
        out.append("\t-- quest steps the layout marks (B68): the roof top the end of a parkour route stands on")
        out.append("\tQuestSteps = {")
        for q in d["questSteps"]:
            x, z, y = quest_point(world, q)
            out.append(f"\t\t{{ id = {lua_str(q['id'])}, route = {lua_str(q['route'])}, x = {num(x)}, y = {num(y)}, z = {num(z)} }},")
        out.append("\t},")
    if d.get("habitats"):
        out.append("\t-- Round 19A habitats (the creature spawner reads them): a named piece of ground, its kind, its ring of rarity (1 near the camp, 4 hidden or high), its centre and")
        out.append("\t-- radius, and 6 to 12 spawn points x1, z1, x2, z2, ... each checked at generation to be reachable dry open ground off the path lanes")
        out.append("\tHabitats = {")
        for h in habitats(world):
            pts = ", ".join(f"{num(a)}, {num(b)}" for a, b in h["points"])
            out.append(f"\t\t{{ id = {lua_str(h['id'])}, kind = {lua_str(h['kind'])}, ring = {h['ring']}, name = {lua_str(h['name'])}, x = {num(h['x'])}, z = {num(h['z'])}, radius = {num(h['radius'])}, points = {{ {pts} }} }},")
        out.append("\t},")
    out.append("\tStats = { " + ", ".join(f"{k} = {num(v)}" for k, v in sorted(stats.items())) + " },")
    if world.desc.get("budgets"):   # a world's own raised caps (world_budgets); the others use WorldKit.Budget
        out.append("\tBudget = { " + ", ".join(f"{k} = {num(v)}" for k, v in sorted(world_budgets(world.desc, world.kit).items())) + " },")
    out.append("}")
    out.append("")
    out.append("return gen")
    out.append("")
    return "\n".join(out)


def emit_rows(world: World, caps, bodies, waters, variant: str, which: str = "Caps") -> str:
    """The Caps and Bodies rows of a variant whose module is split (VARIANTS `rows`), with the same kind ids as emit_world."""
    kinds = sorted({r[5] for r in caps} | {r[5] for r in bodies} | {r[6] for r in waters} | {s[6] for s in world.solids}
                   | {f[6] for f in world.falls})
    kid = {k: i + 1 for i, k in enumerate(kinds)}
    if which == "Caps":
        body = ["\t-- i, j, w, d (columns), top (studs), kind, sides (bits: 1 +X, 2 -X, 4 +Z, 8 -Z)", "\tCaps = {",
                flat_rows([(r[0], r[1], r[2], r[3], r[4], kid[r[5]], r[6]) for r in caps]), "\t},"]
    else:
        body = ["\t-- i, j, w, d, top (studs; the body runs from Base up to it), kind, sides", "\tBodies = {",
                flat_rows([(r[0], r[1], r[2], r[3], r[4], kid[r[5]], r[6]) for r in bodies]), "\t},"]
    out = ["--!strict",
           f"-- GENERATED by tools/blocky/world_gen.py from tools/blocky/worlds/{VARIANTS[variant]['desc']}: do not edit by hand. The {which} rows of {VARIANTS[variant]['module']}",
           "-- (flat numbers, row shapes in Shared/WorldGrid), split out so each module stays under the source-size lint.",
           "return {"] + body + ["}", ""]
    return "\n".join(out)


BOX_HELPER = [
    "-- one placeholder box: size, centre, colour, material, then only what the box needs (neon, collide, roll and yaw in degrees, tile, nocast). The generated",
    "-- recipes call this instead of spelling each table out, which keeps every generated module far under Studio's 200,000 character",
    "-- limit on a script's Source (tools/lint_data.py fails any file under src/ at 180,000 or more).",
    "local function b(sx: number, sy: number, sz: number, x: number, y: number, z: number, color: string, material: string, neon: boolean?, collide: boolean?, roll: number?, yaw: number?, tile: string?, nocast: boolean?): Types.RecipeBox",
    "\treturn { size = { sx, sy, sz }, at = { x, y, z }, color = color, material = material, neon = neon, collide = collide, roll = roll, yaw = yaw, tile = tile, nocast = nocast }",
    "end",
]


def recipe_group(name: str, kit: dict) -> str | None:
    """The generated module a recipe lives in (kit.json `groups`: {group: [exact name or prefix*]}), or None for the core WorldKit."""
    for group, rules in kit.get("groups", {}).items():
        for rule in rules:
            if name == rule or (rule.endswith("*") and name.startswith(rule[:-1])):
                return group
    return None


def emit_recipes(names: list, kit: dict) -> list:
    out = []
    for name in names:
        r = kit["recipes"][name]
        out.append(f"\t{name} = {{")
        if r.get("mesh"):
            out.append("\t\tmesh = true,")
        if r.get("hang"):
            out.append("\t\thang = true,")
        light = r.get("light")
        if light:
            out.append(f"\t\tlight = {{ color = {lua_str(light['color'])}, range = {num(light['range'])}, brightness = {num(light['brightness'])}, "
                       f"at = {{ {', '.join(num(v) for v in light['at'])} }} }},")
        out.append("\t\tboxes = {")
        for bx in r["boxes"]:
            args = [*bx["size"], *bx["at"]]
            tail = [bool(bx.get("neon")), bool(bx.get("collide")), bx.get("roll", 0), bx.get("yaw", 0), bx.get("tile"), bool(bx.get("nocast"))]
            while tail and not tail[-1]:
                tail.pop()
            shown = [num(v) for v in args] + [lua_str(bx["color"]), lua_str(bx["material"])]
            shown += ["nil" if not v else "true" if v is True else lua_str(v) if isinstance(v, str) else num(v) for v in tail]
            out.append(f"\t\t\tb({', '.join(shown)}),")
        out.append("\t\t},")
        out.append("\t},")
    return out


def emit_kit(kit: dict) -> dict:
    """{file name: Luau text}: WorldKit.luau (kinds, water, the core recipes, build and budget, and lazy loaders for the groups) and one
    WorldKit<Group>.luau per recipe group (kit.json `groups`), so no generated module nears the 200,000 character Source limit."""
    groups: dict = {}
    core = []
    for name in sorted(kit["recipes"]):
        g = recipe_group(name, kit)
        (groups.setdefault(g, []) if g else core).append(name)
    files = {}
    for g, names in sorted(groups.items()):
        out = ["--!strict",
               f"-- GENERATED by tools/blocky/world_gen.py from tools/blocky/worlds/kit.json (group {g}): do not edit by hand. The block-built",
               "-- placeholders of this group of scatter props; data/WorldKit loads this module the first time one of its recipes is asked for.",
               "local Types = require(script.Parent.Parent.types.Types)", ""] + BOX_HELPER + ["", "local Recipes: { [string]: Types.PropRecipe } = {"]
        out += emit_recipes(names, kit)
        out += ["}", "", "return Recipes", ""]
        files[f"WorldKit{g}.luau"] = "\n".join(out)
    out = ["--!strict",
           "-- GENERATED by tools/blocky/world_gen.py from tools/blocky/worlds/kit.json: do not edit by hand. The shared kit of the generated",
           "-- generated worlds: each ground kind's tile keys (ids in data/BlockTiles), fallback colours and Material; how water",
           "-- looks; the block-built placeholder of every scatter prop (used until the props worker's mesh of that name is imported); and the",
           "-- budget each world is held to (tools/tests/test_world_gen.py, tests/WorldGrid.spec.luau). Recipes of the kit.json `groups` live in",
           "-- their own modules (WorldKit<Group>) and `Recipes[name]` loads the group on first use, so the public table is unchanged.",
           "local Types = require(script.Parent.Parent.types.Types)",
           "",
           "local Kinds: { [string]: Types.GroundKind } = {"]
    for name, k in sorted(kit["kinds"].items()):
        out.append(f"\t{name} = {{ top = {lua_str(k['top'])}, side = {lua_str(k['side'])}, body = {lua_str(k['body'])}, color = {lua_str(k['color'])}, "
                   f"sideColor = {lua_str(k['sideColor'])}, bodyColor = {lua_str(k['bodyColor'])}, material = {lua_str(k['material'])}, spawn = {num(k['spawn'])}, "
                   f"tint = {num(k.get('tint', True))} }},")
    out.append("}")
    out.append("")
    out.append("local Water: { [string]: Types.WaterLook } = {")
    for name, w in sorted(kit["water"].items()):
        out.append(f"\t{name} = {{ transparency = {num(w['transparency'])}, reflectance = {num(w['reflectance'])}, neon = {num(w.get('neon', False))} }},")
    out.append("}")
    out.append("")
    out += BOX_HELPER + ["", "local Core: { [string]: Types.PropRecipe } = {"]
    out += emit_recipes(core, kit)
    out.append("}")
    out.append("")
    if groups:
        out.append("-- recipe name -> group module, loaded on first use")
        out.append("local GroupOf: { [string]: string } = {")
        for g, names in sorted(groups.items()):
            for n in names:
                out.append(f"\t{n} = {lua_str(g)},")
        out.append("}")
        out.append("local Loaders: { [string]: () -> { [string]: Types.PropRecipe } } = {")
        for g in sorted(groups):
            out.append(f"\t{g} = function()\n\t\treturn require(script.Parent.WorldKit{g})\n\tend,")
        out.append("}")
        out.append("local Recipes: { [string]: Types.PropRecipe } = setmetatable(Core, {")
        out.append("\t__index = function(recipes: any, name: any): Types.PropRecipe?")
        out.append("\t\tlocal group = GroupOf[name]")
        out.append("\t\tif group == nil then")
        out.append("\t\t\treturn nil")
        out.append("\t\tend")
        out.append("\t\tfor key, recipe in Loaders[group]() do")
        out.append("\t\t\trawset(recipes, key, recipe)")
        out.append("\t\tend")
        out.append("\t\treturn rawget(recipes, name)")
        out.append("\tend,")
        out.append("}) :: any")
    else:
        out.append("local Recipes = Core")
    out.append("")
    bd = kit["build"]
    out.append("-- how the builder stands the ground: invisible walls at the map edge (height, thickness), the base slab under everything, the")
    out.append("-- waterfall sheet (thickness, transparency, colour), and props whose placeholder is shorter than decorShadowBelow cast no shadow")
    out.append("local Build: Types.WorldBuild = { " + ", ".join(f"{k} = {lua_str(v) if isinstance(v, str) else num(v)}" for k, v in sorted(bd.items())) + " }")
    out.append("")
    b = kit["budgets"]
    out.append("-- per world: ground parts (caps, bodies, water, falls, solids and the base), Texture objects once every tile id is real, scattered")
    out.append("-- props, the parts of their placeholders, PointLights, ambient emitters")
    out.append("local Budget: Types.WorldBudget = { " + ", ".join(f"{k} = {num(v)}" for k, v in sorted(b.items())) + " }")
    out.append("")
    out += ["return {", "\tKinds = Kinds,", "\tWater = Water,", "\tRecipes = Recipes,", "\tBuild = Build,", "\tBudget = Budget,", "}", ""]
    files["WorldKit.luau"] = "\n".join(out)
    return files


# --- main ---------------------------------------------------------------------------------------------------------------------------

PIECE_GROUPS = {0: "Home", 1: "Verdant", 2: "Frost", 3: "Nexus", 4: "Forge", 5: "Pearl", 6: "Toybox", 7: "Ruins"}


# The boards show clean block faces: Slate draws a scratched real-rock picture on a block up close, so stone is the matte Plaster.
CLEAN = {"Slate": "Plaster", "Rock": "Plaster", "Basalt": "Plaster", "Granite": "Plaster", "Limestone": "Plaster"}


def load_kit() -> dict:
    """kit.json plus each world's own set pieces: worlds/pieces/w<N>.py gives RECIPES (and optionally KINDS, WATER), written into that
    world's own module (data/WorldKit<Group>). A recipe whose mesh is imported (data/ModelAssets PropNames) is marked `mesh`: the world
    stands one mesh there, so its boxes are no parts of the budget."""
    kit = json.loads((WORLDS / "kit.json").read_text())
    for wid, group in PIECE_GROUPS.items():
        main = WORLDS / "pieces" / f"w{wid}.py"
        if not main.exists():
            continue
        # w<N>.py, then one file per hero piece (w<N>_<piece>.py, built piece by piece against a board crop), later files win
        recipes: dict = {}
        for path in [main] + sorted(main.parent.glob(f"w{wid}_*.py")):
            sys.path.insert(0, str(path.parent))
            spec = importlib.util.spec_from_file_location(f"pieces_{path.stem}", path)
            mod = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(mod)
            sys.path.pop(0)
            recipes.update(mod.RECIPES)
            kit["kinds"].update(getattr(mod, "KINDS", {}))
            kit["water"].update(getattr(mod, "WATER", {}))
        kit["recipes"].update(recipes)
        late = sorted(n for n in recipes if n.startswith("R19C"))   # Round 19C kit: its own generated module (WorldKitVerdant19C)
        for name in recipes:
            for rules in kit["groups"].values():
                if name in rules:
                    rules.remove(name)
        kit["groups"] = {group: sorted(set(recipes) - set(late)), **kit["groups"]}
        if late:
            # two modules, so neither nears the 180,000 character lint: the restyled legacy recipes (R19CS...) and the rest
            kit["groups"] = {group + "19C": [n for n in late if not n.startswith("R19CS")], group + "19CS": [n for n in late if n.startswith("R19CS")], **kit["groups"]}
    names = (OUT / "ModelAssets.luau").read_text().split("PropNames = {")[1].split("}")[0]
    for name in re.findall(r"(\w+) = true", names):
        if name in kit["recipes"]:
            kit["recipes"][name]["mesh"] = True
    for recipe in kit["recipes"].values():
        for b in recipe["boxes"]:
            b["material"] = CLEAN.get(b.get("material"), b.get("material"))
    return kit


# Round 19A: a second ground of a world, generated under its own name and used only behind a flag (Flags.Round19A). The production
# world's description and module are untouched. `rows`: its Caps and Bodies go to a module of their own, so neither passes the 180,000
# character lint (Studio refuses a Source of 200,000).
VARIANTS = {"1R19": {"world": 1, "desc": "world1_r19.json", "module": "WorldGen1R19", "rows": "WorldGen1R19Rows", "bodies": "WorldGen1R19Bodies"},
            # Round 19B: the same island redressed (mossy stone, rebuilt landmarks, denser planting); read only behind Flags.Round19B, so the
            # Round 19A ground stays as the owner played it.
            "1R19B": {"world": 1, "desc": "world1_r19b.json", "module": "WorldGen1R19B", "rows": "WorldGen1R19BRows", "bodies": "WorldGen1R19BBodies"},
            # Round 19C: the same island with the Verdant environment art system (pieces/w1_r19c.py: kit + placement rules); read only behind
            # Flags.Round19C over Round19B, so the 19B ground stays byte-identical as the rollback.
            "1R19C": {"world": 1, "desc": "world1_r19c.json", "module": "WorldGen1R19C", "rows": "WorldGen1R19CRows", "bodies": "WorldGen1R19CBodies"}}


def load(world_id) -> tuple[dict, dict]:
    kit = load_kit()
    name = VARIANTS[world_id]["desc"] if world_id in VARIANTS else f"world{world_id}.json"
    desc = json.loads((WORLDS / name).read_text())
    return desc, kit


# The camp's own ground (data/Camp): name = (x0, z0, x1, z1, from, to): a block inside it between these heights is in the way.
CAMP_LANES = {"Gather": (-19.5, 4, -14.5, 20, 0.6, 9), "Build": (14.5, 4, 19.5, 20, 0.6, 9), "Spark": (-1.5, 17.8, 14, 20.2, 0.6, 9),
              "Ship": (-6, -30, 6, -10, 0.6, 9), "Peddler": (-30, -11, -22, -5, 0.6, 9), "View": (-3.5, 8, 3.5, 34, 2.5, 16)}
CAMP_KEEP = {"CampAwning", "SightPost"} | {f"{ice}SignArm{at}" for ice in ("", "Ice") for at in ("High", "Mid", "Low")}


def camp_hit(kit: dict, p: tuple) -> str | None:
    """The camp lane (CAMP_LANES) a prop's blocks stand in, or None."""
    name, x, y, z, yaw, s = p
    if math.hypot(x, z) > 60 or name not in kit["recipes"]:
        return None
    a = math.radians(yaw)
    for b in kit["recipes"][name]["boxes"]:
        size, at = b["size"], b["at"]
        cx, cz = x + (at[0] * math.cos(a) + at[2] * math.sin(a)) * s, z + (at[2] * math.cos(a) - at[0] * math.sin(a)) * s
        half = (size[0] + size[2]) / 4 * s * 0.9
        low, high = y + (at[1] - size[1] / 2) * s, y + (at[1] + size[1] / 2) * s
        for lane, (x0, z0, x1, z1, lo, hi) in CAMP_LANES.items():
            if cx + half > x0 and cx - half < x1 and cz + half > z0 and cz - half < z1 and low < hi and high > lo:
                return lane
    return None


def world_budgets(desc: dict, kit: dict) -> dict:
    """The kit's budgets, with any the world's own `budgets` raises (a trial a real-phone frame-rate check keeps or undoes)."""
    return {**kit["budgets"], **desc.get("budgets", {})}


def generate(world_id: int):
    desc, kit = load(world_id)
    world = World(desc, kit).run()
    if desc.get("post"):
        # a description's own placement rules (Round 19C): props only, the terrain stays as built
        path = WORLDS / "pieces" / f"{desc['post']}.py"
        sys.path.insert(0, str(path.parent))
        spec = importlib.util.spec_from_file_location(f"post_{path.stem}", path)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        sys.path.pop(0)
        before = list(getattr(world, "camp_cut", []))
        mod.apply(world)
        world.clear_camp()
        world.camp_cut = before + world.camp_cut
    caps, bodies, waters = build_parts(world)
    stats = counts(world, caps, bodies, waters)
    return world, caps, bodies, waters, stats


def check_world(world: World, stats: dict) -> list[str]:
    """Problems that fail the build: an unknown kind or prop, a budget broken, a must-reach place not reachable on foot, a trap."""
    problems = []
    kit = world.kit
    for k in set(world.K):
        if k not in kit["kinds"]:
            problems.append(f"unknown kind {k}")
    for s in world.solids:
        if s[6] not in kit["kinds"]:
            problems.append(f"unknown solid kind {s[6]}")
    for p in getattr(world, "camp_cut", []):
        # a prop placed by hand that the camp clearing took out: Starhaven's hangar, its biggest landmark, was missing from every build
        # (2026-12-19) because its deck rail touched the ship's lane, and nothing said so; scatter that lands in the camp is cut silently
        if p in getattr(world, "placed", set()):
            problems.append(f"camp: placed {p[0]} at ({p[1]:g}, {p[3]:g}) enters the camp and was taken out; move it in the JSON")
    for p in world.props:
        if p[0] not in kit["recipes"]:
            problems.append(f"prop {p[0]} has no placeholder recipe")
    for key, cap in world_budgets(world.desc, kit).items():
        if stats[key] > cap:
            problems.append(f"{key} {stats[key]} over the budget {cap}")
    walk = reach(world, (0.0, 0.0), WALK)
    for name, x, z in must_reach(world):
        if not walk[world.index_at(x, z)]:
            problems.append(f"{name} at ({x}, {z}) is not reachable on foot from the camp")
    problems += parkour_problems(world)
    problems += float_problems(world)
    problems += ring_problems(world)
    problems += shortcut_problems(world)
    problems += undercity_problems(world)
    t = traps(world)
    if t:
        problems.append(f"{t} columns are traps (no way back to camp with a jump)")
    return problems


def component_counts(world: World, caps, bodies, waters) -> str:
    """Ground parts by component, and scatter by prop kind (the Round 19A performance report)."""
    kinds: dict[str, int] = {}
    for row in caps:
        kinds[world.kit["kinds"][row[5]].get("body", "?") if False else row[5]] = kinds.get(row[5], 0) + 1
    scatter: dict[str, int] = {}
    for p in world.props:
        scatter[p[0]] = scatter.get(p[0], 0) + 1
    top = sorted(scatter.items(), key=lambda kv: -kv[1])
    return (f"caps {len(caps)}, bodies {len(bodies)}, water {len(waters)}, falls {len(world.falls)}, solids {len(world.solids)}; scatter {len(world.props)} in "
            f"{len(scatter)} kinds: " + ", ".join(f"{k} {v}" for k, v in top[:14]))


def print_explore(key, world: World, stats: dict) -> None:
    m = explore_metrics(world)
    print(f"world {key}: reachable on foot {m['area']:.0f} studs2 (dry {m['dry']:.0f}); farthest walkable column {m['farthest']:.1f} s from the camp")
    print(f"world {key}: habitats (seconds on foot): " + ", ".join(f"{n}(r{r}) {t:.1f}" for n, r, t in m["habitats"]))
    print(f"world {key}: destinations (seconds on foot): " + ", ".join(f"{n} {t:.1f}" for n, t in m["destinations"]))
    print(f"world {key}: outer loop {m['loopLength']:.0f} studs = {m['loopSeconds']:.0f} s on foot ({m['loopSeconds'] / 2:.0f} s mounted); longest stretch without a stop "
          f"{m['loopGap']:.1f} s near ({m['loopGapAt'][0]:.0f}, {m['loopGapAt'][1]:.0f}); longest straight edge {m['straight']:g} studs; largest empty circle radius {m['clearance']:.0f} studs at ({m['clearanceAt'][0]:.0f}, {m['clearanceAt'][1]:.0f})")


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--check", action="store_true", help="fail if the committed Luau differs from a fresh generation")
    ap.add_argument("--report", action="store_true", help="print the counts and checks only")
    ap.add_argument("--worlds", default="0,1,2,3,4,5,6,7")
    ap.add_argument("--variants", default=",".join(VARIANTS), help="extra grounds behind a flag (VARIANTS); empty for none")
    ap.add_argument("--explore", action="store_true", help="with a variant: print the scale and exploration measures (--report prints them too)")
    ap.add_argument("--only", default="", help="write (or --check) only the files whose names start with one of these comma-separated prefixes")
    args = ap.parse_args(argv)
    kit = load_kit()
    outputs = {OUT / name: text for name, text in emit_kit(kit).items()}
    failed = False
    areas: dict[int, float] = {}
    for wid in [int(w) for w in args.worlds.split(",")]:
        world, caps, bodies, waters, stats = generate(wid)
        problems = check_world(world, stats)
        line = ", ".join(f"{k} {v}" for k, v in stats.items())
        print(f"world {wid}: {line}")
        for p in problems:
            print(f"world {wid}: PROBLEM {p}")
        failed = failed or bool(problems)
        areas[wid] = reach_area(world)
        outputs[OUT / f"WorldGen{wid}.luau"] = emit_world(world, caps, bodies, waters, stats)
    for key in [v for v in args.variants.split(",") if v]:
        var = VARIANTS[key]
        world, caps, bodies, waters, stats = generate(key)
        base = areas.get(var["world"])
        if base is None:
            base = reach_area(generate(var["world"])[0])
        problems = check_world(world, stats) + variant_problems(world, base)
        area = reach_area(world)
        print(f"world {key}: " + ", ".join(f"{k} {v}" for k, v in stats.items()))
        print(f"world {key}: components: " + component_counts(world, caps, bodies, waters))
        print(f"world {key}: grid {world.n} columns ({world.size} studs), reachable on foot {area:.0f} studs2 against world {var['world']}'s {base:.0f}: x{area / base:.3f}; dry land only (no water cells) {dry_area(world):.0f} against {dry_area(generate(var['world'])[0]):.0f}: x{dry_area(world) / dry_area(generate(var['world'])[0]):.3f}")
        hs = habitats(world)
        print(f"world {key}: {len(hs)} habitats, " + ", ".join(f"{h['id']}(r{h['ring']},{len(h['points'])})" for h in hs))
        if args.report or args.explore:
            print_explore(key, world, stats)
        for p in problems:
            print(f"world {key}: PROBLEM {p}")
        failed = failed or bool(problems)
        outputs[OUT / f"{var['module']}.luau"] = emit_world(world, caps, bodies, waters, stats, key)
        if var.get("rows"):
            outputs[OUT / f"{var['rows']}.luau"] = emit_rows(world, caps, bodies, waters, key, "Caps")
            outputs[OUT / f"{var['bodies']}.luau"] = emit_rows(world, caps, bodies, waters, key, "Bodies")
    if args.only:
        prefixes = tuple(args.only.split(","))
        outputs = {p: t for p, t in outputs.items() if p.name.startswith(prefixes)}
    if args.report:
        return 1 if failed else 0
    if args.check:
        stale = [p for p, text in outputs.items() if not p.exists() or p.read_text() != text]
        for p in stale:
            print(f"stale: {p.relative_to(ROOT)} (run python3 -I tools/blocky/world_gen.py)")
        return 1 if stale or failed else 0
    for path, text in outputs.items():
        path.write_text(text)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Voxel parts for the B63 alien rebuild: one part = a set of coloured cells on the 0.125-stud grid, written by a part builder.

Coordinates are in cells (integers), creature space as in the rest of the repo: x to the creature's right, y up, z to its back (it faces -z).
1 cell = CELL studs. A part file (JSON) is {"name", "mover", "pivot": [x, y, z] in cells (the same grid as the cells) or null, "cells": [[x, y, z, "RRGGBB"], ...],
"glow": ["RRGGBB", ...] (colours drawn as Neon)}. Builders use the shape helpers below and call Part.save(); assemble.py (Blender) merges
the parts of one species into a GLB.

    from vox import Part
    p = Part("head", mover=False)
    p.ellipsoid((0, 20, -4), (7, 6, 6), "2EC4E8")
    p.paint_where(lambda x, y, z: y > 24, "FFD23F")   # recolour cells already placed
    p.save("work/Zapfinch/parts/head.json")
"""
from __future__ import annotations

import json
import math
import pathlib
from typing import Callable, Iterable

CELL = 0.125  # studs a cell (Blocky-Style, B44)


def hexnorm(h: str) -> str:
    h = h.strip().lstrip("#").upper()
    if len(h) != 6 or any(c not in "0123456789ABCDEF" for c in h):
        raise ValueError("bad hex colour: %r" % h)
    return h


class Part:
    def __init__(self, name: str, mover: bool = False, pivot: tuple[float, float, float] | None = None):
        self.name = name
        self.mover = mover
        self.pivot = pivot
        self.cells: dict[tuple[int, int, int], str] = {}
        self.glow: set[str] = set()

    # --- placing cells
    def set(self, x: int, y: int, z: int, colour: str) -> None:
        self.cells[(int(x), int(y), int(z))] = hexnorm(colour)

    def clear(self, x: int, y: int, z: int) -> None:
        self.cells.pop((int(x), int(y), int(z)), None)

    def box(self, lo: Iterable[int], hi: Iterable[int], colour: str) -> None:
        """Every cell with lo <= (x, y, z) <= hi (inclusive)."""
        (x0, y0, z0), (x1, y1, z1) = lo, hi
        for x in range(min(x0, x1), max(x0, x1) + 1):
            for y in range(min(y0, y1), max(y0, y1) + 1):
                for z in range(min(z0, z1), max(z0, z1) + 1):
                    self.set(x, y, z, colour)

    def ellipsoid(self, centre: Iterable[float], radii: Iterable[float], colour: str, shell: float | None = None) -> None:
        """Cells whose centre is inside the ellipsoid (radii in cells). shell=t keeps only an outer layer about t cells thick."""
        (cx, cy, cz), (rx, ry, rz) = centre, radii
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
                for z in range(math.floor(cz - rz), math.ceil(cz + rz) + 1):
                    d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 + ((z - cz) / rz) ** 2
                    if d <= 1.0 and (shell is None or d >= (1 - shell / min(rx, ry, rz)) ** 2):
                        self.set(x, y, z, colour)

    def cylinder(self, base: Iterable[float], radius: float, height: int, colour: str, axis: str = "y") -> None:
        bx, by, bz = base
        for t in range(height):
            for a in range(math.floor(-radius), math.ceil(radius) + 1):
                for b in range(math.floor(-radius), math.ceil(radius) + 1):
                    if a * a + b * b <= radius * radius:
                        p = {"y": (bx + a, by + t, bz + b), "x": (bx + t, by + a, bz + b), "z": (bx + a, by + b, bz + t)}[axis]
                        self.set(*p, colour)

    def line(self, a: Iterable[float], b: Iterable[float], colour: str, thick: int = 1) -> None:
        """A run of cells from a to b, thick x thick across."""
        a, b = list(a), list(b)
        n = int(max(abs(b[i] - a[i]) for i in range(3))) + 1
        for k in range(n):
            t = k / max(1, n - 1)
            p = [round(a[i] + (b[i] - a[i]) * t) for i in range(3)]
            for dx in range(thick):
                for dy in range(thick):
                    self.set(p[0] + dx, p[1] + dy, p[2], colour)

    def plate(self, points2d: Iterable[tuple[int, int]], depth: tuple[int, int], colour: str, plane: str = "xy") -> None:
        """A flat shape from a list of 2D cells, extruded over depth (inclusive) on the third axis: for fans, feathers, trim."""
        for u, v in points2d:
            for w in range(depth[0], depth[1] + 1):
                p = {"xy": (u, v, w), "zy": (w, v, u), "xz": (u, w, v)}[plane]
                self.set(*p, colour)

    def paint_where(self, test: Callable[[int, int, int], bool], colour: str) -> None:
        for k in list(self.cells):
            if test(*k):
                self.cells[k] = hexnorm(colour)

    def mirror_x(self, about: float = -0.5) -> None:
        """Add the mirror image across x = about (the default -0.5 mirrors cell x onto -1 - x, a body two cells wide at the middle)."""
        for (x, y, z), c in list(self.cells.items()):
            self.cells[(round(2 * about - x), y, z)] = c

    def mark_glow(self, *colours: str) -> None:
        self.glow.update(hexnorm(c) for c in colours)

    # --- io
    def bounds_studs(self):
        xs, ys, zs = zip(*self.cells)
        return ([min(xs) * CELL, min(ys) * CELL, min(zs) * CELL], [(max(xs) + 1) * CELL, (max(ys) + 1) * CELL, (max(zs) + 1) * CELL])

    def to_json(self) -> dict:
        return {"name": self.name, "mover": self.mover, "pivot": list(self.pivot) if self.pivot else None,
                "glow": sorted(self.glow), "cells": [[x, y, z, c] for (x, y, z), c in sorted(self.cells.items())]}

    def save(self, path: str | pathlib.Path) -> None:
        path = pathlib.Path(path)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(self.to_json(), separators=(",", ":")))
        xs, ys, zs = zip(*self.cells)
        print("%s: %d cells, %d colours, cells x %d..%d y %d..%d z %d..%d" % (self.name, len(self.cells), len(set(self.cells.values())),
                                                                             min(xs), max(xs), min(ys), max(ys), min(zs), max(zs)))

    @staticmethod
    def load(path: str | pathlib.Path) -> "Part":
        d = json.loads(pathlib.Path(path).read_text())
        p = Part(d["name"], d.get("mover", False), tuple(d["pivot"]) if d.get("pivot") else None)
        for x, y, z, c in d["cells"]:
            p.cells[(x, y, z)] = c
        p.glow = set(d.get("glow", []))
        return p

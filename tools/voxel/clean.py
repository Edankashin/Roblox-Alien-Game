#!/usr/bin/env python3
"""Clean a voxelized photo-to-3D part (tools/voxel/voxelize.py) before the builders touch it. Plain Python, no bpy.

    python3 -I tools/voxel/clean.py WORK_DIR/parts/body.json [--ground 2] [--mirror pos|neg|union] [--mode 2] [--keep x0,y0,z0,x1,y1,z1]

--ground N   photo-to-3D meshes come with a shadow disc under the feet: drop every cell in the bottom N layers that has no cell
             straight above it at layer N, then drop the model back onto y = 0.
--mirror     make the creature left-right symmetric about the grid's centre plane (x <-> -1 - x): copy the +x half (pos), the -x
             half (neg), or keep a cell when either half has it and colour it from the half that has it (union).
--mode N     N passes of a colour mode filter on surface cells (a speckle of one or two cells takes its neighbours' colour).
--keep       a box (cells) the mode filter leaves alone (the eyes).
Order: ground, mirror, mode. Writes the file back and prints the counts.
"""
from __future__ import annotations

import argparse
import collections
import json
import pathlib

N6 = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
N26 = [(a, b, c) for a in (-1, 0, 1) for b in (-1, 0, 1) for c in (-1, 0, 1) if (a, b, c) != (0, 0, 0)]


def ground(cells, n):
    out = {k: c for k, c in cells.items() if k[1] >= n or (k[0], n, k[2]) in cells}
    lo = min(k[1] for k in out)
    return {(x, y - lo, z): c for (x, y, z), c in out.items()}


def mirror(cells, how):
    out = {}
    if how in ("pos", "neg"):
        for (x, y, z), c in cells.items():
            if (x >= 0) == (how == "pos"):
                out[(x, y, z)] = c
                out[(-1 - x, y, z)] = c
        return out
    for (x, y, z), c in cells.items():
        out[(x, y, z)] = c
        out.setdefault((-1 - x, y, z), c)
    return out


def mode(cells, keep):
    surf = {k for k in cells if any((k[0] + a, k[1] + b, k[2] + c) not in cells for a, b, c in N6)}
    out = dict(cells)
    changed = 0
    for k in surf:
        if keep and all(keep[i] <= k[i] <= keep[i + 3] for i in range(3)):
            continue
        cnt = collections.Counter(cells[q] for q in ((k[0] + a, k[1] + b, k[2] + c) for a, b, c in N26) if q in surf)
        if not cnt:
            continue
        top, n = cnt.most_common(1)[0]
        if top != cells[k] and cnt.get(cells[k], 0) <= 2 and n >= 5:
            out[k] = top
            changed += 1
    return out, changed


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("part")
    ap.add_argument("--ground", type=int, default=0)
    ap.add_argument("--mirror", choices=["pos", "neg", "union"], default=None)
    ap.add_argument("--mode", type=int, default=0)
    ap.add_argument("--keep", default=None)
    a = ap.parse_args()
    path = pathlib.Path(a.part)
    d = json.loads(path.read_text())
    cells = {(x, y, z): c for x, y, z, c in d["cells"]}
    print("in: %d cells" % len(cells))
    if a.ground:
        cells = ground(cells, a.ground)
        print("ground: %d cells" % len(cells))
    if a.mirror:
        cells = mirror(cells, a.mirror)
        print("mirror %s: %d cells" % (a.mirror, len(cells)))
    keep = [int(v) for v in a.keep.split(",")] if a.keep else None
    for i in range(a.mode):
        cells, n = mode(cells, keep)
        print("mode pass %d: %d recoloured" % (i + 1, n))
    d["cells"] = [[x, y, z, c] for (x, y, z), c in sorted(cells.items())]
    path.write_text(json.dumps(d))
    print("out: %d cells, %d colours" % (len(cells), len(set(cells.values()))))


if __name__ == "__main__":
    main()

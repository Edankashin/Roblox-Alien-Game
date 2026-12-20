"""Gives a built cube model real depth where its board only drew two flat pictures. Applied by export.py after the grid is built,
so grid.npz, the recipe and the front view stay what they were. Moves per alien in deepen.json, in order:

  {"op": "scale", "axis": "y", "by": 1.8}                     every cube's distance from the middle grows along the axis
  {"op": "bulge", "axis": "x", "by": 0.5, "y": [a, b], "z": [c, d]}   the same, strongest in the middle of the box and nothing at its
                                                              edge: a flat side becomes a dome
  {"op": "cross", "z": [c, d]}                                the slice of rows also stands turned a quarter about the upright axis
                                                              through its own middle (a crown, a hoop, legs): solid from the side too
                                                              "fresh": true leaves the turned copy's side and back faces unpainted (for sidefill.py)
  {"op": "wave", "by": 5, "turns": 1, "y": [a, b]}            the body winds to both sides along its length (a serpent)
  {"op": "pad", ...} is not needed: the grid grows by itself.

Axes are the grid's: x across the face, y from the face to the back, z up. Boxes are shares (0 to 1) of the model's own bounds,
so a rebuilt grid keeps its moves. "part": "name" limits a move to one part. Face colours and the fine picture patches travel
with their cubes; a quarter turn carries the side's picture to the front and back of the turned slice and the other way round."""
import json, os
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
GROW = 40  # empty cubes added on each side in x and y while a move runs


def moves(alien):
    return json.load(open(os.path.join(HERE, "deepen.json"))).get(alien, [])


class Field:
    def __init__(self, g, fine):
        p = ((GROW, GROW), (GROW, GROW), (0, 0))
        self.v = np.pad(g.v, p); self.part = np.pad(g.part, p)
        self.face = np.pad(g.face, ((0, 0),) + p) if g.face is not None else np.zeros((6,) + self.v.shape, np.int16)
        self.pid = np.full((6,) + self.v.shape, -1, np.int32)  # which fine patch each face shows
        self.px = list(fine.values())
        for i, (d, x, y, z) in enumerate(fine):
            self.pid[d, x + GROW, y + GROW, z] = i
        self.parts = list(g.parts)

    def bounds(self, part=None):
        m = self.v > 0
        if part:
            m = m & (self.part == self.parts.index(part))
        i = np.argwhere(m)
        return i.min(0), i.max(0) + 1

    def take(self, X, Y, Z, keep):
        """every target cube shows the cube at X, Y, Z (index arrays); keep False = empty"""
        n = self.v.shape
        ok = keep & (X >= 0) & (X < n[0]) & (Y >= 0) & (Y < n[1])
        X, Y = np.clip(X, 0, n[0] - 1), np.clip(Y, 0, n[1] - 1)
        out = [np.where(ok, a[X, Y, Z], 0) for a in (self.v, self.part)]
        face = np.where(ok[None], self.face[:, X, Y, Z], 0)
        pid = np.where(ok[None], self.pid[:, X, Y, Z], -1)
        return out[0], out[1], face, pid


def inside(f, m):
    """the box of a move in cube coordinates and its mask over the grid"""
    lo, hi = f.bounds(m.get("part"))
    b = []
    for k, ax in enumerate("xyz"):
        r = m.get(ax, [0, 1])
        b.append((lo[k] + r[0] * (hi[k] - lo[k]), lo[k] + r[1] * (hi[k] - lo[k])))
    g = np.meshgrid(*[np.arange(s) + 0.5 for s in f.v.shape], indexing="ij")
    return b, g


def apply_move(f, m):
    b, G = inside(f, m)
    I = [np.floor(c).astype(int) for c in G]
    op = m["op"]
    if op in ("scale", "bulge"):
        k = "xyz".index(m["axis"])
        c = (b[k][0] + b[k][1]) / 2
        others = [i for i in range(3) if i != k]
        if op == "scale":
            edge = float(m.get("soft", 0))  # rows over which the move fades in at the box's ends, so a partial box leaves no step
            w = np.ones(f.v.shape)
            for i in others:
                w *= (G[i] >= b[i][0]) & (G[i] <= b[i][1]) if not edge else np.clip(np.minimum(G[i] - b[i][0], b[i][1] - G[i]) / edge, 0, 1)
            by = 1 + (m["by"] - 1) * w
        else:
            r2 = sum(((G[i] - (b[i][0] + b[i][1]) / 2) / ((b[i][1] - b[i][0]) / 2)) ** 2 for i in others)
            n = m.get("steps", 4)  # the dome rises in this many terraces: fewer triangles, and steps that read as blocks
            by = 1 + m["by"] * np.ceil(np.sqrt(np.clip(1 - r2, 0, 1)) * n) / n
        src = list(I)
        src[k] = np.floor(c + (G[k] - c) / by).astype(int)
        res = f.take(*src, np.ones(f.v.shape, bool))
        if m.get("part"):  # only that part moves; what it uncovers is empty, what it covers it wins
            pi = f.parts.index(m["part"])
            hit = (res[1] == pi) & (res[0] > 0)
            stay = (f.part != pi) & (f.v > 0)
            merge(f, res, hit, stay)
            return
        f.v, f.part, f.face, f.pid = res
    elif op == "wave":
        t = (G[1] - b[1][0]) / (b[1][1] - b[1][0])
        on = (t > 0) & (t < 1)
        dx = np.where(on, m["by"] * np.sin(2 * np.pi * m.get("turns", 1) * t) * np.sin(np.pi * np.clip(t, 0, 1)), 0)
        f.v, f.part, f.face, f.pid = f.take(I[0] - np.round(dx).astype(int), I[1], I[2], np.ones(f.v.shape, bool))
    elif op == "cross":
        box = np.ones(f.v.shape, bool)
        for k in range(3):
            box &= (G[k] >= b[k][0]) & (G[k] <= b[k][1])
        at = np.argwhere(box & (f.v > 0))
        cx, cy = np.median(at[:, 0]) + 0.5, np.median(at[:, 1]) + 0.5  # the slice's own middle: a crown off to one side turns in place
        if "at" in m:  # the turning axis as shares of the whole model
            lo, hi = f.bounds()
            cx, cy = lo[0] + m["at"][0] * (hi[0] - lo[0]), lo[1] + m["at"][1] * (hi[1] - lo[1])
        s = m.get("by", 1.0)
        X = np.floor(cx + (G[1] - cy) / s).astype(int)  # the turned copy: what stood to the viewer's right now stands at the back
        Y = np.floor(cy - (G[0] - cx) / s).astype(int)
        rows = (G[2] >= b[2][0]) & (G[2] <= b[2][1])
        v, part, face, pid = f.take(X, Y, I[2], rows & box[np.clip(X, 0, f.v.shape[0] - 1), np.clip(Y, 0, f.v.shape[1] - 1), I[2]])
        # face directions turn too: 0/1 = -x/+x, 2/3 = -y/+y, 4/5 = down/up
        turn = [3, 2, 0, 1, 4, 5]
        face, pid = face[turn], pid[turn]
        if m.get("fresh"):  # the turned copy keeps only its front picture; its sides and back are left unpainted for sidefill.py (a quarter turn put the board's front picture on the side, a streak)
            for q in (0, 1, 3):
                face[q] = 0; pid[q] = -1
        if m.get("part"):
            v = np.where(part == f.parts.index(m["part"]), v, 0)
        merge(f, (v, part, face, pid), (v > 0) & (f.v == 0), f.v > 0)
    else:
        raise ValueError(op)


def merge(f, res, hit, stay):
    v, part, face, pid = res
    f.v = np.where(hit, v, np.where(stay, f.v, 0))
    f.part = np.where(hit, part, np.where(stay, f.part, 0))
    f.face = np.where(hit[None], face, np.where(stay[None], f.face, 0))
    f.pid = np.where(hit[None], pid, np.where(stay[None], f.pid, -1))


def apply(alien, g, fine, todo=None):
    """(grid, fine patches) with the alien's moves applied; both untouched when it has none"""
    todo = moves(alien) if todo is None else todo
    if not todo:
        return g, fine
    import kit
    f = Field(g, fine)
    for m in todo:
        apply_move(f, m)
    lo, hi = f.bounds()
    if lo[0] < 1 or lo[1] < 1 or hi[0] > f.v.shape[0] - 1 or hi[1] > f.v.shape[1] - 1:
        raise SystemExit("%s: a move reaches past the grid; raise GROW" % alien)
    out = kit.Grid(*f.v.shape, dict(zip(g.names, g.rgb)))
    out.v[:] = f.v; out.part[:] = f.part; out.parts = f.parts; out.face = f.face.astype(np.int16)
    out.line_every = getattr(g, "line_every", 1)
    d, x, y, z = np.nonzero(f.pid >= 0)
    return out, {(int(a), int(b), int(c), int(e)): f.px[f.pid[a, b, c, e]] for a, b, c, e in zip(d, x, y, z)}

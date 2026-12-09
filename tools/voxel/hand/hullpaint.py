"""Shape from the board's outlines, colour from the board's cells, relief by hand.
python3 -I tools/voxel/hand/hullpaint.py Pebblet      reads tools/voxel/hand/pebblet/recipe.py, writes pebblet/grid.npz, frame.json
Steps (one cube = one board cell, N = recipe BLOCKS_TALL rows):
1. Base solid: for every row, the front figure gives the width and the right figure the depth; the row is filled as a rounded
   box (superellipse, recipe ROUND) between them. A row with several long runs (legs) is filled run by run. Short runs and
   whatever recipe TRIM cuts off (an eye or tongue sticking out) are left out of the base.
   recipe SHAPES adds rounded solids by hand (centre, radii, exponent) where the outlines cannot give the body.
   recipe SMOOTH evens out one-row ridges; recipe CLEAR empties board cells that are not the creature; recipe VOLUMES gives a
   thin or separate part its own depth: the cells of a view inside a box, filled over a span of the view at right angles.
2. Relief: recipe RELIEF items push the cells of a view outward by a few cubes (an eye bulge, a tongue, pebbles, moss), chosen by
   a box of board columns and rows and, if wanted, a colour test; nothing is pushed outside the outlines of the four views.
   recipe PIXELS corrects single board cells by hand first (a brow arch the cell grid blurred, a mouth corner).
3. Paint: every surface cube takes the colour of the board cell it faces (the view its surface normal points at, among the
   views that really see it); relief cubes keep the colour of the cell that raised them; cubes no side view sees (tops) take
   the colour of the nearest painted cube. Each side face a view sees first then takes that view's cell colour on that face alone
   (so every straight-on view repeats the board cell for cell; recipe FACES = False turns it off). Colours are quantised to recipe COLOURS tones.
Parts: recipe PARTS cuts moving parts out of the body by boxes of cells ({"name", "front": (col0, col1), "right": (col0, col1),
"rows": (row0, row1), "pivot": "top" | "bottom" | "centre"}); everything else is "body". A part may give "thin": (opening, clear) instead of the boxes (see thin_mask). export.py gives each its own mesh on its pivot."""
import sys, os, json, importlib
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
import kit, score

VIEWS = ("front", "right", "back", "left")
DIRS = {"front": (0, -1, 0), "right": (1, 0, 0), "back": (0, 1, 0), "left": (-1, 0, 0)}
M = 5  # empty cubes around the figure's frame


def runs(row):
    out, start = [], None
    for i, f in enumerate(list(row) + [False]):
        if f and start is None:
            start = i
        elif not f and start is not None:
            out.append((start, i - 1)); start = None
    return out


def main_runs(row, limb=0.4):
    rs = runs(row)
    if not rs:
        return []
    longest = max(b - a + 1 for a, b in rs)
    return [(a, b) for a, b in rs if (b - a + 1) >= limb * longest]


class Maps:
    """the four board cell maps laid into grid coordinates: occ[view][col, z], col[view][col, z, 3]; and the view column of a cube"""
    def __init__(self, alien, n, pixels=(), clear=(), two_scale=0, fill=(), calm=0):
        ms = score._measure()
        self.cells = {v: ms["cells"](alien, v, n) for v in VIEWS}
        if calm:  # CALM = n: the board's cells reduced to n colours shared by all views, and lone speckles (a cell with fewer than two like neighbours) take their neighbourhood's commonest colour. For boards whose fur, flame or wing patterns turn to confetti at cube size
            from scipy.cluster.vq import kmeans2
            allc = np.concatenate([c[o] for o, c in self.cells.values()]).astype(float)
            cen, _ = kmeans2(allc, int(calm), minit="++", seed=1)
            for v in VIEWS:
                o, c = self.cells[v]
                lab = ((c[..., None, :].astype(float) - cen[None, None]) ** 2).sum(-1).argmin(-1)
                lab[~o] = -1
                for _ in range(2):
                    pl = np.pad(lab, 1, constant_values=-1); new = lab.copy()
                    for r in range(lab.shape[0]):
                        for k in range(lab.shape[1]):
                            if lab[r, k] < 0:
                                continue
                            nb = pl[r:r + 3, k:k + 3].ravel(); nb = np.delete(nb, 4); nb = nb[nb >= 0]
                            if len(nb) >= 3 and (nb == lab[r, k]).sum() < 2:
                                new[r, k] = np.bincount(nb).argmax()
                    lab = new
                c[o] = cen[lab[o]]
        for (v, r, k, hx) in pixels:  # hand corrections to the board cells: (view, row, col, "#RRGGBB" or None to empty the cell)
            self.cells[v][0][r, k] = hx is not None
            if hx:
                self.cells[v][1][r, k] = [int(hx[i:i + 2], 16) for i in (1, 3, 5)]
        for it in fill:  # recolour occupied cells in a box: (view, r0, r1, c0, c1, "#RRGGBB"[, test]) -- for a view that painted the wrong thing there
            v, r0, r1, c0, c1, hx = it[:6]
            o, c = self.cells[v]
            rgbv = [int(hx[i:i + 2], 16) for i in (1, 3, 5)]
            for r in range(max(0, r0), min(o.shape[0] - 1, r1) + 1):
                for k in range(max(0, c0), min(o.shape[1] - 1, c1) + 1):
                    if o[r, k] and (len(it) < 7 or it[6](*c[r, k])):
                        c[r, k] = rgbv
        for (v, r0, r1, c0, c1) in clear:  # boxes of board cells that are not the creature (ground glare between the feet)
            self.cells[v][0][r0:r1 + 1, c0:c1 + 1] = False
        if two_scale:  # a big block (2x2 cells) whose cells are nearly one colour becomes one flat colour: chunky blocks, no speckle; detail stays fine
            for v in VIEWS:
                o, c = self.cells[v]
                for r in range(0, o.shape[0] - 1, 2):
                    for k in range(0, o.shape[1] - 1, 2):
                        m = o[r:r + 2, k:k + 2]
                        if m.sum() < 2:
                            continue
                        px = c[r:r + 2, k:k + 2][m]
                        med = np.median(px, axis=0)
                        if np.sqrt(((px - med) ** 2).sum(1)).max() < two_scale:
                            c[r:r + 2, k:k + 2][m] = med
        self.quantise = ms["quantise"]
        self.n = n
        self.W, self.D = self.cells["front"][0].shape[1], self.cells["right"][0].shape[1]
        self.nx, self.ny, self.nz = self.W + 2 * M, self.D + 2 * M, n + 2 * M
        self.start = {"front": M, "right": M,
                      "back": self.nx - (M + self.W) + (self.W - self.cells["back"][0].shape[1]) // 2,
                      "left": self.ny - (M + self.D) + (self.D - self.cells["left"][0].shape[1]) // 2}
        self.occ, self.col = {}, {}
        for v in VIEWS:
            o, c = self.cells[v]
            size = self.nx if v in ("front", "back") else self.ny
            O = np.zeros((size, self.nz), bool); C = np.zeros((size, self.nz, 3))
            for r in range(n):
                for k in range(o.shape[1]):
                    if o[r, k]:
                        O[self.start[v] + k, M + n - 1 - r] = True; C[self.start[v] + k, M + n - 1 - r] = c[r, k]
            self.occ[v], self.col[v] = O, C

    def vcol(self, view, x, y):
        return x if view == "front" else y if view == "right" else self.nx - 1 - x if view == "back" else self.ny - 1 - y

    def z(self, r):
        return M + self.n - 1 - r


def build(alien):
    rec = importlib.import_module(alien.lower() + ".recipe")
    n = rec.BLOCKS_TALL
    mp = Maps(alien, n, getattr(rec, "PIXELS", ()), getattr(rec, "CLEAR", ()), getattr(rec, "TWO_SCALE", 0), getattr(rec, "FILL", ()), getattr(rec, "CALM", 0))
    nx, ny, nz = mp.nx, mp.ny, mp.nz
    X, Y, Z = np.meshgrid(np.arange(nx), np.arange(ny), np.arange(nz), indexing="ij")
    solid = np.zeros((nx, ny, nz), bool)
    # allowed: inside the outline of all four views
    allowed = np.ones((nx, ny, nz), bool)
    for v in VIEWS:
        c = mp.vcol(v, X, Y)
        allowed &= mp.occ[v][c, Z]
    # 1. base solid
    of, orr = mp.cells["front"][0].copy(), mp.cells["right"][0].copy()
    for (view, r0, r1, c0, c1) in getattr(rec, "TRIM", []):  # board cells left out of the base (inclusive boxes)
        (of if view == "front" else orr)[r0:r1 + 1, c0:c1 + 1] = False
    for vol in getattr(rec, "VOLUMES", []):  # cells a volume takes over are left out of the base rows
        if vol.get("carve", True) and vol["view"] in ("front", "right"):
            r0, r1, c0, c1 = vol["box"]
            (of if vol["view"] == "front" else orr)[r0:r1 + 1, c0:c1 + 1] = False
    p = getattr(rec, "ROUND", 2.6)
    rows_f, rows_s = [main_runs(of[r]) for r in range(n)], [main_runs(orr[r]) for r in range(n)]
    k = getattr(rec, "SMOOTH", 0)  # median over 2k+1 rows of a single run's ends: takes out one-row ridges ("lathe rings")
    if k:
        for rows in (rows_f, rows_s):
            single = [rr[0] if len(rr) == 1 else None for rr in rows]
            for r in range(n):
                if single[r] is None:
                    continue
                near = [single[q] for q in range(max(0, r - k), min(n, r + k + 1)) if single[q] is not None]
                rows[r] = [(int(np.median([a for a, _ in near])), int(np.median([b for _, b in near])))]
    for r in range(n):
        fr, sr = rows_f[r], rows_s[r]
        if not fr or not sr:
            continue
        z = mp.z(r)
        single = len(fr) == 1 and len(sr) == 1
        for (xa, xb) in fr:
            for (ya, yb) in sr:
                cx, cy, rx, ry = (xa + xb + 1) / 2 + M, (ya + yb + 1) / 2 + M, (xb - xa + 1) / 2, (yb - ya + 1) / 2
                q = p if single else getattr(rec, "LIMB_ROUND", 6.0)
                m = (np.abs((X[:, :, z] + 0.5 - cx) / rx) ** q + np.abs((Y[:, :, z] + 0.5 - cy) / ry) ** q) <= 1.0
                solid[:, :, z] |= m
    shape_fill = []
    fixed = []  # (cubes, colour): painted that one colour whatever the views show
    # 1a. shapes: rounded solids set by hand where the outlines cannot give the body (a bird in front of its own tail fan)
    for sh in getattr(rec, "SHAPES", []):  # centre (front column, right column, row), radii (same order), exponent (2 = ellipsoid, higher = boxier)
        (cx, cy, cr), (rx, ry, rz), q = sh["c"], sh["r"], sh.get("p", 2.0)
        m = (np.abs((X + 0.5 - (cx + M)) / rx) ** q + np.abs((Y + 0.5 - (cy + M)) / ry) ** q + np.abs((Z + 0.5 - (M + n - cr)) / rz) ** q) <= 1.0
        if sh.get("outside"):  # keep the whole shape even where a sparse outline would cut it (eyeballs on stalks)
            allowed = allowed | m
        solid |= m & allowed
        if sh.get("paint"):  # the whole shape in its colour (a hat brim whose top no view shows cleanly)
            fixed.append((m & allowed, [int(sh["colour"][i:i + 2], 16) for i in (1, 3, 5)]))
        if sh.get("colour"):  # cubes of this shape that no view sees first (behind a wing plate) take this colour, not their neighbour's
            shape_fill.append((m & allowed, [int(sh["colour"][i:i + 2], 16) for i in (1, 3, 5)]))
    # 1a1. spikes: a tapering bar from a base point to a tip point (crystal shards, mane and back spikes, horns, a curved tail as a chain of them). No outline can give a slanted point.
    spike_keep = np.zeros(solid.shape, bool)  # spikes are thin on purpose: CHUNK must not erode them
    for sp in getattr(rec, "SPIKES", []):  # a, b (front column, right column, row) base and tip; r base radius, r_tip tip radius (default 0.5); colour paints it, else the board shows
        pa = np.array([sp["a"][0] + M, sp["a"][1] + M, M + n - sp["a"][2]], float); pb = np.array([sp["b"][0] + M, sp["b"][1] + M, M + n - sp["b"][2]], float)
        ab = pb - pa; L2 = max(1e-6, float(ab @ ab))
        st = int(sp.get("step", getattr(rec, "SPIKE_STEP", 1)))  # "step": 2 builds the bar from blocks 2 cubes a side: chunky steps like the references' big voxels, at about a third of the triangles
        P = np.stack([(X // st) * st + st / 2, (Y // st) * st + st / 2, (Z // st) * st + st / 2], -1) - pa
        t = np.clip((P @ ab) / L2, 0, 1)
        perp = P - t[..., None] * ab
        dist = np.abs(perp).max(-1) if sp.get("square") else np.linalg.norm(perp, axis=-1)  # "square": a square cross-section (blocky shards and feathers; flat sides cost far fewer triangles than round ones)
        m = dist <= sp.get("r", 2.0) + (sp.get("r_tip", 0.5) - sp.get("r", 2.0)) * t
        allowed = allowed | m
        solid |= m; spike_keep |= m
        if sp.get("colour"):
            c0_ = np.array([int(sp["colour"][i:i + 2], 16) for i in (1, 3, 5)], float)
            if sp.get("colour_to"):  # the colour runs from "colour" at the base to "colour_to" at the tip, in five steps
                c1_ = np.array([int(sp["colour_to"][i:i + 2], 16) for i in (1, 3, 5)], float)
                for bi in range(5):
                    band = m & (t >= bi / 5) & ((t < (bi + 1) / 5) | (bi == 4))
                    fixed.append((band, [int(v) for v in c0_ + (c1_ - c0_) * bi / 4]))
            else:
                fixed.append((m, [int(v) for v in c0_]))
    # 1a2. rings: an orbit band no outline can give (the board shows it edge-on or cut). Built whole, in one colour.
    for rg in getattr(rec, "RINGS", []):  # c (front column, right column, row), r (radius across, radius in depth), tilt (degrees: the alien's left side of the ring rises), t (half thickness in cubes), colour, arc (start, end degrees; 0 = alien's right... 90 = front)
        from scipy import ndimage
        (cx, cy, cr), (ra, rb) = rg["c"], rg["r"]
        tl = np.radians(rg.get("tilt", 0)); a0, a1 = rg.get("arc", (0, 360))
        pts = np.zeros((nx, ny, nz), bool)
        for th in np.radians(np.arange(a0, a1, 0.5)):
            x = cx + M + ra * np.cos(th) * np.cos(tl); z = M + n - cr + ra * np.cos(th) * np.sin(tl) - rb * np.sin(th) * np.sin(np.radians(rg.get("dip", 0))); y = cy + M - rb * np.sin(th)
            q = (int(round(x)), int(round(y)), int(round(z)))
            if 0 <= q[0] < nx and 0 <= q[1] < ny and 0 <= q[2] < nz:
                pts[q] = True
        if pts.any():
            m = ndimage.distance_transform_edt(~pts) <= rg.get("t", 1.0)
            allowed = allowed | m; solid |= m
            fixed.append((m, [int(rg["colour"][i:i + 2], 16) for i in (1, 3, 5)]))
    # 1b. volumes: thin or separate parts given their own depth (leaves, fans, wings, antennae)
    for vol in getattr(rec, "VOLUMES", []):
        view, (r0, r1, c0, c1), (d0, d1), test = vol["view"], vol["box"], vol["span"], vol.get("test")
        o, c = mp.cells[view]
        vmask = np.zeros((nx, ny, nz), bool)
        infl = vol.get("inflate", 0)  # 0 = a slab of the full span everywhere; 1 = pillowed: full span in the middle of the part, thinning to one cube at its outline (tails, ears, limbs, torsos taper by themselves)
        if infl:
            from scipy import ndimage
            reg = np.zeros(o.shape, bool)
            ra, rb, ca, cb = max(0, r0), min(n - 1, r1) + 1, max(0, c0), min(o.shape[1] - 1, c1) + 1
            reg[ra:rb, ca:cb] = o[ra:rb, ca:cb]
            if test:
                for r in range(ra, rb):
                    for kk in range(ca, cb):
                        reg[r, kk] = reg[r, kk] and bool(test(*c[r, kk]))
            dist = ndimage.distance_transform_edt(np.pad(reg, 1))[1:-1, 1:-1]
            dmax = max(1.0, min(float(dist.max()), vol.get("inflate_reach", 1e9)))
        for r in range(max(0, r0), min(n - 1, r1) + 1):
            for kk in range(max(0, c0), min(o.shape[1] - 1, c1) + 1):
                if not o[r, kk] or (test and not test(*c[r, kk])):
                    continue
                col, z = mp.start[view] + kk, mp.z(r)
                e0, e1 = d0, d1
                if "span_to" in vol:  # the span slides and narrows along the part: "span" at the box's first row (or column), "span_to" at its last
                    if vol.get("along", "rows") == "rows":
                        u = (r - r0) / max(1, r1 - r0)
                    else:
                        u = (kk - c0) / max(1, c1 - c0)
                    u = min(1.0, max(0.0, u))
                    e0 = int(round(d0 + (vol["span_to"][0] - d0) * u)); e1 = int(round(d1 + (vol["span_to"][1] - d1) * u))
                if infl:
                    t = min(1.0, dist[r, kk] / dmax)
                    frac = (1 - infl) + infl * np.sqrt(max(0.0, 1 - (1 - t) ** 2))
                    half = max(0.5, frac * (e1 - e0 + 1) / 2.0); mid = (e0 + e1 + 1) / 2.0
                    e0, e1 = int(round(mid - half)), int(round(mid + half)) - 1
                for dd in range(e0, e1 + 1):  # span is in cells of the view at right angles (right-view columns for front/back, front-view columns for right/left)
                    q = (col, M + dd, z) if view == "front" else (nx - 1 - col, M + dd, z) if view == "back" else (M + dd, col, z) if view == "right" else (M + dd, ny - 1 - col, z)
                    if 0 <= q[0] < nx and 0 <= q[1] < ny and (allowed[q] or vol.get("outside")):
                        solid[q] = True; vmask[q] = True
        if vol.get("paint"):  # the whole part in one clean colour; "keep": test(r, g, b) leaves the board's cells that pass it (eyes, a badge)
            fixed.append((vmask, [int(vol["paint"][i:i + 2], 16) for i in (1, 3, 5)], vol.get("keep"), vol.get("mix", 0)))
    ch = getattr(rec, "CHUNK", 0)  # the body is built of big blocks (ch cubes a side): snap the base to them, so the outline steps like the board's; relief stays fine
    if ch:
        for i in range(M % ch, nx - ch + 1, ch):
            for j in range(M % ch, ny - ch + 1, ch):
                for k in range(M % ch, nz - ch + 1, ch):
                    solid[i:i + ch, j:j + ch, k:k + ch] = solid[i:i + ch, j:j + ch, k:k + ch].mean() >= getattr(rec, "CHUNK_FILL", 0.5)
        if getattr(rec, "SPIKES_SHARP", True):  # False: spikes are snapped to the CHUNK blocks like the rest (chunkier, far fewer triangles)
            solid |= spike_keep
    # 2. relief
    colour = np.zeros((nx, ny, nz, 3)); painted = np.zeros((nx, ny, nz), bool); locked = np.zeros((nx, ny, nz), bool)

    def first_hit(view, col, z):
        """the cube first seen in that view's cell, or None"""
        d = DIRS[view]
        if view == "front":
            line = [(col, j, z) for j in range(ny)]
        elif view == "back":
            line = [(nx - 1 - col, j, z) for j in range(ny - 1, -1, -1)]
        elif view == "right":
            line = [(i, col, z) for i in range(nx - 1, -1, -1)]
        else:
            line = [(i, ny - 1 - col, z) for i in range(nx)]
        for q in line:
            if solid[q]:
                return q
        return None

    keep = np.zeros((nx, ny, nz), bool)  # flat discs keep their cell colour on every face
    relief_part = {}  # a RELIEF item with "part": its raised cubes become that moving part (an eye disc as the face plate, which blinks by squashing)
    relief_views = sorted({it["view"] for it in getattr(rec, "RELIEF", [])})
    for item in getattr(rec, "RELIEF", []):
        view, (r0, r1, c0, c1), test, amount = item["view"], item["box"], item.get("test"), item["amount"]
        d = DIRS[view]
        o, c = mp.cells[view]
        flat_hits = []
        before = solid.copy()
        for r in range(max(0, r0), min(n - 1, r1) + 1):
            for k in range(max(0, c0), min(o.shape[1] - 1, c1) + 1):
                if not o[r, k] or (test and not test(*c[r, k])):
                    continue
                col, z = mp.start[view] + k, mp.z(r)
                hit = first_hit(view, col, z)
                if hit is None:
                    if not item.get("free"):
                        continue
                    # nothing behind this cell: start from the far side of the allowed column and come forward
                    cand = [q for q in ([(col, j, z) for j in range(ny)] if view == "front" else [(nx - 1 - col, j, z) for j in range(ny)] if view == "back" else [(i, col, z) for i in range(nx)] if view == "right" else [(i, ny - 1 - col, z) for i in range(nx)]) if allowed[q]]
                    if not cand:
                        continue
                    for q in cand:
                        solid[q] = True; colour[q] = c[r, k]; painted[q] = True; locked[q] = True
                    continue
                if item.get("flat"):
                    flat_hits.append((hit, c[r, k])); continue
                for t in range(1, amount + 1):
                    q = (hit[0] + d[0] * t, hit[1] + d[1] * t, hit[2])
                    if not (0 <= q[0] < nx and 0 <= q[1] < ny) or (not allowed[q] and not item.get("outside")):
                        break
                    solid[q] = True; colour[q] = c[r, k]; painted[q] = True; locked[q] = True
                if amount == 0:  # lock the colour without raising
                    colour[hit] = c[r, k]; painted[hit] = True; locked[hit] = True
        if flat_hits:  # "flat": every cell is raised to one plane, `amount` cubes in front of the nearest hit (a disc, not a shell)
            ax = 0 if d[0] else 1
            plane = (max if d[ax] > 0 else min)(h[ax] for h, _ in flat_hits) + d[ax] * amount
            for h, cc in flat_hits:
                q = list(h)
                while q[ax] != plane:
                    q[ax] += d[ax]
                    solid[tuple(q)] = True; colour[tuple(q)] = cc; painted[tuple(q)] = True; locked[tuple(q)] = True; keep[tuple(q)] = True
        if item.get("part"):
            relief_part[item["part"]] = relief_part.get(item["part"], np.zeros_like(solid)) | (solid & ~before)
    crumbs = getattr(rec, "CRUMBS", 8)  # loose pieces smaller than this many cubes are dropped (stray cells where two views disagree); 0 keeps everything
    if crumbs:
        from scipy import ndimage
        lab, cnt = ndimage.label(solid, structure=np.ones((3, 3, 3)))
        if cnt > 1:
            sizes = ndimage.sum(solid, lab, range(1, cnt + 1))
            small = np.isin(lab, [i + 1 for i, sz in enumerate(sizes) if sz < crumbs])
            solid &= ~small; locked &= ~small; painted &= ~small; keep &= ~small
    def depths():
        """per view, [col, z] -> the coordinate (y for front and back, x for right and left) of the first cube that view sees, -1 if none"""
        out = {}
        anyy, anyx = solid.any(1), solid.any(0)
        out["front"] = np.where(anyy, solid.argmax(1), -1)
        out["back"] = np.where(anyy, ny - 1 - solid[:, ::-1, :].argmax(1), -1)[::-1]
        out["left"] = np.where(anyx, solid.argmax(0), -1)[::-1]
        out["right"] = np.where(anyx, nx - 1 - solid[::-1].argmax(0), -1)
        return out

    dep = depths()
    sees = lambda v, i, j, k: dep[v][mp.vcol(v, i, j), k] == (j if v in ("front", "back") else i)
    raised = locked.copy()  # every cube a RELIEF item raised or locked, whichever view sees it (the FLANK rule leaves them alone)
    # a raised cube keeps its cell's colour only where its own view sees it first; its other faces are painted like any surface
    for (i, j, k) in zip(*np.nonzero(locked)):
        if not keep[i, j, k] and not any(sees(v, i, j, k) for v in relief_views):
            locked[i, j, k] = False; painted[i, j, k] = False
    # 3. paint by normal
    f = solid.astype(float)
    for _ in range(2):
        pd = np.pad(f, 1, mode="edge")
        f = sum(pd[1 + a:nx + 1 + a, 1 + b:ny + 1 + b, 1 + c_:nz + 1 + c_] for a in (-1, 0, 1) for b in (-1, 0, 1) for c_ in (-1, 0, 1)) / 27.0
    gx, gy, _ = np.gradient(f)
    pads = np.pad(solid, 1)
    for (i, j, k) in zip(*np.nonzero(solid)):
        if locked[i, j, k]:
            continue
        best = None
        for v in VIEWS:
            d = DIRS[v]
            if pads[i + 1 + d[0], j + 1 + d[1], k + 1]:
                continue  # covered on that side
            c = mp.vcol(v, i, j)
            if not mp.occ[v][c, k]:
                continue
            w = -(gx[i, j, k] * d[0] + gy[i, j, k] * d[1])
            if not sees(v, i, j, k):  # only the cube the view really sees first
                continue
            if best is None or w > best[0]:
                best = (w, mp.col[v][c, k])
        if best:
            colour[i, j, k] = best[1]; painted[i, j, k] = True
    for m, rgbv in shape_fill:
        sel = m & solid & ~painted
        colour[sel] = rgbv; painted[sel] = True
    # the rest: nearest painted cube (a few sweeps of 6-neighbour spreading among surface cubes, then everything)
    avoid = getattr(rec, "TOP_AVOID", None)  # colours that must not spread over unseen tops (moss creeping over the crown)
    src_ok = np.ones((nx, ny, nz), bool)
    if avoid:
        src_ok = ~np.vectorize(avoid)(colour[..., 0], colour[..., 1], colour[..., 2])
    for sweep in range(80):
        todo = solid & ~painted
        if not todo.any():
            break
        pc = np.pad(colour, ((1, 1), (1, 1), (1, 1), (0, 0))); pp = np.pad(painted & (src_ok if sweep < 40 else True), 1)
        acc = np.zeros_like(colour); cnt = np.zeros((nx, ny, nz))
        for d in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, -1), (0, 0, 1)):
            sl = (slice(1 + d[0], nx + 1 + d[0]), slice(1 + d[1], ny + 1 + d[1]), slice(1 + d[2], nz + 1 + d[2]))
            acc += pc[sl] * pp[sl][..., None]; cnt += pp[sl]
        new = todo & (cnt > 0)
        colour[new] = acc[new] / cnt[new][:, None]; painted[new] = True
    # face colours: a side face a view sees first shows that view's cell exactly, whatever colour the cube itself took
    FACE = {"left": 0, "right": 1, "front": 2, "back": 3}
    fcol = np.zeros((6, nx, ny, nz, 3)); fhas = np.zeros((6, nx, ny, nz), bool)
    face_min = getattr(rec, "FACE_MIN", 0.5)  # how squarely the smoothed surface must face a view (cosine) for its faces to take that view's cells
    if getattr(rec, "FACES", True):
        for v in VIEWS:
            for (i, j, k) in zip(*np.nonzero(solid & ~keep)):
                c = mp.vcol(v, i, j)
                dv = DIRS[v]
                turn = -(gx[i, j, k] * dv[0] + gy[i, j, k] * dv[1]) / (np.hypot(gx[i, j, k], gy[i, j, k]) + 1e-9)
                if turn < face_min and not locked[i, j, k]:
                    continue  # a step on a flank: the surface there faces another view, whose colour the cube already has
                if mp.occ[v][c, k] and sees(v, i, j, k):
                    fcol[FACE[v], i, j, k] = mp.col[v][c, k]; fhas[FACE[v], i, j, k] = True
    # flanks: on a surface turned between two views (a corner of the body) each stair face shows its own view's cell, and where the
    # two figures disagree (the side figure's sliver of an eye or an arm against the front figure's drawing of the same place) the
    # corner comes out in stripes. recipe FLANK = (turn, distance, gap): a cube that faces its best view by less than `turn`
    # (cosine), whose two views both come within `gap` cubes of really seeing it and give colours more than `distance` apart (a row
    # either way counts as agreeing: a belt one row higher in the other figure is the same belt), takes the front or back figure's
    # cell, on the cube and on its side faces. The face is drawn on the front figure, so that is the one to believe. Where the
    # views agree, and on every cube a RELIEF item raised, nothing changes.
    flank = getattr(rec, "FLANK", None)
    if flank:
        f_turn, f_dist, f_gap = flank[:3]
        f_face = len(flank) < 4 or flank[3] != "own"  # a fourth entry "own": the cube keeps the colour of the view it faces best, and only its faces stop alternating
        surf = solid & ~(pads[2:, 1:-1, 1:-1] & pads[:-2, 1:-1, 1:-1] & pads[1:-1, 2:, 1:-1] & pads[1:-1, :-2, 1:-1])
        flank_changed = 0
        for (i, j, k) in zip(*np.nonzero(surf & ~locked & ~keep & ~raised)):
            hyp = np.hypot(gx[i, j, k], gy[i, j, k]) + 1e-9
            cands = []
            for v in VIEWS:
                dv = DIRS[v]
                turn = -(gx[i, j, k] * dv[0] + gy[i, j, k] * dv[1]) / hyp
                if turn <= 0.2:
                    continue
                c = mp.vcol(v, i, j)
                if not mp.occ[v][c, k] or abs(int(dep[v][c, k]) - (j if v in ("front", "back") else i)) > f_gap:
                    continue
                rows = [mp.col[v][c, kk] for kk in (k - 1, k, k + 1) if 0 <= kk < nz and mp.occ[v][c, kk]]
                cands.append((turn, mp.col[v][c, k], rows, v in ("front", "back")))
            if len(cands) != 2 or max(t for t, _, _, _ in cands) >= f_turn or cands[0][3] == cands[1][3]:
                continue
            (_, ca, ra, a_face), (_, cb, rb, _) = cands
            if min(np.abs(ca - r).sum() for r in rb) > f_dist and min(np.abs(cb - r).sum() for r in ra) > f_dist:
                if f_face:
                    colour[i, j, k] = ca if a_face else cb; painted[i, j, k] = True
                fhas[:4, i, j, k] = False
                flank_changed += 1
        print("flank: %d corner cubes where the side figure disagreed took the front or back figure's cell" % flank_changed)
    # up and down faces: no view shows them, and the cube's own colour is a cell from the outline's edge, which smears into streaks.
    # They take the median colour of the nearest side faces instead (recipe TOPS = False turns it off).
    if getattr(rec, "TOPS", True) and fhas[:4].any():
        src_p, src_c = [], []
        for d in range(4):
            sel = np.nonzero(fhas[d])
            src_p.append(np.stack(sel, 1)); src_c.append(fcol[d][sel])
        src_p, src_c = np.concatenate(src_p).astype(float), np.concatenate(src_c)
        if avoid:
            ok = ~np.array([bool(avoid(*c)) for c in src_c])
            if ok.sum() > 50:
                src_p, src_c = src_p[ok], src_c[ok]
        kk = getattr(rec, "TOP_NEAR", 9)
        for d, dz in ((5, 1), (4, -1)):
            nb = np.zeros_like(solid); 
            if dz > 0:
                nb[:, :, :-1] = solid[:, :, 1:]
            else:
                nb[:, :, 1:] = solid[:, :, :-1]
            tp = np.stack(np.nonzero(solid & ~nb & ~keep), 1)
            for a0 in range(0, len(tp), 400):
                blk = tp[a0:a0 + 400].astype(float)
                dist = ((blk[:, None, :] - src_p[None]) ** 2 * np.array([1.0, 1.0, 2.0])).sum(-1)
                near = np.argpartition(dist, min(kk, dist.shape[1] - 1), axis=1)[:, :kk]
                med = np.median(src_c[near], axis=1)
                ii = tp[a0:a0 + 400]
                fcol[d, ii[:, 0], ii[:, 1], ii[:, 2]] = med; fhas[d, ii[:, 0], ii[:, 1], ii[:, 2]] = True
    if not getattr(rec, "PAINT", True):  # PAINT = False: ignore the "paint" of every VOLUME in the recipe (to compare painted parts with the board's own pixels under FINE)
        fixed = [fx for fx in fixed if len(fx) < 3]  # rings and painted shapes keep their colour; painted volumes show the board
    if ch and ch > 1 and fixed:  # the big-block snap moved the surface after the parts were marked: each painted part also claims the cubes within a block of it (earlier parts first, exact parts after, so overlaps keep their order)
        from scipy import ndimage
        fixed = [(ndimage.binary_dilation(fx[0], structure=np.ones((3, 3, 3)), iterations=ch - 1),) + tuple(fx[1:]) for fx in fixed] + fixed
    mix_sh = np.zeros(solid.shape); mix_rgb = np.zeros(solid.shape + (3,))  # where "mix" was used: the fine texture gets the same blend
    for fx in fixed:
        m, rgbv, kp = fx[0], fx[1], (fx[2] if len(fx) > 2 else None)
        sel = m & solid
        mx = fx[3] if len(fx) > 3 and fx[3] else 0
        if kp:
            kv = np.vectorize(lambda r, g, b: bool(kp(r, g, b)))
            fk = fhas & kv(fcol[..., 0], fcol[..., 1], fcol[..., 2])  # faces showing a kept cell stay
            sel_c = sel & ~kv(colour[..., 0], colour[..., 1], colour[..., 2])
            if mx:  # "keep" with "mix": kept cells stay as the board has them, the rest is blended
                colour[sel_c] = np.array(rgbv) * (1 - mx) + colour[sel_c] * mx; painted[sel_c] = True
                for d_ in range(fcol.shape[0]):
                    sd = sel & fhas[d_] & ~fk[d_]
                    fcol[d_][sd] = np.array(rgbv) * (1 - mx) + fcol[d_][sd] * mx
                mix_sh[sel_c] = mx; mix_rgb[sel_c] = rgbv
            else:
                colour[sel_c] = rgbv; painted[sel_c] = True
                fhas[:, sel] &= fk[:, sel]
        elif mx:  # "mix": that share of the board's own colour stays, so stone keeps its blocks and fur its shading without the confetti
            colour[sel] = np.array(rgbv) * (1 - mx) + colour[sel] * mx; painted[sel] = True
            fcol[:, sel] = np.array(rgbv) * (1 - mx) + fcol[:, sel] * mx
            mix_sh[sel] = mx; mix_rgb[sel] = rgbv
        else:
            colour[sel] = rgbv; painted[sel] = True; fhas[:, sel] = False
    for st in getattr(rec, "STAMP", []):  # (view, r0, r1, c0, c1[, test]): after all painting, the board's own cells in this box go back onto whatever surface that view sees first (a face on a painted head)
        v, r0, r1, c0, c1 = st[:5]
        o, c = mp.cells[v]
        for r in range(max(0, r0), min(o.shape[0] - 1, r1) + 1):
            for kk in range(max(0, c0), min(o.shape[1] - 1, c1) + 1):
                if not o[r, kk] or (len(st) > 5 and st[5] and not st[5](*c[r, kk])):
                    continue
                cc, k = mp.start[v] + kk, mp.z(r)
                d = int(dep[v][cc, k])
                q = (cc, d, k) if v == "front" else (nx - 1 - cc, d, k) if v == "back" else (d, cc, k) if v == "right" else (d, ny - 1 - cc, k)
                if 0 <= q[0] < nx and 0 <= q[1] < ny and solid[q]:
                    colour[q] = c[r, kk]; painted[q] = True
                    fcol[(FACE[v],) + q] = c[r, kk]; fhas[(FACE[v],) + q] = True
    # fine texture: a face that shows a board cell also carries that cell's own pixels at FINE x FINE in the export's texture (detail costs texels, not triangles)
    fine_idx, fine_px = [], []
    def degreen(arr):  # NO_GREEN = True (owner rule for Sora): no texel may be greener than it is red or blue
        if getattr(rec, "NO_GREEN", False):
            arr = np.array(arr, float)
            arr[..., 1] = np.minimum(arr[..., 1], np.maximum(arr[..., 0], arr[..., 2]))
        return arr
    FK = getattr(rec, "FINE", 0)
    if FK:
        from PIL import Image as _Im
        ms_ = score._measure()
        rz = {mp.z(r): r for r in range(n)}
        gain_, sat_ = getattr(rec, "TONE", (1.0, 1.0))
        for v in VIEWS:
            o_, c_ = mp.cells[v]
            fo, fc = ms_["cells"](alien, v, n * FK)
            want = (o_.shape[1] * FK, n * FK)
            fc = np.asarray(_Im.fromarray(np.clip(fc, 0, 255).astype(np.uint8)).resize(want, _Im.NEAREST)).astype(float)
            fo = np.asarray(_Im.fromarray((fo * 255).astype(np.uint8)).resize(want, _Im.NEAREST)) > 127
            fcalm = getattr(rec, "FINE_CALM", 0)  # FINE_CALM = r: a median over (2r+1) fine pixels before the faces take them: speckle and baked shading noise go, edges and marks wider than r stay
            if fcalm:
                filled = fc.copy(); filled[~fo] = np.nan
                mean_in = np.nanmean(filled.reshape(-1, 3), 0); filled[~fo] = mean_in
                med = np.stack([ndimage.median_filter(filled[..., c3], size=2 * int(fcalm) + 1, mode="nearest") for c3 in range(3)], -1)
                fc = np.where(fo[..., None], med, fc)
            d = FACE[v]
            for (i, j, k) in zip(*np.nonzero(fhas[d])):
                if k not in rz:
                    continue
                r, kk = rz[k], mp.vcol(v, i, j) - mp.start[v]
                if not (0 <= kk < o_.shape[1]):
                    continue
                pm = fo[r * FK:(r + 1) * FK, kk * FK:(kk + 1) * FK]
                if pm.sum() < FK * FK * 0.6:
                    continue  # an outline cell: keep the flat colour, no background in the texture
                px = fc[r * FK:(r + 1) * FK, kk * FK:(kk + 1) * FK].copy()
                if mix_sh[i, j, k]:
                    px = mix_rgb[i, j, k] * (1 - mix_sh[i, j, k]) + px * mix_sh[i, j, k]
                if np.abs(px[pm].mean(0) - fcol[d, i, j, k]).sum() > getattr(rec, "FINE_TOL", 110):
                    continue  # the recipe repainted this face (FILL, PIXELS, paint): its flat colour stands
                px[~pm] = px[pm].mean(0)
                px = px[::-1]  # rows run down the board, the texture runs up the model
                nb = mp.vcol(v, i + 1, j) if v in ("front", "back") else mp.vcol(v, i, j + 1)
                if nb < mp.vcol(v, i, j):
                    px = px[:, ::-1]
                gy_ = px.mean(-1, keepdims=True)
                px = np.clip((gy_ + (px - gy_) * sat_) * gain_, 0, 255)
                fine_idx.append((d, i, j, k)); fine_px.append(degreen(px).astype(np.uint8))
    # quantise
    gain, sat = getattr(rec, "TONE", (1.0, 1.0))  # the render lights the model again, so the board's baked shading can be lifted a little
    grey = colour.mean(-1, keepdims=True)
    colour = np.clip((grey + (colour - grey) * sat) * gain, 0, 255)
    fgrey = fcol.mean(-1, keepdims=True)
    fcol = np.clip((fgrey + (fcol - fgrey) * sat) * gain, 0, 255)
    colour, fcol = degreen(colour), degreen(fcol)
    surf_cols = np.unique(np.round(np.concatenate([colour[solid & painted], fcol[fhas]])), axis=0)
    cen = mp.quantise(surf_cols, getattr(rec, "COLOURS", 28))
    cen = degreen(cen)
    pal = {f"q{i:02d}": "#%02X%02X%02X" % tuple(int(round(x)) for x in c) for i, c in enumerate(cen)}
    g = kit.Grid(nx, ny, nz, pal)
    g.line_every = getattr(rec, "LINE_EVERY", 1)
    g.fine = (fine_idx, fine_px)
    idx = ((colour[..., None, :] - cen[None, None, None]) ** 2).sum(-1).argmin(-1) + 1
    g.v[:] = np.where(solid, idx, 0)
    if fhas.any():
        g.face = np.zeros((6, nx, ny, nz), np.int16)
        sel = np.nonzero(fhas)
        g.face[sel] = ((fcol[sel][:, None, :] - cen[None]) ** 2).sum(-1).argmin(-1) + 1
    g.part[:] = np.where(solid, 1, 0); g.parts = ["_", "body"]
    # moving parts: boxes of cells (front columns, right columns, rows, all inclusive) cut out of the body as their own meshes
    g.pivots = {}
    for pname, m in relief_part.items():
        m = m & solid
        if m.any():
            g.parts.append(pname); g.part[m] = len(g.parts) - 1; g.pivots[pname] = "centre"
    for prt in getattr(rec, "PARTS", []):
        if "thin" in prt:
            m = thin_mask(solid, *prt["thin"])
        else:
            (fx0, fx1), (ry0, ry1), (r0, r1) = prt["front"], prt["right"], prt["rows"]
            m = np.zeros_like(solid)
            m[M + fx0:M + fx1 + 1, M + ry0:M + ry1 + 1, mp.z(r1):mp.z(r0) + 1] = True
            m &= solid
        if m.any():
            g.parts.append(prt["name"]); g.part[m] = len(g.parts) - 1; g.pivots[prt["name"]] = prt.get("pivot", "top")
    return g, mp


def thin_mask(solid, opening=2, clear=1.5, largest=False):
    """The thin structure that stands off the bulk (Kevin's orbit ring, which no box can cut from the planet): the bulk is the
    largest piece left after `opening` rounds of morphological opening; the part is every cube farther than `clear` cubes from it,
    as one mask. Where the thin thing lies on the bulk's surface it stays with the bulk. With `largest` only the biggest connected
    piece (corners count) is taken, for a model that has other thin things as well (Nebulyn's ring beside its crown and gem).
    PARTS: {"name", "thin": (opening, clear)} or (opening, clear, True)."""
    from scipy import ndimage as ndi
    S = np.ones((3, 3, 3), bool)
    core = ndi.binary_opening(solid, structure=S, iterations=opening)
    lab, n = ndi.label(core)
    if n == 0:
        return np.zeros_like(solid)
    core = lab == 1 + int(np.argmax(np.bincount(lab.ravel())[1:]))
    m = solid & (ndi.distance_transform_edt(~core) > clear)
    if largest and m.any():
        lab, n = ndi.label(m, structure=S)
        m = lab == 1 + int(np.argmax(np.bincount(lab.ravel())[1:]))
    return m


def main(alien):
    g, mp = build(alien)
    pkg = os.path.join(here, alien.lower())
    np.savez_compressed(os.path.join(pkg, "grid.npz"), v=g.v, part=g.part, names=np.array(g.names), line_every=getattr(g, "line_every", 1), rgb=np.array(g.rgb), parts=np.array(g.parts), **({"face": g.face} if g.face is not None else {}), **({"fine_idx": np.array(g.fine[0], np.int32), "fine_px": np.array(g.fine[1], np.uint8)} if getattr(g, "fine", None) and g.fine[0] else {}))
    json.dump(getattr(g, "pivots", {}), open(os.path.join(pkg, "pivots.json"), "w"))
    fp = os.path.join(pkg, "frame.json")
    cfg = json.load(open(fp)) if os.path.exists(fp) else {}
    cfg.update({"frame": [M, M, M], "blocks_tall": mp.n})
    json.dump(cfg, open(fp, "w"))
    print("cubes", int((g.v > 0).sum()), "grid", g.n)


def print_cells(alien, views=VIEWS):
    """the board cell maps with row and column rulers: what recipe boxes are measured on"""
    rec = importlib.import_module(alien.lower() + ".recipe")
    mp = Maps(alien, rec.BLOCKS_TALL, getattr(rec, "PIXELS", ()), getattr(rec, "CLEAR", ()))
    for v in views:
        o = mp.cells[v][0]
        print(v, "rows x cols", o.shape)
        print("    " + "".join(str(i // 10 % 10) for i in range(o.shape[1])))
        print("    " + "".join(str(i % 10) for i in range(o.shape[1])))
        for r in range(o.shape[0]):
            print("%3d " % r + "".join("#" if x else "." for x in o[r]))


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[2] == "--cells":
        print_cells(sys.argv[1], sys.argv[3:] or VIEWS)
    else:
        main(sys.argv[1])

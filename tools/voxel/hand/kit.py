"""Hand-authored cube models: a small kit. A model is a script that places parts as cubes on a grid, part by part,
with named colours; the kit turns the grid into a mesh of exposed faces (one colour per face, merged into rectangles).
Runs in plain Python (numpy) and inside Blender. Axes: x right, y back (the front faces -y), z up. One unit = one cube.
A cube (i, j, k) covers [i, i+1) on each axis; primitives test the cube's centre (i+0.5, ...)."""
import numpy as np


def hexrgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


class Grid:
    def __init__(self, nx, ny, nz, palette):
        self.n = (nx, ny, nz)
        self.names = list(palette.keys())
        self.rgb = [hexrgb(v) if isinstance(v, str) else v for v in palette.values()]
        self.idx = {n: i + 1 for i, n in enumerate(self.names)}  # 0 = empty
        self.v = np.zeros((nx, ny, nz), np.int16)
        self.part = np.zeros((nx, ny, nz), np.int16)  # part id per cube (0 = none)
        self.parts = ["_"]
        self.face = None  # optional (6, nx, ny, nz) colour index per cube face: left, right, front, back, bottom, top; 0 = the cube's own colour
        self.cur = 0
        x, y, z = np.meshgrid(np.arange(nx) + 0.5, np.arange(ny) + 0.5, np.arange(nz) + 0.5, indexing="ij")
        self.x, self.y, self.z = x, y, z

    # -- parts ----------------------------------------------------------------
    def begin(self, name):
        if name not in self.parts:
            self.parts.append(name)
        self.cur = self.parts.index(name)

    # -- masks ----------------------------------------------------------------
    def ellipsoid(self, c, r, p=2.0):
        """superellipsoid; p=2 round, larger p boxier"""
        return (np.abs((self.x - c[0]) / r[0]) ** p + np.abs((self.y - c[1]) / r[1]) ** p + np.abs((self.z - c[2]) / r[2]) ** p) <= 1.0

    def bell(self, c, r, h, a=2.6, b=2.0):
        """a dome standing on z = c[2]: round in plan (radii r[0], r[1]), height h; the radius at height t = z/h is
        (1 - t**a) ** (1/b): larger a keeps the sides steep for longer, b=2 rounds the top"""
        t = np.clip((self.z - c[2]) / h, 0, 1)
        lim = (1 - t ** a) ** (1.0 / b)
        rad = np.sqrt(((self.x - c[0]) / r[0]) ** 2 + ((self.y - c[1]) / r[1]) ** 2)
        return (rad <= lim) & (self.z >= c[2]) & (self.z < c[2] + h)

    def box(self, lo, hi):
        return ((self.x >= lo[0]) & (self.x < hi[0]) & (self.y >= lo[1]) & (self.y < hi[1]) & (self.z >= lo[2]) & (self.z < hi[2]))

    def cyl(self, c, r, axis, lo, hi, r2=None):
        """cylinder along axis (0,1,2) from lo to hi; elliptical when r2 is given"""
        a = [self.x, self.y, self.z]
        o = [i for i in range(3) if i != axis]
        r2 = r if r2 is None else r2
        d = ((a[o[0]] - c[o[0]]) / r) ** 2 + ((a[o[1]] - c[o[1]]) / r2) ** 2
        return (d <= 1.0) & (a[axis] >= lo) & (a[axis] < hi)

    def capsule(self, a, b, r):
        a, b = np.array(a, float), np.array(b, float)
        ab = b - a
        t = ((self.x - a[0]) * ab[0] + (self.y - a[1]) * ab[1] + (self.z - a[2]) * ab[2]) / max(ab @ ab, 1e-9)
        t = np.clip(t, 0, 1)
        d = (self.x - a[0] - t * ab[0]) ** 2 + (self.y - a[1] - t * ab[1]) ** 2 + (self.z - a[2] - t * ab[2]) ** 2
        return d <= r * r

    def filled(self):
        return self.v > 0

    def surface(self, mask=None):
        """filled cubes with at least one empty face neighbour"""
        f = self.v > 0
        p = np.pad(f, 1)
        inner = p[:-2, 1:-1, 1:-1] & p[2:, 1:-1, 1:-1] & p[1:-1, :-2, 1:-1] & p[1:-1, 2:, 1:-1] & p[1:-1, 1:-1, :-2] & p[1:-1, 1:-1, 2:]
        s = f & ~inner
        return s if mask is None else s & mask

    # -- writing --------------------------------------------------------------
    def put(self, mask, colour):
        self.v[mask] = self.idx[colour]
        self.part[mask] = self.cur

    def paint(self, mask, colour):
        """recolour filled cubes only (keeps their part)"""
        self.v[mask & (self.v > 0)] = self.idx[colour]

    def cut(self, mask):
        self.v[mask] = 0
        self.part[mask] = 0

    def cubes(self, cells, colour):
        """explicit cubes: iterable of (i, j, k)"""
        for i, j, k in cells:
            if min(i, j, k) < 0:
                raise IndexError(f"cube {(i, j, k)} is outside the grid: move the model or enlarge the grid")
            self.v[i, j, k] = self.idx[colour]
            self.part[i, j, k] = self.cur

    def sprite(self, rows, legend, origin, u=(1, 0, 0), w=(0, 0, 1), depth=(0, -1, 0), thick=1, only_paint=False):
        """Stamp a pixel picture. rows: strings, top row first. legend: char -> colour ('.' skips). origin: cube of the
        picture's bottom-left pixel. u: step per column, w: step per row upward, depth: step per extra layer."""
        h = len(rows)
        for r, row in enumerate(rows):
            for c, ch in enumerate(row):
                if ch == "." or ch == " ":
                    continue
                for t in range(thick):
                    i = origin[0] + u[0] * c + w[0] * (h - 1 - r) + depth[0] * t
                    j = origin[1] + u[1] * c + w[1] * (h - 1 - r) + depth[1] * t
                    k = origin[2] + u[2] * c + w[2] * (h - 1 - r) + depth[2] * t
                    if min(i, j, k) < 0 or i >= self.n[0] or j >= self.n[1] or k >= self.n[2]:
                        raise IndexError(f"sprite cube {(i, j, k)} is outside the grid {self.n}: move the model or enlarge the grid")
                    if only_paint and self.v[i, j, k] == 0:
                        continue
                    self.v[i, j, k] = self.idx[legend[ch]]
                    if not only_paint:
                        self.part[i, j, k] = self.cur

    def front_y(self, i, k):
        """the y index of the front-most filled cube in column (i, k), or None"""
        col = np.nonzero(self.v[i, :, k])[0]
        return int(col[0]) if len(col) else None

    # -- meshing --------------------------------------------------------------
    def quads(self, by_part=False):
        """Exposed faces merged into rectangles per (direction, layer, colour[, part]).
        Returns list of (corners[4][3], colour_index, part_index, normal)."""
        out = []
        v = self.v
        key = v.astype(np.int32) + (self.part.astype(np.int32) << 12 if by_part else 0)
        n = self.n
        for axis in range(3):
            for sign in (-1, 1):
                o = [a for a in range(3) if a != axis]
                for layer in range(n[axis]):
                    sl = [slice(None)] * 3
                    sl[axis] = layer
                    cur = key[tuple(sl)]
                    if self.face is not None:
                        fc = self.face[axis * 2 + (1 if sign > 0 else 0)][tuple(sl)].astype(np.int32)
                        cur = np.where((fc > 0) & (cur > 0), fc + (cur >> 12 << 12), cur)
                    nb_l = layer + sign
                    if 0 <= nb_l < n[axis]:
                        sl[axis] = nb_l
                        nb = v[tuple(sl)] > 0
                    else:
                        nb = np.zeros_like(cur, bool)
                    m = np.where((cur > 0) & ~nb, cur, 0)
                    done = np.zeros_like(m, bool)
                    A, B = m.shape
                    for a in range(A):
                        for b in range(B):
                            c = m[a, b]
                            if c == 0 or done[a, b]:
                                continue
                            b2 = b
                            while b2 + 1 < B and m[a, b2 + 1] == c and not done[a, b2 + 1]:
                                b2 += 1
                            a2 = a
                            while a2 + 1 < A and np.all(m[a2 + 1, b:b2 + 1] == c) and not done[a2 + 1, b:b2 + 1].any():
                                a2 += 1
                            done[a:a2 + 1, b:b2 + 1] = True
                            pos = layer + (1 if sign > 0 else 0)
                            cs = []
                            for (aa, bb) in ((a, b), (a2 + 1, b), (a2 + 1, b2 + 1), (a, b2 + 1)):
                                p = [0, 0, 0]
                                p[axis] = pos
                                p[o[0]] = aa
                                p[o[1]] = bb
                                cs.append(tuple(p))
                            # winding: outward normal
                            flip = (sign > 0) != (axis == 1)
                            if not flip:
                                cs = cs[::-1]
                            nrm = [0, 0, 0]
                            nrm[axis] = sign
                            out.append((cs, int(c) & 0xFFF, int(c) >> 12, tuple(nrm)))
        return out

    def stats(self):
        return {"cubes": int((self.v > 0).sum()), "quads": len(self.quads()), "grid": self.n,
                "parts": {p: int((self.part == i).sum()) for i, p in enumerate(self.parts) if i}}


def _grid_lines(mat, bsdf, rgb, scale, width=0.045, dark=0.82):
    """Base colour darkened in a thin line along every cube edge (object space), per face: only the two in-plane axes count."""
    nt = mat.node_tree
    for nd in [n for n in nt.nodes if n.name.startswith("grid_")]:
        nt.nodes.remove(nd)
    def node(kind, name, **props):
        n = nt.nodes.new(kind); n.name = "grid_" + name
        for k, v in props.items():
            setattr(n, k, v)
        return n
    geo = node("ShaderNodeNewGeometry", "geo")
    tc = node("ShaderNodeTexCoord", "tc")
    sc = node("ShaderNodeVectorMath", "scale", operation="SCALE"); sc.inputs["Scale"].default_value = 1.0 / scale
    nt.links.new(tc.outputs["Object"], sc.inputs[0])
    fr = node("ShaderNodeVectorMath", "fract", operation="FRACTION"); nt.links.new(sc.outputs[0], fr.inputs[0])
    sub = node("ShaderNodeVectorMath", "half", operation="SUBTRACT"); nt.links.new(fr.outputs[0], sub.inputs[0]); sub.inputs[1].default_value = (0.5, 0.5, 0.5)
    ab = node("ShaderNodeVectorMath", "abs", operation="ABSOLUTE"); nt.links.new(sub.outputs[0], ab.inputs[0])  # 0.5 at an edge
    # object-space normal: the meshes are axis aligned and unrotated, so the geometry normal serves
    nab = node("ShaderNodeVectorMath", "nabs", operation="ABSOLUTE"); nt.links.new(geo.outputs["True Normal"], nab.inputs[0])
    # on the normal axis push the value to 0 so it never counts as an edge
    inv = node("ShaderNodeVectorMath", "ninv", operation="SUBTRACT"); inv.inputs[0].default_value = (1, 1, 1); nt.links.new(nab.outputs[0], inv.inputs[1])
    mul = node("ShaderNodeVectorMath", "mask", operation="MULTIPLY"); nt.links.new(ab.outputs[0], mul.inputs[0]); nt.links.new(inv.outputs[0], mul.inputs[1])
    sep = node("ShaderNodeSeparateXYZ", "sep"); nt.links.new(mul.outputs[0], sep.inputs[0])
    m1 = node("ShaderNodeMath", "max1", operation="MAXIMUM"); nt.links.new(sep.outputs[0], m1.inputs[0]); nt.links.new(sep.outputs[1], m1.inputs[1])
    m2 = node("ShaderNodeMath", "max2", operation="MAXIMUM"); nt.links.new(m1.outputs[0], m2.inputs[0]); nt.links.new(sep.outputs[2], m2.inputs[1])
    gt = node("ShaderNodeMath", "edge", operation="GREATER_THAN"); nt.links.new(m2.outputs[0], gt.inputs[0]); gt.inputs[1].default_value = 0.5 - width
    mix = node("ShaderNodeMix", "mix", data_type="RGBA")
    mix.inputs["A"].default_value = (*rgb, 1); mix.inputs["B"].default_value = (rgb[0] * dark, rgb[1] * dark, rgb[2] * dark, 1)
    nt.links.new(gt.outputs[0], mix.inputs["Factor"])
    nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])


def to_blender(grid, name, scale=0.125, glow=(), centre=True):
    """Build one mesh object per part in the open Blender scene; one material per colour (glow colours emit)."""
    import bpy
    old = [o for o in bpy.data.objects if o.name == name or o.name.startswith(name + ".")]
    for o in old:
        bpy.data.objects.remove(o, do_unlink=True)
    mats = {}
    for i, cn in enumerate(grid.names):
        mn = f"{name}_{cn}"
        m = bpy.data.materials.get(mn) or bpy.data.materials.new(mn)
        m.use_nodes = True
        b = next(nd for nd in m.node_tree.nodes if nd.type == "BSDF_PRINCIPLED")
        r, g, bl = [c ** 2.2 for c in grid.rgb[i]]
        b.inputs["Base Color"].default_value = (r, g, bl, 1)
        b.inputs["Roughness"].default_value = 0.6
        le = getattr(grid, "line_every", 1)  # 0: no cube-edge lines (a model built from blocks of several cubes sets its own tone per block)
        if le:
            _grid_lines(m, b, (r, g, bl), scale * le)
        if cn in glow:
            b.inputs["Emission Color"].default_value = (r, g, bl, 1)
            b.inputs["Emission Strength"].default_value = 2.0
        mats[i + 1] = m
    nx, ny, nz = grid.n
    off = (nx / 2.0, ny / 2.0, 0.0) if centre else (0, 0, 0)
    root = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(root)
    qs = grid.quads(by_part=True)
    for pi, pn in enumerate(grid.parts):
        if pi == 0:
            continue
        mine = [q for q in qs if q[2] == pi]
        if not mine:
            continue
        verts, faces, fm, vmap = [], [], [], {}
        used = sorted({q[1] for q in mine})
        for cs, ci, _, _ in mine:
            f = []
            for p in cs:
                if p not in vmap:
                    vmap[p] = len(verts)
                    verts.append(((p[0] - off[0]) * scale, (p[1] - off[1]) * scale, (p[2] - off[2]) * scale))
                f.append(vmap[p])
            faces.append(f)
            fm.append(used.index(ci))
        me = bpy.data.meshes.new(f"{name}_{pn}")
        me.from_pydata(verts, [], faces)
        for ci in used:
            me.materials.append(mats[ci])
        me.polygons.foreach_set("material_index", fm)
        me.update()
        ob = bpy.data.objects.new(f"{name}.{pn}", me)
        ob.parent = root
        bpy.context.scene.collection.objects.link(ob)
    return root


def load_npz(path):
    """A grid saved by hullpaint.py (cube colours, optional face colours, parts, edge-line spacing)."""
    d = np.load(path)
    pal = {str(n): tuple(float(c) for c in rgb) for n, rgb in zip(d["names"], d["rgb"])}
    g = Grid(*d["v"].shape, pal)
    g.line_every = int(d["line_every"]) if "line_every" in d else 1
    g.v[:] = d["v"]; g.part[:] = d["part"]; g.parts = [str(p) for p in d["parts"]]
    if "face" in d:
        g.face = d["face"]
    return g

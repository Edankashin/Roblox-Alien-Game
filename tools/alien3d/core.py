"""Round 19B alien modeling standard: one spec per species, two outputs.

A species is a list of chamfered blocks (strong primary volumes, a few stepped accents, no microcube shell), each in an
animated group. From that one list:

  blender_build.py   (inside Blender) builds the chamfered meshes, joins them by animated group, drops buried faces, exports
                     a GLB and renders front, side, rear, rear three-quarter, turn and a tiny Codex view. This is the mesh
                     candidate; putting it in Roblox as a MeshPart is an upload and needs the owner's permission.
  build.py           (system Python) writes dev/models19b/<Id>.rbxmx out of plain Parts (no upload) and the rig rows
                     src/shared/data/Rigs19B.luau. A Part has no chamfer, so a block with a large chamfer becomes three
                     crossed boxes (a stepped chamfer).

Spec axes are Blender's, as in the owner's Zapfinch study: x the viewer's right when facing the alien, -y the face, z up,
feet on z 0. Roblox model axes: (X, Y, Z) = (-x, z, y) times SCALE, so the face is toward -Z (the model's LookVector).
Pure Python: no numpy, no bpy here.
"""
import math

M_RBX = ((-1.0, 0.0, 0.0), (0.0, 0.0, 1.0), (0.0, 1.0, 0.0))  # spec -> Roblox, a proper rotation


def mat_mul(a, b):
    return tuple(tuple(sum(a[i][k] * b[k][j] for k in range(3)) for j in range(3)) for i in range(3))


def mat_vec(a, v):
    return tuple(sum(a[i][k] * v[k] for k in range(3)) for i in range(3))


def transpose(a):
    return tuple(tuple(a[j][i] for j in range(3)) for i in range(3))


IDENT = ((1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, 1.0))


def axis_angle(axis, angle):
    x, y, z = axis
    n = math.sqrt(x * x + y * y + z * z) or 1.0
    x, y, z = x / n, y / n, z / n
    c, s = math.cos(angle), math.sin(angle)
    t = 1 - c
    return ((t * x * x + c, t * x * y - s * z, t * x * z + s * y),
            (t * x * y + s * z, t * y * y + c, t * y * z - s * x),
            (t * x * z - s * y, t * y * z + s * x, t * z * z + c))


def euler(rx, ry, rz):
    """Blender's XYZ Euler (radians): turn about x, then y, then z."""
    return mat_mul(axis_angle((0, 0, 1), rz), mat_mul(axis_angle((0, 1, 0), ry), axis_angle((1, 0, 0), rx)))


def deg(rx=0.0, ry=0.0, rz=0.0):
    return euler(math.radians(rx), math.radians(ry), math.radians(rz))


class Spec:
    """Collects blocks. id: the species id in data/Species; scale: studs per spec unit."""

    def __init__(self, species_id, scale=1.0):
        self.id = species_id
        self.scale = scale
        self.blocks = []
        self.pivots = {}   # group -> spec point
        self.clips = {}    # group -> Luau clips text
        self.root = '{ { kind = "bob", amp = 0.05, period = 2, phase = 0, axis = "y" } }'
        self.flourish = None
        self.lids = []     # (block name, skin hex)
        self.notes = ""

    def block(self, name, pos, dims, color, bevel=0.0, rot=None, group="Body", glow=False, alpha=0.0, shadow=True):
        if rot is None:
            rot = IDENT
        elif len(rot) == 3 and not isinstance(rot[0], (tuple, list)):
            rot = euler(*rot)
        self.blocks.append(dict(name=name, pos=tuple(float(v) for v in pos), dims=tuple(float(v) for v in dims), color=color.upper(),
                                bevel=float(min(bevel, min(dims) * 0.45)), rot=rot, group=group, glow=glow, alpha=float(alpha), shadow=shadow))
        return self.blocks[-1]

    def mirror(self, name, pos, dims, color, bevel=0.0, rot=(0.0, 0.0, 0.0), groups=("{}R", "{}L"), group=None, **kw):
        """The same block on both sides. Side +1 is spec +x, which is the alien's LEFT (it faces -y); names end R or L."""
        out = []
        for side, tag in ((-1, "R"), (1, "L")):
            r = (rot[0], rot[1] * side, rot[2] * side)
            g = group if group is not None else groups[0 if side < 0 else 1]
            out.append(self.block(name + tag, (pos[0] * side, pos[1], pos[2]), dims, color, bevel, r, g, **kw))
        return out

    def pivot(self, group, point, clips):
        self.pivots[group] = point
        self.clips[group] = clips

    def bounds(self):
        lo, hi = [1e9] * 3, [-1e9] * 3
        for b in self.blocks:
            for corner in corners(b):
                for i in range(3):
                    lo[i] = min(lo[i], corner[i])
                    hi[i] = max(hi[i], corner[i])
        return lo, hi


def corners(b):
    hx, hy, hz = (d / 2 for d in b["dims"])
    out = []
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                v = mat_vec(b["rot"], (sx * hx, sy * hy, sz * hz))
                out.append(tuple(b["pos"][i] + v[i] for i in range(3)))
    return out


def inside(b, p, shrink=0.0):
    """Is spec point p inside block b (its plain box less `shrink` on every side)?"""
    local = mat_vec(transpose(b["rot"]), tuple(p[i] - b["pos"][i] for i in range(3)))
    return all(abs(local[i]) <= b["dims"][i] / 2 - shrink for i in range(3))


# ---- Parts ---------------------------------------------------------------------------------------------------------------

CHAMFER_STEP = 0.14  # spec units: a chamfer at least this wide is stepped out of three crossed boxes


def part_boxes(b):
    """The plain boxes (dims) that stand for one block as Parts: one box, or three crossed boxes for a stepped chamfer."""
    v = b["bevel"]
    dx, dy, dz = b["dims"]
    if v < CHAMFER_STEP or b["alpha"] > 0:
        return [(dx, dy, dz)]
    c = 2 * v * 0.62
    return [(dx, dy - c, dz - c), (dx - c, dy, dz - c), (dx - c, dy - c, dz)]


YAW180 = ((-1.0, 0.0, 0.0), (0.0, 1.0, 0.0), (0.0, 0.0, -1.0))  # an imported cube part stands half a turn (data/EffectsCube.PartYawDegrees)


def to_roblox(spec, b, dims):
    """-> (size XYZ, position XYZ, rotation 3x3) in studs, model axes, the part turned half a turn about Y like every cube part."""
    s = spec.scale
    pos = mat_vec(M_RBX, b["pos"])
    rot = mat_mul(mat_mul(M_RBX, b["rot"]), transpose(M_RBX))
    rot = mat_mul(rot, YAW180)
    size = (dims[0] * s, dims[2] * s, dims[1] * s)
    return size, tuple(p * s for p in pos), rot


def rbx_point(spec, p):
    return tuple(v * spec.scale for v in mat_vec(M_RBX, p))


# ---- buried geometry -------------------------------------------------------------------------------------------------------

def box_face_points(b):
    """The six plain-box faces of block b: (centre, outward normal, four corners), all in spec space."""
    hx, hy, hz = (d / 2 for d in b["dims"])
    out = []
    for axis in range(3):
        for sign in (-1, 1):
            n = [0.0, 0.0, 0.0]
            n[axis] = sign
            u, v = [i for i in range(3) if i != axis]
            half = (hx, hy, hz)
            loc = []
            for su, sv in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                p = [0.0, 0.0, 0.0]
                p[axis] = sign * half[axis]
                p[u] = su * half[u]
                p[v] = sv * half[v]
                loc.append(p)
            centre = [0.0, 0.0, 0.0]
            centre[axis] = sign * half[axis]
            w = lambda q: tuple(b["pos"][i] + mat_vec(b["rot"], q)[i] for i in range(3))
            out.append((w(centre), mat_vec(b["rot"], tuple(n)), [w(p) for p in loc]))
    return out


INSET = 0.04


def buried_faces(blocks, nudge=0.012, shrink=0.004):
    """For every opaque block, the indices (0..5, in box_face_points order) of the plain-box faces whose centre and four corners,
    pushed out along the normal, all lie inside one other opaque block: such a face is hidden and its triangles are not needed."""
    opaque = [k for k in blocks if not k["alpha"]]
    result = {}
    for b in opaque:
        dead = []
        for idx, (centre, normal, corners) in enumerate(box_face_points(b)):
            # corners pulled 4% toward the centre: a face exactly as large as its neighbour's still counts as covered
            inset = [tuple(c[i] + (centre[i] - c[i]) * INSET for i in range(3)) for c in corners]
            pts = [tuple(p[i] + normal[i] * nudge for i in range(3)) for p in [centre] + inset]
            if any(all(inside(k, q, shrink) for q in pts) for k in opaque if k is not b):
                dead.append(idx)
        result[id(b)] = dead
    return result


def fully_enclosed(blocks, margin=0.0):
    """Blocks that no one can see: opaque, not glowing, every corner inside another opaque block that is kept, shrunk by that block's own
    chamfer so a cut corner never exposes it. Returns the set of ids; greedy in volume order, so two blocks never remove each other."""
    def vol(b):
        return b["dims"][0] * b["dims"][1] * b["dims"][2]
    order = sorted(blocks, key=lambda b: -vol(b))
    kept, gone = [], set()
    for b in order:
        if b["alpha"] or b["glow"]:
            kept.append(b)
            continue
        cs = corners(b)
        if any(all(inside(k, c, k["bevel"] + margin + 0.004) for c in cs) for k in kept if not k["alpha"]):
            gone.add(id(b))
        else:
            kept.append(b)
    return gone

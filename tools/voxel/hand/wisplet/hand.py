"""Round 7 hand-part helper for Radish: loads the hullpaint body grid, adds hand-built parts, saves grid.npz.
Coordinates are board-cell coordinates: cc = column, cd = depth (0 = face side), cr = row (0 = top); one unit = one cube."""
import numpy as np

M = 5
N_ROWS = 78
ROWS_OVERRIDE = None


class Canvas:
    def __init__(self, path=None, pad_z=8, blank=None):
        if blank is not None:
            nx, ny, nz = blank
            d = {"v": np.zeros(blank, np.int16), "part": np.zeros(blank, np.int16), "face": np.zeros((6,) + tuple(blank), np.int16), "names": np.array([], dtype="<U4"),
                 "rgb": np.zeros((0, 3)), "parts": np.array(["_", "body"]), "line_every": 2}
            pad_z = 0
            files = []
        else:
            d = np.load(path, allow_pickle=True); files = d.files
        self.v = np.pad(d["v"], ((0, 0), (0, 0), (0, pad_z)))
        self.part = np.pad(d["part"], ((0, 0), (0, 0), (0, pad_z)))
        self.face = np.pad(d["face"], ((0, 0), (0, 0), (0, 0), (0, pad_z)))
        self.names = [str(n) for n in d["names"]]
        self.rgb = [tuple(float(c) for c in r) for r in d["rgb"]]
        self.parts = [str(p) for p in d["parts"]]
        self.line_every = int(d["line_every"])
        self.fine_idx = d["fine_idx"].copy() if "fine_idx" in files else np.zeros((0, 4), np.int32)
        self.fine_px = d["fine_px"].copy() if "fine_px" in files else np.zeros((0, 1, 1, 3), np.uint8)
        nx, ny, nz = self.v.shape
        self.n = (nx, ny, nz)
        I, J, K = np.meshgrid(np.arange(nx), np.arange(ny), np.arange(nz), indexing="ij")
        self.CC = I + 0.5 - M
        self.CD = J + 0.5 - M
        self.CR = (M + N_ROWS) - (K + 0.5)
        self.SC = 2 * np.floor(self.CC / 2) + 1; self.SD = 2 * np.floor(self.CD / 2) + 1; self.SR = 2 * np.floor(self.CR / 2) + 1   # 2x2x2 block centres
        self.cache = {}
        self.touched = np.zeros(self.v.shape, bool)

    def col(self, hexs):
        if hexs in self.cache:
            return self.cache[hexs]
        rgb = tuple(int(hexs[i:i + 2], 16) / 255.0 for i in (1, 3, 5))
        self.names.append("h%03d" % len(self.names)); self.rgb.append(rgb)
        self.cache[hexs] = len(self.rgb)
        return self.cache[hexs]

    def part_id(self, name):
        if name not in self.parts:
            self.parts.append(name)
        return self.parts.index(name)

    def put(self, mask, colour, part="body", back=None, front=None):
        """mask: bool array over the grid. colour: hex or an array of hex per cell (callable(mask)->not supported). Sets cube + all faces."""
        m = mask
        ci = self.col(colour)
        self.v[m] = ci
        self.part[m] = self.part_id(part)
        for d in range(6):
            self.face[d][m] = ci
        if back:
            self.face[3][m] = self.col(back)
        if front:
            self.face[2][m] = self.col(front)
        self.touched |= m

    def put_map(self, mask, hexmap, part="body"):
        """hexmap: dict {hex: bool mask}; later entries win. All inside mask."""
        for h, mm in hexmap.items():
            self.put(mask & mm, h, part)

    def solid(self):
        return self.v > 0

    def front_y(self):
        """for every (x, z): the smallest y index of a solid cube, or -1"""
        s = self.v > 0
        any_ = s.any(1)
        return np.where(any_, s.argmax(1), -1)

    def finish(self, path):
        ix = self.fine_idx
        if len(ix):
            keep = np.array([self.v[tuple(r[1:])] > 0 and not self.touched[tuple(r[1:])] for r in ix])
            ix, px = ix[keep], self.fine_px[keep]
        else:
            ix, px = ix, self.fine_px
        np.savez_compressed(path, v=self.v, part=self.part, names=np.array(self.names), line_every=self.line_every,
                            rgb=np.array(self.rgb), parts=np.array(self.parts), face=self.face, fine_idx=ix, fine_px=px)


def sphere(cv, c, r, snap=False):
    if snap:
        return (cv.SC - c[0]) ** 2 + (cv.SD - c[1]) ** 2 + (cv.SR - c[2]) ** 2 <= r * r
    return (cv.CC - c[0]) ** 2 + (cv.CD - c[1]) ** 2 + (cv.CR - c[2]) ** 2 <= r * r


def tube(cv, pts, radii, snap=False):
    """union of spheres along a polyline sampled finely; returns (mask, t-map) with t in 0..1 along the path"""
    pts = np.array(pts, float); radii = np.array(radii, float)
    mask = np.zeros(cv.v.shape, bool); tm = np.full(cv.v.shape, np.nan)
    for p, r, t in zip(pts, radii, np.linspace(0, 1, len(pts))):
        lo = [int(np.floor(p[0] - r - 1)) + M, int(np.floor(p[1] - r - 1)) + M]
        sl = (slice(max(lo[0], 0), lo[0] + int(2 * r) + 4), slice(max(lo[1], 0), lo[1] + int(2 * r) + 4), slice(None))
        s = sphere(cv, p, r, snap)[sl]
        mask[sl] |= s
        sub = tm[sl]; sub[s & np.isnan(sub)] = t
    return mask, tm


def bez(p0, p1, p2, n=40):
    t = np.linspace(0, 1, n)[:, None]
    p0, p1, p2 = map(np.array, (p0, p1, p2))
    return (1 - t) ** 2 * p0 + 2 * (1 - t) * t * p1 + t ** 2 * p2

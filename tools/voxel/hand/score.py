"""One number for how far a hand model is from its board, cell by cell, and the maps that say where.
python3 -I tools/voxel/hand/score.py Pebblet                 score (lower is better), per view, connected pieces
python3 -I tools/voxel/hand/score.py Pebblet --part moss     the same, plus for each view the error map around that part and
                                                             a list of its wrong cells (board colour against model colour)
python3 -I tools/voxel/hand/score.py Pebblet --fit           find where the board's figure sits in the grid; writes frame.json
The board is cut into cells (measure.py, N = shared.BLOCKS_TALL rows; one cell = one cube). frame.json in the package fixes the
grid cube where the figure's lowest left front corner sits, so the comparison never slides when the model grows.
Per cell of each side view: board filled and model empty = 1 error; model filled and board empty = 1; both filled = colour
distance / 120, capped at 1. A view's score is the errors over the cells either one fills; the total is the mean of four views.
Map characters: '.' good, ':' colour a little off, '#' colour wrong, 'X' board has a cube here and the model has none,
'O' the model has a cube the board has not, ' ' empty in both. Rows are board rows (r00 = top), columns board columns."""
import sys, os, json, importlib
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here)
VIEWS = ("front", "right", "back", "left")


def _measure():
    import importlib.util
    src = open(os.path.join(here, "measure.py")).read().rsplit("\nmain(", 1)[0]
    ns = {}
    exec(compile(src, "measure.py", "exec"), ns)
    return ns


def model_view(g, view):
    """full-grid first-hit images [col, z] -> colour index and part id; col runs left to right as seen in that view"""
    v, p = g.v, g.part
    if view in ("front", "back"):
        a, b = (v, p) if view == "front" else (v[:, ::-1, :], p[:, ::-1, :])
        first = (a > 0).argmax(1); hit = (a > 0).any(1)
        ci = np.take_along_axis(a, first[:, None, :], 1)[:, 0, :]; pi = np.take_along_axis(b, first[:, None, :], 1)[:, 0, :]
        if view == "back":
            ci, pi, hit = ci[::-1], pi[::-1], hit[::-1]
    else:
        a, b = (v[::-1], p[::-1]) if view == "right" else (v, p)
        first = (a > 0).argmax(0); hit = (a > 0).any(0)
        ci = np.take_along_axis(a, first[None], 0)[0]; pi = np.take_along_axis(b, first[None], 0)[0]
        if view == "left":
            ci, pi, hit = ci[::-1], pi[::-1], hit[::-1]
    return np.where(hit, ci, 0), np.where(hit, pi, 0)


def compare(g, boards, frame, n):
    """per view: err[r, c] over a canvas that covers the board frame and the whole grid, plus the pieces to draw maps"""
    x0, y0, z0 = frame
    nx, ny, nz = g.n
    rgb = np.array([[255, 255, 255]] + [[c * 255 for c in t] for t in g.rgb], float)
    wf, wr = boards["front"][0].shape[1], boards["right"][0].shape[1]
    out = {}
    for view in VIEWS:
        occ, col = boards[view]
        cols = occ.shape[1]
        ci, pi = model_view(g, view)
        size = nx if view in ("front", "back") else ny
        if view == "front":
            start = x0
        elif view == "right":
            start = y0
        elif view == "back":
            start = nx - (x0 + wf) + (wf - cols) // 2
        else:
            start = ny - (y0 + wr) + (wr - cols) // 2
        b_occ = np.zeros((size, nz), bool); b_col = np.zeros((size, nz, 3))
        for r in range(n):
            z = z0 + n - 1 - r
            for c in range(cols):
                if occ[r, c] and 0 <= start + c < size and 0 <= z < nz:
                    b_occ[start + c, z] = True; b_col[start + c, z] = col[r, c]
        m_occ = ci > 0
        dist = np.sqrt(((b_col - rgb[ci]) ** 2).sum(-1))
        err = np.where(b_occ & m_occ, np.minimum(1.0, dist / 120.0), 0.0) + (b_occ ^ m_occ)
        out[view] = dict(err=err, b_occ=b_occ, m_occ=m_occ, dist=dist, pi=pi, ci=ci, b_col=b_col, start=start,
                         score=float(err.sum() / max(1, (b_occ | m_occ).sum())))
    return out


def components(g):
    f = g.v > 0
    seen = np.zeros_like(f); n = 0
    for s in zip(*np.nonzero(f)):
        if seen[s]:
            continue
        n += 1; stack = [s]; seen[s] = True
        while stack:
            i, j, k = stack.pop()
            for d in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)):
                q = (i + d[0], j + d[1], k + d[2])
                if all(0 <= q[t] < f.shape[t] for t in range(3)) and f[q] and not seen[q]:
                    seen[q] = True; stack.append(q)
    return n


def load(alien):
    pkg = alien.lower()
    for k in [k for k in sys.modules if k == pkg or k.startswith(pkg + ".")]:
        del sys.modules[k]
    mod = importlib.import_module(pkg)
    shared = importlib.import_module(pkg + ".shared")
    n = int(shared.BLOCKS_TALL)
    ms = _measure()
    boards = {v: ms["cells"](alien, v, n) for v in VIEWS}
    return mod, n, boards, os.path.join(here, pkg, "frame.json")


def evaluate(alien):
    mod, n, boards, fpath = load(alien)
    g = mod.build()
    frame = json.load(open(fpath))["frame"]
    res = compare(g, boards, frame, n)
    return g, n, frame, res, float(np.mean([res[v]["score"] for v in VIEWS])), components(g)


def fit(alien):
    mod, n, boards, fpath = load(alien)
    g = mod.build()
    xs, ys, zs = np.nonzero(g.v)
    base = (int(xs.min()), int(ys.min()), int(zs.min()))
    best = None
    for dx in range(-4, 5):
        for dy in range(-4, 5):
            for dz in range(-2, 3):
                f = (base[0] + dx, base[1] + dy, base[2] + dz)
                s = float(np.mean([r["score"] for r in compare(g, boards, f, n).values()]))
                if best is None or s < best[0]:
                    best = (s, f)
    json.dump({"frame": list(best[1]), "blocks_tall": n}, open(fpath, "w"))
    print(f"frame {best[1]} score {best[0]:.4f} -> {fpath}")


def show(alien, part=None):
    g, n, frame, res, total, comp = evaluate(alien)
    print(f"SCORE {total:.4f}   " + "  ".join(f"{v} {res[v]['score']:.3f}" for v in VIEWS) + f"   connected pieces: {comp}")
    if part is None:
        return
    idx = g.parts.index(part)
    hexs = lambda c: "#%02X%02X%02X" % tuple(int(round(x)) for x in c)
    rgb = [[255, 255, 255]] + [[c * 255 for c in t] for t in g.rgb]
    z0 = frame[2]
    for v in VIEWS:
        r_ = res[v]
        cs, zs = np.nonzero(r_["pi"] == idx)
        if len(cs) == 0:
            print(f"\n== {v}: part '{part}' not visible =="); continue
        c0, c1, zl, zh = max(0, cs.min() - 2), min(r_["err"].shape[0] - 1, cs.max() + 2), max(0, zs.min() - 2), min(g.n[2] - 1, zs.max() + 2)
        print(f"\n== {v}: around '{part}' (upper-case/marked cells inside []: the part itself). board row = {z0 + n - 1} - z, board col = grid col - {r_['start']} ==")
        print("          " + "".join(str((c - r_["start"]) % 10) for c in range(c0, c1 + 1)))
        bad = []
        for z in range(zh, zl - 1, -1):
            line = ""
            for c in range(c0, c1 + 1):
                b, m = r_["b_occ"][c, z], r_["m_occ"][c, z]
                ch = " " if not b and not m else "X" if b and not m else "O" if m and not b else "." if r_["dist"][c, z] < 40 else ":" if r_["dist"][c, z] < 80 else "#"
                line += ch
                mine = r_["pi"][c, z] == idx
                if mine and ch in "#O":
                    bad.append(f"  row {z0 + n - 1 - z:2d} col {c - r_['start']:2d} (grid {v[0]}{c},z{z}): " + ("model has a cube, board empty" if ch == "O" else f"board {hexs(r_['b_col'][c, z])} model {hexs(rgb[r_['ci'][c, z]])}"))
            print(f"r{z0 + n - 1 - z:02d} z{z:02d}   {line}")
        print(f"wrong cells of '{part}' in {v}: {len(bad)}" + ("" if len(bad) <= 40 else " (first 40)"))
        print("\n".join(bad[:40]))


if __name__ == "__main__":
    a = sys.argv[1]
    if "--fit" in sys.argv:
        fit(a)
    else:
        show(a, sys.argv[sys.argv.index("--part") + 1] if "--part" in sys.argv else None)

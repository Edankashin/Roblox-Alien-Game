"""Geometry check of the exported game models (numpy only, GLB parsed by hand).
python3 -I tools/voxel/hand/geomcheck.py [Alien ...] [--json out.json]     no names = every alien with media/models-v3/<Alien>/export/<Alien>.glb
Checks: normals, dupfaces, watertight (divergence volume per axis + axis-ray crossings on the cube grid), uvs, bounds, budget.
Exit code 1 if any alien fails. Run from the repo root."""
import sys, os, json, struct
import numpy as np

ROOT = os.path.join("media", "models-v3")
CHECKS = ["normals", "dupfaces", "watertight", "uvs", "bounds", "budget"]


def load_glb(path):
    d = open(path, "rb").read()
    magic, ver, total = struct.unpack_from("<4sII", d, 0)
    if magic != b"glTF":
        raise ValueError("not a GLB")
    off, js, binc = 12, None, b""
    while off < len(d):
        ln, ty = struct.unpack_from("<I4s", d, off)
        body = d[off + 8:off + 8 + ln]
        if ty == b"JSON":
            js = json.loads(body)
        elif ty.startswith(b"BIN"):
            binc = body
        off += 8 + ln
    return js, binc


def accessor(js, binc, i):
    a = js["accessors"][i]
    v = js["bufferViews"][a["bufferView"]]
    dt = {5126: np.float32, 5125: np.uint32, 5123: np.uint16}[a["componentType"]]
    n = {"SCALAR": 1, "VEC2": 2, "VEC3": 3}[a["type"]]
    arr = np.frombuffer(binc, dt, a["count"] * n, v.get("byteOffset", 0) + a.get("byteOffset", 0))
    return arr.reshape(-1, n) if n > 1 else arr


def parts_of(js, binc):
    out = []
    for nd in js["nodes"]:
        pr = js["meshes"][nd["mesh"]]["primitives"][0]
        at = pr["attributes"]
        P = accessor(js, binc, at["POSITION"]).astype(np.float64) + np.array(nd.get("translation", [0, 0, 0]), np.float64)
        N = accessor(js, binc, at["NORMAL"]).astype(np.float64)
        UV = accessor(js, binc, at["TEXCOORD_0"]).astype(np.float64)
        I = accessor(js, binc, pr["indices"]).astype(np.int64).reshape(-1, 3)
        out.append((nd.get("name", "?"), P, N, UV, I))
    return out


def check_normals(parts):
    bad_dir = bad_len = tot = 0
    worst = 1.0
    for name, P, N, UV, I in parts:
        a, b, c = P[I[:, 0]], P[I[:, 1]], P[I[:, 2]]
        cr = np.cross(b - a, c - a)
        ln = np.linalg.norm(cr, axis=1)
        gn = cr / np.maximum(ln, 1e-30)[:, None]
        dots = np.stack([(N[I[:, k]] * gn).sum(1) for k in range(3)], 1).min(1)
        bad_dir += int(((dots <= 0.99) | (ln < 1e-12)).sum())
        bad_len += int((np.abs(np.linalg.norm(N, axis=1) - 1) > 1e-3).sum())
        tot += len(I)
        worst = min(worst, float(dots.min()))
    ok = bad_dir == 0 and bad_len == 0
    return ok, "%d/%d triangles disagree with winding (min dot %.3f), %d non-unit normals" % (bad_dir, tot, worst, bad_len), \
        {"bad_winding": bad_dir, "non_unit": bad_len, "triangles": tot, "min_dot": worst}


def check_dups(parts):
    dups, first = 0, None
    for name, P, N, UV, I in parts:
        q = np.round(P[I] / 1e-4).astype(np.int64)  # (T,3,3)
        keys = {}
        for t in range(len(I)):
            k = tuple(sorted(map(tuple, q[t])))
            if k in keys:
                dups += 1
                first = first or (name, tuple(np.round(P[I[t, 0]], 3)))
            else:
                keys[k] = t
    return dups == 0, "%d duplicate triangles (first in %s at %s)" % ((dups,) + (first or ("-", "-"))), {"duplicates": dups}


def check_watertight(parts, cube, tol=0.005):
    # divergence theorem per axis: V_k = sum(centroid_k * n_k * area)
    V = np.zeros(3)
    for name, P, N, UV, I in parts:
        a, b, c = P[I[:, 0]], P[I[:, 1]], P[I[:, 2]]
        cr = np.cross(b - a, c - a) * 0.5  # area-weighted normal
        cen = (a + b + c) / 3
        V += (cen * cr).sum(0)
    vm = V.mean()
    spread = float((V.max() - V.min()) / abs(vm)) if vm else 1.0
    ok = vm > 0 and spread <= tol
    msg = []
    if not ok:
        msg.append("volume x/y/z %.5f/%.5f/%.5f spread %.2f%%" % (V[0], V[1], V[2], spread * 100))
    info = {"volume": V.tolist(), "spread": spread}
    # ray test on the cube grid, quads are 4 consecutive vertices
    allv = np.concatenate([p[1] for p in parts])
    lo = allv.min(0)
    rbad = 0
    cover_bad = 0
    off_grid = 0
    quads = []
    for name, P, N, UV, I in parts:
        for q in range(0, len(P), 4):
            qp = (P[q:q + 4] - lo) / cube
            nrm = N[q]
            ax = int(np.argmax(np.abs(nrm)))
            sg = 1 if nrm[ax] > 0 else -1
            r = np.round(qp)
            if np.abs(qp - r).max() > 0.05:
                off_grid += 1
                continue
            r = r.astype(int)
            quads.append((ax, sg, r.min(0), r.max(0)))
    if quads:
        dim = np.max([q[3] for q in quads], 0) + 2
        for ax in range(3):
            o = [k for k in range(3) if k != ax]
            pos = np.zeros((dim[ax], dim[o[0]], dim[o[1]]), np.int32)
            neg = np.zeros_like(pos)
            for (a_, sg, mn, mx) in quads:
                if a_ != ax:
                    continue
                arr = pos if sg > 0 else neg
                arr[mn[ax], mn[o[0]]:mx[o[0]], mn[o[1]]:mx[o[1]]] += 1
            cover_bad += int((pos > 1).sum() + (neg > 1).sum())
            inside = np.cumsum(-(pos - neg), axis=0)  # entering a solid meets a -normal face
            rbad += int(((inside < 0) | (inside > 1)).any(0).sum() + (inside[-1] != 0).sum())
    info.update({"ray_bad_columns": rbad, "overlap_cells": cover_bad, "off_grid_quads": off_grid})
    if rbad:
        ok = False
        msg.append("%d rays not alternating/closed" % rbad)
    if cover_bad:
        ok = False
        msg.append("%d face cells covered twice" % cover_bad)
    if off_grid:
        msg.append("%d quads off the cube grid (ray test skipped for them)" % off_grid)
    return ok, "; ".join(msg), info


def check_uvs(parts, tex):
    out = oob = zero = 0
    for name, P, N, UV, I in parts:
        out += int(((UV < -1e-6) | (UV > 1 + 1e-6)).any(1).sum())
        a, b, c = UV[I[:, 0]], UV[I[:, 1]], UV[I[:, 2]]
        ar = 0.5 * np.abs((b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (b[:, 1] - a[:, 1]) * (c[:, 0] - a[:, 0]))
        zero += int((ar * tex * tex < 1e-6).sum())
    return out == 0 and zero == 0, "%d UVs outside [0,1], %d zero-area UV triangles" % (out, zero), {"out_of_range": out, "zero_area": zero}


def check_bounds(parts, st):
    allv = np.concatenate([p[1] for p in parts])
    lo, hi = allv.min(0), allv.max(0)
    h = hi[1] - lo[1]
    want = st["height_studs"]
    herr = abs(h - want) / want
    w, d = hi[0] - lo[0], hi[2] - lo[2]
    cxo, czo = (hi[0] + lo[0]) / 2 / w * 100, (hi[2] + lo[2]) / 2 / d * 100
    bad = []
    if herr > 0.01:
        bad.append("height %.3f vs %.3f" % (h, want))
    if abs(lo[1]) > 0.02:
        bad.append("lowest y %.3f" % lo[1])
    if abs(cxo) > 5 or abs(czo) > 5:
        bad.append("off-centre x %.1f%% z %.1f%%" % (cxo, czo))
    return not bad, ", ".join(bad), {"height": h, "min_y": lo[1], "x_offset_pct": cxo, "z_offset_pct": czo}


# Triangle budget per alien. Decision B80 (owner, 2026-12-14, AQ-2): 4,000 for every alien except these four, which may use up to 5,500
# so Kevin's full ring, Levi's tail part and the cut parts of Yuki and Radish fit.
TRI_CAP = 4000
TRI_CAP_OVERRIDE = {"Kevin": 5500, "Levi": 5500, "Yuki": 5500, "Radish": 5500, "Otis": 5500}


def check_alien(name):
    d = os.path.join(ROOT, name, "export")
    st = json.load(open(os.path.join(d, "stats.json")))
    js, binc = load_glb(os.path.join(d, name + ".glb"))
    parts = parts_of(js, binc)
    tris = sum(len(p[4]) for p in parts)
    res = {}
    res["normals"] = check_normals(parts)
    res["dupfaces"] = check_dups(parts)
    res["watertight"] = check_watertight(parts, st["cube_studs"])
    res["uvs"] = check_uvs(parts, st["atlas"][0])
    res["bounds"] = check_bounds(parts, st)
    bad = []
    cap = TRI_CAP_OVERRIDE.get(name, TRI_CAP)
    if tris > cap:
        bad.append("%d triangles" % tris)
    if max(st["atlas"]) > 1024:
        bad.append("atlas %s" % st["atlas"])
    res["budget"] = (not bad, ", ".join(bad), {"triangles": tris, "stats_triangles": st["triangles"], "atlas": st["atlas"]})
    if tris != st["triangles"]:
        res["budget"] = (False, (res["budget"][1] + "; " if bad else "") + "glb %d tris vs stats %d" % (tris, st["triangles"]), res["budget"][2])
    return {k: {"pass": bool(v[0]), "reason": v[1], "data": v[2]} for k, v in res.items()}


def main():
    args = sys.argv[1:]
    jpath = None
    if "--json" in args:
        i = args.index("--json")
        jpath = args[i + 1]
        del args[i:i + 2]
    names = args or sorted(n for n in os.listdir(ROOT) if os.path.exists(os.path.join(ROOT, n, "export", n + ".glb")))
    allres, nfail = {}, 0
    for n in names:
        try:
            r = check_alien(n)
        except Exception as e:
            r = {"error": {"pass": False, "reason": repr(e), "data": {}}}
        allres[n] = r
        fails = ["%s(%s)" % (k, v["reason"]) for k, v in r.items() if not v["pass"]]
        nfail += bool(fails)
        print("%s: %s" % (n, "FAIL " + ", ".join(fails) if fails else "PASS"))
    print("%d pass, %d fail of %d" % (len(names) - nfail, nfail, len(names)))
    if jpath:
        json.dump(allres, open(jpath, "w"), indent=1, default=float)
    sys.exit(1 if nfail else 0)


if __name__ == "__main__":
    main()

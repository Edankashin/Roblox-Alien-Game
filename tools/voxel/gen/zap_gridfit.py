"""Find the yaw of the cube grid (and its offset) that best aligns cube faces with the reference's colour edges:
score = mean within-cube colour variance of the reference over each visible cube's pixels (lower = cube borders sit on colour borders).
python3 -I zap_gridfit.py warped.npz pose_full.json REF.jpg REF_MASK.png OUT.json"""
import sys, os, json, numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.argv = [sys.argv[0], "x", sys.argv[1], sys.argv[2], "g"] + sys.argv[3:]
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "zap_paint.py")).read().split('if stage == "1":')[0])
ref = np.array(Image.open(sys.argv[5]).convert("RGB")).astype(float)
R = np.array(Image.open(sys.argv[6]).convert("L")) > 127
Rin = ndi.binary_erosion(R, iterations=3)
lab = to_lab(ref)
P0 = d["P"].astype(float); C0 = d["C"]
sub = np.random.default_rng(0).choice(len(P0), 800000, replace=False); P0, C0 = P0[sub], C0[sub]
cen = P0.mean(0)
def score(delta, sx, sy, sz):
    c, s = np.cos(np.radians(delta)), np.sin(np.radians(delta))
    Rz = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
    P = (P0 - cen) @ Rz.T + cen
    p2 = dict(pose); p2["az"] = pose["az"] + delta
    occ, colg, size, origin = voxelise(P, C0, int(os.environ.get("TALL", 96)), minpts=1)
    origin = origin + np.array([sx, sy, sz]) * size
    # shifting the origin shifts the grid relative to the points: re-voxelise with shifted points instead
    return occ, size, origin, p2
best = None; res = []
for delta in range(int(os.environ.get("D0", -30)), int(os.environ.get("D1", 31)), int(os.environ.get("DS", 6))):
    for (sx, sy) in ((0, 0), (0.5, 0), (0, 0.5), (0.5, 0.5)):
        c, s = np.cos(np.radians(delta)), np.sin(np.radians(delta))
        Rz = np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])
        P = (P0 - cen) @ Rz.T + cen
        z0, z1 = P[:, 2].min(), P[:, 2].max(); size = (z1 - z0) / int(os.environ.get("TALL", 96))
        P = P + np.array([sx, sy, 0]) * size
        occ, colg, size, origin = voxelise(P, C0, int(os.environ.get("TALL", 96)), minpts=1)
        p2 = dict(pose); p2["az"] = pose["az"] + delta
        # the camera looks at the same (rotated) cloud: translation by the grid shift moves the image, so shift the camera target the same way
        idm, cells = idbuffer(occ, size, origin, p2, grid=5)
        # camera frame: project() uses points relative to the origin of the world; shift in P means the image shifts; undo with box
        use = (idm >= 0) & Rin
        pid = idm[use]; lv = lab[use]
        n = len(cells); cnt = np.bincount(pid, minlength=n).astype(float)
        mean = np.stack([np.bincount(pid, weights=lv[:, k], minlength=n) / np.maximum(cnt, 1) for k in range(3)], 1)
        var = ((lv - mean[pid]) ** 2).sum(1)
        sc = var.mean()
        res.append((delta, sx, sy, float(sc))); print(delta, sx, sy, round(sc, 2), flush=True)
        if best is None or sc < best[0]: best = (sc, delta, sx, sy)
print("BEST", best)
json.dump({"best": best, "all": res}, open(sys.argv[7], "w"))

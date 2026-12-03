"""Drop mesh triangles whose warped screen centre lies outside the reference mask grown by MARGIN px (the webs between spikes). Uses the same vertex field as project_bake.
python3 -I th_meshcarve.py ROUND_DIR ref_mask.png MARGIN  (reads mesh_orig.npz, writes mesh.npz)"""
import sys, json, numpy as np
sys.path.insert(0, '/Users/edankashin/Roblox-Alien-Game/tools/voxel/gen')
from zap_splat import project, unproject
from PIL import Image
from scipy import ndimage as ndi
from scipy.spatial import cKDTree
rd = sys.argv[1]; mg = int(sys.argv[3])
m = np.load(f"{rd}/mesh_orig.npz"); V, UV, tex0 = m["V"].astype(float), m["UV"].astype(float), m["tex"]
clean = np.load(f"{rd}/clean.npz")["P"].astype(float); warped = np.load(f"{rd}/warped2.npz")["P"].astype(float)
pose = json.load(open(f"{rd}/pose_full.json")); az, el, roll, dist = pose["az"], pose["el"], pose["roll"], pose["dist"]; box = (pose["cx"], pose["cy"], pose["s"])
R = np.array(Image.open(sys.argv[2]).convert("L")) > 127; S = 1024; Rg = ndi.binary_dilation(R, iterations=mg)
tree = cKDTree(clean); cen = V.mean(1); dc, _ = tree.query(cen); keep0 = dc < 0.012; V, UV = V[keep0], UV[keep0]
x0, y0, z0 = project(clean, az, el, dist, roll); x1, y1, _ = project(warped, az, el, dist, roll)
G = 256; gx0 = np.clip(((x0 * box[2] + box[0]) * G / S).astype(int), 0, G - 1); gy0 = np.clip(((-y0 * box[2] + box[1]) * G / S).astype(int), 0, G - 1)
zmin = np.full((G, G), 1e9); np.minimum.at(zmin, (gy0, gx0), z0); front = z0 <= zmin[gy0, gx0] + 0.03
acc = np.zeros((G, G, 2)); cnt = np.zeros((G, G)); np.add.at(acc, (gy0[front], gx0[front]), np.stack([x1 - x0, y1 - y0], 1)[front]); np.add.at(cnt, (gy0[front], gx0[front]), 1)
have = cnt > 0; fld = np.zeros((G, G, 2)); fld[have] = acc[have] / cnt[have][:, None]
idx = ndi.distance_transform_edt(~have, return_distances=False, return_indices=True); fld = fld[idx[0], idx[1]]
fld = np.stack([ndi.gaussian_filter(fld[..., k], 2.0) for k in range(2)], -1)
Vf = V.reshape(-1, 3); vx, vy, vz = project(Vf, az, el, dist, roll)
ix = np.clip((vx * box[2] + box[0]) * G / S, 0, G - 1.001); iy = np.clip((-vy * box[2] + box[1]) * G / S, 0, G - 1.001)
dxy = np.stack([ndi.map_coordinates(fld[..., k], [iy, ix], order=1) for k in range(2)], 1)
sx = ((vx + dxy[:, 0]) * box[2] + box[0]).reshape(-1, 3); sy = (-(vy + dxy[:, 1]) * box[2] + box[1]).reshape(-1, 3)
bar = np.array([[1/3,1/3,1/3],[.6,.2,.2],[.2,.6,.2],[.2,.2,.6],[.5,.5,0],[0,.5,.5],[.5,0,.5]])
FR = float(__import__('os').environ.get('FRAC', 0.5)); out_cnt = np.zeros(len(sx))
for w in bar:
    qx = np.round((sx * w).sum(1)).astype(int); qy = np.round((sy * w).sum(1)).astype(int)
    okq = (qx >= 0) & (qx < S) & (qy >= 0) & (qy < S); ins = np.zeros(len(qx), bool); ins[okq] = Rg[qy[okq], qx[okq]]; out_cnt += ~ins
inside = out_cnt / len(bar) < FR
# also drop thin long triangles spanning a gap: a triangle whose screen edge is long and whose centre is outside the mask itself
print("triangles", len(V), "kept", inside.sum())
Vo = np.load(f"{rd}/mesh_orig.npz"); Vall, UVall = Vo["V"], Vo["UV"]
sel = np.where(keep0)[0][inside]
np.savez_compressed(f"{rd}/mesh.npz", V=Vall[sel], UV=UVall[sel], tex=tex0)

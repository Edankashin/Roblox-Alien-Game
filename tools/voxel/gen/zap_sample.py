"""Area-weighted surface samples with texture colour and normal. python3 -I zap_sample.py mesh.npz samples.npz [N]"""
import sys, numpy as np
d = np.load(sys.argv[1]); V, UV, tex = d["V"], d["UV"], d["tex"]
N = int(sys.argv[3]) if len(sys.argv) > 3 else 2000000
e1, e2 = V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]
cr = np.cross(e1, e2); area = np.linalg.norm(cr, axis=1) / 2
rng = np.random.default_rng(1)
idx = rng.choice(len(V), N, p=area / area.sum())
r1, r2 = rng.random(N), rng.random(N); f = r1 + r2 > 1; r1[f], r2[f] = 1 - r1[f], 1 - r2[f]
w0, w1, w2 = 1 - r1 - r2, r1, r2
P = V[idx, 0] * w0[:, None] + V[idx, 1] * w1[:, None] + V[idx, 2] * w2[:, None]
uv = UV[idx, 0] * w0[:, None] + UV[idx, 1] * w1[:, None] + UV[idx, 2] * w2[:, None]
nrm = cr[idx] / np.maximum(np.linalg.norm(cr[idx], axis=1, keepdims=True), 1e-12)
H, W = tex.shape[:2]
x = np.clip((uv[:, 0] * W).astype(int), 0, W - 1); y = np.clip(((1 - uv[:, 1]) * H).astype(int), 0, H - 1)
col = tex[y, x]
np.savez_compressed(sys.argv[2], P=P.astype(np.float32), C=col, Nn=nrm.astype(np.float32))
print(P.shape)

"""Remove the grass block by colour and geometry (not a flat cut). python3 -I zap_clean.py samples.npz clean.npz"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
d = np.load(sys.argv[1]); P, C, N = d["P"], d["C"], d["Nn"]
hsv = np.array(Image.fromarray(C.reshape(-1, 1, 3)).convert("HSV")).reshape(-1, 3).astype(float)
H, S, V = hsv[:, 0] * 360 / 255, hsv[:, 1] / 255, hsv[:, 2] / 255
z = P[:, 2]
gb = (S > 0.35) & (H > 62) & (H < 160)                 # grass greens and yellow-greens (the bird's cyan is 170-200, yellow 45-58)
brown = (H > 5) & (H < 40) & (S > 0.4) & (V < 0.75)    # dirt
base_top = -0.34
kill = (gb & (z < -0.24)) | (brown & (z < 0.0)) | (z < -0.40)
# below the base top everything that is not feet colour (yellow/cyan/white) goes too
feet_col = ((H > 40) & (H < 60) & (S > 0.5)) | ((H > 170) & (H < 215) & (S > 0.3))
kill |= (z < base_top) & ~feet_col
# feet footprint: the legs just above the ground; ground-level points far from them are base highlights
leg = (z > -0.27) & (z < -0.17) & feet_col
g2 = 0.01; ij2 = np.floor((P[:, :2] + 0.6) / g2).astype(int); fp = np.zeros((130, 130), bool)
fp[tuple(ij2[leg].T)] = True
dist = ndi.distance_transform_edt(~fp) * g2
kill |= (z < -0.30) & (dist[tuple(np.clip(ij2, 0, 129).T)] > 0.06)
kill |= (z < -0.30) & ((np.abs(P[:, 0]) > 0.18) | (P[:, 1] > 0.05))
keep = ~kill
P, C, N = P[keep], C[keep], N[keep]
# components in a fine grid: drop islands
g = 0.012; ij = np.floor((P - P.min(0)) / g).astype(int); sh = ij.max(0) + 1
occ = np.zeros(sh, bool); occ[tuple(ij.T)] = True
lab, n = ndi.label(occ, structure=np.ones((3, 3, 3)))
cnt = ndi.sum(occ, lab, range(1, n + 1)); big = np.argmax(cnt) + 1
ok = np.array([cnt[i - 1] >= 40 for i in range(n + 1)] if False else (lab[tuple(ij.T)] > 0))
sizes = np.concatenate([[0], cnt]); ok = sizes[lab[tuple(ij.T)]] >= 60
P, C, N = P[ok], C[ok], N[ok]
print("kept", len(P), "z range", P[:, 2].min(), P[:, 2].max(), "lowest 0.5% z", np.percentile(P[:, 2], 0.5))
np.savez_compressed(sys.argv[2], P=P, C=C, Nn=N)

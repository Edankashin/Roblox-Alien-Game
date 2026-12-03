"""Remove the grass tuft under the feet by colour (Thunderhog). python3 -I th_clean.py samples.npz clean.npz"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage as ndi
d = np.load(sys.argv[1]); P, C, N = d["P"], d["C"], d["Nn"]
hsv = np.array(Image.fromarray(C.reshape(-1, 1, 3)).convert("HSV")).reshape(-1, 3).astype(float)
H, S, V = hsv[:, 0] * 360 / 255, hsv[:, 1] / 255, hsv[:, 2] / 255
z = P[:, 2]
gb = (S > 0.3) & (H > 62) & (H < 165)
soft = (S > 0.15) & (H > 55) & (H < 170)
kill = (gb & (z < -0.40)) | (soft & (z < -0.43)) | (z < -0.452)
keep = ~kill
P, C, N = P[keep], C[keep], N[keep]
g = 0.012; ij = np.floor((P - P.min(0)) / g).astype(int); sh = ij.max(0) + 1
occ = np.zeros(sh, bool); occ[tuple(ij.T)] = True
lab, n = ndi.label(occ, structure=np.ones((3, 3, 3)))
cnt = ndi.sum(occ, lab, range(1, n + 1)); sizes = np.concatenate([[0], cnt]); ok = sizes[lab[tuple(ij.T)]] >= 60
P, C, N = P[ok], C[ok], N[ok]
print("kept", len(P), "z range", P[:, 2].min(), P[:, 2].max())
np.savez_compressed(sys.argv[2], P=P, C=C, Nn=N)
